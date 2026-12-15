# simInference 0.2.0

## New Features

- Adds `sim.anova()` for simulation-based one-way analysis of variance.
- Provides seven simulation-based hypothesis testing functions and four bootstrap confidence interval functions.
- Adds package-level documentation accessible through `?simInference`.

## Interface Changes

- Standardizes public function names using the `sim.*` and `boot.*` naming conventions.
- Removes legacy function names. This change is not backward compatible.
- Sets the default number of repetitions to 1,000 for all simulation and bootstrap procedures.
- Standardizes success-category detection across all four proportion functions.
- Improves consistency in function arguments and returned results.

## Statistical Methods and Validation

- Standardizes simulation p-value calculations using the adjustment `(K + 1) / (B + 1)`.
- Standardizes percentile, basic, and normal bootstrap confidence interval methods.
- Restricts proportion confidence interval endpoints to their valid parameter ranges.
- Improves input validation and handling of missing observations and degenerate samples.
- Includes observed frequencies, expected frequencies, and individual contributions in chi-square test results.
- Standardizes ANOVA notation to SSB, SSE, SST, MSB, and MSE.

## Output and Visualization

- Standardizes console output across all 11 statistical functions.
- Improves the presentation of sample summaries, hypothesis statements, test statistics, and confidence intervals.
- Standardizes all seven simulation plots using shared frequency-based graphics.
- Improves the visualization of observed statistics, null values, and extreme outcomes.
- Improves S3 print methods for bootstrap confidence intervals, chi-square tests, ANOVA results, and ANOVA tables.

## Documentation

- Expands mathematical formulations, statistical assumptions, argument descriptions, and return-value documentation.
- Improves reproducible examples for all 11 statistical functions.
- Adds cross-references between related functions.
- Updates the README with examples for all public statistical functions.
- Adds repository and issue-reporting URLs to the package metadata.

## Testing

- Expands automated test coverage across all 11 public statistical functions.
- Passes all 268 test expectations in local testing.
- Completes local R package checks with zero errors and zero warnings, with one environmental note related to current-time verification.
