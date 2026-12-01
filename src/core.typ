// The site bundler (`site`): every page, feed, sitemap, stylesheet and asset of a bundle.
// It brings no design; a preset (`preset.typ`) does.

#import "config.typ": site-config
#import "i18n.typ": assert-complete-translations, resolve-page-langs
#import "labels.typ": check-labels, check-symbols, ui-label
#import "pages.typ": (
  backlinks, emit-bundle-asset, extract-first-h1, extract-mounts, extract-raw-files, file, mount, page-asset,
  query-doc-tr-codes, query-pages, resolve-core-mount, transform-mounts, webpage,
)
#import "paths.typ": (
  canonical-page-url, emit-doc-marker, join-path, rel-href, rel-root, relative-typ-path, source-path-for,
  unwrap-typ-path, with-html-headings, with-smart-refs,
)
#import "seo.typ": atom-xml, rss-xml, sitemap-xml
#import "shell.typ": render-core-shell, render-site-nav, render-top-bar, with-html-math
#import "text.typ": short-hash
#import "blog/theme.typ": theme-default

/// Generic, unopinionated static site bundler (`#show: site.with(...)`).
///
/// Compile a pure-Typst project into a static site bundle: `index.html`, mounted
/// subpages, your own stylesheets, static files, `404.html`, `sitemap.xml`,
/// optional RSS/Atom feeds, and Tadi Web `.typ` source files. `robots.txt` and
/// `llms.txt` are copied from your files only when you pass `robots`/`llms`.
///
/// Ships no JavaScript, and no CSS beyond the top bar (`topbar-css`) and the language
/// switcher (`i18n-css`), so the site looks like what you pass in `stylesheets`. For the batteries-included monochrome blog instead, use
/// `blog.site` from the `blog` module.
/// -> content
#let site(
  /// Site title (`auto` infers from the first `= ...` heading in `body`, or pass any `str` / rich `content`).
  /// -> auto | content | str
  title: auto,
  /// Short site description for `<meta name="description">` and feed subtitles.
  /// -> content | str | none
  description: none,
  /// Canonical site origin URL (without trailing slash) for canonical links, `sitemap.xml`, and feeds.
  /// -> str
  url: "https://example.com",
  /// Default site author.
  /// -> content | str | none
  author: none,
  /// Default site language (`"en"` or `("en", "de")`).
  /// -> str | array
  lang: "en",
  /// Optional `hreflang` alternate URLs for the site root (`(de: "/de/")`).
  /// -> dictionary | array | none
  alternates: none,
  /// Stylesheets to emit and link (`path("styles.css")` or `(path: "styles.css", data: ..., href?: ..., label?: ...)`).
  /// -> array
  stylesheets: (),
  /// Optional site favicon (`path("assets/favicon.svg")` or `(path: "favicon.svg", data: ...)`).
  /// -> path | dictionary | none
  favicon: none,
  /// Additional static files `(path: "robots.txt", data: ..., label: none)` copied into the bundle root.
  /// -> array
  assets: (),
  /// Capability `path("site.typ")` (or `str`) of the root entrypoint so Tadi Web source view can emit `/site.typ`.
  /// -> path | str | none
  src: none,
  /// Co-emit sibling `.typ` plaintext source files (`/site.typ`, `/<route>.typ`) and render a top-right link (`true` uses `".typ"`, `false` disables, or pass custom label `str`).
  /// -> bool | str
  expose-source: true,
  /// Emit `404.html` (`true` emits a minimal root-relative 404 page, or pass custom `content`).
  /// -> bool | content
  not-found-page: true,
  /// Output path for the XML sitemap (`"sitemap.xml"`), or `none` to disable sitemap generation.
  /// -> str | none
  sitemap-path: "sitemap.xml",
  /// `robots.txt`. `path(...)` copies your file into the bundle root; `none` emits no file.
  /// -> path | none
  robots: none,
  /// `llms.txt`, a curated Markdown index for language models (`https://llmstxt.org`).
  /// `path(...)` copies your file into the bundle root; `none` emits no file.
  /// -> path | none
  llms: none,
  /// Output path for the RSS 2.0 feed (e.g. `"rss.xml"`), or `none` to omit RSS on non-blog sites.
  /// -> str | none
  rss-path: none,
  /// Output path for the Atom 1.0 feed (e.g. `"atom.xml"`), or `none` to omit Atom on non-blog sites.
  /// -> str | none
  atom-path: none,
  /// Feed payload mode (`"summary"` for compact descriptions or `"full"` for full semantic HTML).
  /// -> str
  feed-content: "summary",
  /// Optional RFC 4151 feed `<id>` minting date (`auto` derives from earliest post).
  /// -> auto | datetime
  feed-epoch: auto,
  /// Append `§` hover permalinks on section headings (`h2`–`h6`) across pages.
  /// -> bool
  heading-permalinks: false,
  /// Render compile-time backlinks footers across pages/posts by default.
  /// -> bool
  backlinks: false,
  /// Emit OpenGraph `<meta property="og:*">` tags across pages/posts by default.
  /// -> bool
  open-graph: false,
  /// Emit Google Scholar Highwire `<meta name="citation_*">` tags on articles by default.
  /// -> bool
  scholar-meta: false,
  /// Wrap the root `index.html` body inside `<main>` (`false` lets `body` emit `<header>`/`<main>`/`<footer>` directly, like `apex`).
  /// -> bool
  wrap-main: true,
  /// Additional `<head>` elements for every page: content, or a function that gets the page
  /// (`kind`, `title`, `path`, `url`, `lang`, `description`, `author`, `created`,
  /// `modified`, `tags`) and returns content.
  /// -> content | function | none
  head: none,
  /// The words thyme writes itself, for every language (`(author: "By")`) or for one
  /// (`(de: (author: "Von"))`). Keys: `default-labels` in `src/labels.typ`.
  /// -> dictionary
  labels: (:),
  /// Symbols: `permalink`, `note`, `tag`, `title-separator`, `attribution`, `language-separator`.
  /// -> dictionary
  symbols: (:),
  /// How dates read: `auto` (ISO), a `datetime.display` pattern, one per language
  /// (`(de: "[day].[month].[year]")`) or a function `(date, lang) => content`.
  /// -> auto | str | dictionary | function
  date-format: auto,
  /// Reading speed in words per minute.
  /// -> int
  wpm: 200,
  /// Add `?v=<hash>` to the links of `stylesheets`, so a changed file is never read from cache.
  /// -> bool
  cache-hash: true,
  /// The few rules for the top bar and the heading permalinks, the only CSS the core has.
  /// They sit in `@layer thyme`, so any rule of yours wins; `false` drops them.
  /// -> bool
  topbar-css: true,
  /// CSS of the language switcher, on pages in several languages. Without it the site has to
  /// hide the languages that are not chosen.
  /// -> bool
  i18n-css: true,
  /// Extra preset-specific options forwarded when `preset != none` (and internal preset hooks).
  /// -> any
  ..extra,
  /// Root homepage markup and `#mount(path(...))` / `#file(...)` declarations.
  /// -> content
  body,
) = {
  let ext = extra.named()
  check-labels(labels)
  check-symbols(symbols)

  // Internal preset composition hooks (used by `blog.site` so bundle assembly lives in one place)
  let shell-hook = ext.at("_shell-fn", default: none)
  let not-found-hook = ext.at("_not-found-fn", default: none)
  let mount-card-hook = ext.at("_mount-card-fn", default: none)
  let default-route-hook = ext.at("_default-route-fn", default: none)
  let extra-docs-hook = ext.at("_extra-docs-fn", default: none)
  let feed-collection = ext.at("_feed-collection", default: none)
  let paged-fallback-hook = ext.at("_paged-fallback-fn", default: none)
  let default-title = ext.at("_default-title", default: [Site])

  let h1 = extract-first-h1(body)
  let resolved-title = if title != auto {
    title
  } else if h1 != none {
    h1
  } else {
    default-title
  }
  let emit-auto-h1 = (
    h1 == none and wrap-main and resolved-title != none and (title != auto or shell-hook != none)
  )
  let home-langs = resolve-page-langs(lang, default-lang: lang, scan-nodes: (
    resolved-title,
    description,
    body,
  ))
  let source-label = if expose-source == false or expose-source == none {
    none
  } else if expose-source == true {
    ".typ"
  } else {
    str(expose-source)
  }
  let site-typ-path = if type(src) == path { unwrap-typ-path(src) } else {
    none
  }
  let root-raw-source = if source-label != none and src != none {
    if type(src) == path { read(src) } else { str(src) }
  } else {
    none
  }

  // Normalize stylesheets (`path("styles.css")` or `(path: ..., data: ..., href?: ..., label?: ...)`)
  let versioned(out-p, data) = if cache-hash { out-p + "?v=" + short-hash(data) } else { out-p }
  let norm-sheets = stylesheets.map(s => {
    if type(s) == path {
      let rel = relative-typ-path(unwrap-typ-path(s), site-path: site-typ-path)
      let out-p = if rel != none { rel } else { "styles.css" }
      let data = read(s, encoding: none)
      (path: out-p, href: versioned(out-p, data), data: data, label: none)
    } else if type(s) == dictionary {
      let out-p = str(s.path).trim("/")
      let data = if type(s.data) == path { read(s.data, encoding: none) } else { s.data }
      (
        path: out-p,
        href: if "href" in s { str(s.href).trim("/") } else { versioned(out-p, data) },
        data: data,
        label: s.at("label", default: none),
      )
    } else {
      panic(
        "`stylesheets` entries must be `path(...)` or `(path: ..., data: ...)` dictionaries.",
      )
    }
  })
  let sheet-hrefs = norm-sheets.map(s => s.href)

  // Normalize optional favicon
  let norm-fav = if favicon == none {
    none
  } else if type(favicon) == path {
    let rel = relative-typ-path(
      unwrap-typ-path(favicon),
      site-path: site-typ-path,
    )
    let out-p = if rel != none { rel } else { "favicon.svg" }
    (
      path: out-p,
      data: read(favicon, encoding: none),
      mime: if out-p.ends-with(".svg") { "image/svg+xml" } else { none },
    )
  } else if type(favicon) == dictionary {
    let out-p = str(favicon.path).trim("/")
    (
      path: out-p,
      data: if type(favicon.data) == path {
        read(favicon.data, encoding: none)
      } else { favicon.data },
      mime: favicon.at("type", default: if out-p.ends-with(".svg") {
        "image/svg+xml"
      } else { none }),
    )
  } else {
    none
  }

  // `site()` emits the mounted pages and the built-in 404 itself, so it needs the same
  // resolved theme `webpage()` derives: a preset (e.g. `blog`) supplies it through
  // `_preset-config`, a plain core site keeps `theme-default`.
  let shell-theme = if ext.at("_preset-config", default: none) != none {
    ext.at("_preset-config").at("theme", default: theme-default)
  } else {
    theme-default
  }
  let site-config = (
    title: resolved-title,
    description: description,
    url: url,
    author: author,
    lang: lang,
    stylesheet-paths: sheet-hrefs,
    favicon-href: if norm-fav != none { norm-fav.path } else { none },
    favicon-type: if norm-fav != none { norm-fav.mime } else { none },
    source-label: source-label,
    rss-path: rss-path,
    atom-path: atom-path,
    sitemap-path: sitemap-path,
    heading-permalinks: heading-permalinks,
    backlinks: backlinks,
    open-graph: open-graph,
    scholar-meta: scholar-meta,
    head: head,
    labels: labels,
    symbols: symbols,
    date-format: date-format,
    wpm: wpm,
    topbar-css: topbar-css,
    i18n-css: i18n-css,
    // A preset (e.g. `blog`) contributes extra keys and its own top-bar styling.
    is-preset: ext.at("_preset-config", default: none) != none,
    ..ext.at("_preset-config", default: (:)),
  )
  [#metadata(site-config)<site-config>]

  let body-mounts = extract-mounts(body)
  let body-raw-files = extract-raw-files(body)
  let clean-home-body = transform-mounts(body, if mount-card-hook != none {
    mount-card-hook
  } else { _ => [] })

  context {
    let pre-mount-els = query(selector(metadata).before(here())).filter(el => (
      type(el.value) == dictionary and el.value.at("thyme-mounted", default: false)
    ))
    let pre-raw-els = query(selector(metadata).before(here())).filter(el => (
      type(el.value) == dictionary and el.value.at("thyme-raw-file", default: false)
    ))
    let all-mounts = (
      pre-mount-els.map(el => (
        el: el,
        val: el.value,
        lbl: el.at("label", default: none),
      ))
        + body-mounts
    ).map(rec => resolve-core-mount(
      rec,
      site-typ-path: site-typ-path,
      default-route-fn: default-route-hook,
    ))
    let all-raw-files = (
      pre-raw-els.map(el => (val: el.value, lbl: el.at("label", default: none))) + body-raw-files
    )

    // Build `<thyme-source-map>` mapping `doc-path -> sibling .typ asset path`
    let src-map = (:)
    if source-label != none {
      if root-raw-source != none {
        src-map.insert("index.html", source-path-for("index.html"))
      }
      for m in all-mounts {
        if m.raw-source != none {
          src-map.insert(m.path, source-path-for(m.path))
        }
      }
    }
    [#metadata(src-map)<thyme-source-map>]

    // `document()` and bundle assets only exist in the `bundle` target. In `html` mode
    // (single-page preview, `typst compile --format html`) fall back to rendering the
    // home page inline so the site still previews instead of disappearing.
    //
    // The inline shell builds `html.*` elements, so it must run only when the target is
    // `html`. `paged` is not `html`: `png`, `svg` and `pdf` output falls through to the
    // paged preview below, which needs no `html` module. Some embedders (notably the
    // Typst Universe package checker) compile with the HTML feature disabled, so an
    // `html.*` call in paged mode fails with `unknown variable: html`.
    let single-page = target() == "html"
    let home-src-href = if root-raw-source != none { "site.typ" } else { none }

    let home-doc-content = {
      emit-doc-marker("index.html", <site>)
      context {
        let site-docs = query(<site>)
        let home-doc = if site-docs.len() > 0 { site-docs.first() } else {
          none
        }
        let eff-home-langs = resolve-page-langs(
          lang,
          default-lang: lang,
          scan-nodes: (resolved-title, description, body),
          queried-codes: query-doc-tr-codes(home-doc),
        )
        assert-complete-translations(
          (resolved-title, description, body),
          eff-home-langs,
        )
        let home-inner = {
          show: with-html-headings.with(
            shift: if emit-auto-h1 { 1 } else { 0 },
            permalinks: heading-permalinks,
          )
          set text(lang: eff-home-langs.first())
          if emit-auto-h1 {
            html.h1(resolved-title)
          }
          clean-home-body
        }
        if shell-hook != none {
          shell-hook(
            title: resolved-title,
            site-title: resolved-title,
            description: description,
            author: author,
            site-url: url,
            doc-path: "index.html",
            langs: eff-home-langs,
            alternates: alternates,
            stylesheet-paths: sheet-hrefs,
            favicon-href: if norm-fav != none { norm-fav.path } else { none },
            favicon-type: if norm-fav != none { norm-fav.mime } else { none },
            source-href: home-src-href,
            source-label: source-label,
            include-feeds: true,
            rss-path: rss-path,
            atom-path: atom-path,
            open-graph: open-graph,
            kind: "home",
            home-inner,
          )
        } else {
          render-core-shell(
            title: resolved-title,
            site-title: resolved-title,
            description: description,
            author: author,
            site-url: url,
            doc-path: "index.html",
            langs: eff-home-langs,
            alternates: alternates,
            stylesheet-paths: sheet-hrefs,
            favicon-href: if norm-fav != none { norm-fav.path } else { none },
            favicon-type: if norm-fav != none { norm-fav.mime } else { none },
            source-href: home-src-href,
            source-label: source-label,
            include-feeds: true,
            rss-path: rss-path,
            atom-path: atom-path,
            open-graph: open-graph,
            kind: "home",
            wrap-main: wrap-main,
            theme-config: if site-config != none {
              site-config.at("theme", default: theme-default)
            } else { theme-default },
            home-inner,
          )
        }
      }
    }

    if (
      target() == "bundle" and not-found-page != false and not-found-page != none
    ) {
      [#document(
        "404.html",
        title: [404],
        {
          emit-doc-marker("404.html", <thyme-not-found>)
          // The server sends this page for any URL, so `<base>` makes its relative links
          // start at the site root.
          context {
            let base-href = {
              let rest = str(url).replace(regex("^[a-z]+://[^/]*"), "").trim("/")
              if rest == "" { "/" } else { "/" + rest + "/" }
            }
            let lang = home-langs.first()
            let args = (
              title: ui-label("not-found-title", lang: lang),
              site-title: resolved-title,
              doc-path: "404.html",
              langs: resolve-page-langs(auto, default-lang: lang, scan-nodes: (not-found-page,)),
              stylesheet-paths: sheet-hrefs,
              favicon-href: if norm-fav != none { norm-fav.path } else { none },
              favicon-type: if norm-fav != none { norm-fav.mime } else { none },
              back-content: html.a(href: "index.html", ui-label("home", lang: lang)),
              base-href: base-href,
              noindex: true,
              kind: "not-found",
            )
            let inner = if type(not-found-page) == content { not-found-page } else {
              html.h1(ui-label("not-found-title", lang: lang))
              html.p(class: "lede", ui-label("not-found", lang: lang))
            }
            if not-found-hook != none {
              not-found-hook(..args, inner)
            } else {
              render-core-shell(
                ..args,
                main-class: "notfound",
                theme-config: shell-theme,
                inner,
              )
            }
          }
        },
      )<thyme-not-found>]
    }

    // Mounted pages become extra bundle documents. In single-page (`html`) mode they
    // are already inlined into the home body by `mount-card-hook` / the paged
    // fallback, and the html target can only carry one `<html>` root anyway.
    for m in (if target() == "bundle" { all-mounts } else { () }) {
      let doc-body = {
        emit-doc-marker(m.path, m.label)
        if m.is-wrapped {
          m.body
        } else {
          context {
            let src-href = if source-label != none and m.raw-source != none {
              rel-href(m.path, source-path-for(m.path))
            } else {
              none
            }
            render-core-shell(
              title: m.title,
              site-title: resolved-title,
              author: author,
              site-url: url,
              doc-path: m.path,
              langs: resolve-page-langs(auto, default-lang: lang, scan-nodes: (
                m.body,
              )),
              stylesheet-paths: sheet-hrefs,
              include-core-topbar-css: shell-hook == none,
              favicon-href: if norm-fav != none { norm-fav.path } else { none },
              favicon-type: if norm-fav != none { norm-fav.mime } else { none },
              source-href: src-href,
              source-label: source-label,
              back-content: html.a(
                href: rel-root(m.path) + "index.html",
                ui-label("home"),
              ),
              open-graph: open-graph,
              theme-config: shell-theme,
              {
                show: with-html-headings.with(
                  shift: 0,
                  permalinks: heading-permalinks,
                )
                m.body
              },
            )
          }
        }
      }
      [#document(m.path, title: m.title, doc-body)#m.label]
      for pa in m.assets {
        emit-bundle-asset(join-path(m.dir, pa.path), pa.data, lbl: pa.at(
          "label",
          default: none,
        ))
      }
    }

    // Preset-generated extra documents (tag archives, `pages:`) are bundle-only.
    if target() == "bundle" and extra-docs-hook != none {
      extra-docs-hook(
        all-mounts: all-mounts,
        resolved-title: resolved-title,
        site-url: url,
        author: author,
        default-lang: home-langs.first(),
        sheet-hrefs: sheet-hrefs,
        favicon-href: if norm-fav != none { norm-fav.path } else { none },
        favicon-type: if norm-fav != none { norm-fav.mime } else { none },
      )
    }

    if target() == "bundle" {
      for s in norm-sheets {
        emit-bundle-asset(s.path, s.data, lbl: s.label)
      }
      if norm-fav != none {
        emit-bundle-asset(norm-fav.path, norm-fav.data)
      }

      let explicit-paths = (
        assets.map(a => str(a.path).trim("/")) + all-raw-files.map(r => r.val.path)
      )
      for a in assets {
        emit-bundle-asset(str(a.path).trim("/"), a.data, lbl: a.at(
          "label",
          default: none,
        ))
      }
      for r in all-raw-files {
        emit-bundle-asset(r.val.path, r.val.data, lbl: r.lbl)
      }

      if root-raw-source != none {
        emit-bundle-asset("site.typ", root-raw-source, lbl: <source>)
      }
      for m in all-mounts {
        if source-label != none and m.raw-source != none {
          emit-bundle-asset(source-path-for(m.path), m.raw-source)
        }
      }
    }

    // Emit the home page: a `<document>` in bundle mode, an inline shell otherwise.
    if target() == "bundle" {
      [#document("index.html", title: resolved-title, home-doc-content)<site>]
    } else if single-page {
      [#metadata(none)<site>]
      home-doc-content
    } else if paged-fallback-hook != none {
      // `png` / `svg` / `pdf` targets: render the paged preview of the site body.
      paged-fallback-hook(
        all-mounts,
        pre-mount-els,
        home-langs.first(),
        emit-auto-h1,
        resolved-title,
        clean-home-body,
      )
    } else {
      set text(lang: home-langs.first())
      show: with-smart-refs
      if emit-auto-h1 {
        heading(level: 1, resolved-title)
      }
      clean-home-body
    }
  }

  // Emit `sitemap.xml` (`<sitemap>`), `rss.xml` (`<rss>`), and `atom.xml` (`<atom>`)
  context {
    if target() == "bundle" {
      let public-pages = query-pages()
      let feed-entries = if feed-collection != none {
        query-pages(collection: feed-collection)
      } else {
        public-pages
      }
      let bundle-label-urls = {
        let m = (:)
        for d in query(document) {
          if d.has("label") and d.path != none {
            m.insert(str(d.label), canonical-page-url(url, d.path))
          }
        }
        for a in query(asset) {
          if a.has("label") and a.path != none {
            m.insert(str(a.label), canonical-page-url(url, a.path))
          }
        }
        m
      }
      if sitemap-path != none {
        let sm-xml = sitemap-xml(
          site-url: url,
          entries: public-pages,
          root-alternates: alternates,
        )
        [#asset(sitemap-path, bytes(sm-xml))<sitemap>]
      }
      // Both files are the author's. They have formats this package would only guess at,
      // so nothing is generated: a `path` is copied, byte for byte, and `none` emits
      // nothing. `robots-txt(...)` is exported for an author who wants a starting point.
      if type(robots) == path {
        [#asset("robots.txt", read(robots, encoding: none))<robots>]
      }
      if type(llms) == path {
        [#asset("llms.txt", read(llms, encoding: none))<llms>]
      }
      if rss-path != none {
        let rss-xml = rss-xml(
          site-title: resolved-title,
          site-subtitle: description,
          site-url: url,
          language: home-langs.first(),
          rss-path: rss-path,
          feed-content: feed-content,
          label-urls: bundle-label-urls,
          labels: labels,
          posts: feed-entries,
        )
        [#asset(rss-path, bytes(rss-xml))<rss>]
      }
      if atom-path != none {
        let atom-xml = atom-xml(
          site-title: resolved-title,
          site-subtitle: description,
          site-url: url,
          author: author,
          atom-path: atom-path,
          feed-content: feed-content,
          feed-epoch: feed-epoch,
          label-urls: bundle-label-urls,
          labels: labels,
          posts: feed-entries,
        )
        [#asset(atom-path, bytes(atom-xml))<atom>]
      }
    }
  }
}
