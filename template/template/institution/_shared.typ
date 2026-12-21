// Private rendering helpers. Institutions do not depend on the orchestrator.
#import "../config/lib.typ" as config
#import "@preview/linguify:0.5.0": linguify-raw
#let linguify-content = config.util.linguify-content

#let require-authors(
  metadata,
  component,
  fields: ("firstname", "lastname"),
) = {
  let authors = metadata.at("authors", default: ())
  assert(
    type(authors) == array and authors.len() > 0,
    message: component
      + " requires general.metadata.authors; supply authors or disable this component",
  )
  for author in authors {
    assert(
      type(author) == dictionary,
      message: component + " requires author dictionaries",
    )
    for field in fields {
      assert(
        type(author.at(field, default: none)) == str,
        message: component
          + " requires author."
          + field
          + " as a string; supply it or disable this component",
      )
    }
  }
  authors
}

#let get-submission-date(metadata) = {
  let date = metadata.at("submission-date", default: none)
  date
}

#let signature-line(
  digital: true,
  city: none,
  date: none,
  author: (:),
) = {
  let signature-content = if digital {
    (
      city,
      date,
      [],
      grid.cell(
        if author.at("signature", default: none) == none {
          author.firstname + " " + author.lastname
        } else {
          set image(height: 25mm)
          place(bottom, author.signature)
        },
        align: center,
      ),
    )
  } else { ([], [], [], []) }
  v(20mm)
  align(center, grid(
    stroke: none,
    columns: (30mm, 30mm, 20mm, 80mm),
    ..signature-content, grid.hline(end: 2), grid.hline(start: 3),
    context linguify-content("place-of-signature"),
    context linguify-content("date-of-signature"),
    [],
    grid.cell(context linguify-content("signature"), align: center),
  ))
}

#let supervisor(value) = {
  if type(value) != dictionary { return value }
  [#value.at("firstname", default: none) #value.at(
      "lastname",
      default: none,
    )#if value.at("phone-number", default: none) != none {
      ", " + value.phone-number
    }#if value.at("email", default: none) != none {
      linebreak()
      value.email
    }]
}

// Derive presentation from effective semantic metadata only when the cover is
// rendered. Explicit submission-info/misc-key-value (including none/()) win.
#let cover-metadata(m, generator: none) = {
  if generator != none {
    let presentation = generator(m)
    assert(
      type(presentation) == dictionary,
      message: "Cover presentation generator must return a dictionary",
    )
    for key in ("submission-info", "misc-key-value") {
      if key not in m and key in presentation {
        m.insert(key, presentation.at(key))
      }
    }
  }
  let institution = m.at("institution", default: none)
  let submission = m.at("submission-info", default: none)
  if (
    "submission-info" not in m and institution in ("ihk", "dhbw-ka", "dhbw-ma")
  ) {
    submission = if institution == "ihk" {
      [#context linguify-content("as-part-of-examination-ihk")

        *#m.at("examination", default: none)*

        #context linguify-content("in-the-training-occupation")\
        #m.at("training-occupation", default: none)]
    } else {
      [#context linguify-content("as-part-of-examination-dhbw")

        *#m.at("examination", default: none)*

        #context linguify-content("in-field-of-study", args: (
          study: m.at("study", default: none),
        ))

        #context linguify-content("at-the-institution", args: (
          institution: linguify-raw("dhbw-long"),
          city: linguify-raw(if institution == "dhbw-ka" { "ka" } else {
            "ma"
          }),
        )) ]
    }
  }
  let rows = m.at("misc-key-value", default: ())
  assert(
    rows == none or type(rows) == array,
    message: "Coversheet general.metadata.misc-key-value must be an array or none",
  )
  if (
    "misc-key-value" not in m and institution in ("ihk", "dhbw-ka", "dhbw-ma")
  ) {
    let fields = if institution == "ihk" { ("examinee-number",) } else {
      ("matriculation-number", "course")
    }
    let authors = require-authors(m, "Coversheet", fields: fields)
    rows = (
      context linguify-content("submission-date"),
      get-submission-date(m),
      context linguify-content("processing-duration"),
      context linguify-content("weeks", args: (
        count: m.at("processing-period-weeks", default: none),
      )),
      if institution == "ihk" {
        context linguify-content("examinee-number")
      } else {
        (
          context (
            linguify-content("matriculation-number")
              + ", "
              + linguify-content("course")
          )
        )
      },
      authors
        .map(a => if institution == "ihk" { a.examinee-number } else {
          a.matriculation-number + ", " + a.course
        })
        .join(linebreak()),
    )
    if (
      m.at("company-name", default: none) != none
        and m.at("company-city", default: none) != none
    ) {
      rows += (
        context linguify-content("training-company"),
        m.company-name + linebreak() + m.company-city,
      )
    }
    if (
      m.at("company-department", default: none) != none or institution == "ihk"
    ) {
      rows += (
        context linguify-content("department"),
        m.at("company-department", default: none),
      )
    }
    let company-supervisor = m.at("company-supervisor", default: none)
    if (
      (
        type(company-supervisor) == dictionary
          and (
            company-supervisor.at("firstname", default: none) != none
              or company-supervisor.at("lastname", default: none) != none
          )
      )
        or (
          type(company-supervisor) != dictionary and company-supervisor != none
        )
        or institution == "ihk"
    ) {
      rows += (
        context linguify-content("supervisor-at-training-company"),
        supervisor(company-supervisor),
      )
    }
    if m.at("course-director", default: none) != none {
      rows += (context linguify-content("course-director"), m.course-director)
    }
    if institution != "ihk" {
      rows += (
        context linguify-content("supervisor-at-university"),
        supervisor(m.at("university-supervisor", default: none)),
      )
    }
  }
  (
    submission-info: submission,
    misc-key-value: if rows == none { () } else { rows },
  )
}
