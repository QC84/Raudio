# Biquad filters, from the RBJ "Audio EQ Cookbook" (Robert Bristow-Johnson).
# A biquad is the smallest useful recursive (IIR) filter. Each output sample
# mixes the last 3 inputs and the last 2 OUTPUTS (the feedback):
#   y[n] = b0 x[n] + b1 x[n-1] + b2 x[n-2] - a1 y[n-1] - a2 y[n-2]
# Transfer function = ratio of two quadratics in z^-1, hence "bi-quad":
#   H(z) = (b0 + b1 z^-1 + b2 z^-2) / (1 + a1 z^-1 + a2 z^-2)
# Knobs:
#   freq : cutoff / centre frequency (Hz), strictly between 0 and Nyquist
#   q    : resonance. 1/sqrt(2) = flattest passband, no bump (Butterworth).
#          Higher = narrower; for lowpass/highpass the gain AT freq is exactly q.
#   db   : boost (+) or cut (-) in dB, for peaking and shelves only
# One fixed set of coefficients for the whole signal: modulated filters come later.
# Slope: lowpass/highpass fall at 12 dB/octave; cascade two for 24 dB/octave.

# biquad_coefs(): the cookbook formulas. Returns list(b, a, ...) with a0 divided
# out (a[1] == 1), plus the settings, so biquad_response() knows sampling_freq.
biquad_coefs <- function(type = c("lowpass", "highpass", "bandpass", "notch",
                                  "peaking", "lowshelf", "highshelf"),
                         freq, q = 1 / sqrt(2), db = 0, sampling_freq = .opt_sampling_freq()) {
  type <- match.arg(type)
  .check_number(freq, positive = TRUE)
  .check_number(q, positive = TRUE)
  .check_number(db)
  .check_sampling_freq(sampling_freq)
  if (freq >= sampling_freq / 2)
    stop("freq must be below Nyquist (sampling_freq / 2)", call. = FALSE)

  w0    <- 2 * pi * freq / sampling_freq   # cutoff as an angle, in radians per sample
  cw    <- cos(w0)
  alpha <- sin(w0) / (2 * q)               # bandwidth term: large q -> small alpha -> narrow
  A     <- 10^(db / 40)                    # sqrt of the linear gain (peaking/shelves split it)
  sa    <- 2 * sqrt(A) * alpha             # shelf helper

  # Each row: b0, b1, b2, a0, a1, a2
  k <- switch(type,
    lowpass   = c((1 - cw) / 2, 1 - cw, (1 - cw) / 2, 1 + alpha, -2 * cw, 1 - alpha),
    highpass  = c((1 + cw) / 2, -(1 + cw), (1 + cw) / 2, 1 + alpha, -2 * cw, 1 - alpha),
    bandpass  = c(alpha, 0, -alpha, 1 + alpha, -2 * cw, 1 - alpha),     # 0 dB at freq
    notch     = c(1, -2 * cw, 1, 1 + alpha, -2 * cw, 1 - alpha),
    peaking   = c(1 + alpha * A, -2 * cw, 1 - alpha * A,
                  1 + alpha / A, -2 * cw, 1 - alpha / A),
    lowshelf  = c(A * ((A + 1) - (A - 1) * cw + sa), 2 * A * ((A - 1) - (A + 1) * cw),
                  A * ((A + 1) - (A - 1) * cw - sa),
                  (A + 1) + (A - 1) * cw + sa, -2 * ((A - 1) + (A + 1) * cw),
                  (A + 1) + (A - 1) * cw - sa),
    highshelf = c(A * ((A + 1) + (A - 1) * cw + sa), -2 * A * ((A - 1) + (A + 1) * cw),
                  A * ((A + 1) + (A - 1) * cw - sa),
                  (A + 1) - (A - 1) * cw + sa, 2 * ((A - 1) - (A + 1) * cw),
                  (A + 1) - (A - 1) * cw - sa)
  )
  list(b = k[1:3] / k[4], a = c(1, k[5:6] / k[4]),
       type = type, freq = freq, q = q, db = db, sampling_freq = sampling_freq)
}

# biquad_response(): complex H at frequencies f (Hz), evaluated on the unit circle
# z = exp(i w). Mod() = gain (amp_to_db() for dB), Arg() = phase shift (radians).
biquad_response <- function(coefs, f) {
  .check_numeric(f, non_negative = TRUE)
  zi <- exp(-1i * 2 * pi * f / coefs$sampling_freq)          # z^-1
  b <- coefs$b; a <- coefs$a
  (b[1] + b[2] * zi + b[3] * zi^2) / (a[1] + a[2] * zi + a[3] * zi^2)
}

# .biquad_run(): one channel. stats::filter loops in C, so it is fast, in 2 passes:
#   1. feed-forward (FIR): w[n] = b0 x[n] + b1 x[n-1] + b2 x[n-2]
#      (2 leading zeros = silence before the signal; drop the 2 NA it creates)
#   2. feedback (IIR): y[n] = w[n] - a1 y[n-1] - a2 y[n-2]
#      ("recursive" ADDS f * past y, hence f = -a)
# Same result as the one-line equation above: both steps are linear, start at rest.
.biquad_run <- function(x, b, a) {
  w <- stats::filter(c(0, 0, x), b, method = "convolution", sides = 1)[-(1:2)]
  as.numeric(stats::filter(w, -a[2:3], method = "recursive"))
}

# apply_biquad(): filter x (vector, or matrix = one column per channel, each
# filtered on its own; dims and channel names kept).
apply_biquad <- function(x, coefs) {
  .check_numeric(x)
  run <- function(v) .biquad_run(v, coefs$b, coefs$a)
  if (is.matrix(x)) { x[] <- apply(x, 2, run); x } else run(x)
}

# biquad(): pipe-friendly shortcut, e.g. x |> biquad("lowpass", 800, q = 4)
biquad <- function(x, type = c("lowpass", "highpass", "bandpass", "notch",
                              "peaking", "lowshelf", "highshelf"),
                   freq, q = 1 / sqrt(2), db = 0, sampling_freq = .opt_sampling_freq()) {
  apply_biquad(x, biquad_coefs(type, freq, q, db, sampling_freq))
}
