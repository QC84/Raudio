# noise_brown(): PSD ~ 1/f^2, -6 dB/octave. See R/noise.R for the colors.
noise_brown <- function(duration, f_min = 20, sampling_freq = .opt_sampling_freq())
  noise_colored(duration, exponent = 2, f_min = f_min, sampling_freq = sampling_freq)
