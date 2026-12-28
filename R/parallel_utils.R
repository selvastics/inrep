# Parallel processing helpers and the item information function used by item
# selection (compute_item_info_single).

#' Single Item Information Computation
#'
#' Computes Fisher information for a single item at a given ability level,
#' using the item parameters in \code{item_bank} as fixed. Used by
#' \code{\link{select_next_item}} and \code{\link{fast_select_next_item}}.
#'
#' Formulas (logistic metric without the constant 1.7):
#' 1PL/2PL \eqn{I(\theta) = a^2 P (1 - P)}; 3PL
#' \eqn{I(\theta) = a^2 (P - c)^2 (1 - P) / (P (1 - c)^2)}; GRM
#' \eqn{I(\theta) = \sum_k [P'_k(\theta)]^2 / P_k(\theta)}, where \eqn{P_k}
#' are category probabilities derived from the boundary curves
#' \eqn{P^*_j(\theta) = 1/(1+\exp(-a(\theta-b_j)))} (Samejima, 1969).
#' For 1PL a column \code{a} is used if present. Missing parameters are filled
#' with the same arbitrary defaults as in \code{\link{estimate_ability}}.
#'
#' @references
#' Samejima, F. (1969). Estimation of latent ability using a response pattern of
#'   graded scores. \emph{Psychometrika Monograph Supplement}, No. 17.
#'
#' @param theta Ability estimate
#' @param item_idx Item index (row number in item_bank)
#' @param item_bank Data frame containing item parameters (a, b for 2PL; a, b, c
#'   for 3PL; a, b1, b2, ... for GRM)
#' @param config Study configuration with \code{$model} element
#' @return Numeric information value (non-negative)
#' @keywords internal
#' @export
compute_item_info_single <- function(theta, item_idx, item_bank, config) {
  item_information(theta, item_parameters(item_bank, item_idx, config$model), 1L, config$model)
}

# Fisher information of the j-th item in par (from item_parameters()) at each
# value of theta.
item_information <- function(theta, par, j, model) {
  a <- par$a[j]
  
  if (model == "GRM") {
    b <- par$b[[j]]
    if (length(b) == 0) return(rep(0, length(theta)))
    n_cat <- length(b) + 1
    # Boundary characteristic curves: P*_j(theta) = 1/(1+exp(-a*(theta-b_j)))
    # with P*_0 = 1 and P*_{K+1} = 0
    P_star <- 1 / (1 + exp(-a * outer(theta, b, "-")))
    # Derivatives of boundary curves: dP*_j/dtheta = a * P*_j * (1 - P*_j)
    dP_star <- cbind(0, a * P_star * (1 - P_star), 0)
    P_star <- cbind(1, P_star, 0)
    # Category probabilities P_k = P*_k - P*_{k+1} and their derivatives
    P_cat <- P_star[, 1:n_cat, drop = FALSE] - P_star[, 2:(n_cat + 1), drop = FALSE]
    dP_cat <- dP_star[, 1:n_cat, drop = FALSE] - dP_star[, 2:(n_cat + 1), drop = FALSE]
    # With unordered thresholds a category has a negative "probability". It
    # contributes nothing, as in the likelihood of estimate_ability().
    dP_cat[P_cat < 0] <- 0
    # Information: I(theta) = sum( [dP_k]^2 / P_k )
    info <- rowSums(dP_cat^2 / pmax(P_cat, 1e-10))
  } else {
    c_par <- par$c[j]
    p <- c_par + (1 - c_par) / (1 + exp(-a * (theta - par$b[j])))
    info <- if (model == "3PL") {
      (a^2 * (p - c_par)^2 * (1 - p)) / (p * (1 - c_par)^2)
    } else {
      a^2 * p * (1 - p)
    }
  }
  
  info[!is.finite(info) | info < 0] <- 0
  info
}
