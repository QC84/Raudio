invisible(lapply(list.files("R", pattern = "\\.R$", full.names = TRUE), source))

accumulate_phase(310, duration = 1) |> 
wave_triangle() |> 
apply_adsr() |> 
gain(0.3) |> 
inspect() |> 
to_pcm() |> 
play()
