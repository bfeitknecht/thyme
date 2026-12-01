#import "@preview/thyme:0.4.0": *
#import blog: *

#show: post.with(
  title: [Zwei],
  lang: ("de", "en"),
  created: datetime(year: 2026, month: 6, day: 4),
  tags: ("数学",),
  image: path("../probe.woff2"),
  assets: (("probe.woff2", path("../probe.woff2")),),
)

#theorem[T][#tr(de: [Eins], en: [One])]

#tr(de: [#note[Da]], en: [#note[There]])

#figure(context if target() == "html" { html.frame(rect(width: 60cm, height: 4cm)) })
