#import "../config/lib.typ" as config
#import "@preview/codly:2.0.0" as package

#let _codly-setters = {
  let exports = dictionary(package)
  let setters = (block: package.set_)
  for name in exports.keys() {
    if name.ends-with("-set_") {
      setters.insert(name.slice(0, name.len() - 5), exports.at(name))
    }
  }
  setters
}

/// Configure Codly 2 without a theme. Presence activates by default; option-only
/// patches inherit an explicit enable value. Disabling retains all options.
/// Each named component dictionary is forwarded to its Codly `*-set_` rule;
/// `block` configures the main `codly.set_` rule and `theme` selects a preset.
/// -> dictionary
#let codly(
  /// Explicit activation/deactivation; omission inherits. -> bool
  enable: config.util.default-value,
  /// Named options forwarded to Codly, merged recursively; arrays replace.
  ..options,
) = {
  config.validation.validate-enable(enable)
  assert(options.pos().len() == 0, message: "Codly options must be named")
  for (name, value) in options.named().pairs() {
    assert(
      name == "theme" or name in _codly-setters,
      message: "Unknown Codly component `" + name + "`",
    )
    assert(
      if name == "theme" { type(value) == str } else {
        type(value) == dictionary
      },
      message: if name == "theme" {
        "Codly theme must be a preset name"
      } else { "Codly component options must be dictionaries" },
    )
  }
  (
    feature: (
      codly: config.util.get-dict-without-default((
        enable: enable,
        options: options.named(),
      )),
    ),
  )
}

#let _codly-layer(rule, body) = {
  show: rule
  body
}

#let _codly-convert(body) = {
  show raw.where(block: true): package.new
  body
}

// Wraps the rendered document in scoped Codly rules. Keeping these rules in
// content scopes (rather than in a document show callback) is required by
// Codly 2's Elembic-based set rules.
#let _codly-scope(body, options, enabled) = {
  if not enabled { return body }
  let result = _codly-convert(body)
  if "theme" in options {
    result = _codly-layer(package.theme(options.theme), result)
  }
  for (name, values) in options.pairs() {
    if name != "theme" {
      result = _codly-layer(_codly-setters.at(name)(..values), result)
    }
  }
  result
}
