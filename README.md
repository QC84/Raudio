# Raudio

Offline digital audio in R: build sound sample by sample as plain numeric
vectors, shape it, save it as WAV and play it through PipeWire.

"Offline" means the whole signal is computed first, then played. It is not a
real-time synth, but every sample can be printed, tested and explained.
Raudio is a learning project: the code favours clarity over speed.

Tested on Debian 13 (PipeWire, R >= 4.1).

## Setup

    sudo apt install r-base pipewire-bin        # pipewire-bin provides pw-play
    git clone https://github.com/QC84/Raudio && cd Raudio
    Rscript -e 'install.packages(c("pkgload", "testthat"))'

## Quick start

    Rscript run.R                # list the demos
    Rscript run.R saw pluck      # play them; each is also saved as out/<demo>.wav

[DEMOS.md](DEMOS.md) says what each demo shows, what to listen for and what to look at.

From an R session:

```r
pkgload::load_all()                       # load Raudio from the source folder
x <- accumulate_phase(note_to_freq("A-4"), duration = 1) |>
  wave_saw() |>                           # anti-aliased saw, in [-1, 1]
  normalize(-20) |>                       # -20 dBFS RMS
  biquad("lowpass", 1200, q = 2) |>       # resonant low-pass
  apply_adsr(attack = 0.01, release = 0.3)
pcm <- x |> inspect() |> to_pcm()         # one-line stats, then 16-bit PCM
write_wav(pcm, "saw.wav")
play(pcm)
```

A signal is a numeric vector (mono) or a matrix (one column per channel).
The sampling rate defaults to 48 kHz: `options(raudio.sampling_freq = 44100)` changes it everywhere.
Tests: `Rscript -e 'testthat::test_local()'`.

## The signal chain

| Step | Functions | Role |
|---|---|---|
| Pitch and time | `note_to_freq()`, `beats_to_sec()` | note names to Hz, beats to seconds |
| Phase | `accumulate_phase()` | frequency to phase, one sample at a time |
| Source | `wave_sine/square/saw/triangle()`, `noise_white/pink/brown/colored()` | anti-aliased waveforms, coloured noise |
| Level | `normalize()`, `level_db()`, `gain()`, `gain_db()` | measure and set levels in dBFS |
| Filter | `biquad()`, `biquad_coefs()`, `biquad_response()`, `apply_biquad()` | the 7 RBJ cookbook filters |
| Envelope | `apply_adsr()` | attack, decay, sustain, release |
| Output | `inspect()`, `to_pcm()`, `write_wav()`, `play()` | stats, PCM bytes, WAV file, PipeWire |

## Roadmap

- State-variable filter (SVF) with a moving cutoff
- MS-20-style nonlinear filter (as in the Monotribe)
- Loudness in LUFS (K-weighting, ITU-R BS.1770)
- Sequencer: notes on a timeline, with the ADSR release starting at note-off
- Mixing and stereo panning
- Optional de-click fade
- Maybe Rcpp, for per-sample loops such as filters whose cutoff moves every sample

## License

GPL-3
