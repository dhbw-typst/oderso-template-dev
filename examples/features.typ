// Theme-independent Codly, drafting, and independently composed visual presets.
#import "../template/template/lib.typ": *

#show: project.with(
  theme.shared.watermark(),
  theme.shared.notes(),
  theme.shared.inline-code(fill: luma(245)),
  component.coversheet(generator-function: cfg => [
    #align(center + horizon)[#text(24pt)[Theme-independent features]]
  ]),
  general.typography.body(size: 11pt),
  component.page(margin: (left: 25mm, right: 40mm, y: 25mm)),
  feature.codly(lang: (display-icon: false, display-name: false)),
  feature.codly(enable: false),
  feature.codly(line: (fill: luma(245))),
  feature.codly(enable: true),
  feature.drafting(notes-listing: true, watermark: [DRAFT]),
  feature.drafting(enable: false),
  feature.drafting(notes-position: 10),
  feature.drafting(enable: true),
  frontbackmatter.entry("drafting-notes", show-key: "notes", show-fun: it => {
    set text(fill: green)
    it
  }),
)

= Theme-independent features

Inline `code` uses a visual preset. Fenced block code uses the Codly adapter,
without requiring a complete theme.

```typ
#let answer = 42
#let double = answer * 2
```

This sentence needs a source.#dependency.drafting.margin-note[Add a source for this statement.]

#dependency.drafting.inline-note[Rewrite this paragraph before submitting.]

The watermark appears behind the body. Both notes appear in the green listing
in the back matter, with links to their positions. The wider outside margin
leaves room for margin notes.

= Another chapter

Disabling retains feature options. Option-only patches do not re-enable the
feature; the explicit re-enable above restores its configured appearance.
