#let config-state = state("oderso-config", (:))

#let config() = context {
  return config-state.at(here())
}

/// Internal state to track whether we are currently rendering an outline.
/// -> state
#let in-outline-state = state("in-outline", false)
#let in-outline = context {
  return in-outline-state.at(here())
}
