\name{sim.two.mean}
\alias{sim.two.mean}
\alias{randomization_two_mean_test}
\title{
Simulation-Based Hypothesis Test for Difference In Population Means
}
\description{
Tests a hypothesis about the difference in population means using simulation.
}
\usage{
sim.two.mean(x, group, group1 = NULL, group2 = NULL,
             alternative = "two.sided", reps = 1000,
             plot = FALSE, ci = FALSE, conf.level = 0.95,
             ci.method = c("percentile", "basic", "normal"),
             data = NULL)
}
\arguments{
  \item{x}{Numeric vector of finite observations.}
  \item{group}{Categorical grouping vector of the same length as x.}
  \item{group1}{Label of group 1. Specify both labels or neither; by default the retained factor level order is used.}
  \item{group2}{Label of group 2. Specify both labels or neither; by default the retained factor level order is used.}
  \item{alternative}{One of "two.sided" (default), "less", or "greater"; specifies the direction of the alternative hypothesis.}
  \item{reps}{Integer number of repetitions, at least 2 and no greater than the maximum R integer. Default is 1000.}
  \item{plot}{Single logical value. If TRUE, displays a histogram highlighting extreme simulated statistics. Default is FALSE.}
  \item{ci}{Single logical value. If TRUE, also computes bootstrap confidence intervals from the observed data. Default is FALSE.}
  \item{conf.level}{Single finite confidence level strictly between 0 and 1. Default is 0.95.}
  \item{ci.method}{Character vector containing one or more of "percentile", "basic", and "normal". By default all three are calculated.}
  \item{data}{Optional data frame. Unquoted column names are resolved in this data frame; without it, supply vectors or expressions in the calling environment.}
}
\details{
The legacy name \code{randomization_two_mean_test()} is retained as an alias with identical arguments and behavior.

Incomplete pairs are removed. Exactly two groups with at least two complete observations each are required, and infinite numeric responses are not allowed. The observed statistic is the difference in sample means, \eqn{\bar x_1-\bar x_2}{x_bar1 - x_bar2}, calculated in the order specified by the group arguments.

The null hypothesis is that the two population means are equal. The responses are pooled and permuted without replacement while preserving the original group sizes. The difference in sample means is calculated for each permutation. Valid permutation inference requires exchangeability under the null; equality of means alone does not guarantee this condition.

Let \eqn{D}{D} denote the observed difference in sample means and \eqn{D^{*}}{D*} denote a simulated difference in sample means. For \code{alternative = "less"}, simulated statistics less than or equal to the observed statistic are considered extreme, i.e., \eqn{D^{*}\leq D}{D* <= D}. For \code{alternative = "greater"}, simulated statistics greater than or equal to the observed statistic are considered extreme, i.e., \eqn{D^{*}\geq D}{D* >= D}. For \code{alternative = "two.sided"}, simulated statistics whose absolute deviations from zero are greater than or equal to that of the observed statistic are considered extreme, i.e., \eqn{\left|D^{*}\right|\geq\left|D\right|}{abs(D*) >= abs(D)}. For a two-sided test, simulated statistics at least as far from zero as the observed statistic are extreme.

The simulation-based p-value is calculated as
\deqn{\textrm{p-value}=\frac{K+1}{B+1}}{p-value = (K + 1)/(B + 1)}
where \eqn{K} is the number of extreme simulated statistics (\code{extreme_count}) and \eqn{B} is the total number of simulations specified by \code{reps}. The adjustment prevents a reported p-value of zero. Ties are included using a small numerical tolerance. Increasing \code{reps} reduces Monte Carlo variability; \code{set.seed()} can be used for reproducibility.

If \code{ci = TRUE}, confidence intervals are computed from a separate bootstrap distribution based on the original observations rather than the null distribution, using \eqn{B} bootstrap repetitions as specified by \code{reps}. Observations are resampled independently within each group, with replacement and at the original group sizes. The difference between the resulting means is calculated for each repetition. The percentile method uses the lower and upper quantiles of the bootstrap distribution at probabilities \eqn{\alpha/2}{alpha/2} and \eqn{1-\alpha/2}{1 - alpha/2}, where alpha is one minus the confidence level. The basic method reflects these quantiles about the observed estimate, and the normal method uses the bootstrap standard error and the corresponding standard normal quantile. All intervals are two-sided. Bootstrap intervals are approximate and may be unreliable for small or degenerate samples. Confidence interval arguments are validated even when \code{ci = FALSE}.

The procedure assumes independent observations and a study design that supports the intended inference.
}
\value{
An invisible list containing the following components: A summary is printed to the console.
  \item{group1}{first group label.}
  \item{group2}{second group label.}
  \item{n1}{sample size in group 1.}
  \item{n2}{sample size in group 2.}
  \item{mean1}{sample mean in group 1.}
  \item{mean2}{sample mean in group 2.}
  \item{sd1}{sample standard deviation in group 1.}
  \item{sd2}{sample standard deviation in group 2.}
  \item{observed_difference}{observed group 1 minus group 2 estimate.}
  \item{difference}{alias for observed_difference.}
  \item{lower_cutoff}{lower extreme-tail boundary, or NA when unused.}
  \item{upper_cutoff}{upper extreme-tail boundary, or NA when unused.}
  \item{alternative}{alternative hypothesis used.}
  \item{p_value}{simulation-based p-value.}
  \item{extreme_count}{number of extreme simulated statistics.}
  \item{reps}{number of repetitions.}
  \item{ci}{data frame with Method, Lower and Upper columns, or NULL if ci is FALSE.}
  \item{conf.level}{requested confidence level, or NULL if ci is FALSE.}
  \item{ci.method}{requested interval methods, or NULL if ci is FALSE.}
  \item{ci_bootstrap}{bootstrap statistics from the observed data, or NULL if ci is FALSE.}
  \item{difference_random}{simulated differences under the null.}
  \item{randomization_distribution}{alias for the vector of simulated null statistics.}
}
\references{
Lock, R. H., Lock, P. F., Lock Morgan, K., Lock, E. F., and Lock, D. F. (2020). \emph{Statistics: Unlocking the Power of Data}, 3rd edition. Wiley. An instructional reference for simulation-based inference.
}
\seealso{
\code{\link{boot.two.mean}}, \code{\link{sim.anova}}.
}
\examples{
set.seed(123)
# Example 1: Ordinary vectors
x <- c(12, 15, 14, 16, 18, 20, 17, 19)
group <- rep(c("A", "B"), each = 4)
sim.two.mean(x, group, group1 = "A", group2 = "B")

# Example 2: Data-frame interface
study <- data.frame(response = x, treatment = group)
result <- sim.two.mean(response, treatment, group1 = "A", group2 = "B",
    data = study, ci = TRUE)
result$p_value

# Example 3: Plot the null distribution
sim.two.mean(x, group, group1 = "A", group2 = "B", plot = TRUE)
}
