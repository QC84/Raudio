# Waveforms: take a phase (rad) from accumulate_phase(), return values in [-1, 1].
# All are aligned on the sine: phase 0 = rising zero crossing (square: start of
# its +1 half), so phase0 in accumulate_phase() means the same for every wave.
# Square, saw and triangle are naive (aliased); PolyBLEP later.
.cycle_pos    <- function(phase) (phase / (2 * pi)) %% 1   # position in cycle, [0, 1)
wave_sine     <- function(phase) sin(phase)
wave_square   <- function(phase) 2 * (.cycle_pos(phase) < 0.5) - 1   # TRUE/FALSE -> 1/0 -> +1/-1
wave_saw      <- function(phase) 2 * ((.cycle_pos(phase) + 0.5) %% 1) - 1
wave_triangle <- function(phase) 1 - 4 * abs(((.cycle_pos(phase) + 0.25) %% 1) - 0.5)
