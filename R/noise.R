# Noise generators: random signals described by their spectrum.
# "Color" = how power is spread over frequency (power spectral density, PSD):
#   white: PSD flat     (same power per Hz)     ->  0 dB/octave, bright hiss
#   pink : PSD ~ 1/f    (same power per octave) -> -3 dB/octave, "balanced"
#   brown: PSD ~ 1/f^2  (integrated white)      -> -6 dB/octave, deep rumble
# Each octave holds twice as many Hz as the one below, so white puts 2x more
# power in each octave up: that is why it sounds hissy.
# Randomness comes from R's RNG: call set.seed() first for reproducible noise.
# Level: every generator returns -20 dBFS RMS (Raudio's reference level), so the
# level does not depend on the duration (colored: exactly; white: on average).
# Gaussian peaks then sit around -7 dBFS: far from clipping.

.noise_rms <- 0.1   # -20 dBFS
