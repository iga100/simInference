\name{sim.one.mean}
\alias{sim.one.mean}
\title{
Simulation-Based Test for a Population Mean
}
\description{
Performs a simulation-based hypothesis test for a population mean. Bootstrap confidence intervals can optionally be computed.
}
\usage{
sim.one.mean(x, mu0, alternative = "two.sided", reps = 1000,
             plot = FALSE, ci = FALSE, conf.level = 0.95,
             ci.method = c("percentile", "basic", "normal"),
             data = NULL)
}
\arguments{
  \item{x}{A numeric vector of observations.}
  \item{mu0}{A single finite numeric value specifying the hypothesized population mean.}
  \item{alternative}{A character string specifying the alternative hypothesis: "two.sided" (default), "less", or "greater".}
  \item{reps}{The number of simulation repetitions, an integer of at least 2 and no greater than the maximum R integer. Defaults to 1000.}
  \item{plot}{Logical. If \code{TRUE}, displays the simulated null distribution with extreme outcomes highlighted.}
  \item{ci}{Logical. If \code{TRUE}, computes bootstrap confidence intervals from the observed data.}
  \item{conf.level}{Confidence level, strictly between 0 and 1.}
  \item{ci.method}{Character vector containing one or more of "percentile", "basic", and "normal". By default all three are calculated.}
  \item{data}{Optional data frame. Unquoted column names are resolved in this data frame; without it, supply vectors or expressions in the calling environment.}
}
\details{

Missing observations are removed. At least two finite observations are required; infinite values are not allowed. The observed statistic is the sample mean, \eqn{\bar{x}=\frac{1}{n}\sum_{i=1}^{n}x_i}{x_bar = sum(x_i)/n}.

The null hypothesis is that the population mean equals the hypothesized value \eqn{\mu_0}{mu0}, specified by \code{mu0}. The observations are shifted using \eqn{x_i^{(0)}=x_i-\bar{x}+\mu_0}{x_i^(0) = x_i - x_bar + mu0}, so that the shifted sample mean equals \eqn{\mu_0}{mu0}. The shifted observations are resampled with replacement at the original sample size. The mean of each resample forms the null distribution. This is a null-centered bootstrap procedure that provides an approximate hypothesis test, not an exact permutation test.

Let \eqn{\bar{x}^{*}}{x_bar*} denote a simulated sample mean. For \code{alternative = "less"}, simulated means satisfying \eqn{\bar{x}^{*}\leq \bar{x}}{x_bar* <= x_bar} are considered extreme. For \code{alternative = "greater"}, simulated means satisfying \eqn{\bar{x}^{*}\geq \bar{x}}{x_bar* >= x_bar} are considered extreme. For \code{alternative = "two.sided"}, simulated means satisfying \eqn{\left|\bar{x}^{*}-\mu_0\right|\geq\left|\bar{x}-\mu_0\right|}{abs(x_bar* - mu0) >= abs(x_bar - mu0)} are considered extreme.

The simulation-based p-value is calculated as
\deqn{\textrm{p-value}=\frac{K+1}{B+1}}{p-value = (K + 1)/(B + 1)}
where \eqn{K} is the number of extreme simulated statistics (\code{extreme_count}) and \eqn{B} is the total number of simulations specified by \code{reps}. The adjustment prevents a reported p-value of zero. Ties are included using a small numerical tolerance. Increasing \code{reps} reduces Monte Carlo variability; \code{set.seed()} can be used for reproducibility.

If \code{ci = TRUE}, confidence intervals are computed from a separate bootstrap distribution based on the original observations rather than the null distribution, using \eqn{B} bootstrap repetitions as specified by \code{reps}. The original observations are resampled with replacement at the original sample size, and the mean is calculated for each resample. The percentile method uses the lower and upper quantiles of the bootstrap distribution at probabilities \eqn{\alpha/2}{alpha/2} and \eqn{1-\alpha/2}{1 - alpha/2}, where \eqn{\alpha=1-\textrm{conf.level}}{alpha = 1 - conf.level} and \code{conf.level} specifies the confidence level. The basic method reflects these quantiles about the observed estimate, and the normal method uses the bootstrap standard error and the corresponding standard normal quantile. All intervals are two-sided. Bootstrap intervals are approximate and may be unreliable for small or degenerate samples. Confidence interval arguments are validated even when \code{ci = FALSE}.

If all retained observations are identical, a warning is issued, the bootstrap distributions are degenerate, and the resulting p-values and confidence intervals may not adequately reflect sampling uncertainty.

The procedure assumes independent observations from a common population with finite, positive variance and a study design that supports the intended inference. The null-centered bootstrap test and bootstrap confidence intervals are approximate and may be unreliable for small samples, highly skewed distributions, or distributions with extreme observations.
}
\value{
A summary is printed to the console, and a list containing the following components is returned invisibly.
  \item{n}{number of retained observations.}
  \item{sample_mean}{observed sample mean.}
  \item{mu0}{hypothesized population mean.}
  \item{alternative}{alternative hypothesis used.}
  \item{p_value}{simulation-based p-value.}
  \item{extreme_count}{number of extreme simulated statistics.}
  \item{reps}{number of repetitions.}
  \item{ci}{data frame with Method, Lower and Upper columns, or NULL if ci is FALSE.}
  \item{conf.level}{requested confidence level, or NULL if ci is FALSE.}
  \item{ci.method}{requested interval methods, or NULL if ci is FALSE.}
  \item{ci_bootstrap}{vector of bootstrap sample means, or \code{NULL} if \code{ci = FALSE}.}
  \item{x_null}{vector of observations shifted to have the hypothesized population mean.}
  \item{simulated_statistics}{vector of simulated sample means under the null hypothesis.}
}
\references{
Lock, R. H., Lock, P. F., Lock Morgan, K., Lock, E. F., and Lock, D. F. (2020). \emph{Statistics: Unlocking the Power of Data}, 3rd edition. Wiley.
}
\seealso{
  \code{\link{boot.one.mean}},
  \code{\link{sim.two.mean}},
  \code{\link[stats]{t.test}}.
}
\examples{
set.seed(123)

# Numeric observations
x <- c(12, 15, 14, 16, 18, 20, 17, 19)
sim.one.mean(x, mu0 = 15)

# Data-frame interface and bootstrap confidence intervals
study <- data.frame(response = x)

result <- sim.one.mean(response, mu0 = 15,
                       data = study, ci = TRUE)

result$p_value

# Plot the null distribution
sim.one.mean(x, mu0 = 15, plot = TRUE)
}
