new_dir <- function() {
  dir <- tempfile("inrep-test-")
  dir.create(dir)
  dir
}

binary_bank <- function() {
  data.frame(
    id = paste0("I", 1:4),
    Question = paste("Item", 1:4),
    a = c(1, 1.5, 0.8, 2),
    b = c(-1, 0, 0.5, 1),
    Answer = c("A", "B", "A", "C")
  )
}

graded_bank <- function() {
  data.frame(
    id = paste0("G", 1:3),
    Question = paste("Item", 1:3),
    a = c(1.2, 0.9, 1.8),
    b1 = c(-2, -1.5, -1), b2 = c(-1, -0.5, 0), b3 = c(0, 0.5, 1), b4 = c(1, 1.5, 2),
    ResponseCategories = "1,2,3,4,5"
  )
}

quiet_config <- function(...) suppressMessages(inrep::create_study_config(...))
