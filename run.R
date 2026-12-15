invisible(lapply(list.files("R", pattern = "\\.R$", full.names = TRUE), source))

bpm <- 120

accumulate_phase(note_to_freq("Eb4"), duration = beats_to_sec(2, bpm = bpm)) |> 
wave_triangle() |> 
apply_adsr() |> 
gain(0.3) |> 
inspect() |> 
plot_wave() |> 
to_pcm() |> 
play()
wait_for_plots()
