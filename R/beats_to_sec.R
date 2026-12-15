# beats_to_sec(): duration in seconds of `beats` (1 beat = quarter note).
beats_to_sec <- function(beats = 1, bpm = 120) {
  .check_numeric(beats, non_negative = TRUE)
  .check_numeric(bpm, positive = TRUE)
  beats * 60 / bpm
}
