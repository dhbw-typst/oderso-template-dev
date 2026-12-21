// Stable signed ordering, scoped hooks, numbering, and appendix structure.
#import "../template/template/lib.typ": *

#let color(fill) = it => {
  set text(fill: fill)
  it
}
#let section-header(cfg, total) = align(
  right,
)[#cfg.resolved-section.name / #total pages]
#let section-footer(cfg, total) = context {
  align(
    center,
  )[#numbering(cfg.resolved-section.page.numbering, counter(page).get().first()) / #total]
}

#show: project.with(
  theme.spotless(),
  component.coversheet(enable: false),
  frontbackmatter.toc(enable: false),
  general.layout(pagebreak-heading: false),
  component.page(margin: 2cm),
  component.header(
    height: 7mm,
    generator-function: section-header,
    show-key: "color",
    show-fun: color(red),
  ),
  component.body.header(height: 7mm, generator-function: section-header),
  component.footer(
    height: 13mm,
    generator-function: section-footer,
    show-key: "color",
    show-fun: color(blue),
  ),
  component.body.footer(generator-function: section-footer),
  component.appendix.footer(enable: true),
  component.frontmatter.show-rules(show-key: "section", show-fun: color(green)),
  frontbackmatter.acknowledgements(
    position: -20,
    generator-function: cfg => [
      #heading(numbering: none)[Acknowledgements]
      This entry is red because an entry-local rule overrides the green section rule.
    ],
    show-key: "local",
    show-fun: color(red),
  ),
  // Equal positions retain configuration order.
  frontbackmatter.abstracts(
    position: -20,
    generator-function: cfg => [
      #heading(numbering: none)[Abstract]
      This entry is green because its local rule is disabled.
    ],
    show-key: "local",
    show-fun: color(red),
  ),
  frontbackmatter.abstracts(show-key: "local", show-enable: false),
  frontbackmatter.bibliography(position: 0, generator-function: cfg => [
    #heading(numbering: none)[First back-matter entry]
    Zero is a back-matter position. Its numbering restarts alphabetically.
  ]),
  frontbackmatter.glossary(
    position: 10,
    generator-function: cfg => [
      #heading(numbering: none)[Second back-matter entry]
      A replacement local rule makes this entry purple.
    ],
    show-key: "local",
    show-fun: color(red),
  ),
  frontbackmatter.glossary(show-key: "local", show-fun: color(purple)),
  // Empty and cleared generators do not leave blank matter pages.
  frontbackmatter.entry("empty", position: -50, generator-function: cfg => []),
  frontbackmatter.entry("cleared", position: -50, generator-function: none),
  component.appendix.entries(appendices: (
    (
      title: [Measurements],
      reference: "measurements",
      text: [
        == Experimental setup
        This nested heading belongs to the first appendix.
        #table(
          columns: 2,
          table.header([*Trial*], [*Value*]),
          [1], [42],
          [2], [43],
        )
      ],
    ),
    (
      title: [Additional notes],
      text: [An unreferenced appendix still appears in its outline.],
    ),
  )),
  component.appendix.toc(generator-function: cfg => {
    outline(
      title: [Appendices],
      target: selector(heading).after(<_appendix-start>),
    )
  }),
  component.appendix.show-rules(show-key: "structure", show-fun: it => {
    show heading.where(level: 1): set heading(
      numbering: "A.",
      supplement: [Annex],
    )
    it
  }),
)

= Matter and sections

The front matter uses Roman numbers, the back matter alphabetic numbers, and
appendices their own outline and running components. Entry rules do not leak
into the black body text. The measurements are provided in @measurements.

#pagebreak()

= Second body page

Running components receive the effective section configuration and its page
count. Body numbering restarts independently of the preceding front matter.
