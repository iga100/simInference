\name{sim.anova}
\alias{sim.anova}
\title{Simulation-Based One-Way Analysis of Variance}
\description{
Performs a simulation-based one-way analysis of variance to determine whether population means differ across independent groups.
}
\usage{
sim.anova(x, group, reps = 1000, plot = FALSE, data = NULL)
}
\arguments{
  \item{x}{A numeric vector of observed responses.}
  \item{group}{A categorical grouping vector of the same length as \code{x}.}
  \item{reps}{The number of simulation repetitions, an integer of at least 2 and no greater than the maximum R integer. Defaults to 1000.}
  \item{plot}{Logical. If \code{TRUE}, displays the simulated null distribution with extreme outcomes highlighted.}
  \item{data}{Optional data frame. Unquoted column names are resolved in this data frame; without it, supply vectors or expressions in the calling environment.}
}
\details{
Let \eqn{k} denote the number of groups and \eqn{\mu_j}{mu_j} denote the population mean of group \eqn{j}. The null hypothesis is \eqn{H_0: \mu_1=\mu_2=\cdots=\mu_k}{H0: mu_1 = mu_2 = ... = mu_k}; the alternative is that not all population means are equal.

Let \eqn{x_{ij}}{x_ij} denote observation \eqn{i} in group \eqn{j}, \eqn{n_j}{n_j} denote the sample size of group \eqn{j}, and \eqn{n=\sum_{j=1}^{k}n_j}{n = sum(n_j)} denote the total sample size. The group mean and grand mean are
\deqn{\bar{x}_j=\frac{1}{n_j}\sum_{i=1}^{n_j}x_{ij},\qquad \bar{x}=\frac{1}{n}\sum_{j=1}^{k}\sum_{i=1}^{n_j}x_{ij}.}{x_bar_j = sum(x_ij) / n_j, x_bar = sum(x_ij over all groups) / n.}
The between-group and error sums of squares are
\deqn{SSB=\sum_{j=1}^{k}n_j(\bar{x}_j-\bar{x})^2}{SSB = sum(n_j * (x_bar_j - x_bar)^2)}
\deqn{SSE=\sum_{j=1}^{k}\sum_{i=1}^{n_j}(x_{ij}-\bar{x}_j)^2}{SSE = sum((x_ij - x_bar_j)^2)}
The total sum of squares is \eqn{SST=SSB+SSE}. The between-group and error mean squares are
\deqn{MSB=\frac{SSB}{k-1},\qquad MSE=\frac{SSE}{n-k}}{MSB = SSB / (k - 1), MSE = SSE / (n - k)}
The observed F-statistic is
\deqn{F=\frac{MSB}{MSE}}{F = MSB / MSE}

For each simulation, the observed responses are randomly permuted without replacement across fixed group positions, preserving the original group sample sizes. The group means, sums of squares, mean squares, and F-statistic are recalculated for each permutation. The simulated F-statistic is
\deqn{F^{*}=\frac{MSB^{*}}{MSE^{*}}}{F* = MSB* / MSE*}

Incomplete observation-group pairs are removed. Remaining responses must be finite. At least two observed groups, positive residual degrees of freedom, and positive finite total variation are required. A group containing one observation has an undefined sample standard deviation. Zero residual variation produces an infinite F-statistic. Infinite simulated F-statistics count as extreme, including when the observed statistic is infinite, but are excluded from the graphical distribution.

Larger F-statistics indicate greater disagreement with the null hypothesis. Simulated statistics satisfying \eqn{F^{*}\geq F}{F* >= F} are considered extreme.

The simulation-based p-value is calculated as
\deqn{\textrm{p-value}=\frac{K+1}{B+1}}{p-value = (K + 1)/(B + 1)}
where \eqn{K} is the number of extreme simulated statistics (\code{extreme_count}) and \eqn{B} is the total number of simulations specified by \code{reps}. The adjustment prevents a reported p-value of zero. Ties are included using a small numerical tolerance. Increasing \code{reps} reduces Monte Carlo variability; \code{set.seed()} can be used for reproducibility.

Unlike classical parametric one-way ANOVA, this procedure does not rely on a theoretical F-distribution to calculate the p-value. The procedure assumes independent observational units and exchangeability of responses across groups under the null hypothesis. Equality of population means alone does not guarantee exchangeability when group distributions differ in variance or shape. The study design must support the intended inference.
}
\value{
A list of class \code{"anova_sim_result"} is returned visibly. Its print method displays a summary in the console. The list contains the following components:
  \item{test}{name of the test.}
  \item{statistic}{observed F-statistic.}
  \item{p_value}{simulation-based p-value.}
  \item{extreme_count}{number of extreme simulated statistics.}
  \item{reps}{number of simulation repetitions.}
  \item{group_summary}{data frame containing the sample size, sample mean, and sample standard deviation for each group, with columns Group, n, Mean and SD.}
  \item{anova_table}{data frame containing the sources of variation, degrees of freedom, sums of squares, mean squares, observed F-statistic, and simulation-based p-value, with columns Source, DF, SS, MS, F and P_value. Non-applicable entries are stored as numeric \code{NA} values but displayed as blank cells by the table print method.}
  \item{simulated_statistics}{vector of simulated F-statistics under the null hypothesis.}
}
\references{
Lock, R. H., Lock, P. F., Lock Morgan, K., Lock, E. F., and Lock, D. F. (2020). \emph{Statistics: Unlocking the Power of Data}, 3rd edition. Wiley.
}
\seealso{
  \code{\link{sim.two.mean}},
  \code{\link[stats]{aov}},
  \code{\link[stats]{oneway.test}}.
}
\examples{
set.seed(123)

# Three independent groups
scores <- c(12, 15, 14, 16,
            18, 20, 17, 19,
            22, 25, 23, 24)
group <- rep(c("A", "B", "C"), each = 4)
sim.anova(scores, group)

# Data-frame interface
study <- data.frame(score = scores, treatment = group)
result <- sim.anova(score, treatment, data = study)
result$group_summary
result$anova_table

# Plot the null distribution
sim.anova(scores, group, plot = TRUE)
}
