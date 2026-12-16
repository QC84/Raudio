# 12. Next stops

*Where the road goes from here.*

The tour so far follows one note from its name to the speaker: pitch, phase,
waveform, level, filter, envelope, bytes. Here are the next destinations on
Raudio's map, each one a future chapter.

## Filters that move

The biquad of chapter 10 keeps one set of coefficients for the whole sound.
Real synthesisers sweep the cutoff while the note plays: that "wah" or
"wow" is the signature of subtractive synthesis. Recomputing biquad
coefficients at every sample is possible, but biquads can misbehave when
changed quickly. The **state-variable filter** (SVF) is built for this: it
stays stable while its cutoff moves, and gives low-pass, high-pass and
band-pass outputs at once.

## A filter with character

Analogue filters are not perfectly linear: push them hard and they saturate,
and their resonance gets a growl. The **MS-20-style filter**, as found in small
analogue synths such as the Monotribe, is a famous example. Modelling it means
adding nonlinear functions (such as $\tanh$) inside the feedback loop.

## Loudness that matches the ear

RMS treats every frequency the same; our ears do not (chapter 8). **LUFS**
(Loudness Units relative to Full Scale, ITU-R BS.1770) first applies
**K-weighting**: two filters that mimic how the head and ear shape sound. Then
it measures the power. It is the measure behind streaming and broadcast
loudness targets, and it builds directly on the filters of chapter 10.

## Notes on a timeline

So far one signal is one note. A **sequencer** places notes in time: a melody,
a drum pattern, a bass line, driven by `beats_to_sec()`. It also gives the
envelope a true **note-off**: the moment a key is released, where the release
stage begins, wherever the note is.

## Mixing and space

Several tracks, each with its own level, added together (chapter 1: sounds
add). And **panning**: placing a mono sound between left and right. A
"constant power" pan law keeps the loudness steady as the sound moves:

```math
L = \cos\theta \cdot x, \qquad R = \sin\theta \cdot x, \qquad \theta \in [0, \pi/2]
```

## Smaller detours

- A short **de-click fade** at the edges of any signal, without a full envelope.
- **Rcpp** (C++ inside R) for loops that must run sample by sample, such as a
  filter whose cutoff changes at every sample, where vectorised R cannot help.

Each of these will come with its code, its maths and its demos, like every
stop before.
