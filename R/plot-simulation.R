# Count individual outcomes using the same extreme mask as the test.
.simulation_plot_counts <- function(z, extreme, breaks = 30L) {
  values <- sort(unique(z))
  discrete <- length(values) <= 15L
  if (discrete) {
    bins <- match(z, values)
    width <- if (length(values) > 1L) 0.7 * min(diff(values)) else
      0.08 * max(1, abs(values))
    left <- values - width / 2
    right <- values + width / 2
  } else {
    edges <- graphics::hist(z, breaks = breaks, plot = FALSE)$breaks
    bins <- findInterval(z, edges, rightmost.closed = TRUE)
    left <- utils::head(edges, -1L)
    right <- utils::tail(edges, -1L)
  }
  list(left = left, right = right,
       counts = tabulate(bins, nbins = length(left)),
       extreme = tabulate(bins[extreme], nbins = length(left)))
}

.plot_simulation <- function(simulated, extreme, observed, p_value,
                             title, xlab, null_value = NULL,
                             alternative = "greater", proportion_plot = FALSE) {
  finite <- is.finite(simulated)
  z <- simulated[finite]
  reflected <- if (!is.null(null_value) && alternative == "two.sided")
    2 * null_value - observed else numeric(0)
  fmt <- function(x) format(signif(x, 5), trim = TRUE)
  labels <- c(sprintf("Extreme outcomes: %d / %d", sum(extreme), length(extreme)),
              "Non-extreme outcomes", paste("Observed statistic =", fmt(observed)))
  if (proportion_plot) {
    labels[3L] <- paste("Observed proportion =", fmt(observed))
  }
  colors <- c("tomato", "lightgray", "blue")
  pch <- c(15, 15, NA)
  lty <- c(NA, NA, 1)
  if (!is.null(null_value)) {
    labels <- c(labels, paste(if (proportion_plot) "Null proportion =" else "Null value =", fmt(null_value)))
    colors <- c(colors, "black"); pch <- c(pch, NA); lty <- c(lty, 2)
  }
  if (length(reflected) && is.finite(reflected) && reflected != observed) {
    labels <- c(labels, paste("Opposite cutoff =", fmt(reflected)))
    colors <- c(colors, "blue"); pch <- c(pch, NA); lty <- c(lty, 3)
  }
  p_label <- if (proportion_plot) {
    if (p_value < 0.0001) formatC(p_value, format = "e", digits = 4) else
      sprintf("%.4f", p_value)
  } else sprintf("%.5f", p_value)
  labels <- c(labels, paste0("Simulation p-value: ", p_label))
  if (any(!finite)) labels <- c(labels, sprintf("Non-finite outcomes (not plotted): %d (%d extreme)", sum(!finite), sum(extreme[!finite])))
  extra <- length(labels) - length(colors)
  colors <- c(colors, rep("black", extra)); pch <- c(pch, rep(NA, extra)); lty <- c(lty, rep(NA, extra))
  if (!length(z)) {
    graphics::plot.new()
    graphics::title(main = title)
    graphics::text(0.5, 0.3, "No finite simulated statistics.")
  } else {
    d <- .simulation_plot_counts(z, extreme[finite])
    markers <- c(observed, null_value, reflected)
    limits <- range(c(d$left, d$right, markers[is.finite(markers)]))
    # Reserve a separate band above the bars for the legend.
    ymax <- max(1, d$counts)
    fraction <- min(0.7, 0.075 * length(labels) + 0.05)
    if (proportion_plot) {
      # Use physical legend height to reserve only the space it needs.
      graphics::plot.new()
      graphics::plot.window(limits, c(0, ymax), yaxs = "i")
      lg <- graphics::legend("topright", labels, col = colors, pch = pch,
        lty = lty, lwd = 2, bty = "n", cex = 0.8, y.intersp = 1.3, plot = FALSE)
      fraction <- min(0.75, lg$rect$h / ymax + 0.04)
    }
    line_width <- if (proportion_plot) 2 else 1.5
    if (proportion_plot) {
      graphics::plot.window(limits, c(0, ymax / (1 - fraction)), yaxs = "i")
      graphics::axis(2)
      graphics::box(bty = "l")
      graphics::title(main = title, xlab = xlab, ylab = "Number of simulations")
    } else graphics::plot(limits, c(0, ymax / (1 - fraction)), type = "n",
      xlab = xlab, ylab = "Number of simulations", main = title, bty = "l", yaxs = "i",
      xaxt = if (proportion_plot) "n" else "s")
    if (proportion_plot) {
      ticks <- seq(0, 1, by = 0.1)
      ticks <- ticks[ticks >= limits[1L] & ticks <= limits[2L]]
      if (length(ticks) >= 2L && graphics::par("pin")[1L] >= 4)
        graphics::axis(1, at = ticks)
      else graphics::axis(1)
    }
    other <- d$counts - d$extreme
    # Narrow the displayed bars without changing bin membership or counts.
    inset <- 0.125 * (d$right - d$left)
    bar_left <- d$left + inset
    bar_right <- d$right - inset
    graphics::rect(bar_left, 0, bar_right, other, col = "lightgray", border = NA)
    graphics::rect(bar_left, other, bar_right, d$counts, col = "tomato", border = NA)
    if (!is.null(null_value)) graphics::segments(null_value, 0, null_value, ymax, lty = 2, lwd = line_width)
    if (length(reflected) && is.finite(reflected) && reflected != observed)
      graphics::segments(reflected, 0, reflected, ymax, col = "blue", lty = 3, lwd = line_width)
    if (is.finite(observed)) graphics::segments(observed, 0, observed, ymax, col = "blue", lwd = line_width)
  }
  graphics::legend("topright", labels, col = colors, pch = pch, lty = lty,
    lwd = if (proportion_plot) 2 else 1.5, bty = "n", cex = 0.8,
    y.intersp = if (proportion_plot) 1.3 else 1)
  invisible(NULL)
}
