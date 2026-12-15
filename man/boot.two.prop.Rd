\name{boot.two.prop}
\alias{boot.two.prop}
\title{
Bootstrap Confidence Intervals for a Difference in Population Proportions
}
\description{
Computes bootstrap confidence intervals for a difference in population proportions using the percentile, basic, and normal methods.
}
\usage{
boot.two.prop(x, group, success = NULL, group1 = NULL, group2 = NULL,
              reps = 1000, conf.level = 0.95,
              ci.method = c("percentile", "basic", "normal"),
              data = NULL)
}
\arguments{
  \item{x}{A vector of categorical responses.}
  \item{group}{A categorical grouping vector of the same length as \code{x}.}
  \item{success}{A single non-missing value identifying the success category. If \code{NULL} (the default), success is defined as 1 for numeric 0/1 data and \code{TRUE} for logical data. For other data, success must be specified explicitly. Other observations count as failures.}
  \item{group1}{Label identifying the first group. Both group labels must be specified together or left as \code{NULL}.}
  \item{group2}{Label identifying the second group. If both labels are \code{NULL}, group order is determined by the retained factor levels.}
  \item{reps}{The number of bootstrap repetitions, an integer of at least 2 and no greater than the maximum R integer. Defaults to 1000.}
  \item{conf.level}{A single finite confidence level strictly between 0 and 1. Defaults to 0.95.}
  \item{ci.method}{A character vector containing one or more of "percentile", "basic", and "normal". By default, all three methods are used.}
  \item{data}{Optional data frame. Unquoted column names are resolved in this data frame; without it, supply vectors or expressions in the calling environment.}
}
\details{
Incomplete observation-group pairs are removed. Exactly two observed groups with at least two complete observations each and at most two observed response categories are required. The success label must be compatible with the retained data; an unobserved binary numeric or logical category, or a declared factor level, is permitted. All other observations count as failures.

Let \eqn{n_j} and \eqn{s_j} denote the sample size and number of successes in group \eqn{j=1,2}. The observed sample proportions and difference are
\deqn{\hat{p}_j=s_j/n_j}{p_hat_j = s_j/n_j}
\deqn{D=\hat{p}_1-\hat{p}_2}{D = p_hat1 - p_hat2}
Differences are always group 1 minus group 2.

For each bootstrap repetition, independent binomial counts are generated:
\deqn{S_{jb}^*\sim\mathrm{Binomial}(n_j,\hat{p}_j),\quad j=1,2;\quad b=1,\ldots,B}{S_jb* ~ Binomial(n_j, p_hat_j), j = 1, 2; b = 1, ..., B}
The bootstrap proportions and difference are
\deqn{\hat{p}_{jb}^*=S_{jb}^*/n_j}{p_jb* = S_jb*/n_j}
\deqn{D_b^*=\hat{p}_{1b}^*-\hat{p}_{2b}^*}{D_b* = p_1b* - p_2b*}
where \eqn{B} is the number of bootstrap repetitions specified by \code{reps}. This is equivalent to independently resampling binary responses with replacement within each group.

Let \eqn{\alpha=1-\mathrm{conf.level}}{alpha = 1 - conf.level}, and let \eqn{q_\gamma^*}{q_gamma*} denote the empirical quantile of the bootstrap differences at probability \eqn{\gamma}{gamma}. The percentile confidence interval is
\deqn{[q_{\alpha/2}^*,q_{1-\alpha/2}^*]}{[q_(alpha/2)*, q_(1-alpha/2)*]}
The basic confidence interval reflects these quantiles about the observed difference:
\deqn{[2D-q_{1-\alpha/2}^*,2D-q_{\alpha/2}^*]}{[2*D - q_(1-alpha/2)*, 2*D - q_(alpha/2)*]}

The bootstrap standard error is the sample standard deviation of the bootstrap differences:
\deqn{\widehat{SE}_{\mathrm{boot}}=\sqrt{\frac{1}{B-1}\sum_{b=1}^{B}(D_b^*-\bar{D}^*)^2}}{SE_boot = sd(bootstrap differences)}
where \eqn{\bar{D}^*}{D_bar*} is their mean. The normal confidence interval is
\deqn{[D-z_{1-\alpha/2}\widehat{SE}_{\mathrm{boot}},D+z_{1-\alpha/2}\widehat{SE}_{\mathrm{boot}}]}{[D - z*SE_boot, D + z*SE_boot]}
where \eqn{z_{1-\alpha/2}}{z} is the corresponding standard normal quantile.

All intervals are two-sided. Endpoints are clipped to [-1, 1]; clipping does not guarantee the requested coverage probability. The procedure assumes independent observations within groups, independence between groups, and a study design that supports the intended inference. It is not appropriate for paired observations. Bootstrap intervals are approximate and may be unreliable for small samples or when either observed proportion is close to 0 or 1. When each group consists entirely of successes or entirely of failures, the bootstrap distribution is degenerate and intervals have zero width. Such intervals do not imply certainty about the population difference.

Increasing \code{reps} reduces Monte Carlo variability. \code{set.seed()} can be used for reproducibility.
}
\value{
A list of class \code{"bootstrap_ci_result"} is returned visibly. Its print method displays a summary in the console. The list contains the following components:
  \item{estimate}{observed difference in sample proportions (group 1 minus group 2).}
  \item{ci}{data frame with Method, Lower and Upper columns.}
  \item{conf.level}{requested confidence level.}
  \item{ci.method}{selected interval methods.}
  \item{ci_bootstrap}{vector of bootstrap differences in sample proportions.}
  \item{reps}{number of bootstrap repetitions.}
  \item{parameter}{character description of the estimated population parameter.}
  \item{success}{success category.}
  \item{group1}{label of group 1.}
  \item{group2}{label of group 2.}
  \item{n1}{sample size in group 1.}
  \item{successes1}{number of observed successes in group 1.}
  \item{failures1}{number of observed failures in group 1.}
  \item{p_hat1}{observed sample proportion in group 1.}
  \item{n2}{sample size in group 2.}
  \item{successes2}{number of observed successes in group 2.}
  \item{failures2}{number of observed failures in group 2.}
  \item{p_hat2}{observed sample proportion in group 2.}
}
\references{
Lock, R. H., Lock, P. F., Lock Morgan, K., Lock, E. F., and Lock, D. F. (2020). \emph{Statistics: Unlocking the Power of Data}, 3rd edition. Wiley.
}
\seealso{
  \code{\link{sim.two.prop}},
  \code{\link{boot.one.prop}},
  \code{\link[stats]{prop.test}}.
}
\examples{
set.seed(123)

# Numeric binary responses
x <- c(1, 1, 0, 1, 1, 0, 0, 1, 0, 0)
group <- rep(c("A", "B"), each = 5)
boot.two.prop(x, group)

# Categorical responses
response <- c("Yes", "Yes", "No", "Yes", "Yes",
              "No", "No", "Yes", "No", "No")
boot.two.prop(response, group, success = "Yes",
              group1 = "A", group2 = "B")

# Data-frame interface
study <- data.frame(response = response, treatment = group)
result <- boot.two.prop(response, treatment, success = "Yes", data = study)
result$ci

# Select a confidence level and interval method
boot.two.prop(x, group, conf.level = 0.90, ci.method = "percentile")
}
