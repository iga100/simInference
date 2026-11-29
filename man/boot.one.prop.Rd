\name{boot.one.prop}
\alias{boot.one.prop}
\alias{bootstrap_one_prop_ci}
\title{
Bootstrap Confidence Intervals for Population Proportion
}
\description{
Estimates population proportion using simulation.
}
\usage{
boot.one.prop(x, success = "Yes", reps = 1000, conf.level = 0.95,
              ci.method = c("percentile", "basic", "normal"),
              data = NULL)
}
\arguments{
  \item{x}{Atomic vector of categorical responses.}
  \item{success}{Single non-missing value identifying success; other values count as failures. Default is "Yes".}
  \item{reps}{Integer number of repetitions, at least 2 and no greater than the maximum R integer. Default is 1000.}
  \item{conf.level}{Single finite confidence level strictly between 0 and 1. Default is 0.95.}
  \item{ci.method}{Character vector containing one or more of "percentile", "basic", and "normal". By default all three are calculated.}
  \item{data}{Optional data frame. Unquoted column names are resolved in this data frame; without it, supply vectors or expressions in the calling environment.}
}
\details{
The legacy name \code{bootstrap_one_prop_ci()} is retained as an alias with identical arguments and behavior.

Missing observations are removed. At least two non-missing observations are required. The success label must occur in the retained sample; all other labels count as failures. The observed estimate is \eqn{\hat{p}=\frac{s}{n}}{p_hat = s / n} Here s is the number of successes and n is the sample size.

Binomial counts are generated using the observed proportion and original sample size, then divided by the sample size. The bootstrap distribution is generated using \eqn{B} repetitions, where \eqn{B} is the number of bootstrap repetitions specified by \code{reps}. The percentile method uses the lower and upper quantiles of the bootstrap distribution at probabilities \eqn{\alpha/2}{alpha/2} and \eqn{1-\alpha/2}{1 - alpha/2}, where alpha is one minus the confidence level. The basic method reflects these quantiles about the observed estimate, and the normal method uses the bootstrap standard error and the corresponding standard normal quantile. All intervals are two-sided. Bootstrap intervals are approximate and may be unreliable for small or degenerate samples. Interval endpoints are clipped to [0, 1]; clipping does not guarantee coverage.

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
\code{\link{sim.one.prop}}.
}
\examples{
set.seed(123)
# Example 1: Ordinary vectors
x <- c("Yes", "No", "Yes", "Yes", "No", "Yes", "No", "No")
boot.one.prop(x, success = "Yes")

# Example 2: Data-frame interface
study <- data.frame(response = x)
result <- boot.one.prop(response, success = "Yes",
    data = study, ci.method = "percentile")
result$ci

}
