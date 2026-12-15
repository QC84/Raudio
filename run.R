invisible(lapply(list.files("R", pattern = "\\.R$", full.names = TRUE), source))

accumulate_phase(310, duration = 1) |> 
wave_triangle() |> 
(\(x) 0.3 * x)() |> 
to_pcm() |> 
play()
