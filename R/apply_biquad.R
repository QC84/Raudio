# .biquad_run(): one channel. stats::filter loops in C, so it is fast, in 2 passes:
#   1. feed-forward (FIR): w[n] = b0 x[n] + b1 x[n-1] + b2 x[n-2]
#      (2 leading zeros = silence before the signal; drop the 2 NA it creates)
#   2. feedback (IIR): y[n] = w[n] - a1 y[n-1] - a2 y[n-2]
#      ("recursive" ADDS f * past y, hence f = -a)
# Same result as the one-line equation in R/biquad_coefs.R: both steps are linear, start at rest.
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
