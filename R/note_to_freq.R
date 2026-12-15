# note_to_freq(): tracker-style note name to Hz (12-TET, A-4 = 440 Hz,
# scientific octaves). Accidental: '-' natural, '#' sharp, 'b' flat.
# fine_tune in cents (100 cents = 1 semitone). Vectorised.
note_to_freq <- function(note = "A-4", fine_tune = 0, a4 = 440) {
  .check_note(note)
  .check_numeric(fine_tune)
  .check_number(a4, positive = TRUE)

  semis <- c(C = 0, D = 2, E = 4, F = 5, G = 7, A = 9, B = 11)
  accid <- c("-" = 0, "#" = 1, "b" = -1)

  letter <- substr(note, 1, 1)
  acc    <- substr(note, 2, 2)
  octave <- as.integer(substring(note, 3))

  odd <- (acc == "#" & letter %in% c("E", "B")) | (acc == "b" & letter %in% c("C", "F"))
  if (any(odd))
    warning("E#, B#, Cb and Fb are unusual; read as F, C, B and E (octave adjusted)",
            call. = FALSE)

  midi <- 12 * (octave + 1) + semis[letter] + accid[acc]   # A-4 = MIDI 69
  unname(a4 * 2^((midi - 69 + fine_tune / 100) / 12))
}
