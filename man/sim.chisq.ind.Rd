\name{sim.chisq.ind}
\alias{sim.chisq.ind}
\alias{chisq_ind}
\title{
Simulation-Based Chi-Square Test of Independence
}
\description{
Tests whether two categorical variables are associated.
}
\usage{
sim.chisq.ind(x, y = NULL, reps = 1000, plot = FALSE, data = NULL)
}
\arguments{
  \item{x}{Categorical vector or two-dimensional contingency table of counts.}
  \item{y}{Second categorical vector of the same length as x, or NULL when x is a contingency table.}
  \item{reps}{Integer number of repetitions, at least 2 and no greater than the maximum R integer. Default is 1000.}
  \item{plot}{Single logical value. If TRUE, displays a histogram highlighting extreme simulated statistics. Default is FALSE.}
  \item{data}{Optional data frame. Unquoted column names are resolved in this data frame; without it, supply vectors or expressions in the calling environment.}
}
\details{
The legacy name \code{chisq_ind()} is retained as an alias with identical arguments and behavior.

The null hypothesis is independence; the alternative is association. Expected cell counts are \eqn{E_{ij}=R_iC_j/n}, where R and C are row and column totals. The Pearson statistic is
\deqn{\chi^2=\sum_i\sum_j\frac{(O_{ij}-E_{ij})^2}{E_{ij}}}{X^2 = sum((O_ij - E_ij)^2 / E_ij)}

One variable is permuted without replacement, preserving both marginal totals. For a table input, counts are expanded into paired category labels before permutation. Tables must have at least two rows and columns, nonnegative finite integer counts, and positive marginal totals. With vector inputs, incomplete pairs are removed and each variable must have at least two observed categories. Independent observational units and exchangeability under independence are assumed.

Let \eqn{\chi^2}{X^2} denote the observed statistic and \eqn{\chi^{2*}}{X^2*} denote a simulated statistic. Simulated statistics greater than or equal to the observed statistic are considered extreme, i.e., \eqn{\chi^{2*}\geq \chi^2}{X^2* >= X^2}.

 The simulation-based p-value is calculated as
\deqn{\textrm{p-value}=\frac{K+1}{B+1}}{p-value = (K + 1)/(B + 1)}
where \eqn{K} is the number of extreme simulated statistics (\code{extreme_count}) and \eqn{B} is the total number of simulations specified by \code{reps}. The adjustment prevents a reported p-value of zero. Ties are included using a small numerical tolerance. Increasing \code{reps} reduces Monte Carlo variability; \code{set.seed()} can be used for reproducibility.
}
\value{
A list of class \code{"chisq_sim_result"} containing the following components:
  \item{test}{name of the test.}
  \item{statistic}{observed test statistic.}
  \item{p_value}{simulation-based p-value.}
  \item{extreme_count}{number of extreme simulations.}
  \item{reps}{number of simulations.}
  \item{observed}{observed contingency table.}
  \item{expected}{expected cell counts under independence.}
  \item{simulated_statistics}{vector of simulated null statistics.}
}
\references{
Lock, R. H., Lock, P. F., Lock Morgan, K., Lock, E. F., and Lock, D. F. (2020). \emph{Statistics: Unlocking the Power of Data}, 3rd edition. Wiley. An instructional reference for simulation-based inference.
}
\seealso{
\code{\link{sim.chisq.gof}}.
}
\examples{
set.seed(123)
# Example 1: Contingency table
sim.chisq.ind(matrix(c(20, 30, 25, 25), nrow = 2))

# Example 2: Paired categorical vectors
group <- rep(c("A", "B"), each = 4)
response <- c("Yes", "Yes", "Yes", "No", "Yes", "No", "No", "No")
sim.chisq.ind(group, response, plot = TRUE)

# Example 3: Data-frame interface
study <- data.frame(group = group, response = response)
result <- sim.chisq.ind(group, response, data = study)
result$expected
}
