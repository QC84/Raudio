# 2. Air to numbers

*How a smooth curve becomes a list of numbers, and what it costs.*

A computer cannot store a continuous curve: there are infinitely many points
on it. Digital audio makes two simplifications. It looks at the curve only at
regular instants (**sampling**), and it rounds each value to one of a limited
set of levels (**quantisation**).

## Sampling: looking at regular instants

We measure the signal $f_s$ times per second, the **sampling frequency**. The
time between two samples is $T_s = 1/f_s$, and sample number $n$ is the value
at time $n T_s$:

```math
x[n] = x(n T_s) = x\!\left(\frac{n}{f_s}\right)
```

Raudio uses $f_s$ = 48 000 Hz by default: 48 000 numbers per second, per
channel. One option changes it everywhere:

```r
options(raudio.sampling_freq = 44100)   # CD rate
```

Every function reads that default through a tiny helper in `R/options.R`:

```r
.opt_sampling_freq <- function() getOption("raudio.sampling_freq", 48000)
```

Every option gets such a helper, named `.opt_<name>()`, so one search
(`git grep -n '\.opt_'`) finds every place that reads an option.

## The Nyquist frequency

How fast must we sample? A sampled sine needs more than two samples per cycle,
at least one up and one down, to be told apart from silence or from a slower sine. That
gives the most important number in digital audio, the **Nyquist frequency**:

```math
f_N = \frac{f_s}{2}
```

The sampling theorem (Nyquist, Shannon) says: a signal containing only
frequencies below $f_N$ can be rebuilt *exactly* from its samples. Nothing is
lost between the dots.

Above $f_N$, things go wrong in a specific way. A frequency $f$ just above
$f_N$ produces exactly the same samples as a lower one, its mirror image:

```math
f_\text{heard} = |f - k f_s| \quad \text{for the integer } k \text{ that brings it into } [0, f_N]
```

At 48 kHz, a 30 kHz tone gives the same samples as an 18 kHz tone (a cosine
exactly the same, a sine upside down). This
masquerade is **aliasing**, and chapter 6 is all about it.

## Why 44.1 or 48 kHz?

We hear up to about 20 kHz, so $f_s$ must be above 40 kHz. The extra margin
leaves room for the analogue filters in converters, which cannot cut
instantly from "pass" to "block". 44.1 kHz came with the CD; 48 kHz with video,
and it is the usual default of PipeWire, so it is Raudio's too.

## Quantisation: rounding the values

Each sample must also be stored with a finite number of bits. With $N$ bits
there are $2^N$ levels; 16 bits gives 65 536 (Raudio uses 65 535 of them,
from -32 767 to 32 767, so that +1 and -1 map symmetrically). Rounding to the
nearest level adds a small error. In a rich, busy signal that error is random
from one sample to the next and is heard as a faint hiss: **quantisation
noise**. With that assumption, for a full-scale sine, the ratio of signal to
noise is about

```math
\text{SNR} \approx 6.02\,N + 1.76 \ \text{dB}
```

Each extra bit buys about 6 dB: 16 bits give about 98 dB, 24 bits about
146 dB, more than the ear's whole range.

Inside R, Raudio computes everything in double precision (53-bit mantissa),
so quantisation happens only once, at the very end, in `to_pcm()` (chapter 11).
For 16-bit output, the scaling is a single line:

```r
s16 = writeBin(as.integer(round(v * 32767)), raw(), size = 2, endian = "little")
```

`v * 32767` maps $[-1, 1]$ onto the integer range, `round()` is the
quantisation itself.

## Try it: fewer bits, and dither

Round a sine to 4 bits (15 levels). The formula predicts an SNR of only about
26 dB, but listen: what appears is not a hiss. A pure tone repeats, so its
rounding error repeats with it. The error is a *distortion* of the tone, heard
as a gritty buzz of extra harmonics.

```r
x <- accumulate_phase(note_to_freq("Eb4"), duration = 2) |> wave_sine() |> gain(0.9)
bits <- 4
q <- 2^(bits - 1) - 1               # 7 steps each side of zero
crushed <- round(x * q) / q         # quantise
crushed |> to_pcm() |> play()
```

The cure is **dither**: add a tiny random signal *before* rounding. The error
then no longer follows the tone; it becomes a steady hiss, slightly stronger in
total, but the tone itself stays clean. The usual recipe adds the difference of
two uniform random numbers (a triangular distribution, up to one step each way):

```r
n <- length(x)
dithered <- round(x * q + runif(n) - runif(n)) / q   # TPDF dither, then quantise
dithered |> to_pcm() |> play()
```

At 16 bits the same error sits near -98 dBFS, far below anything in these
demos, so Raudio's `to_pcm()` does not dither (yet).

## Hear and see

| Demo | Hear | See |
|---|---|---|
| `rate44k` | the same note at 44.1 kHz instead of 48 kHz | the summary line shows 44100 Hz; the spectrum peak does not move |
| `hi_saw_naive` | faint off-key tones above a high note | spectrum: aliases, the price of ignoring Nyquist (chapter 6) |

## Takeaways

- Sampling at $f_s$ captures every frequency below $f_N = f_s / 2$, exactly.
- Above $f_N$, frequencies fold back and pretend to be lower ones: aliasing.
- Quantisation adds an error; each bit gives about 6 dB of clean range.
- On a pure tone that error is distortion; dither turns it into a gentle hiss.
- Raudio samples at 48 kHz, computes in doubles, and quantises only at the end.
