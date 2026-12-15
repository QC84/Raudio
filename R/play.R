# play(): send PCM bytes from to_pcm() to pw-play, report start, end and errors.
play <- function(pcm, sampling_freq = .fs()) {
  .check_number(sampling_freq, positive = TRUE)
  if (!nzchar(Sys.which("pw-play")))
    stop("pw-play not found: is PipeWire installed?", call. = FALSE)

  cmd <- sprintf("pw-play --raw --rate %d --channels %d --format %s -",
                 as.integer(sampling_freq), as.integer(attr(pcm, "channels")),
                 attr(pcm, "format"))

  message("[raudio] Playing... (", cmd, ")")
  con <- pipe(cmd, open = "wb")
  writeBin(as.vector(pcm), con)
  status <- close(con)                 # waits for pw-play to finish

  if (!is.null(status) && status != 0)
    warning("pw-play exited with status ", status, call. = FALSE)
  else
    message("[raudio] Done.")
  invisible(pcm)
}
