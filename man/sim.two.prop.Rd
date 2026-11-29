\name{sim.two.prop}
\alias{sim.two.prop}
\alias{randomization_two_prop_test}
\title{
Simulation-Based Hypothesis Test for Difference In Population Proportions
}
\description{
Tests a hypothesis about the difference in population proportions using simulation.
}
\usage{
sim.two.prop(x, group, success = 1, group1 = NULL,
             group2 = NULL, alternative = "two.sided",
             reps = 1000, plot = FALSE, ci = FALSE,
             conf.level = 0.95,
             ci.method = c("percentile", "basic", "normal"),
             data = NULL)
}
\arguments{
  \item{x}{Atomic vector of categorical responses.}
  \item{group}{Categorical grouping vector of the same length as x.}
  \item{success}{Single non-missing value identifying success; other values count as failures. Default is 1.}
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
The legacy name \code{randomization_two_prop_test()} is retained as an alias with identical arguments and behavior.

Incomplete pairs are removed. Exactly two groups with at least two complete observations each are required. The response must contain exactly two categories, including the specified success category. The observed statistic is the difference in sample proportions, \eqn{\hat p_1-\hat p_2}{p_hat1 - p_hat2}, calculated in the order specified by the group arguments.

The null hypothesis is that the two population proportions are equal. The binary responses are pooled and permuted without replacement while preserving the original group sizes. The difference in sample proportions is calculated for each permutation.

Let \eqn{D}{D} denote the observed difference in sample proportions and \eqn{D^{*}}{D*} denote a simulated difference in sample proportions. For \code{alternative = "less"}, simulated statistics less than or equal to the observed statistic are considered extreme, i.e., \eqn{D^{*}\leq D}{D* <= D}. For \code{alternative = "greater"}, simulated statistics greater than or equal to the observed statistic are considered extreme, i.e., \eqn{D^{*}\geq D}{D* >= D}. For \code{alternative = "two.sided"}, simulated statistics whose absolute deviations from zero are greater than or equal to that of the observed statistic are considered extreme, i.e., \eqn{\left|D^{*}\right|\geq\left|D\right|}{abs(D*) >= abs(D)}. For a two-sided test, simulated statistics at least as far from zero as the observed statistic are extreme.

The simulation-based p-value is calculated as
\deqn{\textrm{p-value}=\frac{K+1}{B+1}}{p-value = (K + 1)/(B + 1)}
where \eqn{K} is the number of extreme simulated statistics (\code{extreme_count}) and \eqn{B} is the total number of simulations specified by \code{reps}. The adjustment prevents a reported p-value of zero. Ties are included using a small numerical tolerance. Increasing \code{reps} reduces Monte Carlo variability; \code{set.seed()} can be used for reproducibility.

If \code{ci = TRUE}, confidence intervals are computed from a separate bootstrap distribution based on the original observations rather than the null distribution, using \eqn{B} bootstrap repetitions as specified by \code{reps}. Independent binomial counts are generated using each group's observed proportion and sample size. The difference between the resulting proportions is calculated for each repetition. The percentile method uses the lower and upper quantiles of the bootstrap distribution at probabilities \eqn{\alpha/2}{alpha/2} and \eqn{1-\alpha/2}{1 - alpha/2}, where alpha is one minus the confidence level. The basic method reflects these quantiles about the observed estimate, and the normal method uses the bootstrap standard error and the corresponding standard normal quantile. All intervals are two-sided. Bootstrap intervals are approximate and may be unreliable for small or degenerate samples. Interval endpoints are not clipped. Confidence interval arguments are validated even when \code{ci = FALSE}.

The procedure assumes independent observations and a study design that supports the intended inference.
}
\value{
An invisible list containing the following components: A summary is printed to the console.
  \item{success}{success label, converted to character.}
  \item{group1}{first group label.}
  \item{group2}{second group label.}
  \item{n1}{sample size in group 1.}
  \item{successes1}{success count in group 1.}
  \item{failures1}{failure count in group 1.}
  \item{p_hat1}{sample proportion in group 1.}
  \item{n2}{sample size in group 2.}
  \item{successes2}{success count in group 2.}
  \item{failures2}{failure count in group 2.}
  \item{p_hat2}{sample proportion in group 2.}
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
\code{\link{boot.two.prop}}, \code{\link{sim.anova}}.
}
\examples{
set.seed(123)
# Example 1: Ordinary vectors
x <- c("Yes", "No", "Yes", "Yes", "No", "Yes", "No", "No")
group <- rep(c("A", "B"), each = 4)
sim.two.prop(x, group, success = "Yes", group1 = "A", group2 = "B")

# Example 2: Data-frame interface
study <- data.frame(response = x, treatment = group)
result <- sim.two.prop(response, treatment, success = "Yes", group1 = "A", group2 = "B",
    data = study, ci = TRUE)
result$p_value

# Example 3: Plot the null distribution
sim.two.prop(x, group, success = "Yes", group1 = "A", group2 = "B", plot = TRUE)
}
