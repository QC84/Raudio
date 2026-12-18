accumulate_phase <- function(freq, duration = NULL,
                             sampling_freq = .opt_sampling_freq(), phase0 = 0) {
  .check_numeric(freq)
  .check_sampling_freq(sampling_freq)
  .check_number(phase0)
  if (length(freq) == 1) {
    if (is.null(duration)) stop("duration is required when freq is a single value", call. = FALSE)
    n <- .n_samples(duration, sampling_freq)
  } else {
    if (!is.null(duration))
      warning("duration ignored: freq has one value per sample, so length(freq) sets the length",
              call. = FALSE)
    n <- length(freq)
  }
  .warn_nyquist(freq, sampling_freq)

  step <- 2 * pi * rep_len(freq, n) / sampling_freq
  phase0 + c(0, cumsum(step[-n]))
}
