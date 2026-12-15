# Waveforms: take a phase (rad) from accumulate_phase(), return values in [-1, 1].
# Square, saw and triangle are naive (aliased); PolyBLEP later.
.cycle_pos    <- function(phase) (phase / (2 * pi)) %% 1   # position in cycle, [0, 1)
wave_sine     <- function(phase) sin(phase)
wave_square   <- function(phase) ifelse(.cycle_pos(phase) < 0.5, 1, -1)
wave_saw      <- function(phase) 2 * .cycle_pos(phase) - 1
wave_triangle <- function(phase) 1 - 4 * abs(.cycle_pos(phase) - 0.5)
