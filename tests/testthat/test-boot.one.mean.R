test_that("one-mean bootstrap CI works correctly", {
  
  # Sample numerical data
  x <- c(12, 14, 15, 16, 18, 20, 22, 24)
  
  set.seed(123)
  
  result <- boot.one.mean(
    x = x,
    reps = 1000,
    conf.level = 0.95,
    ci.method = "percentile"
  )
  
  # Check the result is a list
  expect_true(is.list(result))
  
  # Check the observed sample mean
  expect_equal(result$estimate, mean(x))
  
  # Check that the confidence interval exists
  expect_true(is.data.frame(result$ci))
  
  # Check the confidence interval method
  expect_equal(result$ci$Method, "percentile")
  
  # Check that both endpoints exist
  expect_length(c(result$ci$Lower, result$ci$Upper), 2)
  
  # Check that the endpoints are finite and ordered
  expect_true(
    all(is.finite(c(result$ci$Lower, result$ci$Upper))) &&
      result$ci$Lower <= result$ci$Upper
  )
  
  # Check that the CI is within the sample range
  expect_true(
    result$ci$Lower >= min(x) &&
      result$ci$Upper <= max(x)
  )
  
})

test_that("one-mean bootstrap metadata and intervals match the resamples", {
  x <- c(12, 15, 14, 16, 18, 20, 17, 19, NA_real_)
  set.seed(123)
  result <- boot.one.mean(x, reps = 100)
  expect_s3_class(result, "bootstrap_ci_result")
  expect_equal(result$n, 8L)
  expect_equal(result$sd, stats::sd(x, na.rm = TRUE))
  expect_equal(result$estimate, mean(x, na.rm = TRUE))
  expect_length(result$ci_bootstrap, 100)
  q <- as.numeric(stats::quantile(result$ci_bootstrap, c(.025, .975)))
  normal <- result$estimate + c(-1, 1) * stats::qnorm(.975) * stats::sd(result$ci_bootstrap)
  expect_equal(result$ci$Lower, c(q[1], 2 * result$estimate - q[2], normal[1]))
  expect_equal(result$ci$Upper, c(q[2], 2 * result$estimate - q[1], normal[2]))
  expect_output(print(result), "Bootstrap Confidence Intervals for a Population Mean")
  expect_output(print(result), "Sample standard deviation:")
  expect_output(print(result), "2.6693", fixed = TRUE)
  set.seed(123)
  expect_equal(boot.one.mean(response, data = data.frame(response = x), reps = 100), result)
})

test_that("one-mean bootstrap handles constant and invalid samples", {
  result <- boot.one.mean(rep(4, 5), reps = 10)
  expect_equal(result$sd, 0)
  expect_equal(result$ci$Lower, rep(4, 3))
  expect_equal(result$ci$Upper, rep(4, 3))
  expect_error(boot.one.mean(c(1, Inf)))
  expect_error(boot.one.mean(c(1, NA_real_)))
  expect_error(boot.one.mean(c("a", "b")))
  result <- boot.one.mean(1:5, reps = 10, conf.level = .90, ci.method = "percentile")
  expect_equal(result$ci$Method, "percentile")
  expect_output(print(result), "90% Bootstrap Confidence Intervals", fixed = TRUE)
})
