# Session log and temporary backup used by launch_study() ----
#
# Several participants can share one R process (e.g. on shinyapps.io), so the
# tracked objects, the start time and the session id belong to a participant's
# Shiny session and are kept in session$userData. .session_state holds what
# belongs to the whole process: log file, logging switch and time limit. It
# also stands in when no Shiny session is active.

# Package-level session state
.session_state <- new.env()
.session_state$session_start_time <- NULL
.session_state$last_activity <- NULL
.session_state$max_session_time <- NULL
.session_state$tracked_objects <- list()

# State of the current participant, or of the process outside a session
.inrep_current_state <- function(create = FALSE) {
  user_data <- shiny::getDefaultReactiveDomain()$userData
  if (!is.environment(user_data)) return(.session_state)
  if (is.null(user_data$.inrep_session_state)) {
    if (!create) return(.session_state)
    state <- new.env(parent = emptyenv())
    state$session_start_time <- Sys.time()
    state$last_activity <- Sys.time()
    state$tracked_objects <- list()
    user_data$.inrep_session_state <- state
  }
  user_data$.inrep_session_state
}

register_session_objects <- function(
  rv = NULL,
  config = NULL,
  item_bank = NULL,
  responses = NULL,
  ability_estimates = NULL
) {
  state <- .inrep_current_state(create = TRUE)
  if (!is.null(rv)) state$tracked_objects$rv <- rv
  if (!is.null(config)) state$tracked_objects$config <- config
  if (!is.null(item_bank)) state$tracked_objects$item_bank <- item_bank
  if (!is.null(responses)) state$tracked_objects$responses <- responses
  if (!is.null(ability_estimates)) state$tracked_objects$ability_estimates <- ability_estimates

  invisible(TRUE)
}

# Session id used in the log and in the backup's file name: the
# participant's id once launch_study() has set it, else the process id.
.inrep_state_id <- function(state) {
  id <- NULL
  rv <- state$tracked_objects$rv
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
#' @param data_preservation_interval,keep_alive_interval Written to the log only
#' @param enable_logging Whether to write the session log
#' @return List with session configuration
#' @noRd
initialize_robust_session <- function(
  max_session_time = 7200,
  data_preservation_interval = 30,
  keep_alive_interval = 10,
  enable_logging = TRUE
) {
  .session_state$session_start_time <- Sys.time()
  .session_state$last_activity <- Sys.time()
  .session_state$max_session_time <- max_session_time
  .session_state$enable_logging <- enable_logging

  session_id <- generate_session_id()
  .session_state$session_id <- session_id
  .session_state$log_file <- file.path(tempdir(), paste0("inrep_session_", session_id, ".log"))

  log_session_event("SESSION_INIT", "Robust session management initialized",
                    list(max_time = max_session_time,
                         data_interval = data_preservation_interval,
                         keep_alive_interval = keep_alive_interval))

  list(
    session_id = session_id,
    start_time = .session_state$session_start_time,
    max_time = max_session_time,
    log_file = .session_state$log_file
  )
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

#' Log Session Events
#'
#' One line per event: time, session id, type, message and details as JSON.
#'
#' @param event_type Type of event (e.g., "SESSION_INIT", "DATA_SAVE", "ERROR")
#' @param message Event description
#' @param details Additional event details as list
#' @noRd
log_session_event <- function(event_type, message, details = NULL) {
  if (!isTRUE(.session_state$enable_logging) || is.null(.session_state$log_file)) return(invisible())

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

#' Update Last Activity Time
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

#' Save the current participant's data to tempdir()
#'
#' Writes the objects registered with \code{register_session_objects()} to
#' \code{tempdir()/inrep_data_<session id>.rds}, credentials redacted. Each
#' participant has one file, which every call overwrites. The file is not
#' encrypted and is deleted with \code{tempdir()} when R ends normally; it is
#' there for the case that R stops before the study has saved the data.
#'
#' @param force Save even after the session time limit
#' @return Logical indicating if a file was written
#' @noRd
preserve_session_data <- function(force = FALSE) {
  if (!force && !is_session_valid()) return(FALSE)

  tryCatch({
    session_data <- get_session_data()
    if (is.null(session_data$reactive_values)) return(FALSE)

    id <- gsub("[^A-Za-z0-9._-]", "_", .inrep_state_id(.inrep_current_state()))
    file <- file.path(tempdir(), paste0("inrep_data_", id, ".rds"))
    # Written next to the target and renamed, so that a crash during writing
    # does not destroy the previous backup
    part <- paste0(file, ".part")
    saveRDS(session_data, part)
    file.rename(part, file)
  }, error = function(e) {
    log_session_event("DATA_PRESERVATION_ERROR", "Failed to preserve session data",
                      list(error = conditionMessage(e)))
    FALSE
  })
}

#' Collect the tracked session objects
#'
#' Read in \code{isolate()}: the function is also called while a page is
#' rendered, which must not depend on every reactive value.
#'
#' @return List with current session data
#' @noRd
get_session_data <- function() {
  state <- .inrep_current_state()
  tracked <- state$tracked_objects
  session_data <- list()

  if (!is.null(tracked$rv) && shiny::is.reactivevalues(tracked$rv)) {
    values <- shiny::isolate(shiny::reactiveValuesToList(tracked$rv))
    values$config <- NULL  # stored once, below
    # What participants entered is never redacted, whatever it is called
    answers <- intersect(names(values), c("demo_data", "responses", "item_responses",
                                          "cat_result", "session_dataset"))
    other <- setdiff(names(values), answers)
    values[other] <- .inrep_redact_list(values[other])
    session_data$reactive_values <- values
  }

  for (obj_name in c("config", "item_bank", "responses", "ability_estimates")) {
    obj <- tracked[[obj_name]]
    if (!is.null(obj) && length(obj) > 0) {
      session_data[[obj_name]] <- if (obj_name == "config") .inrep_redact_list(obj) else obj
    }
  }

  session_data$session_metadata <- list(
    session_id = .inrep_state_id(state),
    start_time = state$session_start_time,
    last_activity = state$last_activity,
    max_time = .session_state$max_session_time
  )

  session_data
}

#' Clean Up Session
#'
#' Saves the current participant's data once more and logs the end. Other
#' participants in the same R process are not affected.
#'
#' @param save_final_data Whether to save final data before cleanup
#' @noRd
cleanup_session <- function(save_final_data = TRUE) {
  if (save_final_data) preserve_session_data(force = TRUE)
  log_session_event("SESSION_CLEANUP", "Session ended")
  invisible()
}

#' Get Session Status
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
