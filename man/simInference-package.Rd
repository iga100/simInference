\name{simInference-package}
\alias{simInference-package}
\alias{simInference}
\docType{package}
\title{Simulation-Based Statistical Inference}
\description{
Provides simulation-based methods for statistical inference, including
hypothesis tests for means and proportions, chi-square goodness-of-fit
and independence tests, permutation-based analysis of variance, and
bootstrap confidence intervals. The package is designed for statistics
education and applied statistical analysis.
}
\details{
The simInference package provides a unified framework for conducting
simulation-based hypothesis tests and constructing bootstrap confidence
intervals. Hypothesis tests use simulated null distributions to approximate
p-values, while bootstrap confidence intervals are constructed using the
percentile, basic, and normal methods.

The package supports vector inputs and data-frame column expressions.
Simulation-based hypothesis tests also provide optional visualization of
the simulated null distributions, with extreme outcomes highlighted.

\strong{Simulation-Based Hypothesis Tests}
\describe{
  \item{\code{\link{sim.one.prop}()}}{Test for a population proportion.}
  \item{\code{\link{sim.two.prop}()}}{Test for a difference in population proportions.}
  \item{\code{\link{sim.one.mean}()}}{Test for a population mean.}
  \item{\code{\link{sim.two.mean}()}}{Test for a difference in population means.}
  \item{\code{\link{sim.chisq.gof}()}}{Chi-square goodness-of-fit test.}
  \item{\code{\link{sim.chisq.ind}()}}{Chi-square test of independence.}
  \item{\code{\link{sim.anova}()}}{One-way analysis of variance.}
}

\strong{Bootstrap Confidence Intervals}
\describe{
  \item{\code{\link{boot.one.prop}()}}{Confidence intervals for a population proportion.}
  \item{\code{\link{boot.two.prop}()}}{Confidence intervals for a difference in population proportions.}
  \item{\code{\link{boot.one.mean}()}}{Confidence intervals for a population mean.}
  \item{\code{\link{boot.two.mean}()}}{Confidence intervals for a difference in population means.}
}
}
\author{
Innocent Abaa

Maintainer: Innocent Abaa \email{iga100@juniata.edu}
}
\references{
Lock, R. H., Lock, P. F., Lock Morgan, K., Lock, E. F., and Lock, D. F.
(2020). \emph{Statistics: Unlocking the Power of Data}. 3rd Edition. Wiley.
}
\examples{
set.seed(123)

# Simulation-based test for a population proportion
x <- c(1, 0, 1, 1, 0, 1, 1, 0, 1, 1)
sim.one.prop(x, p0 = 0.5, plot = TRUE)

# Simulation-based test for a population mean
scores <- c(12, 15, 14, 16, 18, 20, 17, 19)
sim.one.mean(scores, mu0 = 15)

# Bootstrap confidence intervals for a population mean
boot.one.mean(scores)
}
\keyword{package}
