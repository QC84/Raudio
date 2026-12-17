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

test_that("to_pcm encodes exact bytes: little-endian, interleaved, clipped", {
  # s16: +1 -> 32767 = 0x7FFF, stored low byte first: ff 7f.  -1 -> -32767 = 0x8001: 01 80
  expect_equal(as.vector(to_pcm(c(1, -1, 0))), as.raw(c(0xff,0x7f, 0x01,0x80, 0x00,0x00)))
  expect_equal(as.vector(to_pcm(cbind(1, 0))), as.raw(c(0xff,0x7f, 0x00,0x00)))  # L then R
  expect_equal(as.vector(to_pcm(1, format = "s32")), as.raw(c(0xff,0xff,0xff,0x7f)))
  f <- to_pcm(0.5, format = "f32")
  expect_equal(readBin(as.vector(f), "double", size = 4, endian = "little"), 0.5)
  expect_warning(p <- to_pcm(c(2, -2)), "clipping")
  expect_equal(as.vector(p), as.raw(c(0xff,0x7f, 0x01,0x80)))   # clipped to +-1
})

test_that("waveforms are aligned on the sine (quarter cycles)", {
  ph <- 2 * pi * c(0, 0.25, 0.5, 0.75)
  expect_equal(wave_sine(ph),     c(0, 1, 0, -1))
  expect_equal(wave_triangle(ph, antialias = FALSE), c(0, 1, 0, -1))   # same key points as the sine
  expect_equal(wave_saw(ph,      antialias = FALSE), c(0, 0.5, -1, -0.5))
  expect_equal(wave_square(ph,   antialias = FALSE), c(1, 1, -1, -1))
})

test_that("accumulate_phase steps by 2*pi*f/fs and needs a duration", {
  ph <- accumulate_phase(440, duration = 0.01, sampling_freq = 48000)
  expect_equal(diff(ph[1:2]), 2 * pi * 440 / 48000)
  expect_length(accumulate_phase(c(100, 200, 300), sampling_freq = 1000), 3)  # vector freq
  expect_error(accumulate_phase(440), "duration is required")
})

test_that("apply_adsr cuts attack and decay on a short note; release starts from there", {
  # 0.6 s at 1 kHz: m = 600 - 200 = 400 samples before the release,
  # less than the 500-sample attack alone
  x <- apply_adsr(rep(1, 600), attack = 0.5, decay = 0.5, release = 0.2,
                  curve = "linear", sampling_freq = 1000)
  expect_equal(x[1:400], (0:399) / 499)        # first 400 samples of the attack
  expect_equal(x[401], x[400])                 # release starts from the level reached
  expect_equal(x[600], 0)
})

test_that("Nyquist and ignored-duration warnings", {
  expect_warning(accumulate_phase(24000, duration = 0.01, sampling_freq = 48000), "Nyquist")
  expect_warning(accumulate_phase(c(100, 200), duration = 1, sampling_freq = 1000),
                 "duration ignored")
})

test_that("to_pcm copies a mono vector to every channel", {
  p <- to_pcm(c(1, 0), channels = 2)
  expect_equal(as.vector(p), as.raw(c(0xff,0x7f, 0xff,0x7f, 0x00,0x00, 0x00,0x00)))
})

test_that("apply_adsr treats each channel the same and rejects long releases", {
  m <- apply_adsr(cbind(rep(1, 48000), rep(-1, 48000)), sampling_freq = 48000)
  expect_equal(m[, 2], -m[, 1])
  expect_error(apply_adsr(rep(1, 100), sampling_freq = 48000), "release is longer")
})

test_that("inspect reports levels and passes the signal through", {
  expect_message(out <- inspect(c(0.5, -0.5), sampling_freq = 48000), "peak -6.0 dBFS")
  expect_equal(out, c(0.5, -0.5))
  expect_warning(suppressMessages(inspect(2)), "clip")
  expect_message(inspect(c(0, 0), sampling_freq = 48000), "peak -Inf dBFS")
})

test_that("gain, note_to_freq and validators give exact values and messages", {
  expect_equal(gain(c(1, -1), 0.5), c(0.5, -0.5))
  expect_equal(note_to_freq("C-4"), 261.6255653, tolerance = 1e-8)   # middle C
  expect_warning(cb <- note_to_freq("Cb4"), "unusual")
  expect_equal(cb, note_to_freq("B-3"))
  expect_error(note_to_freq("H-4"), "like 'C-4'")
  expect_error(gain(1, NA), "single finite number")
})
