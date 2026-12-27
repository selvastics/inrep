# Internal package state (loaded early)

.inrep_env <- new.env(parent = emptyenv())

.inrep_set_cleanup_hook <- function(fn) {
  if (!is.null(fn) && !is.function(fn)) {
    stop("cleanup hook must be a function or NULL")
  }
  .inrep_env$cleanup_on_exit <- fn
  invisible(fn)
}

.inrep_run_cleanup_hook <- function() {
  fn <- .inrep_env$cleanup_on_exit
  if (is.function(fn)) {
    fn()
  }
  invisible(NULL)
}
