# Global options: user-tunable defaults, read at call time. Naming convention:
#   .opt_<name>() returns getOption("raudio.<name>", <default>)
# so `git grep -n '\.opt_'` lists every place that reads an option.
# Users set them with base R: options(raudio.<name> = value).
# Fixed design values (e.g. .noise_rms) are not options: they stay next to their user.

# Sampling frequency in Hz, the default of every sampling_freq argument.
# Change it with options(raudio.sampling_freq = 44100).
.opt_sampling_freq <- function() getOption("raudio.sampling_freq", 48000)
