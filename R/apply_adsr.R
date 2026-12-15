# apply_adsr(): linear ADSR envelope. attack/decay/release in seconds, sustain level in [0, 1].
# The release occupies the last `release` seconds of the signal and ends at exactly 0.
# If attack + decay overlap the release, they are cut short and the release starts from the level reached.
# x: vector (mono) or matrix (one column per channel).
apply_adsr <- function(x, attack = 0.01, decay = 0.1, sustain = 0.7, release = 0.2,
                       sampling_freq = .fs()) {
  .check_numeric(x)
  .check_number(attack, non_negative = TRUE)
  .check_number(decay, non_negative = TRUE)
  .check_number(sustain, non_negative = TRUE)
  if (sustain > 1) stop("sustain must be in [0, 1]", call. = FALSE)
  .check_number(release, positive = TRUE)
  .check_number(sampling_freq, positive = TRUE)

  n <- if (is.matrix(x)) nrow(x) else length(x)
  a <- round(attack * sampling_freq)
  d <- round(decay * sampling_freq)
  r <- max(1, round(release * sampling_freq))   # at least 1 sample, so the last one is 0
  if (r > n) stop("release is longer than the signal", call. = FALSE)

  t <- seq_len(n - r) - 1                         # sample index before the release
  ads <- ifelse(t < a, t / a,                     # attack: 0 -> 1
         ifelse(t < a + d, 1 - (1 - sustain) * (t - a) / d,   # decay: 1 -> sustain
                sustain))                         # sustain
  level <- if (length(ads) > 0) ads[length(ads)] else 0
  rel <- level * (1 - seq_len(r) / r)             # release: level -> exactly 0

  x * c(ads, rel)                                 # recycles down each column of a matrix
}
