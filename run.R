# run.R: playground. Usage: Rscript run.R <demo> [<demo> ...]   (no argument = list demos)
pkgload::load_all(quiet = TRUE)

# ---- Shared settings -----------------------------------------------------------
bpm  <- 120
note <- "Eb4"
dur  <- beats_to_sec(4, bpm = bpm)          # 2 s
ref_db <- -20                               # dBFS RMS of every source, before envelope

play_note <- function(shape = identity, wave = wave_triangle, level = ref_db, pitch = note) {
  accumulate_phase(note_to_freq(pitch), duration = dur) |>
    wave() |> normalize(level) |> shape() |>
    inspect() |> plot_wave(file = file.path("plots", paste0(a, ".html"))) |> to_pcm() |> play()
}

naive <- function(wave) \(p) wave(p, antialias = FALSE)   # aliased version of a wave

# Exponential sweep 100 Hz -> 10 kHz: aliases are heard as faint tones going DOWN
play_sweep <- function(wave, level = ref_db) {
  f <- 100 * 100^seq(0, 1, length.out = round(dur * .fs()))
  accumulate_phase(f) |> wave() |> normalize(level) |> apply_adsr() |>
    inspect() |> plot_wave(file = file.path("plots", paste0(a, ".html"))) |> to_pcm() |> play()
}

# Noise through the same chain as a note (pitch is irrelevant here)
play_noise <- function(noise, shape = apply_adsr, level = ref_db) {
  noise(dur) |> normalize(level) |> shape() |>
    inspect() |> plot_wave(file = file.path("plots", paste0(a, ".html"))) |> to_pcm() |> play()
}

# Same sources one after the other (1 s each), all normalised the same way
play_lineup <- function(by) {
  ph   <- accumulate_phase(note_to_freq(note), duration = 1)
  srcs <- list(wave_sine(ph), wave_triangle(ph), wave_saw(ph), wave_square(ph),
               noise_white(1), noise_pink(1), noise_brown(1))
  lapply(srcs, \(s) s |> normalize(ref_db, by = by) |> apply_adsr()) |> unlist() |>
    inspect() |> plot_wave(file = file.path("plots", paste0(a, ".html"))) |> to_pcm() |> play()
}

# ---- Demos: one named entry per configuration ----------------------------------
demos <- list(
  baseline = \() play_note(apply_adsr),
  exp      = \() play_note(\(x) apply_adsr(x, attack = 0.3, decay = 0.4, sustain = 0.3, release = 0.5, curve = "exp")),
  linear   = \() play_note(\(x) apply_adsr(x, attack = 0.3, decay = 0.4, sustain = 0.3, release = 0.5, curve = "linear")),
  pluck    = \() play_note(\(x) apply_adsr(x, attack = 0.002, decay = 0.3, sustain = 0, release = 1.2)),
  pad      = \() play_note(\(x) apply_adsr(x, attack = 0.8, decay = 0.2, sustain = 0.8, release = 0.8)),
  sine     = \() play_note(apply_adsr, wave = wave_sine),
  square   = \() play_note(apply_adsr, wave = wave_square),
  saw      = \() play_note(apply_adsr, wave = wave_saw),
  stereo   = \() {                     # channels inferred from the matrix
    ph <- accumulate_phase(note_to_freq(note), duration = dur)
    cbind(L = wave_sine(ph), R = wave_saw(ph)) |>
      normalize(ref_db) |> apply_adsr() |> inspect() |>
      plot_wave(file = file.path("plots", paste0(a, ".html"))) |> to_pcm() |> play()
  },
  rate44k  = \() {                     # rate travels with the PCM: same pitch
    fs <- 44100
    accumulate_phase(note_to_freq(note), duration = dur, sampling_freq = fs) |>
      wave_triangle() |> normalize(ref_db) |> apply_adsr(sampling_freq = fs) |>
      plot_wave(sampling_freq = fs, file = file.path("plots", paste0(a, ".html"))) |>
      to_pcm(sampling_freq = fs) |> play()
  },
  noenv    = \() play_note(wave = wave_saw),        # no envelope: clean start, end still clicks
  phase90  = \() {                                   # L = sine, R = same sine 90 deg ahead (cosine)
    f <- note_to_freq(note)
    cbind(L = wave_sine(accumulate_phase(f, dur)),
          R = wave_sine(accumulate_phase(f, dur, phase0 = pi / 2))) |>
      normalize(ref_db) |> apply_adsr() |> inspect() |>
      plot_wave(file = file.path("plots", paste0(a, ".html"))) |> to_pcm() |> play()
  },
  hi_saw_naive       = \() play_note(apply_adsr, wave = naive(wave_saw), pitch = "Eb7"),
  hi_saw             = \() play_note(apply_adsr, wave = wave_saw,        pitch = "Eb7"),
  sweep_saw_naive    = \() play_sweep(naive(wave_saw)),
  sweep_saw          = \() play_sweep(wave_saw),
  sweep_square_naive = \() play_sweep(naive(wave_square)),
  sweep_square       = \() play_sweep(wave_square),
  sweep_tri_naive    = \() play_sweep(naive(wave_triangle)),
  sweep_tri          = \() play_sweep(wave_triangle),
  noise_white    = \() play_noise(noise_white),
  noise_pink     = \() play_noise(noise_pink),
  noise_brown    = \() play_noise(noise_brown),
  noise_brown_dc = \() play_noise(\(d) noise_brown(d, f_min = 0)),   # inaudible sub-audio drift takes part of the RMS: audible part quieter, wandering plot
  noise_burst    = \() play_noise(noise_white,                       # percussive "tss" (a real hi-hat also needs a high-pass)
                                  shape = \(x) apply_adsr(x, attack = 0.001, decay = 0.08, sustain = 0, release = 0.05)),
  noise_wide     = \() play_noise(\(d) cbind(L = noise_pink(d), R = noise_pink(d))),    # independent L/R: wide, around you
  noise_mono     = \() play_noise(\(d) { x <- noise_pink(d); cbind(L = x, R = x) }),   # identical L/R: a point in the centre
  lineup_rms     = \() play_lineup("rms"),    # equal RMS: close in loudness (brown softer, square buzzier)
  lineup_peak    = \() play_lineup("peak")    # equal peak: square and white blast, pink and brown whisper
)

# ---- Run -------------------------------------------------------------------------
args <- commandArgs(trailingOnly = TRUE)
if (length(args) == 0) {
  message("Available demos: ", paste(names(demos), collapse = ", "))
} else {
  unknown <- setdiff(args, names(demos))
  if (length(unknown)) stop("Unknown demo: ", paste(unknown, collapse = ", "), call. = FALSE)
  for (a in args) { message("== ", a, " =="); demos[[a]]() }
}
