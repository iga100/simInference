test_that("two-proportion randomization test works correctly", {
  
  # Create two groups
  group <- c(rep("A", 50), rep("B", 50))
  
  # Binary outcomes: 1 = success, 0 = failure
  x <- c(
    rep(1, 30), rep(0, 20),
    rep(1, 20), rep(0, 30)
  )
  
  set.seed(123)
  
  result <- sim.two.prop(
    x = x,
    group = group,
    success = 1,
    group1 = "A",
    group2 = "B",
    alternative = "two.sided",
    reps = 1000
  )
  
  # Check the result is a list
  expect_true(is.list(result))
  
  # Check that the p-value is numeric
  expect_true(is.numeric(result$p_value))
  
  # Check that the p-value is between 0 and 1
  expect_true(
    result$p_value >= 0 &&
      result$p_value <= 1
  )
  
  # Check that the p-value is a single number
  expect_length(result$p_value, 1)
  
})

test_that("two-proportion results use standardized names and bounded intervals", {
  set.seed(123)
  g <- rep(c("A", "B"), each = 5)
  x <- c(1, 1, 0, 1, 1, 0, 0, 1, 0, 0)
  r <- sim.two.prop(x, g, reps = 100, ci = TRUE)
  expect_equal(r$observed_difference, 0.6)
  expect_length(r$simulated_statistics, 100)
  expect_false(any(c("difference", "difference_random", "randomization_distribution") %in% names(r)))
  expect_equal(r$p_value, (r$extreme_count + 1) / 101)
  expect_true(all(r$ci$Lower >= -1 & r$ci$Upper <= 1))
  expect_true(all(r$ci$Lower <= r$ci$Upper))
})

test_that("two-proportion tests accept degenerate binary samples", {
  g <- rep(c("A", "B"), each = 3)
  for (v in c(0, 1)) {
    r <- sim.two.prop(rep(v, 6), g, reps = 20, ci = TRUE)
    expect_equal(r$observed_difference, 0)
    expect_equal(r$simulated_statistics, rep(0, 20))
    expect_equal(r$p_value, 1)
    expect_equal(r$ci$Lower, rep(0, 3))
    expect_equal(r$ci$Upper, rep(0, 3))
  }
  expect_error(sim.two.prop(c(0, 1, 2, 0, 1, 2), g), "at most two")
})
