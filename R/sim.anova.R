# Simulation-Based One-Way Analysis of Variance.
sim.anova <- function(x, group, reps = 1000,
                                     plot = FALSE, data = NULL) {
  caller <- parent.frame()
  x <- .resolve_sim_column(substitute(x), data, caller)
  group <- .resolve_sim_column(substitute(group), data, caller)
  reps <- .check_reps(reps)
  if (!is.logical(plot) || length(plot) != 1L || is.na(plot))
    stop("plot must be TRUE or FALSE.")
  if (!is.numeric(x) || is.complex(x) || !is.null(dim(x)))
    stop("x must be a numeric vector.")
  if (!is.atomic(group) || !is.null(dim(group)) || is.complex(group))
    stop("group must be a categorical vector.")
  if (length(x) != length(group)) stop("x and group must have equal lengths.")
  keep <- !is.na(x) & !is.na(group)
  x <- x[keep]
  group <- factor(group[keep])
  if (any(!is.finite(x))) stop("x must contain finite values.")
  n <- length(x); k <- nlevels(group)
  if (k < 2L) stop("At least two groups are required.")
  if (n <= k) stop("Insufficient residual degrees of freedom.")
  index <- as.integer(group)
  sizes <- as.numeric(table(group))
  means <- as.numeric(tapply(x, group, mean))
  grand <- mean(x)
  sst <- sum((x - grand)^2)
  if (!is.finite(sst) || sst <= 0)
    stop("The response must have positive, finite total variation.")
  df_group <- k - 1L; df_error <- n - k
  # Compute sums of squares directly to avoid cancellation near zero SSE.
  parts <- function(z) {
    m <- as.numeric(tapply(z, group, mean))
    c(sum(sizes * (m - grand)^2), sum((z - m[index])^2))
  }
  f_stat <- function(ss) {
    if (ss[2L] == 0) Inf else (ss[1L] / df_group) / (ss[2L] / df_error)
  }
  ss <- parts(x)
  ssb <- ss[1L]; sse <- ss[2L]
  msb <- ssb / df_group; mse <- sse / df_error
  observed <- f_stat(ss)
  simulated <- replicate(reps, f_stat(parts(x[sample.int(n)])))
  extreme <- is.infinite(simulated)
  finite <- is.finite(simulated)
  if (is.finite(observed)) {
    extreme[finite] <- .is_extreme(simulated[finite], observed, 0, "greater")
  }
  b <- sum(extreme)
  p <- (b + 1) / (as.double(reps) + 1)
  result <- structure(list(
    test = "Simulation-Based One-Way Analysis of Variance",
    statistic = observed, p_value = p, extreme_count = b, reps = reps,
    group_summary = data.frame(Group = levels(group), n = sizes,
      Mean = means, SD = as.numeric(tapply(x, group, stats::sd))),
    anova_table = structure(data.frame(Source = c("Between Groups", "Error", "Total"),
      DF = c(df_group, df_error, n - 1L), SS = c(ssb, sse, sst),
      MS = c(msb, mse, NA_real_),
      F = c(observed, NA_real_, NA_real_),
      P_value = c(p, NA_real_, NA_real_)),
      class = c("sim_anova_table", "data.frame")),
    simulated_statistics = simulated), class = "anova_sim_result")
  if (plot) .plot_simulation(simulated, extreme, observed, p,
    "Simulation-Based One-Way Analysis of Variance", "Simulated F-Statistic")
  result
}

print.anova_sim_result <- function(x, ...) {
  display <- function(label, value) cat(sprintf("%-29s%s\n", paste0(label, ":"), value))
  fixed <- function(z) ifelse(is.na(z), "", sprintf("%.4f", z))
  cat(x$test, "\n\n", sep = "")
  g <- x$group_summary
  display("Sample size", sum(g$n))
  display("Number of groups", nrow(g))
  cat("\nGroup Summary\n\n")
  g$Mean <- fixed(g$Mean)
  g$SD <- fixed(g$SD)
  print(g, row.names = FALSE, quote = FALSE, right = TRUE)
  cat("\nH0: All population means are equal.\n")
  cat("Ha: At least one population mean differs.\n")
  cat("\nANOVA Table\n\n")
  a <- as.data.frame(x$anova_table)[, c("Source", "DF", "SS", "MS", "F")]
  for (nm in c("SS", "MS", "F")) a[[nm]] <- fixed(a[[nm]])
  print(a, row.names = FALSE, quote = FALSE, right = TRUE)
  cat("\n")
  display("Number of simulations", x$reps)
  display("Extreme outcomes", x$extreme_count)
  p_display <- if (x$p_value < 0.0001) formatC(x$p_value, format = "e", digits = 4) else sprintf("%.4f", x$p_value)
  display("Simulation p-value", p_display)
  invisible(x)
}

# Keep numeric missing values in the returned table; format only for printing.
print.sim_anova_table <- function(x, ...) {
  display <- as.data.frame(x)
  for (nm in names(display)) {
    if (is.numeric(display[[nm]])) {
      v <- display[[nm]]
      display[[nm]] <- ifelse(is.na(v), "",
        if (nm == "DF") format(v, trim = TRUE) else if (nm == "P_value")
          ifelse(v < 0.0001, formatC(v, format = "e", digits = 4),
                 sprintf("%.4f", v)) else sprintf("%.4f", v))
    }
  }
  print(display, row.names = FALSE, quote = FALSE, right = TRUE)
  invisible(x)
}
