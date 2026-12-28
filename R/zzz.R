utils::globalVariables(c(
  "Count", "Difficulty", "Domain", "Item", "Order", "Response",
  "SE", "Theta", "score", "trait", "value"
))

#' @importFrom graphics grid polygon
#' @importFrom utils globalVariables
.onLoad <- function(libname, pkgname) {
  .inrep_env$loaded <- TRUE
  .inrep_env$load_time <- Sys.time()

  # Set the default only when the user has not set the option already.
  if (is.null(getOption("inrep.verbose"))) {
    options(inrep.verbose = FALSE)
  }

  clean_temp_files()

  invisible(NULL)
}

.onAttach <- function(libname, pkgname) {
  if (!isTRUE(getOption("inrep.quiet")) &&
      !isTRUE(getOption("inrep.installing"))) {
    packageStartupMessage(
      "inrep ", utils::packageVersion("inrep"), ". ",
      "Help: ?inrep, browseVignettes(\"inrep\")"
    )
  }

  invisible(NULL)
}

.onUnload <- function(libpath) {
  cleanup_package_state()
  clean_temp_files()

  invisible(NULL)
}

# Closes connections and removes the objects that belong to the package
cleanup_package_state <- function() {
  rm(list = ls(.session_state), envir = .session_state)

  cons <- showConnections()
  if (nrow(cons) > 0) {
    for (i in seq_len(nrow(cons))) {
      if (grepl("inrep", cons[i, "description"], ignore.case = TRUE)) {
        try(close(getConnection(as.integer(rownames(cons)[i]))), silent = TRUE)
      }
    }
  }

  if (is.environment(.inrep_env)) {
    rm(list = ls(.inrep_env), envir = .inrep_env)
  }

  invisible(NULL)
}

# Removes temporary files of the package that are older than 24 hours
clean_temp_files <- function() {
  temp_dir <- tempdir()
  # Regular expressions (list.files() does not take glob patterns)
  temp_patterns <- c(
    "^inrep_session_",
    "^inrep_cache_",
    "^inrep_backup_",
    "^inrep_export_"
  )

  for (pattern in temp_patterns) {
    files <- list.files(
      temp_dir,
      pattern = pattern,
      full.names = TRUE
    )

    if (length(files) > 0) {
      for (file in files) {
        file_info <- file.info(file)
        if (!is.na(file_info$mtime)) {
          age_hours <- as.numeric(difftime(Sys.time(), file_info$mtime, units = "hours"))
          if (age_hours > 24) {
            try(unlink(file, recursive = TRUE), silent = TRUE)
          }
        }
      }
    }
  }

  invisible(NULL)
}
