# White: independent uniform samples in [-a, a]. No sample depends on another,
# so no frequency is favoured: flat spectrum. Uniform in [-a, a] has RMS a / sqrt(3).
noise_white <- function(duration, sampling_freq = .opt_sampling_freq()) {
  a <- sqrt(3) * .noise_rms
  stats::runif(.n_samples(duration, sampling_freq), -a, a)
}
