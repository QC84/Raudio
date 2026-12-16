# plot_wave(): interactive plot, one graph per channel (signal + peak envelope),
# zoom synced across channels. Drag to zoom, double-click to reset.
# Needs packages dygraphs and htmltools.
plot_wave <- function(x, sampling_freq = .fs(), block = 0.005,
                      file = file.path(tempdir(), "raudio-wave.html")) {
  .check_numeric(x)
  .check_number(sampling_freq, positive = TRUE)
  .check_number(block, positive = TRUE)
  for (p in c("dygraphs", "htmltools"))
    if (!requireNamespace(p, quietly = TRUE))
      stop("install.packages('", p, "') is needed for plot_wave()", call. = FALSE)

  m    <- as.matrix(x)                                  # mono vector -> 1 column
  name <- if (is.null(colnames(m))) paste0("ch", seq_len(ncol(m))) else colnames(m)
  k    <- max(1, round(block * sampling_freq))          # samples per envelope block
  grp  <- (seq_len(nrow(m)) - 1) %/% k
  time <- (seq_len(nrow(m)) - 1) / sampling_freq
  lim  <- max(1.05, 1.05 * max(abs(m)))                 # never hide clipping

  graphs <- lapply(seq_len(ncol(m)), function(j) {
    d <- data.frame(time = time, signal = m[, j],
                    envelope = ave(abs(m[, j]), grp, FUN = max))
    dygraphs::dygraph(d, main = name[j], group = "raudio", height = 250,
                      xlab = "time (s)", ylab = "amplitude") |>
      dygraphs::dyOptions(colors = c("steelblue", "red")) |>
      dygraphs::dyAxis("y", valueRange = c(-lim, lim))
  })
  last <- length(graphs)
  graphs[[last]] <- dygraphs::dyRangeSelector(graphs[[last]])  # one selector, at the bottom

  dir.create(dirname(file), showWarnings = FALSE, recursive = TRUE)
  htmltools::save_html(htmltools::tagList(graphs), file, libdir = "lib")  # libdir is relative to file's folder
  utils::browseURL(normalizePath(file))
  invisible(x)
}
