// Figures, tables, code, citations, glossary, and independent listings.
#import "../template/template/lib.typ": *

#let glossary = (
  (
    key: "regression",
    short: "regression test",
    description: [A repeatable check that detects unintended changes.],
    group: "Testing",
  ),
)
#let abbreviations = (
  (key: "api", short: "API", long: "Application Programming Interface"),
)

#show: project.with(
  theme.spotless(),
  component.coversheet(enable: false),
  frontbackmatter.toc(enable: false),
  general.layout(pagebreak-heading: false),
  frontbackmatter.bibliography(library: bibliography(
    "assets/references.bib",
    style: "ieee",
  )),
  frontbackmatter.glossary(glossary: glossary),
  // Definitions remain available even when the abbreviation listing is hidden.
  frontbackmatter.abbreviations(abbreviations: abbreviations, enable: false),
  component.show-rules(show-key: "unlinked-abbreviations", show-fun: it => {
    show ref.where(target: <api>): _ => dependency.glossarium.gls(
      "api",
      link: false,
    )
    it
  }),
  frontbackmatter.figure-listings(
    figure-listing: true,
    table-listing: true,
    code-listing: true,
  ),
)

= Citations and glossary

Knuth describes a typesetting system in @knuth1984 and literate programming in
@knuth1992. A useful @regression uses an @api. Subsequent references shorten it:
@api. The glossary is visible; the abbreviation listing is hidden.

#util.inline-glossary(glossary, ("Testing",), show-all: true)

$ sum_(k=1)^n k = (n(n + 1)) / 2 $ <sum-equation>

Equation @sum-equation uses the theme's IEEE-style reference formatting.

= Figures and tables

#figure(
  image("assets/diagram.svg", width: 75%),
  caption: util.caption-with-source(
    [A three-stage process],
    [(Source: example authors)],
  ),
) <process-figure>

The source appears beside the caption of @process-figure but not in its listing.

#util.tablefigure(
  columns: (1fr, auto, auto),
  caption: [Measurements with an academic table style],
  reference: "measurements-table",
  table-content: (
    table.header([*Trial*], [*Value*], [*Unit*]),
    [Control],
    [10],
    [ms],
    [Candidate],
    [8],
    [ms],
  ),
)

@measurements-table uses Roman table numbering and a caption above the table.

#pagebreak()

= Code figures

#figure(caption: [A small function])[
  ```python
  def double(value):
      return value * 2
  ```
] <code-figure>

@code-figure appears in the list of code rather than the list of figures.

#figure(
  kind: image,
  caption: [Command output, explicitly classified as an image],
)[
  ```text
  $ example --version
  example 1.0.0
  ```
]
