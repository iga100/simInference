test_that("two-mean bootstrap CI works correctly", {
  
  # Create two groups
  group <- c(rep("A", 10), rep("B", 10))
  
  # Numerical observations
  x <- c(
    12, 14, 15, 16, 18, 20, 21, 22, 24, 25,
    10, 11, 12, 13, 14, 15, 16, 17, 18, 19
  )
  
  set.seed(123)
  
  result <- boot.two.mean(
    x = x,
    group = group,
    group1 = "A",
    group2 = "B",
    reps = 1000,
    conf.level = 0.95,
    ci.method = "percentile"
  )
  
  # Check the result is a list
  expect_true(is.list(result))
  
  # Check the observed difference in means
  observed_diff <- mean(x[group == "A"]) -
    mean(x[group == "B"])
  
  expect_equal(observed_diff, 4.2, tolerance = 1e-10)
  
  # Check the confidence interval exists
  expect_true(is.data.frame(result$ci))
  
  # Check the method
  expect_equal(result$ci$Method, "percentile")
  
  # Check that both endpoints exist
  expect_length(c(result$ci$Lower, result$ci$Upper), 2)
  
  # Check that the endpoints are finite and ordered
  expect_true(
    all(is.finite(c(result$ci$Lower, result$ci$Upper))) &&
      result$ci$Lower <= result$ci$Upper
  )
  
  # Check that the interval lies within possible
  # differences based on the observed sample ranges
  min_diff <- min(x[group == "A"]) - max(x[group == "B"])
  max_diff <- max(x[group == "A"]) - min(x[group == "B"])
  
  expect_true(
    result$ci$Lower >= min_diff &&
      result$ci$Upper <= max_diff
  )
  
})

test_that("two-mean bootstrap returns group summaries and correct intervals", {
  x <- c(12, 15, 14, 16, 18, 20, 17, 19)
  group <- rep(c("A", "B"), each = 4)
  set.seed(123)
  r <- boot.two.mean(x, group)
  expect_s3_class(r, "bootstrap_ci_result")
  expect_length(r, 15)
  expect_equal(r$estimate, -4.25)
  expect_equal(c(r$n1, r$n2), c(4, 4))
  expect_equal(c(r$mean1, r$mean2), c(14.25, 18.5))
  expect_equal(c(r$sd1, r$sd2), c(sd(x[1:4]), sd(x[5:8])))
  q <- unname(quantile(r$ci_bootstrap, c(.025, .975)))
  margin <- qnorm(.975) * sd(r$ci_bootstrap)
  expect_equal(r$ci$Lower, c(q[1], 2*r$estimate-q[2], r$estimate-margin))
  expect_equal(r$ci$Upper, c(q[2], 2*r$estimate-q[1], r$estimate+margin))
  expect_output(print(r), "Bootstrap Confidence Intervals for a Difference in Population Means")
  expect_output(print(r), "Sample standard deviation")
  expect_error(boot.two.mean(x, group, group1 = "A"), "Specify both")
  expect_equal(boot.two.mean(x, factor(group, levels = c("B", "A")), reps = 10)$estimate, 4.25)
  expect_equal(boot.two.mean(c(x, NA), c(group, "A"), reps = 10)$estimate, -4.25)
  expect_error(boot.two.mean(c(x, Inf), c(group, "A")), "finite")
  study <- data.frame(response = x, treatment = group)
  expect_equal(boot.two.mean(response, treatment, data = study, reps = 10)$estimate, -4.25)
  d <- boot.two.mean(rep(c(2, 5), each = 4), group, reps = 10)
  expect_equal(d$ci$Lower, rep(-3, 3))
  expect_equal(d$ci$Upper, rep(-3, 3))
})
