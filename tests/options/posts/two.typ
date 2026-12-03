#import "@preview/thyme:0.5.0": *
#import blog: *

#show: post.with(
  title: [Two],
  lang: "en",
  created: datetime(year: 2026, month: 4, day: 2),
  date-format: "[day]/[month]/[year]",
  wpm: 1,
  authors: ("Ada Lovelace", "Grace Hopper"),
  props: ("authors", "created"),
  tags: ("typst",),
)

Four words are here. #tr(en: [Hello], de: [Hallo], switch: false).

#tr(en: [= Example], fr: [= Exemple], switch: false)

```mermaid
flowchart LR
  a --> b
```
`typst compile --features html,bundle site.typ` and `short`.
