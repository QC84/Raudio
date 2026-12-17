# Slope of the spectrum in dB per octave: mean power per FFT bin in the octave
# bands 100-200, 200-400, ..., 6400-12800 Hz, then a straight-line fit.
db_per_octave <- function(x, fs) {
  p  <- Mod(fft(x))^2
  hz <- (seq_along(p) - 1) * fs / length(x)
  lo <- 100 * 2^(0:6)
  db <- sapply(lo, \(l) 10 * log10(mean(p[hz >= l & hz < 2 * l])))
  unname(coef(lm(db ~ seq_along(lo)))[2])
}

test_that("each color has its spectral slope (0, -3, -6 dB/octave)", {
  set.seed(1)
  fs <- 48000
  expect_lt(abs(db_per_octave(noise_white(4, sampling_freq = fs), fs) -  0), 0.5)
  expect_lt(abs(db_per_octave(noise_pink(4,  sampling_freq = fs), fs) + 3.01), 0.5)
  expect_lt(abs(db_per_octave(noise_brown(4, sampling_freq = fs), fs) + 6.02), 0.5)
  expect_lt(abs(db_per_octave(noise_colored(4, exponent = 0.5, sampling_freq = fs), fs) + 1.51), 0.5)
})

test_that("output length and level: -20 dBFS RMS, far from clipping", {
  set.seed(2)
  for (gen in list(noise_white, noise_pink, noise_brown)) {
    x <- gen(0.5, sampling_freq = 48000)
    expect_length(x, 24000)
    expect_lt(abs(level_db(x) + 20), 0.2)          # white: on average
    expect_lt(max(abs(x)), 1)
  }
  expect_equal(level_db(noise_pink(0.5)),  -20)    # colored: exactly
  expect_equal(level_db(noise_brown(0.5)), -20)
})

test_that("the level does not depend on the duration", {
  set.seed(5)
  expect_equal(level_db(noise_brown(0.1)), level_db(noise_brown(2)))
})

test_that("nothing below f_min, no DC", {
  set.seed(3)
  fs <- 48000
  x  <- noise_brown(4, f_min = 40, sampling_freq = fs)   # 192000 = nextn(): no truncation
  p  <- Mod(fft(x))^2
  hz <- (seq_along(p) - 1) * fs / length(x)
  expect_lt(sum(p[hz < 39]) / sum(p[hz <= fs / 2]), 1e-12)
})

test_that("set.seed() makes noise reproducible", {
  set.seed(4); a <- noise_pink(0.1)
  set.seed(4); b <- noise_pink(0.1)
  expect_identical(a, b)
})

test_that("bad arguments are refused", {
  expect_error(noise_white(0))
  expect_error(noise_pink(1, f_min = 30000, sampling_freq = 48000), "Nyquist")
  expect_error(noise_colored(1, exponent = NA))
})
