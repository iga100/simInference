# simInference

**Simulation-Based Statistical Inference**

`simInference` is an R package for simulation-based statistical inference, designed for statistics education and applied statistical analysis.

The package provides a unified framework for conducting simulation-based hypothesis tests and constructing bootstrap confidence intervals. It supports tests for means and proportions, chi-square goodness-of-fit and independence tests, and permutation-based one-way analysis of variance.

## Key Features

- Seven simulation-based hypothesis testing functions.
- Four bootstrap confidence interval functions.
- Percentile, basic, and normal bootstrap confidence interval methods.
- Visualization of simulated null distributions with extreme outcomes highlighted.
- Optional bootstrap confidence intervals for hypothesis tests involving means and proportions.
- Support for ordinary R vectors and data-frame column expressions.
- Support for one-sided and two-sided alternatives in tests for means and proportions.
- A default of 1,000 repetitions for all simulation and bootstrap functions.

All four proportion functions use `success = NULL` by default. For numeric binary data (0/1), the success category is 1. For logical data, the success category is TRUE. Other categorical responses require an explicit success category, such as `success = "Yes"`.

## Installation

Install the package from GitHub:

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
| `sim.one.prop()` | Test for a population proportion |
| `sim.two.prop()` | Test for a difference in population proportions |
| `sim.one.mean()` | Test for a population mean |
| `sim.two.mean()` | Test for a difference in population means |
| `sim.chisq.gof()` | Chi-square goodness-of-fit test |
| `sim.chisq.ind()` | Chi-square test of independence |
| `sim.anova()` | One-way analysis of variance |

### Bootstrap Confidence Intervals

| Function | Description |
|---|---|
| `boot.one.prop()` | Confidence intervals for a population proportion |
| `boot.two.prop()` | Confidence intervals for a difference in population proportions |
| `boot.one.mean()` | Confidence intervals for a population mean |
| `boot.two.mean()` | Confidence intervals for a difference in population means |

## Examples

### Simulation-Based Test for a Population Proportion

Suppose 68 out of 100 students prefer eating at the campus dining hall. We want to determine whether the population proportion differs from 0.60.

```r
x <- c(rep("Yes", 68), rep("No", 32))

set.seed(123)

sim.one.prop(
    x,
    success = "Yes",
    p0 = 0.60,
    alternative = "two.sided",
    plot = TRUE
)
```

### Simulation-Based Test for a Difference in Population Proportions

```r
x <- c(1, 1, 0, 1, 1, 0, 0, 1, 0, 0)
group <- rep(c("A", "B"), each = 5)

set.seed(123)

sim.two.prop(x, group, plot = TRUE)
```

### Simulation-Based Test for a Population Mean

```r
x <- c(12, 15, 14, 16, 18, 20, 17, 19)

set.seed(123)

sim.one.mean(x, mu0 = 15, plot = TRUE)
```

### Simulation-Based Test for a Difference in Population Means

```r
x <- c(12, 15, 14, 16, 18, 20, 17, 19)
group <- rep(c("A", "B"), each = 4)

set.seed(123)

sim.two.mean(x, group, plot = TRUE)
```

### Simulation-Based Chi-Square Goodness-of-Fit Test

```r
observed <- c(A = 30, B = 45, C = 25)

set.seed(123)

sim.chisq.gof(observed, plot = TRUE)
```

### Simulation-Based Chi-Square Test of Independence

```r
observed <- matrix(
    c(30, 20, 15, 35),
    nrow = 2,
    byrow = TRUE,
    dimnames = list(
        Group = c("A", "B"),
        Response = c("Yes", "No")
    )
)

set.seed(123)

sim.chisq.ind(observed, plot = TRUE)
```

### Simulation-Based One-Way Analysis of Variance

```r
scores <- c(12, 15, 14, 16,
            18, 20, 17, 19,
            22, 25, 23, 24)

group <- rep(c("A", "B", "C"), each = 4)

set.seed(123)

sim.anova(scores, group, plot = TRUE)
```

### Bootstrap Confidence Intervals for a Population Proportion

```r
x <- c(rep("Yes", 60), rep("No", 40))

set.seed(123)

boot.one.prop(x, success = "Yes")
```

### Bootstrap Confidence Intervals for a Difference in Population Proportions

```r
x <- c(1, 1, 0, 1, 1, 0, 0, 1, 0, 0)
group <- rep(c("A", "B"), each = 5)

set.seed(123)

boot.two.prop(x, group)
```

### Bootstrap Confidence Intervals for a Population Mean

```r
x <- c(12, 15, 14, 16, 18, 20, 17, 19)

set.seed(123)

boot.one.mean(x)
```

### Bootstrap Confidence Intervals for a Difference in Population Means

```r
x <- c(12, 15, 14, 16, 18, 20, 17, 19)
group <- rep(c("A", "B"), each = 4)

set.seed(123)

boot.two.mean(x, group)
```

By default, the bootstrap functions compute 95% confidence intervals using the percentile, basic, and normal methods. Users can specify a different confidence level or select individual methods.

### Using Data Frames

Functions also accept unquoted data-frame column names through the `data` argument.

```r
study <- data.frame(
    score = c(12, 15, 14, 16, 18, 20, 17, 19),
    treatment = rep(c("A", "B"), each = 4)
)

set.seed(123)

sim.two.mean(
    score,
    treatment,
    data = study,
    plot = TRUE,
    ci = TRUE
)
```

### Increasing the Number of Repetitions

All simulation and bootstrap functions default to `reps = 1000`. Increasing the number of repetitions reduces Monte Carlo variability.

```r
set.seed(123)

sim.one.mean(
    study$score,
    mu0 = 15,
    reps = 10000,
    plot = TRUE
)
```

## Documentation

Access the package-level documentation using:

```r
?simInference
```

Access individual function documentation using:

```r
?sim.one.prop
?sim.anova
?boot.two.mean
```

The documentation provides mathematical formulations, statistical assumptions, function arguments, return values, references, and reproducible examples.

## Package Testing

Version 0.2.0 has undergone automated testing and local R package checks.

- All 11 exported statistical functions have automated tests.
- All 268 test expectations passed.
- The local package check reported 0 errors and 0 warnings.
- One environmental note was reported because the current time could not be verified.

These checks establish functionality within the tested environment but do not constitute exhaustive statistical validation.

## Citation

To cite simInference in publications, use:

```r
citation("simInference")
```

Abaa, I. (2026). *simInference: Simulation-Based Statistical Inference*. R package version 0.2.0. https://github.com/iga100/simInference

## Author and Maintainer

**Innocent Abaa**

Email: iga100@juniata.edu

## License

MIT License.

## Version

Current version: **0.2.0**

The package is under active development and is not currently available on CRAN.
