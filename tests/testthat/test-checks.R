# Internal helpers (R/checks.R, R/options.R), tested directly.

test_that(".check_* return their input invisibly when it is valid", {
  expect_invisible(.check_number(1))
  expect_identical(.check_number(2.5), 2.5)
  expect_identical(.check_numeric(c(0, 1)), c(0, 1))
  expect_identical(.check_sampling_freq(44100), 44100)
  expect_identical(.check_flag(FALSE), FALSE)
  expect_identical(.check_string("a.wav"), "a.wav")
  expect_identical(.check_note(c("C-4", "F#4", "Bb3")), c("C-4", "F#4", "Bb3"))
  p <- to_pcm(c(0, 0.5))
  expect_identical(.check_pcm(p), p)
})

test_that("error messages name the argument and say what is expected", {
  amount <- NA
  expect_error(.check_number(amount), "^amount must be a single finite number$")
  expect_error(.check_number(-1, positive = TRUE, arg = "q"), "^q must be a single positive")
  expect_error(.check_number(0.5, whole = TRUE, arg = "n"), "whole number")
  expect_error(.check_numeric(numeric(0), arg = "x"), "^x must be a non-empty")
  expect_error(.check_numeric(c(1, -1), non_negative = TRUE, arg = "f"), "non-negative")
  expect_error(.check_note("H-4", arg = "note"), "^note must be like 'C-4'")
})

test_that(".check_sampling_freq wants a positive whole number", {
  expect_error(.check_sampling_freq(44100.5, arg = "sampling_freq"),
               "^sampling_freq must be a single positive whole number$")
  expect_error(.check_sampling_freq(0, arg = "sampling_freq"), "positive")
  expect_error(accumulate_phase(440, 1, sampling_freq = 44100.5), "sampling_freq")
})

test_that(".check_flag, .check_string and .check_pcm reject bad values", {
  for (bad in list(NA, "yes", 1, c(TRUE, FALSE), NULL))
    expect_error(.check_flag(bad, arg = "antialias"), "^antialias must be TRUE or FALSE$")
  expect_error(wave_saw(0, antialias = "no"), "antialias must be TRUE or FALSE")
  for (bad in list(NA_character_, "", c("a", "b"), 1))
    expect_error(.check_string(bad, arg = "path"), "^path must be a single non-empty string$")
  expect_error(write_wav(to_pcm(0), ""), "path must be")
  p <- to_pcm(0)
  attr(p, "sampling_freq") <- NULL
  expect_error(.check_pcm(p, arg = "pcm"), "^pcm must come from to_pcm\\(\\)$")
})

test_that(".warn_nyquist only warns, at and above sampling_freq / 2", {
  expect_silent(.warn_nyquist(23999, 48000))
  expect_warning(out <- .warn_nyquist(24000, 48000), "Nyquist")
  expect_identical(out, 24000)
})

test_that(".n_samples rounds and refuses less than one sample", {
  expect_identical(.n_samples(0.5, 1000), 500)
  expect_error(.n_samples(1e-5, 1000), "less than one sample")
  expect_error(accumulate_phase(440, 1e-6, sampling_freq = 1000), "less than one sample")
})

test_that(".opt_sampling_freq reads the option, 48000 by default", {
  old <- options(raudio.sampling_freq = NULL)
  on.exit(options(old))
  expect_identical(.opt_sampling_freq(), 48000)
  options(raudio.sampling_freq = 44100)
  expect_identical(.opt_sampling_freq(), 44100)
  expect_length(noise_white(0.01), 441)
})
