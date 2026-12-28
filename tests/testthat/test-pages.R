test_that("every language has the same labels", {
  english <- names(get_language_labels("en"))
  for (language in c("de", "es", "fr")) {
    expect_setequal(names(get_language_labels(language)), english)
  }
})

test_that("default background questions exist in every language", {
  fields <- c("Age", "Gender", "Education", "Country", "Experience", "Role")
  questions <- vapply(c("en", "de", "es", "fr"), function(language) {
    configs <- create_default_demographic_configs(fields, list(), language = language)
    expect_named(configs, fields)
    configs$Gender$question
  }, "")
  expect_equal(anyDuplicated(questions), 0L)
})

test_that("number limits are checked", {
  limits <- list(min = 16, max = 99)
  expect_null(inrep:::number_limit_error(16, limits, "en"))
  expect_match(inrep:::number_limit_error(12, limits, "en"), "16.*99")
  expect_match(inrep:::number_limit_error(120, list(max = 99), "de"), "99")
  expect_null(inrep:::number_limit_error(0, list(), "en"))
})

test_that("a page with missing answers is held back", {
  config <- quiet_config(name = "t", demographics = "Age", language = "en")
  config$custom_page_flow <- list(list(id = "p1", type = "demographics", demographics = "Age"))
  config$demographic_configs$Age$required <- TRUE
  expect_false(validate_page_progression(1, list(demo_Age = ""), config)$valid)
  expect_true(validate_page_progression(1, list(demo_Age = "30"), config)$valid)
})

test_that("all themes load and share the font rules", {
  for (theme in get_available_themes()) {
    expect_match(get_theme_css(theme), "font-family: var(--font-body", fixed = TRUE)
  }
  css <- get_theme_css("light", theme_config = list(colors = list(primary = "#123456")))
  expect_match(css, "--primary-color: #123456;", fixed = TRUE)
})
