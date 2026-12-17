hex <- function(s) as.raw(strtoi(strsplit(s, " ")[[1]], 16L))

read_back <- function(pcm) {
  f <- tempfile(fileext = ".wav")
  on.exit(unlink(f))
  write_wav(pcm, f)
  readBin(f, raw(), n = file.size(f))
}

test_that("s16 stereo: exact 44-byte header, then the PCM bytes", {
  pcm <- to_pcm(cbind(c(0, 0.5), c(-0.5, 1)), sampling_freq = 48000)   # 2 frames x 2 ch x 2 bytes
  b <- suppressMessages(read_back(pcm))
  expect_length(b, 44 + 8)
  expect_identical(b[1:44], c(
    charToRaw("RIFF"), hex("2c 00 00 00"), charToRaw("WAVE"),   # 36 + 8 = 44
    charToRaw("fmt "), hex("10 00 00 00"),                       # fmt size 16
    hex("01 00"), hex("02 00"),                                  # PCM, 2 channels
    hex("80 bb 00 00"), hex("00 ee 02 00"),                      # 48000 Hz, 192000 bytes/s
    hex("04 00"), hex("10 00"),                                  # 4 bytes/frame, 16 bits
    charToRaw("data"), hex("08 00 00 00")))                      # 8 data bytes
  expect_identical(b[45:52], as.vector(pcm))
})

test_that("f32 mono at 44.1 kHz: float tag 3, 32 bits, value survives", {
  pcm <- to_pcm(0.25, format = "f32", sampling_freq = 44100)
  b <- suppressMessages(read_back(pcm))
  expect_identical(b[21:36], c(
    hex("03 00"), hex("01 00"),                  # IEEE float, mono
    hex("44 ac 00 00"), hex("10 b1 02 00"),      # 44100 Hz, 176400 bytes/s
    hex("04 00"), hex("20 00")))                 # 4 bytes/frame, 32 bits
  expect_equal(readBin(b[45:48], "double", size = 4, endian = "little"), 0.25)
})

test_that("s32 is integer PCM on 32 bits", {
  b <- suppressMessages(read_back(to_pcm(0, format = "s32")))
  expect_identical(b[21:22], hex("01 00"))
  expect_identical(b[35:36], hex("20 00"))
})

test_that("helpers and errors", {
  expect_identical(.u32(2^32 - 1), hex("ff ff ff ff"))   # beyond signed 32-bit range
  expect_identical(.u16(258), hex("02 01"))
  expect_error(write_wav(1:3, tempfile()), "to_pcm")
  odd <- structure(as.raw(c(0, 0, 0)), format = "s16", channels = 1, sampling_freq = 48000)
  expect_error(write_wav(odd, tempfile()), "whole number of frames")
  f <- tempfile(fileext = ".wav")
  on.exit(unlink(f))
  expect_message(write_wav(to_pcm(0), f), "Saved")
})
