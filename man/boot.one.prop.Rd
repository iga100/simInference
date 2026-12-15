\name{boot.one.prop}
\alias{boot.one.prop}
\title{
Bootstrap Confidence Intervals for a Population Proportion
}
\description{
Computes bootstrap confidence intervals for a population proportion using the percentile, basic, and normal methods.
}
\usage{
boot.one.prop(x, success = NULL, reps = 1000, conf.level = 0.95,
              ci.method = c("percentile", "basic", "normal"),
              data = NULL)
}
\arguments{
  \item{x}{A vector of categorical responses.}
  \item{success}{A single non-missing value identifying the success category. If \code{NULL} (the default), success is defined as 1 for numeric 0/1 data and \code{TRUE} for logical data. For other data, success must be specified explicitly. Other observations count as failures.}
  \item{reps}{The number of bootstrap repetitions, an integer of at least 2 and no greater than the maximum R integer. Defaults to 1000.}
  \item{conf.level}{A single finite confidence level strictly between 0 and 1. Defaults to 0.95.}
  \item{ci.method}{A character vector containing one or more of "percentile", "basic", and "normal". By default, all three methods are used.}
  \item{data}{Optional data frame. Unquoted column names are resolved in this data frame; without it, supply vectors or expressions in the calling environment.}
}
\details{
Missing observations are removed. At least two non-missing observations and at most two observed response categories are required. The success label must be compatible with the retained data; an unobserved binary numeric or logical category, or a declared factor level, is permitted. All other observations count as failures.

Let \eqn{n} denote the sample size and \eqn{s} denote the number of observed successes. The observed sample proportion is
\deqn{\hat{p}=\frac{s}{n}}{p_hat = s/n}

For each bootstrap repetition, the number of successes is generated from a binomial distribution:
\deqn{S_b^*\sim\mathrm{Binomial}(n,\hat{p}),\quad b=1,\ldots,B}{S_b* ~ Binomial(n, p_hat), b = 1, ..., B}
The corresponding bootstrap sample proportion is
\deqn{\hat{p}_b^*=\frac{S_b^*}{n}}{p_b* = S_b*/n}
where \eqn{B} is the number of bootstrap repetitions specified by \code{reps}. This is equivalent to resampling the observed binary responses with replacement.

Let \eqn{\alpha=1-\mathrm{conf.level}}{alpha = 1 - conf.level}, and let \eqn{q_\gamma^*}{q_gamma*} denote the empirical quantile of the bootstrap proportions at probability \eqn{\gamma}{gamma}. The percentile confidence interval is
\deqn{[q_{\alpha/2}^*,q_{1-\alpha/2}^*]}{[q_(alpha/2)*, q_(1-alpha/2)*]}
The basic confidence interval reflects these quantiles about the observed proportion:
\deqn{[2\hat{p}-q_{1-\alpha/2}^*,2\hat{p}-q_{\alpha/2}^*]}{[2*p_hat - q_(1-alpha/2)*, 2*p_hat - q_(alpha/2)*]}

The bootstrap standard error is the sample standard deviation of the bootstrap proportions:
\deqn{\widehat{SE}_{\mathrm{boot}}=\sqrt{\frac{1}{B-1}\sum_{b=1}^{B}(\hat{p}_b^*-\bar{p}^*)^2}}{SE_boot = sd(bootstrap proportions)}
where \eqn{\bar{p}^*}{p_bar*} is their mean. The normal confidence interval is
\deqn{[\hat{p}-z_{1-\alpha/2}\widehat{SE}_{\mathrm{boot}},\hat{p}+z_{1-\alpha/2}\widehat{SE}_{\mathrm{boot}}]}{[p_hat - z*SE_boot, p_hat + z*SE_boot]}
where \eqn{z_{1-\alpha/2}}{z} is the corresponding standard normal quantile.

All intervals are two-sided. Endpoints are clipped to [0, 1]; clipping does not guarantee the requested coverage probability. The procedure assumes independent observations from a common population and a study design that supports the intended inference. Bootstrap intervals are approximate and may be unreliable for small samples or proportions close to 0 or 1. When all observations are successes or all are failures, the bootstrap distribution is degenerate and intervals have zero width. Such intervals do not imply certainty about the population proportion.

Increasing \code{reps} reduces Monte Carlo variability. \code{set.seed()} can be used for reproducibility.
}
\value{
A list of class \code{"bootstrap_ci_result"} is returned visibly. Its print method displays a summary in the console. The list contains the following components:
  \item{estimate}{observed sample proportion.}
  \item{ci}{data frame with Method, Lower and Upper columns.}
  \item{conf.level}{requested confidence level.}
  \item{ci.method}{selected interval methods.}
  \item{ci_bootstrap}{vector of bootstrap sample proportions.}
  \item{reps}{number of bootstrap repetitions.}
  \item{parameter}{character description of the estimated population parameter.}
  \item{n}{sample size.}
  \item{success}{success category.}
  \item{successes}{number of observed successes.}
  \item{failures}{number of observed failures.}
}
\references{
Lock, R. H., Lock, P. F., Lock Morgan, K., Lock, E. F., and Lock, D. F. (2020). \emph{Statistics: Unlocking the Power of Data}, 3rd edition. Wiley.
}
\seealso{
  \code{\link{sim.one.prop}},
  \code{\link{boot.two.prop}},
  \code{\link[stats]{prop.test}},
  \code{\link[stats]{binom.test}}.
}
\examples{
set.seed(123)

# Numeric binary responses
x <- c(1, 0, 1, 1, 0, 1, 1, 0, 1, 1)
boot.one.prop(x)

# Categorical responses
response <- c("Yes", "No", "Yes", "Yes", "No",
              "Yes", "Yes", "No", "Yes", "Yes")
boot.one.prop(response, success = "Yes")

# Data-frame interface
study <- data.frame(response = response)
result <- boot.one.prop(response, success = "Yes", data = study)
result$ci

# Select a confidence level and interval method
boot.one.prop(x, conf.level = 0.90, ci.method = "percentile")
}
