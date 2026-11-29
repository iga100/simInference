\name{sim.chisq.gof}
\alias{sim.chisq.gof}
\alias{chisq_gof}
\title{
Simulation-Based Chi-Square Goodness-of-Fit Test
}
\description{
Tests whether category probabilities agree with a specified distribution.
}
\usage{
sim.chisq.gof(observed, p0 = NULL, reps = 1000, plot = FALSE, data = NULL)
}
\arguments{
  \item{observed}{Numeric vector of at least two nonnegative integer category counts with positive total. This is not a vector of raw category labels.}
  \item{p0}{One strictly positive probability per category, summing to 1 (within 1e-8). NULL specifies equal probabilities.}
  \item{reps}{Integer number of repetitions, at least 2 and no greater than the maximum R integer. Default is 1000.}
  \item{plot}{Single logical value. If TRUE, displays a histogram highlighting extreme simulated statistics. Default is FALSE.}
  \item{data}{Optional data frame. Unquoted column names are resolved in this data frame; without it, supply vectors or expressions in the calling environment.}
}
\details{
The legacy name \code{chisq_gof()} is retained as an alias with identical arguments and behavior.

The null hypothesis specifies all category probabilities; the alternative is that at least one differs. For total count \eqn{n}, expected counts are \eqn{E_i=np_{0i}}. The Pearson statistic is
\deqn{\chi^2=\sum_i\frac{(O_i-E_i)^2}{E_i}}{X^2 = sum((O_i - E_i)^2 / E_i)}

Simulated count vectors are drawn from a multinomial distribution with total n and probabilities p0. The same expected counts are used for every simulated statistic. Counts must be finite and non-missing; the total cannot exceed the maximum R integer. Independent categorical observations are assumed.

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
  \item{observed}{observed category counts.}
  \item{expected}{expected category counts.}
  \item{simulated_statistics}{vector of simulated null statistics.}
}
\references{
Lock, R. H., Lock, P. F., Lock Morgan, K., Lock, E. F., and Lock, D. F. (2020). \emph{Statistics: Unlocking the Power of Data}, 3rd edition. Wiley. An instructional reference for simulation-based inference.
}
\seealso{
\code{\link{sim.chisq.ind}}.
}
\examples{
set.seed(123)
# Example 1: Equal probabilities
sim.chisq.gof(c(30, 45, 25))

# Example 2: Specified probabilities and histogram
sim.chisq.gof(c(40, 35, 25), p0 = c(0.5, 0.3, 0.2), plot = TRUE)

# Example 3: Counts stored in a data frame
study <- data.frame(category = c("A", "B", "C"), count = c(30, 45, 25))
result <- sim.chisq.gof(count, data = study)
result$expected
}
