test_that("a configuration keeps its settings", {
  config <- quiet_config(name = "My study", study_key = "my_study", max_items = 8, min_items = 3,
                         fixed_items = 1:2, log_data = TRUE, session_save = TRUE)
  expect_equal(config$name, "My study")
  expect_equal(config$study_key, "my_study")
  expect_equal(config$min_items, 3)
  expect_equal(config$max_items, 8)
  expect_true(config$log_data)
  expect_true(config$session_save)
  expect_false(config$fast_item_selection)
})

test_that("impossible settings stop with a message", {
  expect_error(quiet_config(name = ""), "name")
  expect_error(quiet_config(name = "t", model = "PCM"), "model")
  expect_error(quiet_config(name = "t", adaptive = TRUE, min_items = 10, max_items = 5), "max_items")
})

test_that("item banks are checked for the model", {
  valid <- function(...) suppressMessages(validate_item_bank(...))$is_valid
  expect_true(valid(binary_bank(), "2PL"))
  expect_true(valid(graded_bank(), "GRM"))
  expect_true(valid(binary_bank()["Question"], "GRM", adaptive = FALSE))
  expect_false(valid(binary_bank()[c("id", "a", "b")], "2PL"))
  expect_false(valid(binary_bank()[c("Question", "a")], "2PL"))
})
