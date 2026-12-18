# level_db(): level of a signal in dBFS (vector, or matrix = all channels together).
#   "rms" : sqrt(mean(x^2)), the average strength, best simple proxy for loudness
#   "peak": max(abs(x)), what decides clipping
# Silence gives -Inf.
level_db <- function(x, by = c("rms", "peak")) {
  by <- match.arg(by)
  .check_numeric(x)
  amp_to_db(if (by == "rms") sqrt(mean(x^2)) else max(abs(x)))
}
