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
