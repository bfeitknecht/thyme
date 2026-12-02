#import "@preview/thyme:0.4.1": *
#import blog: *

#show: post.with(
  title: [Two],
  lang: "en",
  created: datetime(year: 2026, month: 4, day: 2),
  date-format: "[day]/[month]/[year]",
  wpm: 1,
  tags: ("typst",),
)

Four words are here. `typst compile --features html,bundle site.typ` and `short`.
