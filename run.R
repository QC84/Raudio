# run.R: playground. Usage: Rscript run.R <demo> [<demo> ...]   (no argument = list demos)
pkgload::load_all(quiet = TRUE)

# ---- Shared settings -----------------------------------------------------------
bpm  <- 120
note <- "Eb4"
dur  <- beats_to_sec(4, bpm = bpm)          # 2 s
ref_db <- -20                               # dBFS RMS of every source, before envelope

# Every demo RETURNS its signal; the loop at the bottom hands it to finish().
# A demo at another rate tags its signal: attr(x, "sampling_freq") <- fs.
# Last step: stats, PCM, save out/<name>.wav, play.
finish <- function(x, name, sampling_freq = .opt_sampling_freq()) {
  dir.create("out", showWarnings = FALSE)
  x |> inspect(sampling_freq = sampling_freq, label = name) |>
    to_pcm(sampling_freq = sampling_freq) |>
    write_wav(file.path("out", paste0(name, ".wav"))) |> play()
}

make_note <- function(shape = identity, wave = wave_triangle, level = ref_db, pitch = note) {
  accumulate_phase(note_to_freq(pitch), duration = dur) |>
    wave() |> normalize(level) |> shape()
}

naive <- function(wave) \(p) wave(p, antialias = FALSE)   # aliased version of a wave

# Exponential sweep 100 Hz -> 10 kHz: aliases are heard as faint tones going DOWN
make_sweep <- function(wave, level = ref_db) {
  f <- 100 * 100^seq(0, 1, length.out = round(dur * .opt_sampling_freq()))
  accumulate_phase(f) |> wave() |> normalize(level) |> apply_adsr()
}

# Noise through the same chain as a note (pitch is irrelevant here)
make_noise <- function(noise, shape = apply_adsr, level = ref_db) {
  noise(dur) |> normalize(level) |> shape()
}

# Same sources one after the other (1 s each), all normalised the same way
make_lineup <- function(by) {
  ph   <- accumulate_phase(note_to_freq(note), duration = 1)
  srcs <- list(wave_sine(ph), wave_triangle(ph), wave_saw(ph), wave_square(ph),
               noise_white(1), noise_pink(1), noise_brown(1))
  lapply(srcs, \(s) s |> normalize(ref_db, by = by) |> apply_adsr()) |> unlist()
}

saw_src <- function(d = dur) accumulate_phase(note_to_freq(note), duration = d) |> wave_saw()
lp <- function(f, q = 1 / sqrt(2)) \(x) biquad(x, "lowpass", f, q = q)

# One source through several filters, 1 s each. Re-normalised AFTER the filter:
# we compare timbre, not the loudness the filter removed.
make_filters <- function(src, filts) {
  lapply(filts, \(f) src |> f() |> normalize(ref_db) |> apply_adsr()) |> unlist()
}

# ---- Demos: one named entry per configuration ----------------------------------
demos <- list(
  baseline = \() make_note(apply_adsr),
  exp      = \() make_note(\(x) apply_adsr(x, attack = 0.3, decay = 0.4, sustain = 0.3, release = 0.5, curve = "exp")),
  linear   = \() make_note(\(x) apply_adsr(x, attack = 0.3, decay = 0.4, sustain = 0.3, release = 0.5, curve = "linear")),
  pluck    = \() make_note(\(x) apply_adsr(x, attack = 0.002, decay = 0.3, sustain = 0, release = 1.2)),
  pad      = \() make_note(\(x) apply_adsr(x, attack = 0.8, decay = 0.2, sustain = 0.8, release = 0.8)),
  sine     = \() make_note(apply_adsr, wave = wave_sine),
  square   = \() make_note(apply_adsr, wave = wave_square),
  saw      = \() make_note(apply_adsr, wave = wave_saw),
  stereo   = \() {                     # channels inferred from the matrix
    ph <- accumulate_phase(note_to_freq(note), duration = dur)
    cbind(L = wave_sine(ph), R = wave_saw(ph)) |>
      normalize(ref_db) |> apply_adsr()
  },
  rate44k  = \() {                     # rate travels with the PCM: same pitch
    fs <- 44100
    accumulate_phase(note_to_freq(note), duration = dur, sampling_freq = fs) |>
      wave_triangle() |> normalize(ref_db) |> apply_adsr(sampling_freq = fs) |>
      structure(sampling_freq = fs)    # tells finish() the rate
  },
  noenv    = \() make_note(wave = wave_saw),        # no envelope: clean start, end still clicks
  phase90  = \() {                                   # L = sine, R = same sine 90 deg ahead (cosine)
    f <- note_to_freq(note)
    cbind(L = wave_sine(accumulate_phase(f, dur)),
          R = wave_sine(accumulate_phase(f, dur, phase0 = pi / 2))) |>
      normalize(ref_db) |> apply_adsr()
  },
  hi_saw_naive       = \() make_note(apply_adsr, wave = naive(wave_saw), pitch = "Eb7"),
  hi_saw             = \() make_note(apply_adsr, wave = wave_saw,        pitch = "Eb7"),
  sweep_saw_naive    = \() make_sweep(naive(wave_saw)),
  sweep_saw          = \() make_sweep(wave_saw),
  sweep_square_naive = \() make_sweep(naive(wave_square)),
  sweep_square       = \() make_sweep(wave_square),
  sweep_tri_naive    = \() make_sweep(naive(wave_triangle)),
  sweep_tri          = \() make_sweep(wave_triangle),
  noise_white    = \() make_noise(noise_white),
  noise_pink     = \() make_noise(noise_pink),
  noise_brown    = \() make_noise(noise_brown),
  noise_brown_dc = \() make_noise(\(d) noise_brown(d, f_min = 0)),   # inaudible sub-audio drift takes part of the RMS: audible part quieter, wandering waveform
  noise_burst    = \() make_noise(noise_white,                       # percussive "tss" (a real hi-hat also needs a high-pass)
                                  shape = \(x) apply_adsr(x, attack = 0.001, decay = 0.08, sustain = 0, release = 0.05)),
  noise_wide     = \() make_noise(\(d) cbind(L = noise_pink(d), R = noise_pink(d))),    # independent L/R: wide, around you
  noise_mono     = \() make_noise(\(d) { x <- noise_pink(d); cbind(L = x, R = x) }),   # identical L/R: a point in the centre
  lineup_rms     = \() make_lineup("rms"),    # equal RMS: close in loudness (brown softer, square buzzier)
  lineup_peak    = \() make_lineup("peak"),   # equal peak: square and white blast, pink and brown whisper
  lp_cutoffs    = \() make_filters(saw_src(1), lapply(c(250, 500, 1000, 2000, 4000, 8000), lp)),          # dark -> bright
  lp_noise      = \() make_filters(noise_white(1), lapply(c(250, 500, 1000, 2000, 4000, 8000), lp)),      # rumble -> hiss
  lp_resonance  = \() make_filters(saw_src(1), lapply(c(0.5, 0.707, 2, 5, 10), \(q) lp(800, q))),         # a whistle grows at 800 Hz
  hp_hihat      = \() make_noise(\(d) biquad(noise_white(d), "highpass", 7000),                            # the real "tss"
                                 shape = \(x) apply_adsr(x, attack = 0.001, decay = 0.08, sustain = 0, release = 0.05)),
  bp_wind       = \() make_noise(\(d) biquad(noise_white(d), "bandpass", 1000, q = 10)),                   # pitched hiss
  notch_ab      = \() make_filters(noise_pink(1), rep(list(identity, \(x) biquad(x, "notch", 1000, q = 1)), 2)),     # off/on/off/on
  peak_ab       = \() make_filters(saw_src(1), rep(list(identity, \(x) biquad(x, "peaking", 2000, q = 4, db = 12)), 2)),
  shelves       = \() make_filters(noise_pink(1), list(identity, \(x) biquad(x, "lowshelf", 200, db = 12),
                                                       \(x) biquad(x, "highshelf", 4000, db = 12))),       # flat / boomy / airy
  lp_stereo     = \() make_noise(\(d) cbind(L = noise_pink(d), R = noise_pink(d)) |> biquad("lowpass", 600))  # matrix in, matrix out
)

# ---- Run -------------------------------------------------------------------------
args <- commandArgs(trailingOnly = TRUE)
if (length(args) == 0) {
  message("Available demos: ", paste(names(demos), collapse = ", "))
} else {
  unknown <- setdiff(args, names(demos))
  if (length(unknown)) stop("Unknown demo: ", paste(unknown, collapse = ", "), call. = FALSE)
  for (a in args) {
    message("== ", a, " ==")
    x  <- demos[[a]]()
    fs <- attr(x, "sampling_freq")
    finish(x, a, sampling_freq = if (is.null(fs)) .opt_sampling_freq() else fs)
  }
}
