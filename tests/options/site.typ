// Every option that the template and the examples leave at its default. `just check`
// builds this site and asserts what each option did.
#import "@preview/thyme:0.6.0": *
#import blog: *

#show: site.with(
  title: [Probe],
  url: "https://probe.example.org/sub",
  lang: "de",
  src: path("site.typ"),
  stylesheets: (path("site.css"),),
  tags: "themen",
  feed: "full",
  permalinks: true,
  entries: (reading: true),
  pager: true,
  head: page => {
    html.meta(name: "probe-kind", content: page.kind)
    if page.url != none { html.meta(name: "probe-url", content: page.url) }
  },
  labels: (de: (author: "Von"), home: "/start"),
  symbols: (permalink: "¶", tag: "@", separator: " | "),
  dates: (de: "[day].[month].[year]"),
  wpm: 2,
  footer: [Fuss],
  scholar: true,
  schema: true,
  missing: [= Weg],
  copy: "console.log('my copy script')",
  props: ("tags", (key: "created", label: "am"), (label: "DOI", value: [10.1/x])),
  collections: (notizen: (title: [Notizen], dir: "n", index: true, feed: false)),
  stylesheet: ("fonts", "tokens", "base", "components"),
  theme: (
    serif: ("Probe Serif", "Libertinus Serif", "ui-serif"),
    mode: "light",
    breakpoint: "60rem",
    numbering: "I",
    print: "1in",
    fonts: (
      files: (path("CommitMono-700-Italic.woff2"),),
      base: "/f/",
      display: ("Probe Serif": "optional", default: "fallback"),
      preload: ("CommitMono-400-Regular.woff2",),
      faces: theme-default.fonts.faces
        + (
          (
            family: "Probe Serif",
            files: (path("probe.woff2"),),
            preload: true,
            unicode-range: "U+0000-00FF",
          ),
          (family: "Probe Serif", file: "probe-bold.woff2", weight: "600 900"),
        ),
      fallbacks: (
        (
          family: "Probe Fallback",
          fallback-for: "Probe Serif",
          local: "Georgia",
          size-adjust: 101.5%,
        ),
      ),
    ),
    vars: (radius: 5pt, "--accent": (light: oklch(50%, 0.1, 20deg), dark: "gold")),
  ),
)

#post(path("posts/eins.typ")) <eins>
#post(path("posts/two.typ")) <two>
#post(path("posts/notiz.typ")) <notiz>
#post(path("posts/zwei-sprachen.typ")) <zwei>
