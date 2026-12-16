test_that("dB conversions are inverse and follow 20*log10", {
  expect_equal(amp_to_db(0.1), -20)
  expect_equal(db_to_amp(amp_to_db(0.37)), 0.37)
  expect_equal(amp_to_db(2), 6.0206, tolerance = 1e-4)
})

test_that("level_db knows the classic crest factors", {
  ph <- accumulate_phase(1000, duration = 1, sampling_freq = 48000)   # 1000 whole cycles
  expect_equal(level_db(wave_sine(ph)), -3.0103, tolerance = 1e-3)    # RMS = 1/sqrt(2)
  expect_equal(level_db(wave_square(ph, antialias = FALSE)), 0)
  expect_equal(level_db(wave_sine(ph), "peak"), 0)
  expect_equal(level_db(0), -Inf)
})

test_that("normalize hits the target exactly, by rms or peak", {
  set.seed(1)
  x <- noise_pink(1)
  expect_equal(level_db(normalize(x)), -20)
  expect_equal(level_db(normalize(x, -6, by = "peak"), "peak"), -6)
})

test_that("normalize keeps channels and their balance", {
  m <- cbind(L = c(0.1, -0.1, 0.1), R = c(0.2, -0.2, 0.2))
  y <- normalize(m)
  expect_equal(dim(y), dim(m))
  expect_equal(unname(y[, "R"] / y[, "L"]), c(2, 2, 2))
})

test_that("normalize refuses silence and warns on clipping", {
  expect_error(normalize(rep(0, 10)), "silence")
  ph <- accumulate_phase(1000, duration = 0.1, sampling_freq = 48000)
  expect_warning(normalize(wave_sine(ph), 0), "clips")      # sine at 0 dBFS RMS peaks at +3
})

test_that("gain_db scales by 10^(db/20)", {
  expect_equal(gain_db(1, -20), 0.1)
})
