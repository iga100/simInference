test_that("only the 11 public functions are exported", {
  expect_setequal(getNamespaceExports("simInference"), c(
    "boot.one.mean",
    "boot.one.prop",
    "boot.two.mean",
    "boot.two.prop",
    "sim.anova",
    "sim.chisq.gof",
    "sim.chisq.ind",
    "sim.one.mean",
    "sim.one.prop",
    "sim.two.mean",
    "sim.two.prop"
  ))
})
