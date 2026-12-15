\name{sim.chisq.gof}
\alias{sim.chisq.gof}
\title{
Simulation-Based Chi-Square Goodness-of-Fit Test
}
\description{
Performs a simulation-based chi-square goodness-of-fit test to determine whether population category probabilities agree with a specified probability distribution.
}
\usage{
sim.chisq.gof(observed, p0 = NULL, reps = 1000, plot = FALSE, data = NULL)
}
\arguments{
  \item{observed}{A numeric vector of at least two nonnegative integer category counts with a positive total. Raw category labels are not accepted.}
  \item{p0}{A numeric vector of strictly positive hypothesized category probabilities, one per category in the order of \code{observed}, summing to 1 (within a tolerance of \code{1e-8}). If \code{NULL}, equal probabilities are assumed.}
  \item{reps}{The number of simulation repetitions, an integer of at least 2 and no greater than the maximum R integer. Defaults to 1000.}
  \item{plot}{Logical. If \code{TRUE}, displays the simulated null distribution with extreme outcomes highlighted.}
  \item{data}{Optional data frame. Unquoted column names are resolved in this data frame; without it, supply vectors or expressions in the calling environment.}
}
\details{

Let \eqn{k} denote the number of categories, and let \eqn{p_i} and \eqn{p_{0i}} denote the population and hypothesized probabilities for category \eqn{i}, respectively. The null hypothesis is \eqn{H_0: p_i=p_{0i},\ i=1,\ldots,k}. The alternative hypothesis is that at least one population category probability differs from its hypothesized value.

Let \eqn{O_i} denote the observed count for category \eqn{i}. The total sample size is \eqn{n=\sum_{i=1}^{k}O_i}. Under the null hypothesis, the expected count is \eqn{E_i=np_{0i}}. The Pearson chi-square statistic is
\deqn{\chi^2=\sum_{i=1}^{k}\frac{(O_i-E_i)^2}{E_i}}{X^2 = sum((O_i - E_i)^2 / E_i)}

For each simulation, a count vector is generated under the null hypothesis from a multinomial distribution:
\deqn{(O_1^*,\ldots,O_k^*)\sim\mathrm{Multinomial}(n;p_{01},\ldots,p_{0k})}
The simulated chi-square statistic is
\deqn{\chi^{2*}=\sum_{i=1}^{k}\frac{(O_i^*-E_i)^2}{E_i}}{X^2* = sum((O_i* - E_i)^2 / E_i)}
The expected counts remain fixed across all simulations. Counts must be finite and non-missing; the total cannot exceed the maximum R integer. Category names, when supplied on the observed vector, are retained in the observed and expected counts.

Larger chi-square statistics indicate greater disagreement with the hypothesized distribution. Simulated statistics satisfying \eqn{\chi^{2*}\geq\chi^2}{X^2* >= X^2} are considered extreme.

The simulation-based p-value is calculated as
\deqn{\textrm{p-value}=\frac{K+1}{B+1}}{p-value = (K + 1)/(B + 1)}
where \eqn{K} is the number of extreme simulated statistics (\code{extreme_count}) and \eqn{B} is the total number of simulations specified by \code{reps}. The adjustment prevents a reported p-value of zero. Ties are included using a small numerical tolerance. Increasing \code{reps} reduces Monte Carlo variability; \code{set.seed()} can be used for reproducibility.

Unlike the asymptotic chi-square test, this procedure does not rely on a chi-square approximation to the null distribution and can therefore be used when expected category counts are small.

The procedure assumes independent categorical observations, mutually exclusive and exhaustive categories, and a study design that supports the intended inference. The hypothesized category probabilities must be specified independently of the observed counts. The procedure does not account for parameters estimated from the observed data.
}
\value{
A list of class \code{"chisq_sim_result"} is returned visibly. Its print method displays a summary in the console. The list contains the following components:
  \item{test}{name of the test.}
  \item{statistic}{observed Pearson chi-square statistic.}
  \item{p_value}{simulation-based p-value.}
  \item{extreme_count}{number of extreme simulated statistics.}
  \item{reps}{number of simulation repetitions.}
  \item{observed}{vector of observed category counts.}
  \item{expected}{vector of expected category counts under the null hypothesis.}
  \item{contributions}{vector of Pearson chi-square contributions for each category. Their sum equals the observed chi-square statistic.}
  \item{simulated_statistics}{vector of simulated chi-square statistics under the null hypothesis.}
}
\references{
Lock, R. H., Lock, P. F., Lock Morgan, K., Lock, E. F., and Lock, D. F. (2020). \emph{Statistics: Unlocking the Power of Data}, 3rd edition. Wiley.
}
\seealso{
  \code{\link{sim.chisq.ind}},
  \code{\link[stats]{chisq.test}}.
}
\examples{
set.seed(123)

# Equal category probabilities
observed <- c(A = 30, B = 45, C = 25)
sim.chisq.gof(observed)

# Specified category probabilities
sim.chisq.gof(c(A = 40, B = 35, C = 25),
              p0 = c(0.5, 0.3, 0.2))

# Data-frame interface
study <- data.frame(category = c("A", "B", "C"),
                    count = c(30, 45, 25))
result <- sim.chisq.gof(count, data = study)
result$expected

# Plot the null distribution
sim.chisq.gof(observed, plot = TRUE)
}
