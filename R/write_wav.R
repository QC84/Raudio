# write_wav(): save PCM bytes from to_pcm() as a WAV file (RIFF/WAVE, 44-byte header).
# s16/s32 -> integer PCM (format tag 1), f32 -> IEEE float (format tag 3).
# Format, channels and rate come from the PCM's attributes. Returns pcm invisibly.
write_wav <- function(pcm, path) {
  if (!is.raw(pcm) || is.null(attr(pcm, "format")) || is.null(attr(pcm, "channels")) ||
      is.null(attr(pcm, "sampling_freq")))
    stop("pcm must come from to_pcm()", call. = FALSE)
  if (!is.character(path) || length(path) != 1) stop("path must be a single file path", call. = FALSE)

  fmt   <- attr(pcm, "format")
  ch    <- attr(pcm, "channels")
  fs    <- attr(pcm, "sampling_freq")
  bits  <- if (fmt == "s16") 16 else 32
  block <- ch * bits / 8                 # bytes per frame (one sample on every channel)
  n     <- length(pcm)                   # data size in bytes
  if (n %% block != 0) stop("pcm size is not a whole number of frames", call. = FALSE)
  if (36 + n > 2^32 - 1) stop("too long for WAV (4 GiB limit)", call. = FALSE)

  header <- c(
    charToRaw("RIFF"), .u32(36 + n), charToRaw("WAVE"),   # RIFF size = file size - 8
    charToRaw("fmt "), .u32(16),                          # fmt chunk: 16 bytes follow
    .u16(if (fmt == "f32") 3 else 1),                     # 1 = integer PCM, 3 = IEEE float
    .u16(ch), .u32(fs), .u32(fs * block),                 # channels, Hz, bytes per second
    .u16(block), .u16(bits),                              # bytes per frame, bits per sample
    charToRaw("data"), .u32(n))                           # then the samples, as is

  con <- file(path, "wb")
  on.exit(close(con))
  writeBin(c(header, as.vector(pcm)), con)   # as.vector() drops the attributes
  message("[raudio] Saved ", path)
  invisible(pcm)
}

# Unsigned little-endian integers as raw bytes. Done with arithmetic because
# writeBin() only writes signed integers (max 2^31 - 1), and WAV sizes go to 2^32 - 1.
.u16 <- function(v) as.raw((v %/% 256^(0:1)) %% 256)
.u32 <- function(v) as.raw((v %/% 256^(0:3)) %% 256)
