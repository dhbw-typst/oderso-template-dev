// Computed presentation, replacement components, keyed rules, and native selectors.
#import "../template/template/lib.typ": *
#import "@preview/linguify:0.5.0": linguify-raw, set-database

#let section-header(cfg, total) = align(
  right,
)[#cfg.general.metadata.title-short / #cfg.resolved-section.name / #total pages]
#let section-footer(cfg, total) = context {
  align(
    center,
  )[#cfg.resolved-section.name: #counter(page).get().first() / #total]
}

#show: project.with(
  theme.spotless(),
  general.metadata(
    institution: "Example University",
    lang: "fr",
    title-long: "Initial title",
    title-short: "Customization",
    authors: ((firstname: "Jane", lastname: "Doe"),),
  ),
  component.coversheet(
    presentation-generator: m => (
      submission-info: [Submitted to #m.institution: #m.title-long],
      misc-key-value: ([Project], m.title-long),
    ),
    show-key: "independent-page",
    show-fun: it => {
      set page(margin: 3cm)
      set text(fill: green)
      it
    },
  ),
  general.metadata(title-long: "Custom public extension points"),
  component.page(margin: 2cm),
  component.header(
    height: 9mm,
    generator-function: section-header,
    show-key: "color",
    show-fun: it => {
      set text(fill: purple)
      it
    },
  ),
  component.body.header(generator-function: section-header),
  component.footer(height: 6mm, generator-function: section-footer),
  component.body.footer(generator-function: section-footer),
  component.body.show-rules(
    show-key: "emphasis",
    show-order: 20,
    show-fun: it => {
      show strong: set text(fill: red)
      it
    },
  ),
  // Replacing a function retains its order; patches may change order alone.
  component.body.show-rules(show-key: "emphasis", show-fun: it => {
    show strong: set text(fill: teal)
    it
  }),
  component.body.show-rules(show-key: "emphasis", show-order: 30),
  component.body.show-rules(show-key: "emphasis", show-enable: false),
  component.body.show-rules(show-key: "emphasis", show-enable: true),
  // Ascending callbacks nest: the inner black rule wins over outer blue.
  component.show-rules(show-key: "inner", show-order: -10, show-fun: it => {
    set text(fill: black)
    it
  }),
  component.show-rules(show-key: "outer", show-order: -9, show-fun: it => {
    set text(fill: blue)
    it
  }),
  frontbackmatter.toc(generator-function: cfg => {
    set par(leading: 0.5em)
    outline(
      title: [Custom contents],
      depth: 2,
      target: selector(heading).before(<_appendix-start>),
    )
  }),
  frontbackmatter.entry(
    "locale",
    position: -1,
    generator-function: cfg => context {
      heading(linguify-raw("custom-title"))
    },
  ),
  frontbackmatter.entry(
    "tables",
    position: 5,
    generator-function: cfg => {
      heading([Tables])
      outline(title: none, target: figure.where(kind: table))
    },
    show-key: "listing-style",
    show-fun: it => {
      set text(size: 10pt)
      it
    },
  ),
  component.body.show-rules(show-key: "native-styles", show-fun: it => {
    show heading.where(level: 2): set block(above: 1em, below: 0.4em)
    show raw.where(block: false): set text(fill: blue)
    show figure.where(kind: table): set figure(
      numbering: "1",
      supplement: [Dataset],
    )
    show figure.where(kind: table): set text(fill: blue)
    show figure.where(kind: raw): set figure(supplement: [Listing])
    it
  }),
  component.show-rules(show-key: "resources", show-fun: it => {
    set document(author: "Jane Doe", keywords: ("customization", "Typst"))
    set-database((
      lang: (
        fr: (
          custom-title: "Titre personnalisé",
          by: "par",
          list-of-appendices: "Annexes",
        ),
      ),
    ))
    it
  }),
  component.appendix.entries(appendices: (
    (title: [Custom appendix], text: [Appendix *emphasis is not teal*.]),
  )),
  component.appendix.show-rules(show-key: "annex-style", show-fun: it => {
    show heading.where(level: 1): set heading(
      numbering: "A.",
      supplement: [Annex],
    )
    it
  }),
)

= Public customization

*Body emphasis is teal.* Global and local callbacks do not leak into neighboring
components or sections. The green cover has independent geometry; the purple
header and replacement footer read effective section metadata.

== Focused selectors

#figure(
  table(
    columns: 2,
    [A], [B],
    [1], [2],
  ),
  caption: [Native table],
)

Inline `code` and the following block are styled independently.

#figure(caption: [Example code])[
  ```typ
  #let value = 1
  ```
]
