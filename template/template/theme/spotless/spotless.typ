#import "../../config/lib.typ" as config
#import "../../general/lib.typ" as general
#import "../../frontbackmatter/lib.typ" as fbm
#import "../../component/lib.typ" as component
#import "../../feature/lib.typ" as feature
#import "../shared.typ" as shared
#import "_components.typ": body-header, coversheet, shared-footer
#import "_frontbackmatter.typ": (
  abbreviations, abstracts, acknowledgements, appendix-toc, bibliography,
  glossary, listings, toc,
)

/// Spotless academic visual preset. Later configuration patches override every
/// field. Heading sizes are explicit calibrated values, not live body scaling.
/// -> dictionary
#let spotless() = {
  let document-show(it) = {
    show heading: it => {
      it
      v(0.5cm)
    }

    show heading.where(level: 2): it => {
      v(weak: true, 1.2cm)
      it
    }

    show figure.where(kind: raw): set figure(supplement: "Code")

    it
  }

  return config.util.merge-configs(
    (:),
    component.show-rules(
      show-key: "spotless",
      show-order: 0,
      show-fun: document-show,
    ),
    component.page(margin: 2.5cm),
    component.frontmatter.page(numbering: "I"),
    component.backmatter.page(numbering: "a"),
    component.body.page(numbering: "1"),
    component.appendix.page(numbering: "A"),
    component.appendix.footer(enable: false),
    component.appendix.toc(generator-function: appendix-toc),
    coversheet(),
    body-header(),
    shared-footer(),
    general.layout(
      pagebreak-heading: true,
      paper: "a4",
      justify: true,
      block-quotes: true,
    ),
    general.typography.body(..general.typography.font.libertinus-serif),
    general.typography.heading(
      ..general.typography.heading-style.modular-scale(
        general.typography.font.libertinus-serif,
        1.2,
      ),
      numbering: "1.",
    ),
    feature.drafting(notes-listing: true),
    fbm.acknowledgements(generator-function: acknowledgements, position: -80),
    fbm.abstracts(generator-function: abstracts, position: -70),
    fbm.toc(generator-function: toc, position: -60),
    fbm.glossary(generator-function: glossary, position: 10),
    fbm.abbreviations(generator-function: abbreviations, position: 20),
    fbm.bibliography(generator-function: bibliography, position: 30),
    fbm.figure-listings(generator-function: listings, position: 40),
    shared.ieee-equations(),
    shared.inline-code(),
    shared.table-conventions(),
    shared.urls(),
    shared.notes(),
    feature.codly(
      line: (fill: white),
      lang: (display-icon: false, display-name: false),
      number: (align: right + top),
    ),
    shared.watermark(),
  )
}
