# biquad_response(): complex H at frequencies f (Hz), evaluated on the unit circle
# z = exp(i w). Mod() = gain (amp_to_db() for dB), Arg() = phase shift (radians).
biquad_response <- function(coefs, f) {
  .check_numeric(f, non_negative = TRUE)
  zi <- exp(-1i * 2 * pi * f / coefs$sampling_freq)          # z^-1
  b <- coefs$b; a <- coefs$a
  (b[1] + b[2] * zi + b[3] * zi^2) / (a[1] + a[2] * zi + a[3] * zi^2)
}
