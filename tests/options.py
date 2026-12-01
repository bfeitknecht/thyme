"""Assertions on the bundle of tests/options/site.typ. Called by `just check`."""

import pathlib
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
    "css/style.css",
    'src: url("../fonts/probe.woff2?v=393e4605") format("woff2");',
    "font-display: optional;",
    "font-display: fallback;",
    "unicode-range: U+0000-00FF;",
    "font-weight: 600 900;",
    'src: local("Georgia");',
    "size-adjust: 101.5%;",
    '--serif: "Probe Serif", "Probe Fallback", "Libertinus Serif", ui-serif, serif;',
)
lacks("css/style.css", "font-display: swap;", '"STIX Two Text"')
if not (base / "fonts/probe.woff2").is_file():
    raise SystemExit("::error::tests/options: a path(...) font is not in the bundle")

# vars, and a post theme that emits only what it changes
has(
    "css/style.css",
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
    "css/style.css",
    "@layer thyme.tokens, thyme.base, thyme.components, thyme.print;",
    "color-scheme: light;",
    ':root:where([data-theme="dark"])',
    "(width <= 60rem)",
    "--section-counter: upper-roman;",
)
lacks(
    "css/style.css",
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
    "<dt>erstellt</dt>",
    '<time datetime="2026-03-01">01.03.2026</time>',
    "8 Min.",
    "@typst",
    "/start</a>",
    "Hinweis</div>",
    "Satz.</span>",
    "Beweis.</div>",
    'aria-label="Link zu diesem Abschnitt">¶',
    "neuer →",
)
has("posts/two/index.html", "<dt>created</dt>", ">02/04/2026</time>", "4 min")
has("index.html", ">02.04.2026</time>", "4 Min.")
has("atom.xml", "Satz.", "Beweis.", "Hinweis.")
has("404.html", '<base href="/sub/">', "Diese Seite gibt es nicht.", 'name="robots"')
lacks("404.html", "canonical")

# ?v= on the site's own stylesheet, and the back label of the tag archive
has("index.html", 'href="site.css?v=')
has("themen/typst/index.html", "/themen</a>")
