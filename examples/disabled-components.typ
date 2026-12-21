// Explicit suppression overrides inherited appearance without leaving blank pages.
#import "../template/template/lib.typ": *

#show: project.with(
  theme.spotless(),
  institution.dhbw-ka.setup(authors: (), submission-date: "24.12.2026"),
  component.coversheet(enable: false),
  frontbackmatter.toc(enable: false),
  frontbackmatter.statutory-declaration(enable: false),
  frontbackmatter.confidentiality-clause(generator-function: none),
  frontbackmatter.acknowledgements(text: [This text must not be rendered.]),
  frontbackmatter.acknowledgements(enable: false),
  component.body.header(enable: false),
  component.body.footer(generator-function: none),
  feature.codly(enable: false),
  feature.drafting(watermark: [HIDDEN], watermark-generator: none),
  component.appendix.entries(appendices: (
    (title: [Hidden appendix], text: [This must not be rendered.]),
  )),
  // Arrays replace rather than merge, so this clears the earlier entry.
  component.appendix.entries(appendices: ()),
)

= Body only

This document has no cover, outline, declarations, acknowledgements, header,
footer, watermark, or appendix. The theme's body typography remains intact.

```typ
#let plain_code = "Codly is disabled"
```

No author metadata is required because all author-dependent components are disabled.
