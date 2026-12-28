logger <- function(message, level = "INFO") {
  try(
    message(
      sprintf(
        "[%s] %s: %s",
        format(Sys.time(), "%Y-%m-%d %H:%M:%S"),
        level,
        message
      )
    ),
    silent = TRUE
  )

  invisible(NULL)
}
