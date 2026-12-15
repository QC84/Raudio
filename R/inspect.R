# inspect(): print a one-line summary of a signal, return it unchanged (pipe-friendly).
inspect <- function(x, sampling_freq = .fs(), label = "raudio") {
  .check_numeric(x)
  n  <- if (is.matrix(x)) nrow(x) else length(x)
  ch <- if (is.matrix(x)) ncol(x) else 1
  db <- function(v) if (v > 0) sprintf("%.1f", 20 * log10(v)) else "-Inf"
  peak <- max(abs(x))
  rms  <- sqrt(mean(x^2))
  message(sprintf("[%s] %.2f s | %d samples | %g Hz | %d ch | peak %s dBFS | RMS %s dBFS",
                  label, n / sampling_freq, n, sampling_freq, ch, db(peak), db(rms)))
  if (peak > 1) warning("peak above 0 dBFS: to_pcm() will clip", call. = FALSE)
  invisible(x)
}
