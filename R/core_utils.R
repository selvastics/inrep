#' Core utilities
#'
#' Identifiers, logging, the session state list, and saving and reading
#' session files.
#'
#' @name core_utils
#' @keywords internal

NULL

# Utilities ----

#' Generate UUID
#'
#' Returns a random identifier in UUID version 4 format, drawn with
#' \code{sample()}. It therefore uses and advances R's random number
#' generator: after the same \code{set.seed()} the same identifiers are
#' produced. It is not suitable as a secret.
#'
#' @return Character string in UUID format.
#' @export
generate_uuid <- function() {
  hex <- c(0:9, "a", "b", "c", "d", "e", "f")
  paste0(
    paste0(sample(hex, 8, replace = TRUE), collapse = ""), "-",
    paste0(sample(hex, 4, replace = TRUE), collapse = ""), "-",
    "4", paste0(sample(hex, 3, replace = TRUE), collapse = ""), "-",
    sample(c("8", "9", "a", "b"), 1), paste0(sample(hex, 3, replace = TRUE), collapse = ""), "-",
    paste0(sample(hex, 12, replace = TRUE), collapse = "")
  )
}

# Operators ----

# Null-coalescing operator. Base R has %||% only from R 4.4.0, so the
# package defines its own.
#' @keywords internal
`%||%` <- function(x, y) {
  if (is.null(x)) y else x
}

# Session utilities ----

#' Session Utilities
#'
#' Utility functions for session initialization, validation, and cloud saving.
#'
#' @name session_utils
#' @importFrom jsonlite write_json
NULL

#' Initialize Reactive Values for Assessment Session
#'
#' @description
#' Initializes the reactive values object used by the Shiny study runtime.
#' It sets up the fields that track administered items, responses, timing, and
#' intermediate ability/SE estimates.
#'
#' @param config A study configuration object created by \code{\link{create_study_config}}.
#'   Must contain assessment parameters including model specifications, stopping criteria,
#'   and optional demographic requirements.
#'
#' @details
#' The returned object is a plain list. Downstream code treats it as a reactive
#' container (typically a Shiny \code{reactiveValues()} instance) and updates
#' fields as the session progresses.
#'
#' @return A list containing initialized reactive values:
#' \describe{
#'   \item{\code{stage}}{Current assessment stage ("demographics", "assessment", "complete")}
#'   \item{\code{demographics}}{Named list for demographic data collection (if specified)}
#'   \item{\code{administered}}{Integer vector of administered item indices}
#'   \item{\code{responses}}{List of participant responses with timestamps}
#'   \item{\code{current_ability}}{Current ability estimate (theta); starts at the prior mean}
#'   \item{\code{current_se}}{Current standard error of ability estimate}
#'   \item{\code{theta_history}}{Vector of ability estimates across items}
#'   \item{\code{se_history}}{Vector of standard errors across items}
#'   \item{\code{current_item}}{Currently displayed item information}
#'   \item{\code{item_info_cache}}{Cache for item information values}
#'   \item{\code{item_counter}}{Number of items administered}
#'   \item{\code{response_times}}{Vector of response times in seconds}
#'   \item{\code{start_time}}{Session start timestamp}
#'   \item{\code{session_start}}{Assessment start timestamp}
#'   \item{\code{error_message}}{Current error message (if any)}
#'   \item{\code{feedback_message}}{Current feedback message}
#'   \item{\code{cat_result}}{Final results (NULL until the assessment ends)}
#'   \item{\code{loading}}{Boolean indicating processing status}
#' }
#'
#' @examples
#' \dontrun{
#' # Create configuration with demographics
#' config <- create_study_config(
#'   name = "Cognitive Assessment",
#'   model = "2PL",
#'   max_items = 20,
#'   min_SEM = 0.3,
#'   demographics = c("age", "education", "gender")
#' )
#' 
#' # Initialize reactive values
#' rv <- init_reactive_values(config)
#' 
#' # Check initialization
#' rv$stage  # "demographics" (due to demographics requirement)
#' length(rv$demographics)  # 3 (age, education, gender)
#' rv$current_ability  # 0 (default prior mean)
#' rv$current_se  # 1 (default prior SD)
#' 
#' # Configuration without demographics
#' config_basic <- create_study_config(
#'   name = "Quick Assessment",
#'   model = "1PL",
#'   max_items = 10
#' )
#' 
#' rv_basic <- init_reactive_values(config_basic)
#' rv_basic$stage  # "assessment" (skip demographics)
#' rv_basic$demographics  # NULL
#' }
#'
#' @seealso 
#' \code{\link{create_study_config}} for creating configuration objects,
#' \code{\link{save_session_to_cloud}} for cloud storage
#'
#' @keywords internal
#' @export
init_reactive_values <- function(config) {
  # Validate config
  if (!is.list(config)) {
    message("Invalid config for reactive values initialization")
    stop("Invalid config for reactive values initialization")
  }
  
  rv <- list(
    stage = if (is.null(config$demographics)) "assessment" else "demographics",
    demographics = if (!is.null(config$demographics)) {
      setNames(vector("list", length(config$demographics)), config$demographics)
    } else NULL,
    administered = integer(0),
    responses = list(),
    current_ability = config$theta_prior[1] %||% 0,
    current_se = config$theta_prior[2] %||% 1,
    theta_history = numeric(0),
    se_history = numeric(0),
    current_item = NULL,
    item_info_cache = list(),
    item_counter = 0,
    response_times = numeric(0),
    start_time = Sys.time(),
    session_start = Sys.time(),
    error_message = NULL,
    feedback_message = NULL,
    cat_result = NULL,
    loading = FALSE
  )
  
  message("Initialized reactive values")
  return(rv)
}

#' Save Assessment Session Data to WebDAV
#'
#' @description
#' Uploads completed session data as JSON to a WebDAV endpoint using
#' \code{httr::PUT()}. This is a convenience helper; it does not implement
#' client-side encryption.
#'
#' @param rv A reactive values object containing session data, typically from
#'   a completed assessment with \code{cat_result} populated.
#' @param config A study configuration object created by \code{\link{create_study_config}}
#'   containing study metadata and storage parameters.
#' @param webdav_url Where to store the file: a Nextcloud/ownCloud share link,
#'   a public share WebDAV address, or any WebDAV folder URL. Several URLs may
#'   be given and are tried in order. See \code{\link{webdav_upload}} for the
#'   accepted forms. If \code{NULL}, cloud saving is skipped.
#' @param password Share password (public shares) or account/app password
#'   (plain WebDAV). \code{NULL} or \code{""} for no password.
#' @param session Optional Shiny session object. When provided, upload success or
#'   failure will be shown to the user via \code{shiny::showNotification()}.
#' @param share_token Token of a public share. Only needed when
#'   \code{webdav_url} is a bare \code{.../public.php/webdav/} address; share
#'   links contain the token already.
#' @param user User name for a plain (non-share) WebDAV folder.
#' @param item_bank Optional item bank. With it, the file also holds the
#'   \code{id} of each administered item.
#'
#' @details
#' Writes the JSON payload to a temporary file and uploads it with
#' \code{\link{webdav_upload}}, which handles share links, upload-only
#' shares, plain WebDAV servers and fallback hosts.
#'
#' @return Logical value indicating upload success:
#' \describe{
#'   \item{\code{TRUE}}{Session data successfully uploaded to cloud storage}
#'   \item{\code{FALSE}}{Upload failed due to network issues, authentication problems, or missing requirements}
#' }
#'
#' @examples
#' \dontrun{
#' # Complete session with results
#' config <- create_study_config(
#'   name = "Research Study",
#'   study_key = "STUDY2024_001",
#'   model = "2PL",
#'   max_items = 20
#' )
#' 
#' rv <- init_reactive_values(config)
#' # ... conduct assessment ...
#' rv$cat_result <- list(
#'   final_theta = 1.2,
#'   final_se = 0.35,
#'   items_administered = 15,
#'   total_time = 450
#' )
#' 
#' # Upload with a password
#' success <- save_session_to_cloud(
#'   rv, config,
#'   webdav_url = "https://cloud.example.org/remote.php/webdav/",
#'   password = Sys.getenv("WEBDAV_PASSWORD")
#' )
#' 
#' if (success) {
#'   message("Session data uploaded")
#' } else {
#'   warning("Upload failed; keep the local copy")
#' }
#' 
#' # Folder that accepts uploads without a password
#' save_session_to_cloud(rv, config, 
#'   webdav_url = "https://cloud.example.org/public.php/webdav/", 
#'   password = NULL)
#' }
#'
#' The file name is \code{<study_key>_<date>_<time>_<id>.json}, where the last
#' part is the end of the participant's session ID.
#'
#' @section Data Structure:
#' The uploaded JSON contains:
#' \itemize{
#'   \item \code{study_key}: Study identifier for data organization
#'   \item \code{participant}: The session ID that inrep assigns, as in the
#'     participant files of \code{save_data}
#'   \item \code{timestamp}: Upload time (local time, \code{"YYYY-MM-DD HH:MM:SS"})
#'   \item \code{cat_result}: \code{rv$cat_result} (responses, final estimate and SE, as stored by the study)
#'   \item \code{item_ids}: The \code{id}s of the administered items, in the
#'     order of \code{cat_result$responses}
#'   \item \code{demographics}: \code{rv$demo_data}
#'   \item \code{response_times}: Item-level response times in seconds
#'   \item \code{theta_history}: Ability estimate progression across items
#'   \item \code{se_history}: Standard error progression across items
#' }
#'
#' @section Security Note:
#' This function uploads plain JSON over HTTP(S). It does not encrypt the payload.
#' Use HTTPS and server-side access controls. If you require client-side encryption,
#' encrypt before writing/uploading.
#'
#' @seealso 
#' \code{\link{init_reactive_values}} for session initialization,
#' \code{\link{create_study_config}} for configuration with storage parameters
#'
#' @export
save_session_to_cloud <- function(rv, config, webdav_url = NULL, password = NULL, session = NULL,
                                  share_token = NULL, user = NULL, item_bank = NULL) {
  # Helper to notify user in Shiny UI (if session is available)
  notify_user <- function(msg, type = "error") {
    if (!is.null(session) && inherits(session, "ShinySession")) {
      tryCatch(
        shiny::showNotification(msg, type = type, duration = if (type == "error") 10 else 5),
        error = function(e) NULL
      )
    }
  }

  if (!requireNamespace("httr", quietly = TRUE) || !requireNamespace("jsonlite", quietly = TRUE)) {
    message("Required packages 'httr' and 'jsonlite' are not installed")
    notify_user("Cloud upload failed: required packages 'httr' and 'jsonlite' are not installed.")
    return(FALSE)
  }
  
  if (is.null(webdav_url)) {
    message("No WebDAV URL provided, skipping cloud save")
    return(FALSE)
  }

  tryCatch({
    # Lists throughout, to avoid jsonlite warnings about named vectors
    as_plain_list <- function(x) if (is.null(x)) list() else as.list(x)
    participant <- shiny::isolate(rv$unique_session_id)
    administered <- as.integer(unlist(shiny::isolate(rv$cat_result$administered)))
    session_data <- shiny::isolate(list(
      study_key = config$study_key %||% "unknown_study",
      participant = participant %||% NA_character_,
      timestamp = format(Sys.time(), "%Y-%m-%d %H:%M:%S"),
      cat_result = as_plain_list(rv$cat_result),
      item_ids = if (is.null(item_bank)) list() else as.list(.inrep_item_ids(item_bank)[administered]),
      demographics = as_plain_list(rv$demo_data),
      response_times = as_plain_list(rv$response_times),
      theta_history = as_plain_list(rv$theta_history),
      se_history = as_plain_list(rv$se_history)
    ))
    json_data <- jsonlite::toJSON(session_data, auto_unbox = TRUE, pretty = TRUE)

    # <study key>_<date>_<time>_<end of the participant id>.json. Without an
    # id, uploads in the same second get _2, _3, ... so that none replaces
    # another one.
    safe_study_key <- gsub("[^A-Za-z0-9_-]+", "_", config$study_key %||% "session")
    base_name <- sprintf("%s_%s", safe_study_key, format(Sys.time(), "%Y%m%d_%H%M%S"))
    if (length(participant) == 1) {
      id <- gsub("[^A-Za-z0-9]", "", participant)
      base_name <- paste0(base_name, "_", substring(id, max(1, nchar(id) - 5)))
    }
    filename <- paste0(base_name, ".json")
    i <- 1
    while (filename %in% .inrep_env$upload_names) {
      i <- i + 1
      filename <- paste0(base_name, "_", i, ".json")
    }
    .inrep_env$upload_names <- c(.inrep_env$upload_names, filename)

    # All URL handling (share links, public share endpoints, plain WebDAV
    # folders, several hosts) lives in webdav_upload().
    ok <- webdav_upload(
      content = paste0(json_data, "\n"),
      filename = filename,
      url = webdav_url,
      password = password,
      share_token = share_token,
      user = user,
      content_type = "application/json; charset=utf-8"
    )

    if (isTRUE(ok)) {
      notify_user(
        paste0("Data uploaded (file: ", filename, ")"),
        type = "message"
      )
      return(TRUE)
    }
    tried <- attr(ok, "attempts")
    last_status <- if (nrow(tried)) utils::tail(stats::na.omit(tried$status), 1) else integer(0)
    notify_user(
      paste0("Cloud upload failed",
             if (length(last_status)) paste0(" (HTTP ", last_status, ")") else "",
             ". See the R console for details."),
      type = "error"
    )
    return(FALSE)
  }, error = function(e) {
    message(sprintf("Error saving session to cloud: %s", e$message))
    notify_user(
      paste0("Cloud upload failed: ", e$message),
      type = "error"
    )
    return(FALSE)
  })

}

#' End one participant's session
#'
#' Closes only the given Shiny session, so other participants on the same
#' deployed app (e.g. shinyapps.io) keep running. Set
#' \code{options(inrep.stop_app_on_finish = TRUE)} to stop the whole app
#' instead, which is only sensible for single-user local runs.
#' @noRd
.inrep_end_session <- function(session) {
  if (isTRUE(getOption("inrep.stop_app_on_finish", FALSE))) {
    try(shiny::stopApp(), silent = TRUE)
    return(invisible(NULL))
  }
  if (!is.null(session)) try(session$close(), silent = TRUE)
  invisible(NULL)
}
