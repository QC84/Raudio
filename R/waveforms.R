# Waveforms: take a phase (rad) from accumulate_phase(), return values in [-1, 1].
# All are aligned on the sine: phase 0 = rising zero crossing (square: start of
# its +1 half), so phase0 in accumulate_phase() means the same for every wave.
#
# Anti-aliasing (antialias = TRUE, the default):
#   saw, square: PolyBLEP  - smooths each jump over the 2 samples around it.
#   triangle   : PolyBLAMP - smooths each corner (slope jump) the same way.
# Both need the phase increment per sample, read from diff(phase), so the phase
# must be sampled at the output rate (true for accumulate_phase() output).
# antialias = FALSE gives the naive (aliased) waves, for comparison.

.cycle_pos <- function(phase) (phase / (2 * pi)) %% 1   # position in cycle, [0, 1)

# Phase increment per sample, in cycles (0.01 = 1/100 cycle per sample).
# diff() gives n - 1 steps; the last sample reuses the previous one.
# Capped at 0.5 (Nyquist): above that the two residual pieces would overlap.
.cycle_step <- function(phase) {
  if (length(phase) < 2) return(rep(0, length(phase)))   # unknown step: no correction
  d <- pmin(abs(diff(phase)) / (2 * pi), 0.5)
  c(d, d[length(d)])
}

# PolyBLEP residual of a unit upward step (0 -> 1): smooth step - hard step.
# u = cycle position measured from the jump, [0, 1); dt = cycle step.
.poly_blep <- function(u, dt) {
  r <- numeric(length(u))
  a <- u < dt                                   # sample just after the jump
  x <- u[a] / dt[a];        r[a] <- -(1 - x)^2 / 2
  b <- u > 1 - dt                               # sample just before the jump
  x <- (u[b] - 1) / dt[b];  r[b] <-  (1 + x)^2 / 2
  r
}

# PolyBLAMP residual of a unit corner (slope change of +1 per sample):
# the integral of the PolyBLEP residual. Scale by the slope change per sample.
.poly_blamp <- function(u, dt) {
  r <- numeric(length(u))
  a <- u < dt
  x <- u[a] / dt[a];        r[a] <- (1 - x)^3 / 6
  b <- u > 1 - dt
  x <- (u[b] - 1) / dt[b];  r[b] <- (1 + x)^3 / 6
  r
}

wave_sine <- function(phase) sin(phase)        # no harmonics: nothing to fix

wave_square <- function(phase, antialias = TRUE) {
  .check_flag(antialias)
  t <- .cycle_pos(phase)
  y <- 2 * (t < 0.5) - 1                       # naive: +1 then -1
  if (!antialias) return(y)
  dt <- .cycle_step(phase)
  y + 2 * .poly_blep(t, dt) -                  # jump of +2 at t = 0
      2 * .poly_blep((t + 0.5) %% 1, dt)       # jump of -2 at t = 0.5
}

wave_saw <- function(phase, antialias = TRUE) {
  .check_flag(antialias)
  u <- (.cycle_pos(phase) + 0.5) %% 1          # 0 at the jump (t = 0.5)
  y <- 2 * u - 1                               # naive: ramp up, then drop
  if (!antialias) return(y)
  y - 2 * .poly_blep(u, .cycle_step(phase))    # jump of -2 at u = 0
}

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
