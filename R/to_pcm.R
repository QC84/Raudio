# to_pcm(): signal in [-1, 1] (vector = mono, matrix = one column per channel)
# to raw interleaved little-endian PCM bytes. Format, channels and sampling
# frequency are stored as attributes so play() can read them.
# A vector with channels > 1 is copied to every channel (mono on all speakers).
to_pcm <- function(x, format = c("s16", "s32", "f32"),
                   channels = if (is.matrix(x)) ncol(x) else 1,
                   sampling_freq = .fs()) {
  format <- match.arg(format)
  .check_numeric(x)
  .check_number(channels, positive = TRUE, whole = TRUE)
  .check_number(sampling_freq, positive = TRUE, whole = TRUE)

  m <- if (is.matrix(x)) x else matrix(x, nrow = length(x), ncol = channels)
  if (ncol(m) != channels) stop("x has ", ncol(m), " columns but channels = ", channels, call. = FALSE)
  if (any(abs(m) > 1)) warning("signal exceeds [-1, 1]: clipping", call. = FALSE)
  m[] <- pmin(pmax(m, -1), 1)

  v <- as.vector(t(m))   # interleave: L R L R ...
  bytes <- switch(format,
    s16 = writeBin(as.integer(round(v * 32767)),      raw(), size = 2, endian = "little"),
    s32 = writeBin(as.integer(round(v * 2147483647)), raw(), size = 4, endian = "little"),
    f32 = writeBin(v,                                 raw(), size = 4, endian = "little"))
  structure(bytes, format = format, channels = channels, sampling_freq = sampling_freq)
}
