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
