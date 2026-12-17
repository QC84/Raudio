# Share of power off the harmonic bins (= aliasing). With integer f and fs and
# 1 s of signal, every component falls exactly on a 1 Hz FFT bin (no leakage).
alias_ratio <- function(x, f) {
  p  <- Mod(fft(x))[2:(length(x) %/% 2)]^2     # bins 1 .. fs/2 - 1 Hz
  hz <- seq_along(p)
  sum(p[hz %% f != 0]) / sum(p)
}

test_that("PolyBLEP/BLAMP cut aliasing at least 10x", {
  ph <- accumulate_phase(3150, duration = 1, sampling_freq = 48000)
  for (w in list(wave_saw, wave_square, wave_triangle)) {
    expect_lt(alias_ratio(w(ph), 3150), alias_ratio(w(ph, antialias = FALSE), 3150) / 10)
  }
})

test_that("corrections only touch the samples next to a jump or corner", {
  ph <- accumulate_phase(1000, duration = 0.01, sampling_freq = 48000)   # 10 cycles
  for (w in list(wave_saw, wave_square, wave_triangle)) {
    n <- sum(abs(w(ph) - w(ph, antialias = FALSE)) > 1e-12)
    expect_gt(n, 0)
    expect_lte(n, 2 * 2 * 10)                  # <= 2 samples x 2 jumps x 10 cycles
  }
})

test_that("the phase step is read per sample, so sweeps are corrected too", {
  ph <- accumulate_phase(c(480, 480, 960, 960), sampling_freq = 48000)
  expect_equal(.cycle_step(ph), c(0.01, 0.01, 0.02, 0.02))
})

test_that("a jump landing exactly on a sample is set to its midpoint", {
  ph <- 2 * pi * c(0, 0.25, 0.5, 0.75)
  expect_equal(wave_square(ph), c(0, 1, 0, -1))
  expect_equal(wave_saw(ph),    c(0, 0.5, 0, -0.5))
  expect_equal(wave_square(0),  1)             # 1 sample: step unknown, naive
})
