# Session log and backup used by launch_study() ----
#
# Several participants can share one R process (e.g. on shinyapps.io), so the
# reactive values, the start time and the session id belong to a participant's
# Shiny session and are kept in session$userData. .session_state holds what
# belongs to the whole process: log file and time limit. It also stands in when
# no Shiny session is active.

.session_state <- new.env()
.session_state$session_start_time <- NULL
.session_state$last_activity <- NULL
.session_state$max_session_time <- NULL

# State of the current participant, or of the process outside a session
.inrep_current_state <- function(create = FALSE) {
  user_data <- shiny::getDefaultReactiveDomain()$userData
  if (!is.environment(user_data)) return(.session_state)
  if (is.null(user_data$.inrep_session_state)) {
    if (!create) return(.session_state)
    state <- new.env(parent = emptyenv())
    state$session_start_time <- Sys.time()
    state$last_activity <- Sys.time()
    user_data$.inrep_session_state <- state
  }
  user_data$.inrep_session_state
}

# Notes the participant's reactive values and the folder for the backup file
register_session_objects <- function(rv, backup_dir = tempdir()) {
  state <- .inrep_current_state(create = TRUE)
  state$rv <- rv
  state$backup_dir <- backup_dir
  invisible(TRUE)
}

# Session id used in the log and in the backup's file name: the
# participant's id once launch_study() has set it, else the process id.
.inrep_state_id <- function(state) {
  id <- NULL
  rv <- state$rv
  if (!is.null(rv) && shiny::is.reactivevalues(rv)) {
    id <- tryCatch(shiny::isolate(rv$unique_session_id), error = function(e) NULL)
  }
  id %||% state$session_id %||% .session_state$session_id %||% "unknown"
}

# Replaces credentials in nested lists. Only whole words in the element names
# count ("webdav_password", "share.token"), so that "authoritarianism" is kept.
.inrep_redact_list <- function(x) {
  if (!is.list(x) || is.data.frame(x) || shiny::is.reactivevalues(x) || length(x) == 0) return(x)

  secret <- "(^|[._ -])(password|passwd|token|secret|authorization|auth)([._ -]|$)"
  out <- unclass(x)
  nms <- names(out)
  for (i in seq_along(out)) {
    if (!is.null(nms) && !is.na(nms[[i]]) && grepl(secret, nms[[i]], ignore.case = TRUE)) {
      if (!is.null(out[[i]])) out[[i]] <- "<redacted>"
    } else if (is.list(out[[i]])) {
      out[[i]] <- .inrep_redact_list(out[[i]])
    }
  }
  attributes(out) <- attributes(x)
  out
}

#' Start the session log
#'
#' Sets the time limit in \code{.session_state} and creates the log file
#' \code{tempdir()/inrep_session_<id>.log}. Called once per
#' \code{launch_study()} call; participants get their own start time in
#' \code{register_session_objects()}.
#'
#' @param max_session_time Maximum session time in seconds (default: 7200 = 2 hours)
#' @noRd
initialize_session_log <- function(max_session_time = 7200) {
  .session_state$session_start_time <- Sys.time()
  .session_state$last_activity <- Sys.time()
  .session_state$max_session_time <- max_session_time

  session_id <- generate_session_id()
  .session_state$session_id <- session_id
  .session_state$log_file <- file.path(tempdir(), paste0("inrep_session_", session_id, ".log"))

  log_session_event("SESSION_INIT", "Session log started",
                    list(max_time = max_session_time))
  invisible(NULL)
}

#' Session ID
#'
#' Time stamp (with milliseconds), process id and eight random hex digits from
#' R's random number generator.
#'
#' @return Character string
#' @noRd
generate_session_id <- function() {
  timestamp <- format(Sys.time(), "%Y%m%d_%H%M%S_%OS3")
  process_id <- Sys.getpid()
  hash_suffix <- substring(paste0(as.hexmode(sample(256, 4, replace = TRUE) - 1L), collapse = ""), 1, 8)

  paste0("SESS_", timestamp, "_", process_id, "_", hash_suffix)
}

#' Log a session event
#'
#' One line per event: time, session id, type, message and details as JSON.
#'
#' @param event_type Type of event (e.g., "SESSION_INIT", "DATA_SAVE", "ERROR")
#' @param message Event description
#' @param details Additional event details as list
#' @noRd
log_session_event <- function(event_type, message, details = NULL) {
  if (is.null(.session_state$log_file)) return(invisible())

  tryCatch({
    # jsonlite warns on atomic vectors with names
    if (is.vector(details) && !is.list(details)) details <- as.list(details)
    log_line <- paste0(
      "[", format(Sys.time(), "%Y-%m-%d %H:%M:%S"), "] ",
      .inrep_state_id(.inrep_current_state()), " ",
      event_type, ": ",
      message,
      if (!is.null(details)) paste0(" | ", jsonlite::toJSON(details, auto_unbox = TRUE)) else "",
      "\n"
    )
    cat(log_line, file = .session_state$log_file, append = TRUE)
  }, error = function(e) {
    message("Session logging failed: ", e$message)
  })

  # Only these two also go to the console
  if (event_type %in% c("SESSION_INIT", "ERROR")) {
    message(sprintf("[SESSION] %s: %s", event_type, message))
  }
  invisible()
}

#' Note the time of the last activity
#'
#' Called after every flush to the browser; the log gets one line per minute.
#' @noRd
update_activity <- function() {
  state <- .inrep_current_state()
  now <- Sys.time()
  state$last_activity <- now
  if (is.null(state$activity_logged) || difftime(now, state$activity_logged, units = "secs") >= 60) {
    state$activity_logged <- now
    log_session_event("ACTIVITY", "User activity detected")
  }
  invisible()
}

# FALSE once max_session_time seconds have passed since the session started
is_session_valid <- function() {
  state <- .inrep_current_state()
  if (is.null(state$session_start_time)) return(FALSE)
  elapsed_time <- as.numeric(difftime(Sys.time(), state$session_start_time, units = "secs"))
  elapsed_time <= (.session_state$max_session_time %||% Inf)
}

#' Save the current participant's state
#'
#' Writes the reactive values registered with \code{register_session_objects()}
#' to \code{<participant id>.rds} in the backup folder, without configuration
#' and credentials. Every call replaces the participant's file; the files of
#' other participants are not touched.
#'
#' @param force Save even after the session time limit
#' @return Logical indicating if a file was written
#' @noRd
preserve_session_data <- function(force = FALSE) {
  if (!force && !is_session_valid()) return(FALSE)

  tryCatch({
    state <- .inrep_current_state()
    values <- get_session_data()
    if (is.null(values)) return(FALSE)

    id <- gsub("[^A-Za-z0-9_-]", "_", .inrep_state_id(state))
    dir <- state$backup_dir
    if (!dir.exists(dir)) dir.create(dir, recursive = TRUE)
    file <- file.path(dir, paste0(id, ".rds"))
    # Written next to the target and renamed, so that a crash during writing
    # does not destroy the previous backup
    part <- paste0(file, ".part")
    saveRDS(values, part)
    file.rename(part, file)
  }, error = function(e) {
    log_session_event("ERROR", "Session backup could not be written",
                      list(error = conditionMessage(e)))
    FALSE
  })
}

# The participant's reactive values as a list, NULL without a participant. Read
# in isolate(): the function is also called while a page is rendered, which must
# not depend on every reactive value.
get_session_data <- function() {
  rv <- .inrep_current_state()$rv
  if (is.null(rv) || !shiny::is.reactivevalues(rv)) return(NULL)
  values <- shiny::isolate(shiny::reactiveValuesToList(rv))
  values[c("config", "results_page_content_cache", grep("^webdav_", names(values), value = TRUE))] <- NULL
  # What participants entered is never redacted, whatever it is called
  answers <- c("demo_data", "responses", "item_responses", "cat_result", "session_dataset")
  other <- setdiff(names(values), answers)
  values[other] <- .inrep_redact_list(values[other])
  values
}

#' End of a participant's session
#'
#' Saves the state once more and logs the end. Other
#' participants in the same R process are not affected.
#'
#' @param save_final_data Whether to save final data before cleanup
#' @noRd
cleanup_session <- function(save_final_data = TRUE) {
  if (save_final_data) preserve_session_data(force = TRUE)
  log_session_event("SESSION_CLEANUP", "Session ended")
  invisible()
}

#' Session status
#'
#' @return List with current session status
#' @noRd
get_session_status <- function() {
  state <- .inrep_current_state()
  if (is.null(state$session_start_time)) {
    return(list(active = FALSE, message = "No active session"))
  }

  elapsed_time <- as.numeric(difftime(Sys.time(), state$session_start_time, units = "secs"))
  max_time <- .session_state$max_session_time

  list(
    active = TRUE,
    session_id = .inrep_state_id(state),
    start_time = state$session_start_time,
    elapsed_time = elapsed_time,
    remaining_time = max(0, max_time - elapsed_time),
    max_time = max_time,
    log_file = .session_state$log_file
  )
}
