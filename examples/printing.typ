// Fixed duplex proof: asymmetric margins, binding, physical parity, and running components.
#import "../template/template/lib.typ": *

#show: project.with(
  theme.spotless(),
  general.metadata(
    title-long: "Duplex proof",
    title-short: "Proof",
    submission-date: "24.12.2026",
    digital-only: true,
    digital-submission: true,
  ),
  general.layout(paper: "a5"),
  component.page(margin: (left: 25mm, right: 20mm, y: 20mm)),
  component.body.footer(show-total-pages: true),
  component.coversheet(generator-function: cfg => align(center + horizon)[
    #text(24pt, cfg.general.metadata.title-long)
    A fixed printed proof with five millimeters of binding space.
  ]),
  frontbackmatter.toc(enable: false),
  frontbackmatter.acknowledgements(generator-function: cfg => [
    #heading(numbering: none)[Long front matter]
    #lorem(400)
  ]),
  feature.print(two-sided: true, binding-space: 5mm),
  component.appendix.entries(appendices: (
    (
      title: [Measurements],
      reference: "print-annex",
      text: [
        The appendix starts on a physical odd page, independently of its displayed number.
        #table(
          columns: 2,
          [Trial], [Value],
          [1], [42],
        )
      ],
    ),
  )),
)

= First chapter

Printing mirrors resolved margins and reserves binding space. Physical parity
includes the cover and long front matter, despite section numbering resets.
The theme places running numbers on the outside.

#pagebreak()

This is the verso of the chapter's first page. Its inner and outer margins swap
sides, while body numbering continues.

= Second chapter

Chapters and appendices start on recto pages. The measurements are provided in
@print-annex. A printed proof changes layout, not digital submission metadata.
