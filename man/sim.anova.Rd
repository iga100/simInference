\name{sim.anova}
\alias{sim.anova}
\title{
Simulation-Based One-Way Analysis of Variance
}
\description{
Compares independent groups using a permutation distribution of the one-way ANOVA F-statistic.
}
\usage{
sim.anova(x, group, reps = 1000, plot = FALSE, data = NULL)
}
\arguments{
  \item{x}{Numeric vector of finite responses.}
  \item{group}{Categorical grouping vector of the same length as x.}
  \item{reps}{Integer number of repetitions, at least 2 and no greater than the maximum R integer. Default is 1000.}
  \item{plot}{Single logical value. If TRUE, displays a histogram highlighting extreme simulated statistics. Default is FALSE.}
  \item{data}{Optional data frame. Unquoted column names are resolved in this data frame; without it, supply vectors or expressions in the calling environment.}
}
\details{
The null hypothesis states that all population means are equal; the alternative is that not all are equal. Let k be the number of groups, n the total sample size, and \eqn{\bar x_j} and \eqn{\bar x} the group and grand means.
\deqn{SSG=\sum_{j=1}^k n_j(\bar{x}_j-\bar{x})^2}{SSG = sum(n_j * (x_bar_j - x_bar)^2)}
\deqn{SSE=\sum_{j=1}^k\sum_{i=1}^{n_j}(x_{ij}-\bar{x}_j)^2}{SSE = sum((x_ij - x_bar_j)^2)}
\deqn{F=\frac{SSG/(k-1)}{SSE/(n-k)}}{F = (SSG / (k - 1)) / (SSE / (n - k))}

Responses are permuted without replacement across fixed group positions, preserving group sizes. The F-statistic is recalculated for each permutation. Missing pairs are removed. At least two groups, positive residual degrees of freedom and positive finite total variation are required. A group with one observation has an undefined sample standard deviation. Zero residual variation gives an infinite F-statistic; infinite simulated values count as extreme but are not included in the histogram. The permutation test assumes independent observations and exchangeability under the null; equality of means alone does not ensure exchangeability when group distributions differ.

Let \eqn{F}{F} denote the observed statistic and \eqn{F^{*}}{F*} denote a simulated statistic. Simulated statistics greater than or equal to the observed statistic are considered extreme, i.e., \eqn{F^{*}\geq F}{F* >= F}.

 The simulation-based p-value is calculated as
\deqn{\textrm{p-value}=\frac{K+1}{B+1}}{p-value = (K + 1)/(B + 1)}
where \eqn{K} is the number of extreme simulated statistics (\code{extreme_count}) and \eqn{B} is the total number of simulations specified by \code{reps}. The adjustment prevents a reported p-value of zero. Ties are included using a small numerical tolerance. Increasing \code{reps} reduces Monte Carlo variability; \code{set.seed()} can be used for reproducibility.
}
\value{
A list of class \code{"anova_sim_result"} containing the following components:
  \item{test}{name of the test.}
  \item{statistic}{observed test statistic.}
  \item{p_value}{simulation-based p-value.}
  \item{extreme_count}{number of extreme simulations.}
  \item{reps}{number of simulations.}
  \item{group_summary}{data frame with Group, n, Mean and SD columns.}
  \item{anova_table}{data frame with Source, DF, SS, MS, F and P_value columns; the p-value is simulation-based.}
  \item{simulated_statistics}{vector of simulated null statistics.}
}
\references{
Lock, R. H., Lock, P. F., Lock Morgan, K., Lock, E. F., and Lock, D. F. (2020). \emph{Statistics: Unlocking the Power of Data}, 3rd edition. Wiley. An instructional reference for simulation-based inference.
}
\seealso{
\code{\link{sim.two.mean}}.
}
\examples{
set.seed(123)
# Example 1: Three groups
scores <- c(12, 15, 14, 16, 18, 20, 17, 19, 22, 25, 23, 24)
group <- rep(c("A", "B", "C"), each = 4)
sim.anova(scores, group)

# Example 2: Data-frame interface and histogram
study <- data.frame(score = scores, treatment = group)
result <- sim.anova(score, treatment, data = study, plot = TRUE)
result$group_summary
result$anova_table
}
