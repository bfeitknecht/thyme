// A preset and a site built only on the public names: collections, slots, scripts, images
// and structured data on the plain core. `just check` builds it; `tests/preset.py` asserts.
#import "@preview/thyme:0.5.0": *
#import kit: shell, site-config, site-nav, ui-label

#let plain = preset(
  title: [Plain],
  shell: (..args, body) => shell(..args, html.div(class: "frame", body)),
  stylesheets: ((path: "plain.css", data: "body { max-width: 40rem }"),),
  assets: ((path: "plain.txt", data: "plain"),),
  theme-color: (light: white, dark: black),
  collections: (notes: (index: true, feed: (rss: "notes/rss.xml", atom: "notes/atom.xml"))),
  config: (motto: "From the preset"),
  slots: (
    footer: (data, default) => default(data + (content: [#site-config().motto, #data.kind])),
    entry-card: (data, default) => {
      html.div(class: "preset-card", default(data))
    },
  ),
)

#show: site.with(
  preset: plain,
  title: "Plain site",
  url: "https://plain.example.org",
  authors: "Ada",
  src: path("site.typ"),
  nav: ("/", "/notes/"),
  collections: (
    notes: (title: [All notes]),
    projects: (
      route: (slug, meta) => "work/" + slug + "/index.html",
      list: false,
      feed: true,
      tags: false,
      nav: false,
    ),
  ),
  rss-path: "rss.xml",
  tag-pages: true,
  post-nav: true,
  entries: (level: 2, tags: true, image: true, reading: true, date-format: "[year]"),
  slots: (
    entry-card: (data, default) => html.section(class: "site-card", default(data)),
    top-bar: (data, default) => html.header(class: "bar", default(data)),
    not-found: (data, default) => html.p(class: "lost", "Lost: " + data.message),
  ),
  scripts: (
    path("app.js"),
    "https://cdn.example.org/x.js",
    (path: "m.js", data: "export {}", type: "module"),
  ),
  class: page => "k-" + page.kind,
  open-graph: true,
  image: (src: path("card.png"), alt: "A card"),
  twitter: (site: "@ada"),
  json-ld: (page, default) => default + (probe: page.kind),
  pages: ((slug: "about", title: [About], class: "about-page", body: [= About]),),
)

#mount(path("notes/a.typ")) <a>
#mount(path("notes/b.typ")) <b>
#mount(path("projects/tool.typ")) <tool>
#tag-cloud()
#posts(collection: "projects")
