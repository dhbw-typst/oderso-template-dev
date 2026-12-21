// Typography, deep headings, mirrored margins, recto chapters, and footer callbacks.
#import "../template/template/lib.typ": *

#show: project.with(
  theme.spotless(),
  component.coversheet(enable: false),
  frontbackmatter.toc(enable: false),
  component.body.header(enable: false),
  general.layout(paper: "a5", justify: false, pagebreak-heading: "odd"),
  component.page(margin: (rest: 16mm, inside: 24mm, outside: 12mm)),
  // Only the top changes; the remaining sides retain the shared margins.
  component.body.page(margin: (top: 20mm), numbering: (
    current,
    total,
  ) => [Page #current of #total]),
  component.body.footer(show-total-pages: true),
  general.typography.body(..general.typography.font.new-computer-modern),
  general.typography.body(size: 11pt, spacing: 15pt, leading: 15pt),
  general.typography.heading(
    font: "Libertinus Serif",
    sizes: (20pt, 19pt, 18pt, 17pt, 16pt, 15pt, 14pt),
    numbering: "1.1",
  ),
  general.typography.caption(font: "Libertinus Serif", size: 0.85em),
  general.typography.code(font: "DejaVu Sans Mono", size: 0.9em),
  general.typography.math(font: "New Computer Modern Math", size: 1.1em),
)

= Body and headings

The body uses New Computer Modern at eleven points. *Bold*, _italic_, and
`inline_code()` provide contrasting text samples.

This second paragraph makes paragraph spacing and line leading visible. The
A5 pages have asymmetric mirrored margins, with a top-only body patch.

== Second-level heading

=== Third-level heading

= Captions, code, and math

Chapters start on odd pages, leaving a blank even page when necessary. The
footer is a numbering callback receiving current and total body page counts.

#figure(
  rect(width: 60%, height: 12mm, fill: teal.lighten(85%)),
  caption: [An independently styled caption.],
)

```python
def square(value):
    return value * value
```

$ sum_(k=1)^n k = (n(n + 1)) / 2 $ <typography-equation>

Equation @typography-equation uses the separate math typography settings.

#pagebreak()
The continuation page makes mirrored margins and running numbers visible.

#for level in (6, 7, 8) {
  heading(level: level, [Heading level #level])
}

Explicit sizes cover the supplied levels; the eighth level uses native sizing.
