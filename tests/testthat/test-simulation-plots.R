test_that("plot counts preserve all finite outcomes and extreme counts", {
  for (z in list(rep(2, 5), c(0, 0, 2, 2, 8), seq_len(100))) {
    extreme <- z >= median(z)
    d <- simInference:::.simulation_plot_counts(z, extreme)
    expect_equal(sum(d$counts), length(z))
    expect_equal(sum(d$extreme), sum(extreme))
    expect_true(all(d$extreme <= d$counts))
  }
})

test_that("shared plotting handles sparse, dense and infinite outcomes", {
  f <- tempfile(fileext = ".pdf")
  grDevices::pdf(f)
  on.exit({grDevices::dev.off(); unlink(f)}, add = TRUE)
  draw <- simInference:::.plot_simulation
  expect_error(draw(c(0, 2, 8), c(FALSE, TRUE, TRUE), 2, .75, "Test", "Statistic"), NA)
  expect_error(draw(1:100, 1:100 >= 90, 90, 12/101, "Test", "Statistic", 50, "two.sided"), NA)
  expect_error(draw(c(1, Inf), c(FALSE, TRUE), Inf, 2/3, "Test", "Statistic"), NA)
  expect_error(draw(c(Inf, Inf), c(TRUE, TRUE), Inf, 1, "Test", "Statistic"), NA)
})


test_that("one-proportion plot handles two-sided and one-sided tests", {
  f <- tempfile(fileext = ".pdf")
  grDevices::pdf(f)
  on.exit({grDevices::dev.off(); unlink(f)}, add = TRUE)
  for (alternative in c("two.sided", "less", "greater")) {
    set.seed(123)
    x <- c(rep(1, 7), rep(0, 3))
    a <- sim.one.prop(x, p0 = 0.5, alternative = alternative)
    set.seed(123)
    b <- sim.one.prop(x, p0 = 0.5, alternative = alternative, plot = TRUE)
    expect_identical(a, b)
  }
})
