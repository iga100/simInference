# simInference

**Simulation-Based Statistical Inference for Teaching**

`simInference` is an R package designed to support the teaching and learning of simulation-based statistical inference.

The package provides functions for simulation-based hypothesis tests, bootstrap confidence intervals, chi-square simulation tests, and simulation-based one-way ANOVA.

Functions support ordinary R vectors and data-frame column expressions, making the package suitable for classroom demonstrations, assignments, and introductory statistics courses.

## Installation

Install the development version from GitHub:

```r
install.packages("remotes")
remotes::install_github("iga100/simInference")
```

Load the package:

```r
library(simInference)
```

## Available Functions

### Simulation-Based Hypothesis Tests

| Function | Description |
|---|---|
| `sim.one.prop()` | Simulation-based test for one population proportion |
| `sim.one.mean()` | Simulation-based test for one population mean |
| `sim.two.prop()` | Simulation-based test for the difference between two proportions |
| `sim.two.mean()` | Simulation-based test for the difference between two means |
| `sim.anova()` | Simulation-based one-way ANOVA |

### Bootstrap Confidence Intervals

| Function | Description |
|---|---|
| `boot.one.prop()` | Bootstrap confidence interval for one proportion |
| `boot.one.mean()` | Bootstrap confidence interval for one mean |
| `boot.two.prop()` | Bootstrap confidence interval for the difference between two proportions |
| `boot.two.mean()` | Bootstrap confidence interval for the difference between two means |

### Chi-Square Simulation Tests

| Function | Description |
|---|---|
| `sim.chisq.gof()` | Chi-square goodness-of-fit test using simulation |
| `sim.chisq.ind()` | Chi-square test of independence using simulation |

## Backward compatibility

Existing teaching materials may continue to use the following aliases. New materials should use the primary names.

| Legacy name | Primary name |
|---|---|
| `randomization_one_prop_test()` | `sim.one.prop()` |
| `randomization_two_prop_test()` | `sim.two.prop()` |
| `randomization_one_mean_test()` | `sim.one.mean()` |
| `randomization_two_mean_test()` | `sim.two.mean()` |
| `chisq_gof()` | `sim.chisq.gof()` |
| `chisq_ind()` | `sim.chisq.ind()` |
| `bootstrap_one_prop_ci()` | `boot.one.prop()` |
| `bootstrap_two_prop_ci()` | `boot.two.prop()` |
| `bootstrap_one_mean_ci()` | `boot.one.mean()` |
| `bootstrap_two_mean_ci()` | `boot.two.mean()` |

## Examples

### Example 1: Simulation-Based Test for One Proportion

Suppose 68 out of 100 students prefer eating at the campus dining hall. We want to test whether the population proportion differs from 0.60.

```r
library(simInference)

x <- c(rep("Yes", 68), rep("No", 32))

set.seed(123)

sim.one.prop(
  x = x,
  success = "Yes",
  p0 = 0.60,
  alternative = "two.sided",
  reps = 1000
)
```

### Example 2: Simulation-Based Test for One Mean

```r
x <- c(12, 14, 15, 16, 18, 20, 22, 24)

set.seed(123)

sim.one.mean(
  x = x,
  mu0 = 15,
  alternative = "two.sided",
  reps = 1000
)
```

### Example 3: Bootstrap Confidence Interval for One Proportion

```r
x <- c(rep("Yes", 60), rep("No", 40))

set.seed(123)

boot.one.prop(
  x = x,
  success = "Yes",
  reps = 1000,
  conf.level = 0.95,
  ci.method = "percentile"
)
```

### Example 4: Bootstrap Confidence Interval for Two Means

```r
group <- c(rep("A", 10), rep("B", 10))

x <- c(
  12, 14, 15, 16, 18, 20, 21, 22, 24, 25,
  10, 11, 12, 13, 14, 15, 16, 17, 18, 19
)

set.seed(123)

boot.two.mean(
  x = x,
  group = group,
  group1 = "A",
  group2 = "B",
  reps = 1000,
  conf.level = 0.95,
  ci.method = "percentile"
)
```

### Example 5: Chi-Square Test of Independence

```r
observed <- matrix(
  c(30, 20, 15, 35),
  nrow = 2,
  byrow = TRUE
)

rownames(observed) <- c("Male", "Female")
colnames(observed) <- c("Yes", "No")

set.seed(123)

sim.chisq.ind(
  x = observed,
  reps = 1000,
  plot = FALSE
)
```

### One-Way ANOVA

```r
scores <- c(12, 15, 14, 16, 13, 18, 20, 17, 19, 21, 22, 25, 23, 24, 26)
groups <- rep(c("A", "B", "C"), each = 5)
set.seed(123)
sim.anova(scores, groups, reps = 1000, plot = TRUE)
```

The test permutes responses across fixed group sizes and reports a simulation p-value, group summaries and an ANOVA table. Exchangeability under the null is required.

## Package Testing

Version 0.1.0 has completed its initial automated testing.

- All 10 exported functions have automated tests.
- 46 test assertions passed.
- `devtools::check()` reported 0 errors and 0 warnings.
- One environment-related note was reported because the current time could not be verified.

These checks establish initial functionality but do not constitute exhaustive statistical validation.

## Author

**Innocent Abaa**  


## License

MIT License

## Version

**0.2.0 — Adds simulation-based one-way ANOVA (pending validation)**

The package is under active development and is not currently available on CRAN.
All simulation and bootstrap functions default to `reps = 1000`.
Specify a larger value explicitly for greater Monte Carlo precision.
