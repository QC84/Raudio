# 7. Noise

*Sounds with no pitch at all, and why they come in colours.*

Wind, rain, a hi-hat, the hiss of a tape: no repeating shape, no fundamental,
no harmonics. Just randomness. Yet noises do not all sound alike, and the
difference, again, is in how their energy spreads over frequency.

## The idea: the spectrum of randomness

A random signal has no fixed harmonics, but on average it has a **power
spectral density** (PSD): how much power sits around each frequency, per hertz.
Noises are named by the shape of that curve. White and pink borrow from light:
white light holds every colour equally, pink light leans to the red, low end.
Brown is a pun: it comes from *Brownian* motion (after the botanist Robert
Brown), the random walk that this noise follows.

| Noise | PSD | Slope | Sound |
|---|---|---|---|
| white | flat | 0 dB/octave | bright hiss |
| pink | $\propto 1/f$ | -3 dB/octave | balanced, like rain |
| brown | $\propto 1/f^2$ | -6 dB/octave | deep rumble, like surf |

Why does *flat* white noise sound so bright? Because each octave holds twice as
many hertz as the one below: 10 to 20 kHz is 10 000 Hz wide, 20 to 40 Hz only
20 Hz. Same power per hertz means twice the power per octave going up.

Pink noise fixes this: with $\text{PSD} \propto 1/f$, the power in any octave
is the same,

```math
\int_{f}^{2f} \frac{d\nu}{\nu} = \ln 2 \quad \text{whatever } f
```

which our octave-minded ears hear as "balanced". In general, a PSD in
$1/f^\beta$ falls by $10 \log_{10} 2^\beta \approx 3\beta$ dB per octave.

These slopes are *per hertz*, as an FFT spectrum shows them. An analyser that
sums each octave (or third of an octave) shows pink noise flat, and white
noise rising by 3 dB per octave.

## White noise: independent samples

If every sample is drawn at random, independently of all the others, no
frequency is favoured: the spectrum is flat. In `R/noise_white.R`:

```r
noise_white <- function(duration, sampling_freq = .opt_sampling_freq()) {
  a <- sqrt(3) * .noise_rms                    # .noise_rms = 0.1, i.e. -20 dBFS
  stats::runif(.n_samples(duration, sampling_freq), -a, a)
}
```

A uniform draw in $[-a, a]$ has an RMS of $a / \sqrt{3}$, so this lands at
-20 dBFS RMS, Raudio's reference level (chapter 8). All the noise generators
come out at that level.

Randomness comes from R's generator: call `set.seed(1)` first to get the same
noise every time.

## Coloured noise: shaping the spectrum directly

Offline, we can build the spectrum we want and convert it to a signal in one
go, with the inverse fast Fourier transform (FFT):

1. For each frequency bin $f_j$, draw a random complex number with Gaussian
   real and imaginary parts: a random amplitude *and* a random phase.
2. Scale it by $f_j^{-\beta/2}$. Amplitude is the square root of power, so the
   power follows $1/f_j^\beta$.
3. Inverse FFT, keep the real part, scale it to -20 dBFS RMS.

```math
X_j = (a_j + i\, b_j)\, f_j^{-\beta/2}, \qquad a_j, b_j \sim \mathcal{N}(0, 1)
```

The core of `noise_colored()`:

```r
N   <- stats::nextn(max(n, 2))      # FFT-friendly length (factors 2, 3, 5 only): fast
m   <- N %/% 2                      # positive bins 1 .. m
f   <- seq_len(m) * sampling_freq / N
amp <- ifelse(f < f_min, 0, f^(-exponent / 2))
X   <- c(0,                                                    # DC
         complex(real = stats::rnorm(m), imaginary = stats::rnorm(m)) * amp,
         rep(0, N - m - 1))                                    # negative bins empty
x <- Re(stats::fft(X, inverse = TRUE))[seq_len(n)]
x * .noise_rms / sqrt(mean(x^2))                               # -20 dBFS RMS
```

`exponent` is $\beta$: 0 gives Gaussian white noise (above `f_min`), 1 pink, 2 brown, and any
value in between works. `noise_pink()` and `noise_brown()` are just
`noise_colored()` with 1 and 2.

Bins below `f_min` (20 Hz by default) are left empty. Below 20 Hz we hear
nothing, but in brown noise those bins would carry most of the power: a slow
drift that takes most of the RMS and leaves the audible part quieter.

Brown noise has another face: it is *integrated* white noise, a random walk,
each sample a small random step from the previous one. Integrating divides
amplitude by $f$, so power by $f^2$: same colour, other road.

## Stereo noise

Two independent noises, one per ear, sound wide and all around you. The same
noise in both ears collapses to a single point in the middle of your head. The
brain compares the two ears to place a sound in space.

```r
cbind(L = noise_pink(2), R = noise_pink(2))       # wide
x <- noise_pink(2); cbind(L = x, R = x)            # centred
```

## Hear and see

| Demo | Hear | See |
|---|---|---|
| `noise_white` | bright hiss | spectrum: flat |
| `noise_pink` | balanced, like rain | spectrum: -3 dB/octave |
| `noise_brown` | deep rumble | spectrum: -6 dB/octave |
| `noise_brown_dc` | brown without the 20 Hz floor: quieter | waveform: slow wander away from zero |
| `noise_burst` | a percussive "tss" | waveform: a short burst |
| `noise_wide`, `noise_mono` | wide vs centred | waveform: L and R differ vs identical |

## Takeaways

- Noise has no pitch, but it has a spectrum: its colour.
- White is flat per hertz, pink flat per octave, brown falls 6 dB per octave.
- Offline, the simplest way to colour noise is to draw its spectrum and
  inverse-FFT it.
