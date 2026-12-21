// Base rendering without a theme, institution, or optional features.
#import "../template/template/lib.typ": project

#show: project.with()

= Minimal document

This document retains Typst's default typography and layout. There is no
implicit cover, outline, header, or footer.

== Basic content

Text can be *bold*, _emphasized_, or `inline code`.

- An unordered list item
- Another list item

+ A numbered item
+ Another numbered item

A footnote is ordinary document content.#footnote[An example footnote.]
