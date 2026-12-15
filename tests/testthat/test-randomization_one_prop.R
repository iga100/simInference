test_that("one-proportion randomization test works", {
  
  x <- c(rep("Yes", 68), rep("No", 32))
  
  set.seed(123)
  
  result <- sim.one.prop(
    x = x,
    success = "Yes",
    p0 = 0.60,
    alternative = "two.sided",
    reps = 1000
  )
  
  expect_equal(result$p_value, 0.1199, tolerance = 0.001)
  
})



test_that("one-proportion intervals are bounded and null statistics are returned", {
  set.seed(123)
  result <- sim.one.prop(c(1, rep(0, 9)), p0 = 0.5,
                         reps = 1000, ci = TRUE)
  expect_true(all(result$ci$Lower >= 0 & result$ci$Upper <= 1))
  expect_true(all(result$ci$Lower <= result$ci$Upper))
  expect_length(result$simulated_statistics, 1000)
  expect_false(any(c("p_random", "randomization_distribution") %in% names(result)))
  expect_equal(result$p_value, (result$extreme_count + 1) / 1001)
})


test_that("one-proportion display is aligned and preserves numeric results", {
  set.seed(123)
  output <- capture.output(result <- sim.one.prop(c(1, 0, 1, 1), p0 = 0.5, ci = TRUE))
  expect_true(any(output == "Simulation-Based One-Proportion Test"))
  expect_false(any(grepl("^=+$", output)))
  expect_true(any(output == sprintf("%-28s %s", "Sample size:", 4)))
  expect_true(any(grepl("Observed proportion: +0[.]7500", output)))
  expect_true(any(grepl("Extreme outcomes: +[0-9]+", output)))
  expect_true(any(grepl("95% Bootstrap Confidence Intervals", output, fixed = TRUE)))
  expect_true(any(grepl("^Percentile +[0-9][.][0-9]{4} +[0-9][.][0-9]{4}$", output)))
  expect_equal(result$p_value, (result$extreme_count + 1) / (result$reps + 1))
  expect_true(is.numeric(result$ci$Lower))
})
