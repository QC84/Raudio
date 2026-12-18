# biquad(): pipe-friendly shortcut, e.g. x |> biquad("lowpass", 800, q = 4)
biquad <- function(x, type = c("lowpass", "highpass", "bandpass", "notch",
                              "peaking", "lowshelf", "highshelf"),
                   freq, q = 1 / sqrt(2), db = 0, sampling_freq = .opt_sampling_freq()) {
  apply_biquad(x, biquad_coefs(type, freq, q, db, sampling_freq))
}
