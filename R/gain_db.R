# gain_db(): gain in dB (-6 = about half the amplitude).
gain_db <- function(x, db) {
  .check_number(db)
  gain(x, db_to_amp(db))
}
