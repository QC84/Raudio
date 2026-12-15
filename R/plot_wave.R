# plot_wave(): interactive plot (signal + peak envelope) opened in the browser.
# Drag to zoom, double-click to reset. Needs packages dygraphs and htmlwidgets.
plot_wave <- function(x, sampling_freq = .fs(), block = 0.005) {
  .check_numeric(x)
  for (p in c("dygraphs", "htmlwidgets"))
    if (!requireNamespace(p, quietly = TRUE))
      stop("install.packages('", p, "') is needed for plot_wave()", call. = FALSE)

  s   <- if (is.matrix(x)) x[, 1] else x
  k   <- max(1, round(block * sampling_freq))           # samples per envelope block
  env <- ave(abs(s), (seq_along(s) - 1) %/% k, FUN = max)   # peak per block, repeated
  d   <- data.frame(time = (seq_along(s) - 1) / sampling_freq, signal = s, envelope = env)

  w <- dygraphs::dygraph(d, xlab = "time (s)", ylab = "amplitude") |>
    dygraphs::dyOptions(colors = c("steelblue", "red")) |>
    dygraphs::dyAxis("y", valueRange = c(-1.05, 1.05)) |>
    dygraphs::dyRangeSelector()
  dir.create("plots", showWarnings = FALSE)             # outlives the R session
  f <- normalizePath(file.path("plots", "wave.html"), mustWork = FALSE)  # absolute path
  htmlwidgets::saveWidget(w, f, selfcontained = FALSE)   # FALSE: no pandoc needed
  utils::browseURL(f)
  invisible(x)
}
