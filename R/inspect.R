# inspect(): print a one-line summary of a signal, return it unchanged (pipe-friendly).
inspect <- function(x, sampling_freq = .opt_sampling_freq(), label = "raudio") {
  .check_numeric(x)
  n  <- if (is.matrix(x)) nrow(x) else length(x)
  ch <- if (is.matrix(x)) ncol(x) else 1
  db <- function(by) sprintf("%.1f", level_db(x, by))   # silence prints -Inf
  message(sprintf("[%s] %.2f s | %d samples | %g Hz | %d ch | peak %s dBFS | RMS %s dBFS",
                  label, n / sampling_freq, n, sampling_freq, ch, db("peak"), db("rms")))
  if (max(abs(x)) > 1) warning("peak above 0 dBFS: to_pcm() will clip", call. = FALSE)
  invisible(x)
}
