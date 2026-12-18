# .seg(): n samples going from `from` to `to`, hitting both ends exactly.
# "exp" follows an RC charge (fast start, slow finish); k = curvature (5 ~ 99% reached).
.seg <- function(from, to, n, curve = "exp", k = 5) {
  if (n <= 0) return(numeric(0))
  if (n == 1) return(to)
  u <- (seq_len(n) - 1) / (n - 1)            # 0 ... 1: hits both `from` and `to` exactly
  shape <- if (curve == "linear") u else (1 - exp(-k * u)) / (1 - exp(-k))
  from + (to - from) * shape
}

# apply_adsr(): ADSR envelope, exponential (analog-like) or linear segments.
# attack/decay/release in seconds, sustain level in [0, 1].
# The release occupies the last `release` seconds of the signal and ends at exactly 0.
# If attack + decay overlap the release, they are cut short and the release starts from the level reached.
# x: vector (mono) or matrix (one column per channel).
apply_adsr <- function(x, attack = 0.01, decay = 0.1, sustain = 0.7, release = 0.2,
                       curve = c("exp", "linear"), sampling_freq = .opt_sampling_freq()) {
  curve <- match.arg(curve)
  .check_numeric(x)
  .check_number(attack, non_negative = TRUE)
  .check_number(decay, non_negative = TRUE)
  .check_number(sustain, non_negative = TRUE)
  if (sustain > 1) stop("sustain must be in [0, 1]", call. = FALSE)
  .check_number(release, positive = TRUE)
  .check_sampling_freq(sampling_freq)

  n <- if (is.matrix(x)) nrow(x) else length(x)
  a <- round(attack * sampling_freq)
  d <- round(decay * sampling_freq)
  r <- max(1, round(release * sampling_freq))   # at least 1 sample, so the last one is 0
  if (r > n) stop("release is longer than the signal", call. = FALSE)

  m   <- n - r                                          # samples before the release
  ads <- c(.seg(0, 1, a, curve),                        # attack
           .seg(1, sustain, d, curve),                  # decay
           rep(sustain, max(0, m - a - d)))[seq_len(m)] # sustain, then cut to m
  level <- if (m > 0) ads[m] else 0
  x * c(ads, .seg(level, 0, r, curve))                  # release -> exactly 0; recycles down each column of a matrix
}
