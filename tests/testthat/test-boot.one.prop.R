test_that("one-proportion bootstrap CI works correctly", {
  
  # Sample data
  x <- c(rep("Yes", 60), rep("No", 40))
  
  set.seed(123)
  
  result <- boot.one.prop(
    x = x,
    success = "Yes",
    reps = 1000,
    conf.level = 0.95,
    ci.method = "percentile"
  )
  
  # Check the result is a list
  expect_true(is.list(result))
  
  # Check the observed sample proportion
  expect_equal(mean(x == "Yes"), 0.60)
  
  # Check the confidence interval exists
  expect_true(is.data.frame(result$ci))
  
  # Check the method
  expect_equal(result$ci$Method, "percentile")
  
  # Check the two confidence interval endpoints
  expect_length(c(result$ci$Lower, result$ci$Upper), 2)
  
  # Check that the bounds are valid
  expect_true(
    is.finite(result$ci$Lower) &&
      is.finite(result$ci$Upper) &&
      result$ci$Lower >= 0 &&
      result$ci$Upper <= 1 &&
      result$ci$Lower <= result$ci$Upper
  )
  
  # Independently verify the sample estimate
  if (!is.null(result$estimate)) {
    expect_equal(as.numeric(result$estimate), 0.60)
  }
  
})

test_that("one-proportion bootstrap reports counts and validates categories", {
  set.seed(123)
  result <- boot.one.prop(c(1, 0, 1, NA), reps = 20)
  expect_s3_class(result, "bootstrap_ci_result")
  expect_equal(result$n, 3)
  expect_equal(result$success, "1")
  expect_equal(result$successes, 2)
  expect_equal(result$failures, 1)
  expect_equal(result$estimate, 2/3)
  expect_error(boot.one.prop(c("A", "B", "C"), success = "A"),
               "at most two observed categories")
  boundary <- boot.one.prop(rep(1, 4), reps = 20)
  expect_equal(boundary$ci$Lower, rep(1, 3))
  expect_equal(boundary$ci$Upper, rep(1, 3))
})


test_that("one-proportion bootstrap prints a standardized summary", {
  set.seed(123)
  result <- boot.one.prop(c("Yes", "No", "Yes", "No"), success = "Yes", reps = 20)
  before <- result$ci
  output <- paste(capture.output(print(result)), collapse = "\n")
  expect_match(output, "Bootstrap Confidence Intervals for a Population Proportion", fixed = TRUE)
  expect_match(output, "Sample size: +4")
  expect_match(output, "Success category: +Yes")
  expect_match(output, "Number of successes: +2")
  expect_match(output, "Number of failures: +2")
  expect_match(output, "Observed proportion: +0\\.5000")
  expect_match(output, "Number of bootstrap samples: +20")
  expect_match(output, "95% Bootstrap Confidence Intervals", fixed = TRUE)
  expect_match(output, "Percentile +[0-9]\\.[0-9]{4}")
  expect_identical(result$ci, before)
})
