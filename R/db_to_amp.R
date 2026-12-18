# Levels in dBFS: decibels relative to full scale, 0 dBFS = amplitude 1.
# An amplitude ratio r is 20 * log10(r) dB: x2 = +6 dB, x0.5 = -6 dB, x0.1 = -20 dB.
# (20, not 10, because power goes as amplitude squared: 10 * log10(r^2).)
db_to_amp <- function(db)  10^(db / 20)
