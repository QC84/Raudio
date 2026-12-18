# wave_triangle(): see R/waveforms.R for the conventions and the anti-aliasing helpers.
wave_triangle <- function(phase, antialias = TRUE) {
  .check_flag(antialias)
  t <- .cycle_pos(phase)
  y <- 1 - 4 * abs(((t + 0.25) %% 1) - 0.5)    # naive
  if (!antialias) return(y)
  dt <- .cycle_step(phase)
  # slope is +/-4 per cycle = +/-4*dt per sample; each corner changes it by 8*dt
  y - 8 * dt * .poly_blamp((t - 0.25) %% 1, dt) +   # peak:   +4 -> -4
      8 * dt * .poly_blamp((t - 0.75) %% 1, dt)     # trough: -4 -> +4
}
