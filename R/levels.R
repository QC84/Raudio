# Levels in dBFS: decibels relative to full scale, 0 dBFS = amplitude 1.
# An amplitude ratio r is 20 * log10(r) dB: x2 = +6 dB, x0.5 = -6 dB, x0.1 = -20 dB.
# (20, not 10, because power goes as amplitude squared: 10 * log10(r^2).)
db_to_amp <- function(db)  10^(db / 20)
amp_to_db <- function(amp) 20 * log10(amp)

# level_db(): level of a signal in dBFS (vector, or matrix = all channels together).
#   "rms" : sqrt(mean(x^2)), the average strength, best simple proxy for loudness
#   "peak": max(abs(x)), what decides clipping
# Silence gives -Inf.
level_db <- function(x, by = c("rms", "peak")) {
  by <- match.arg(by)
  .check_numeric(x)
  amp_to_db(if (by == "rms") sqrt(mean(x^2)) else max(abs(x)))
}

# normalize(): scale x so that its level is exactly `to_db` dBFS.
# Default -20 dBFS RMS: leaves room for noise peaks (crest factor ~12-14 dB).
normalize <- function(x, to_db = -20, by = c("rms", "peak")) {
  by <- match.arg(by)
  .check_number(to_db)
  now <- level_db(x, by)
  if (!is.finite(now)) stop("cannot normalize silence", call. = FALSE)
  y <- x * db_to_amp(to_db - now)               # keeps matrix dims
  if (any(abs(y) > 1))
    warning(sprintf("normalized signal clips: peak at %+.1f dBFS", level_db(y, "peak")),
            call. = FALSE)
  y
}

# gain_db(): gain in dB (-6 = about half the amplitude).
gain_db <- function(x, db) {
  .check_number(db)
  gain(x, db_to_amp(db))
}
