# Inverse of db_to_amp() (see R/db_to_amp.R): amplitude ratio -> dB.
amp_to_db <- function(amp) 20 * log10(amp)
