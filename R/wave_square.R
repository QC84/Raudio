# wave_square(): see R/waveforms.R for the conventions and the anti-aliasing helpers.
wave_square <- function(phase, antialias = TRUE) {
  .check_flag(antialias)
  t <- .cycle_pos(phase)
  y <- 2 * (t < 0.5) - 1                       # naive: +1 then -1
  if (!antialias) return(y)
  dt <- .cycle_step(phase)
  y + 2 * .poly_blep(t, dt) -                  # jump of +2 at t = 0
      2 * .poly_blep((t + 0.5) %% 1, dt)       # jump of -2 at t = 0.5
}
