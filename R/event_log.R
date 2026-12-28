# Log of what a participant does in the study (log_data = TRUE)
#
# Events are collected in session$userData$event_log and written to one CSV
# file per participant, with the columns
#   participant, study_key, time, page, event, element, value, seconds
# The browser part is inst/www/log.js.

.inrep_log_start <- function(session) {
  log <- new.env(parent = emptyenv())
  log$events <- list()
  log$page <- NA_character_
  log$page_start <- Sys.time()
  session$userData$event_log <- log
  invisible(log)
}

.inrep_log_event <- function(session, event, element = NULL, value = NULL, seconds = NULL) {
  log <- session$userData$event_log
  if (is.null(log)) return(invisible(FALSE))
  text <- function(x) if (length(x) == 0) NA_character_ else paste(as.character(unlist(x)), collapse = ";")
  log$events[[length(log$events) + 1L]] <- data.frame(
    time = format(Sys.time(), "%Y-%m-%d %H:%M:%OS3"),
    page = log$page,
    event = event,
    element = text(element),
    value = text(value),
    seconds = if (is.null(seconds)) NA_real_ else round(seconds, 2)
  )
  invisible(TRUE)
}

# Closes the current page with the time spent on it and starts the next one
.inrep_log_page <- function(session, page) {
  log <- session$userData$event_log
  if (is.null(log) || identical(log$page, page)) return(invisible(FALSE))
  if (!is.na(log$page)) .inrep_log_event(session, "page", seconds = .inrep_log_seconds(log))
  log$page <- page
  log$page_start <- Sys.time()
  invisible(TRUE)
}

.inrep_log_seconds <- function(log) {
  as.numeric(difftime(Sys.time(), log$page_start, units = "secs"))
}

# Writes the events so far, with the time on the current page up to now.
# Replaces the participant's file.
.inrep_write_event_log <- function(session, participant, study_key, dir) {
  log <- session$userData$event_log
  if (is.null(log)) return(invisible(NULL))
  before <- log$events
  if (!is.na(log$page)) .inrep_log_event(session, "page", seconds = .inrep_log_seconds(log))
  events <- log$events
  log$events <- before
  if (length(events) == 0) return(invisible(NULL))

  out <- cbind(participant = participant, study_key = study_key, do.call(rbind, events))
  if (!dir.exists(dir)) dir.create(dir, recursive = TRUE)
  file <- file.path(dir, paste0(gsub("[^A-Za-z0-9_-]", "_", participant), ".csv"))
  writeBin(.webdav_body(out, na = "NA"), file)
  invisible(file)
}
