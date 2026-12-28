#' JavaScript for debug mode
#'
#' Returns a script tag that adds hotkeys for testing a study in the browser:
#' Ctrl+A fills the current page, Ctrl+Q and Ctrl+Y click through the whole
#' study (normal and fast). The script fills inputs with synthetic values,
#' ticks consent checkboxes and overrides the browser's Ctrl+A (select all).
#' Data collected with debug mode on are not participant data; keep
#' \code{debug_mode = FALSE} for real data collection.
#'
#' @param debug_mode Logical. If \code{FALSE}, returns \code{NULL}.
#' @return A \code{shiny::tags$script} object, or \code{NULL}.
#' @keywords internal
#' @export
generate_debug_mode_js <- function(debug_mode = FALSE) {
  if (!debug_mode) return(NULL)

  shiny::tags$script(shiny::HTML(.inrep_asset("debug.js")))
}

# Text of a CSS or JavaScript file in inst/www. The files are written into the
# page, so a study needs no resource path on the server.
.inrep_asset <- function(file) {
  path <- system.file("www", file, package = "inrep", mustWork = TRUE)
  paste(readLines(path, encoding = "UTF-8", warn = FALSE), collapse = "\n")
}
