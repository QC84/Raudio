# gain(): multiply the signal by a linear factor (0.5 = about -6 dB).
gain <- function(x, amount) {
  .check_number(amount)
  x * amount
}
