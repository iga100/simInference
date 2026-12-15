\name{boot.two.mean}
\alias{boot.two.mean}
\title{
Bootstrap Confidence Intervals for a Difference in Population Means
}
\description{
Computes bootstrap confidence intervals for a difference in population means using the percentile, basic, and normal methods.
}
\usage{
boot.two.mean(x, group, group1 = NULL, group2 = NULL, reps = 1000,
              conf.level = 0.95,
              ci.method = c("percentile", "basic", "normal"),
              data = NULL)
}
\arguments{
  \item{x}{A numeric vector of observed responses.}
  \item{group}{A categorical grouping vector of the same length as \code{x}.}
  \item{group1}{Label identifying the first group. Both group labels must be specified together or left as \code{NULL}.}
  \item{group2}{Label identifying the second group. If both labels are \code{NULL}, group order is determined by the retained factor levels.}
  \item{reps}{The number of bootstrap repetitions, an integer of at least 2 and no greater than the maximum R integer. Defaults to 1000.}
  \item{conf.level}{A single finite confidence level strictly between 0 and 1. Defaults to 0.95.}
  \item{ci.method}{A character vector containing one or more of "percentile", "basic", and "normal". By default, all three methods are used.}
  \item{data}{Optional data frame. Unquoted column names are resolved in this data frame; without it, supply vectors or expressions in the calling environment.}
}
\details{
Incomplete observation-group pairs are removed. Exactly two observed groups with at least two complete observations each are required. Remaining numeric observations must be finite.

Let \eqn{n_j} denote the sample size and \eqn{x_{ij}} denote observation \eqn{i} in group \eqn{j=1,2}. The observed sample means and difference are
\deqn{\bar{x}_j=\frac{1}{n_j}\sum_{i=1}^{n_j}x_{ij},\quad j=1,2}{x_bar_j = sum(x_ij)/n_j, j = 1, 2}
\deqn{D=\bar{x}_1-\bar{x}_2}{D = x_bar1 - x_bar2}
Differences are always group 1 minus group 2.

For each bootstrap repetition, observations are independently resampled with replacement within each group at their original sample sizes. Let \eqn{x_{ijb}^*}{x_ijb*} denote observation \eqn{i} in group \eqn{j} for bootstrap repetition \eqn{b}. The bootstrap sample means and difference are
\deqn{\bar{x}_{jb}^*=\frac{1}{n_j}\sum_{i=1}^{n_j}x_{ijb}^*,\quad j=1,2}{x_bar_jb* = sum(x_ijb*)/n_j, j = 1, 2}
\deqn{D_b^*=\bar{x}_{1b}^*-\bar{x}_{2b}^*,\quad b=1,\ldots,B}{D_b* = x_bar_1b* - x_bar_2b*, b = 1, ..., B}
The bootstrap distribution consists of \eqn{B} differences in sample means, where \eqn{B} is the number of bootstrap repetitions specified by \code{reps}.

Let \eqn{\alpha=1-\mathrm{conf.level}}{alpha = 1 - conf.level}, and let \eqn{q_\gamma^*}{q_gamma*} denote the empirical quantile of the bootstrap differences at probability \eqn{\gamma}{gamma}. The percentile confidence interval is
\deqn{[q_{\alpha/2}^*,q_{1-\alpha/2}^*]}{[q_(alpha/2)*, q_(1-alpha/2)*]}
The basic confidence interval reflects these quantiles about the observed difference:
\deqn{[2D-q_{1-\alpha/2}^*,2D-q_{\alpha/2}^*]}{[2*D - q_(1-alpha/2)*, 2*D - q_(alpha/2)*]}

The bootstrap standard error is the sample standard deviation of the bootstrap differences:
\deqn{\widehat{SE}_{\mathrm{boot}}=\sqrt{\frac{1}{B-1}\sum_{b=1}^{B}(D_b^*-\bar{D}^*)^2}}{SE_boot = sd(bootstrap differences)}
where \eqn{\bar{D}^*=\frac{1}{B}\sum_{b=1}^{B}D_b^*}{D_bar* = mean(bootstrap differences)} is their mean. The normal confidence interval is
\deqn{[D-z_{1-\alpha/2}\widehat{SE}_{\mathrm{boot}},D+z_{1-\alpha/2}\widehat{SE}_{\mathrm{boot}}]}{[D - z*SE_boot, D + z*SE_boot]}
where \eqn{z_{1-\alpha/2}}{z} is the corresponding standard normal quantile.

All intervals are two-sided. The procedure assumes independent observations from a common population within each group, independence between groups, finite population variances, and a study design that supports the intended inference. Equal population variances are not required. The procedure is not appropriate for paired observations. Bootstrap confidence intervals are approximate and may be unreliable for small samples, highly skewed distributions, or samples containing extreme observations. When all observations within each group are identical, the bootstrap distribution is degenerate and intervals have zero width. Such intervals do not imply certainty about the difference in population means.

Increasing \code{reps} reduces Monte Carlo variability. \code{set.seed()} can be used for reproducibility.
}
\value{
A list of class \code{"bootstrap_ci_result"} is returned visibly. Its print method displays a summary in the console. The list contains the following components:
  \item{estimate}{observed difference in sample means (group 1 minus group 2).}
  \item{ci}{data frame with Method, Lower and Upper columns.}
  \item{conf.level}{requested confidence level.}
  \item{ci.method}{selected interval methods.}
  \item{ci_bootstrap}{vector of bootstrap differences in sample means.}
  \item{reps}{number of bootstrap repetitions.}
  \item{parameter}{character description of the estimated population parameter.}
  \item{group1}{label of group 1.}
  \item{group2}{label of group 2.}
  \item{n1}{sample size in group 1.}
  \item{mean1}{observed sample mean in group 1.}
  \item{sd1}{sample standard deviation in group 1.}
  \item{n2}{sample size in group 2.}
  \item{mean2}{observed sample mean in group 2.}
  \item{sd2}{sample standard deviation in group 2.}
}
\references{
Lock, R. H., Lock, P. F., Lock Morgan, K., Lock, E. F., and Lock, D. F. (2020). \emph{Statistics: Unlocking the Power of Data}, 3rd edition. Wiley.
}
\seealso{
  \code{\link{sim.two.mean}},
  \code{\link{boot.one.mean}},
  \code{\link[stats]{t.test}}.
}
\examples{
set.seed(123)

# Numeric observations
x <- c(12, 15, 14, 16, 18, 20, 17, 19)
group <- rep(c("A", "B"), each = 4)
boot.two.mean(x, group)

# Specify group order
boot.two.mean(x, group, group1 = "A", group2 = "B")

# Data-frame interface
study <- data.frame(response = x, treatment = group)
result <- boot.two.mean(response, treatment, data = study)
result$ci

# Select a confidence level and interval method
boot.two.mean(x, group, conf.level = 0.90, ci.method = "percentile")
}
