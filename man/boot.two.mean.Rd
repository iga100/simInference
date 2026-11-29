\name{boot.two.mean}
\alias{boot.two.mean}
\alias{bootstrap_two_mean_ci}
\title{
Bootstrap Confidence Intervals for Difference In Population Means
}
\description{
Estimates difference in population means using simulation.
}
\usage{
boot.two.mean(x, group, group1 = NULL, group2 = NULL, reps = 1000,
              conf.level = 0.95,
              ci.method = c("percentile", "basic", "normal"),
              data = NULL)
}
\arguments{
  \item{x}{Numeric vector of finite observations.}
  \item{group}{Categorical grouping vector of the same length as x.}
  \item{group1}{Label of group 1. If omitted, group order is determined from the observed labels in order of appearance (group 2 defaults to the other group).}
  \item{group2}{Label of group 2. If omitted, group order is determined from the observed labels in order of appearance (group 2 defaults to the other group).}
  \item{reps}{Integer number of repetitions, at least 2 and no greater than the maximum R integer. Default is 1000.}
  \item{conf.level}{Single finite confidence level strictly between 0 and 1. Default is 0.95.}
  \item{ci.method}{Character vector containing one or more of "percentile", "basic", and "normal". By default all three are calculated.}
  \item{data}{Optional data frame. Unquoted column names are resolved in this data frame; without it, supply vectors or expressions in the calling environment.}
}
\details{
The legacy name \code{bootstrap_two_mean_ci()} is retained as an alias with identical arguments and behavior.

Missing observations in either variable are removed. Exactly two groups with at least two complete observations each are required. Differences are always group 1 minus group 2. Non-finite numeric observations are not allowed. The observed estimate is \eqn{\bar{x}_1-\bar{x}_2}{x_bar1 - x_bar2}.

Observations are resampled independently within each group, with replacement and at the original group sizes. The difference between the resulting means is calculated for each repetition. The bootstrap distribution is generated using \eqn{B} repetitions, where \eqn{B} is the number of bootstrap repetitions specified by \code{reps}. The percentile method uses the lower and upper quantiles of the bootstrap distribution at probabilities \eqn{\alpha/2}{alpha/2} and \eqn{1-\alpha/2}{1 - alpha/2}, where alpha is one minus the confidence level. The basic method reflects these quantiles about the observed estimate, and the normal method uses the bootstrap standard error and the corresponding standard normal quantile. All intervals are two-sided. Bootstrap intervals are approximate and may be unreliable for small or degenerate samples.

The procedure assumes independent observations and a study design that supports the intended inference.
}
\value{
A list of class \code{"bootstrap_ci_result"} containing the following components:
  \item{estimate}{observed estimate.}
  \item{ci}{data frame with Method, Lower and Upper columns.}
  \item{conf.level}{requested confidence level.}
  \item{ci.method}{selected interval methods.}
  \item{ci_bootstrap}{vector of bootstrap statistics.}
  \item{reps}{number of repetitions.}
  \item{parameter}{character description of the estimated parameter.}
}
\references{
Lock, R. H., Lock, P. F., Lock Morgan, K., Lock, E. F., and Lock, D. F. (2020). \emph{Statistics: Unlocking the Power of Data}, 3rd edition. Wiley. An instructional reference for simulation-based inference.
}
\seealso{
\code{\link{sim.two.mean}}.
}
\examples{
set.seed(123)
# Example 1: Ordinary vectors
x <- c(12, 15, 14, 16, 18, 20, 17, 19)
group <- rep(c("A", "B"), each = 4)
boot.two.mean(x, group, group1 = "A", group2 = "B")

# Example 2: Data-frame interface
study <- data.frame(response = x, treatment = group)
result <- boot.two.mean(response, treatment, group1 = "A", group2 = "B",
    data = study, ci.method = "percentile")
result$ci

}
