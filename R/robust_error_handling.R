# Error handling used by launch_study() ----
#
# launch_study() catches errors where they occur. What is left to do here is
# to keep the settings and to save the participant's data when a response
# could not be processed. Events go to the session log (robust_session.R).

# Error handling settings, one environment per R process
.error_handling_state <- new.env()

#' Store the error handling settings
#'
#' @param max_recovery_attempts Maximum number of recovery attempts
#' @param enable_auto_recovery Whether to continue after an error
#' @return List with the settings
#' @noRd
initialize_robust_error_handling <- function(
  max_recovery_attempts = 3,
  enable_auto_recovery = TRUE
) {
  .error_handling_state$max_recovery_attempts <- max_recovery_attempts
  .error_handling_state$enable_auto_recovery <- enable_auto_recovery

  list(
    max_recovery_attempts = max_recovery_attempts,
    enable_auto_recovery = enable_auto_recovery
  )
}

#' Save the current participant's data after an error
#'
#' @return Logical indicating if the backup was written
#' @noRd
emergency_data_preservation <- function() {
  saved <- isTRUE(preserve_session_data(force = TRUE))
  if (saved) {
    log_session_event("EMERGENCY_PRESERVATION", "Data saved after an error")
  } else {
    log_session_event("EMERGENCY_PRESERVATION_FAILED", "Data could not be saved after an error")
  }
  saved
}
