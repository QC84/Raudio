# run.R: playground. Uncomment ONE section at a time (select its lines, then Ctrl+Shift+C in RStudio).
pkgload::load_all(quiet = TRUE)

# ---- Shared settings -----------------------------------------------------------
bpm  <- 120
note <- "Eb4"
dur  <- beats_to_sec(4, bpm = bpm)          # 2 s

# play_note(): one note through the standard chain; `shape` is any function applied
# to the raw waveform (envelope, filter, ...), so each section only changes that.
play_note <- function(shape = identity, wave = wave_triangle, level = 0.3) {
  accumulate_phase(note_to_freq(note), duration = dur) |>
    wave() |> shape() |> gain(level) |>
    inspect() |> plot_wave() |> to_pcm() |> play()
}

# ---- 0. Baseline: default envelope ---------------------------------------------
play_note(apply_adsr)

# ---- 1. Envelope: exp vs linear (exaggerated, to hear the curve) ---------------
# play_note(\(x) apply_adsr(x, attack = 0.3, decay = 0.4, sustain = 0.3, release = 0.5, curve = "exp"))
# play_note(\(x) apply_adsr(x, attack = 0.3, decay = 0.4, sustain = 0.3, release = 0.5, curve = "linear"))

# ---- 2. Envelope: plucked (no sustain, long exp release) -----------------------
# play_note(\(x) apply_adsr(x, attack = 0.002, decay = 0.3, sustain = 0, release = 1.2))

# ---- 3. Envelope: pad (slow attack, high sustain) ------------------------------
# play_note(\(x) apply_adsr(x, attack = 0.8, decay = 0.2, sustain = 0.8, release = 0.8))

# ---- 4. Waveforms with the same envelope ---------------------------------------
# play_note(apply_adsr, wave = wave_sine)
# play_note(apply_adsr, wave = wave_square)
# play_note(apply_adsr, wave = wave_saw)
