\name{sim.one.mean}
\alias{sim.one.mean}
\alias{randomization_one_mean_test}
\title{
Simulation-Based Hypothesis Test for Population Mean
}
\description{
Tests a hypothesis about the population mean using simulation.
}
\usage{
sim.one.mean(x, mu0, alternative = "two.sided", reps = 1000,
             plot = FALSE, ci = FALSE, conf.level = 0.95,
             ci.method = c("percentile", "basic", "normal"),
             data = NULL)
}
\arguments{
  \item{x}{Numeric vector of finite observations.}
  \item{mu0}{Single finite numeric null mean.}
  \item{alternative}{One of "two.sided" (default), "less", or "greater"; specifies the direction of the alternative hypothesis.}
  \item{reps}{Integer number of repetitions, at least 2 and no greater than the maximum R integer. Default is 1000.}
  \item{plot}{Single logical value. If TRUE, displays a histogram highlighting extreme simulated statistics. Default is FALSE.}
  \item{ci}{Single logical value. If TRUE, also computes bootstrap confidence intervals from the observed data. Default is FALSE.}
  \item{conf.level}{Single finite confidence level strictly between 0 and 1. Default is 0.95.}
  \item{ci.method}{Character vector containing one or more of "percentile", "basic", and "normal". By default all three are calculated.}
  \item{data}{Optional data frame. Unquoted column names are resolved in this data frame; without it, supply vectors or expressions in the calling environment.}
}
\details{
The legacy name \code{randomization_one_mean_test()} is retained as an alias with identical arguments and behavior.

Missing observations are removed. At least two finite observations are required; infinite values are not allowed. The observed statistic is the sample mean, \eqn{\bar x}{x_bar}.

The null hypothesis is that the population mean equals \code{mu0}. The observations are shifted by the difference between the hypothesized and observed means, then resampled with replacement at the original sample size. The mean of each resample forms the null distribution. This is a null-centered bootstrap procedure.

Let \eqn{\bar{x}}{x_bar} denote the observed sample mean and \eqn{\bar{x}^{*}}{x_bar*} denote a simulated sample mean. For \code{alternative = "less"}, simulated statistics less than or equal to the observed statistic are considered extreme, i.e., \eqn{\bar{x}^{*}\leq \bar{x}}{x_bar* <= x_bar}. For \code{alternative = "greater"}, simulated statistics greater than or equal to the observed statistic are considered extreme, i.e., \eqn{\bar{x}^{*}\geq \bar{x}}{x_bar* >= x_bar}. For \code{alternative = "two.sided"}, simulated statistics whose absolute deviations from the hypothesized value \eqn{\mu_0}{mu0} are greater than or equal to that of the observed statistic are considered extreme, i.e., \eqn{\left|\bar{x}^{*}-\mu_0\right|\geq\left|\bar{x}-\mu_0\right|}{abs(x_bar* - mu0) >= abs(x_bar - mu0)}. For a two-sided test, simulated statistics at least as far from the hypothesized value as the observed statistic are extreme.

The simulation-based p-value is calculated as
\deqn{\textrm{p-value}=\frac{K+1}{B+1}}{p-value = (K + 1)/(B + 1)}
where \eqn{K} is the number of extreme simulated statistics (\code{extreme_count}) and \eqn{B} is the total number of simulations specified by \code{reps}. The adjustment prevents a reported p-value of zero. Ties are included using a small numerical tolerance. Increasing \code{reps} reduces Monte Carlo variability; \code{set.seed()} can be used for reproducibility.

If \code{ci = TRUE}, confidence intervals are computed from a separate bootstrap distribution based on the original observations rather than the null distribution, using \eqn{B} bootstrap repetitions as specified by \code{reps}. The original observations are resampled with replacement at the original sample size, and the mean is calculated for each resample. The percentile method uses the lower and upper quantiles of the bootstrap distribution at probabilities \eqn{\alpha/2}{alpha/2} and \eqn{1-\alpha/2}{1 - alpha/2}, where alpha is one minus the confidence level. The basic method reflects these quantiles about the observed estimate, and the normal method uses the bootstrap standard error and the corresponding standard normal quantile. All intervals are two-sided. Bootstrap intervals are approximate and may be unreliable for small or degenerate samples. Confidence interval arguments are validated even when \code{ci = FALSE}.

The procedure assumes independent observations and a study design that supports the intended inference.
}
\value{
An invisible list containing the following components: A summary is printed to the console.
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
  \item{ci_bootstrap}{bootstrap statistics from the observed data, or NULL if ci is FALSE.}
  \item{x_null}{observations shifted to have the null mean.}
  \item{mean_random}{simulated sample means under the null.}
  \item{randomization_distribution}{alias for the vector of simulated null statistics.}
}
\references{
Lock, R. H., Lock, P. F., Lock Morgan, K., Lock, E. F., and Lock, D. F. (2020). \emph{Statistics: Unlocking the Power of Data}, 3rd edition. Wiley. An instructional reference for simulation-based inference.
}
\seealso{
\code{\link{boot.one.mean}}, \code{\link{sim.anova}}.
}
\examples{
set.seed(123)
# Example 1: Ordinary vectors
x <- c(12, 15, 14, 16, 18, 20, 17, 19)
sim.one.mean(x, mu0 = 15)

# Example 2: Data-frame interface
study <- data.frame(response = x)
result <- sim.one.mean(response, mu0 = 15,
    data = study, ci = TRUE)
result$p_value

# Example 3: Plot the null distribution
sim.one.mean(x, mu0 = 15, plot = TRUE)
}
