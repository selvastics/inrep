#' Estimate Ability (EAP with Fixed Item Parameters)
#'
#' Computes the expected a posteriori (EAP) estimate of a person's ability and
#' its posterior standard deviation from the responses given so far. The item
#' parameters in \code{item_bank} are treated as fixed and known; nothing is
#' calibrated here.
#'
#' @param rv A list (or Shiny \code{reactiveValues}) with \code{$responses},
#'   \code{$administered} (row indices into \code{item_bank}, in the order of
#'   the responses) and \code{$current_ability}, or a plain numeric response vector, in which case
#'   the responses are taken to belong to items \code{1, 2, ...} of the bank.
#' @param item_bank Data frame with item parameters. Required columns depend
#'   on the model: \code{b} (and optionally \code{a}) for 1PL; \code{a}, \code{b}
#'   for 2PL; \code{a}, \code{b}, \code{c} for 3PL; \code{a}, \code{b1},
#'   \code{b2}, ... for GRM. Columns \code{discrimination} and \code{difficulty}
#'   are accepted as aliases of \code{a} and \code{b}.
#' @param config Study configuration (from \code{\link{create_study_config}})
#'   or a model name string (e.g., \code{"2PL"}).
#'
#' @return List with \code{theta} (EAP estimate) and \code{se} (posterior
#'   standard deviation).
#'
#' @details
#' The posterior is evaluated on \code{config$theta_grid} with a normal prior
#' \eqn{N(\mu, \sigma^2)}, \code{c(mu, sigma) = config$theta_prior}. The
#' grid may be unevenly spaced; each point is then weighted by the distance it
#' covers. The estimate is the posterior mean and \code{se} is the posterior standard
#' deviation (Bock & Mislevy, 1982). The same computation is used whatever
#' \code{config$estimation_method} says; \code{"WLE"} has no effect here.
#'
#' Response coding: dichotomous models expect 0/1. The GRM expects categories
#' \code{1, ..., K + 1} for \code{K} thresholds \code{b1 < ... < bK}
#' (Samejima, 1969). In a live study, answers to items with
#' \code{ResponseCategories = "0,1,2,..."} are recoded to this before scoring
#' (the data keep the answers as given); when calling this function yourself, add 1 to
#' such answers. Responses that are \code{NA}, outside this range or
#' without an item in the bank are skipped. The logistic metric is used without the scaling constant 1.7.
#'
#' Missing parameters are filled with fixed defaults (for example \code{a = 1.2}
#' for 2PL, \code{a = 1.5} for GRM, \code{c = 0.15} for 3PL, \code{b = 0},
#' evenly spaced GRM thresholds). These values are arbitrary and only keep the
#' computation running; a bank with missing parameters should be completed
#' before use. In a GRM bank with items of different length, \code{NA} in the
#' last threshold columns is not a missing parameter if
#' \code{ResponseCategories} lists the item's categories: an item with
#' \code{"1,2,3,4"} uses \code{b1} to \code{b3}. For 1PL, a column \code{a} is used if present (the common
#' slope of the calibration), so it should be constant across items; without it the slope is 1.
#'
#' @export
#'
#' @examples
#' \dontrun{
#' library(inrep)
#' data(bfi_items)
#'
#' config <- create_study_config(model = "GRM")
#' rv <- list(
#'   responses = c(2, 4, 3, 1, 5),
#'   administered = c(1, 5, 12, 18, 23),
#'   current_ability = 0
#' )
#' result <- estimate_ability(rv, bfi_items, config)
#' cat("Theta:", round(result$theta, 3), "SE:", round(result$se, 3), "\n")
#' }
#'
#' @references
#' Bock, R. D., & Mislevy, R. J. (1982). Adaptive EAP estimation of ability in a
#'   microcomputer environment. \emph{Applied Psychological Measurement}, 6(4),
#'   431--444.
#'
#' Samejima, F. (1969). Estimation of latent ability using a response pattern of
#'   graded scores. \emph{Psychometrika Monograph Supplement}, No. 17.
#'
#' @seealso \code{\link{create_study_config}}, \code{\link{select_next_item}},
#'   \code{\link{launch_study}}
#'
#' @keywords psychometrics IRT
estimate_ability <- function(rv, item_bank, config) {
  if (is.list(rv) && !is.null(rv$responses)) {
    responses <- rv$responses
    administered <- rv$administered
  } else if (is.atomic(rv) && !is.null(rv)) {
    responses <- rv
    administered <- seq_along(responses)
  } else {
    stop("rv must be either a reactive values object with $responses component or a simple vector")
  }
  
  if (is.character(config)) {
    model <- config
    config <- list(
      model = model,
      estimation_method = "EAP",
      theta_prior = c(0, 1),
      theta_grid = seq(-4, 4, length.out = 100)
    )
  }
  # A config list without a prior gets the standard normal prior
  if (length(config$theta_prior) != 2) config$theta_prior <- c(0, 1)
  
  if (length(responses) == 0) {
    message("No responses provided, returning prior")
    return(list(theta = config$theta_prior[1], se = config$theta_prior[2]))
  }
  
  theta_grid <- if (is.numeric(config$theta_grid) && length(config$theta_grid) >= 2) {
    config$theta_grid
  } else {
    message("Invalid theta_grid, using default grid (-4, 4, 100)")
    seq(-4, 4, length.out = 100)
  }
  
  n_theta <- length(theta_grid)
  prior <- dnorm(theta_grid, config$theta_prior[1], config$theta_prior[2]) *
    grid_weights(theta_grid)
  prior <- prior / sum(prior)
  
  # Responses are matched to items by position in administered. A response
  # without an item in the bank is skipped.
  administered <- as.integer(administered %||% seq_along(responses))[seq_along(responses)]
  administered[!administered %in% seq_len(nrow(item_bank))] <- NA
  par <- item_parameters(item_bank, administered, config$model)
  is_grm <- config$model == "GRM"
  
  log_likelihood <- numeric(n_theta)
  
  for (j in seq_along(responses)) {
    if (is.na(administered[j])) next
    a <- par$a[j]
    resp <- as.integer(responses[j])
    
    if (is_grm) {
      b <- par$b[[j]]
      if (length(b) == 0) return(list(theta = config$theta_prior[1], se = config$theta_prior[2]))
      n_cat <- length(b) + 1
      if (is.na(resp) || resp < 1 || resp > n_cat) next
      upper <- if (resp == 1L) 1 else 1 / (1 + exp(-a * (theta_grid - b[resp - 1L])))
      lower <- if (resp == n_cat) 0 else 1 / (1 + exp(-a * (theta_grid - b[resp])))
      log_likelihood <- log_likelihood + log(pmax(upper - lower, 1e-10))
    } else {
      if (is.na(resp) || !resp %in% c(0L, 1L)) next
      p <- par$c[j] + (1 - par$c[j]) / (1 + exp(-a * (theta_grid - par$b[j])))
      # Bound away from 0 and 1: p rounds to exactly 1 for large a * (theta - b),
      # and 0 * log(0) would then give NaN at those grid points.
      p <- pmin(pmax(p, 1e-10), 1 - 1e-10)
      log_likelihood <- log_likelihood + resp * log(p) + (1 - resp) * log(1 - p)
    }
  }
  
  log_post <- log_likelihood + log(prior)
  if (all(is.na(log_post) | is.infinite(log_post))) {
    return(list(theta = config$theta_prior[1], se = config$theta_prior[2]))
  }
  
  post <- exp(log_post - max(log_post, na.rm = TRUE))
  post <- post / sum(post, na.rm = TRUE)
  
  theta_est <- sum(theta_grid * post, na.rm = TRUE)
  se_est <- sqrt(sum((theta_grid - theta_est)^2 * post, na.rm = TRUE))
  
  if (is.na(theta_est) || is.na(se_est)) {
    return(list(theta = config$theta_prior[1], se = config$theta_prior[2]))
  }
  
  return(list(theta = theta_est, se = se_est))
}

#' Item Parameters as Used for Scoring, Item Selection and Simulation
#'
#' Reads the parameters of the given items from the bank: column aliases,
#' threshold columns and the default values for missing parameters. All
#' functions that need item parameters call this one.
#'
#' @param item_bank Data frame with item parameters.
#' @param items Row indices into \code{item_bank}.
#' @param model "1PL", "2PL", "3PL" or "GRM".
#' @return List with \code{a} (numeric vector), \code{b} (GRM: list of
#'   threshold vectors; otherwise numeric vector) and \code{c} (numeric
#'   vector, 0 except for 3PL), one entry per element of \code{items}.
#' @noRd
item_parameters <- function(item_bank, items, model) {
  n <- length(items)
  column <- function(name, alias = name) {
    v <- item_bank[[name]] %||% item_bank[[alias]]
    if (is.factor(v)) v <- as.character(v)
    if (is.null(v)) rep(NA_real_, n) else as.numeric(v[items])
  }
  
  a <- column("a", "discrimination")
  a[is.na(a)] <- switch(model, "1PL" = 1.0, "2PL" = 1.2, "3PL" = 1.0, "GRM" = 1.5, 1.0)
  
  if (model == "GRM") {
    b_cols <- threshold_columns(item_bank)
    thresholds <- vapply(b_cols, column, numeric(n))
    dim(thresholds) <- c(n, length(b_cols))
    n_cat <- response_category_count(item_bank, items)
    b <- lapply(seq_len(n), function(j) {
      own <- own_thresholds(thresholds[j, ], n_cat[j])
      fill_thresholds(own)
    })
    return(list(a = a, b = b, c = rep(0, n)))
  }
  
  b <- column("b", "difficulty")
  b[is.na(b)] <- 0
  c_par <- rep(0, n)
  if (model == "3PL" && "c" %in% names(item_bank)) {
    c_par <- column("c")
    c_par[is.na(c_par)] <- 0.15
  }
  list(a = a, b = b, c = c_par)
}

# Answers of a GRM study as categories 1, 2, ... of the model. Items whose
# ResponseCategories start at 0 are moved up by one. Answers scored by the
# study's own scoring_fun are left as they are, and so are items with more
# categories than the thresholds allow, where 0 may stand for "don't know".
graded_responses <- function(responses, administered, item_bank, config) {
  categories <- item_bank[["ResponseCategories"]]
  as_given <- is.null(config$scoring_fun) ||
    identical(body(config$scoring_fun), quote(as.numeric(response)))
  if (config$model != "GRM" || !as_given || is.null(categories)) return(responses)
  items <- administered[seq_along(responses)]
  n_thresholds <- lengths(item_parameters(item_bank, items, "GRM")$b)
  from_zero <- coded_from_zero(categories[items], n_thresholds)
  responses + as.integer(from_zero)
}

# TRUE for "0,1,2,3,4" with four thresholds, in any order
coded_from_zero <- function(categories, n_thresholds) {
  codes <- strsplit(as.character(categories), ",")
  vapply(seq_along(codes), function(i) {
    x <- suppressWarnings(as.numeric(codes[[i]]))
    length(x) > 1 && !anyNA(x) && min(x) == 0 && max(x) <= n_thresholds[i]
  }, logical(1))
}

# Number of categories listed in ResponseCategories, NA if there is none
response_category_count <- function(item_bank, items = seq_len(nrow(item_bank))) {
  categories <- item_bank[["ResponseCategories"]]
  if (is.null(categories)) return(rep(NA_integer_, length(items)))
  n_cat <- lengths(strsplit(as.character(categories[items]), ","))
  n_cat[n_cat < 2L] <- NA_integer_
  n_cat
}

# In a bank with items of different length, an item with K categories has
# b1, ..., b(K-1) and NA in the remaining columns. These NAs are not missing
# parameters, so the columns are dropped for this item.
own_thresholds <- function(b, n_cat) {
  if (is.na(n_cat) || n_cat > length(b)) return(b)
  own <- seq_along(b) < n_cat
  if (!anyNA(b[own]) && all(is.na(b[!own]))) b[own] else b
}

# Threshold columns b1, b2, ... in numeric order, whatever their order in the bank
threshold_columns <- function(item_bank) {
  b_cols <- grep("^b[0-9]+$", names(item_bank), value = TRUE)
  b_cols[order(as.integer(sub("b", "", b_cols)))]
}

# Quadrature weights of the theta grid: 1 for an evenly spaced grid, otherwise
# the distance each point covers, so that densely spaced regions do not count more.
grid_weights <- function(theta_grid) {
  n <- length(theta_grid)
  if (n < 3 || any(!is.finite(theta_grid))) return(rep(1, n))
  ord <- order(theta_grid)
  d <- diff(theta_grid[ord])
  if (max(d) - min(d) <= 1e-6 * max(d)) return(rep(1, n))
  w <- numeric(n)
  w[ord] <- (c(0, d) + c(d, 0)) / 2
  w
}

# Missing GRM thresholds: evenly spaced defaults, then sorted with a minimum
# distance of 0.1 so that every category has a positive probability.
fill_thresholds <- function(b) {
  missing <- which(is.na(b))
  if (length(missing) == 0) return(b)
  b[missing] <- (missing - (length(b) + 1) / 2) * 1.2
  b <- sort(b)
  for (k in seq_along(b)[-1]) if (b[k] <= b[k - 1]) b[k] <- b[k - 1] + 0.1
  b
}
