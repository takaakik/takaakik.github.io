# Run with bundle exec ruby tools/verify_site.rb [destination] after jekyll build.
require "digest"
require "json"
require "nokogiri"
require "pathname"

ROOT = Pathname.new(__dir__).parent
site = Pathname.new(ARGV.fetch(0, ROOT.join("_site").to_s))
posts = JSON.parse(ROOT.join("_migration/baseline.json").read)["posts"]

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
  check(path, doc.at_css("article h1").text, post["title"])
  check(path, doc.at_css("time")["datetime"], post["published_at"])
  check(path, doc.at_css("link[rel=canonical]")["href"], "https://takaakik.github.io" + path)
  body = doc.at_css(".entry-content")
  codes = body.css("pre code")
  check(path, codes.size, post["blocks"].size)
  codes.zip(post["blocks"]).each do |code, ref|
    label = "#{path} block #{ref['index']}"
    check(label, Digest::SHA256.hexdigest(code.text), ref["sha256"])
    check(label, code.text, ref["content"])
  end
  check("#{path} body", signature(body), signature(src))
  %w[pre p h2 a em blockquote].push("p code", "div.highlighter-rouge").each do |selector|
    counts[selector] += body.css(selector).size
  end
end
check("blocks", counts["pre"], 63)
check("Rouge", counts["div.highlighter-rouge"], 62)
puts "#{paths.size} posts verified: #{counts}"
