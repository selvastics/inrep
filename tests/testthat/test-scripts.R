test_that("generated scripts are valid R code", {
  config <- quiet_config(name = "t")
  scripts <- suppressMessages(list(
    inrep_code(launch_study(config, bfi_items)),
    inrep_code(launch_study(config, bfi_items), auto_run = TRUE),
    inrep_code(launch_study(config, bfi_items), console_ready = TRUE)
  ))
  for (script in scripts) expect_no_error(parse(text = script))

  last_call <- function(script) utils::tail(as.list(parse(text = script)), 1)[[1]]
  expect_equal(last_call(scripts[[2]]), quote(launch_study(config, bfi_items)))
  expect_false(identical(last_call(scripts[[1]]), quote(launch_study(config, bfi_items))))
})

test_that("adaptive selection is at least as precise as random selection", {
  config <- quiet_config(name = "t", model = "2PL", adaptive = TRUE, min_items = 1)
  sim <- suppressMessages(run_simulation(config, cognitive_items, n_sim = 40, cat_k = 8, progress = FALSE))
  expect_s3_class(sim, "inrep_simulation")
  mean_se <- sim$summary[sim$summary$metric == "Mean_SE", ]
  expect_lt(mean_se$adaptive, mean_se$mcar)
})

test_that("deprecated LLM functions point to the repository", {
  expect_message(expect_null(generate_llm_prompt()), "selvastics/inrep")
})
