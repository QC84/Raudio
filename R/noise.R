# Noise generators: random signals described by their spectrum.
# "Color" = how power is spread over frequency (power spectral density, PSD):
#   white: PSD flat     (same power per Hz)     ->  0 dB/octave, bright hiss
#   pink : PSD ~ 1/f    (same power per octave) -> -3 dB/octave, "balanced"
#   brown: PSD ~ 1/f^2  (integrated white)      -> -6 dB/octave, deep rumble
# Each octave holds twice as many Hz as the one below, so white puts 2x more
# power in each octave up: that is why it sounds hissy.
# Randomness comes from R's RNG: call set.seed() first for reproducible noise.
# Level: every generator returns -20 dBFS RMS (Raudio's reference level), so the
# level does not depend on the duration (colored: exactly; white: on average).
# Gaussian peaks then sit around -7 dBFS: far from clipping.

.noise_rms <- 0.1   # -20 dBFS

.n_samples <- function(duration, sampling_freq) {
  .check_number(duration, positive = TRUE)
  .check_number(sampling_freq, positive = TRUE)
  n <- round(duration * sampling_freq)
  if (n < 1) stop("duration is too short: less than one sample", call. = FALSE)
  n
}

# White: independent uniform samples in [-a, a]. No sample depends on another,
# so no frequency is favoured: flat spectrum. Uniform in [-a, a] has RMS a / sqrt(3).
noise_white <- function(duration, sampling_freq = .fs()) {
  a <- sqrt(3) * .noise_rms
  stats::runif(.n_samples(duration, sampling_freq), -a, a)
}

# Colored noise by spectral shaping (offline: whole signal at once).
# 1. One random complex number per positive frequency bin (Gaussian real and
#    imaginary parts = random amplitude AND random phase).
# 2. Scale the bin at frequency f by f^(-exponent / 2): amplitude is the square
#    root of power, so power follows 1 / f^exponent.
# 3. Inverse FFT, keep the real part, scale to -20 dBFS RMS.
# exponent: 0 = white (Gaussian, above f_min), 1 = pink, 2 = brown; values in between work.
# f_min (Hz): bins below it are 0 (DC always is). Sub-audio power is inaudible
# but would take most of the RMS and leave the audible part quieter.
noise_colored <- function(duration, exponent, f_min = 20, sampling_freq = .fs()) {
  n <- .n_samples(duration, sampling_freq)
  .check_number(exponent)
  .check_number(f_min, non_negative = TRUE)
  if (f_min >= sampling_freq / 2)
    stop("f_min must be below Nyquist (sampling_freq / 2)", call. = FALSE)

  N   <- stats::nextn(max(n, 2))      # FFT-friendly length (factors 2, 3, 5 only): fast
  m   <- N %/% 2                      # positive bins 1 .. m
  f   <- seq_len(m) * sampling_freq / N
  amp <- ifelse(f < f_min, 0, f^(-exponent / 2))
  X   <- c(0,                                                    # DC
           complex(real = stats::rnorm(m), imaginary = stats::rnorm(m)) * amp,
           rep(0, N - m - 1))                                    # negative bins empty
  # With the negative bins empty, Re() of the inverse FFT is exactly the sum of
  # cosines we want (half the amplitude of the mirrored version; we normalise anyway).
  x <- Re(stats::fft(X, inverse = TRUE))[seq_len(n)]
  rms <- sqrt(mean(x^2))
  if (rms == 0) stop("no frequency bin above f_min: lengthen duration or lower f_min", call. = FALSE)
  x * .noise_rms / rms
}

noise_pink  <- function(duration, f_min = 20, sampling_freq = .fs())
  noise_colored(duration, exponent = 1, f_min = f_min, sampling_freq = sampling_freq)

noise_brown <- function(duration, f_min = 20, sampling_freq = .fs())
  noise_colored(duration, exponent = 2, f_min = f_min, sampling_freq = sampling_freq)
