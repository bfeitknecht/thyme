// The one `<site-config>` dictionary a bundle publishes, and everything read from it that
// more than one module needs.

// Resolve the active site configuration inside `context`.
//
// `site()` publishes exactly one `<site-config>` dictionary per bundle: the shared core
// keys (title, url, lang, ...) merged with any preset-specific keys (`theme`,
// `posts-dir`, ...). Post and page renderers read that single dictionary.
// -> dictionary | none
#let site-config() = {
  let found = query(<site-config>)
  if found.len() > 0 { found.first().value } else { none }
}

