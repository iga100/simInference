
# Simulation-based one-way ANOVA.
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

  if (length(x) != length(group))
    stop("x and group must have equal lengths.")

  keep <- !is.na(x) & !is.na(group)
  x <- x[keep]
  group <- factor(group[keep])

  if (any(!is.finite(x)))
    stop("x must contain finite values.")

  n <- length(x)
  k <- nlevels(group)

  if (k < 2L)
    stop("At least two groups are required.")

  if (n <= k)
    stop("Insufficient residual degrees of freedom.")

  index <- as.integer(group)
  sizes <- as.numeric(table(group))
  means <- as.numeric(tapply(x, group, mean))
  grand <- mean(x)
  sst <- sum((x - grand)^2)

  if (!is.finite(sst) || sst <= 0)
    stop("The response must have positive, finite total variation.")

  df_group <- k - 1L
  df_error <- n - k

  # Compute sums of squares directly to avoid cancellation near zero SSE.
  parts <- function(z) {
    m <- as.numeric(tapply(z, group, mean))
    c(
      sum(sizes * (m - grand)^2),
      sum((z - m[index])^2)
    )
  }

  f_stat <- function(ss) {
    if (ss[2L] == 0) {
      Inf
    } else {
      (ss[1L] / df_group) / (ss[2L] / df_error)
    }
  }

  ss <- parts(x)
  observed <- f_stat(ss)

  simulated <- replicate(
    reps,
    f_stat(parts(x[sample.int(n)]))
  )

  extreme <- is.infinite(simulated)
  finite <- is.finite(simulated)

  if (is.finite(observed)) {
    extreme[finite] <- .is_extreme(
      simulated[finite], observed, 0, "greater"
    )
  }

  b <- sum(extreme)
  p <- (b + 1) / (as.double(reps) + 1)

  result <- structure(
    list(
      test = "Simulation-based one-way ANOVA",
      statistic = observed,
      p_value = p,
      extreme_count = b,
      reps = reps,

      group_summary = data.frame(
        Group = levels(group),
        n = sizes,
        Mean = means,
        SD = as.numeric(tapply(x, group, stats::sd))
      ),

      anova_table = data.frame(
        Source = c("Groups", "Error", "Total"),
        DF = c(df_group, df_error, n - 1L),
        SS = c(ss, sst),
        MS = c(ss / c(df_group, df_error), NA_real_),
        F = c(observed, NA_real_, NA_real_),
        P_value = c(p, NA_real_, NA_real_)
      ),

      simulated_statistics = simulated
    ),
    class = "anova_sim_result"
  )

  if (plot)
    .plot_anova_simulation(result, extreme)

  result
}


# Print method for simulation-based one-way ANOVA.
print.anova_sim_result <- function(x, ...) {

  cat(x$test, "\n", sep = "")

  cat("\nGroup Summary Statistics:\n")
  print(x$group_summary, row.names = FALSE)

  cat("\nANOVA Table:\n")

  # Format the table for display and replace NA with blank cells.
  anova_display <- format(x$anova_table)
  anova_display[is.na(x$anova_table)] <- ""

  print(
    anova_display,
    row.names = FALSE,
    quote = FALSE,
    right = TRUE
  )

  cat(sprintf(
    "\nObserved F-statistic: %.4f\n",
    x$statistic
  ))

  cat(sprintf(
    "\nNumber of simulations: %d\n",
    x$reps
  ))

  cat(sprintf(
    "Simulation p-value: %.5f (%d of %d extreme)\n",
    x$p_value,
    x$extreme_count,
    x$reps
  ))

  invisible(x)
}


# Plot the simulated null distribution of F-statistics.
.plot_anova_simulation <- function(result, extreme) {

  finite <- is.finite(result$simulated_statistics)
  z <- result$simulated_statistics[finite]
  observed <- result$statistic
  title <- "Simulated Null Distribution of F-statistics"

  if (!length(z)) {

    graphics::plot.new()
    graphics::title(title)

    graphics::text(
      0.5, 0.5,
      "All simulated F-statistics are infinite."
    )

  } else {

    edges <- graphics::hist(
      z, breaks = 30, plot = FALSE
    )$breaks

    limits <- range(edges)

    if (observed > limits[1L] && observed < limits[2L])
      edges <- sort(unique(c(edges, observed)))

    bins <- findInterval(
      z, edges, rightmost.closed = TRUE
    )

    counts <- tabulate(
      bins, nbins = length(edges) - 1L
    )

    red <- tabulate(
      bins[extreme[finite]],
      nbins = length(edges) - 1L
    )

    graphics::plot(
      limits,
      c(0, max(1, counts) * 1.18),
      type = "n",
      xlab = "Simulated F-statistic",
      ylab = "Number of simulations",
      main = title,
      bty = "l"
    )

    for (i in seq_along(counts)) {

      graphics::rect(
        edges[i], 0,
        edges[i + 1L], counts[i],
        col = "lightgray",
        border = "white"
      )

      if (red[i] > 0L) {
        graphics::rect(
          edges[i], 0,
          edges[i + 1L], red[i],
          col = "tomato",
          border = "white"
        )
      }
    }

    if (observed >= limits[1L] && observed <= limits[2L]) {

      graphics::abline(
        v = observed,
        col = "blue",
        lwd = 1.5
      )

    } else {

      graphics::mtext(
        sprintf(
          "Observed F = %.4f (outside plotted range)",
          observed
        ),
        side = 3,
        line = 0.2,
        cex = 0.75,
        col = "blue"
      )
    }
  }

  graphics::legend(
    "topright",
    legend = c(
      sprintf(
        "Extreme outcomes: %d / %d",
        result$extreme_count,
        result$reps
      ),
      "Other outcomes",
      sprintf(
        "Simulation p-value: %.5f",
        result$p_value
      ),
      if (any(!finite))
        sprintf(
          "Infinite F (not plotted): %d",
          sum(!finite)
        )
    ),
    fill = c(
      "tomato",
      "lightgray",
      NA,
      if (any(!finite)) NA
    ),
    border = NA,
    bty = "n",
    cex = 0.8
  )

  invisible(NULL)
}
