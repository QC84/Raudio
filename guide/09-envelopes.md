# 9. Envelopes

*A note is not a block: it starts, lives and dies.*

## The idea: shaping the amplitude over time

Pluck a string: the sound jumps in, then fades. Bow it: it swells in, holds,
then dies away when the bow lifts. The waveform gives the *colour*; the
**envelope** gives the *shape in time*. We multiply the signal, sample by
sample, by a curve going from 0 to 1 and back to 0.

The classic synthesiser envelope has four stages, **ADSR**:

| Stage | What happens | Set by |
|---|---|---|
| Attack | rise from 0 to 1 | a time |
| Decay | fall from 1 to the sustain level | a time |
| Sustain | hold while the note lasts | a level, between 0 and 1 |
| Release | fall from the current level to 0 | a time |

Note the odd one out: sustain is a *level*, the other three are *times*.

In Raudio the note lasts as long as the signal: the release takes the last
`release` seconds, and the sustain fills whatever is left in between.

## Straight or curved?

The simplest segment is a straight line. But analogue synths build envelopes by
charging and discharging a capacitor through a resistor, which gives an
exponential curve: fast at first, then slower and slower as it approaches its
target. Ears tend to find that more natural, since we hear amplitude on a
log scale.

For a segment going from $a$ to $b$ over $n$ samples, with $u$ going from 0 to
1 along it:

```math
\text{linear: } s(u) = u
\qquad
\text{exponential: } s(u) = \frac{1 - e^{-k u}}{1 - e^{-k}}
```

```math
\text{value}(u) = a + (b - a)\, s(u)
```

The exponential shape is a capacitor charge, rescaled so it lands exactly on
$b$ at $u = 1$. $k$ sets the curvature: Raudio uses $k = 5$, where a real
capacitor would reach 99.3 % of its target.

## The code

The segment helper, from `R/apply_adsr.R`:

```r
.seg <- function(from, to, n, curve = "exp", k = 5) {
  if (n <= 0) return(numeric(0))
  if (n == 1) return(to)
  u <- (seq_len(n) - 1) / (n - 1)            # 0 ... 1: hits both ends exactly
  shape <- if (curve == "linear") u else (1 - exp(-k * u)) / (1 - exp(-k))
  from + (to - from) * shape
}
```

And the envelope itself, built from four pieces and multiplied in:

```r
m   <- n - r                                          # samples before the release
ads <- c(.seg(0, 1, a, curve),                        # attack
         .seg(1, sustain, d, curve),                  # decay
         rep(sustain, max(0, m - a - d)))[seq_len(m)] # sustain, then cut to m
level <- if (m > 0) ads[m] else 0
x * c(ads, .seg(level, 0, r, curve))                  # release -> exactly 0
```

If the note is too short for attack + decay, they are cut and the release
starts from wherever the level got to. For a matrix (stereo), R's recycling
applies the same envelope down each column.

## Clicks

Why bother with an envelope at all? Start or stop a wave in the middle of its
cycle and the signal *jumps*. A jump, as chapter 6 showed, contains every
frequency at once: we hear a **click**. An attack and a release of a few
milliseconds smooth the jump into a slope and the click disappears.

Raudio's sine, saw and triangle start at 0 going up (chapter 4), so a note
without an envelope starts cleanly. The square starts on its jump, so it clicks
at once. And every wave still ends wherever the cycle happens to be: listen to
`noenv`.

## Shapes for sounds

```r
pluck <- \(x) apply_adsr(x, attack = 0.002, decay = 0.3, sustain = 0, release = 1.2)
pad   <- \(x) apply_adsr(x, attack = 0.8,   decay = 0.2, sustain = 0.8, release = 0.8)
```

A fast attack and no sustain make a pluck; slow everything makes a pad.

## Hear and see

| Demo | Hear | See |
|---|---|---|
| `baseline` | a plain note | waveform: attack, sustain plateau, release |
| `exp`, `linear` | the same envelope, two curves: exp smoother | waveform: curved vs straight segments |
| `pluck` | a plucked string | waveform: sharp front, long decay |
| `pad` | a note that swells in and out | waveform: slow rise and fall |
| `noenv` | clean start, click at the end | spectrogram: a vertical line at the end |
| `noise_burst` | noise with a tiny envelope: "tss" | waveform: short burst |

## Takeaways

- An envelope multiplies the signal by a curve: Attack, Decay, Sustain, Release.
- Exponential segments imitate analogue circuits and sound more natural.
- Envelopes also remove clicks: a jump in the signal is a burst of every frequency.
