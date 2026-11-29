test_that("all exported simulation functions default to 1000 repetitions", {
  functions <- list(
    sim.one.prop,
    sim.one.mean,
    sim.two.prop,
    sim.two.mean,
    boot.one.prop,
    boot.one.mean,
    boot.two.prop,
    boot.two.mean,
    sim.chisq.gof,
    sim.chisq.ind,
    sim.anova
  )
  for (fun in functions) {
    expect_equal(formals(fun)$reps, 1000)
  }
})
