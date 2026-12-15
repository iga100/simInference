# Shared validation and numerical comparison helpers.
.check_reps <- function(reps) {
  if (!is.numeric(reps) || length(reps) != 1L || is.na(reps) ||
      !is.finite(reps) || reps < 2 || reps != floor(reps) ||
      reps > .Machine$integer.max) {
    stop("reps must be an integer between 2 and .Machine$integer.max.")
  }
  as.integer(reps)
}

.check_alternative <- function(alternative) {
  if (!is.character(alternative) || length(alternative) != 1L ||
      is.na(alternative) || !alternative %in% c("less", "greater", "two.sided")) {
    stop("alternative must be 'less', 'greater', or 'two.sided'.")
  }
  alternative
}

.check_scalar_label <- function(value, name) {
  if (length(value) != 1L || is.na(value) || !is.atomic(value)) {
    stop(name, " must be a single non-missing value.")
  }
  as.character(value)
}

# Resolve success only after removing incomplete observations.
.resolve_success <- function(x, success) {
  if (!is.atomic(x) || is.complex(x) || !is.null(dim(x)))
    stop("x must be an atomic categorical or numeric vector.")
  values <- unique(as.character(x))
  binary <- is.numeric(x) && all(x %in% c(0, 1))
  logical_data <- is.logical(x)
  if (is.null(success)) {
    if (binary) success <- 1
    else if (logical_data) success <- TRUE
    else stop("Please specify the success category using 'success'. Available categories: ",
              paste(shQuote(values), collapse = ", "), ".", call. = FALSE)
  }
  success <- .check_scalar_label(success, "success")
  allowed <- if (binary) c("0", "1") else if (logical_data) c("FALSE", "TRUE") else if (is.factor(x)) levels(x) else values
  if (!success %in% allowed)
    stop("The success category was not found. Available categories: ",
         paste(shQuote(allowed), collapse = ", "), ".", call. = FALSE)
  success
}

# Floating-point tolerance is scaled to the magnitude of the compared values.
.is_extreme <- function(simulated, observed, null_value, alternative) {
  tolerance <- 64 * .Machine$double.eps *
    pmax(1, abs(simulated), abs(observed), abs(null_value))
  switch(alternative,
         less = simulated <= observed + tolerance,
         greater = simulated >= observed - tolerance,
         two.sided = abs(simulated - null_value) >=
           abs(observed - null_value) - tolerance)
}

# Optional bootstrap confidence intervals are calculated from
# the observed data, independently of the null simulation used for p-values.
.check_ci_options <- function(ci, conf.level, ci.method) {
  if (!is.logical(ci) || length(ci) != 1L || is.na(ci))
    stop("ci must be TRUE or FALSE.")
  if (!is.numeric(conf.level) || length(conf.level) != 1L ||
      !is.finite(conf.level) || conf.level <= 0 || conf.level >= 1)
    stop("conf.level must be a number strictly between 0 and 1.")
  if (!is.character(ci.method) || length(ci.method) < 1L ||
      anyNA(ci.method) || any(!ci.method %in% c("percentile", "basic", "normal")))
    stop("ci.method must contain one or more of: percentile, basic, normal.")
  invisible(NULL)
}

.bootstrap_interval <- function(boot_statistics, conf.level, observed,
                                method = c("percentile", "basic", "normal")) {
  methods <- unique(method)
  alpha <- 1 - conf.level
  q <- as.numeric(stats::quantile(boot_statistics,
       probs = c(alpha / 2, 1 - alpha / 2), names = FALSE))
  se <- stats::sd(boot_statistics)
  intervals <- list(
    percentile = q,
    basic = 2 * observed - rev(q),
    normal = observed + c(-1, 1) * stats::qnorm(1 - alpha / 2) * se
  )
  out <- do.call(rbind, lapply(methods, function(m) {
    data.frame(Method = m, Lower = unname(intervals[[m]][1]),
               Upper = unname(intervals[[m]][2]))
  }))
  rownames(out) <- NULL
  out
}

.print_ci <- function(ci_result, conf.level, description, method) {
  cat(sprintf("\n%.1f%% bootstrap confidence intervals for %s:\n",
              100 * conf.level, description))
  print(ci_result, row.names = FALSE)
}

# Simulation-Based Hypothesis Tests for MA 205
# Load with: source("randomization_tests_all_CI_methods.R")
# For reproducible simulations, call set.seed(123) before a test.


# One-sample proportion randomization test

sim.one.prop <- function(
    x,
    success = NULL,
    p0,
    alternative = "two.sided",
    reps = 1000,
    plot = FALSE,
    ci = FALSE,
    conf.level = 0.95,
    ci.method = c("percentile", "basic", "normal")
) {
  
  if (!is.logical(plot) || length(plot) != 1L || is.na(plot)) {
    stop("plot must be TRUE or FALSE.")
  }
  alternative <- .check_alternative(alternative)
  reps <- .check_reps(reps)
  .check_ci_options(ci, conf.level, ci.method)

  # ============================================================
  # Remove missing values
  # ============================================================
  
  if (!is.atomic(x) || is.list(x) || is.complex(x)) {
    stop("x must be an atomic categorical or numeric vector.")
  }
  x <- x[!is.na(x)]
  
  
  # ============================================================
  # Check inputs
  # ============================================================
  
  if (length(x) < 2) {
    stop(
      "x must contain at least two non-missing observations."
    )
  }
  

  
  if (!is.numeric(p0) ||
      length(p0) != 1 ||
      !is.finite(p0) ||
      p0 <= 0 ||
      p0 >= 1) {
    
    stop(
      "p0 must be one number strictly between 0 and 1."
    )
  }
  
  if (!alternative %in%
      c("less", "greater", "two.sided")) {
    
    stop(
      "alternative must be 'less', 'greater', or 'two.sided'."
    )
  }
  
  if (!is.numeric(reps) ||
      length(reps) != 1 ||
      !is.finite(reps) ||
      reps < 2 ||
       reps != floor(reps)) {
    
    stop(
      "reps must be an integer greater than 1."
    )
  }
  
  reps <- as.integer(reps)
  
  
  # ============================================================
  # Convert response to 0 and 1
  # ============================================================
  
  # The value specified in "success" is coded as 1.
  # All other values are coded as 0.
  
  success <- .resolve_success(x, success)
  x_binary <- as.integer(
    as.character(x) ==
      as.character(success)
  )
  
  
  # ============================================================
  # Require an actual binary variable (one category is also possible
  # when the observed sample contains all successes or all failures).
  if (any(!is.finite(match(as.character(x), unique(as.character(x)))))) {
    stop("Invalid response values.")
  }
  if (length(unique(as.character(x))) > 2L) {
    stop("x must contain at most two observed categories.")
  }

  # Observed sample statistics
  # ============================================================
  
  n <- length(x_binary)
  
  successes <- sum(x_binary)
  
  failures <- n - successes
  
  p_hat <- mean(x_binary)
  
  
  # ============================================================
  # Generate randomization distribution under H0
  # ============================================================
  
  # Under H0:
  #
  # p = p0
  #
  # Generate n Bernoulli outcomes with probability p0
  # and calculate the sample proportion.
  
  p_random <- replicate(
    reps,
    {
      
      random_sample <- rbinom(
        n = n,
        size = 1,
        prob = p0
      )
      
      mean(random_sample)
    }
  )
  
  
  # ============================================================
  # Randomization p-value
  # ============================================================
  
  if (alternative == "less") {
    
    # ----------------------------------------------------------
    # H0: p = p0
    # Ha: p < p0
    #
    # Left tail:
    # randomized proportions <= observed p-hat
    # ----------------------------------------------------------
    
    cutoff <- p_hat
    
    extreme_count <- sum(
      p_random <= cutoff
    )
    
    p_value <- (
      extreme_count + 1
    ) / (
      reps + 1
    )
    
    
  } else if (alternative == "greater") {
    
    # ----------------------------------------------------------
    # H0: p = p0
    # Ha: p > p0
    #
    # Right tail:
    # randomized proportions >= observed p-hat
    # ----------------------------------------------------------
    
    cutoff <- p_hat
    
    extreme_count <- sum(
      p_random >= cutoff
    )
    
    p_value <- (
      extreme_count + 1
    ) / (
      reps + 1
    )
    
    
  } else {
    
    # ----------------------------------------------------------
    # H0: p = p0
    # Ha: p != p0
    #
    # Both tails equally far from p0 as observed p-hat.
    # ----------------------------------------------------------
    
    distance <- abs(
      p_hat - p0
    )
    
    lower_cutoff <- p0 - distance
    
    upper_cutoff <- p0 + distance
    
    extreme_count <- sum(
      p_random <= lower_cutoff |
        p_random >= upper_cutoff
    )
    
    p_value <- (
      extreme_count + 1
    ) / (
      reps + 1
    )
  }
  
  
  # ============================================================
  # Use identical comparisons for p-values and histogram coloring.
  extreme <- .is_extreme(p_random, p_hat, p0, alternative)
  extreme_count <- sum(extreme)
  p_value <- (extreme_count + 1) / (reps + 1)

  # Display results
  # ============================================================
  
  title <- "Simulation-Based One-Proportion Test"
  cat("\n", title, "\n\n", sep = "")
  display <- function(label, value) {
    cat(sprintf("%-28s %s\n", paste0(label, ":"), value))
  }
  display("Sample size", n)
  display("Success category", success)
  display("Number of successes", successes)
  display("Number of failures", failures)
  display("Observed proportion", sprintf("%.4f", p_hat))
  display("Hypothesized proportion", sprintf("%.4f", p0))

  operator <- switch(alternative, less = "<", greater = ">", two.sided = "!=")
  cat("\nH0: p = ", p0, "\nHa: p ", operator, " ", p0, "\n\n", sep = "")
  display("Number of simulations", reps)
  display("Extreme outcomes", extreme_count)
  display("Simulation p-value", if (p_value < 0.0001) {
    formatC(p_value, format = "e", digits = 4)
  } else sprintf("%.4f", p_value))

  # ============================================================
  # Optional confidence interval: bootstrap the observed data, not H0.
  # This does not alter the null simulation or its p-value.
  # ============================================================
  ci_result <- NULL
  ci_bootstrap <- NULL
  if (ci) {
  ci_bootstrap <- stats::rbinom(reps, size = n, prob = p_hat) / n
    ci_result <- .bootstrap_interval(ci_bootstrap, conf.level, p_hat, ci.method)
    ci_result$Lower <- pmax(0, pmin(1, ci_result$Lower))
    ci_result$Upper <- pmax(0, pmin(1, ci_result$Upper))
    cat("\n", format(100 * conf.level, trim = TRUE, scientific = FALSE),
        "% Bootstrap Confidence Intervals\n\n", sep = "")
    cat(sprintf("%-12s %10s %10s\n", "Method", "Lower", "Upper"))
    methods_display <- paste0(toupper(substr(ci_result$Method, 1, 1)),
                              substring(ci_result$Method, 2))
    cat(sprintf("%-12s %10.4f %10.4f\n", methods_display,
                ci_result$Lower, ci_result$Upper), sep = "")
  }

  # ============================================================
  # Create histogram information
  # ============================================================
  
  # Flag individual simulated outcomes, not histogram midpoints.
  if (plot) {
  .plot_simulation(p_random, extreme, p_hat, p_value,
    "Simulation-Based One-Proportion Test", "Simulated Sample Proportion",
    null_value = p0, alternative = alternative, proportion_plot = TRUE)
  }


  # ============================================================
  # Return results
  # ============================================================
  
  invisible(
    list(
      
      # Sample information
      n = n,
      
      success = success,
      
      successes = successes,
      
      failures = failures,
      
      # Observed proportion
      p_hat = p_hat,
      
      # Null proportion
      p0 = p0,
      
      # Alternative
      alternative = alternative,
      
      # P-value
      p_value = p_value,
      ci = ci_result,
      conf.level = if (ci) conf.level else NULL,
      ci.method = if (ci) ci.method else NULL,
      ci_bootstrap = ci_bootstrap,
      extreme_count = extreme_count,
      reps = reps,
      
      # Randomization distribution
      simulated_statistics = p_random
      
    )
  )
}



# One-sample mean: null-centered bootstrap test


sim.one.mean <- function(
    x,
    mu0,
    alternative = "two.sided",
    reps = 1000,
    plot = FALSE,
    ci = FALSE,
    conf.level = 0.95,
    ci.method = c("percentile", "basic", "normal")
) {
  
  if (!is.logical(plot) || length(plot) != 1L || is.na(plot)) {
    stop("plot must be TRUE or FALSE.")
  }
  alternative <- .check_alternative(alternative)
  reps <- .check_reps(reps)
  .check_ci_options(ci, conf.level, ci.method)

  # ============================================================
  # Remove missing values
  # ============================================================
  
  x <- na.omit(x)
  
  
  # ============================================================
  # Check inputs
  # ============================================================
  
  if (!is.numeric(x)) {
    stop("x must be a numeric variable.")
  }
  
  if (length(x) < 2) {
    stop(
      "x must contain at least two non-missing observations."
    )
  }
  
  if (!is.numeric(mu0) ||
      length(mu0) != 1 ||
      !is.finite(mu0)) {
    
    stop("mu0 must be one finite numeric value.")
  }
  
  if (!alternative %in%
      c("less", "greater", "two.sided")) {
    
    stop(
      "alternative must be 'less', 'greater', or 'two.sided'."
    )
  }
  
  if (!is.numeric(reps) ||
      length(reps) != 1 ||
      !is.finite(reps) ||
      reps < 2 ||
       reps != floor(reps)) {
    
    stop("reps must be an integer greater than 1.")
  }
  
  reps <- as.integer(reps)
  
  
  # ============================================================
  if (any(!is.finite(x))) {
    stop("x must contain only finite numeric values after removing missing values.")
  }
  if (sd(x) == 0) {
    warning("The observations have zero sample variance; the test is degenerate.")
  }

  # Observed sample statistics
  # ============================================================
  
  n <- length(x)
  
  xbar <- mean(x)
  
  
  # ============================================================
  # Shift the sample to satisfy H0
  # ============================================================
  
  # Shift every observation by the same amount so that
  # the shifted sample has mean exactly equal to mu0.
  
  x_null <- x - xbar + mu0
  
  
  # ============================================================
  # Generate the randomization distribution
  # ============================================================
  
  # Following the StatKey-style approach:
  #
  # 1. Start with the shifted sample under H0.
  # 2. Resample n observations WITH replacement.
  # 3. Calculate the sample mean.
  # 4. Repeat many times.
  
  mean_random <- replicate(
    reps,
    {
      
      x_random <- sample(
        x_null,
        size = n,
        replace = TRUE
      )
      
      mean(x_random)
    }
  )
  
  
  # ============================================================
  # Randomization p-value
  # ============================================================
  
  # ============================================================
  # Randomization p-value
  # ============================================================
  
  extreme <- .is_extreme(mean_random, xbar, mu0, alternative)
  
  extreme_count <- sum(extreme)
  
  p_value <- (extreme_count + 1) / (reps + 1)
  
  
  # ============================================================
  # Use identical comparisons for p-values and histogram coloring.
  extreme <- .is_extreme(mean_random, xbar, mu0, alternative)
  extreme_count <- sum(extreme)
  p_value <- (extreme_count + 1) / (reps + 1)

  # Display results
  # ============================================================
  
  cat("\nSimulation-Based One-Mean Test\n\n")
  display <- function(label, value) {
    cat(sprintf("%-28s %s\n", paste0(label, ":"), value))
  }
  display("Sample size", n)
  display("Observed sample mean", sprintf("%.4f", xbar))
  display("Hypothesized mean", sprintf("%.4f", mu0))
  operator <- switch(alternative, less = "<", greater = ">", two.sided = "!=")
  cat("\nH0: mu = ", mu0, "\nHa: mu ", operator, " ", mu0, "\n\n", sep = "")
  display("Number of simulations", reps)
  display("Extreme outcomes", extreme_count)
  display("Simulation p-value", if (p_value < 0.0001) {
    formatC(p_value, format = "e", digits = 4)
  } else sprintf("%.4f", p_value))

  # ============================================================
  # Optional confidence interval: bootstrap the observed data, not H0.
  # This does not alter the null simulation or its p-value.
  # ============================================================
  ci_result <- NULL
  ci_bootstrap <- NULL
  if (ci) {
  ci_bootstrap <- replicate(reps, mean(sample(x, size = n, replace = TRUE)))
    ci_result <- .bootstrap_interval(ci_bootstrap, conf.level, xbar, ci.method)
    cat("\n", format(100 * conf.level, trim = TRUE, scientific = FALSE),
        "% Bootstrap Confidence Intervals\n\n", sep = "")
    cat(sprintf("%-12s %10s %10s\n", "Method", "Lower", "Upper"))
    methods_display <- paste0(toupper(substr(ci_result$Method, 1, 1)),
                              substring(ci_result$Method, 2))
    cat(sprintf("%-12s %10.4f %10.4f\n", methods_display,
                ci_result$Lower, ci_result$Upper), sep = "")
  }

  # ============================================================
  # Create histogram information
  # ============================================================
  
  # Flag individual simulated outcomes, not histogram midpoints.
  if (plot) {
  .plot_simulation(mean_random, extreme, xbar, p_value,
    "Simulation-Based One-Mean Test", "Simulated Sample Mean",
    null_value = mu0, alternative = alternative)
  }


  # ============================================================
  # Return results
  # ============================================================
  
  invisible(
    list(
      
      # Sample information
      n = n,
      
      sample_mean = xbar,
      
      # Null value
      mu0 = mu0,
      
      # Alternative
      alternative = alternative,
      
      # P-value
      p_value = p_value,
      ci = ci_result,
      conf.level = if (ci) conf.level else NULL,
      ci.method = if (ci) ci.method else NULL,
      ci_bootstrap = ci_bootstrap,
      extreme_count = extreme_count,
      reps = reps,
      
      # Data shifted under H0
      x_null = x_null,
      
      # Randomization distribution
      simulated_statistics = mean_random
      
    )
  )
}




# Two-sample proportion permutation test

# ============================================================
# Randomization test for two population proportions
# ============================================================

sim.two.prop <- function(
    x,
    group,
    success = NULL,
    group1 = NULL,
    group2 = NULL,
    alternative = "two.sided",
    reps = 1000,
    plot = FALSE,
    ci = FALSE,
    conf.level = 0.95,
    ci.method = c("percentile", "basic", "normal")
) {
  
  if (!is.logical(plot) || length(plot) != 1L || is.na(plot)) {
    stop("plot must be TRUE or FALSE.")
  }
  alternative <- .check_alternative(alternative)
  reps <- .check_reps(reps)
  .check_ci_options(ci, conf.level, ci.method)
  if (!is.null(group1)) group1 <- .check_scalar_label(group1, "group1")
  if (!is.null(group2)) group2 <- .check_scalar_label(group2, "group2")

  # ============================================================
  # Check inputs
  # ============================================================
  
  if (missing(x)) {
    stop("You must provide the response variable using x.")
  }
  
  if (missing(group)) {
    stop("You must provide the grouping variable using group.")
  }
  
  if (length(x) != length(group)) {
    stop("x and group must have the same length.")
  }
  

  
  if (!alternative %in% c(
    "less",
    "greater",
    "two.sided"
  )) {
    
    stop(
      "alternative must be 'less', 'greater', or 'two.sided'."
    )
  }
  
  if (
    !is.numeric(reps) ||
    length(reps) != 1 ||
    !is.finite(reps) ||
    reps < 2 ||
    reps != floor(reps)
  ) {
    
    stop(
      "reps must be an integer greater than 1."
    )
  }
  
  reps <- as.integer(reps)
  
  
  # ============================================================
  # Remove missing values
  # ============================================================
  
  complete_cases <- complete.cases(
    x,
    group
  )
  
  x <- x[complete_cases]
  group <- group[complete_cases]
  
  if (length(x) == 0) {
    stop("No complete observations remain after removing missing values.")
  }
  
  
  # ============================================================
  # Check response variable
  # ============================================================
  
  response_values <- unique(
    as.character(x)
  )
  
  if (length(response_values) > 2) {
    
    stop(
      paste0(
        "The response variable must contain at most two categories. ",
        "The available values are: ",
        paste(
          response_values,
          collapse = ", "
        )
      )
    )
  }
  
  success <- .resolve_success(x, success)

  # ============================================================
  # Convert response to 0/1
  # ============================================================
  
  # Success category becomes 1
  # Other category becomes 0
  
  response <- as.integer(
    as.character(x) == as.character(success)
  )
  
  
  # ============================================================
  # Check grouping variable
  # ============================================================
  
  group <- droplevels(
    factor(group)
  )
  
  available_groups <- levels(group)
  
  if (length(available_groups) != 2) {
    
    stop(
      paste0(
        "The grouping variable must contain exactly two groups. ",
        "The available groups are: ",
        paste(
          available_groups,
          collapse = ", "
        )
      )
    )
  }
  
  
  # ============================================================
  # Determine group order
  # ============================================================
  
  if (
    is.null(group1) &&
    is.null(group2)
  ) {
    
    group1 <- available_groups[1]
    group2 <- available_groups[2]
    
  } else if (
    is.null(group1) ||
    is.null(group2)
  ) {
    
    stop(
      "Specify both group1 and group2, or leave both as NULL."
    )
    
  } else {
    
    group1 <- as.character(group1)
    group2 <- as.character(group2)
    
    if (group1 == group2) {
      stop("group1 and group2 must be different.")
    }
    
    if (!group1 %in% available_groups) {
      
      stop(
        paste0(
          "The group '",
          group1,
          "' was not found."
        )
      )
    }
    
    if (!group2 %in% available_groups) {
      
      stop(
        paste0(
          "The group '",
          group2,
          "' was not found."
        )
      )
    }
  }
  
  
  # Reorder the grouping variable so the statistic is:
  #
  # p-hat group1 - p-hat group2
  
  group <- factor(
    group,
    levels = c(
      group1,
      group2
    )
  )
  
  
  # ============================================================
  # Separate the two groups
  # ============================================================
  
  response1 <- response[
    group == group1
  ]
  
  response2 <- response[
    group == group2
  ]
  
  n1 <- length(response1)
  n2 <- length(response2)
  
  if (n1 < 2 || n2 < 2) {
    
    stop(
      "Each group must contain at least two observations."
    )
  }
  
  
  # ============================================================
  # Observed sample statistics
  # ============================================================
  
  successes1 <- sum(response1)
  successes2 <- sum(response2)
  
  failures1 <- n1 - successes1
  failures2 <- n2 - successes2
  
  p_hat1 <- mean(response1)
  p_hat2 <- mean(response2)
  
  observed_difference <- p_hat1 - p_hat2
  
  
  # ============================================================
  # Pool observed outcomes
  # ============================================================
  
  # Under H0:
  #
  # p1 = p2
  #
  # The observed successes and failures are randomly
  # reallocated between the two groups.
  
  pooled_response <- c(
    response1,
    response2
  )
  
  total_n <- n1 + n2
  
  
  # ============================================================
  # Generate randomization distribution
  # ============================================================
  
  difference_random <- replicate(
    reps,
    {
      
      shuffled_response <- sample(
        pooled_response,
        size = total_n,
        replace = FALSE
      )
      
      random_group1 <- shuffled_response[
        seq_len(n1)
      ]
      
      random_group2 <- shuffled_response[
        (n1 + 1):total_n
      ]
      
      mean(random_group1) -
        mean(random_group2)
    }
  )
  
  
  # ============================================================
  # Calculate randomization p-value
  # ============================================================
  
  if (alternative == "less") {
    
    # H0: p1 - p2 = 0
    # Ha: p1 - p2 < 0
    
    lower_cutoff <- observed_difference
    upper_cutoff <- NA_real_
    
    extreme_count <- sum(
      difference_random <= observed_difference
    )
    
  } else if (alternative == "greater") {
    
    # H0: p1 - p2 = 0
    # Ha: p1 - p2 > 0
    
    lower_cutoff <- NA_real_
    upper_cutoff <- observed_difference
    
    extreme_count <- sum(
      difference_random >= observed_difference
    )
    
  } else {
    
    # H0: p1 - p2 = 0
    # Ha: p1 - p2 != 0
    
    distance <- abs(
      observed_difference
    )
    
    lower_cutoff <- -distance
    upper_cutoff <- distance
    
    extreme_count <- sum(
      difference_random <= lower_cutoff |
        difference_random >= upper_cutoff
    )
  }
  
  p_value <- (
    extreme_count + 1
  ) / (
    reps + 1
  )
  
  
  # ============================================================
  # Use identical comparisons for p-values and histogram coloring.
  extreme <- .is_extreme(difference_random, observed_difference, 0, alternative)
  extreme_count <- sum(extreme)
  p_value <- (extreme_count + 1) / (reps + 1)

  # Display results
  # ============================================================
  
  cat("\nSimulation-Based Two-Proportion Test\n\n")
  difference_label <- paste0("Observed difference (", group1, " - ", group2, ")")
  label_width <- max(28L, nchar(difference_label, type = "width") + 1L)
  display <- function(label, value) {
    cat(sprintf("%-*s %s\n", label_width, paste0(label, ":"), value))
  }
  display("Success category", as.character(success))
  cat("\nGroup 1: ", group1, "\n", sep = "")
  display("Sample size", n1)
  display("Number of successes", successes1)
  display("Number of failures", failures1)
  display("Sample proportion", sprintf("%.4f", p_hat1))
  cat("\nGroup 2: ", group2, "\n", sep = "")
  display("Sample size", n2)
  display("Number of successes", successes2)
  display("Number of failures", failures2)
  display("Sample proportion", sprintf("%.4f", p_hat2))
  cat("\n")
  display(difference_label, sprintf("%.4f", observed_difference))
  operator <- switch(alternative, less = "<", greater = ">", two.sided = "!=")
  contrast <- paste0("p_", group1, " - p_", group2)
  cat("\nH0: ", contrast, " = 0\nHa: ", contrast, " ", operator, " 0\n\n", sep = "")
  display("Number of simulations", reps)
  display("Extreme outcomes", extreme_count)
  display("Simulation p-value", if (p_value < 0.0001) {
    formatC(p_value, format = "e", digits = 4)
  } else sprintf("%.4f", p_value))

  # ============================================================
  # Optional confidence interval: bootstrap the observed data, not H0.
  # This does not alter the null simulation or its p-value.
  # ============================================================
  ci_result <- NULL
  ci_bootstrap <- NULL
  if (ci) {
  ci_bootstrap <- stats::rbinom(reps, n1, p_hat1) / n1 -
    stats::rbinom(reps, n2, p_hat2) / n2
    ci_result <- .bootstrap_interval(ci_bootstrap, conf.level, observed_difference, ci.method)
    ci_result$Lower <- pmax(-1, pmin(1, ci_result$Lower))
    ci_result$Upper <- pmax(-1, pmin(1, ci_result$Upper))
    cat("\n", format(100 * conf.level, trim = TRUE, scientific = FALSE),
        "% Bootstrap Confidence Intervals\n\n", sep = "")
    cat(sprintf("%-12s %10s %10s\n", "Method", "Lower", "Upper"))
    methods_display <- paste0(toupper(substr(ci_result$Method, 1, 1)),
                              substring(ci_result$Method, 2))
    cat(sprintf("%-12s %10.4f %10.4f\n", methods_display,
                ci_result$Lower, ci_result$Upper), sep = "")
  }

  # ============================================================
  # Create histogram information
  # ============================================================
  
  # Flag individual simulated outcomes, not histogram midpoints.
  if (plot) {
  .plot_simulation(difference_random, extreme, observed_difference, p_value,
    "Simulation-Based Two-Proportion Test", "Simulated Difference in Proportions",
    null_value = 0, alternative = alternative)
  }


  # ============================================================
  # Return results
  # ============================================================
  
  invisible(
    list(
      
      success = success,
      
      group1 = group1,
      group2 = group2,
      
      n1 = n1,
      successes1 = successes1,
      failures1 = failures1,
      p_hat1 = p_hat1,
      
      n2 = n2,
      successes2 = successes2,
      failures2 = failures2,
      p_hat2 = p_hat2,
      
      observed_difference = observed_difference,
      
      alternative = alternative,
      
      lower_cutoff = lower_cutoff,
      upper_cutoff = upper_cutoff,
      
      extreme_count = extreme_count,
      reps = reps,
      p_value = p_value,
      ci = ci_result,
      conf.level = if (ci) conf.level else NULL,
      ci.method = if (ci) ci.method else NULL,
      ci_bootstrap = ci_bootstrap,
      
      simulated_statistics = difference_random
    )
  )
}

# ============================================================
# Randomization test for two population means
# ============================================================

sim.two.mean <- function(
    x,
    group,
    group1 = NULL,
    group2 = NULL,
    alternative = "two.sided",
    reps = 1000,
    plot = FALSE,
    ci = FALSE,
    conf.level = 0.95,
    ci.method = c("percentile", "basic", "normal")
) {
  
  if (!is.logical(plot) || length(plot) != 1L || is.na(plot)) {
    stop("plot must be TRUE or FALSE.")
  }
  alternative <- .check_alternative(alternative)
  reps <- .check_reps(reps)
  .check_ci_options(ci, conf.level, ci.method)
  if (!is.null(group1)) group1 <- .check_scalar_label(group1, "group1")
  if (!is.null(group2)) group2 <- .check_scalar_label(group2, "group2")

  # ============================================================
  # Check inputs
  # ============================================================
  
  if (missing(x)) {
    stop("You must provide the numeric response variable using x.")
  }
  
  if (missing(group)) {
    stop("You must provide the grouping variable using group.")
  }
  
  if (!is.numeric(x)) {
    stop("x must be a numeric variable.")
  }
  
  if (length(x) != length(group)) {
    stop("x and group must have the same length.")
  }
  
  if (!alternative %in% c(
    "less",
    "greater",
    "two.sided"
  )) {
    
    stop(
      "alternative must be 'less', 'greater', or 'two.sided'."
    )
  }
  
  if (
    !is.numeric(reps) ||
    length(reps) != 1 ||
    !is.finite(reps) ||
    reps < 2 ||
    reps != floor(reps)
  ) {
    
    stop("reps must be an integer greater than 1.")
  }
  
  reps <- as.integer(reps)
  
  
  # ============================================================
  # Remove missing values
  # ============================================================
  
  complete_cases <- complete.cases(
    x,
    group
  )
  
  x <- x[complete_cases]
  group <- group[complete_cases]
  
  if (length(x) == 0) {
    
    stop(
      "No complete observations remain after removing missing values."
    )
  }
  
  
  # ============================================================
  if (any(!is.finite(x))) {
    stop("x must contain only finite numeric values after removing missing values.")
  }
  if (sd(x) == 0) {
    warning("The observations have zero sample variance; the test is degenerate.")
  }

  # Check grouping variable
  # ============================================================
  
  group <- droplevels(
    factor(group)
  )
  
  available_groups <- levels(group)
  
  if (length(available_groups) != 2) {
    
    stop(
      paste0(
        "The grouping variable must contain exactly two groups. ",
        "The available groups are: ",
        paste(
          available_groups,
          collapse = ", "
        )
      )
    )
  }
  
  
  # ============================================================
  # Determine group order
  # ============================================================
  
  if (
    is.null(group1) &&
    is.null(group2)
  ) {
    
    group1 <- available_groups[1]
    group2 <- available_groups[2]
    
  } else if (
    is.null(group1) ||
    is.null(group2)
  ) {
    
    stop(
      "Specify both group1 and group2, or leave both as NULL."
    )
    
  } else {
    
    group1 <- as.character(group1)
    group2 <- as.character(group2)
    
    if (group1 == group2) {
      stop("group1 and group2 must be different.")
    }
    
    if (!group1 %in% available_groups) {
      
      stop(
        paste0(
          "The group '",
          group1,
          "' was not found. Available groups are: ",
          paste(
            available_groups,
            collapse = ", "
          )
        )
      )
    }
    
    if (!group2 %in% available_groups) {
      
      stop(
        paste0(
          "The group '",
          group2,
          "' was not found. Available groups are: ",
          paste(
            available_groups,
            collapse = ", "
          )
        )
      )
    }
  }
  
  
  # Reorder the grouping variable so that the statistic is:
  #
  # mean of group1 - mean of group2
  
  group <- factor(
    group,
    levels = c(
      group1,
      group2
    )
  )
  
  
  # ============================================================
  # Separate the two groups
  # ============================================================
  
  x1 <- x[
    group == group1
  ]
  
  x2 <- x[
    group == group2
  ]
  
  n1 <- length(x1)
  n2 <- length(x2)
  
  if (n1 < 2 || n2 < 2) {
    
    stop(
      "Each group must contain at least two observations."
    )
  }
  
  
  # ============================================================
  # Observed sample statistics
  # ============================================================
  
  mean1 <- mean(x1)
  mean2 <- mean(x2)
  
  sd1 <- sd(x1)
  sd2 <- sd(x2)
  
  observed_difference <- mean1 - mean2
  
  
  # ============================================================
  # Pool all observations
  # ============================================================
  
  # Under H0:
  #
  # mu1 - mu2 = 0
  #
  # The group labels are exchangeable. Therefore, the observed
  # values can be randomly reallocated between the two groups.
  
  pooled_data <- c(
    x1,
    x2
  )
  
  total_n <- n1 + n2
  
  
  # ============================================================
  # Generate randomization distribution
  # ============================================================
  
  # Randomly reallocate the observations between the groups
  # WITHOUT replacement while preserving n1 and n2.
  
  difference_random <- replicate(
    reps,
    {
      
      shuffled_data <- sample(
        pooled_data,
        size = total_n,
        replace = FALSE
      )
      
      random_group1 <- shuffled_data[
        seq_len(n1)
      ]
      
      random_group2 <- shuffled_data[
        (n1 + 1):total_n
      ]
      
      mean(random_group1) -
        mean(random_group2)
    }
  )
  
  
  # ============================================================
  # Calculate randomization p-value
  # ============================================================
  
  if (alternative == "less") {
    
    # H0: mu1 - mu2 = 0
    # Ha: mu1 - mu2 < 0
    
    lower_cutoff <- observed_difference
    upper_cutoff <- NA_real_
    
    extreme_count <- sum(
      difference_random <= observed_difference
    )
    
  } else if (alternative == "greater") {
    
    # H0: mu1 - mu2 = 0
    # Ha: mu1 - mu2 > 0
    
    lower_cutoff <- NA_real_
    upper_cutoff <- observed_difference
    
    extreme_count <- sum(
      difference_random >= observed_difference
    )
    
  } else {
    
    # H0: mu1 - mu2 = 0
    # Ha: mu1 - mu2 != 0
    
    distance <- abs(
      observed_difference
    )
    
    lower_cutoff <- -distance
    upper_cutoff <- distance
    
    extreme_count <- sum(
      difference_random <= lower_cutoff |
        difference_random >= upper_cutoff
    )
  }
  
  # Add one to the numerator and denominator to avoid
  # obtaining a p-value of exactly zero.
  
  p_value <- (
    extreme_count + 1
  ) / (
    reps + 1
  )
  
  
  # ============================================================
  # Use identical comparisons for p-values and histogram coloring.
  extreme <- .is_extreme(difference_random, observed_difference, 0, alternative)
  extreme_count <- sum(extreme)
  p_value <- (extreme_count + 1) / (reps + 1)

  # Display results
  # ============================================================
  
  cat("\nSimulation-Based Two-Mean Test\n\n")
  difference_label <- paste0("Observed difference (", group1, " - ", group2, ")")
  label_width <- max(28L, nchar(difference_label, type = "width") + 1L)
  display <- function(label, value) {
    cat(sprintf("%-*s %s\n", label_width, paste0(label, ":"), value))
  }
  cat("Group 1: ", group1, "\n", sep = "")
  display("Sample size", n1)
  display("Sample mean", sprintf("%.4f", mean1))
  display("Sample standard deviation", sprintf("%.4f", sd1))
  cat("\nGroup 2: ", group2, "\n", sep = "")
  display("Sample size", n2)
  display("Sample mean", sprintf("%.4f", mean2))
  display("Sample standard deviation", sprintf("%.4f", sd2))
  cat("\n")
  display(difference_label, sprintf("%.4f", observed_difference))
  operator <- switch(alternative, less = "<", greater = ">", two.sided = "!=")
  contrast <- paste0("mu_", group1, " - mu_", group2)
  cat("\nH0: ", contrast, " = 0\nHa: ", contrast, " ", operator, " 0\n\n", sep = "")
  display("Number of simulations", reps)
  display("Extreme outcomes", extreme_count)
  display("Simulation p-value", if (p_value < 0.0001) {
    formatC(p_value, format = "e", digits = 4)
  } else sprintf("%.4f", p_value))

  # ============================================================
  # Optional confidence interval: bootstrap the observed data, not H0.
  # This does not alter the null simulation or its p-value.
  # ============================================================
  ci_result <- NULL
  ci_bootstrap <- NULL
  if (ci) {
    if (sd1 == 0 && sd2 == 0) {
      warning("Both groups have zero sample variance; the bootstrap confidence intervals are degenerate.")
    }
  ci_bootstrap <- replicate(reps,
    mean(sample(x1, size = n1, replace = TRUE)) -
    mean(sample(x2, size = n2, replace = TRUE)))
    ci_result <- .bootstrap_interval(ci_bootstrap, conf.level, observed_difference, ci.method)
    cat("\n", format(100 * conf.level, trim = TRUE, scientific = FALSE),
        "% Bootstrap Confidence Intervals\n\n", sep = "")
    cat(sprintf("%-12s %10s %10s\n", "Method", "Lower", "Upper"))
    methods_display <- paste0(toupper(substr(ci_result$Method, 1, 1)),
                              substring(ci_result$Method, 2))
    cat(sprintf("%-12s %10.4f %10.4f\n", methods_display,
                ci_result$Lower, ci_result$Upper), sep = "")
  }

  # ============================================================
  # Create histogram information
  # ============================================================
  
  # Flag individual simulated outcomes, not histogram midpoints.
  if (plot) {
  .plot_simulation(difference_random, extreme, observed_difference, p_value,
    "Simulation-Based Two-Mean Test", "Simulated Difference in Means",
    null_value = 0, alternative = alternative)
  }


  # ============================================================
  # Return results
  # ============================================================
  
  invisible(
    list(
      
      group1 = group1,
      group2 = group2,
      
      n1 = n1,
      n2 = n2,
      
      mean1 = mean1,
      mean2 = mean2,
      
      sd1 = sd1,
      sd2 = sd2,
      
      observed_difference = observed_difference,
      
      alternative = alternative,
      
      lower_cutoff = lower_cutoff,
      upper_cutoff = upper_cutoff,
      
      extreme_count = extreme_count,
      reps = reps,
      p_value = p_value,
      ci = ci_result,
      conf.level = if (ci) conf.level else NULL,
      ci.method = if (ci) ci.method else NULL,
      ci_bootstrap = ci_bootstrap,
      
      simulated_statistics = difference_random
    )
  )
}

# ------------------------------------------------------------
# Standalone bootstrap confidence intervals (no null hypothesis)
# ------------------------------------------------------------
# These functions resample the observed data, NOT a null distribution.
# For proportions, basic and normal intervals are clipped to the
# parameter's possible range; clipping is not a coverage guarantee.

.bootstrap_ci_result <- function(observed, boot, conf.level, ci.method,
                                 parameter, bounds = NULL) {
  interval <- .bootstrap_interval(boot, conf.level, observed, ci.method)
  if (!is.null(bounds)) {
    interval$Lower <- pmax(bounds[1], pmin(bounds[2], interval$Lower))
    interval$Upper <- pmax(bounds[1], pmin(bounds[2], interval$Upper))
  }
  ans <- list(estimate = observed, ci = interval, conf.level = conf.level,
              ci.method = ci.method, ci_bootstrap = boot,
              reps = length(boot), parameter = parameter)
  class(ans) <- "bootstrap_ci_result"
  ans
}
#' @export
print.bootstrap_ci_result <- function(x, ...) {
  if (identical(x$parameter, "proportion") && !is.null(x$n)) {
    cat("Bootstrap Confidence Intervals for a Population Proportion\n\n")
    display <- function(label, value) cat(sprintf("%-29s%s\n", paste0(label, ":"), value))
    display("Sample size", x$n)
    display("Success category", x$success)
    display("Number of successes", x$successes)
    display("Number of failures", x$failures)
    display("Observed proportion", sprintf("%.4f", x$estimate))
    display("Number of bootstrap samples", x$reps)
    cat("\n", format(100 * x$conf.level, trim = TRUE, scientific = FALSE),
        "% Bootstrap Confidence Intervals\n\n", sep = "")
    cat(sprintf("%-12s %10s %10s\n", "Method", "Lower", "Upper"))
    methods_display <- paste0(toupper(substr(x$ci$Method, 1, 1)),
                              substring(x$ci$Method, 2))
    cat(sprintf("%-12s %10.4f %10.4f\n", methods_display,
                x$ci$Lower, x$ci$Upper), sep = "")
    return(invisible(x))
  }
  if (startsWith(x$parameter, "difference in proportions (") && !is.null(x$n1)) {
    cat("Bootstrap Confidence Intervals for a Difference in Population Proportions\n\n")
    difference_label <- paste0("Observed difference (", x$group1, " - ", x$group2, ")")
    width <- max(28L, nchar(difference_label, type = "width") + 1L)
    display <- function(label, value) cat(sprintf("%-*s %s\n", width, paste0(label, ":"), value))
    display("Success category", x$success)
    for (i in 1:2) {
      cat("\nGroup ", i, ": ", x[[paste0("group", i)]], "\n", sep = "")
      display("Sample size", x[[paste0("n", i)]])
      display("Number of successes", x[[paste0("successes", i)]])
      display("Number of failures", x[[paste0("failures", i)]])
      display("Sample proportion", sprintf("%.4f", x[[paste0("p_hat", i)]]))
    }
    cat("\n")
    display(difference_label, sprintf("%.4f", x$estimate))
    display("Number of bootstrap samples", x$reps)
    cat("\n", format(100 * x$conf.level, trim = TRUE, scientific = FALSE),
        "% Bootstrap Confidence Intervals\n\n", sep = "")
    cat(sprintf("%-12s %10s %10s\n", "Method", "Lower", "Upper"))
    methods_display <- paste0(toupper(substr(x$ci$Method, 1, 1)), substring(x$ci$Method, 2))
    cat(sprintf("%-12s %10.4f %10.4f\n", methods_display, x$ci$Lower, x$ci$Upper), sep = "")
    return(invisible(x))
  }
  if (identical(x$parameter, "mean") && !is.null(x$n)) {
    cat("Bootstrap Confidence Intervals for a Population Mean\n\n")
    display <- function(label, value) cat(sprintf("%-29s%s\n", paste0(label, ":"), value))
    display("Sample size", x$n)
    display("Observed sample mean", sprintf("%.4f", x$estimate))
    display("Sample standard deviation", sprintf("%.4f", x$sd))
    display("Number of bootstrap samples", x$reps)
    cat("\n", format(100 * x$conf.level, trim = TRUE, scientific = FALSE),
        "% Bootstrap Confidence Intervals\n\n", sep = "")
    cat(sprintf("%-12s %10s %10s\n", "Method", "Lower", "Upper"))
    methods_display <- paste0(toupper(substr(x$ci$Method, 1, 1)), substring(x$ci$Method, 2))
    cat(sprintf("%-12s %10.4f %10.4f\n", methods_display, x$ci$Lower, x$ci$Upper), sep = "")
    return(invisible(x))
  }
  if (startsWith(x$parameter, "difference in means (") && !is.null(x$n1)) {
    cat("Bootstrap Confidence Intervals for a Difference in Population Means\n\n")
    difference_label <- paste0("Observed difference (", x$group1, " - ", x$group2, ")")
    width <- max(28L, nchar(difference_label, type = "width") + 1L)
    display <- function(label, value) cat(sprintf("%-*s %s\n", width, paste0(label, ":"), value))
    for (i in 1:2) {
      cat(if (i == 1L) "Group " else "\nGroup ", i, ": ", x[[paste0("group", i)]], "\n", sep = "")
      display("Sample size", x[[paste0("n", i)]])
      display("Sample mean", sprintf("%.4f", x[[paste0("mean", i)]]))
      display("Sample standard deviation", sprintf("%.4f", x[[paste0("sd", i)]]))
    }
    cat("\n")
    display(difference_label, sprintf("%.4f", x$estimate))
    display("Number of bootstrap samples", x$reps)
    cat("\n", format(100 * x$conf.level, trim = TRUE, scientific = FALSE),
        "% Bootstrap Confidence Intervals\n\n", sep = "")
    cat(sprintf("%-12s %10s %10s\n", "Method", "Lower", "Upper"))
    methods_display <- paste0(toupper(substr(x$ci$Method, 1, 1)), substring(x$ci$Method, 2))
    cat(sprintf("%-12s %10.4f %10.4f\n", methods_display, x$ci$Lower, x$ci$Upper), sep = "")
    return(invisible(x))
  }
  cat(sprintf("%g%% bootstrap confidence intervals for %s\n",
              100 * x$conf.level, x$parameter))
  cat(sprintf("Estimate: %.4f\n", x$estimate))
  print(x$ci, row.names = FALSE)
  invisible(x)
}

boot.one.prop <- function(x, success = NULL, reps = 1000,
                                  conf.level = 0.95,
                                  ci.method = c("percentile", "basic", "normal")) {
  ci.method <- unique(ci.method)
  reps <- .check_reps(reps)
  .check_ci_options(TRUE, conf.level, ci.method)
  if (!is.atomic(x) || is.list(x) || is.complex(x))
    stop("x must be an atomic categorical or numeric vector.")
  x <- x[!is.na(x)]
  if (length(x) < 2L) stop("x must have at least two non-missing observations.")
  if (length(unique(as.character(x))) > 2L)
    stop("x must contain at most two observed categories.")
  success <- .resolve_success(x, success)
  y <- as.character(x) == success
  estimate <- mean(y)
  boot <- stats::rbinom(reps, size = length(y), prob = estimate) / length(y)
  ans <- .bootstrap_ci_result(estimate, boot, conf.level, ci.method, "proportion", c(0,1))
  ans$n <- length(y)
  ans$success <- success
  ans$successes <- sum(y)
  ans$failures <- sum(!y)
  ans
}

boot.one.mean <- function(x, reps = 1000, conf.level = 0.95,
                                  ci.method = c("percentile", "basic", "normal")) {
  ci.method <- unique(ci.method)
  reps <- .check_reps(reps)
  .check_ci_options(TRUE, conf.level, ci.method)
  if (!is.numeric(x) || is.complex(x)) stop("x must be numeric.")
  x <- x[!is.na(x)]
  if (length(x) < 2L || any(!is.finite(x)))
    stop("x must have at least two finite non-missing observations.")
  estimate <- mean(x)
  boot <- replicate(reps, mean(sample(x, length(x), replace = TRUE)))
  ans <- .bootstrap_ci_result(estimate, boot, conf.level, ci.method, "mean")
  ans$n <- length(x)
  ans$sd <- stats::sd(x)
  ans
}

.bootstrap_groups <- function(x, group, group1, group2) {
  if (length(x) != length(group)) stop("x and group must have equal lengths.")
  keep <- !is.na(x) & !is.na(group)
  x <- x[keep]
  group <- as.character(group[keep])
  lev <- unique(group)
  if (length(lev) != 2L) stop("group must contain exactly two non-missing groups.")
  if (is.null(group1)) group1 <- lev[1]
  if (is.null(group2)) group2 <- lev[lev != group1][1]
  group1 <- .check_scalar_label(group1, "group1")
  group2 <- .check_scalar_label(group2, "group2")
  if (group1 == group2 || !all(c(group1, group2) %in% lev))
    stop("group1 and group2 must be different existing groups.")
  a <- x[group == group1]
  b <- x[group == group2]
  if (length(a) < 2L || length(b) < 2L)
    stop("Each group must have at least two observations.")
  list(a = a, b = b, group1 = group1, group2 = group2)
}

boot.two.prop <- function(x, group, success = NULL, group1 = NULL,
                                  group2 = NULL, reps = 1000,
                                  conf.level = 0.95,
                                  ci.method = c("percentile", "basic", "normal")) {
  ci.method <- unique(ci.method)
  reps <- .check_reps(reps)
  .check_ci_options(TRUE, conf.level, ci.method)
  if (!is.atomic(x) || is.list(x) || is.complex(x))
    stop("x must be an atomic categorical or numeric vector.")
  if (length(x) != length(group)) stop("x and group must have equal lengths.")
  if (!is.atomic(group) || !is.null(dim(group))) stop("group must be a categorical vector.")
  keep <- !is.na(x) & !is.na(group)
  x <- x[keep]
  group <- droplevels(factor(group[keep]))
  if (length(unique(as.character(x))) > 2L)
    stop("x must contain at most two observed categories.")
  if (nlevels(group) != 2L) stop("group must contain exactly two non-missing groups.")
  if (xor(is.null(group1), is.null(group2)))
    stop("Specify both group1 and group2, or leave both as NULL.")
  if (is.null(group1)) {
    group1 <- levels(group)[1L]
    group2 <- levels(group)[2L]
  }
  g <- .bootstrap_groups(x, group, group1, group2)
  success <- .resolve_success(x, success)
  y1 <- as.character(g$a) == success
  y2 <- as.character(g$b) == success
  p1 <- mean(y1)
  p2 <- mean(y2)
  estimate <- p1 - p2
  boot <- stats::rbinom(reps, length(y1), p1) / length(y1) -
          stats::rbinom(reps, length(y2), p2) / length(y2)
  ans <- .bootstrap_ci_result(estimate, boot, conf.level, ci.method,
                       paste0("difference in proportions (",g$group1," - ",g$group2,")"), c(-1,1))
  ans$success <- success
  ans$group1 <- g$group1
  ans$group2 <- g$group2
  ans$n1 <- length(y1)
  ans$successes1 <- sum(y1)
  ans$failures1 <- sum(!y1)
  ans$p_hat1 <- p1
  ans$n2 <- length(y2)
  ans$successes2 <- sum(y2)
  ans$failures2 <- sum(!y2)
  ans$p_hat2 <- p2
  ans
}

boot.two.mean <- function(x, group, group1 = NULL, group2 = NULL,
                                  reps = 1000, conf.level = 0.95,
                                  ci.method = c("percentile", "basic", "normal")) {
  ci.method <- unique(ci.method)
  reps <- .check_reps(reps)
  .check_ci_options(TRUE, conf.level, ci.method)
  if (!is.numeric(x) || is.complex(x)) stop("x must be numeric.")
  if (!is.null(dim(x))) stop("x must be a numeric vector.")
  if (length(x) != length(group)) stop("x and group must have equal lengths.")
  if (!is.atomic(group) || !is.null(dim(group))) stop("group must be a categorical vector.")
  keep <- !is.na(x) & !is.na(group)
  x <- x[keep]
  group <- droplevels(factor(group[keep]))
  if (nlevels(group) != 2L) stop("group must contain exactly two non-missing groups.")
  if (xor(is.null(group1), is.null(group2)))
    stop("Specify both group1 and group2, or leave both as NULL.")
  if (is.null(group1)) {
    group1 <- levels(group)[1L]
    group2 <- levels(group)[2L]
  }
  g <- .bootstrap_groups(x, group, group1, group2)
  if (any(!is.finite(c(g$a, g$b)))) stop("x must contain finite values.")
  estimate <- mean(g$a) - mean(g$b)
  boot <- replicate(reps,
    mean(sample(g$a, length(g$a), replace = TRUE)) -
    mean(sample(g$b, length(g$b), replace = TRUE)))
  ans <- .bootstrap_ci_result(estimate, boot, conf.level, ci.method,
                       paste0("difference in means (",g$group1," - ",g$group2,")"))
  ans$group1 <- g$group1
  ans$group2 <- g$group2
  ans$n1 <- length(g$a)
  ans$mean1 <- mean(g$a)
  ans$sd1 <- stats::sd(g$a)
  ans$n2 <- length(g$b)
  ans$mean2 <- mean(g$b)
  ans$sd2 <- stats::sd(g$b)
  ans
}
# ------------------------------------------------------------
# Simulation-based chi-square tests
# ------------------------------------------------------------
# The simulated p-value includes a +1 Monte Carlo correction.
# Chi-square tests always use the right tail.

.chisq_stat <- function(observed, expected) {
  sum((observed - expected)^2 / expected)
}

.chisq_result <- function(observed_stat, simulated, expected, observed,
                          test, plot) {
  extreme <- simulated >= observed_stat -
    64 * .Machine$double.eps * pmax(1, abs(simulated), abs(observed_stat))
  ans <- list(test = test, statistic = observed_stat,
              p_value = (sum(extreme) + 1) / (length(simulated) + 1),
              extreme_count = sum(extreme), reps = length(simulated),
              observed = observed, expected = expected,
              contributions = (observed - expected)^2 / expected,
              simulated_statistics = simulated)
  class(ans) <- "chisq_sim_result"
  if (plot) .plot_simulation(simulated, extreme, observed_stat, ans$p_value,
    if (identical(test, "Chi-square goodness-of-fit test"))
      "Simulation-Based Chi-Square Goodness-of-Fit Test"
    else "Simulation-Based Chi-Square Test of Independence",
    expression("Simulated " * chi^2 * " Statistic"))
  ans
}
#' @export
print.chisq_sim_result <- function(x, ...) {
  if (identical(x$test, "Chi-square goodness-of-fit test")) {
    cat("Simulation-Based Chi-Square Goodness-of-Fit Test\n\n")
    cat(sprintf("%-29s%d\n", "Sample size:", sum(x$observed)))
    cat(sprintf("%-29s%d\n\n", "Number of categories:", length(x$observed)))
    categories <- names(x$observed)
    if (is.null(categories)) categories <- as.character(seq_along(x$observed))
    width <- max(nchar(c("Category", categories), type = "width"), 12L)
    cat(sprintf("%-*s %12s %12s %14s\n", width, "Category", "Observed", "Expected", "Contribution"))
    for (i in seq_along(x$observed)) {
      cat(sprintf("%-*s %12.0f %12.4f %14.4f\n", width, categories[i],
                  x$observed[i], x$expected[i], x$contributions[i]))
    }
    cat("\nH0: All population category probabilities equal\n",
        "    their hypothesized values.\n",
        "Ha: At least one population category probability\n",
        "    differs from its hypothesized value.\n\n", sep = "")
    p_display <- if (x$p_value < 0.0001) {
      formatC(x$p_value, format = "e", digits = 4)
    } else {
      sprintf("%.4f", x$p_value)
    }
    cat(sprintf("%-29s%.4f\n", "Observed chi-square:", x$statistic))
    cat(sprintf("%-29s%d\n", "Number of simulations:", x$reps))
    cat(sprintf("%-29s%d\n", "Extreme outcomes:", x$extreme_count))
    cat(sprintf("%-29s%s\n", "Simulation p-value:", p_display))
    return(invisible(x))
  }
  cat("Simulation-Based Chi-Square Test of Independence\n\n")
  obs <- x$observed
  nr <- nrow(obs); nc <- ncol(obs)
  rows <- rownames(obs); cols <- colnames(obs)
  if (is.null(rows)) rows <- as.character(seq_len(nr))
  if (is.null(cols)) cols <- as.character(seq_len(nc))
  vars <- names(dimnames(obs))
  if (is.null(vars)) vars <- c("Row", "Column")
  vars[is.na(vars) | !nzchar(vars)] <- c("Row", "Column")[is.na(vars) | !nzchar(vars)]
  cat(sprintf("%-29s%.0f\n", "Sample size:", sum(obs)))
  cat(sprintf("%-29s%d\n", "Number of rows:", nr))
  cat(sprintf("%-29s%d\n\n", "Number of columns:", nc))
  left <- max(nchar(c(rows, vars[1], "  Contribution", "Total"), type = "width"))
  widths <- vapply(seq_len(nc), function(j) {
    max(10L, nchar(c(cols[j], sprintf("%.0f", c(obs[, j], sum(obs[, j]))),
                    sprintf("%.4f", c(x$expected[, j], x$contributions[, j]))), type = "width"))
  }, integer(1))
  total_width <- max(10L, nchar(sprintf("%.0f", sum(obs))))
  line <- function(label, values, total = "") {
    cat(sprintf("%-*s", left, label),
        paste(sprintf("%*s", widths, values), collapse = " "),
        sprintf("%*s", total_width, total), "\n", sep = " ")
  }
  cat(strrep(" ", left + 1L), vars[2], "\n", sep = "")
  line(vars[1], cols, "Total")
  for (i in seq_len(nr)) {
    cat("\n", rows[i], "\n", sep = "")
    line("  Observed", sprintf("%.0f", obs[i, ]), sprintf("%.0f", sum(obs[i, ])))
    line("  Expected", sprintf("%.4f", x$expected[i, ]))
    line("  Contribution", sprintf("%.4f", x$contributions[i, ]))
  }
  cat("\n")
  line("Total", sprintf("%.0f", colSums(obs)), sprintf("%.0f", sum(obs)))
  cat(sprintf("\nH0: %s and %s are independent.\n", vars[1], vars[2]))
  cat(sprintf("Ha: %s and %s are associated.\n\n", vars[1], vars[2]))
  p_display <- if (x$p_value < 0.0001) formatC(x$p_value, format = "e", digits = 4) else sprintf("%.4f", x$p_value)
  cat(sprintf("%-29s%.4f\n", "Observed chi-square:", x$statistic))
  cat(sprintf("%-29s%d\n", "Number of simulations:", x$reps))
  cat(sprintf("%-29s%d\n", "Extreme outcomes:", x$extreme_count))
  cat(sprintf("%-29s%s\n", "Simulation p-value:", p_display))
  invisible(x)
}

# Goodness-of-fit: observed category counts, hypothesized probabilities.
# If p0 is omitted, equal category probabilities are assumed.
sim.chisq.gof <- function(observed, p0 = NULL, reps = 1000, plot = FALSE) {
  reps <- .check_reps(reps)
  if (!is.logical(plot) || length(plot) != 1L || is.na(plot))
    stop("plot must be TRUE or FALSE.")
  if (!is.numeric(observed) || length(observed) < 2L ||
      anyNA(observed) || any(!is.finite(observed)) ||
      any(observed < 0) || any(observed != floor(observed)) ||
      sum(observed) == 0)
    stop("observed must contain at least two nonnegative integer counts with a positive total.")
  k <- length(observed)
  if (is.null(p0)) p0 <- rep(1 / k, k)
  if (!is.numeric(p0) || length(p0) != k || anyNA(p0) ||
      any(!is.finite(p0)) || any(p0 <= 0) ||
      abs(sum(p0) - 1) > 1e-8)
    stop("p0 must have one positive probability per category and sum to 1.")
  p0 <- p0 / sum(p0)
  n <- sum(observed)
  if (n > .Machine$integer.max) stop("Total count is too large.")
  expected <- n * p0
  names(expected) <- names(observed)
  stat <- .chisq_stat(observed, expected)
  sims <- rmultinom(reps, size = n, prob = p0)
  sim_stats <- colSums((sims - expected)^2 / expected)
  .chisq_result(stat, sim_stats, expected, observed,
                "Chi-square goodness-of-fit test", plot)
}

# Independence: two categorical vectors, or a contingency table.
# Permuting one variable preserves the observed row/column totals.
sim.chisq.ind <- function(x, y = NULL, reps = 1000, plot = FALSE) {
  reps <- .check_reps(reps)
  if (!is.logical(plot) || length(plot) != 1L || is.na(plot))
    stop("plot must be TRUE or FALSE.")
  if (is.null(y)) {
    if (!is.matrix(x) && !inherits(x, "table"))
      stop("Provide two categorical vectors, or a contingency table.")
    observed <- as.matrix(x)
    if (!is.numeric(observed) || anyNA(observed) ||
        any(!is.finite(observed)) || any(observed < 0) ||
        any(observed != floor(observed)))
      stop("Contingency table must contain nonnegative integer counts.")
    if (nrow(observed) < 2L || ncol(observed) < 2L)
      stop("The table must have at least two rows and two columns.")
    if (sum(observed) > .Machine$integer.max)
      stop("Total count is too large.")
    # Expand row and column labels in matching cell order.
    a <- rep(rep(seq_len(nrow(observed)), times = ncol(observed)),
             times = as.vector(observed))
    b <- rep(rep(seq_len(ncol(observed)), each = nrow(observed)),
             times = as.vector(observed))
  } else {
    if (length(x) != length(y)) stop("x and y must have equal lengths.")
    keep <- !is.na(x) & !is.na(y)
    a <- factor(x[keep]); b <- factor(y[keep])
    if (nlevels(a) < 2L || nlevels(b) < 2L)
      stop("Each variable must have at least two observed categories.")
    observed <- table(a, b, dnn = c("Row", "Column"))
    a <- as.integer(a); b <- as.integer(b)
  }
  if (any(rowSums(observed) == 0) || any(colSums(observed) == 0))
    stop("Every row and column must have a positive count.")
  n <- length(a)
  expected <- outer(rowSums(observed), colSums(observed)) / n
  dimnames(expected) <- dimnames(observed)
  stat <- .chisq_stat(observed, expected)
  nr <- nrow(observed); nc <- ncol(observed)
  sim_stats <- replicate(reps, {
    perm <- sample(b, size = n, replace = FALSE)
    counts <- matrix(tabulate(a + nr * (perm - 1L), nbins = nr * nc),
                     nrow = nr, ncol = nc)
    .chisq_stat(counts, expected)
  })
  .chisq_result(stat, sim_stats, expected, observed,
                "Chi-square test of independence", plot)
}


# -----------------------------------------------------------------------------
# Data-frame interfaces (also retain ordinary vector/table interfaces).
# Unquoted names are resolved in `data`; explicit data$column works as before.
# -----------------------------------------------------------------------------
.resolve_sim_column <- function(expr, data, caller) {
  if (!is.null(data)) {
    if (!is.data.frame(data)) stop("data must be a data.frame.")
    if (is.symbol(expr)) {
      column <- as.character(expr)
      if (column %in% names(data)) return(data[[column]])
      stop(sprintf("Column '%s' was not found in data.", column))
    }
    return(eval(expr, envir = data, enclos = caller))
  }
  eval(expr, envir = caller)
}

.original_sim.one.prop <- sim.one.prop
sim.one.prop <- function(x, success = NULL, p0, alternative = "two.sided", reps = 1000, plot = FALSE, ci = FALSE, conf.level = 0.95, ci.method = c("percentile", "basic", "normal"), data = NULL) {
  caller <- parent.frame()
  resolved_x <- .resolve_sim_column(substitute(x), data, caller)
  .original_sim.one.prop(x = resolved_x, success = success, p0 = p0, alternative = alternative, reps = reps, plot = plot, ci = ci, conf.level = conf.level, ci.method = ci.method)
}

.original_sim.one.mean <- sim.one.mean
sim.one.mean <- function(x, mu0, alternative = "two.sided", reps = 1000, plot = FALSE, ci = FALSE, conf.level = 0.95, ci.method = c("percentile", "basic", "normal"), data = NULL) {
  caller <- parent.frame()
  resolved_x <- .resolve_sim_column(substitute(x), data, caller)
  .original_sim.one.mean(x = resolved_x, mu0 = mu0, alternative = alternative, reps = reps, plot = plot, ci = ci, conf.level = conf.level, ci.method = ci.method)
}

.original_sim.two.prop <- sim.two.prop
sim.two.prop <- function(x, group, success = NULL, group1 = NULL, group2 = NULL, alternative = "two.sided", reps = 1000, plot = FALSE, ci = FALSE, conf.level = 0.95, ci.method = c("percentile", "basic", "normal"), data = NULL) {
  caller <- parent.frame()
  resolved_x <- .resolve_sim_column(substitute(x), data, caller)
  resolved_group <- .resolve_sim_column(substitute(group), data, caller)
  .original_sim.two.prop(x = resolved_x, group = resolved_group, success = success, group1 = group1, group2 = group2, alternative = alternative, reps = reps, plot = plot, ci = ci, conf.level = conf.level, ci.method = ci.method)
}

.original_sim.two.mean <- sim.two.mean
sim.two.mean <- function(x, group, group1 = NULL, group2 = NULL, alternative = "two.sided", reps = 1000, plot = FALSE, ci = FALSE, conf.level = 0.95, ci.method = c("percentile", "basic", "normal"), data = NULL) {
  caller <- parent.frame()
  resolved_x <- .resolve_sim_column(substitute(x), data, caller)
  resolved_group <- .resolve_sim_column(substitute(group), data, caller)
  .original_sim.two.mean(x = resolved_x, group = resolved_group, group1 = group1, group2 = group2, alternative = alternative, reps = reps, plot = plot, ci = ci, conf.level = conf.level, ci.method = ci.method)
}

.original_boot.one.prop <- boot.one.prop
boot.one.prop <- function(x, success = NULL, reps = 1000, conf.level = 0.95, ci.method = c("percentile", "basic", "normal"), data = NULL) {
  caller <- parent.frame()
  resolved_x <- .resolve_sim_column(substitute(x), data, caller)
  .original_boot.one.prop(x = resolved_x, success = success, reps = reps, conf.level = conf.level, ci.method = ci.method)
}

.original_boot.one.mean <- boot.one.mean
boot.one.mean <- function(x, reps = 1000, conf.level = 0.95, ci.method = c("percentile", "basic", "normal"), data = NULL) {
  caller <- parent.frame()
  resolved_x <- .resolve_sim_column(substitute(x), data, caller)
  .original_boot.one.mean(x = resolved_x, reps = reps, conf.level = conf.level, ci.method = ci.method)
}

.original_boot.two.prop <- boot.two.prop
boot.two.prop <- function(x, group, success = NULL, group1 = NULL, group2 = NULL, reps = 1000, conf.level = 0.95, ci.method = c("percentile", "basic", "normal"), data = NULL) {
  caller <- parent.frame()
  resolved_x <- .resolve_sim_column(substitute(x), data, caller)
  resolved_group <- .resolve_sim_column(substitute(group), data, caller)
  .original_boot.two.prop(x = resolved_x, group = resolved_group, success = success, group1 = group1, group2 = group2, reps = reps, conf.level = conf.level, ci.method = ci.method)
}

.original_boot.two.mean <- boot.two.mean
boot.two.mean <- function(x, group, group1 = NULL, group2 = NULL, reps = 1000, conf.level = 0.95, ci.method = c("percentile", "basic", "normal"), data = NULL) {
  caller <- parent.frame()
  resolved_x <- .resolve_sim_column(substitute(x), data, caller)
  resolved_group <- .resolve_sim_column(substitute(group), data, caller)
  .original_boot.two.mean(x = resolved_x, group = resolved_group, group1 = group1, group2 = group2, reps = reps, conf.level = conf.level, ci.method = ci.method)
}

.original_sim.chisq.gof <- sim.chisq.gof
sim.chisq.gof <- function(observed, p0 = NULL, reps = 1000, plot = FALSE, data = NULL) {
  caller <- parent.frame()
  resolved_observed <- .resolve_sim_column(substitute(observed), data, caller)
  .original_sim.chisq.gof(observed = resolved_observed, p0 = p0, reps = reps, plot = plot)
}

.original_sim.chisq.ind <- sim.chisq.ind
sim.chisq.ind <- function(x, y = NULL, reps = 1000, plot = FALSE, data = NULL) {
  caller <- parent.frame()
  resolved_x <- .resolve_sim_column(substitute(x), data, caller)
  resolved_y <- if (missing(y) || identical(substitute(y), quote(NULL))) NULL else .resolve_sim_column(substitute(y), data, caller)
  result <- .original_sim.chisq.ind(x = resolved_x, y = resolved_y, reps = reps, plot = plot)
  if (!is.null(resolved_y)) {
    variable_name <- function(expr, fallback) {
      if (is.symbol(expr)) return(as.character(expr))
      if (is.call(expr) && identical(expr[[1L]], quote(`$`)) && length(expr) == 3L)
        return(as.character(expr[[3L]]))
      fallback
    }
    vars <- c(variable_name(substitute(x), "Row"),
              variable_name(substitute(y), "Column"))
    for (component in c("observed", "expected", "contributions")) {
      names(dimnames(result[[component]])) <- vars
    }
  }
  result
}
