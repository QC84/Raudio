###################################################################################
.check_number <- function(x, positive = FALSE, non_negative = FALSE, whole = FALSE,
                          name = deparse(substitute(x))) {
  ok <- is.numeric(x) && length(x) == 1 && is.finite(x) &&
        (!positive || x > 0) && (!non_negative || x >= 0) && (!whole || x == round(x))
  if (!ok) stop(name, " must be a single ",
                if (positive) "positive " else if (non_negative) "non-negative ",
                if (whole) "whole number" else "finite number", call. = FALSE)
  invisible(x)
}
###################################################################################
.check_numeric <- function(x, positive = FALSE, non_negative = FALSE,
                           name = deparse(substitute(x))) {
  ok <- is.numeric(x) && length(x) >= 1 && all(is.finite(x)) &&
        (!positive || all(x > 0)) && (!non_negative || all(x >= 0))
  if (!ok) stop(name, " must be a non-empty ",
                if (positive) "positive " else if (non_negative) "non-negative ",
                "finite numeric vector", call. = FALSE)
  invisible(x)
}
###################################################################################
.check_note <- function(x, name = deparse(substitute(x))) {
  if (!(is.character(x) && length(x) >= 1 && all(grepl("^[A-G][-#b]-?[0-9]$", x))))
    stop(name, " must be like 'C-4', 'F#4' or 'Bb3'", call. = FALSE)
  invisible(x)
}
###################################################################################
.warn_nyquist <- function(freq, sampling_freq) {
  if (any(abs(freq) >= sampling_freq / 2))
    warning("freq at or above Nyquist (sampling_freq / 2): output will alias",
            call. = FALSE)
  invisible(freq)
}
###################################################################################
