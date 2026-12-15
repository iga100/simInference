test_that("two-proportion bootstrap CI works correctly", {
  
  # Create two groups
  group <- c(rep("A", 50), rep("B", 50))
  
  # Binary outcomes: Yes = success, No = failure
  x <- c(
    rep("Yes", 30), rep("No", 20),
    rep("Yes", 20), rep("No", 30)
  )
  
  set.seed(123)
  
  result <- boot.two.prop(
    x = x,
    group = group,
    success = "Yes",
    group1 = "A",
    group2 = "B",
    reps = 1000,
    conf.level = 0.95,
    ci.method = "percentile"
  )
  
  # Check the result is a list
  expect_true(is.list(result))
  
  # Check the observed difference in proportions
  observed_diff <- mean(x[group == "A"] == "Yes") -
    mean(x[group == "B"] == "Yes")
  
  expect_equal(observed_diff, 0.20, tolerance = 1e-10)
  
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
  
  # A difference in proportions must lie between -1 and 1
  expect_true(
    result$ci$Lower >= -1 &&
      result$ci$Upper <= 1
  )
  
})

test_that("two-proportion bootstrap reports group summaries and validates inputs", {
  x <- c(1, 1, 0, 1, 1, 0, 0, 1, 0, 0)
  group <- factor(rep(c("A", "B"), each = 5), levels = c("B", "A"))
  result <- boot.two.prop(x, group, reps = 100)
  expect_equal(result$group1, "B")
  expect_equal(result$estimate, -0.6)
  expect_equal(result$n1, 5)
  expect_equal(result$successes1, 1)
  expect_equal(result$failures2, 1)
  expect_equal(result$p_hat2, 0.8)
  expect_output(print(result), "Observed difference \\(B - A\\):")
  expect_error(boot.two.prop(x, group, group1 = "A"), "Specify both")
  x[1] <- 2
  expect_error(boot.two.prop(x, group), "at most two")
})
