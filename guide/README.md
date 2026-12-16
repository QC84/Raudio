# A tourist's guide to digital audio, with Raudio

A walk along the path of a sound: from a note name to vibrating air, through
every step a computer takes in between. Each stop explains one idea in plain
words, gives the maths behind it, shows the Raudio code that does it, and
ends with a demo to hear and something to look at.

One chapter is meant to become one video.

## How to read it

- No prerequisites beyond high-school maths: sines, exponents, logarithms, sums.
- Code chunks are the real Raudio code, sometimes trimmed to the lines that matter.
- Demos run from the repository root: `Rscript run.R <demo>`. Each one also
  saves `out/<demo>.wav`, to open in any audio editor or spectrum analyser.
  [DEMOS.md](../DEMOS.md) lists them all.

## Notation

| Symbol | Meaning | Unit |
|---|---|---|
| $f$ | frequency | Hz (cycles per second) |
| $f_s$ | sampling frequency (48 000 by default) | Hz (samples per second) |
| $n$ | sample index: 0, 1, 2, ... | none |
| $x[n]$ | value of the signal at sample $n$, between -1 and 1 | none |
| $\varphi$ | phase: how far along its cycle an oscillator is | radians ($2\pi$ = one cycle) |

## Route

| # | Stop | What you learn | Status |
|---|---|---|---|
| 0 | [Welcome](00-welcome.md) | the route, how to run the demos | draft |
| 1 | [Sound](01-sound.md) | pressure waves, frequency, amplitude, the range of hearing | draft |
| 2 | [Air to numbers](02-air-to-numbers.md) | sampling, the Nyquist frequency, why 48 kHz, quantisation (6 dB per bit) | draft |
| 3 | [Notes and time](03-notes-and-time.md) | note names to Hz, $f = 440 \cdot 2^{(m-69)/12}$, cents, beats to seconds | draft |
| 4 | [The oscillator](04-oscillator.md) | phase accumulation, the sine, gliding pitch | draft |
| 5 | [Timbre](05-timbre.md) | square, saw and triangle as sums of harmonics (Fourier series) | draft |
| 6 | [Aliasing](06-aliasing.md) | frequencies folding back at Nyquist, the PolyBLEP and PolyBLAMP cure | draft |
| 7 | [Noise](07-noise.md) | white, pink and brown; power spectral density; shaping with the FFT | draft |
| 8 | [Levels](08-levels.md) | decibels, dBFS, RMS and peak, crest factor, normalising | draft |
| 9 | [Envelopes](09-envelopes.md) | ADSR, exponential and linear curves, clicks | draft |
| 10 | [Filters](10-filters.md) | difference equations, the $z$ transform, the biquad, resonance | draft |
| 11 | [Numbers back to sound](11-numbers-to-sound.md) | PCM formats, interleaving, endianness, WAV files, pw-play | draft |
| 12 | [Next stops](12-next-stops.md) | moving filters, loudness (LUFS), sequencing, mixing | draft |
