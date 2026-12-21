<img alt="Banner showing some features of this template" src="https://raw.githubusercontent.com/dhbw-typst/oderso-template-dev/c81d3f24e453e59ed817c8bfc42fd6fffc448581/banner.jpeg" width="100%" />

# ODERSO Typst Template (Dev)

Hello and welcome to the **development repository** of the Typst template. It is **awesome** to see you want to improve the template!

>[!WARNING]
> If you just want to start writing your thesis, this is not the correct repository. Use the [user repository](https://github.com/dhbw-typst/oderso-template) instead.


## 💡 Feedback

**Anything Missing?** Please [create an issue](https://github.com/dhbw-typst/oderso-template-dev/issues/new) or open a Pull Request right away.

## 🤝 Contribute

We welcome new contributors! Please take a look at [good first issues](https://github.com/dhbw-typst/oderso-template-dev/contribute) or our [contribution guide](CONTRIBUTING.md) for more information on how to help!

## 🛠️ Setup

>[!TIP]
>This guide assumes **basic familiarity with Git, GitHub, and Typst**.

1. Create a fork of the `oderso-template-dev` repository
2. Clone the created repository to your local machine
3. Navigate to the cloned repository
4. Setup your dev environment
   1. [manually](#manual-setup): choose, when you don't know what the other two options are
   2. [dev containers](#devcontainer)
   3. [nix](#nix-shell)

#### Manual

1. Install [Typst](https://github.com/typst/typst)
    ```shell
    brew install typst
    ```
2. Install [Typstyle](https://typstyle-rs.github.io/typstyle/)
    ```shell
    brew install typstyle
    ```

#### Dev container

[Dev containers](https://code.visualstudio.com/docs/devcontainers/containers) allow you to work in an isolated development environment with all dependencies installed using Docker and pair well with VSCode.

Ensure that you have a running Docker installation. This setup was tested with [Colima](https://github.com/abiosoft/colima), a compliant Docker runtime. [Docker desktop (_license required_)](https://www.docker.com/products/docker-desktop/) or [Podman](https://podman.io/) should also work.

For an ergonomic VSCode-based setup, install the [Dev Container Extension](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers), open the command palette (<kbd>CMD</kbd>+<kbd>Shift</kbd>+<kbd>P</kbd>) and run the command `Dev Containers: Reopen in Container`.

To change the LTeX+ spell checker language from default English to German navigate to `.devcontainer/devcontainer.json` and change `"ltex.language": "de-DE",`

#### Nix shell

[Nix shells](https://nixos.wiki/wiki/Development_environment_with_nix-shell) allow you to create a temporary shell with all dependencies installed.

Run `nix develop --command $SHELL` or `direnv allow` depending on your setup. From inside the resulting shell run `code .` to start VSCode with the installed dependencies.

## Advanced customization

**For template developers and users who need more than the institution defaults.**
You can change layout, document structure, presentation, and optional capabilities
through the public API without forking the template or editing its internals.
Start with configuration producers, then use scoped native Typst rules or replace
a generator where you need full control. The [API reference source](documentation.typ)
documents individual signatures; this section explains how they compose.

- [Configuration layers and namespaces](#configuration-layers-and-namespaces)
- [Merge and override contracts](#merge-and-override-contracts)
- [Scoped show rules](#scoped-show-rules)
- [Generators and custom matter](#generators-and-custom-matter)
- [Cover presentation and geometry](#cover-presentation-and-geometry)
- [Typography and native extension points](#typography-and-native-extension-points)
- [Features versus appearance](#features-versus-appearance)
- [Reversible print output](#reversible-print-output)
- [Hidden glossary and abbreviation listings](#hidden-glossary-and-abbreviation-listings)
- [Static examples and development](#static-examples-and-development)

### Configuration layers and namespaces

`project.with(...)` composes configuration dictionaries positionally. The usual
order is **base → theme → institution → your patches**. The base uses Typst defaults
without an implicit theme, cover, header, or footer. A theme supplies appearance
and generators; an institution supplies semantic metadata and compliant document
parts. Put custom patches after both to override their defaults.

| Namespace | Responsibility |
| --- | --- |
| `general` | Metadata, typography, and basic layout |
| `theme` / `theme.shared` | Complete visual identity / reusable appearance and convention presets |
| `institution` | Institution setup and distinct AI declarations/forms |
| `feature` | Optional Codly, drafting, and print capabilities |
| `component` | Cover, page, header, footer, appendix, and section-local rules |
| `frontbackmatter` | Common matter and arbitrary keyed entries |
| `util` | Opt-in helpers for tables, captions, and inline glossaries |
| `dependency` | Underlying Codly, Drafting, and Glossarium package APIs |

For example, this complete document uses the repository-local template. In the
institution main files, keep their existing `template/lib.typ` import instead.

```typ
#import "template/template/lib.typ": *

#show: project.with(
  theme.spotless(),
  institution.dhbw-ka.setup(
    title-long: "A customized thesis",
    title-short: "Customization",
    thesis-type: "Bachelorarbeit",
    submission-date: "24.12.2026",
    processing-period-weeks: 12,
    authors: ((firstname: "Jane", lastname: "Doe",
      matriculation-number: "1234567", course: "TINF24B1"),),
  ),
  general.typography.body(size: 11pt, spacing: 0.8em),
  component.body.page(margin: (top: 3cm)),
  component.body.footer(show-total-pages: true),
  frontbackmatter.acknowledgements(text: [Thanks to the contributors.]),
)

= Introduction
Body content.
```

The following configuration snippets are **arguments to add inside
`project.with(...)`**, after the theme and institution setup.

### Merge and override contracts

- **Omitted fields inherit.** Producers return patches, not complete replacement configurations.
- **Dictionaries merge recursively; arrays replace.** A position-only AI declaration
  patch retains its entries; `component.appendix.entries(appendices: ())` clears all appendices.
- **`enable: false` retains settings and generators.** Use `enable: true` to restore them.
  An option-only patch does not re-enable an explicitly disabled feature.
- **Explicit `none` clears a callback or generator.** It is not the same as omission.
  Only enabled, nonempty matter is wrapped and printed; empty/cleared entries leave no blank pages.
- **Generators consume final metadata.** Required institution fields are checked
  when the enabled generator renders, not against a snapshot of an earlier setup.

Margin patches preserve unspecified sides. Shorthand precedence is explicit side
over `x`/`y` over `rest`; switching left/right to inside/outside maps inherited
horizontal sides. Do not mix both coordinate systems in one patch. Component
margin arithmetic requires explicit lengths rather than `auto`.

Common statutory declarations and confidentiality clauses live under
`frontbackmatter`, not institution-local namespaces. Institution setups install
their compliant defaults; the local namespaces expose only distinct AI
declarations/forms. Configure page totals on `component.footer` or a section-local
footer, **not** on `theme.spotless()`.

### Scoped show rules

Choose the narrowest scope: global `component.show-rules`, a section such as
`component.body.show-rules`, or a particular cover/header/footer/appendix outline.
Common and institution-specific matter producers also accept local `show-key`,
`show-order`, `show-fun`, and `show-enable` hooks.

```typ
component.body.show-rules(show-key: "emphasis", show-order: 20, show-fun: it => {
  show strong: set text(fill: teal)
  it
}),
// This patches the existing key without discarding its callback.
component.body.show-rules(show-key: "emphasis", show-order: 30),
```

Rules compose in ascending order; ties retain key insertion order. Later callbacks
form **outer wrappers**, so an earlier inner set rule can be stronger than a later
outer set rule. Order is not a universal “last style wins” mechanism. Replacing a
function retains its order, and patching order retains the function.
`show-enable: false` disables a keyed rule without discarding it;
`show-fun: none` clears its callback. Section/component rules do not leak into
neighboring sections or components. Empty or disabled matter does not invoke its hooks.

### Generators and custom matter

Replace a generator when a scoped style is insufficient. Keep its public signature:

- Cover and matter: `(cfg) -> content | none`.
- Running header/footer: `(cfg, last-page) -> content`, where `last-page` is the
  section's final displayed page counter, not the whole document's physical page count.

`cfg.resolved-section` exposes the current section's name, page, header, and footer;
`cfg.resolved-sections` exposes all sections. Front matter, body, back matter, and
appendix have independent numbering and running components. A shared component
patch is a default: replace an existing body-specific theme generator at body scope.

```typ
component.body.header(height: 9mm, generator-function: (cfg, last-page) => {
  align(right)[#cfg.general.metadata.title-short / #last-page pages]
}),
frontbackmatter.entry("review-notes", position: 5, generator-function: cfg => [
  #heading(numbering: none)[Review notes]
  This custom entry appears after the body.
], show-key: "local", show-fun: it => {
  set text(size: 10pt)
  it
}),
```

Negative matter positions render before the body; zero and positive positions
render after it. Positions sort ascending, with stable insertion order for ties.
Header/footer `height` reserves space in addition to page margins. Disable or clear
a running generator to remove its reservation.

Generator replacement can provide custom logos, title tables, stamps, declarations,
signature geometry, and AI forms. Mannheim AI-form signing follows final declaration
submission settings unless you explicitly replace its generator.

### Cover presentation and geometry

Institution semantics and theme geometry are independent. Use
`presentation-generator` to derive `submission-info` and `misc-key-value` from
**final metadata**, including metadata for an institution without a built-in adapter:

```typ
component.coversheet(presentation-generator: m => (
  submission-info: [Submitted to #m.institution],
  misc-key-value: ([Project], m.title-long),
), show-key: "cover-page", show-fun: it => {
  set page(margin: 3cm, columns: 1)
  it
}),
```

Explicit `general.metadata` presentation fields still win, including `none`/`()`,
which can intentionally clear computed fields. Unknown institution identifiers do
not fall through to DHBW presentation. For a completely different cover structure,
replace `generator-function` rather than encoding presentation in an adapter switch.

Shared section page settings exclude the cover in screen output. A cover-local
native `set page(...)` rule gives it independent geometry. Print mode supplies a
weak derived cover margin, still overridable by a cover-local rule.

### Typography and native extension points

`general.typography.body`, `.heading`, `.caption`, `.code`, and `.math` are
independent scopes. Heading sizes address every supplied level, including levels
above six. If no sizes are configured—or the array is explicitly cleared—native
heading sizing applies. Modular-scale presets store calibrated sizes; changing the
body size later does not rescale them.

Use focused native selectors for behavior outside the configuration catalogue:

```typ
component.body.show-rules(show-key: "native-styles", show-fun: it => {
  show heading.where(level: 2): set block(above: 1em, below: 0.4em)
  show raw.where(block: false): set text(fill: blue)
  show figure.where(kind: table): set figure(numbering: "1", supplement: [Dataset])
  it
}),
component.appendix.show-rules(show-key: "annex-style", show-fun: it => {
  show heading.where(level: 1): set heading(numbering: "A.", supplement: [Annex])
  it
}),
```

Focused show-set selectors are stronger seams than plain outer set rules when the
renderer installs structural defaults. They also allow outlined/supplement changes,
custom visible headings, and heading-counter updates. Section-local `show pagebreak`
rules can change matter continuity; native page rules handle unusual dimensions,
columns, foreground/background, and automatic margins without component arithmetic.

Global document hooks can set PDF metadata or install localization resources through
`dependency` packages or direct imports, such as `linguify.set-database`. Preserve
the translations your remaining generators need, or supply replacements.

`util.styled-table`, `util.tablefigure`, and `util.tablefigure-raw` are opt-in helpers,
not requirements for native figures/tables. Native elements bypass helper-injected
styling and Roman table numbering. Caption-source separators and inline glossary
formatting likewise remain utility/direct-package customization.

### Features versus appearance

`theme` supplies appearance; `feature` owns capabilities. Features work without a
theme, and `theme.shared` presets compose independently. Themes may contribute
mergeable feature defaults: Spotless supplies Codly settings and drafting appearance,
which you can override or disable through the same public producers.

```typ
feature.codly(lang: (display-icon: false, display-name: false),
  line: (fill: luma(245))),
theme.shared.watermark(),
theme.shared.notes(),
feature.drafting(watermark: [DRAFT], notes-listing: true, notes-position: 10),
```

Codly 2 options are grouped by component set rule. `block` configures `codly.set_`,
and `theme` selects a preset; dictionaries merge and arrays replace. The adapter
applies the merged rules in a scoped content layer and converts fenced blocks with
`codly.new`. Direct package APIs remain available through `dependency.codly`.

Drafting's `notes-position: none` puts its automatic notes listing before the cover;
an integer uses the keyed `drafting-notes` matter entry. Customize that entry through
`frontbackmatter.entry` hooks or generator replacement. No matching notes means no
listing page. Disabling drafting suppresses the watermark/listing, not explicit
notes inserted through `dependency.drafting`. Custom watermark generators receive
final settings through `cfg.feature.drafting`.

Other reusable appearance presets include `theme.shared.table-conventions()` and
`theme.shared.urls()`. Package APIs also remain accessible through
`dependency.drafting` and `dependency.glossarium`.

### Reversible print output

Add `feature.print(two-sided: true, binding-space: 5mm)` for a duplex proof. Later
`feature.print(enable: false)` restores the underlying screen layout without
changing theme or submission semantics.

- Duplex maps final left/right margins to inside/outside, retaining asymmetry and
  existing logical margins; binding space is added inside. Simplex uses a fixed left binding edge.
- Explicit running generators, disabling, and reservation heights remain intact.
  Native page rules can override derived margins; right-bound documents can use
  `set page(binding: right)` with logical margins and custom running components.
- Duplex starts ordinary/unspecified body chapters and appendix entries on physical
  odd pages. Explicit `general.layout` chapter policies (`false`, `"even"`, or `"odd"`)
  remain authoritative; `recto-chapters: false` keeps ordinary breaks.
- Section alignment happens before counter reset, preserving displayed body page 1.
  Physical parity includes cover/front-matter pages; blank parity pages may carry
  preceding running components. Spotless swaps header arrangement and places footer numbers outside.
- Print cover margins derive from shared layout, or 2.5cm when absent; local cover
  page rules retain control. Screen covers keep independent geometry.
- Printing never changes `digital-only`, `digital-submission`, legal wording,
  dates, or signatures. A printed proof is not a different submission mode.

For custom generators, `cfg.resolved-output` exposes `print`, `two-sided`,
`binding-space`, and `pagebreak-heading`; `here().page()` gives physical parity.
A resolved section's `base-page` preserves its underlying layout, while `page` and
`reserved-margin` expose derived print layout. Choose nonnegative binding lengths.

This is layout policy, **not** printer-driver setup, imposition, crop marks, color
conversion, or a full bleed/prepress engine. Use native page rules or external
tooling for those workflows.

### Static examples and development

Use the [fixed feature examples](examples/) as starting points and visual
coverage for changes:

| Example | Focus |
| --- | --- |
| [Minimal](examples/minimal.typ) | Base rendering without a theme or institution |
| [Karlsruhe](template/main-dhbw-ka.typ), [Mannheim](template/main-dhbw-ma.typ), [IHK](template/main-ihk.typ) | Institution metadata, covers, declarations, and distinct AI entries/forms |
| [Typography](examples/typography.typ) | Independent typography, deep headings, mirrored margins, chapter parity, and footer callbacks |
| [Matter](examples/matter.typ) | Stable ordering, local hooks, section numbering/totals, appendix outlines and references |
| [Customization](examples/customization.typ) | Cover presentation/geometry, replacement components, keyed rules, localization, native selectors, PDF metadata |
| [Features](examples/features.typ) | Unthemed Codly, reversible patches, watermark, notes, and listing placement |
| [Content](examples/content.typ) | Figures/tables/code, source captions, bibliography, equations, and glossary visibility |
| [Printing](examples/printing.typ) | Duplex binding, long front matter, physical parity, and outside running components |
| [Disabled components](examples/disabled-components.typ) | Explicit suppression, cleared generators/arrays, and plain code |

Compile directly from the repository root; no additional testing script is required:

```sh
typst compile --root . examples/customization.typ customization.pdf
```

When developing the template, add public producers in the appropriate namespace and
preserve the merge contracts and generator signatures above. The implementation
separates [resolution](template/template/config/resolve.typ),
[scoped rendering](template/template/render.typ), and
[document composition](template/template/base.typ). These internals are not a public
customization API; prefer public hooks before adding new options or editing renderer logic.
