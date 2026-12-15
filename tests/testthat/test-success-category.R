test_that("proportion functions consistently resolve success", {
  x <- c(1, 1, 0, 0, 1, 0, 0, 0)
  g <- rep(c("A", "B"), each = 4)
  calls <- list(
    function(x, ...) sim.one.prop(x, p0 = .5, reps = 20, ...),
    function(x, ...) sim.two.prop(x, g, reps = 20, ...),
    function(x, ...) boot.one.prop(x, reps = 20, ...),
    function(x, ...) boot.two.prop(x, g, reps = 20, ...)
  )
  for (f in calls) {
    set.seed(123); a <- f(x)
    set.seed(123); b <- f(x, success = 1)
    expect_equal(a, b)
    set.seed(123); a <- f(as.logical(x))
    set.seed(123); b <- f(as.logical(x), success = TRUE)
    expect_equal(a, b)
    labels <- ifelse(x == 1, "Yes", "No")
    expect_error(f(labels), "Please specify")
    expect_error(f(factor(labels)), "Please specify")
    expect_error(f(labels, success = "Other"), "not found")
    expect_error(f(x, success = 2), "not found")
    expect_no_error(f(labels, success = "Yes"))
    expect_no_error(f(x, success = 0))
  }
})
