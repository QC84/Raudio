# Internal helpers for argument safety. Naming convention (one prefix per family,
# so `git grep -n '\.check_'` lists every guard and `git grep -n '\.warn_'` every warning):
#   .check_<what>(x, ..., arg = deparse(substitute(x)))
#       stop() if x is invalid, otherwise return invisible(x).
#   .warn_<what>(...)
#       warning() only, never stops; returns its first input invisibly.
# Messages: "<arg> must be <requirement>", always with call. = FALSE.
# A check on ONE argument goes through a helper; a check on a relation BETWEEN
# arguments (release vs signal length, freq vs Nyquist in a filter) stays inline
# in the function, with the same message shape.
# Global options live in R/options.R (.opt_<name>()).

###################################################################################
.check_number <- function(x, positive = FALSE, non_negative = FALSE, whole = FALSE,
                          arg = deparse(substitute(x))) {
  ok <- is.numeric(x) && length(x) == 1 && is.finite(x) &&
        (!positive || x > 0) && (!non_negative || x >= 0) && (!whole || x == round(x))
  if (!ok) stop(arg, " must be a single ",
                if (positive) "positive " else if (non_negative) "non-negative ",
                if (whole) "whole number" else "finite number", call. = FALSE)
  invisible(x)
}
###################################################################################
.check_numeric <- function(x, positive = FALSE, non_negative = FALSE,
                           arg = deparse(substitute(x))) {
  ok <- is.numeric(x) && length(x) >= 1 && all(is.finite(x)) &&
        (!positive || all(x > 0)) && (!non_negative || all(x >= 0))
  if (!ok) stop(arg, " must be a non-empty ",
                if (positive) "positive " else if (non_negative) "non-negative ",
                "finite numeric vector", call. = FALSE)
  invisible(x)
}
###################################################################################
# Sampling frequency in Hz: a positive whole number (pw-play and WAV need one).
.check_sampling_freq <- function(x, arg = deparse(substitute(x))) {
  .check_number(x, positive = TRUE, whole = TRUE, arg = arg)
}
###################################################################################
.check_flag <- function(x, arg = deparse(substitute(x))) {
  if (!(is.logical(x) && length(x) == 1 && !is.na(x)))
    stop(arg, " must be TRUE or FALSE", call. = FALSE)
  invisible(x)
}
###################################################################################
.check_string <- function(x, arg = deparse(substitute(x))) {
  if (!(is.character(x) && length(x) == 1 && !is.na(x) && nzchar(x)))
    stop(arg, " must be a single non-empty string", call. = FALSE)
  invisible(x)
}
###################################################################################
.check_note <- function(x, arg = deparse(substitute(x))) {
  if (!(is.character(x) && length(x) >= 1 && all(grepl("^[A-G][-#b]-?[0-9]$", x))))
    stop(arg, " must be like 'C-4', 'F#4' or 'Bb3'", call. = FALSE)
  invisible(x)
}
###################################################################################
# PCM bytes as made by to_pcm(): raw vector + format, channels, sampling_freq attrs.
.check_pcm <- function(x, arg = deparse(substitute(x))) {
  ok <- is.raw(x) && !is.null(attr(x, "format")) && !is.null(attr(x, "channels")) &&
        !is.null(attr(x, "sampling_freq"))
  if (!ok) stop(arg, " must come from to_pcm()", call. = FALSE)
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
# Number of samples for a duration in seconds, with its checks (at least one sample).
.n_samples <- function(duration, sampling_freq) {
  .check_number(duration, positive = TRUE)
  .check_sampling_freq(sampling_freq)
  n <- round(duration * sampling_freq)
  if (n < 1) stop("duration is too short: less than one sample", call. = FALSE)
  n
}
