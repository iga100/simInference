# Run from the folder containing simInference_data_interface_fixed.R
library(simInference)
d <- data.frame(Year = rep(c("FirstYear", "Junior", "Senior", "Sophomore"), each = 20),
                Sex = rep(c("F", "M"), 40), Score = seq_len(80),
                Pass = rep(c("Yes", "No"), 40))
compare <- function(a, b) {
  set.seed(123); first <- a()
  set.seed(123); second <- b()
  stopifnot(isTRUE(all.equal(first, second)))
}
compare(function() sim.chisq.ind(Year, Sex, data=d, reps=100, plot=FALSE),
        function() sim.chisq.ind(d$Year, d$Sex, reps=100, plot=FALSE))
compare(function() boot.one.mean(Score, data=d, reps=100),
        function() boot.one.mean(d$Score, reps=100))
compare(function() boot.two.mean(Score, Sex, data=d, reps=100),
        function() boot.two.mean(d$Score, d$Sex, reps=100))
compare(function() boot.one.prop(Pass, success="Yes", data=d, reps=100),
        function() boot.one.prop(d$Pass, success="Yes", reps=100))
compare(function() boot.two.prop(Pass, Sex, success="Yes", data=d, reps=100),
        function() boot.two.prop(d$Pass, d$Sex, success="Yes", reps=100))
compare(function() sim.one.mean(Score, mu0=40, data=d, reps=100),
        function() sim.one.mean(d$Score, mu0=40, reps=100))
compare(function() sim.one.prop(Pass, success="Yes", p0=.5, data=d, reps=100),
        function() sim.one.prop(d$Pass, success="Yes", p0=.5, reps=100))
compare(function() sim.two.mean(Score, Sex, data=d, reps=100),
        function() sim.two.mean(d$Score, d$Sex, reps=100))
compare(function() sim.two.prop(Pass, Sex, success="Yes", data=d, reps=100),
        function() sim.two.prop(d$Pass, d$Sex, success="Yes", reps=100))
counts <- data.frame(Observed = c(38L, 13L, 39L))
compare(function() sim.chisq.gof(Observed, data=counts, reps=100, plot=FALSE),
        function() sim.chisq.gof(counts$Observed, reps=100, plot=FALSE))
cat("All 10 data-interface comparisons passed.\n")
