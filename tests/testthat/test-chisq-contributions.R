test_that("goodness-of-fit contributions retain names and sum to statistic", {
  x <- sim.chisq.gof(c(A = 30, B = 45, C = 25), reps = 10)
  expect_equal(x$contributions, c(A = 1/3, B = 49/12, C = 25/12))
  expect_equal(sum(x$contributions), x$statistic)
  expect_output(print(x), "Contribution")
})

test_that("independence contributions retain dimensions and sum to statistic", {
  tab <- matrix(c(30, 20, 15, 35), nrow = 2,
                dimnames = list(c("A", "B"), c("Yes", "No")))
  x <- sim.chisq.ind(tab, reps = 10)
  expect_equal(x$contributions, (tab - x$expected)^2 / x$expected)
  expect_equal(dimnames(x$contributions), dimnames(tab))
  expect_equal(sum(x$contributions), x$statistic)
  expect_output(print(x), "Contribution")
})
