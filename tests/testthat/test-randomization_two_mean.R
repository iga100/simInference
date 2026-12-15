test_that("two-mean randomization test works correctly", {
  
  # Create two groups
  group <- c(rep("A", 10), rep("B", 10))
  
  # Numerical observations
  x <- c(
    12, 14, 15, 16, 18, 20, 21, 22, 24, 25,
    10, 11, 12, 13, 14, 15, 16, 17, 18, 19
  )
  
  set.seed(123)
  
  result <- sim.two.mean(
    x = x,
    group = group,
    group1 = "A",
    group2 = "B",
    alternative = "two.sided",
    reps = 1000
  )
  
  # Check that the result is a list
  expect_true(is.list(result))
  
  # Check that the p-value is numeric
  expect_true(is.numeric(result$p_value))
  
  # Check that the p-value is a single number
  expect_length(result$p_value, 1)
  
  # Check that the p-value is between 0 and 1
  expect_true(
    result$p_value >= 0 &&
      result$p_value <= 1
  )
  
})

test_that("two-mean results use standardized names and bootstrap differences", {
  set.seed(123)
  x <- c(12, 15, 14, 16, 18, 20, 17, 19)
  g <- rep(c("A", "B"), each = 4)
  r <- sim.two.mean(x, g, reps = 100, ci = TRUE)
  expect_equal(r$observed_difference, -4.25)
  expect_length(r$simulated_statistics, 100)
  expect_length(r$ci_bootstrap, 100)
  expect_equal(r$p_value, (r$extreme_count + 1)/101)
  expect_false(any(c("difference", "difference_random",
                     "randomization_distribution") %in% names(r)))
})

test_that("constant groups warn about degenerate bootstrap intervals", {
  x <- rep(c(10, 15), each = 3)
  g <- rep(c("A", "B"), each = 3)
  expect_warning(r <- sim.two.mean(x, g, reps = 100, ci = TRUE),
                 "bootstrap confidence intervals are degenerate")
  expect_equal(r$ci_bootstrap, rep(-5, 100))
})
