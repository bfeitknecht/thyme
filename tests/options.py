"""Assertions on the bundle of tests/options/site.typ. Called by `just check`."""

import pathlib
import re
import sys

base = pathlib.Path(sys.argv[1])


def page(path):
    return (base / path).read_text()


def has(path, *needles):
    text = page(path)
    for needle in needles:
        if needle not in text:
            print(f"::error::tests/options: {needle!r} is not in {path}")
            raise SystemExit(1)


def lacks(path, *needles):
    text = page(path)
    for needle in needles:
        if needle in text:
            print(f"::error::tests/options: {needle!r} is in {path}")
            raise SystemExit(1)


EVERY_PAGE = (
    "index.html",
    "404.html",
    "posts/eins/index.html",
    "themen/index.html",
    "themen/typst/index.html",
)

# head: on every page, with the kind of the page
for path, kind in zip(
    EVERY_PAGE, ("home", "not-found", "post", "tags", "tag"), strict=True
):
    has(
        path,
        f'<meta name="probe-kind" content="{kind}">',
        '<footer class="site-footer">Fuss',
    )

# fonts: display, preload, path(...) faces, fallbacks, stacks
for path in EVERY_PAGE:
    has(
        path,
        'rel="preload" as="font" type="font/woff2" href="/f/CommitMono-400-Regular.woff2"',
    )
has("posts/eins/index.html", 'href="../../fonts/probe.woff2?v=393e4605" crossorigin')
has(
    "assets/look.css",
    'src: url("../fonts/probe.woff2?v=393e4605") format("woff2");',
    "font-display: optional;",
    "font-display: fallback;",
    "unicode-range: U+0000-00FF;",
    "font-weight: 600 900;",
    'src: local("Georgia");',
    "size-adjust: 101.5%;",
    '--serif: "Probe Serif", "Probe Fallback", "Libertinus Serif", ui-serif, serif;',
)
lacks("assets/look.css", "font-display: swap;", '"STIX Two Text"')
if not (base / "fonts/probe.woff2").is_file():
    raise SystemExit("::error::tests/options: a path(...) font is not in the bundle")

# vars, and a post theme that emits only what it changes
has(
    "assets/look.css",
    "--radius: 5pt;",
    "--accent: light-dark(oklch(50% 0.1 20deg), gold);",
)
has(
    "posts/eins/index.html",
    "<style>@layer thyme.tokens {",
    "--bg: light-dark(oklch(90% 0 0), ",
)
has("posts/eins/index.html", "--measure: 70%;")
lacks("posts/eins/index.html", "--fg:", "--serif:")
# a measure in percent moves the sidenotes too
has("posts/eins/index.html", "--measure-ratio: 0.7;")

# stylesheet modules, mode, breakpoint, section numbers
has(
    "assets/look.css",
    "@layer thyme.tokens, thyme.base, thyme.components, thyme.print;",
    "color-scheme: light;",
    ':root:where([data-theme="dark"])',
    "(width <= 60rem)",
    "--section-counter: upper-roman;",
)
lacks(
    "assets/look.css",
    "@layer thyme.print {",
    "@media print",
    "__",
    "prefers-color-scheme",
)
has("index.html", '<meta name="theme-color" content="#f2f2f2">')
lacks("index.html", "prefers-color-scheme")

# labels, symbols, dates, wpm
has(
    "posts/eins/index.html",
    "<title>Eins | Probe</title>",
    "<dt>am</dt>",
    "<dt>DOI</dt><dd>10.1/x</dd>",
    '<time datetime="2026-03-01">01.03.2026</time>',
    "@typst",
    "/start</a>",
    "Hinweis</div>",
    "Satz.</span>",
    "Beweis.</div>",
    'aria-label="Link zu diesem Abschnitt">¶',
    "neuer →",
)
has("posts/two/index.html", ">02/04/2026</time>")
lacks("posts/two/index.html", "<dt>words</dt>")
has("index.html", ">02.04.2026</time>")
# wpm: 1 on the post, so its card has as many minutes as words
if not re.search(
    r'two/index.html">Two</a></h3><span class="reading">(\d\d+) Min.',
    page("index.html"),
):
    raise SystemExit(
        "::error::tests/options: the post's own wpm did not reach its card"
    )
has("atom.xml", "Satz.", "Beweis.", "Hinweis.")
has("404.html", '<base href="/sub/">', "<h1>Weg</h1>", 'name="robots"')
lacks("404.html", "canonical")

# ?v= on the site's own stylesheet, and the back label of the tag archive
has("index.html", 'href="site.css?v=')
has("themen/typst/index.html", "/themen</a>")

# a collection of the blog: route, index, no feed, its own props and class, the copy script
has(
    "n/notiz/index.html",
    "<dt>Wörter</dt>",
    'data-page="post" class="klein"',
    "my copy script",
)
lacks(
    "n/notiz/index.html",
    "<dt>DOI</dt>",
    "blog-post-nav",
    "expressive-code .copy-button')",
)
has("n/index.html", "Notiz</a>", 'data-page="collection"')
lacks("atom.xml", "Notiz")
has("index.html", 'href="n/notiz/index.html"')
lacks("index.html", "my copy script")
if (base / "css").exists():
    raise SystemExit("::error::tests/options: stylesheet-path was ignored")

# a wide diagram keeps its proportions although Typst writes the height of the svg inline
has("assets/look.css", "  max-width: 100%;\n  height: auto !important;")
has("posts/zwei-sprachen/index.html", '<svg style="overflow: visible; width:')

# names of environments switch with the page; in a branch of `tr` there is one
has(
    "posts/zwei-sprachen/index.html",
    '<span class="thyme-tr" lang="de">Satz</span><span class="thyme-tr" lang="en">Theorem</span>',
    '<div class="blog-callout-title">Note</div>',
)
# a tag without a Latin letter has an archive
tag_dirs = [p.name for p in (base / "themen").iterdir() if p.is_dir()]
if sorted(tag_dirs) == ["typst"] or "" in tag_dirs or len(tag_dirs) != 2:
    raise SystemExit(f"::error::tests/options: tag archives are {tag_dirs}")

# long inline code scrolls in its line on a narrow screen; short code is left alone
has(
    "posts/two/index.html",
    '<span class="code-scroll"><code>typst compile --features html,bundle site.typ</code></span>',
    " and <code>short</code>.",
)
has("assets/look.css", ".code-scroll:not(td *, th *)")

# several authors: one of each tag per person, a JSON-LD array, one Atom author each
has(
    "posts/two/index.html",
    '<meta name="author" content="Ada Lovelace"><meta name="author" content="Grace Hopper">',
    '<meta name="citation_author" content="Ada Lovelace"><meta name="citation_author" content="Grace Hopper">',
    '"author":[{"@type":"Person","name":"Ada Lovelace"},{"@type":"Person","name":"Grace Hopper"}]',
    "<dt>authors</dt><dd>Ada Lovelace, Grace Hopper</dd>",
)
atom = (base / "atom.xml").read_text()
if (
    atom.count("<name>Ada Lovelace</name>") != 1
    or atom.count("<name>Grace Hopper</name>") != 1
):
    raise SystemExit("::error::tests/options: atom.xml does not name each author once")

# tr(switch: false): every language, no switcher, and the page keeps one language
has(
    "posts/two/index.html",
    '<span lang="en">Hello</span> / <span lang="de">Hallo</span>',
    '<div lang="fr">',
)
lacks("posts/two/index.html", "thyme-lang-switch", 'class="thyme-tr"')
has("atom.xml", "Hello / Hallo")

# font-files: a preset face from the repository, with a hash
has("assets/look.css", 'src: url("../fonts/CommitMono-700-Italic.woff2?v=393e4605")')
if not (base / "fonts/CommitMono-700-Italic.woff2").is_file():
    raise SystemExit("::error::tests/options: a font-files file is not in the bundle")

# the badge row on a narrow screen, and Mermaid in the theme's serif
has("assets/look.css", "padding-top: var(--code-badge-row);")
