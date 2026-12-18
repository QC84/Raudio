# wave_saw(): see R/waveforms.R for the conventions and the anti-aliasing helpers.
wave_saw <- function(phase, antialias = TRUE) {
  .check_flag(antialias)
  u <- (.cycle_pos(phase) + 0.5) %% 1          # 0 at the jump (t = 0.5)
  y <- 2 * u - 1                               # naive: ramp up, then drop
  if (!antialias) return(y)
  y - 2 * .poly_blep(u, .cycle_step(phase))    # jump of -2 at u = 0
}
