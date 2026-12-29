# Run with bundle exec ruby tools/verify_site.rb [destination] after jekyll build.
require "digest"
require "json"
require "nokogiri"
require "pathname"

ROOT = Pathname.new(__dir__).parent
site = Pathname.new(ARGV.fetch(0, ROOT.join("_site").to_s))
baseline = JSON.parse(ROOT.join("_migration/baseline.json").read)
posts = baseline.fetch("posts")

def check(label, actual, expected)
  return if actual == expected

  raise "#{label}: got #{actual.inspect[0, 250]}, expected #{expected.inspect[0, 250]}"
end

def document(file)
  Nokogiri::HTML(file.binread, nil, "UTF-8")
end

# Ignore highlighting wrappers, but retain code positions and all inline markup.
def signature(node)
  return node.text if node.text?
  return :block if node.matches?("figure.code, div.highlighter-rouge, pre")

  children = node.children.reject do |c|
    c.text? && c.text.strip.empty? && %w[div blockquote].include?(node.name)
  end
  [node.name, node["href"], children.map { |c| signature(c) }]
end

paths = site.glob("blog/2014/**/index.html").map do |file|
  "/#{file.dirname.relative_path_from(site)}/"
end
check("URLs", paths.sort, posts.map { |p| p["path"] }.sort)
check("posts", paths.size, 36)
%w[_migration tools vendor Gemfile Gemfile.lock .nojekyl].each do |path|
  raise "published #{path}" if site.join(path).exist?
end

counts = Hash.new(0)
posts.each do |post|
  path = post.fetch("path")
  file = path.delete_prefix("/") + "index.html"
  src = document(ROOT.join(file)).at_css(".entry-content")
  doc = document(site.join(file))
  check(path, doc.at_css("html")["lang"], "en")
  check(path, doc.at_css("article h2.title").text, post["title"])
  check(path, doc.at_css("time")["datetime"], post["published_at"])
  check(path, doc.at_css("link[rel=canonical]")["href"], "https://takaakik.github.io" + path)
  body = doc.at_css(".entry-content")
  codes = body.css("pre code")
  check(path, codes.size, post["blocks"].size)
  codes.zip(post["blocks"]).each do |code, ref|
    gutter = code.ancestors("figure.code").first.at_css(".line-numbers")
    check("#{path} gutter #{ref['index']}", gutter.text.lines.map(&:chomp),
          (1..code.text.lines.count).map(&:to_s))
    label = "#{path} block #{ref['index']}"
    check(label, Digest::SHA256.hexdigest(code.text), ref["sha256"])
    check(label, code.text, ref["content"])
  end
  check("#{path} body", signature(body), signature(src))
  %w[p h2 a em blockquote].push("pre code", "p code", "div.highlighter-rouge").each do |selector|
    counts[selector] += body.css(selector).size
  end
end
check("blocks", counts["pre code"], 63)
check("Rouge", counts["div.highlighter-rouge"], 62)
baseline.fetch("images").each do |image|
  file = site.join(image.fetch("path").delete_prefix("/"))
  check(file.to_s, Digest::SHA256.file(file).hexdigest, image.fetch("sha256"))
  counts["images"] += 1
end
puts "#{paths.size} posts verified: #{counts}"
