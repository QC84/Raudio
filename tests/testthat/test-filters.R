fs <- 48000
g_db <- function(co, f) amp_to_db(Mod(biquad_response(co, f)))   # gain in dB at f
bq   <- function(...) biquad_coefs(..., sampling_freq = fs)

test_that("lowpass: 0 dB at DC, -3 dB at cutoff (Butterworth), nothing at Nyquist", {
  co <- bq("lowpass", 1000)
  expect_equal(g_db(co, 0), 0)
  expect_equal(g_db(co, 1000), amp_to_db(1 / sqrt(2)))           # -3.01 dB
  expect_lt(Mod(biquad_response(co, fs / 2)), 1e-12)
})

test_that("highpass is the mirror image", {
  co <- bq("highpass", 1000)
  expect_lt(Mod(biquad_response(co, 0)), 1e-12)
  expect_equal(g_db(co, 1000), amp_to_db(1 / sqrt(2)))
  expect_equal(g_db(co, fs / 2), 0)
})

test_that("resonance: lowpass gain at cutoff equals q", {
  for (q in c(0.5, 2, 10))
    expect_equal(Mod(biquad_response(bq("lowpass", 800, q = q), 800)), q)
})

test_that("bandpass passes freq at 0 dB, notch removes it", {
  bp <- bq("bandpass", 2000, q = 5); nt <- bq("notch", 2000, q = 5)
  expect_equal(g_db(bp, 2000), 0)
  expect_lt(Mod(biquad_response(bp, 0)), 1e-12)
  expect_lt(Mod(biquad_response(nt, 2000)), 1e-12)
  expect_equal(g_db(nt, c(0, fs / 2)), c(0, 0))
})

test_that("peaking and shelves hit their dB targets", {
  pk <- bq("peaking", 3000, q = 2, db = 9)
  expect_equal(g_db(pk, c(0, 3000, fs / 2)), c(0, 9, 0))
  ls <- bq("lowshelf", 200, db = -12)
  expect_equal(g_db(ls, c(0, 200, fs / 2)), c(-12, -6, 0))      # half way at freq
  hs <- bq("highshelf", 4000, db = 6)
  expect_equal(g_db(hs, c(0, 4000, fs / 2)), c(0, 3, 6))
})

test_that("apply_biquad matches the textbook difference equation", {
  set.seed(1); x <- stats::rnorm(200)
  co <- bq("peaking", 3000, q = 2, db = 9)
  b <- co$b; a <- co$a
  xp <- c(0, 0, x); yp <- numeric(202)                           # 2 samples of rest first
  for (n in 3:202)
    yp[n] <- b[1] * xp[n] + b[2] * xp[n - 1] + b[3] * xp[n - 2] -
             a[2] * yp[n - 1] - a[3] * yp[n - 2]
  expect_equal(apply_biquad(x, co), yp[-(1:2)])
})

test_that("a sine at the cutoff comes out 3 dB down (time domain)", {
  ph <- accumulate_phase(1000, duration = 1, sampling_freq = fs)
  x <- wave_sine(ph); y <- biquad(x, "lowpass", 1000, sampling_freq = fs)
  keep <- 24001:48000                                            # after the transient, 500 whole cycles
  expect_equal(level_db(y[keep]) - level_db(x[keep]), amp_to_db(1 / sqrt(2)),
               tolerance = 1e-3)
})

test_that("matrices: each channel filtered alone, dims and names kept", {
  set.seed(2); x <- stats::rnorm(100)
  m <- cbind(L = x, R = -0.5 * x)
  co <- bq("lowpass", 500)
  y <- apply_biquad(m, co)
  expect_equal(dimnames(y), dimnames(m))
  expect_equal(unname(y[, "L"]), apply_biquad(x, co))
  expect_equal(unname(y[, "R"]), -0.5 * apply_biquad(x, co))
})

test_that("bad settings are refused", {
  expect_error(bq("lowpass", fs / 2), "Nyquist")
  expect_error(bq("lowpass", 1000, q = 0), "q must")
  expect_error(bq("comb", 1000))
})
