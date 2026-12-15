\name{sim.two.prop}
\alias{sim.two.prop}
\title{
Simulation-Based Test for a Difference in Population Proportions
}
\description{
Performs a simulation-based hypothesis test for a difference in population proportions. Bootstrap confidence intervals can optionally be computed.
}
\usage{
sim.two.prop(x, group, success = NULL, group1 = NULL,
             group2 = NULL, alternative = "two.sided",
             reps = 1000, plot = FALSE, ci = FALSE,
             conf.level = 0.95,
             ci.method = c("percentile", "basic", "normal"),
             data = NULL)
}
\arguments{
  \item{x}{A vector of categorical responses.}
  \item{group}{A categorical grouping vector of the same length as \code{x}.}
  \item{success}{A single non-missing value identifying the success category. If \code{NULL} (the default), success is defined as 1 for numeric 0/1 data and \code{TRUE} for logical data. For other data, success must be specified explicitly. Other observations count as failures.}
  \item{group1}{Label of the first group. Specify both group labels or neither; by default, the retained factor level order is used.}
  \item{group2}{Label of the second group. Specify both group labels or neither; by default, the retained factor level order is used.}
  \item{alternative}{A character string specifying the alternative hypothesis: "two.sided" (default), "less", or "greater".}
  \item{reps}{The number of simulation repetitions, an integer of at least 2 and no greater than the maximum R integer. Defaults to 1000.}
  \item{plot}{Logical. If \code{TRUE}, displays the simulated null distribution with extreme outcomes highlighted.}
  \item{ci}{Logical. If \code{TRUE}, computes bootstrap confidence intervals from the observed data.}
  \item{conf.level}{Confidence level, strictly between 0 and 1.}
  \item{ci.method}{Character vector containing one or more of "percentile", "basic", and "normal". By default all three are calculated.}
  \item{data}{Optional data frame. Unquoted column names are resolved in this data frame; without it, supply vectors or expressions in the calling environment.}
}
\details{

Incomplete pairs are removed. Exactly two groups with at least two complete observations each are required. At most two response categories are allowed, including samples consisting entirely of successes or failures, provided the success category can be identified. The sample proportions are \eqn{\hat p_1=s_1/n_1}{p_hat1 = s1/n1} and \eqn{\hat p_2=s_2/n_2}{p_hat2 = s2/n2}, where the numerators are success counts and the denominators are group sample sizes. The observed statistic is \eqn{D=\hat p_1-\hat p_2}{D = p_hat1 - p_hat2}, calculated in the order specified by the group arguments.

The null hypothesis is that the two population proportions are equal, \eqn{p_1-p_2=0}{p1 - p2 = 0}. The binary responses are pooled and permuted without replacement while preserving the original group sizes. The difference in sample proportions is calculated for each permutation.

Let \eqn{D}{D} denote the observed difference in sample proportions and \eqn{D^{*}}{D*} denote a simulated difference in sample proportions. For \code{alternative = "less"}, simulated differences satisfying \eqn{D^{*}\leq D}{D* <= D} are considered extreme. For \code{alternative = "greater"}, simulated differences satisfying \eqn{D^{*}\geq D}{D* >= D} are considered extreme. For \code{alternative = "two.sided"}, simulated differences satisfying \eqn{\left|D^{*}\right|\geq\left|D\right|}{abs(D*) >= abs(D)} are considered extreme.

The simulation-based p-value is calculated as
\deqn{\textrm{p-value}=\frac{K+1}{B+1}}{p-value = (K + 1)/(B + 1)}
where \eqn{K} is the number of extreme simulated statistics (\code{extreme_count}) and \eqn{B} is the total number of simulations specified by \code{reps}. The adjustment prevents a reported p-value of zero. Ties are included using a small numerical tolerance. Increasing \code{reps} reduces Monte Carlo variability; \code{set.seed()} can be used for reproducibility.

If \code{ci = TRUE}, confidence intervals are computed from a separate bootstrap distribution based on the original observations rather than the null distribution, using \eqn{B} bootstrap repetitions as specified by \code{reps}. Independent binomial counts are generated using each group's observed proportion and sample size. The difference between the resulting proportions is calculated for each repetition. The percentile method uses the lower and upper quantiles of the bootstrap distribution at probabilities \eqn{\alpha/2}{alpha/2} and \eqn{1-\alpha/2}{1 - alpha/2}, where \eqn{\alpha=1-\textrm{conf.level}}{alpha = 1 - conf.level} and \code{conf.level} specifies the confidence level. The basic method reflects these quantiles about the observed estimate, and the normal method uses the bootstrap standard error and the corresponding standard normal quantile. All intervals are two-sided. Bootstrap intervals are approximate and may be unreliable for small or degenerate samples. Interval endpoints are restricted to [-1, 1]. Clipping does not guarantee nominal coverage. If both groups have constant binary responses, the bootstrap distribution is degenerate and the intervals do not adequately reflect sampling uncertainty. Confidence interval arguments are validated even when \code{ci = FALSE}.

The procedure assumes independent observations, exchangeability of binary responses between groups under the null hypothesis, and a study design that supports the intended inference. It is intended for independent groups, not paired observations.
}
\value{
A summary is printed to the console, and a list containing the following components is returned invisibly.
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
  \item{observed_difference}{observed difference in sample proportions (group 1 minus group 2).}
  \item{lower_cutoff}{lower extreme-tail boundary, or NA when unused.}
  \item{upper_cutoff}{upper extreme-tail boundary, or NA when unused.}
  \item{alternative}{alternative hypothesis used.}
  \item{p_value}{simulation-based p-value.}
  \item{extreme_count}{number of extreme simulated statistics.}
  \item{reps}{number of repetitions.}
  \item{ci}{data frame with Method, Lower and Upper columns, or NULL if ci is FALSE.}
  \item{conf.level}{requested confidence level, or NULL if ci is FALSE.}
  \item{ci.method}{requested interval methods, or NULL if ci is FALSE.}
  \item{ci_bootstrap}{vector of bootstrap differences in sample proportions, or \code{NULL} if \code{ci = FALSE}.}
  \item{simulated_statistics}{vector of simulated differences in sample proportions under the null hypothesis.}
}
\references{
Lock, R. H., Lock, P. F., Lock Morgan, K., Lock, E. F., and Lock, D. F. (2020). \emph{Statistics: Unlocking the Power of Data}, 3rd edition. Wiley.
}
\seealso{
  \code{\link{boot.two.prop}},
  \code{\link{sim.one.prop}},
  \code{\link[stats]{prop.test}},
  \code{\link[stats]{fisher.test}}.
}
\examples{
set.seed(123)

# Numeric responses
x <- c(1, 1, 0, 1, 1, 0, 0, 1, 0, 0)
group <- rep(c("A", "B"), each = 5)
sim.two.prop(x, group)

# Categorical responses
x <- c("Yes", "Yes", "No", "Yes", "Yes",
       "No", "No", "Yes", "No", "No")
sim.two.prop(x, group, success = "Yes",
             group1 = "A", group2 = "B")

# Data-frame interface and bootstrap confidence intervals
study <- data.frame(response = x, treatment = group)
result <- sim.two.prop(response, treatment, success = "Yes",
                       group1 = "A", group2 = "B",
                       data = study, ci = TRUE)
result$p_value

# Plot the null distribution
sim.two.prop(x, group, success = "Yes",
             group1 = "A", group2 = "B", plot = TRUE)
}
