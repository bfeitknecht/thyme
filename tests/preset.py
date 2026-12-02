"""Assertions on the bundle of tests/preset/site.typ. Called by `just check`."""

import json
import pathlib
import re
import sys
import xml.etree.ElementTree as ET

base = pathlib.Path(sys.argv[1])


def fail(msg):
    print(f"::error::tests/preset: {msg}")
    raise SystemExit(1)


def has(path, *needles):
    text = (base / path).read_text()
    for needle in needles:
        if needle not in text:
            fail(f"{needle!r} is not in {path}")


def lacks(path, *needles):
    text = (base / path).read_text()
    for needle in needles:
        if needle in text:
            fail(f"{needle!r} is in {path}")


# the preset: shell, stylesheet, asset, slots, config, theme-color, and no blog in it
for path in (
    "index.html",
    "404.html",
    "notes/index.html",
    "tags/x/index.html",
    "about/index.html",
):
    has(
        path,
        '<div class="frame">',
        "From the preset, ",
        '<header class="bar">',
        "plain.css?v=",
    )
    has(path, 'content="#ffffff" media="(prefers-color-scheme: light)"', "app.js?v=")
    has(path, 'src="https://cdn.example.org/x.js" defer', 'type="module"')
    lacks(path, "#f2f2f2", "blog-", "@layer thyme.topbar")
has("plain.txt", "plain")
has(
    "index.html",
    '<section class="site-card"><div class="preset-card"><div class="entry">',
)
has("404.html", '<p class="lost">Lost: No such page.')

# collections: routes, cards, index, feeds, tags, older/newer
has("work/tool/index.html", "A tool.")
has("index.html", 'href="notes/a/index.html"', 'href="work/tool/index.html"')
has("notes/index.html", "<h1>All notes</h1>", 'href="../notes/atom.xml"')
has(
    "notes/a/index.html",
    "newer →",
    'href="../b/index.html"',
    'class="k-page wide-note"',
)
lacks("work/tool/index.html", "blog-post-nav")
for feed, n in (("rss.xml", 1), ("notes/rss.xml", 2)):
    items = ET.parse(base / feed).findall(".//item")
    if len(items) != n:
        fail(f"{feed} has {len(items)} items, not {n}")
ET.parse(base / "notes/atom.xml")
if (base / "tags/secret").exists():
    fail("a collection with tags: false is in the tag archives")
has("index.html", '<span class="prop-tag">#secret</span>')

# entry cards
has("index.html", "<h2><a href", '<img src="notes/a/card.png"', ">2026</time>", "1 min")

# images, Twitter, structured data
has("index.html", 'property="og:image" content="https://plain.example.org/card.png"')
has(
    "notes/a/index.html",
    'property="og:image" content="https://plain.example.org/notes/a/card.png"',
)
has(
    "notes/a/index.html",
    'name="twitter:site" content="@ada"',
    'content="summary_large_image"',
)
lacks("404.html", "twitter:", "ld+json")
lacks("work/tool/index.html", "ld+json")
found = re.search(
    r'ld\+json">(.*?)</script>', (base / "notes/a/index.html").read_text()
)
data = json.loads(found.group(1))
if data["name"] != 'Note "A" </script>' or data["probe"] != "page":
    fail(f"structured data is {data}")
has("about/index.html", 'class="k-page about-page"')

# the sitemap has collection indexes and every page, but no 404 and no tag archives
locs = re.findall(r"<loc>([^<]*)</loc>", (base / "sitemap.xml").read_text())
for want in (
    "https://plain.example.org/notes/",
    "https://plain.example.org/work/tool/",
):
    if want not in locs:
        fail(f"{want} is not in sitemap.xml")
for unwanted in ("404", "/tags/"):
    if any(unwanted in loc for loc in locs):
        fail(f"{unwanted} is in sitemap.xml: {locs}")
