test_that("note_to_freq follows scientific pitch", {
  expect_equal(note_to_freq("A-4"), 440)
  expect_equal(note_to_freq("A-5"), 880)
  expect_equal(note_to_freq("Bb3"), note_to_freq("A#3"))
  expect_equal(note_to_freq("A-4", fine_tune = 1200), 880)
  expect_error(note_to_freq("H-4"))
})

test_that("beats_to_sec converts tempo", {
  expect_equal(beats_to_sec(2, bpm = 120), 1)
})

test_that("accumulate_phase has the right length and start", {
  ph <- accumulate_phase(440, duration = 1, sampling_freq = 48000, phase0 = 0.5)
  expect_length(ph, 48000)
  expect_equal(ph[1], 0.5)
  expect_warning(accumulate_phase(30000, duration = 0.01, sampling_freq = 48000))
})

test_that("apply_adsr ends at exactly 0 and keeps the length", {
  x <- apply_adsr(rep(1, 48000), sampling_freq = 48000)
  expect_length(x, 48000)
  expect_equal(tail(x, 1), 0)
  expect_lte(max(x), 1)
})

test_that("apply_adsr exp and linear curves behave", {
  one <- rep(1, 48000)
  lin <- apply_adsr(one, attack = 0.1, curve = "linear", sampling_freq = 48000)
  ex  <- apply_adsr(one, attack = 0.1, curve = "exp",    sampling_freq = 48000)
  expect_equal(tail(lin, 1), 0)
  expect_equal(tail(ex, 1), 0)
  expect_equal(lin[2400], 0.5, tolerance = 1e-3) # halfway through a linear attack
  expect_gt(ex[2400], 0.9)                       # exp attack is ~92% there already
})

test_that("to_pcm produces the right number of bytes", {
  expect_length(to_pcm(rep(0, 100), format = "s16"), 200)
  expect_length(to_pcm(rep(0, 100), format = "f32"), 400)
})

test_that("to_pcm stores channels and rate; play rejects non-PCM", {
  p <- to_pcm(cbind(0, 0), sampling_freq = 44100)
  expect_equal(attr(p, "channels"), 2)
  expect_equal(attr(p, "sampling_freq"), 44100)
  expect_error(to_pcm(0, channels = 1.5), "whole")
  expect_error(play(c(0, 0.1)), "to_pcm")   # fails before pw-play is needed: OK on CI
})
