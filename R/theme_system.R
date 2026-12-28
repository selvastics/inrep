#' Theme functions
#'
#' Loading of the CSS theme files in \code{inst/themes} and font rules added to
#' every theme.
#'
#' @name theme_system
#' @keywords internal
NULL

# CSS loading ----

#' Get Theme CSS
#'
#' Loads theme CSS from file system
#'
#' @param theme Theme name or configuration
#' @param custom_css Additional custom CSS
#' @param theme_config Named list of theme parameters
#' @return CSS string
#' @export
get_theme_css <- function(theme = "Light", custom_css = NULL, theme_config = NULL) {
  # Normalize theme name to lowercase for file lookup
  theme_lower <- tolower(as.character(theme))

  # Check if theme is a built-in theme or custom configuration
  if (is.list(theme)) {
    # Custom theme configuration provided
    theme_css <- generate_theme_css_from_config(theme)
  } else {
    # Load from file system
    # Build path to theme CSS file
    theme_file <- system.file(
      "themes",
      paste0(theme_lower, ".css"),
      package = "inrep"
    )

    # Check if theme file exists
    if (!file.exists(theme_file)) {
      warning(sprintf("Theme '%s' not found, using 'light' theme", theme))
      theme_file <- system.file("themes", "light.css", package = "inrep")
    }

    theme_css <- if (file.exists(theme_file)) {
      css_lines <- readLines(theme_file, warn = FALSE, encoding = "UTF-8")
      # A byte order mark inside a <style> element becomes part of the first
      # selector, so the theme's first rule (usually :root) would not apply.
      if (length(css_lines) > 0) {
        css_lines[1] <- sub(paste0("^", intToUtf8(0xFEFF)), "", css_lines[1])
      }
      paste(css_lines, collapse = "\n")
    } else {
      generate_fallback_css()
    }
  }

  # Add theme_config overrides if provided
  if (!is.null(theme_config)) {
    theme_css <- add_theme_config_overrides(theme_css, theme_config)
  }

  # Ensure font consistency
  theme_css <- ensure_font_consistency(theme_css)

  # Add custom CSS if provided
  if (!is.null(custom_css)) {
    theme_css <- paste(theme_css, custom_css, sep = "\n")
  }

  return(theme_css)
}

#' Generate CSS from theme configuration
#'
#' @param config Theme configuration list
#' @return CSS string
#' @keywords internal
#' @export
generate_theme_css_from_config <- function(config) {
  css <- ":root{\n"

  # Colors
  colors <- config$colors %||% list()
  css <- paste0(css, sprintf("  --primary-color: %s;\n", colors$primary %||% "#007bff"))
  css <- paste0(css, sprintf("  --secondary-color: %s;\n", colors$secondary %||% "#6c757d"))
  css <- paste0(css, sprintf("  --success-color: %s;\n", colors$success %||% "#28a745"))
  css <- paste0(css, sprintf("  --info-color: %s;\n", colors$info %||% "#17a2b8"))
  css <- paste0(css, sprintf("  --warning-color: %s;\n", colors$warning %||% "#ffc107"))
  css <- paste0(css, sprintf("  --danger-color: %s;\n", colors$danger %||% "#dc3545"))
  css <- paste0(css, sprintf("  --background-color: %s;\n", colors$background %||% "#ffffff"))
  css <- paste0(css, sprintf("  --surface-color: %s;\n", colors$surface %||% "#f8f9fa"))
  css <- paste0(css, sprintf("  --text-color: %s;\n", colors$text %||% "#212529"))
  css <- paste0(css, sprintf("  --text-secondary-color: %s;\n", colors$text_secondary %||% "#6c757d"))
  css <- paste0(css, sprintf("  --border-color: %s;\n", colors$border %||% "#dee2e6"))

  # Typography
  fonts <- config$fonts %||% list()
  css <- paste0(css, sprintf("  --font-heading: %s;\n", fonts$heading %||% "system-ui, sans-serif"))
  css <- paste0(css, sprintf("  --font-body: %s;\n", fonts$body %||% "system-ui, sans-serif"))
  css <- paste0(css, sprintf("  --font-mono: %s;\n", fonts$mono %||% "monospace"))

  # Layout
  borders <- config$borders %||% list()
  css <- paste0(css, sprintf("  --border-radius: %s;\n", borders$radius %||% "8px"))
  css <- paste0(css, sprintf("  --border-width: %s;\n", borders$width %||% "1px"))

  css <- paste0(css, "}\n")

  return(css)
}

#' Add theme configuration overrides to existing CSS
#'
#' Appends a \code{:root} block that sets only the variables given in
#' \code{config}. Because it comes after the theme's own \code{:root} block,
#' these values take precedence; all other theme variables are kept.
#'
#' @param css Existing CSS string
#' @param config Theme configuration overrides: a list with optional
#'   elements \code{colors}, \code{fonts} and \code{borders}, named as in
#'   \code{generate_theme_css_from_config()}.
#' @return Modified CSS string
#' @keywords internal
#' @export
add_theme_config_overrides <- function(css, config) {
  var_map <- list(
    colors = c(primary = "--primary-color", secondary = "--secondary-color",
               success = "--success-color", info = "--info-color",
               warning = "--warning-color", danger = "--danger-color",
               background = "--background-color", surface = "--surface-color",
               text = "--text-color", text_secondary = "--text-secondary-color",
               border = "--border-color"),
    fonts = c(heading = "--font-heading", body = "--font-body", mono = "--font-mono"),
    borders = c(radius = "--border-radius", width = "--border-width")
  )

  declarations <- character(0)
  for (group in names(var_map)) {
    values <- config[[group]]
    if (is.null(values)) next
    for (key in intersect(names(var_map[[group]]), names(values))) {
      declarations <- c(declarations,
                        sprintf("  %s: %s;", var_map[[group]][[key]], values[[key]]))
    }
  }

  if (length(declarations) == 0) {
    return(css)
  }
  paste(css, paste0(":root {\n", paste(declarations, collapse = "\n"), "\n}"), sep = "\n")
}

#' Generate fallback CSS
#'
#' @return Basic CSS fallback
#' @keywords internal
#' @export
generate_fallback_css <- function() {
  return('
:root {
  --primary-color: #007bff;
  --secondary-color: #6c757d;
  --success-color: #28a745;
  --info-color: #17a2b8;
  --warning-color: #ffc107;
  --danger-color: #dc3545;
  --background-color: #ffffff;
  --surface-color: #f8f9fa;
  --text-color: #212529;
  --text-secondary-color: #6c757d;
  --border-color: #dee2e6;
  --font-heading: system-ui, sans-serif;
  --font-body: system-ui, sans-serif;
  --font-mono: monospace;
  --border-radius: 8px;
  --border-width: 1px;
}

body {
  font-family: var(--font-body);
  background-color: var(--background-color);
  color: var(--text-color);
  margin: 0;
  padding: 0;
  min-height: 100vh;
}')
}

#' Get Available Themes
#' 
#' Lists the CSS theme files in \code{inst/themes} (names usable as
#' \code{theme} in \code{create_study_config()}).
#'
#' @return Character vector of theme names
#' @export
get_available_themes <- function() {
  theme_dir <- system.file("themes", package = "inrep")
  
  if (dir.exists(theme_dir)) {
    theme_files <- list.files(theme_dir, pattern = "\\.css$", full.names = FALSE)
    # base.css holds structural rules, not a theme
    return(setdiff(gsub("\\.css$", "", theme_files), "base"))
  }
  
  return(c("light", "dark", "hildesheim"))
}

# Font rules ----

#' Ensure Font Consistency in Theme CSS
#'
#' Appends rules that apply the theme's body font to all text elements, and
#' rules that map both CSS variable naming schemes (\code{--primary-color} and
#' \code{--color-primary}) onto buttons, cards and form elements.
#'
#' @param theme_css The base theme CSS
#' @return The theme CSS with these rules appended
#' @keywords internal
#' @export
ensure_font_consistency <- function(theme_css) {
  # Check if the theme already defines a font-family variable
  has_font_family <- grepl("--font-family:", theme_css)

  # Add font consistency rules with fallback support
  font_consistency_css <- sprintf('
    /* Ensure font consistency across all elements */
    body,
    input,
    select,
    textarea,
    button,
    .btn,
    .shiny-input-container,
    .shiny-input-container label,
    .radio label,
    .checkbox label,
    .control-label,
    h1, h2, h3, h4, h5, h6,
    p, span, div, a,
    .selectize-input,
    .selectize-dropdown,
    .form-control,
    .question-text,
    .response-option,
    .answer-option,
    .progress-text,
    .card-title,
    .card-text {
      font-family: var(--font-body, var(--font-family, system-ui, sans-serif)) !important;
    }

    /* Ensure consistent font rendering */
    body {
      -webkit-font-smoothing: antialiased;
      -moz-osx-font-smoothing: grayscale;
      text-rendering: optimizeLegibility;
    }

    /* Fix font in specific Shiny elements */
    .shiny-text-output,
    .shiny-html-output,
    .shiny-plot-output,
    .shiny-table-output {
      font-family: var(--font-body, var(--font-family, system-ui, sans-serif)) !important;
    }

    /* Fix font in radio buttons and checkboxes */
    input[type="radio"] + span,
    input[type="checkbox"] + span,
    .radio-inline,
    .checkbox-inline {
      font-family: var(--font-body, var(--font-family, system-ui, sans-serif)) !important;
    }

    /* Fix font in progress indicators */
    .progress-bar,
    .progress-text,
    .question-counter {
      font-family: var(--font-body, var(--font-family, system-ui, sans-serif)) !important;
    }

    /* Fix font in buttons */
    .btn,
    button,
    input[type="submit"],
    input[type="button"],
    .action-button {
      font-family: var(--font-body, var(--font-family, system-ui, sans-serif)) !important;
    }

    /* Visible keyboard focus */
    *:focus {
      outline: 2px solid var(--primary-color, var(--color-primary, #007bff));
      outline-offset: 2px;
    }

    .btn:focus, button:focus {
      outline: 2px solid var(--primary-color, var(--color-primary, #007bff));
      outline-offset: 2px;
      box-shadow: 0 0 0 4px rgba(0, 123, 255, 0.2);
    }

    /* Support for both naming conventions */
    .btn-primary, .btn-klee {
      background-color: var(--primary-color, var(--color-primary, #007bff)) !important;
      border-color: var(--primary-color, var(--color-primary, #007bff)) !important;
      color: white !important;
    }

    .btn-primary:hover, .btn-klee:hover {
      background-color: var(--secondary-color, var(--color-secondary, #6c757d)) !important;
      border-color: var(--secondary-color, var(--color-secondary, #6c757d)) !important;
    }

    .text-primary {
      color: var(--primary-color, var(--color-primary, #007bff)) !important;
    }

    .text-secondary {
      color: var(--text-secondary-color, var(--color-text-secondary, #6c757d)) !important;
    }

    .text-success {
      color: var(--success-color, var(--color-success, #28a745)) !important;
    }

    .text-warning {
      color: var(--warning-color, var(--color-warning, #ffc107)) !important;
    }

    .text-danger {
      color: var(--danger-color, var(--color-danger, #dc3545)) !important;
    }

    .text-info {
      color: var(--info-color, var(--color-info, #17a2b8)) !important;
    }

    /* Card styles with dual support */
    .card, .assessment-card {
      background-color: var(--surface-color, var(--color-surface, #f8f9fa)) !important;
      border: var(--border-width, 1px) solid var(--border-color, var(--color-border, #dee2e6)) !important;
      border-radius: var(--border-radius, 8px) !important;
    }

    /* Form elements with dual support */
    input, select, textarea {
      border: var(--border-width, 1px) solid var(--border-color, var(--color-border, #dee2e6)) !important;
      border-radius: var(--border-radius, 8px) !important;
      background: var(--background-color, var(--color-background, #ffffff)) !important;
      color: var(--text-color, var(--color-text, #212529)) !important;
    }

    input:focus, select:focus, textarea:focus {
      border-color: var(--primary-color, var(--color-primary, #007bff)) !important;
      box-shadow: 0 0 0 3px rgba(0, 123, 255, 0.1) !important;
    }%s', if (has_font_family) {
    "\n\n    /* Font family already defined in theme */"
  } else {
    "\n\n    /* Define fallback font family */
    :root {
      --font-family: var(--font-body, system-ui, -apple-system, 'Segoe UI', Roboto, sans-serif);
    }"
  })

  # Combine the CSS
  paste0(theme_css, "\n", font_consistency_css)
}

# Primary color of a built-in theme for elements that are colored in R (progress
# indicator, PDF button, ability plot). theme_config$primary_color wins. "light"
# is the color used for the Light theme, default the one for other themes.
#' @noRd
.inrep_theme_primary <- function(theme, theme_config = NULL, light = "#007bff", default = "#007bff") {
  if (!is.null(theme_config$primary_color)) return(theme_config$primary_color)
  if (!is.character(theme) || !nzchar(theme)) return(default)

  switch(tolower(theme),
    "light" = light,
    "midnight" = "#6366f1",
    "sunset" = "#ff6f61",
    "forest" = "#2e7d32",
    "ocean" = "#0288d1",
    "berry" = "#c2185b",
    "hildesheim" = "#e8041c",
    "professional" = "#2c3e50",
    "clinical" = "#A23B72",
    "research" = "#007bff",
    "sepia" = "#8B4513",
    "paper" = "#005073",
    "monochrome" = "#333333",
    "large-text" = "#2E5BBA",
    "inrep" = "#000000",
    "high-contrast" = "#000000",
    "dyslexia-friendly" = "#005F73",
    "darkblue" = "#64ffda",
    "dark-mode" = "#00D4AA",
    "colorblind-safe" = "#0072B2",
    "vibrant" = "#e74c3c",
    default
  )
}
