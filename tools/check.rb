# Build into empty directories. The optional migration checks apply only to the 2014 snapshot.
require "tmpdir"
require "fileutils"
require "pathname"
require "digest"
require "nokogiri"
require "time"
require "uri"
require "yaml"
require "json"

ROOT = Pathname.new(__dir__).parent
CONFIG = YAML.safe_load_file(ROOT / "_config.yml")
ORIGIN = CONFIG.fetch("url")
SIZE = CONFIG.fetch("paginate")
FIXED = %w[/ /blog/ /archives/ /blog/archives/ /about/ /contact/].freeze
MIGRATION = ARGV == ["--migration"]
abort "Usage: tools/check [--migration]" unless MIGRATION || ARGV.empty?

def expect(label, got, want)
  return if got == want
  raise "#{label}: expected #{want.inspect[0, 240]}, got #{got.inspect[0, 240]}"
end

def build(src, dest)
  raise "destination already exists" if dest.exist?
  system("bundle", "exec", "jekyll", "build", "--strict_front_matter",
         "--source", src.to_s, "--destination", dest.to_s, exception: true)
end

def files(site)
  site.glob("**/*", File::FNM_DOTMATCH).filter_map do |file|
    raise "symlink: #{file}" if file.symlink?
    file.relative_path_from(site).to_s if file.file?
  end.sort
end

def manifest(site)
  files(site).to_h { |f| [f, Digest::SHA256.file(site / f).hexdigest] }
end

def publish_check(site)
  # Explicitly restrict output, including dotfiles. Never echo a possible credential.
  public_file = %r{\A(?:[\w./-]*index\.html|atom\.xml|sitemap\.xml|robots\.txt|stylesheets/(?:screen|jekyll)\.css|favicon\.png|(?:images|assets/jwplayer)/.+\.(?:png|jpe?g|gif|webp|avif|svg))\z}i
  markers = /-----BEGIN [A-Z ]*PRIVATE KEY-----|(?:AKIA|ASIA)[A-Z0-9]{16}|gh[pousr]_[A-Za-z0-9]{36,}|github_pat_[\w]{60,}|(?:api[_-]?key|password|access[_-]?token)\s*[:=]\s*["']?[\w+-]{12,}|\/Users\/[^\/\s]+\//i
  files(site).each do |f|
    raise "unexpected file: #{f}" unless public_file.match?(f) && !f.match?(%r{(?:^|/)\.})
    raise "possible secret/local path in #{f}" if (site / f).binread.match?(markers)
  end
end

def reference(site, docs, page, ref)
  # Only local paths are checked. Legacy external hrefs may not parse as Ruby URIs.
  raise "embedded credentials in #{page}" if ref.match?(%r{\A(?:https?:)?//[^/?#]*@}i)
  host = ref[%r{\A(?:https?:)?//([^/?#:]+)}i, 1]
  return 0 if host && !host.casecmp?(URI(ORIGIN).host)
  encoded = URI::DEFAULT_PARSER.escape(ref, /[^[:ascii:]]| /)
  uri = URI.join(ORIGIN + page, encoded)
  raise "unsafe URL in #{page}" if uri.scheme == "javascript" || uri.userinfo
  return 0 unless uri.host == URI(ORIGIN).host
  path = URI::DEFAULT_PARSER.unescape(uri.path)
  path = "/" if path.empty?
  target = (site / path.delete_prefix("/")).cleanpath
  raise "outside site: #{path}" unless target == site || target.to_s.start_with?(site.to_s + "/")
  target = target / "index.html" if target.directory?
  raise "broken reference: #{page} -> #{ref}" unless target.file?
  if uri.fragment && !uri.fragment.empty? && target.extname == ".html"
    key = "/" + target.relative_path_from(site).to_s.delete_suffix("index.html")
    id = URI::DEFAULT_PARSER.unescape(uri.fragment)
    raise "missing fragment: #{page} -> #{ref}" unless docs.fetch(key).at_xpath("//*[@id=$id or @name=$id]", {}, { "id" => id })
  end
  1
end

def check_refs(site, docs)
  count = 0
  docs.each do |path, doc|
    doc.css("[href], [src], [poster], [srcset]").each do |n|
      %w[href src poster].each { |a| count += reference(site, docs, path, n[a]) if n[a] }
      n["srcset"]&.split(",")&.each { |src| count += reference(site, docs, path, src.split.first) }
    end
  end
  site.glob("**/*.css").each do |css|
    css.read.scan(/url\(\s*["']?([^"')]+)["']?\s*\)/i).flatten.each do |url|
      count += reference(site, docs, "/" + css.relative_path_from(site).to_s, url)
    end
  end
  count
end

def xml(site, file, namespace)
  doc = Nokogiri::XML((site / file).binread) { |c| c.strict.nonet }
  expect(file, doc.root.namespace.href, namespace)
  doc.remove_namespaces!
end

def check_xml(site, docs, posts)
  map = xml(site, "sitemap.xml", "http://www.sitemaps.org/schemas/sitemap/0.9")
  expect("sitemap", map.xpath("/urlset/url/loc").map(&:text).sort, docs.keys.map { |p| ORIGIN + p }.sort)
  raise "robots sitemap" unless (site / "robots.txt").read.lines.map(&:strip).include?("Sitemap: #{ORIGIN}/sitemap.xml")
  feed = xml(site, "atom.xml", "http://www.w3.org/2005/Atom")
  expect("feed self", feed.at_xpath("/feed/link[@rel='self']")["href"], ORIGIN + "/atom.xml")
  expect("feed home", feed.at_xpath("/feed/link[not(@rel)]")["href"], ORIGIN + "/")
  entries = feed.xpath("/feed/entry")
  expect("feed links", entries.map { |e| e.at_xpath("link")["href"] }, posts.first(20).map { |p| ORIGIN + p })
  expect("feed ids", entries.map { |e| e.at_xpath("id").text }.uniq.size, entries.size)
  expect("feed updated", feed.at_xpath("/feed/updated").text, entries.first.at_xpath("updated").text)
  entries.zip(posts).each do |entry, path|
    doc = docs.fetch(path)
    expect("feed title", entry.at_xpath("title").text, doc.at_css("h2.title").text)
    expect("feed time", entry.at_xpath("updated").text, doc.at_css("time")["datetime"])
    body = Nokogiri::HTML.fragment(entry.at_xpath("content").text)
    expected = doc.at_css(".entry-content").dup
    expected.css(".gutter").remove
    expect("feed body: #{path}", body.text.split, expected.text.split)
  end
end

def page_url(n)
  n == 1 ? "/" : "/blog/page/#{n}/"
end

def validate(site, src)
  publish_check(site)
  docs = site.glob("**/*.html").to_h do |file|
    path = "/" + file.relative_path_from(site).to_s.delete_suffix("index.html")
    doc = Nokogiri::HTML(file.binread, nil, "UTF-8")
    expect(path, doc.at_css("link[rel=canonical]")["href"], ORIGIN + path)
    [path, doc]
  end
  FIXED.each { |p| docs.fetch(p) }
  posts = docs.keys.select { |p| docs[p].at_css("article.post h2.title") && !docs[p].at_css("#pagenavi") }
  posts.sort_by! { |p| -Time.iso8601(docs[p].at_css("time")["datetime"]).to_i }
  # Ensure each published Markdown file produced a page, including newly written posts.
  expected = src.glob("_posts/*.md").filter_map do |f|
    data = YAML.safe_load(f.read.split(/^---\s*$\n/, 3).fetch(1), permitted_classes: [Date, Time])
    next if data["published"] == false
    time = Time.parse(data.fetch("date").to_s)
    next if time > Time.now
    slug = data["slug"] || f.basename(".md").to_s[11..]
    url = data["permalink"] || time.getlocal("+09:00").strftime("/blog/%Y/%m/%d/#{slug}/")
    doc = docs.fetch(url)
    expect(url, doc.at_css("h2.title").text, data.fetch("title"))
    expect(url, doc.at_css("html")["lang"], data.fetch("lang", CONFIG["lang"]))
    expect(url, Time.iso8601(doc.at_css("time")["datetime"]), time)
    url
  end
  expect("post paths", posts.sort, expected.sort)
  # Preserve Jekyll's tie order for articles with the same timestamp.
  archive = docs.fetch("/archives/").css(".archives h3 a").map { |a| a["href"] }
  expect("archive membership", archive.sort, posts.sort)
  timestamp = ->(p) { Time.iso8601(docs[p].at_css("time")["datetime"]) }
  expect("archive dates", archive.map(&timestamp), posts.map(&timestamp))
  expect("alternate archive", docs.fetch("/blog/archives/").css(".archives h3 a").map { |a| a["href"] }, archive)
  pages = archive.each_slice(SIZE).to_a
  pages.each_with_index do |slice, i|
    (i.zero? ? %w[/ /blog/] : [page_url(i + 1)]).each do |path|
      list = docs.fetch(path)
      expect(path, list.css("h2.title a").map { |a| a["href"] }, slice)
      expect("#{path} prev", list.at_css("#pagenavi .prev")&.[]("href"), i.zero? ? nil : page_url(i))
      expect("#{path} next", list.at_css("#pagenavi .next")&.[]("href"), pages[i+1] && page_url(i+2))
    end
  end
  check_xml(site, docs, archive)
  refs = check_refs(site, docs)
  puts "#{docs.size} pages, #{posts.size} posts, #{pages.map(&:size)}, #{refs} internal references, #{files(site).size} files"
  [docs, archive]
end

def exercise_new_posts(temp, original)
  # Use an isolated source and destination. Never create test posts in the checkout.
  src = temp / "fixture"
  src.mkdir
  %w[_config.yml _posts _data _layouts _includes about archives blog contact images
     stylesheets assets favicon.png index.html robots.txt atom.xml sitemap.xml].each do |name|
    FileUtils.cp_r(ROOT / name, src)
  end
  now = Time.now.getlocal("+09:00") - 1
  n = SIZE - original.size % SIZE + 1
  urls = []
  n.times do |i|
    stamp = now - i
    slug = "gigo-check-#{i}"
    urls << stamp.strftime("/blog/%Y/%m/%d/#{slug}/")
    (src / "_posts" / stamp.strftime("%Y-%m-%d-#{slug}.md")).write(<<~MD)
      ---
      layout: post
      title: "日本語の検証 & GIGO #{i}"
      date: "#{stamp.iso8601}"
      lang: ja
      ---
      「こんにちは、世界！」と `Swift` の表示を確認します。

      [記事一覧](/archives/)
    MD
    next unless i.zero? || i == n-1
    dest = temp / "test-#{i}"
    build(src, dest)
    docs, archive = validate(dest, src)
    expect("newest posts", archive, urls + original)
    expect("Japanese body", docs.fetch(urls.first).at_css(".entry-content p").text,
           "「こんにちは、世界！」と Swift の表示を確認します。")
    feed = xml(dest, "atom.xml", "http://www.w3.org/2005/Atom")
    raise "Japanese feed" unless feed.at_xpath("/feed/entry/content").text.include?("こんにちは、世界！")
  end
end

Dir.mktmpdir("gigo-check-") do |dir|
  temp = Pathname.new(dir).realpath
  site = temp / "build"
  build(ROOT, site)
  docs, posts = validate(site, ROOT)
  if MIGRATION
    original = JSON.parse((ROOT / "_migration/baseline.json").read).fetch("posts").map { |p| p["path"] }
    expect("2014 URLs", docs.keys.sort, (original + FIXED + (2..4).map { |i| page_url(i) }).sort)
    system("bundle", "exec", "ruby", "tools/verify_site.rb", site.to_s, exception: true)
    second = temp / "rebuild"
    build(ROOT, second)
    expect("build hashes", manifest(second), manifest(site))
    puts "Reproducible migration build: #{files(site).size} identical files"
  end
  exercise_new_posts(temp, posts)
end
