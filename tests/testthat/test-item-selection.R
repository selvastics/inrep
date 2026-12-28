state <- function(administered = integer(0), theta = 0) {
  list(administered = administered, responses = rep(1, length(administered)),
       current_ability = theta, current_se = 1, item_info_cache = list(), session_active = TRUE)
}
select <- function(...) suppressMessages(select_next_item(...))

test_that("the most informative item is selected", {
  bank <- binary_bank()
  config <- quiet_config(name = "t", model = "2PL", adaptive = TRUE, min_items = 1)
  for (theta in c(-2, 0, 1)) {
    p <- plogis(bank$a * (theta - bank$b))
    info <- bank$a^2 * p * (1 - p)
    expect_equal(select(state(theta = theta), bank, config), which.max(info))
    first <- which.max(info)
    expect_equal(select(state(first, theta), bank, config), order(-info)[2])
  }
})

test_that("fixed items come first and fixed forms keep the order of the bank", {
  bank <- binary_bank()
  config <- quiet_config(name = "t", model = "2PL", adaptive = TRUE, min_items = 1, fixed_items = c(3, 1))
  expect_equal(select(state(), bank, config), 3)
  expect_equal(select(state(3), bank, config), 1)

  config <- quiet_config(name = "t", model = "2PL", adaptive = FALSE)
  expect_equal(select(state(), bank, config), 1)
  expect_equal(select(state(1:2), bank, config), 3)
})
