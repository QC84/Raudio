# 11. Numbers back to sound

*The last few metres: from an R vector to the loudspeaker.*

Our signal is a vector of doubles between -1 and 1. The sound card wants a
stream of bytes in an agreed format. Three steps bridge the gap: convert to
**PCM** bytes, optionally save them as a **WAV** file, and **play** them.

## PCM: Pulse Code Modulation

PCM is the plainest possible format: the samples, one after the other, each
written as a number with a fixed size. Raudio offers three formats:

| Format | Each sample | Range | Scaling |
|---|---|---|---|
| `s16` | 16-bit signed integer | -32 768 .. 32 767 (Raudio uses ±32 767) | $x \cdot 32767$, rounded |
| `s32` | 32-bit signed integer | about $\pm 2.1 \cdot 10^9$ | $x \cdot 2147483647$, rounded |
| `f32` | 32-bit float | -1 .. 1 by convention (full scale) | none |

Integer formats are where quantisation happens (chapter 2), and where anything
outside $[-1, 1]$ must be **clipped**: cut flat at the limit, which sounds
harsh. `to_pcm()` warns when it has to.

### Interleaving

With several channels, samples are sent frame by frame: left, right, left,
right... In R, a stereo signal is a matrix with one column per channel, and
reading its transpose column by column gives exactly that order:

```r
m <- cbind(L = c(1, 2, 3), R = c(10, 20, 30))
as.vector(t(m))        # 1 10 2 20 3 30
```

### Endianness

A 16-bit number takes two bytes. Which comes first? On PCs and in WAV files,
the **little** end: the least significant byte first. 0.5 becomes
$0.5 \cdot 32767 = 16383.5$, rounded to 16384 = `0x4000`, and is written as the
bytes `00 40`.

### The code

`R/to_pcm.R`, checks left out:

```r
to_pcm <- function(x, format = c("s16", "s32", "f32"),
                   channels = if (is.matrix(x)) ncol(x) else 1,
                   sampling_freq = .opt_sampling_freq()) {
  format <- match.arg(format)
  m <- if (is.matrix(x)) x else matrix(x, nrow = length(x), ncol = channels)
  m[] <- pmin(pmax(m, -1), 1)                          # clip
  v <- as.vector(t(m))                                 # interleave: L R L R ...
  bytes <- switch(format,
    s16 = writeBin(as.integer(round(v * 32767)),      raw(), size = 2, endian = "little"),
    s32 = writeBin(as.integer(round(v * 2147483647)), raw(), size = 4, endian = "little"),
    f32 = writeBin(v,                                 raw(), size = 4, endian = "little"))
  structure(bytes, format = format, channels = channels, sampling_freq = sampling_freq)
}
```

The last line matters: raw bytes alone do not say how to read them. So the
format, the number of channels and the sampling rate travel *with* the bytes,
as R attributes. The next steps read them from there.

## WAV: PCM with a label

A WAV file is PCM bytes behind a 44-byte header that says how to read them.
All numbers in it are little-endian:

| Offset | Bytes | Content |
|---|---|---|
| 0 | 4 | `RIFF` |
| 4 | 4 | file size - 8 |
| 8 | 4 | `WAVE` |
| 12 | 4 | `fmt ` (with the space) |
| 16 | 4 | 16: size of the format block |
| 20 | 2 | 1 = integer PCM, 3 = float |
| 22 | 2 | channels |
| 24 | 4 | sampling rate |
| 28 | 4 | bytes per second |
| 32 | 2 | bytes per frame (one sample on every channel) |
| 34 | 2 | bits per sample |
| 36 | 4 | `data` |
| 40 | 4 | size of the samples, in bytes |
| 44 | ... | the PCM bytes, as they are |

`write_wav()` builds exactly this, from the attributes of the PCM:

```r
header <- c(
  charToRaw("RIFF"), .u32(36 + n), charToRaw("WAVE"),
  charToRaw("fmt "), .u32(16),
  .u16(if (fmt == "f32") 3 else 1),
  .u16(ch), .u32(fs), .u32(fs * block),
  .u16(block), .u16(bits),
  charToRaw("data"), .u32(n))
```

This is the minimal header. The WAV specification recommends an extended one
(`WAVE_FORMAT_EXTENSIBLE`) for more than two channels or more than 16 bits, and
an extra `fact` chunk for float data; every common reader accepts the simple
version.

`.u16()` and `.u32()` write unsigned little-endian integers byte by byte, with
plain arithmetic: $v \bmod 256$, then $\lfloor v / 256 \rfloor \bmod 256$, and so on.

## Playing: a pipe to PipeWire

PipeWire's `pw-play` can read raw PCM from its standard input, if told the
rate, the channels and the format. R can open a **pipe** to a command and write
bytes into it, as if it were a file. From `R/play.R`:

```r
cmd <- sprintf("pw-play --raw --rate %d --channels %d --format %s -",
               as.integer(sampling_freq), as.integer(attr(pcm, "channels")),
               attr(pcm, "format"))
con <- pipe(cmd, open = "wb")
writeBin(as.vector(pcm), con)
status <- close(con)                 # waits for pw-play to finish
```

The final `-` tells pw-play to read from standard input. Closing the pipe waits
for playback to end and returns pw-play's exit status.

Since `write_wav()` returns the PCM unchanged, saving and playing chain:

```r
x |> inspect() |> to_pcm() |> write_wav("out/note.wav") |> play()
```

`inspect()` prints the duration, number of samples, rate, channels, peak and
RMS, and warns if the peak is above 0 dBFS, before the PCM step clips it.

## Hear and see

Every demo ends with this chain: `inspect()`, `to_pcm()`, `write_wav()`,
`play()`.

| Demo | Hear | See |
|---|---|---|
| `stereo` | sine on the left, saw on the right | the WAV has two channels |
| `rate44k` | the same pitch at 44.1 kHz | the WAV header says 44 100 Hz |

## Takeaways

- PCM is just samples as fixed-size numbers, interleaved, little-endian.
- A WAV file is PCM behind a 44-byte header describing it.
- Raudio keeps format, channels and rate attached to the bytes, so
  `write_wav()` and `play()` need nothing else.
