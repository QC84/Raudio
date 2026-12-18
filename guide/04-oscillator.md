# 4. The oscillator

*Where a note becomes a stream of numbers.*

Every synthesiser starts with an oscillator: something that repeats a shape,
over and over, a given number of times per second. In Raudio, as in most
digital synths, the oscillator is split in two jobs:

1. **Keep track of where we are in the cycle.** That is the *phase*.
2. **Turn that position into a value.** That is the *waveform*.

This chapter is about the first job, and about the simplest waveform of all,
the sine.

## The idea: a point going round a circle

Picture a point going round a circle at constant speed. Its angle from the
start is the phase $\varphi$, in radians: one full turn is $2\pi$. Its height
is $\sin\varphi$, which goes smoothly from 0 up to 1, down to -1 and back.
That height, plotted against time, is a sine wave.

If the point makes $f$ turns per second, the angle grows by $2\pi f$ radians
per second. With a starting angle $\varphi_0$:

```math
\varphi(t) = \varphi_0 + 2\pi f t
\qquad
x(t) = \sin \varphi(t)
```

## From seconds to samples

A computer does not see continuous time. It looks at the signal $f_s$ times
per second (chapter 2), at the instants $t = n / f_s$. Between two samples the
angle grows by a fixed step:

```math
\Delta\varphi = \frac{2\pi f}{f_s}
```

At $f$ = 440 Hz and $f_s$ = 48 000 Hz, that is 0.0576 rad per sample: one
cycle takes $48000 / 440 \approx 109$ samples.

So the phase of sample $n$ is just the starting phase plus $n$ steps. And here
is the key move: instead of multiplying, we **add the steps one by one**:

```math
\varphi[0] = \varphi_0
\qquad
\varphi[n] = \varphi[n-1] + \frac{2\pi f[n-1]}{f_s}
```

This is *phase accumulation*. With a constant $f$ it gives exactly
$\varphi_0 + 2\pi f n / f_s$. Its power shows when $f$ changes from one sample
to the next: each step simply uses the frequency of the moment.

## Why add, and not multiply?

Take a sweep from 100 Hz to 10 kHz and try the "obvious" formula
$\sin(2\pi f(t)\, t)$, with $f$ now changing over time.

The pitch we hear is the *speed* of the phase: the instantaneous frequency is
$\frac{1}{2\pi}\frac{d\varphi}{dt}$. With $\varphi = 2\pi f(t)\, t$, the
product rule gives

```math
f_\text{heard}(t) = f(t) + t\, f'(t)
```

The extra term $t\, f'(t)$ grows with time. For our exponential sweep over
2 seconds, the note ends near 56 kHz instead of 10 kHz. It crosses the Nyquist
frequency (24 kHz) around 1.7 s, and from there it folds back down (chapter 6).

Accumulation has no such term: the phase is the running sum (the integral) of
the frequency, so its speed **is** the frequency, at every sample.

```math
\varphi(t) = \varphi_0 + 2\pi \int_0^t f(\tau)\, d\tau
```

Try it in an R session (`pkgload::load_all()` first):

```r
fs <- 48000
t  <- (0:(2 * fs - 1)) / fs                 # 2 s of sample times
f  <- 100 * 100^(t / 2)                     # 100 Hz -> 10 kHz, exponential
wrong <- sin(2 * pi * f * t)                # phase = 2 pi f(t) t
right <- wave_sine(accumulate_phase(f))     # phase = running sum of steps
wrong |> normalize(-20) |> to_pcm() |> play()
right |> normalize(-20) |> to_pcm() |> play()
```

## The code

`R/accumulate_phase.R`, with the input checks left out:

```r
accumulate_phase <- function(freq, duration = NULL,
                             sampling_freq = .opt_sampling_freq(), phase0 = 0) {
  n <- if (length(freq) > 1) length(freq) else round(duration * sampling_freq)
  step <- 2 * pi * rep_len(freq, n) / sampling_freq
  phase0 + c(0, cumsum(step[-n]))
}
```

Line by line:

- `freq` is either one number (a steady note, then `duration` says how long),
  or one number per sample (a glide, a vibrato: any pitch curve).
- `step` is $\Delta\varphi$ for every sample. `rep_len()` repeats a single
  frequency $n$ times.
- `cumsum()` is the running sum: it does the accumulation in one vectorised
  call, with no R loop.
- `c(0, ... step[-n])` makes the first sample sit exactly at `phase0`, and
  each later one one step further.

The phase is never wrapped back into $[0, 2\pi)$: it just keeps growing. R
stores it as a double (about 16 significant digits), so even after 10 minutes
at 20 kHz the rounding shifts the pitch by around a hundred-thousandth of a
cent. The waveforms take the phase modulo $2\pi$ themselves when they need it.

If any frequency is above $f_s / 2$, `accumulate_phase()` warns: that note
cannot be represented and will alias (chapter 6).

## The sine

The second job is now one line, in `R/wave_sine.R`:

```r
wave_sine <- function(phase) sin(phase)
```

A sine contains a single frequency and nothing else. Every other waveform in
Raudio reads the same phase, and is aligned on the sine: at phase 0 the sine,
the saw and the triangle cross zero going up, and the square starts its +1
half. So `phase0` means the same thing for every waveform.

A complete note, from name to speaker:

```r
accumulate_phase(note_to_freq("Eb4"), duration = 2) |>   # 311 Hz, 2 s
  wave_sine() |>
  normalize(-20) |>                                       # chapter 8
  apply_adsr() |>                                         # chapter 9
  to_pcm() |> play()                                      # chapter 11
```

## Hear and see

| Demo | Hear | See |
|---|---|---|
| `sine` | a pure, flat tone | spectrum: a single peak at 311 Hz |
| `phase90` | one tone, no longer centred (use headphones) | waveform: the right channel peaks a quarter cycle before the left |
| `rate44k` | the same pitch as at 48 kHz | spectrum: the peak does not move; the step $\Delta\varphi$ did |
| `sweep_saw` | a smooth glide from 100 Hz to 10 kHz | spectrogram: a curve rising steadily |

`phase90` uses `phase0 = pi / 2`: a sine started a quarter turn ahead is a
cosine. `rate44k` shows why $f_s$ sits in the step formula: change the
sampling rate, and the step changes so that the pitch does not.

## Takeaways

- An oscillator is a phase (where we are) plus a waveform (what value that gives).
- The phase grows by $2\pi f / f_s$ per sample; adding the steps one by one
  lets the frequency change at every sample, with no glitch.
- The sine is the simplest waveform: one frequency, no harmonics. Next stop:
  shapes with harmonics (chapter 5).
