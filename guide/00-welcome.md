# 0. Welcome

*The route, the luggage, and how to listen along the way.*

This guide follows a sound from its very first idea, a note name such as
"Eb4", all the way to a loudspeaker. Each stop is one step that a computer
takes, explained three ways: in plain words, in maths, and in working R code.
The code is Raudio, a small R package written for this journey.

## Why offline?

Most audio software works in *real time*: it has a few milliseconds to compute
the next slice of sound before the speaker needs it. Raudio does the opposite.
It computes the **whole** signal first, as an ordinary R vector, and only then
plays it. That makes it slow for a musician, but perfect for learning:

- every sample can be printed, plotted, measured and tested;
- every step is a plain function, from numbers to numbers;
- nothing is hidden in a callback racing against the clock.

## The luggage

You need R (4.1 or later) and PipeWire, which provides the `pw-play` command.
On Debian:

```
sudo apt install git r-base pipewire-bin r-cran-pkgload r-cran-testthat
git clone https://github.com/QC84/Raudio && cd Raudio
```

## How to listen along the way

Every stop comes with demos. From the repository root:

```
Rscript run.R                 # list all demos
Rscript run.R sine saw        # play them, one after the other
```

Each demo prints a one-line summary, saves `out/<demo>.wav`, then plays it.
Open the WAV files in any audio editor, spectrum analyser or spectrogram viewer
to *see* what you hear. Every sound source is set to the same level (-20 dBFS
RMS, chapter 8) before its envelope, so when one sounds louder than another,
the difference is real.

## The whole trip, in one pipe

Here is the full route in a few lines. Each line is a stop of this guide:

```r
pkgload::load_all()                                   # load Raudio
accumulate_phase(note_to_freq("Eb4"), duration = 2) |> # chapters 3 and 4
  wave_saw() |>                                        # chapters 5 and 6
  normalize(-20) |>                                    # chapter 8
  biquad("lowpass", 1200, q = 2) |>                    # chapter 10
  apply_adsr() |>                                      # chapter 9
  to_pcm() |> play()                                   # chapter 11
```

In Raudio a signal is a numeric vector (one channel, mono) or a matrix with
one column per channel (stereo: two columns, left and right). Values live
between -1 and 1.

Next stop: what sound actually is.
