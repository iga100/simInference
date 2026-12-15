\name{sim.two.mean}
\alias{sim.two.mean}
\title{
Simulation-Based Test for a Difference in Population Means
}
\description{
Performs a simulation-based hypothesis test for a difference in population means. Bootstrap confidence intervals can optionally be computed.
}
\usage{
sim.two.mean(x, group, group1 = NULL, group2 = NULL,
             alternative = "two.sided", reps = 1000,
             plot = FALSE, ci = FALSE, conf.level = 0.95,
             ci.method = c("percentile", "basic", "normal"),
             data = NULL)
}
\arguments{
  \item{x}{A numeric vector of observations.}
  \item{group}{A categorical grouping vector of the same length as \code{x}.}
  \item{group1}{Label of the first group. Specify both group labels or neither; by default the retained factor level order is used.}
  \item{group2}{Label of the second group. Specify both group labels or neither; by default the retained factor level order is used.}
  \item{alternative}{A character string specifying the alternative hypothesis: "two.sided" (default), "less", or "greater".}
  \item{reps}{The number of simulation repetitions, an integer of at least 2 and no greater than the maximum R integer. Defaults to 1000.}
  \item{plot}{Logical. If \code{TRUE}, displays the simulated null distribution with extreme outcomes highlighted.}
  \item{ci}{Logical. If \code{TRUE}, computes bootstrap confidence intervals from the observed data.}
  \item{conf.level}{Confidence level, strictly between 0 and 1.}
  \item{ci.method}{Character vector containing one or more of "percentile", "basic", and "normal". By default all three are calculated.}
  \item{data}{Optional data frame. Unquoted column names are resolved in this data frame; without it, supply vectors or expressions in the calling environment.}
}
\details{

Incomplete pairs are removed. Exactly two groups with at least two complete observations each are required, and infinite numeric responses are not allowed. The sample means are \eqn{\bar{x}_1=\frac{1}{n_1}\sum_{i=1}^{n_1}x_{1i}}{x_bar1 = sum(x1)/n1} and \eqn{\bar{x}_2=\frac{1}{n_2}\sum_{i=1}^{n_2}x_{2i}}{x_bar2 = sum(x2)/n2}. The observed statistic is the difference in sample means, \eqn{D=\bar{x}_1-\bar{x}_2}{D = x_bar1 - x_bar2}, calculated in the order specified by the group arguments.

The null hypothesis is that the two population means are equal, \eqn{\mu_1-\mu_2=0}{mu1 - mu2 = 0}. The responses are pooled and permuted without replacement while preserving the original group sizes. The difference in sample means is calculated for each permutation. Valid permutation inference requires exchangeability under the null; equality of means alone does not guarantee this condition.

Let \eqn{D}{D} denote the observed difference in sample means and \eqn{D^{*}}{D*} denote a simulated difference in sample means. For \code{alternative = "less"}, simulated differences satisfying \eqn{D^{*}\leq D}{D* <= D} are considered extreme. For \code{alternative = "greater"}, simulated differences satisfying \eqn{D^{*}\geq D}{D* >= D} are considered extreme. For \code{alternative = "two.sided"}, simulated differences satisfying \eqn{\left|D^{*}\right|\geq\left|D\right|}{abs(D*) >= abs(D)} are considered extreme.

The simulation-based p-value is calculated as
\deqn{\textrm{p-value}=\frac{K+1}{B+1}}{p-value = (K + 1)/(B + 1)}
where \eqn{K} is the number of extreme simulated statistics (\code{extreme_count}) and \eqn{B} is the total number of simulations specified by \code{reps}. The adjustment prevents a reported p-value of zero. Ties are included using a small numerical tolerance. Increasing \code{reps} reduces Monte Carlo variability; \code{set.seed()} can be used for reproducibility.

If \code{ci = TRUE}, confidence intervals are computed from a separate bootstrap distribution based on the original observations rather than the null distribution, using \eqn{B} bootstrap repetitions as specified by \code{reps}. Observations are resampled independently within each group, with replacement and at the original group sizes. The difference between the resulting means is calculated for each repetition. The percentile method uses the lower and upper quantiles of the bootstrap distribution at probabilities \eqn{\alpha/2}{alpha/2} and \eqn{1-\alpha/2}{1 - alpha/2}, where \eqn{\alpha=1-\textrm{conf.level}}{alpha = 1 - conf.level} and \code{conf.level} specifies the confidence level. The basic method reflects these quantiles about the observed estimate, and the normal method uses the bootstrap standard error and the corresponding standard normal quantile. All intervals are two-sided. Bootstrap intervals are approximate and may be unreliable for small or degenerate samples. Confidence interval arguments are validated even when \code{ci = FALSE}.

If both groups contain constant observations, the bootstrap distribution for confidence interval estimation is degenerate and the intervals may not adequately reflect sampling uncertainty. A warning is issued when these intervals are requested. If all pooled observations are identical, a warning is also issued because the permutation distribution is degenerate.

The procedure assumes independent observations and exchangeability of responses between groups under the null hypothesis. Bootstrap confidence intervals assume independent observations within each group from populations with finite variances and positive variance for the difference in sample means. Both procedures require a study design that supports the intended inference. Bootstrap intervals may be unreliable for small samples, highly skewed distributions, or distributions with extreme observations. The procedure is intended for independent groups, not paired observations.
}
\value{
A summary is printed to the console, and a list containing the following components is returned invisibly.
  \item{group1}{first group label.}
  \item{group2}{second group label.}
  \item{n1}{sample size in group 1.}
  \item{n2}{sample size in group 2.}
  \item{mean1}{sample mean in group 1.}
  \item{mean2}{sample mean in group 2.}
  \item{sd1}{sample standard deviation in group 1.}
  \item{sd2}{sample standard deviation in group 2.}
  \item{observed_difference}{observed difference in sample means (group 1 minus group 2).}
  \item{lower_cutoff}{lower extreme-tail boundary, or NA when unused.}
  \item{upper_cutoff}{upper extreme-tail boundary, or NA when unused.}
  \item{alternative}{alternative hypothesis used.}
  \item{p_value}{simulation-based p-value.}
  \item{extreme_count}{number of extreme simulated statistics.}
  \item{reps}{number of repetitions.}
  \item{ci}{data frame with Method, Lower and Upper columns, or NULL if ci is FALSE.}
  \item{conf.level}{requested confidence level, or NULL if ci is FALSE.}
  \item{ci.method}{requested interval methods, or NULL if ci is FALSE.}
  \item{ci_bootstrap}{vector of bootstrap differences in sample means, or \code{NULL} if \code{ci = FALSE}.}
  \item{simulated_statistics}{vector of simulated differences in sample means under the null hypothesis.}
}
\references{
Lock, R. H., Lock, P. F., Lock Morgan, K., Lock, E. F., and Lock, D. F. (2020). \emph{Statistics: Unlocking the Power of Data}, 3rd edition. Wiley.
}
\seealso{
  \code{\link{boot.two.mean}},
  \code{\link{sim.one.mean}},
  \code{\link{sim.anova}},
  \code{\link[stats]{t.test}}.
}
\examples{
set.seed(123)

# Numeric observations
x <- c(12, 15, 14, 16, 18, 20, 17, 19)
group <- rep(c("A", "B"), each = 4)
sim.two.mean(x, group, group1 = "A", group2 = "B")

# Data-frame interface and bootstrap confidence intervals
study <- data.frame(response = x, treatment = group)

result <- sim.two.mean(response, treatment,
                       group1 = "A", group2 = "B",
                       data = study, ci = TRUE)

result$p_value

# Plot the null distribution
sim.two.mean(x, group, group1 = "A", group2 = "B", plot = TRUE)
}
