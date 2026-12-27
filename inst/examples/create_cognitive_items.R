# Example: build a small cognitive item bank with simulated 2PL parameters.
# The parameters are random draws, not calibrations, and the items are informal
# examples. launch_study() also needs the answer options in Option1 to Option4
# before it can administer them. This script does not reproduce
# data/cognitive_items.rda, which has the columns item_id, content, domain,
# difficulty and discrimination.

set.seed(42)

cognitive_items <- data.frame(
  Question = c(
    "Complete the analogy: Cat is to Kitten as Dog is to ___",
    "Which word does not belong: Apple, Orange, Banana, Carrot",
    "Arrange these words to form a sentence: quickly/ran/the/dog",
    "Which of these is a synonym for 'abundant'?",
    "What is the opposite of 'construct'?",
    "Complete: 'Beginning' is to 'End' as 'Alpha' is to ___",

    "What comes next in the sequence: 2, 4, 8, 16, ___",
    "If 3x + 7 = 22, what is the value of x?",
    "A train travels 120 km in 2 hours. What is its speed in km/h?",
    "What is 15% of 240?",
    "Solve: (12 + 8) ÷ 4 × 3",
    "A shop offers 20% discount. If an item costs $50, what do you pay?",
    "What is the next number: 1, 1, 2, 3, 5, 8, ___",
    "If you buy 3 items at $2.50 each, how much change do you get from $10?",
    "What is 2/3 of 150?",

    "If a rectangle has length 8 and width 5, what is its area?",
    "A circle has radius 5. What is its circumference? (π ≈ 3.14)",
    "If a square has side length 4, what is its perimeter?",
    "What is the area of a triangle with base 6 and height 4?",
    "How many faces does a cube have?",
    "What is the volume of a rectangular prism (3×4×5)?"
  ),

  Answer = c(
    "Puppy", "Carrot", "The dog ran quickly", "Plentiful", "Destroy", "Omega",
    "32", "5", "60", "36", "15", "40", "13", "2.50", "100",
    "40", "31.4", "16", "12", "6", "60"
  ),

  domain = rep(c("Verbal_Reasoning", "Numerical_Reasoning", "Geometry"),
               times = c(6, 9, 6)),

  stringsAsFactors = FALSE
)

n_items <- nrow(cognitive_items)
cognitive_items$a <- round(runif(n_items, 0.8, 2.5), 3)
cognitive_items$b <- round(rnorm(n_items, 0, 1.2), 3)

# Saved in the working directory, so the data set of the package stays as it is
save(cognitive_items, file = "cognitive_items.rda")
