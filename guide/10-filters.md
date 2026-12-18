# 10. Filters

*Carving the spectrum: keep some frequencies, remove others.*

A saw is bright because it is full of harmonics (chapter 5). Turn down the high
ones and it becomes darker, rounder, warmer. That is what a **filter** does:
it changes the balance of frequencies. It is the heart of subtractive
synthesis: start rich, then carve.

## The idea: mixing the recent past

A digital filter computes each output sample as a weighted mix of the current
input, a few past inputs, and (here is the trick) a few past *outputs*. The
smallest useful one, the **biquad**, looks two samples back:

```math
y[n] = b_0 x[n] + b_1 x[n-1] + b_2 x[n-2] - a_1 y[n-1] - a_2 y[n-2]
```

The $b$ terms are the *feed-forward* part; the $a$ terms *feed back* past
outputs, which makes the filter **recursive** (IIR, Infinite Impulse Response):
a single click in can ring on forever, slowly fading. That ringing is what
creates **resonance**.

Why does mixing past samples change frequencies? Delaying a sine by one sample
shifts its phase by $\omega = 2\pi f / f_s$, which depends on $f$. Adding
delayed copies makes some frequencies reinforce and others cancel. Choose the
weights well, and you choose which ones.

## The transfer function

Write $z^{-1}$ for "one sample of delay". The equation becomes a ratio of two
quadratics, hence *bi-quad*:

```math
H(z) = \frac{b_0 + b_1 z^{-1} + b_2 z^{-2}}{1 + a_1 z^{-1} + a_2 z^{-2}}
```

To know what the filter does to a frequency $f$, set $z = e^{i\omega}$ with
$\omega = 2\pi f / f_s$. The result is a complex number: its **modulus** is the
gain at $f$, its **argument** the phase shift.

```math
\text{gain}(f) = \left| H\!\left(e^{i 2\pi f / f_s}\right) \right|
```

## Choosing the coefficients: the cookbook

Robert Bristow-Johnson's *Audio EQ Cookbook* gives ready-made recipes for the
classic shapes. They all start from the same two quantities:

```math
\omega_0 = \frac{2\pi f_0}{f_s}, \qquad \alpha = \frac{\sin \omega_0}{2Q}
```

where $f_0$ is the cutoff and $Q$ the resonance. For a **low-pass**:

```math
b_0 = b_2 = \frac{1 - \cos\omega_0}{2}, \quad b_1 = 1 - \cos\omega_0, \quad
a_0 = 1 + \alpha, \quad a_1 = -2\cos\omega_0, \quad a_2 = 1 - \alpha
```

and everything is divided by $a_0$. Raudio implements the seven recipes:
low-pass, high-pass, band-pass, notch, peaking EQ, low shelf, high shelf.

The two knobs:

- **freq**: the cutoff (low-pass, high-pass) or centre (others), in Hz.
- **q**: resonance. $1/\sqrt{2} \approx 0.707$ gives the flattest passband,
  with no bump (Butterworth). Higher values make a peak at the cutoff: for
  low-pass and high-pass, the gain *at* the cutoff is exactly $Q$. So $Q = 2$
  is +6 dB, $Q = 10$ is +20 dB: a whistle.
- **db**: for peaking and shelves only, the boost or cut.

A biquad low-pass falls at 12 dB per octave beyond the cutoff; two in a row,
24 dB.

## The code

The coefficients, from `R/biquad_coefs.R` (low-pass row shown):

```r
w0    <- 2 * pi * freq / sampling_freq
cw    <- cos(w0)
alpha <- sin(w0) / (2 * q)
k <- c((1 - cw) / 2, 1 - cw, (1 - cw) / 2, 1 + alpha, -2 * cw, 1 - alpha)
list(b = k[1:3] / k[4], a = c(1, k[5:6] / k[4]))
```

Running the filter. A loop over samples would be slow in R, so Raudio uses
`stats::filter()`, which loops in C, in two passes:

```r
.biquad_run <- function(x, b, a) {
  w <- stats::filter(c(0, 0, x), b, method = "convolution", sides = 1)[-(1:2)]  # b part
  as.numeric(stats::filter(w, -a[2:3], method = "recursive"))                  # a part
}
```

Both passes are linear and start from silence, so doing them one after the
other gives exactly the one-line equation above.

Using it is one call, and it works on stereo matrices column by column:

```r
x |> biquad("lowpass", 800, q = 4)
x |> biquad("peaking", 2000, q = 4, db = 12)
```

And to *see* a filter without listening:

```r
k <- biquad_coefs("lowpass", 1000, q = 2)
amp_to_db(Mod(biquad_response(k, c(100, 1000, 10000))))   # about 0, +6, -43 dB
```

At 10 kHz an analogue 12 dB/octave filter would give about -40 dB. The digital
cookbook filter falls a little faster as it nears Nyquist, where its gain
reaches zero.

## Hear and see

| Demo | Hear | See |
|---|---|---|
| `lp_cutoffs` | saw through a low-pass from 250 Hz to 8 kHz: dark to bright | spectrogram: the top edge of the harmonics climbs |
| `lp_noise` | the same on white noise: rumble to hiss | spectrogram: the top edge of the noise climbs |
| `lp_resonance` | low-pass at 800 Hz, Q from 0.5 to 10: a whistle grows | spectrogram: a bright band at 800 Hz |
| `hp_hihat` | high-pass at 7 kHz on a noise burst: a hi-hat | spectrum: nothing much below 7 kHz |
| `bp_wind` | band-pass at 1 kHz, Q 10, on noise: wind | spectrogram: a narrow band at 1 kHz |
| `notch_ab` | notch at 1 kHz, off and on: slightly hollow | spectrogram: a gap at 1 kHz |
| `peak_ab` | +12 dB at 2 kHz, off and on: nasal | spectrogram: brighter harmonics near 2 kHz |
| `shelves` | flat, then bass boost, then treble boost | spectrogram: bottom, then top, brighter |
| `lp_stereo` | low-pass on a stereo signal | waveform: both channels smoothed |

## Takeaways

- A digital filter mixes the current sample with a few past inputs and outputs.
- Its effect on each frequency is $|H(e^{i\omega})|$, read from its coefficients.
- The RBJ cookbook gives biquad recipes; $Q$ sets the resonance, and for
  low-pass and high-pass it is exactly the gain at the cutoff.
