# play(): send PCM bytes from to_pcm() to pw-play, report start, end and errors.
# The rate comes from the PCM itself; pass sampling_freq only to override it (varispeed).
play <- function(pcm, sampling_freq = attr(pcm, "sampling_freq")) {
  if (!is.raw(pcm) || is.null(attr(pcm, "format")) || is.null(attr(pcm, "channels")))
    stop("pcm must come from to_pcm()", call. = FALSE)
  .check_number(sampling_freq, positive = TRUE, whole = TRUE)
  if (!nzchar(Sys.which("pw-play")))
    stop("pw-play not found: is PipeWire installed?", call. = FALSE)

  cmd <- sprintf("pw-play --raw --rate %d --channels %d --format %s -",
                 as.integer(sampling_freq), as.integer(attr(pcm, "channels")),
                 attr(pcm, "format"))

  message("[raudio] Playing... (", cmd, ")")
  con <- pipe(cmd, open = "wb")
  on.exit(close(con))                  # closes the pipe if writeBin() fails
  writeBin(as.vector(pcm), con)
  on.exit()                            # success: close by hand to get pw-play's status
  status <- close(con)                 # waits for pw-play to finish

  if (!is.null(status) && status != 0)
    warning("pw-play exited with status ", status, call. = FALSE)
  else
    message("[raudio] Done.")
  invisible(pcm)
}
