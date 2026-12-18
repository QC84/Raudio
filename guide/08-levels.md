# 8. Levels

*How loud is a list of numbers?*

## Decibels, once more

Chapter 1 met the decibel for air pressure. Inside the computer we use the
same idea with a different reference: **full scale**, the largest value a
sample can take, 1. A level in **dBFS** (decibels relative to full scale) is

```math
L = 20 \log_{10} a \ \text{dBFS}
```

so 0 dBFS is the maximum, and every real signal sits below it, at negative
values. Some landmarks are worth knowing by heart:

| Amplitude factor | dB |
|---|---|
| x 2 | +6 |
| x 0.5 | -6 |
| x 0.1 | -20 |
| x 0.01 | -40 |

Why 20 and not 10? Decibels are defined on *power*, and power goes as amplitude
squared: $10 \log_{10} a^2 = 20 \log_{10} a$.

```r
db_to_amp <- function(db)  10^(db / 20)
amp_to_db <- function(amp) 20 * log10(amp)
```

## Peak and RMS: two ways to measure

**Peak** is the largest absolute value. It decides **clipping**: anything
above 1 will be cut flat when we convert to integers (chapter 11).

```math
\text{peak} = \max_n |x[n]|
```

**RMS** (root mean square) is the average *strength*: square every sample
(so negatives count too), average, take the root. It follows the signal's
energy, and is the simplest stand-in for perceived loudness.

```math
\text{RMS} = \sqrt{\frac{1}{N} \sum_{n} x[n]^2}
```

The gap between the two is the **crest factor**: how spiky a signal is.

| Signal | Peak / RMS | Crest factor |
|---|---|---|
| square | 1 | 0 dB |
| sine | $\sqrt{2}$ | 3 dB |
| uniform white noise | $\sqrt{3}$ | 4.8 dB |
| pink noise (Gaussian) | about 4 to 5 | 12 to 14 dB |

So a square and a sine with the same peak do *not* sound equally loud: the
square is 3 dB stronger. Comparing timbres fairly means matching RMS.

## Normalising

To bring a signal to a target level, measure it, then apply the difference as
a gain. From `R/level_db.R` and `R/normalize.R`:

```r
level_db <- function(x, by = c("rms", "peak")) {
  by <- match.arg(by)
  amp_to_db(if (by == "rms") sqrt(mean(x^2)) else max(abs(x)))
}

normalize <- function(x, to_db = -20, by = c("rms", "peak")) {
  by  <- match.arg(by)
  now <- level_db(x, by)
  x * db_to_amp(to_db - now)
}
```

(The real code also refuses silence and warns if the result clips.)

Raudio's standard is **-20 dBFS RMS**. Why so low? Because peaks sit above the
RMS by the crest factor: up to about 14 dB for noise. At -20 dBFS RMS, the
peaks stay below -6 dBFS, with room to spare for an envelope or a resonant
filter. Every source in the demos is set there before its envelope, so
differences of loudness between them are real differences of sound. The noise
generators even come out at that level directly (chapter 7).

`gain()` and `gain_db()` complete the toolkit: multiply by a factor, or by a
number of decibels.

```r
x |> gain(0.5)      # half the amplitude
x |> gain_db(-6)    # about the same
```

## RMS is not loudness

Our ears are not flat: they are most sensitive around 2 to 5 kHz, and much
less at the low end. Two signals with the same RMS can sound different in
loudness: brown noise, with its energy in the bass, sounds softer than white.
Measuring true loudness needs a filter that mimics the ear first; that is
the LUFS measure, on the roadmap (chapter 12).

## Hear and see

| Demo | Hear | See |
|---|---|---|
| `lineup_rms` | seven sources at equal RMS: close in loudness | waveform: very different peaks |
| `lineup_peak` | the same at equal peak: square and white noise blast, pink and brown whisper | waveform: equal peaks |

## Takeaways

- dBFS: 0 is full scale; x 2 is +6 dB, x 0.1 is -20 dB.
- Peak decides clipping, RMS tracks strength; their ratio is the crest factor.
- Raudio normalises every source to -20 dBFS RMS: a fair comparison, with headroom.
