# Raudio (development version)

* One user-facing function per file in `R/`, named after the function; shared
  internal helpers grouped by family (`checks.R`, `options.R`, `waveforms.R`,
  `noise.R`). `filters.R` and `levels.R` are split up. No code changed.
* Internal helpers follow one naming convention (see the headers of `R/checks.R`
  and `R/options.R`): `.check_<what>(x, ..., arg)`, `.warn_<what>()`, `.opt_<name>()`.
  `.fs()` is now `.opt_sampling_freq()`; new `.check_sampling_freq()`, `.check_flag()`,
  `.check_string()`, `.check_pcm()`; `.n_samples()` moved to `R/checks.R`.
* Every `sampling_freq` must now be a whole number (it already had to be for
  `to_pcm()`, `play()` and WAV files). `antialias` must be `TRUE` or `FALSE`.
* Noise generators return -20 dBFS RMS instead of a peak of 1: the level no longer
  depends on the duration or the random draw, and L/R noises get the same gain.
* `accumulate_phase()` warns at exactly Nyquist too, and when `duration` is ignored.
* `inspect()` reuses `level_db()`; `biquad()` shows its filter types in its signature.
* `run.R`: demos return their signal; the loop calls `finish(x, name)` (no global).
* Tests: short-note ADSR, per-sample phase step, mono-to-stereo PCM, WAV frame size,
  noise level; CI also parses `run.R`.
* README and guide: install pkgload and testthat from Debian packages; guide
  corrections (square start, dither, brown noise, octave formula, WAV header...).

# Raudio 0.1.0

## Sources
* `accumulate_phase()`: phase accumulation, constant or per-sample frequency.
* `wave_sine()`, `wave_square()`, `wave_saw()`, `wave_triangle()`: aligned on the
  sine, so `phase0` means the same for all (#7); anti-aliased with PolyBLEP and
  PolyBLAMP, `antialias = FALSE` for the naive waves (#8).
* `noise_white()`, `noise_pink()`, `noise_brown()`, `noise_colored()` (#9).

## Shaping
* `apply_adsr()` (#1), with exponential or linear curves (#5).
* `gain()` (#1); `gain_db()`, `level_db()`, `normalize()`, `db_to_amp()`, `amp_to_db()` (#10).
* `biquad()`, `biquad_coefs()`, `biquad_response()`, `apply_biquad()`: the 7 RBJ
  cookbook filters, one column per channel (#11).

## Output
* `to_pcm()`: s16, s32 or f32, interleaved; stores the sampling rate (#6).
* `play()` through pw-play, with status messages (#2); it reads the rate from the PCM
  and validates its input (#6).
* `write_wav()` (#12). `inspect()`: one-line stats (#2).

## Helpers
* `note_to_freq()`, `beats_to_sec()`; `options(raudio.sampling_freq)` sets the
  default rate (#1).

## Project
* Package skeleton, testthat tests, R-CMD-check CI (#4); value-level tests (#7).
* `run.R` playground with named demos (#5), saving `out/<demo>.wav`; `DEMOS.md` (#12).
* `plot_wave()` was added (#3), then removed (#12) in favour of external viewers.
* README and NEWS; CI runs once per push.
