\name{sim.chisq.ind}
\alias{sim.chisq.ind}
\title{
Simulation-Based Chi-Square Test of Independence
}
\description{
Performs a simulation-based chi-square test of independence to determine whether two categorical variables are associated.
}
\usage{
sim.chisq.ind(x, y = NULL, reps = 1000, plot = FALSE, data = NULL)
}
\arguments{
  \item{x}{A categorical vector or a two-dimensional contingency table of observed counts.}
  \item{y}{A second categorical vector of the same length as \code{x}, or \code{NULL} when \code{x} is a contingency table.}
  \item{reps}{The number of simulation repetitions, an integer of at least 2 and no greater than the maximum R integer. Defaults to 1000.}
  \item{plot}{Logical. If \code{TRUE}, displays the simulated null distribution with extreme outcomes highlighted.}
  \item{data}{Optional data frame. Unquoted column names are resolved in this data frame; without it, supply vectors or expressions in the calling environment.}
}
\details{
Let \eqn{X} and \eqn{Y} denote two categorical variables with \eqn{r} and \eqn{c} categories, respectively. The null hypothesis is that \eqn{X} and \eqn{Y} are independent; the alternative is that they are associated.

Let \eqn{O_{ij}} denote the observed count in row \eqn{i} and column \eqn{j}. The row totals are \eqn{R_i=\sum_{j=1}^{c}O_{ij}}, the column totals are \eqn{C_j=\sum_{i=1}^{r}O_{ij}}, and the total sample size is \eqn{n=\sum_{i=1}^{r}\sum_{j=1}^{c}O_{ij}}. Under the null hypothesis, the expected cell count is \eqn{E_{ij}=R_iC_j/n}. The Pearson chi-square statistic is
\deqn{\chi^2=\sum_{i=1}^{r}\sum_{j=1}^{c}\frac{(O_{ij}-E_{ij})^2}{E_{ij}}}{X^2 = sum((O_ij - E_ij)^2 / E_ij)}
The contribution of each cell is \eqn{Q_{ij}=(O_{ij}-E_{ij})^2/E_{ij}}. The sum of these contributions equals the observed chi-square statistic.

For each simulation, the values of one categorical variable are randomly permuted without replacement while the other variable remains fixed. A new contingency table is constructed, preserving the original row and column totals. Let \eqn{O_{ij}^*} denote the simulated cell count. The simulated chi-square statistic is
\deqn{\chi^{2*}=\sum_{i=1}^{r}\sum_{j=1}^{c}\frac{(O_{ij}^*-E_{ij})^2}{E_{ij}}}{X^2* = sum((O_ij* - E_ij)^2 / E_ij)}
The expected counts remain fixed across all simulations because the marginal totals are preserved.

For table inputs, counts are expanded into paired category labels before permutation. Tables must have at least two rows and two columns, nonnegative finite integer counts, positive marginal totals, and a total no greater than the maximum R integer. With vector inputs, incomplete pairs are removed and each variable must have at least two observed categories. Supplied row and column labels are retained in the observed and expected counts and contributions. The console displays observed counts, expected counts, and cell contributions together with marginal totals. Variable names are taken from named table dimensions or simple vector or data-frame column expressions when available; otherwise Row and Column are used.

Larger chi-square statistics indicate greater disagreement with the null hypothesis of independence. Simulated statistics satisfying \eqn{\chi^{2*}\geq\chi^2}{X^2* >= X^2} are considered extreme.

The simulation-based p-value is calculated as
\deqn{\textrm{p-value}=\frac{K+1}{B+1}}{p-value = (K + 1)/(B + 1)}
where \eqn{K} is the number of extreme simulated statistics (\code{extreme_count}) and \eqn{B} is the total number of simulations specified by \code{reps}. The adjustment prevents a reported p-value of zero. Ties are included using a small numerical tolerance. Increasing \code{reps} reduces Monte Carlo variability; \code{set.seed()} can be used for reproducibility.

Unlike the asymptotic chi-square test, this procedure does not rely on a chi-square approximation to the null distribution and can therefore be used when expected cell counts are small.

The procedure assumes independent observational units, mutually exclusive and exhaustive categories within each variable, and exchangeability under the null hypothesis of independence. The two categorical measurements correspond to the same observational unit, but different observational units must be independent. The study design must support the intended inference.
}
\value{
A list of class \code{"chisq_sim_result"} is returned visibly. Its print method displays a summary in the console. The list contains the following components:
  \item{test}{name of the test.}
  \item{statistic}{observed Pearson chi-square statistic.}
  \item{p_value}{simulation-based p-value.}
  \item{extreme_count}{number of extreme simulated statistics.}
  \item{reps}{number of simulation repetitions.}
  \item{observed}{observed contingency table.}
  \item{expected}{matrix of expected cell counts under the null hypothesis of independence.}
  \item{contributions}{matrix of Pearson chi-square contributions for each contingency table cell. Their sum equals the observed chi-square statistic.}
  \item{simulated_statistics}{vector of simulated chi-square statistics under the null hypothesis.}
}
\references{
Lock, R. H., Lock, P. F., Lock Morgan, K., Lock, E. F., and Lock, D. F. (2020). \emph{Statistics: Unlocking the Power of Data}, 3rd edition. Wiley.
}
\seealso{
  \code{\link{sim.chisq.gof}},
  \code{\link{sim.two.prop}},
  \code{\link[stats]{chisq.test}},
  \code{\link[stats]{fisher.test}}.
}
\examples{
set.seed(123)

# Contingency table
observed <- matrix(
  c(20, 30, 25, 25), nrow = 2,
  dimnames = list(Group = c("A", "B"),
                  Response = c("Yes", "No"))
)
sim.chisq.ind(observed)

# Categorical vectors
group <- rep(c("A", "B"), each = 4)
response <- c("Yes", "Yes", "Yes", "No",
              "Yes", "No", "No", "No")
sim.chisq.ind(group, response)

# Data-frame interface
study <- data.frame(group = group, response = response)
result <- sim.chisq.ind(group, response, data = study)
result$expected
result$contributions

# Plot the null distribution
sim.chisq.ind(observed, plot = TRUE)
}
