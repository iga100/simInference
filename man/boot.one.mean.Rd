\name{boot.one.mean}
\alias{boot.one.mean}
\title{
Bootstrap Confidence Intervals for a Population Mean
}
\description{
Computes bootstrap confidence intervals for a population mean using the percentile, basic, and normal methods.
}
\usage{
boot.one.mean(x, reps = 1000, conf.level = 0.95,
              ci.method = c("percentile", "basic", "normal"),
              data = NULL)
}
\arguments{
  \item{x}{A numeric vector of observed responses.}
  \item{reps}{The number of bootstrap repetitions, an integer of at least 2 and no greater than the maximum R integer. Defaults to 1000.}
  \item{conf.level}{A single finite confidence level strictly between 0 and 1. Defaults to 0.95.}
  \item{ci.method}{A character vector containing one or more of "percentile", "basic", and "normal". By default, all three methods are used.}
  \item{data}{Optional data frame. Unquoted column names are resolved in this data frame; without it, supply vectors or expressions in the calling environment.}
}
\details{
Missing observations are removed. At least two non-missing observations are required. Remaining observations must be finite.

Let \eqn{n} denote the sample size and \eqn{x_1,\ldots,x_n}{x_1, ..., x_n} denote the observed responses. The observed sample mean is
\deqn{\bar{x}=\frac{1}{n}\sum_{i=1}^{n}x_i}{x_bar = sum(x_i)/n}

For each bootstrap repetition, a sample of size \eqn{n} is drawn with replacement from the original observations. Let \eqn{x_{1b}^*,\ldots,x_{nb}^*}{x_1b*, ..., x_nb*} denote the observations in bootstrap sample \eqn{b}. The corresponding bootstrap sample mean is
\deqn{\bar{x}_b^*=\frac{1}{n}\sum_{i=1}^{n}x_{ib}^*,\quad b=1,\ldots,B}{x_bar_b* = sum(x_ib*)/n, b = 1, ..., B}
The bootstrap distribution consists of \eqn{B} sample means, where \eqn{B} is the number of bootstrap repetitions specified by \code{reps}.

Let \eqn{\alpha=1-\mathrm{conf.level}}{alpha = 1 - conf.level}, and let \eqn{q_\gamma^*}{q_gamma*} denote the empirical quantile of the bootstrap means at probability \eqn{\gamma}{gamma}. The percentile confidence interval is
\deqn{[q_{\alpha/2}^*,q_{1-\alpha/2}^*]}{[q_(alpha/2)*, q_(1-alpha/2)*]}
The basic confidence interval reflects these quantiles about the observed sample mean:
\deqn{[2\bar{x}-q_{1-\alpha/2}^*,2\bar{x}-q_{\alpha/2}^*]}{[2*x_bar - q_(1-alpha/2)*, 2*x_bar - q_(alpha/2)*]}

The bootstrap standard error is the sample standard deviation of the bootstrap means:
\deqn{\widehat{SE}_{\mathrm{boot}}=\sqrt{\frac{1}{B-1}\sum_{b=1}^{B}(\bar{x}_b^*-\bar{x}_{\mathrm{boot}}^*)^2}}{SE_boot = sd(bootstrap means)}
where \eqn{\bar{x}_{\mathrm{boot}}^*=\frac{1}{B}\sum_{b=1}^{B}\bar{x}_b^*}{x_bar_boot* = sum(x_bar_b*)/B} is their mean. The normal confidence interval is
\deqn{[\bar{x}-z_{1-\alpha/2}\widehat{SE}_{\mathrm{boot}},\bar{x}+z_{1-\alpha/2}\widehat{SE}_{\mathrm{boot}}]}{[x_bar - z*SE_boot, x_bar + z*SE_boot]}
where \eqn{z_{1-\alpha/2}}{z} is the corresponding standard normal quantile.

All intervals are two-sided. The procedure assumes independent observations from a common population with finite variance and a study design that supports the intended inference. Bootstrap confidence intervals are approximate and may be unreliable for small samples, highly skewed distributions, or samples containing extreme observations. When all observations are identical, the bootstrap distribution is degenerate and intervals have zero width. Such intervals do not imply certainty about the population mean.

Increasing \code{reps} reduces Monte Carlo variability. \code{set.seed()} can be used for reproducibility.
}
\value{
A list of class \code{"bootstrap_ci_result"} is returned visibly. Its print method displays a summary in the console. The list contains the following components:
  \item{estimate}{observed sample mean.}
  \item{ci}{data frame with Method, Lower and Upper columns.}
  \item{conf.level}{requested confidence level.}
  \item{ci.method}{selected interval methods.}
  \item{ci_bootstrap}{vector of bootstrap sample means.}
  \item{reps}{number of bootstrap repetitions.}
  \item{parameter}{character description of the estimated population parameter.}
  \item{n}{sample size.}
  \item{sd}{sample standard deviation.}
}
\references{
Lock, R. H., Lock, P. F., Lock Morgan, K., Lock, E. F., and Lock, D. F. (2020). \emph{Statistics: Unlocking the Power of Data}, 3rd edition. Wiley.
}
\seealso{
  \code{\link{sim.one.mean}},
  \code{\link{boot.two.mean}},
  \code{\link[stats]{t.test}}.
}
\examples{
set.seed(123)

# Numeric observations
x <- c(12, 15, 14, 16, 18, 20, 17, 19)
boot.one.mean(x)

# Data-frame interface
study <- data.frame(response = x)
result <- boot.one.mean(response, data = study)
result$ci

# Select a confidence level and interval method
boot.one.mean(x, conf.level = 0.90, ci.method = "percentile")
}
