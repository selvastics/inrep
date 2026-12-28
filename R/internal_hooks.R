validate_model <- function(model) {
  if (is.null(model) || !is.character(model) || length(model) != 1L || nchar(model) == 0L) {
    stop(
      "Invalid 'model'. Provide a single non-empty character string (e.g., 'GRM', '2PL').",
      call. = FALSE
    )
  }

  model <- toupper(trimws(model))
  # Only these models are handled by estimate_ability() and item selection;
  # any other polytomous model would be treated as a dichotomous one.
  allowed <- c("GRM", "1PL", "2PL", "3PL")
  if (!model %in% allowed) {
    stop(
      sprintf(
        "Invalid 'model': %s. Supported values: %s",
        shQuote(model),
        paste(allowed, collapse = ", ")
      ),
      call. = FALSE
    )
  }

  model
}

validate_theme <- function(theme) {
  if (is.null(theme)) {
    return(NULL)
  }

  if (is.list(theme)) {
    return(theme)
  }

  if (!is.character(theme) || length(theme) != 1L || nchar(trimws(theme)) == 0L) {
    stop(
      "Invalid 'theme'. Provide NULL, a non-empty single character string, or a theme configuration list.",
      call. = FALSE
    )
  }

  trimws(theme)
}

initialize_session_dataset <- function(config, item_bank, study_key, session = NULL) {
  if (is.null(session) && shiny::isRunning()) {
    session <- shiny::getDefaultReactiveDomain()
  }
  if (is.null(session) || is.null(session$userData)) {
    return(NULL)
  }

  dataset <- data.frame(
    section = character(0),
    page_id = character(0),
    stage = character(0),
    current_page = integer(0),
    timestamp = as.POSIXct(character(0)),
    study_key = character(0),
    config_name = character(0),
    n_items = integer(0),
    data_json = character(0),
    stringsAsFactors = FALSE
  )

  attr(dataset, "meta") <- list(
    study_key = study_key,
    created_at = Sys.time(),
    config_name = config$name %||% NA_character_,
    n_items = if (!is.null(item_bank)) nrow(item_bank) else NA_integer_
  )

  session$userData$session_dataset <- dataset
  dataset
}

get_session_dataset <- function(session = NULL) {
  if (is.null(session) && shiny::isRunning()) {
    session <- shiny::getDefaultReactiveDomain()
  }
  if (is.null(session) || is.null(session$userData)) {
    return(NULL)
  }
  session$userData$session_dataset %||% NULL
}

update_session_dataset <- function(section, data, page_id = NULL, stage = NULL, current_page = NULL, session = NULL) {
  if (is.null(session) && shiny::isRunning()) {
    session <- shiny::getDefaultReactiveDomain()
  }
  if (is.null(session) || is.null(session$userData)) {
    return(invisible(FALSE))
  }

  ds <- session$userData$session_dataset %||% NULL
  if (is.null(ds)) {
    ds <- data.frame(
      section = character(0),
      page_id = character(0),
      stage = character(0),
      current_page = integer(0),
      timestamp = as.POSIXct(character(0)),
      study_key = character(0),
      config_name = character(0),
      n_items = integer(0),
      data_json = character(0),
      stringsAsFactors = FALSE
    )
  }

  meta <- attr(ds, "meta") %||% list()
  safe_json <- tryCatch(
    jsonlite::toJSON(data, auto_unbox = TRUE, null = "null"),
    error = function(e) jsonlite::toJSON(list(error = e$message), auto_unbox = TRUE)
  )

  ds <- rbind(
    ds,
    data.frame(
      section = as.character(section),
      page_id = as.character(page_id %||% NA_character_),
      stage = as.character(stage %||% NA_character_),
      current_page = as.integer(current_page %||% NA_integer_),
      timestamp = Sys.time(),
      study_key = as.character(meta$study_key %||% NA_character_),
      config_name = as.character(meta$config_name %||% NA_character_),
      n_items = as.integer(meta$n_items %||% NA_integer_),
      data_json = as.character(safe_json),
      stringsAsFactors = FALSE
    )
  )

  attr(ds, "meta") <- meta
  session$userData$session_dataset <- ds
  invisible(TRUE)
}
