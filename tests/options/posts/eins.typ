#import "@preview/thyme:0.5.0": *
#import blog: *

#show: post.with(
  title: [Eins],
  lang: "de",
  created: datetime(year: 2026, month: 3, day: 1),
  tags: ("typst",),
  theme: (paper: (light: oklch(90%, 0, 0deg)), vars: (measure: 70%)),
)

Ein Satz#sidenote[Eine Randnotiz.].

#note[Ein Hinweis.]

#theorem[Satz][Jede Zahl ist interessant.]

#proof[Klar.]

= Abschnitt
