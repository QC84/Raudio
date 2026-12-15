# play(): stream PCM bytes from to_pcm() into pw-play.
play <- function(pcm, sampling_freq = .fs()) {
  .check_number(sampling_freq, positive = TRUE)
  cmd <- sprintf("pw-play --raw --rate %d --channels %d --format %s -",
                 as.integer(sampling_freq), attr(pcm, "channels"), attr(pcm, "format"))
  con <- pipe(cmd, open = "wb")
  on.exit(close(con))      # close() waits for pw-play to finish
  writeBin(as.vector(pcm), con)
  invisible(pcm)
}
