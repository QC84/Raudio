# run.R: playground. Usage: Rscript run.R <demo> [<demo> ...]   (no argument = list demos)
pkgload::load_all(quiet = TRUE)

# ---- Shared settings -----------------------------------------------------------
bpm  <- 120
note <- "Eb4"
dur  <- beats_to_sec(4, bpm = bpm)          # 2 s

play_note <- function(shape = identity, wave = wave_triangle, level = 0.3) {
  accumulate_phase(note_to_freq(note), duration = dur) |>
    wave() |> shape() |> gain(level) |>
    inspect() |> plot_wave() |> to_pcm() |> play()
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
  saw      = \() play_note(apply_adsr, wave = wave_saw)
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
