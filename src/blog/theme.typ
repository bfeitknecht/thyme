// Perceptual `oklch` monochrome theme tokens, configurable font stacks,
// layout geometry, and content-addressed CSS stylesheet builder for the `blog` preset.

#import "../css.typ": css-hex, css-oklch, css-value, css-vars
#import "../fonts.typ": css-font-stack, font-assets, font-face-css, font-preloads
#import "../text.typ": short-hash

#let stylesheet-asset-path = "css/style.css"

#let _stix-cdn = "https://cdn.jsdelivr.net/gh/stipub/stixfonts@v2.13b171/fonts/static_otf_woff2/"
#let _commit-mono-cdn = "https://cdn.jsdelivr.net/npm/@fontsource/commit-mono@5.2.5/files/commit-mono-"

#let _stix-text(name, weight, style) = (
  family: "STIX Two Text",
  file: "STIXTwoText-" + name + ".woff2",
  cdn: _stix-cdn + "STIXTwoText-" + name + ".woff2",
  weight: weight,
  style: style,
)

#let _commit-mono(name, weight, style) = (
  family: "CommitMono",
  file: "CommitMono-" + str(weight) + "-" + name + ".woff2",
  cdn: _commit-mono-cdn + "latin-" + str(weight) + "-" + style + ".woff2",
  weight: weight,
  style: style,
)

/// The web fonts of the preset: upstream _STIX Two_ (`v2.13b171`) and _Commit Mono_
/// (`v1.143`). The default of `theme.fonts`; a face is emitted when its family is in a stack.
/// -> array
#let default-fonts = (
  _stix-text("Regular", 400, "normal"),
  _stix-text("Italic", 400, "italic"),
  _stix-text("SemiBold", 600, "normal"),
  _stix-text("SemiBoldItalic", 600, "italic"),
  _stix-text("Bold", 700, "normal"),
  _stix-text("BoldItalic", 700, "italic"),
  (
    family: "STIX Two Math",
    file: "STIXTwoMath-Regular.woff2",
    cdn: _stix-cdn + "STIXTwoMath-Regular.woff2",
    weight: 400,
  ),
  _commit-mono("Regular", 400, "normal"),
  _commit-mono("Italic", 400, "italic"),
  _commit-mono("Regular", 700, "normal"),
  _commit-mono("Italic", 700, "italic"),
)

/// Canonical `.woff2` filenames expected under `theme.font-base` when self-hosting.
/// -> array
#let default-woff2-files = default-fonts.map(f => f.file)

// A local font set to the metrics of the web font it stands in for, so that the text does
// not move when the web font arrives. The numbers come from the font files: `size-adjust`
// is the ratio of the mean advance widths over English letter frequencies, the overrides
// are the web font's own ascent and descent divided by it.
#let _fallback(family, locals, weight, style, size, ascent, descent, gap) = (
  family: family + " Fallback",
  fallback-for: family,
  local: locals,
  weight: weight,
  style: style,
  size-adjust: size,
  ascent-override: ascent,
  descent-override: descent,
  line-gap-override: gap,
)
#let _times(weight, style, ..nums) = {
  let face = if weight >= 600 { " Bold" } else { "" } + if style == "italic" { " Italic" } else { "" }
  let ps = if face == "" { "TimesNewRomanPSMT" } else { "TimesNewRomanPS-" + face.replace(" ", "") + "MT" }
  // Liberation Serif has the metrics of Times New Roman.
  _fallback("STIX Two Text", ("Times New Roman" + face, ps, "Liberation Serif" + face), weight, style, ..nums)
}
#let _menlo(weight, style) = {
  let face = if weight >= 700 { "Bold" } else { "" } + if style == "italic" { "Italic" } else { "" }
  let menlo = if face == "" { "Regular" } else { face }
  // DejaVu Sans Mono has the metrics of Menlo, and calls its italics oblique.
  let dejavu = face.replace("Italic", "Oblique")
  _fallback(
    "CommitMono",
    (
      "Menlo " + menlo.replace("BoldItalic", "Bold Italic"),
      "Menlo-" + menlo,
      "DejaVu Sans Mono" + if dejavu != "" { " " + dejavu.replace("BoldOblique", "Bold Oblique") } else { "" },
    ),
    weight,
    style,
    99.66%,
    90.31%,
    20.07%,
    0%,
  )
}

/// Metric-matched local fallbacks for the preset's fonts. The default of `theme.font-fallbacks`.
/// -> array
#let default-font-fallbacks = (
  _times(400, "normal", 105.37%, 72.32%, 22.59%, 23.73%),
  _times(400, "italic", 100.94%, 75.49%, 23.58%, 24.77%),
  _times(600, "normal", 105.78%, 72.03%, 22.5%, 23.63%),
  _times(600, "italic", 105.07%, 72.52%, 22.65%, 23.79%),
  _times(700, "normal", 109.73%, 69.44%, 21.69%, 22.78%),
  _times(700, "italic", 108.88%, 69.98%, 21.86%, 22.96%),
  _menlo(400, "normal"),
  _menlo(400, "italic"),
  _menlo(700, "normal"),
  _menlo(700, "italic"),
)

/// Default perceptual `oklch(L, 0, 0deg)` monochrome palette, unified _STIX Two_ +
/// _Helvetica Neue_ + _Commit Mono_ font stacks, and paged preview geometry.
/// -> dictionary
#let theme-default = (
  paper-light: oklch(96%, 0, 0deg),
  text-light: oklch(21%, 0, 0deg),
  muted-light: oklch(47%, 0, 0deg),
  border-light: oklch(47%, 0, 0deg),
  frame-light: oklch(21%, 0, 0deg),
  surface-1-light: oklch(96%, 0, 0deg),
  surface-2-light: oklch(92%, 0, 0deg),
  paper-dark: oklch(17%, 0, 0deg),
  text-dark: oklch(95%, 0, 0deg),
  muted-dark: oklch(70%, 0, 0deg),
  border-dark: oklch(70%, 0, 0deg),
  frame-dark: oklch(95%, 0, 0deg),
  surface-1-dark: oklch(17%, 0, 0deg),
  surface-2-dark: oklch(27%, 0, 0deg),
  serif-fonts: (
    "STIX Two Text",
    "Libertinus Serif",
  ),
  math-fonts: (
    "STIX Two Math",
    "New Computer Modern Math",
  ),
  sans-fonts: (
    "Helvetica Neue",
    "Helvetica",
    "Arial",
    "DejaVu Sans",
  ),
  mono-fonts: (
    "CommitMono",
    "DejaVu Sans Mono",
  ),
  // The rest of each CSS stack, for HTML only (`*-fonts` is also what paged output uses).
  serif-tail: ("Georgia", "serif"),
  math-tail: ("math",),
  sans-tail: ("sans-serif",),
  mono-tail: ("Commit Mono", "ui-monospace", "monospace"),
  // Web fonts as data (`src/fonts.typ`), and local stand-ins with the same metrics.
  fonts: default-fonts,
  font-fallbacks: default-font-fallbacks,
  // One `font-display` value, or `("STIX Two Text": "optional", default: "swap")`.
  font-display: "swap",
  // File names to preload on every page (or `preload: true` in a face).
  font-preload: (),
  // Where the files of the preset's fonts are: your server (`font-base: "/fonts/"`), or
  // jsDelivr (`font-cdn: true`).
  font-base: none,
  font-version: none,
  font-cdn: true,
  // `auto`: rules from `fonts`. A `str` replaces them all, `none` emits none.
  font-faces: auto,
  // Any CSS custom property: `vars: (measure: "70%", accent: (light: red, dark: blue))`.
  vars: (:),
  page-width: 22cm,
  margin: (
    left: 2.2cm,
    right: 7.4cm,
    top: 2.0cm,
    bottom: 2.2cm,
  ),
  font-size: 10.8pt,
)

/// Merge a user `theme` override dictionary onto `theme-default`.
/// -> dictionary
#let resolve-theme(
  /// Partial theme dictionary overriding any subset of `theme-default` keys.
  /// -> dictionary | none
  overrides,
) = {
  if overrides == none or overrides == (:) {
    theme-default
  } else {
    theme-default + overrides
  }
}

/// The theme here: the site's, with the overrides of the post. Needs `context`.
///
/// A post publishes only its own overrides (`<blog-post-theme>`), which no query changes.
/// Publishing the merged theme would make every reader wait for two queries in a row, and
/// the sidenotes of a paged post then run out of layout passes.
/// -> dictionary
#let active-theme() = {
  let found = query(<site-config>)
  let site = if found.len() > 0 { found.first().value.at("theme", default: none) }
  let base = if site != none { site } else { theme-default }
  let post-themes = query(selector(<blog-post-theme>).before(here()))
  if post-themes.len() > 0 { base + post-themes.last().value } else { base }
}

// Options for `src/fonts.typ` from a resolved theme.
#let _font-opts(t, sheet: stylesheet-asset-path) = (
  base: t.font-base,
  version: t.font-version,
  cdn: t.font-cdn,
  display: t.font-display,
  preload: t.font-preload,
  sheet: sheet,
)

// The faces a theme really uses: the preset's own (they carry a `cdn` URL) and the fallbacks
// only when a stack names them, every face the site adds itself.
#let _used-faces(t) = {
  let names(x) = if type(x) == array { x } else { (x,) }
  let used = names(t.serif-fonts) + names(t.math-fonts) + names(t.sans-fonts) + names(t.mono-fonts)
  let faces = t.fonts.filter(f => "cdn" not in f or f.family in used)
  (faces: faces, fallbacks: t.font-fallbacks.filter(f => f.at("fallback-for", default: none) in used))
}

#let _resolve-font-faces(t, sheet: stylesheet-asset-path) = {
  let ff = t.font-faces
  if ff == none or ff == false {
    ""
  } else if ff != auto and ff != "cdn" {
    str(ff)
  } else {
    let used = _used-faces(t)
    font-face-css(used.faces + used.fallbacks, opts: _font-opts(t, sheet: sheet))
  }
}

/// Fonts the pages of a theme preload, as `(href:, type:)` records.
/// -> array
#let theme-font-preloads(theme) = {
  let t = theme
  if t.font-faces != auto { return () }
  font-preloads(_used-faces(t).faces, opts: _font-opts(t))
}

/// Font files a theme adds to the bundle (faces given as `path(...)`).
/// -> array
#let theme-font-assets(theme) = {
  if theme.font-faces != auto { return () }
  font-assets(_used-faces(theme).faces, opts: _font-opts(theme))
}

#let _stack(t, kind) = css-font-stack(
  t.at(kind + "-fonts"),
  tail: t.at(kind + "-tail"),
  fallbacks: if t.font-faces == auto { t.font-fallbacks } else { () },
)

// Palette: `theme` key (with `-light` / `-dark`) -> CSS custom property.
#let _palette = (
  paper: "--bg",
  text: "--fg",
  muted: "--muted",
  border: "--line",
  frame: "--frame",
  surface-1: "--surface-1",
  surface-2: "--surface-2",
)

/// Render `src/blog/style.css` substituting all `oklch(...)` palette tokens,
/// `--serif` / `--math` / `--sans` / `--mono` font stacks, and `@font-face` declarations from `theme`.
/// -> str
#let stylesheet-css(
  /// Theme dictionary (`theme-default` or user overrides).
  /// -> dictionary
  theme: theme-default,
) = {
  let t = resolve-theme(theme)
  let token-map = (
    "__FONT_FACES__": _resolve-font-faces(t),
    "__FONT_SERIF__": _stack(t, "serif"),
    "__FONT_MATH__": _stack(t, "math"),
    "__FONT_SANS__": _stack(t, "sans"),
    "__FONT_MONO__": _stack(t, "mono"),
    "__VARS__": if t.vars.len() > 0 { ":root {
" + css-vars(t.vars) + "
}" } else { "" },
    "__BG_LIGHT__": css-oklch(t.paper-light),
    "__FG_LIGHT__": css-oklch(t.text-light),
    "__MUTED_LIGHT__": css-oklch(t.muted-light),
    "__LINE_LIGHT__": css-oklch(t.border-light),
    "__FRAME_LIGHT__": css-oklch(t.frame-light),
    "__SURF1_LIGHT__": css-oklch(t.surface-1-light),
    "__SURF2_LIGHT__": css-oklch(t.surface-2-light),
    "__BG_DARK__": css-oklch(t.paper-dark),
    "__FG_DARK__": css-oklch(t.text-dark),
    "__MUTED_DARK__": css-oklch(t.muted-dark),
    "__LINE_DARK__": css-oklch(t.border-dark),
    "__FRAME_DARK__": css-oklch(t.frame-dark),
    "__SURF1_DARK__": css-oklch(t.surface-1-dark),
    "__SURF2_DARK__": css-oklch(t.surface-2-dark),
  )
  let css = token-map.pairs().fold(read("style.css"), (css, pair) => css.replace(pair.at(0), pair.at(1)))
  // One cascade layer: a site stylesheet outside it wins over every thyme rule,
  // whatever the specificity (docs/styling.md).
  "@layer thyme {\n" + css + "\n}\n"
}

// The CSS of a post whose `theme` differs from the site's: only the keys it changes, in
// thyme's layer, so the site's own stylesheet keeps the last word.
#let theme-override-css(overrides, base: theme-default) = {
  let o = if overrides == none { (:) } else { overrides }
  let t = base + o
  let css = ()

  if ("fonts", "font-fallbacks", "font-faces").any(k => k in o) {
    let faces = _resolve-font-faces(t)
    if faces != "" { css.push(faces) }
  }

  let root = ()
  for kind in ("serif", "math", "sans", "mono") {
    if (kind + "-fonts", kind + "-tail", "font-fallbacks").any(k => k in o) {
      root.push("--" + kind + ": " + _stack(t, kind) + ";")
    }
  }
  // Same three steps as the stylesheet: dark first, light for old browsers, `light-dark()`.
  let dark = ()
  let light = ()
  let both = ()
  for (key, prop) in _palette {
    if key + "-light" in o or key + "-dark" in o {
      let l = css-oklch(t.at(key + "-light"))
      let d = css-oklch(t.at(key + "-dark"))
      dark.push(prop + ": " + d + ";")
      light.push(prop + ": " + l + ";")
      both.push(prop + ": light-dark(" + l + ", " + d + ");")
    }
  }
  if root.len() + dark.len() > 0 { css.push(":root { " + (root + dark).join(" ") + " }") }
  if both.len() > 0 {
    css.push("@media (prefers-color-scheme: light) { :root { " + light.join(" ") + " } }")
    css.push(
      "@supports (color: light-dark(oklch(0% 0 0), oklch(100% 0 0))) { :root { " + both.join(" ") + " } }",
    )
  }
  if o.at("vars", default: (:)).len() > 0 { css.push(":root {\n" + css-vars(o.vars) + "\n}") }
  if css.len() == 0 { none } else { "@layer thyme {\n" + css.join("\n") + "\n}" }
}

// Compute a deterministic content-addressed `style.css?v=<hash>` href from the rendered CSS.
#let stylesheet-href(root-prefix: "", css: none, theme: theme-default) = {
  let rendered = if css != none { css } else { stylesheet-css(theme: theme) }
  root-prefix + stylesheet-asset-path + "?v=" + short-hash(rendered)
}
