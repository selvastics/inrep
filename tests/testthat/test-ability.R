# The expected values are computed here from the model formulas, not with the
# package's own functions.
grid <- seq(-6, 6, by = 0.05)

eap <- function(likelihood) {
  posterior <- likelihood * dnorm(grid)
  posterior <- posterior / sum(posterior)
  mean <- sum(grid * posterior)
  c(mean, sqrt(sum((grid - mean)^2 * posterior)))
}

test_that("2PL ability is the EAP estimate", {
  bank <- binary_bank()
  responses <- c(1, 1, 0, 0)
  likelihood <- 1
  for (i in 1:4) {
    p <- plogis(bank$a[i] * (grid - bank$b[i]))
    likelihood <- likelihood * if (responses[i] == 1) p else 1 - p
  }
  config <- quiet_config(name = "t", model = "2PL", theta_prior = c(0, 1), theta_grid = grid)
  result <- suppressMessages(estimate_ability(
    list(administered = 1:4, responses = responses, current_ability = 0, current_se = 1), bank, config))
  expect_equal(c(result$theta, result$se), eap(likelihood), tolerance = 1e-3)
})

test_that("GRM ability is the EAP estimate", {
  bank <- graded_bank()
  responses <- c(2, 4, 5)
  likelihood <- 1
  for (i in 1:3) {
    above <- cbind(1, sapply(bank[i, paste0("b", 1:4)], function(b) plogis(bank$a[i] * (grid - b))), 0)
    likelihood <- likelihood * (above[, responses[i]] - above[, responses[i] + 1])
  }
  config <- quiet_config(name = "t", model = "GRM", theta_prior = c(0, 1), theta_grid = grid)
  result <- suppressMessages(estimate_ability(
    list(administered = 1:3, responses = responses, current_ability = 0, current_se = 1), bank, config))
  expect_equal(c(result$theta, result$se), eap(likelihood), tolerance = 1e-3)
})
