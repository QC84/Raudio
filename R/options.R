# .fs(): global sampling frequency in Hz, used as default everywhere.
# Change it with options(raudio.sampling_freq = 44100).
.fs <- function() getOption("raudio.sampling_freq", 48000)
