#import "@preview/thyme:0.6.0": *
#import blog: *

#show: post.with(
  title: [Notiz],
  collection: "notizen",
  class: "klein",
  props: ("words",),
  created: datetime(
    year: 2026,
    month: 5,
    day: 3,
  ),
)

#zebraw(```rust
fn main() {}
```)
