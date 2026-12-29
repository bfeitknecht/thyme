# Changelog

All notable changes to this project will be documented in this file.

Versions without a note are on [Typst Universe](https://typst.app/universe/package/thyme).

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Changed

- Tools come from `flake.nix` only, with the fonts STIX Two and Commit Mono. CI uses the flake.
- The justfile has the recipes of the other packages: `build`, `generate`, `test`, `bump`,
  `install` and `publish`. `stage` and `link-pkg` are gone.
- `just release` only tags and pushes. `just generate` builds the manual and the thumbnail.
  `just publish` pushes the package to the fork of `typst/packages`.
- CI checks the package for Typst Universe only on a tag. It tests the minimum Typst version.
- `typos` checks the spelling. typstyle uses a line width of 100.
- The manual reads the version from `typst.toml`.
- `CONTRIBUTING.md` describes the tools and the release procedure.

## [0.6.0] - 2026-12-03

The public names settle here: one word per option, wherever one word is clear. 1.0 follows
when they have held. 0.5.0 was never released; its changes are in this version.

### Changed (breaking)

Renamed options, with the old name gone:

| Before                                                                      | Now                                              |
| --------------------------------------------------------------------------- | ------------------------------------------------ |
| `author`                                                                    | `authors` (a list, or one name)                  |
| `rss-path`, `atom-path`, `sitemap-path`, `feed-content`, `feed-epoch`       | `rss`, `atom`, `sitemap`, `feed`, `epoch`        |
| `tag-pages`, `tags-dir`                                                     | `tags`: the directory of the archives, or `none` |
| `heading-permalinks`, `open-graph`, `scholar-meta`, `json-ld`               | `permalinks`, `opengraph`, `scholar`, `schema`   |
| `expose-source`, `not-found-page`, `wrap-main`, `date-format`, `cache-hash` | `source`, `missing`, `wrap`, `dates`, `hash`     |
| `topbar-css`, `i18n-css`                                                    | `css`                                            |
| `post-nav` (option and function)                                            | `pager`                                          |
| `show-backlinks`, `show-post-nav` on `post` and `webpage`                   | `backlinks`, `pager`                             |
| `post(path:, page-width:, numbered-headings:)`                              | `route`, `width`, `numbered`                     |
| `post(footnotes-as-sidenotes:, citations-as-sidenotes:)`                    | `footnotes`, `citations`                         |
| `copy-button`, `base-stylesheet`                                            | `copy`, `stylesheet`                             |
| `posts(show-summary:)`, `diagram(invert-dark:)`                             | `summary`, `invert`                              |
| `robots-txt(site-url:, sitemap-path:)`                                      | `url`, `sitemap`                                 |
| `preset(theme-color:, topbar-css:, font-preloads:, paged-style:)`           | `tint`, `css`, `preloads`, `style`               |
| `symbols: (title-separator:, language-separator:)`                          | `separator`, `languages`                         |

The theme:

| Before                                                                                             | Now                                                                      |
| -------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------ |
| `paper-light`, `paper-dark` (and every colour)                                                     | `paper: (light:, dark:)`                                                 |
| `serif-fonts`, `sans-fonts`, `mono-fonts`, `math-fonts`                                            | `serif`, `sans`, `mono`, `math`; the `*-tail` keys are gone              |
| `fonts`, `font-fallbacks`, `font-display`, `font-preload`, `font-base`, `font-version`, `font-cdn` | `fonts: (faces:, fallbacks:, display:, preload:, base:, version:, cdn:)` |
| `section-numbering`, `print-margin`, `page-width`, `font-size`                                     | `numbering`, `print`, `width`, `size`                                    |

A dictionary in the theme merges into the default's: `paper: (light: red)` keeps the dark
paper, `fonts: (base: "/fonts/")` keeps the faces.

Removed, because another option says it: `site(theme-color:)` (a preset's `tint`, or
`head`), `home-text` (the `home` label), `pager`'s labels (`older`, `newer`), `zebraw`'s
colour arguments (pass them through), `blog.site(stylesheet-path:, posts-dir:)`
(`collections: (posts: (dir: ...))`), `blog.site(show-reading:)` (`entries: (reading:
true)`), `post(date:, updated:, show-wordcount:)` (`created`, `modified`, `props`),
`theme.font-faces`.

- The monospace stack lost `"Commit Mono"`, which came after DejaVu Sans Mono and was never
  reached.
- Code blocks with a language badge or a copy button have a row for them above the code. A
  long first line ran under them, on a phone in particular (`--code-badge-row`).

### Added

- **Several authors.** `authors` on `site`, `webpage` and `post`: one `<meta name="author">`,
  `citation_author`, `article:author` and Atom `<author>` per person, and a JSON-LD array. The
  row of a post's head is `authors`; its label says "author" for one person.
- **`theme.fonts.files`.** The font files themselves, as `path(...)`: each serves the faces
  whose `file` has its name and goes into the bundle with a `?v=` hash.
- **`tr(..., switch: false)`** shows every language at once, for one bilingual example in a
  page of one language. It adds no language to the page.

### Fixed

- Mermaid diagrams are set in the theme's serif, not Mermaid's Trebuchet. In HTML a diagram is
  an image, which loads no web font, so the reader sees an installed font from the stack.

### Internal

- The stylesheet is plain CSS: rules for either side of the breakpoint are files of their own,
  and Typst writes the media queries, `@page` and the theme's tokens around them.
- About 540 fewer lines of Typst than 0.4.2, with the features above: the feed serializer,
  the `<meta>` tags, cross-references, backlinks, sidenotes and the paged look of a post do
  the same with less.

## [0.4.2] - 2026-12-02

### Fixed

- `sitemap.xml` lists the index pages of collections and mounted files without `webpage`.

## [0.4.1] - 2026-12-02

Not submitted to Typst Universe; its changes reached it with a later version.

### Changed

- Inline code longer than 28 characters scrolls sideways in its line on a narrow screen, with
  a fade at the edge where more of it is (`--code-scroll-fade`). It made the whole page
  scroll sideways. It is in `<span class="code-scroll">`; shorter code is unchanged.

### Fixed

- A diagram wider than the column keeps its proportions. Typst writes the height of the svg
  inline, so `height: auto` did not apply and left blank bands above and below. The same for a
  `figure` with an `html.frame`.
- A post in a collection that the site does not have is an error. It fell out of every list
  and feed. So is a page with the label of a collection's index.
- The names of environments ("Theorem", "Note") switch on a page in several languages, as its
  other labels do.
- A tag without a Latin letter or digit has an archive. It stopped the build.
- `not-found-page: [= Title]` has an `<h1>`; it was an `<h2>`.
- `base-stylesheet` without `"fonts"` does not preload fonts, and takes a single name.
- An `image` that is also in `assets` does not stop the build.

## [0.4.0] - 2026-12-01

Not submitted to Typst Universe; its changes reached it with a later version.

The core owns the mechanism; `blog` is a dictionary of defaults and a shell. The HTML of a
blog looks the same as in 0.3.0.

### Changed (breaking)

- **The core no longer depends on `blog`.** A plain core site has no `theme-color` unless it
  sets `theme-color:`.
- **A misspelled option is an error.** The core took any named argument and ignored it.
- The hooks `_shell-fn`, `_mount-card-fn`, `_default-route-fn`, `_extra-docs-fn` and the
  others are gone; use `preset(...)`.
- `posts(show-summary:)` defaults to `auto` (`entries: (summary: ...)`), and `tag-cloud` has
  no `tags-dir` (it reads the site's).
- A plain page of a blog (`webpage`, or a mounted file) goes through the preset's shell, so
  Mermaid, checklists and the copy button work there too.
- `core.typ` is split into `config`, `shell`, `pages`, `listing` and `core`.

### Added

- **Presets.** `preset(...)` describes a design for `site(preset: ...)`; `blog.blog-preset`
  is one. The module `kit` has what a preset or a slot needs.
- **Collections as data.** `collections: (notes: (index: true, feed: (atom: ...)))`: route,
  cards, index page, feed, tags and older/newer links per collection. `post(collection: ...)`.
- **Slots.** `top-bar`, `article-header`, `entry-card`, `footer` and `not-found` are
  replaceable functions `(data, default) => content`.
- **In the core:** `nav`, `footer`, `pages`, tag archives, `posts`, `tag-cloud`, `post-nav`.
- `<body data-page>`, and `class:` on `site`, `post`, `webpage` and `pages`.
- `props`: which rows the head of a post has, their order and labels, and rows of your own.
- `entries`: heading level, date format, tags and image of entry cards.
- `scripts:`, and a script of your own in place of the copy button's (`copy-button: "..."`).
- `image`, Twitter cards and JSON-LD, with a hook; `image` on `post` and `webpage`.
- `stylesheet-path`.

## [0.3.0] - 2026-12-01

Not submitted to Typst Universe; its changes reached it with a later version.

The defaults look the same: every element of five sites has the same computed style and
position as in 0.2.2, on wide and narrow screens, in light, dark and print.

### Changed (breaking)

- **jsDelivr is opt-in.** Without `theme.font-base`, a site loads no web font unless it sets
  `theme: (font-cdn: true)`, as the template does. Before, every reader's browser asked a CDN.
- **Sub-layers.** The stylesheet is `@layer thyme.tokens`, `thyme.base`, `thyme.components`,
  `thyme.print`. Its print rules have no `!important` any more, so a plain site rule beats
  them too; put a rule that is for the screen only in `@media screen`.
- An unknown `theme` key is an error.
- The language switcher's CSS is in `@layer thyme.i18n`.

### Added

- **Tokens** for what was fixed (`docs/styling.md`): one unit `--space` for all spacing and
  named tokens for the main gaps; leading, tracking and margins per heading level; sidenote
  width, gap and size; rules, focus ring, quote bar and table rules; code blocks; semantic
  colours (`--accent`, `--link`, `--selection`, one per callout); dark-mode filters; motion;
  print.
- **`--measure-ratio`.** Sidenotes and wide blocks follow the width of the column.
- `theme.mode` (`auto`, `"light"`, `"dark"`) and `<html data-theme="...">`.
- `theme.breakpoint`, `theme.section-numbering`, `theme.mermaid`, `theme.print-margin`.
- `base-stylesheet` takes parts: `("fonts", "tokens", "base", "components", "print")`.
- `i18n-css: false`, and `topbar-css: false` for a core site. The core's doc comment said it
  had no CSS.

## [0.2.2] - 2026-12-01

Not submitted to Typst Universe; its changes reached it with a later version.

### Added

- **Fonts as data.** `theme.fonts` is a list of faces (`family`, `files`, `weight`, `style`,
  `display`, `unicode-range`, `preload`, …); STIX Two and Commit Mono are its default. A face
  can load from a URL, from `font-base`, or from a `path(...)` that thyme copies into the
  bundle. `theme.font-display` takes one value or one per family. Preloaded faces
  (`preload: true`, or `theme.font-preload`) are linked on every page.
- **Metric-matched fallbacks.** Until STIX Two and Commit Mono load, the text is set in Times
  New Roman (Liberation Serif) and Menlo (DejaVu Sans Mono), scaled with `size-adjust` and
  `ascent-override` to the same metrics (`theme.font-fallbacks`).
- `theme.serif-tail`, `sans-tail`, `mono-tail`, `math-tail`: the whole CSS font stack.
  `theme.font-cdn: false` never loads from jsDelivr.
- **`theme.vars`** sets any CSS token from Typst, for the site or for one post.
- **Site-wide `head`.** `site(head: ...)` now reaches every page, and takes a function of
  the page.
- **Labels.** `site(labels: ..., symbols: ..., date-format: ..., wpm: ...)` cover every word,
  sign, date and reading time that thyme writes. German and French are built in; a page in
  several languages switches its labels too. A post can set `date-format`.
- `cache-hash`: links to `stylesheets` carry `?v=<hash>`.

### Changed

- `head` was only on `index.html`.
- A post's `theme` emits only the keys it changes, in `@layer thyme`. It was unlayered and
  repeated every colour and font, so it beat the site's own stylesheet.

### Fixed

- Paged output of a site with its own `theme` converges. Sidenotes took one layout pass too
  many, and Typst reported "document did not converge".
- Callouts follow `--radius`.
- The back link of a tag archive shows `tags-dir`.
- `404.html` has the footer and the favicon, and its links work at any URL (`<base>`).

## [0.2.1] - 2026-12-01

### Added

- **Mermaid diagrams.** The `blog` preset renders every `mermaid` code block at compile time with
  `@preview/merman:0.6.0`: Mermaid's grayscale `neutral` theme, placed like `#diagram` (inline
  `<svg>` in HTML, inverted in dark mode, centred in PDF). Edge labels sit on the default paper
  colour. A broken diagram shows a placeholder.
  No client-side JavaScript.

## [0.2.0] - 2026-11-24

### Changed (breaking)

- **Renamed.** `three-line-table` is `booktab`, `grid-table` is `crosstab` (not `grid`: that
  would shadow Typst's `grid` under `#import blog: *`), and the callouts lose their
  suffix: `note-box`, `tip-box`, `warning-box`, `important-box` are `note`, `tip`,
  `warning`, `important`. The class `blog-grid-table` is `blog-crosstab`. No aliases.
- `wide` is documented for pictures and figures. A table needs no `wide`: it stays in the
  text column (inside `wide` it scrolls sideways at its wide width).

### Added

- **Styling without lock-in** (`docs/styling.md`). Every thyme rule sits in
  `@layer thyme`, so a site stylesheet (`stylesheets:`) wins whatever the specificity.
  Design tokens (CSS variables) cover fonts (`--body-font`, `--heading-font`), the type
  scale (`--body-size`, `--body-leading`, `--heading-weight`, `--title-size`,
  `--title-tracking`, `--page-title-size`, `--entry-title-size`), layout (`--page-max`,
  `--page-padding`, `--measure` and their `-narrow` forms, `--topbar-space`), and
  details (`--radius`, `--scroll-fade`, `--section-rule`, `--link-thickness`, `--link-underline`,
  `--code-size`, `--code-bg`, `--code-border`). The defaults keep the current look.
  `blog.site(base-stylesheet: false)` drops thyme's CSS for a site that brings its own.
  The class names in `docs/styling.md` are now part of the stable surface.
- The homepage `<main>` carries `class="home"`, so a stylesheet can address its title.
- **Site footer.** `blog.site(footer: ...)` puts the same `<footer class="site-footer">` at
  the end of every page: homepage, posts, pages and tag archives.

### Changed

- The scroll hint of a wide table is a fade of the table itself at the edge where more
  of it is (a CSS mask that follows the scroll position: right edge at the start, both in
  the middle, left at the end; a fixed right fade where scroll-driven animations are not
  supported). Length: `--scroll-fade` (`3rem`). It was a faint radial shadow.
- An inline code chip no longer breaks across lines (`white-space: nowrap`).

### Fixed

- Code blocks with ten or more lines: from line 10 on, the code no longer shifts one
  column right (the line-number gutter now has a real two-digit minimum width).

## [0.1.4] - 2026-11-24

Not submitted to Typst Universe; its changes reached it with a later version.

### Added

- **Site navigation in the top bar.** `blog.site(nav: ("/", "/posts/", "/tags/"))`
  puts path-style section links (`span.site-nav`) in the top bar of every page in place
  of the `/..` backlink: homepage, posts, pages, tag archives and `404.html`. An entry is a
  site-root path, shown as its own label, or `(href: ..., label: ...)`. The section that
  holds the page is marked `aria-current="page"` (`/` only on the homepage). Hrefs are
  relative, so a bundle still browses from disk; the 404 page keeps them absolute.

### Changed

- A table in `wide` stays in the reading column and scrolls sideways (it spilled into the sidenote margin).

### Fixed

- A folder post `posts/<name>/index.typ` gets the slug `<name>` (URL `/posts/<name>/`), as
  documented, instead of `index`; `<dir>/index.typ` pages route to `<dir>/index.html`. Only
  `<name>/site.typ` was handled.
- A sidenote inside a table cell no longer floats onto the next column; on wide screens it sits under its text.

## [0.1.3] - 2026-11-20

### Changed

- **Entry cards: the reading time sits beside the title, the date alone on the right edge.**
  Title and reading time form one group (`div.entry-title`), so on a narrow screen the
  reading time wraps under the title, never between title and date. The leading `·` is gone.
  Paged output reads `<n> min · <date>` on the right, the date last.

## [0.1.2] - 2026-11-18

### Added

- **Entry cards can show an estimated reading time.** `blog.site(show-reading: true)`
  puts `· <n> min` beside the date on every entry card: homepage `#post(...)` mounts,
  `#posts()` listings, and tag archive pages. The estimate reuses the post's own
  `base-words` + `<thyme-word-hint>` tally and `wpm`, so it always matches the
  `words` / `reading` rows on the post page. The date and the reading time share one
  right-aligned meta group (`span.when`); with no date, the reading time stands alone.

### Changed

- The `.when` meta group on entry cards is a `span` that wraps the `<time>` element
  (it was the class of the `<time>` element itself). Styling is unchanged.

## [0.1.1] - 2026-11-16

### Fixed

- **Wide tables scroll sideways in HTML.** Every table in a `blog` post is wrapped in a
  `.blog-table` scroll container. Before, a narrow screen squeezed the table to fit.
- **Inline code in table cells no longer breaks.** The mobile rule
  `overflow-wrap: anywhere` broke code chips one character per line. Code in cells now
  stays on one line, and the table scrolls.
- **Proof boxes scroll sideways** when their content is wider than the column.
- **Docs no longer say that `robots.txt` is generated.** The `site` doc comment and the
  template sample post now match the behaviour: the file is copied only when you pass
  `robots: path(...)`.

## [0.1.0] - 2026-11-12

First release. Requires Typst 0.15.0 or later.

### The public surface is seven names

Making markup your own is Typst's job. A site writes plain Typst content, and reaches for
`html.elem` when content cannot express what it needs. `thyme` stays out of the way.

- **No HTML builder of its own.** Markup that plain Typst content cannot express goes
  through Typst's typed `html.*` constructors: `html.elem("div", attrs: (class: "note"), body)`.
  Inline math, `@label` references and components interpolate as usual.
- **The surface is `site`, `webpage`, `mount`, `file`, `backlinks`, `tr`, `robots-txt`**,
  plus `blog` for the preset. Everything else is a module-level function: importable, with
  stable module paths, and without a compatibility promise. `docs/api.md` lists what left
  and why.
- **What the engine applies is not exported.** MathML normalisation is applied by the page
  shell, feeds and the sitemap are emitted by `site`, and a page's assets go in its
  `assets:` parameter.

### Core

- **`site(...)` compiles a Typst directory into a static site.** One `typst compile --features html,bundle`
  writes `index.html`, every mounted page, `404.html`, `sitemap.xml`,
  optional RSS 2.0 and Atom 1.0 feeds, and a sibling `.typ` source for each page. No wrapper
  CLI and no client-side JavaScript.
- **Pages are ordinary Typst files.** `webpage(...)` declares one, `mount(path(...))` includes
  it, and `site(...)` reads every declared page to build feeds, sitemaps and backlinks from
  the same data. `backlinks(...)` resolves links across the whole bundle.
- **Headings get stable anchors.** `h1`–`h6` `id`s are collision-free (`-2`/`-3`
  deduplication, a `"section"` fallback), and `heading-permalinks` adds a `§` link.
- **Exported math is normalised.** Automatic delimiters and lone script operators are
  rewritten, so MathML reads correctly to a screen reader and a scraper. The page shell
  applies it, so a site never installs the rule itself.
- **`#tr(...)` gives one URL several languages.** Text switches on a hidden radio control with no
  JavaScript, `set text(lang:)` carries through to paged output, and `alternates` emits
  `hreflang` links in the page and in `sitemap.xml`. A page that declares its languages must
  translate every block: `site` and `blog.post` panic on a missing branch and name the language,
  because a gap is obvious on a two-language page and easy to ship on a six-language one.
- **Feeds, sitemaps and metadata are emitted by `site(...)`.** XML is built through
  [`@preview/syndicate:0.1.0`](https://github.com/bfeitknecht/syndicate), with `feed-content: "summary" | "full"`
  selecting compact descriptions or full semantic HTML. Pages carry
  OpenGraph and Google Scholar Highwire tags.

### Blog preset

- **`blog.site(...)` is a monochrome scholarly blog.** It builds on `site(...)`, so subpages,
  favicon, per-post theme overrides and custom stylesheets still work.
- **The theme is colourless by construction.** `oklch` with zero chroma and `light-dark()`
  covers both schemes, `prefers-reduced-motion` is honoured, and the two-column print layout
  is kept. Stylesheet URLs carry a content hash, so a deploy cannot serve a stale file.
- **Fonts are self-hostable.** STIX Two Text and Math, Helvetica Neue and Commit Mono resolve
  through `font-base` plus `font-version`, with deterministic `@font-face` rules that keep the
  upstream small-caps features.
- **Scholarly furniture.** `@preview/marge` sidenotes, `mcite` margin citations, `/tags/`
  archives with a live tag cloud, `#toc()`, post navigation, and Reader-Mode-safe
  environments for `definition`, `theorem`, `lemma`, `proposition`, `corollary`, `example`,
  `proof`, `remark` and `recipe`.

### Files you provide

- **`robots.txt` and `llms.txt` are copied, never generated.** `robots: path(...)` and
  `llms: path(...)` put your file in the bundle root byte for byte; leave them unset and the
  site carries no such file. The formats belong to their specifications, not to this package.
  `robots-txt(...)` is exported if you want a starting point.

### Tooling

- **`just` runs everything.** `check` compiles the template, both examples and the manual, then
  validates the generated XML, sources, tag cloud, backlinks, accessibility and internal links
  without writing to the tree. `fmt` and `lint` cover formatting. `preview` serves the template
  with live reload.
- **`just release X.Y.Z` cuts a release.** It takes the version, derives the `vX.Y.Z` tag, checks
  it against `typst.toml` and this file, runs the full gate, rebuilds `docs/manual.pdf` and `thumbnail.png`,
  then pushes the commit and the tag together. The tag starts a workflow that publishes the GitHub Release and
  submits the package to Typst Universe.
