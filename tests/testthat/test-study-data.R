test_that("participant files are read into one data frame", {
  dir <- new_dir()
  write.csv(data.frame(id = "p2", start = "2026-01-02 10:00:00", Gender = "F", I1 = 3),
            file.path(dir, "p2.csv"), row.names = FALSE)
  write.csv(data.frame(id = "p1", start = "2026-01-01 10:00:00", Gender = "F", I1 = NA, I2 = 5),
            file.path(dir, "p1.csv"), row.names = FALSE)
  data <- read_study_data(dir = dir)
  expect_equal(data$id, c("p1", "p2"))
  expect_equal(data$Gender, c("F", "F"))
  expect_equal(data$I1, c(NA, 3))
  expect_equal(data$I2, c(5, NA))
})

test_that("an empty folder gives a warning", {
  expect_warning(data <- read_study_data(dir = new_dir()), "No participant files")
  expect_equal(nrow(data), 0)
})

test_that("the log holds pages, times and values", {
  session <- shiny::MockShinySession$new()
  inrep:::.inrep_log_start(session)
  inrep:::.inrep_log_page(session, "welcome")
  inrep:::.inrep_log_event(session, "input", "age", "\u00fc, 1")
  inrep:::.inrep_log_page(session, "items")
  file <- inrep:::.inrep_write_event_log(session, "SESS_1", "study", new_dir())
  log <- read.csv(file, encoding = "UTF-8")
  expect_equal(log$participant, rep("SESS_1", 3))
  expect_equal(log$event, c("input", "page", "page"))
  expect_equal(log$page, c("welcome", "welcome", "items"))
  expect_equal(log$value[1], "\u00fc, 1")
  expect_true(all(log$seconds[2:3] >= 0))
})

test_that("the backup holds the answers and no configuration", {
  session <- shiny::MockShinySession$new()
  dir <- new_dir()
  shiny::withReactiveDomain(session, {
    inrep:::initialize_session_log()
    rv <- shiny::reactiveValues(unique_session_id = "SESS_2", responses = c(1, NA, 3),
                                demo_data = list(password = "answer"), config = list(name = "x"),
                                webdav_password = "secret")
    inrep:::register_session_objects(rv, dir)
    suppressMessages(expect_true(inrep:::preserve_session_data(force = TRUE)))
  })
  expect_equal(list.files(dir), "SESS_2.rds")
  backup <- readRDS(file.path(dir, "SESS_2.rds"))
  expect_equal(backup$responses, c(1, NA, 3))
  expect_equal(backup$demo_data$password, "answer")
  expect_null(backup$config)
  expect_null(backup$webdav_password)
})
