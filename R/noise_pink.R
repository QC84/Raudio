# noise_pink(): PSD ~ 1/f, -3 dB/octave. See R/noise.R for the colors.
noise_pink  <- function(duration, f_min = 20, sampling_freq = .opt_sampling_freq())
  noise_colored(duration, exponent = 1, f_min = f_min, sampling_freq = sampling_freq)
