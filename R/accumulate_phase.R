accumulate_phase <- function(freq, duration = NULL,
                             sampling_freq = .fs(), phase0 = 0) {
  .check_numeric(freq)
  .check_number(sampling_freq, positive = TRUE)
  .check_number(phase0)
  if (length(freq) == 1) {
    if (is.null(duration)) stop("duration is required when freq is a single value", call. = FALSE)
    .check_number(duration, positive = TRUE)
  } else if (!is.null(duration)) {
    warning("duration ignored: freq has one value per sample, so length(freq) sets the length",
            call. = FALSE)
  }
  .warn_nyquist(freq, sampling_freq)

  n <- if (length(freq) > 1) length(freq) else round(duration * sampling_freq)
  if (n < 1) stop("duration is too short: less than one sample", call. = FALSE)

  step <- 2 * pi * rep_len(freq, n) / sampling_freq
  phase0 + c(0, cumsum(step[-n]))
}
