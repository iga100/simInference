test_that("one-mean randomization test works correctly", {
  
  x <- c(12, 14, 15, 16, 18, 20, 22, 24)
  
  set.seed(123)
  
  result <- sim.one.mean(
    x = x,
    mu0 = 15,
    alternative = "two.sided",
    reps = 1000
  )
  
  # Check that the function returns a result
  expect_true(is.list(result))
  
  # Check that the p-value exists
  expect_true(is.numeric(result$p_value))
  
  # Check that the p-value is valid
  expect_length(result$p_value, 1)
  expect_true(
    result$p_value >= 0 &&
      result$p_value <= 1
  )
  
})

test_that("one-mean returned simulation statistics are standardized", {
  set.seed(123)
  r <- sim.one.mean(c(12, 15, 14, 16, 18, 20, 17, 19), mu0 = 15,
                    reps = 100, ci = TRUE)
  expect_length(r$simulated_statistics, 100)
  expect_length(r$ci_bootstrap, 100)
  expect_equal(mean(r$x_null), 15)
  expect_equal(r$p_value, (r$extreme_count + 1)/101)
  expect_false(any(c("mean_random", "randomization_distribution") %in% names(r)))
})

test_that("constant one-mean samples warn and produce degenerate distributions", {
  expect_warning(r <- sim.one.mean(rep(10, 5), mu0 = 10, reps = 100, ci = TRUE),
                 "zero sample variance")
  expect_equal(r$p_value, 1)
  expect_equal(r$simulated_statistics, rep(10, 100))
  expect_equal(r$ci_bootstrap, rep(10, 100))
  expect_warning(r <- sim.one.mean(rep(10, 5), mu0 = 12, reps = 100),
                 "zero sample variance")
  expect_equal(r$p_value, 1/101)
})
