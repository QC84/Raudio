# 6. Aliasing

*The ghost notes of digital audio, and how to chase them away.*

## The idea: harmonics that do not fit

A saw has harmonics at every multiple of its frequency, forever (chapter 5).
But at 48 kHz, nothing above the Nyquist frequency, 24 kHz, can exist
(chapter 2). Those harmonics do not vanish: they **fold back** below 24 kHz,
as if reflected in a mirror placed at $f_N$:

```math
f_\text{alias} = |k f - m f_s| \quad \text{(the one that falls in } [0, f_N] \text{)}
```

Take a saw at Eb7, 2489 Hz. Its 10th harmonic should be at 24 890 Hz; it lands
at $48000 - 24890 = 23110$ Hz instead. The 11th (27 380 Hz) lands at
20 620 Hz. These are **not** multiples of 2489 Hz: they are off-key tones, and
they move the *wrong way* when the note goes up. That is aliasing.

## Where it comes from: the jumps

A smooth curve has harmonics that fall quickly. The trouble comes from sharp
events: the **jumps** of a saw or square ($1/k$ harmonics) and, less, the
**corners** of a triangle ($1/k^2$). Drawn naively, sample by sample, a jump
happens *between* two samples, but the waveform snaps from one value to the
other exactly at a sample. That snap is where the infinite harmonics come from.

## Possible cures

- **Additive synthesis**: sum only the harmonics below $f_N$ (chapter 5). Exact,
  but one sine per harmonic.
- **Oversampling**: compute at a much higher rate, filter, then drop samples.
  Works, at several times the cost.
- **Band-limited steps**: keep the cheap naive shape, but repair each jump
  locally. Raudio uses this: **PolyBLEP**.

## PolyBLEP: patching each jump

A perfect band-limited jump is not a hard step: it is a short smooth ramp, with
small ripples. PolyBLEP (Polynomial Band-Limited stEP) approximates that ramp
with two small parabolas, one on the sample just before the jump and one on the
sample just after. Everything else is untouched.

Let $dt = f / f_s$ be the phase step in cycles per sample, and $u$ the distance
from the jump, in cycles. The correction for a jump of height 1 (smooth step
minus hard step) is:

```math
r(u) =
\begin{cases}
-\dfrac{(1 - x)^2}{2}, & x = u / dt, \quad \text{just after the jump } (u < dt) \\[2ex]
\dfrac{(1 + x)^2}{2}, & x = (u - 1) / dt, \quad \text{just before it } (u > 1 - dt) \\[2ex]
0 & \text{elsewhere}
\end{cases}
```

To fix a jump of height $h$, add $h \cdot r(u)$ to the naive wave. The saw drops
by 2 (from +1 to -1), so:

```r
wave_saw <- function(phase, antialias = TRUE) {
  u <- (.cycle_pos(phase) + 0.5) %% 1          # 0 at the jump (t = 0.5)
  y <- 2 * u - 1                               # naive: ramp up, then drop
  if (!antialias) return(y)
  y - 2 * .poly_blep(u, .cycle_step(phase))    # jump of -2 at u = 0
}
```

The square has two jumps per cycle (+2 at the start, -2 halfway), so it gets
two corrections.

`.cycle_step()` reads $dt$ from the phase itself, `diff(phase) / (2 * pi)`.
So it also works when the frequency changes at every sample, as in a sweep.

## PolyBLAMP: patching each corner

The triangle has no jumps, but its *slope* jumps at each peak and trough. The
same trick, one level up: integrate the PolyBLEP residual and you get a
PolyBLAMP (Band-Limited rAMP), with cubic pieces:

```math
r_\text{BLAMP}(u) = \frac{(1 - x)^3}{6} \ \text{(after)}, \qquad \frac{(1 + x)^3}{6} \ \text{(before)}
```

Each corner is scaled by its change of slope per sample: the triangle goes up
at $+4\,dt$ per sample and down at $-4\,dt$, so each corner changes the slope
by $8\,dt$.

## How well does it work?

The tests in `tests/testthat/test-antialias.R` measure it with an FFT. At
3150 Hz, they compare the share of power that falls *between* the true
harmonics. Going from the naive waves to the patched ones, that alias power
drops about 32 times for the saw (15 dB), 54 times for the square (17 dB) and
26 times for the triangle (14 dB). That is in line with theory for a
two-sample patch. It is not perfect: on very high notes some aliasing remains,
but it is far below the harmonics we want.

## Hear and see

| Demo | Hear | See |
|---|---|---|
| `hi_saw_naive`, `hi_saw` | Eb7 saw: naive has faint off-key tones | spectrum: extra peaks between harmonics in the naive one |
| `sweep_saw_naive`, `sweep_saw` | 100 Hz to 10 kHz: naive has tones going DOWN | spectrogram: lines folding back from 24 kHz |
| `sweep_square_naive`, `sweep_square` | same, square | same |
| `sweep_tri_naive`, `sweep_tri` | triangle: much fainter aliases | same, dimmer lines |

## Takeaways

- Harmonics above $f_N$ fold back as off-key tones: aliasing.
- They come from jumps (saw, square) and, less, corners (triangle).
- PolyBLEP patches each jump, PolyBLAMP each corner, on two samples only:
  cheap, and good enough to hear the difference.
