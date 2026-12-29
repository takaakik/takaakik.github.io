"""Run from anywhere with Python 3.9+. --sample tests three posts in memory.
Default writes only missing posts. --check verifies existing files.
Rendering verification uses macOS libcmark-gfm (or CMARK_LIB)."""
import argparse
import ctypes
from collections import Counter
from hashlib import sha256
import html
import json
import os
from pathlib import Path
import re
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
BASE = json.loads((ROOT / "_migration/baseline.json").read_text(encoding="utf8"))
SAMPLES = {"chapter-2-objective-c-in-swift-part1", "stop-over-strong-and-weak-reference-in-php",
           "chapter-6-view-controllers-part4-in-objective-c"}
stats = Counter()


def equal(actual, expected, label):
    if actual != expected:
        raise ValueError(f"{label}: {actual!r} != {expected!r}")


def parse(fragment):
    # Keep XML's structural delimiters escaped until the parser decodes them.
    fragment = re.sub(r"&([a-zA-Z]+);", lambda m: f"&#{ord(html.unescape(m[0]))};", fragment)
    return ET.fromstring("<root>" + fragment + "</root>")


def source(post):
    s = (ROOT / post["path"].strip("/") / "index.html").read_text(encoding="utf8")
    title = re.search(r'<h2 class="title">(.*?)</h2>', s)[1]
    equal(html.unescape(title), post["title"], "title")
    equal(re.search(r'<time datetime="([^"]+)"', s)[1], post["published_at"], "date")
    fragment = s.split('<div class="entry-content">')[1].split('</article>')[0]
    tree = parse(fragment.rsplit("</div>", 1)[0])
    for fig in tree.findall("figure"):
        code = fig.find(".//td[@class='code']/pre/code")
        value = "".join(code.itertext())
        tail = fig.tail
        fig.clear()
        fig.tag, fig.tail = "pre", tail
        ET.SubElement(fig, "code").text = value
    return tree


def language(code):
    # Reviewed snippets: logs, diagnostics and example output are plain text.
    start = code.lstrip()
    if start.startswith(("Backpack ()", "Constructing Backpack", "'NSNumber'", "2014-06-19 ")):
        return "text"
    if start.startswith(("#import", "'A' + arc4random", "- (BOOL)")):
        return "objective-c"
    if start.startswith("<?php"):
        return "php"
    if start.startswith(("class ", "import ", "extension ", "SwiftBNRItem.swift", "var ", "let ")):
        return "swift"
    raise ValueError(f"Unreviewed snippet: {start[:60]}")


def inline(node):
    out = node.text or ""
    for child in node:
        text = child.text
        if child.tag == "a":
            url = child.attrib["href"]
            if "]" in url:
                out += f'<a href="{html.escape(url)}">{html.escape(text)}</a>'
            else:
                out += f"[{text}]({url})"
        elif child.tag == "code":
            out += f"`{text}`"
        elif child.tag == "em":
            out += f"*{text}*"
        else:
            raise ValueError(child.tag)
        out += child.tail or ""
    return out


def block(node):
    if node.tag == "pre":
        code = node.find("code").text
        lang = language(code)
        if not code.endswith("\n"):
            return f'<pre><code class="language-{lang}">{html.escape(code, quote=False)}</code></pre>'
        return f"```{lang}\n{code}```"
    if node.tag == "blockquote":
        return "> " + inline(node.find("p"))
    return {"p": "", "h2": "## "}[node.tag] + inline(node)


def signature(node):
    # Compare exact block and inline text, links, order and whitespace within prose.
    container = node.tag in ("root", "blockquote", "pre")
    def clean(value):
        return "" if container and not (value or "").strip() else value or ""
    return (node.tag, node.get("href"), clean(node.text),
            [(signature(c), clean(c.tail)) for c in node])


def render(md):
    lib = ctypes.CDLL(os.environ.get("CMARK_LIB", "/usr/lib/libcmark-gfm.dylib"))
    fn = lib.cmark_markdown_to_html
    fn.argtypes = [ctypes.c_char_p, ctypes.c_size_t, ctypes.c_int]
    fn.restype = ctypes.c_void_p
    buf = md.encode()
    ptr = fn(buf, len(buf), 1 << 17)  # retain raw HTML for comparison, no execution
    if not ptr:
        raise ValueError("cmark failed")
    try:
        return parse(ctypes.string_at(ptr).decode())
    finally:
        ctypes.CDLL(None).free(ctypes.c_void_p(ptr))


def verify(data, meta, tree, post):
    first, header, body = data.split("---\n", 2)
    equal(first, "", "front matter start")
    fields = dict(line.split(": ", 1) for line in header.splitlines())
    equal({k: json.loads(v) for k, v in fields.items()}, meta, "metadata")
    result = render(body)
    codes = result.findall("pre/code")
    equal(len(codes), len(post["blocks"]), "block count")
    for i, (code, ref) in enumerate(zip(codes, post["blocks"]), 1):
        equal(i, ref["index"], "order")
        equal(sha256(code.text.encode()).hexdigest(), ref["sha256"], f"SHA-256 block {i}")
        equal(code.text, ref["content"], f"content block {i}")
        lang = language(code.text)
        equal(code.get("class"), "language-" + lang, f"language block {i}")
        stats[lang] += 1
    equal(signature(result), signature(tree), "body")
    stats.update(n.tag for n in result.iter())
    stats["inline"] += len(result.findall(".//p/code"))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    modes = parser.add_mutually_exclusive_group()
    modes.add_argument("--sample", action="store_true")
    modes.add_argument("--check", action="store_true")
    args = parser.parse_args()
    pending = {}
    posts = BASE["posts"]
    equal({"/"+str(f.parent.relative_to(ROOT))+"/" for f in ROOT.glob("blog/2014/*/*/*/index.html")},
          {p["path"] for p in posts}, "paths")
    for post in posts:
        slug = post["path"].split("/")[-2]
        if args.sample and slug not in SAMPLES:
            continue
        path = ROOT / "_posts" / f"{post['published_at'][:10]}-{slug}.md"
        try:
            tree = source(post)
            meta = dict(layout="post", title=post["title"], date=post["published_at"],
                        lang="en", permalink=post["path"])
            header = "".join(f"{k}: {json.dumps(v, ensure_ascii=False)}\n" for k,v in meta.items())
            data = "---\n" + header + "---\n\n" + "\n\n".join(map(block, tree)) + "\n"
            if not args.sample and (args.check or path.exists()):
                equal(path.read_bytes(), data.encode(), "existing file differs, refusing overwrite")
            verify(data, meta, tree, post)
            pending[path] = data
        except Exception as exc:
            raise ValueError(f"{slug}: {exc}") from exc
    equal(len(pending), 3 if args.sample else 36, "articles")
    if not args.sample:
        equal(stats["pre"], 63, "code blocks")
        if not args.check:
            (ROOT / "_posts").mkdir(exist_ok=True)
            for path, data in pending.items():
                if not path.exists():
                    with path.open("xb") as file:
                        file.write(data.encode())
    print(len(pending), "verified:", dict(stats))


if __name__ == "__main__":
    main()
