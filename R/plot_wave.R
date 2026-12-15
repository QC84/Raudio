# plot_wave(): two-panel plot of a signal (overview + zoom on the first cycles).
# Pipe-friendly: opens a window and returns x unchanged.
plot_wave <- function(x, zoom = 0.02, sampling_freq = .fs()) {
  .check_numeric(x)
  .check_number(zoom, positive = TRUE)
  s <- if (is.matrix(x)) x[, 1] else x                 # first channel
  t <- (seq_along(s) - 1) / sampling_freq              # time in seconds
  z <- t <= zoom

  if (!interactive()) x11()                            # Rscript: open a window
  op <- par(mfrow = c(2, 1), mar = c(4, 4, 2, 1))
  plot(t, s, type = "l", ylim = c(-1, 1), xlab = "time (s)", ylab = "amplitude",
       main = "Overview")
  plot(t[z], s[z], type = "l", ylim = c(-1, 1), xlab = "time (s)", ylab = "amplitude",
       main = sprintf("Zoom: first %g s", zoom))
  par(op)
  invisible(x)
}

# wait_for_plots(): keep Rscript alive until every plot window is closed.
wait_for_plots <- function() {
  if (!interactive()) while (!is.null(dev.list())) Sys.sleep(0.2)
  invisible(NULL)
}
