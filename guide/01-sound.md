# 1. Sound

*Before any number: what is it that we hear?*

## The idea: air being pushed

Sound is a tiny, fast change in air pressure that travels. A loudspeaker
membrane moves forward: it squeezes the air in front of it a little. It moves
back: the air thins out a little. These squeezes and stretches travel through
the air at about 343 m/s, reach the eardrum, and make it move the same way.

What travels is the *pattern*, not the air: each air molecule only wobbles
around its place, like a stadium wave.

If we record the pressure at one point over time, we get a curve: a
**waveform**. Everything in this guide is about building such curves.

## Frequency: how often

A sound that repeats has a **period** $T$, the time of one cycle, and a
**frequency** $f = 1/T$, the number of cycles per second, in hertz (Hz).

We hear frequency as **pitch**. Human hearing goes roughly from 20 Hz (a deep
rumble) to 20 kHz (a thin whistle). The top end drops with age: many adults
hear little above 15 kHz.

Since sound travels at speed $c$, one cycle stretches over a distance, the
**wavelength**:

```math
\lambda = \frac{c}{f}
```

At 20 Hz, $\lambda$ = 17 m; at 20 kHz, 1.7 cm. That is why a subwoofer is big
and a tweeter is small.

Our ears hear pitch on a *ratio* scale, not a difference scale: going from
110 to 220 Hz sounds like the same jump as going from 440 to 880 Hz. Both are
one **octave**: a doubling of frequency. Chapter 3 builds notes on that fact.

## Amplitude: how much

The size of the pressure swing is the **amplitude**. We hear it as
**loudness**. Again the ear works with ratios: the quietest audible swing is
about 20 micropascals, the threshold of pain about a million times larger.
So we use a logarithmic unit, the **decibel** (chapter 8):

```math
L = 20 \log_{10} \frac{p}{p_0}
```

With $p_0$ = 20 µPa, this gives 0 dB at the threshold of hearing and about
120 dB at the threshold of pain.

## Sounds add up

When two sounds meet, their pressures simply add, sample by sample. This is
called *superposition*, and it is why mixing (adding signals) and filtering
(splitting a signal into parts) make sense at all. A violin note, a voice, a
drum: all can be seen as many simple vibrations added together (chapter 5).

## In Raudio

A loudspeaker membrane follows the numbers we send it: 1 is "fully forward",
-1 is "fully back", 0 is "at rest". So a sound, for Raudio, is just a vector of
numbers between -1 and 1, read at a fixed rate. Two sounds played together are
two vectors added:

```r
ph   <- accumulate_phase(note_to_freq("Eb4"), duration = 2)
low  <- wave_sine(ph)
high <- wave_sine(accumulate_phase(note_to_freq("Bb4"), duration = 2))
both <- (low + high) / 2            # superposition (halved to stay in [-1, 1])
both |> normalize(-20) |> apply_adsr() |> to_pcm() |> play()
```

## Hear and see

| Demo | Hear | See |
|---|---|---|
| `sine` | one pure frequency | waveform: a smooth, regular curve |
| `noise_white` | every frequency at once | waveform: no pattern at all |
| `stereo` | a different sound in each ear | waveform: two channels, two curves |

## Takeaways

- Sound is a travelling pattern of pressure changes; a waveform records it.
- Frequency (Hz) is heard as pitch, amplitude as loudness; the ear hears both
  as ratios, hence octaves and decibels.
- Sounds add. In Raudio a sound is a vector of numbers in $[-1, 1]$.
