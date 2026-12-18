# 5. Timbre

*Why a flute and a clarinet playing the same note sound different.*

Play the same Eb4 on a sine, a triangle, a square and a saw: the pitch is the
same, the colour is not. That colour is **timbre**, and it comes from
*harmonics*.

## The idea: every repeating shape is a sum of sines

Joseph Fourier's great insight: any shape that repeats $f$ times per second can
be built by adding sines at $f$, $2f$, $3f$, $4f$... each with its own amplitude.
The sine at $f$ is the **fundamental**: it sets the pitch. The others, at whole
multiples $k f$, are the **harmonics**: their amplitudes set the timbre.

```math
x(\varphi) = \sum_{k=1}^{\infty} a_k \sin(k \varphi)
```

A sine has a single term. Every other waveform is a recipe of harmonics.

## Three classic recipes

With all waves aligned on the sine (phase 0 = rising zero crossing, chapter 4),
the three classic shapes have strikingly simple recipes:

**Square**: odd harmonics only, falling as $1/k$.

```math
\text{square}(\varphi) = \frac{4}{\pi} \sum_{k = 1, 3, 5, \dots} \frac{\sin(k\varphi)}{k}
```

**Saw**: every harmonic, falling as $1/k$, alternating in sign.

```math
\text{saw}(\varphi) = \frac{2}{\pi} \sum_{k = 1}^{\infty} (-1)^{k+1} \frac{\sin(k\varphi)}{k}
```

**Triangle**: odd harmonics only, falling as $1/k^2$, alternating in sign.

```math
\text{triangle}(\varphi) = \frac{8}{\pi^2} \sum_{k = 1, 3, 5, \dots} (-1)^{(k-1)/2} \frac{\sin(k\varphi)}{k^2}
```

How fast the harmonics fall says how bright the sound is. Doubling $k$ (one
octave up) divides a $1/k$ amplitude by 2, which is -6 dB per octave; a
$1/k^2$ amplitude falls by 4, which is -12 dB per octave. So:

| Wave | Harmonics | Slope | Sound |
|---|---|---|---|
| sine | the fundamental only | none | pure, flat |
| triangle | odd, $1/k^2$ | -12 dB/octave | soft, flute-like |
| square | odd, $1/k$ | -6 dB/octave | hollow, clarinet-like |
| saw | all, $1/k$ | -6 dB/octave | bright, buzzy, brassy or string-like |

The square sounds "hollow" because it lacks the even harmonics; the saw has
them all, which makes it the richest raw material for filters (chapter 10).

## The code: shapes from the phase

Rather than summing sines, Raudio draws each shape directly from the position
in the cycle, $t = (\varphi / 2\pi) \bmod 1$, between 0 and 1. From
`R/waveforms.R` and `R/wave_*.R` (the naive shapes, before the anti-aliasing of chapter 6):

```r
.cycle_pos <- function(phase) (phase / (2 * pi)) %% 1   # position in cycle, [0, 1)
t <- .cycle_pos(phase)

square   <- 2 * (t < 0.5) - 1                           # +1, then -1
u        <- (t + 0.5) %% 1                               # 0 at the jump (t = 0.5)
saw      <- 2 * u - 1                                    # ramp up, then drop
triangle <- 1 - 4 * abs(((t + 0.25) %% 1) - 0.5)        # up, down, up
```

Each line is a straight-line drawing of the shape. The small offsets
(`+ 0.5`, `+ 0.25`) slide each shape so that it starts like the sine: at 0,
going up.

## Try it: building a square from sines

Add the odd harmonics one by one and watch a square appear. Near each jump the
sum overshoots by about 9 % of the jump (the square peaks near 1.18 instead of
1), however many terms you add: the Gibbs phenomenon.

```r
ph <- accumulate_phase(note_to_freq("Eb4"), duration = 2)
k  <- seq(1, 39, by = 2)                                 # odd harmonics, all below 24 kHz
sq <- Reduce(`+`, lapply(k, \(k) sin(k * ph) / k)) * 4 / pi
sq |> normalize(-20) |> apply_adsr() |> to_pcm() |> play()
```

This is *additive synthesis*: exact, and easy offline, but it needs one sine
per harmonic.

## Hear and see

| Demo | Hear | See |
|---|---|---|
| `sine` | pure tone | spectrum: one peak at 311 Hz |
| `baseline` | triangle: soft, flute-like | spectrum: odd harmonics, falling fast |
| `square` | hollow, clarinet-like | spectrum: odd harmonics only |
| `saw` | bright, buzzy | spectrum: every harmonic |
| `phase90` | one tone, no longer centred (use headphones) | waveform: the right channel a quarter cycle ahead |

## Takeaways

- Any repeating shape is a sum of harmonics at $k f$; their amplitudes are the timbre.
- Square: odd, $1/k$. Saw: all, $1/k$. Triangle: odd, $1/k^2$.
- Faster-falling harmonics sound softer; missing even harmonics sound hollow.
