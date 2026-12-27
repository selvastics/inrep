#' Validate Item Bank Structure
#'
#' @description
#' Checks that the item bank is a non-empty data frame with a \code{Question}
#' column and, for adaptive studies, the parameter columns the model needs:
#' \code{a}, \code{b1}--\code{b4} for GRM; \code{a}, \code{b} for 2PL and 3PL;
#' \code{b} for 1PL. A GRM bank with fewer threshold columns is valid if
#' \code{ResponseCategories} lists one category more than there are thresholds
#' (for example \code{b1}--\code{b3} and \code{"1,2,3,4"}). For 3PL the
#' \code{c} column is not required.
#'
#' Questionable parameter values do not make the bank invalid, but a message is
#' printed: missing values, discriminations of 0 or below, unordered GRM
#' thresholds, a guessing parameter outside 0 to 1, a number of thresholds that
#' does not fit \code{ResponseCategories}, and GRM categories that are not
#' coded 1, 2, 3, ... or 0, 1, 2, ...
#'
#' @param item_bank Data frame containing item bank
#' @param model IRT model ("GRM", "2PL", "1PL", "3PL")
#' @param adaptive Logical. When \code{FALSE} (non-adaptive / fixed-form study),
#'   IRT parameter columns (\code{a}, \code{b}, \code{b1} to \code{b4}) are not
#'   required and the column checks are skipped. Only \code{Question} and
#'   \code{ResponseCategories} are checked. Default \code{TRUE} preserves the
#'   existing behaviour for adaptive studies.
#' @return List with validation results: is_valid (logical) and messages (character vector)
#' @export
#'
#' @examples
#' \dontrun{
#' data(bfi_items)
#' # Adaptive study: IRT columns required
#' validation <- validate_item_bank(bfi_items, "GRM", adaptive = TRUE)
#' # Fixed-form study: IRT columns optional
#' validation <- validate_item_bank(bfi_items, "GRM", adaptive = FALSE)
#' print(validation$is_valid)
#' print(validation$messages)
#' }
validate_item_bank <- function(item_bank, model = "GRM", adaptive = TRUE) {
  
  if (!is.data.frame(item_bank)) {
    return(list(is_valid = FALSE, messages = "Item bank must be a data frame"))
  }
  
  if (nrow(item_bank) == 0) {
    return(list(is_valid = FALSE, messages = "Item bank is empty"))
  }
  
  # Check required columns
  if (!"Question" %in% names(item_bank)) {
    return(list(is_valid = FALSE, messages = "Item bank must have 'Question' column"))
  }
  
  # IRT parameter columns are only required for adaptive studies.
  # In a fixed-form (non-adaptive) study the item parameters are never read,
  # so we skip these checks entirely.
  if (!isTRUE(adaptive)) {
    return(list(is_valid = TRUE, messages = "Item bank validation passed (non-adaptive: IRT columns not checked)"))
  }
  
  if (model == "GRM") {
    # Four thresholds by default. Fewer are accepted if ResponseCategories
    # confirms that the items have correspondingly fewer categories.
    n_thresholds <- length(threshold_columns(item_bank))
    n_categories <- response_category_count(item_bank)
    short_scale <- n_thresholds %in% 1:3 && !anyNA(n_categories) &&
      max(n_categories) == n_thresholds + 1L
    required_cols <- c("a", paste0("b", seq_len(if (short_scale) n_thresholds else 4L)))
    missing <- setdiff(required_cols, names(item_bank))
    if (length(missing) > 0) {
      # Check if this might be a binary item bank being used with GRM
      if (all(c("a", "b") %in% names(item_bank))) {
        return(list(
          is_valid = FALSE,
          messages = paste(
            "GRM model requires columns:", paste(missing, collapse = ", "), "\n",
            "Your item bank appears to be for a binary model (has 'a' and 'b' columns).\n",
            "For binary items, use model = '1PL', '2PL', or '3PL' instead of 'GRM'.\n",
            "For Likert-scale personality items like bfi_items, use model = 'GRM'."
          )
        ))
      } else {
        return(list(
          is_valid = FALSE,
          messages = paste("GRM model requires columns:", paste(missing, collapse = ", "))
        ))
      }
    }
  } else if (model %in% c("2PL", "3PL")) {
    required_cols <- c("a", "b")
    missing <- setdiff(required_cols, names(item_bank))
    if (length(missing) > 0) {
      # Check if this might be a GRM item bank being used with binary model
      if (all(c("a", "b1", "b2", "b3", "b4") %in% names(item_bank))) {
        return(list(
          is_valid = FALSE,
          messages = paste(
            model, "model requires columns:", paste(missing, collapse = ", "), "\n",
            "Your item bank appears to be for GRM (has 'b1'-'b4' columns).\n",
            "For polytomous/Likert items like bfi_items, use model = 'GRM' instead.\n",
            "Binary models are for right/wrong or 0/1 responses."
          )
        ))
      } else {
        return(list(
          is_valid = FALSE,
          messages = paste(model, "model requires columns:", paste(missing, collapse = ", "))
        ))
      }
    }
  } else if (model == "1PL") {
    if (!"b" %in% names(item_bank)) {
      # Check if this might be a GRM item bank
      if (all(c("a", "b1", "b2", "b3", "b4") %in% names(item_bank))) {
        return(list(
          is_valid = FALSE,
          messages = paste(
            "1PL model requires 'b' column.\n",
            "Your item bank appears to be for GRM (has 'b1'-'b4' columns).\n",
            "For polytomous/Likert items like bfi_items, use model = 'GRM' instead.\n",
            "1PL is for binary (0/1) responses, not Likert scales."
          )
        ))
      } else {
        return(list(is_valid = FALSE, messages = "1PL model requires 'b' column"))
      }
    }
    if (!any(c("a", "discrimination") %in% names(item_bank))) {
      message("Note: the item bank has no slope column 'a', so a = 1 is used. If the calibration estimated a common slope, add it as column 'a'.")
    }
  }

  if ("ResponseCategories" %in% names(item_bank)) {
    if (model != "GRM") {
      message("Warning: Your item bank has 'ResponseCategories' column, typically used with GRM for Likert-scale items.")
    } else {
      # inrep's GRM uses one category more than the item has thresholds;
      # responses above that are skipped in estimate_ability().
      thresholds <- as.matrix(item_bank[threshold_columns(item_bank)])
      n_thresholds <- vapply(seq_len(nrow(item_bank)), function(i) {
        length(own_thresholds(thresholds[i, ], n_categories[i]))
      }, integer(1))
      mismatch <- which(is.na(n_categories) | n_categories != n_thresholds + 1L)
      if (length(mismatch) > 0) {
        message(sprintf(
          "Warning: %d item(s) have a number of response categories that does not match the %d threshold columns (expected %d categories), e.g. item %d.",
          length(mismatch), n_thresholds[mismatch[1]], n_thresholds[mismatch[1]] + 1L, mismatch[1]))
      }
    }
  }

  # These notes are information only and must not stop a study
  notes <- tryCatch(parameter_notes(item_bank, model), error = function(e) character(0))
  for (note in notes) message("Warning: ", note)

  # All checks passed
  return(list(is_valid = TRUE, messages = "Item bank validation passed"))
}


# Parameter values that are accepted but do not mean what they should. Returns
# one text per problem.
parameter_notes <- function(item_bank, model) {
  notes <- character(0)
  add <- function(rows, text) {
    rows <- which(rows)
    if (length(rows) > 0) {
      notes <<- c(notes, sprintf("%d item(s) %s, e.g. item %d.", length(rows), text, rows[1]))
    }
  }
  value <- function(name, alias = name) item_bank[[name]] %||% item_bank[[alias]]

  a <- value("a", "discrimination")
  # A column that is all NA is logical in R, not numeric
  is_number <- function(x) is.numeric(x) || is.logical(x)
  if (!is.null(a) && !is_number(a)) return("The discrimination column is not numeric.")
  if (!is.null(a)) add(!is.na(a) & a <= 0, "have a discrimination of 0 or below")
  if (model == "1PL" && !is.null(a) && any(!is.na(a))) {
    add(!is.na(a) & abs(a - stats::median(a, na.rm = TRUE)) > 1e-6, paste(
      "have a slope that differs from the others; the 1PL assumes one common slope,",
      "so use model = \"2PL\" or give all items the same a"))
  }

  if (model == "GRM") {
    b <- as.matrix(item_bank[threshold_columns(item_bank)])
    if (!is_number(b)) return(c(notes, "The threshold columns are not numeric."))
    n_categories <- response_category_count(item_bank)
    own <- lapply(seq_len(nrow(b)), function(i) own_thresholds(b[i, ], n_categories[i]))
    incomplete <- vapply(own, anyNA, logical(1))
    slope <- if (is.null(a)) rep(1, nrow(b)) else ifelse(is.na(a), 1, a)
    add(vapply(seq_along(own), function(i) {
      any(diff(own[[i]]) * sign(slope[i]) < 0, na.rm = TRUE)
    }, logical(1)), "have thresholds that are not in order")
    categories <- as.character(value("ResponseCategories") %||% character(0))
    add(vapply(strsplit(categories, ","), function(x) {
      x <- suppressWarnings(as.numeric(x))
      length(x) > 1 && !anyNA(x) && !identical(as.numeric(sort(x)), as.numeric(seq_along(x)))
    }, logical(1)) & !coded_from_zero(categories, lengths(own)), paste(
      "have response categories that are not coded 1, 2, 3, ... (or from 0); the GRM expects",
      "this coding, so recode the responses with scoring_fun"))
  } else {
    b <- value("b", "difficulty")
    incomplete <- if (is.null(b)) FALSE else is.na(b)
    c_par <- value("c")
    if (model == "3PL" && is.numeric(c_par)) {
      add(!is.na(c_par) & (c_par < 0 | c_par >= 1), "have a guessing parameter c outside 0 to 1")
      incomplete <- incomplete | is.na(c_par)
    }
  }
  if (!is.null(a)) incomplete <- incomplete | is.na(a)
  add(incomplete, "have missing parameters, which are replaced by arbitrary defaults")
  notes
}

#' Flag Items with Low Discrimination
#'
#' @description
#' Returns the rows of \code{item_bank} whose discrimination \code{a} is below
#' \code{discrimination_threshold}. Nothing else is checked (threshold order,
#' parameter ranges and missing values are not examined; items with missing
#' \code{a} are not flagged).
#'
#' @param item_bank Data frame with a discrimination column \code{a} (or
#'   \code{discrimination}).
#' @param discrimination_threshold Numeric cut-off. Default is 0.2.
#'
#' @return Data frame with the flagged rows (zero rows if none).
#'
#' @export
#'
#' @examples
#' \dontrun{
#' # Example 1: Basic Outlier Detection
#' library(inrep)
#' data(bfi_items)
#' 
#' # Detect items with default threshold (0.2)
#' outliers <- detect_outlier_items(bfi_items)
#' 
#' if (nrow(outliers) > 0) {
#'   cat("Items flagged for review:\n")
#'   print(outliers[, c("Question", "a")])
#' } else {
#'   cat("No item has a discrimination below 0.2\n")
#' }
#' 
#' # Example 2: Higher cut-off
#' strict_outliers <- detect_outlier_items(bfi_items, discrimination_threshold = 0.7)
#' 
#' cat("Items with a discrimination below 0.7:\n")
#' print(strict_outliers[, c("Question", "a")])
#' 
#' # Example 3: Drop flagged items
#' clean_items <- bfi_items[!rownames(bfi_items) %in% rownames(outliers), ]
#' cat("Original items:", nrow(bfi_items), "\n")
#' cat("Clean items:", nrow(clean_items), "\n")
#' cat("Removed:", nrow(bfi_items) - nrow(clean_items), "items\n")
#' }
#' 
#' @seealso
#' \itemize{
#'   \item \code{\link{validate_item_bank}} for structural validation
#'   \item \code{bfi_items} for example item bank (use \code{data(bfi_items)})
#' }
#'
#' @keywords psychometrics item-analysis
detect_outlier_items <- function(item_bank, discrimination_threshold = 0.2) {
  a <- item_bank[["a"]] %||% item_bank[["discrimination"]]
  if (is.null(a)) message("The item bank has no discrimination column 'a', nothing was checked.")
  # which() drops NA, which would otherwise add all-NA rows
  flagged <- item_bank[which(a < discrimination_threshold), , drop = FALSE]
  if (nrow(flagged) > 0) {
    message(sprintf("%d items flagged for low discrimination.", nrow(flagged)))
  }
  flagged
}
