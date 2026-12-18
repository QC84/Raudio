# Raudio

Offline digital audio in R: build sound sample by sample as plain numeric
vectors, shape it, save it as WAV and play it through PipeWire.

"Offline" means the whole signal is computed first, then played. It is not a
real-time synth, but every sample can be printed, tested and explained.
Raudio is a learning project: the code favours clarity over speed.

Tested on Debian 13 (PipeWire, R >= 4.1).

## Setup

On Debian or Ubuntu, two commands: see [step 3](#3-getting-your-copy) below.

## Quick start

    Rscript run.R                # list the demos
    Rscript run.R saw pluck      # play them; each is also saved as out/<demo>.wav

[DEMOS.md](DEMOS.md) says what each demo shows, what to listen for and what to look at.

From an R session:

```r
pkgload::load_all()                       # load Raudio from the source folder
x <- accumulate_phase(note_to_freq("A-4"), duration = 1) |>
  wave_saw() |>                           # anti-aliased saw, in [-1, 1]
  normalize(-20) |>                       # -20 dBFS RMS
  biquad("lowpass", 1200, q = 2) |>       # resonant low-pass
  apply_adsr(attack = 0.01, release = 0.3)
pcm <- x |> inspect() |> to_pcm()         # one-line stats, then 16-bit PCM
write_wav(pcm, "saw.wav")
play(pcm)
```

A signal is a numeric vector (mono) or a matrix (one column per channel).
The sampling rate defaults to 48 kHz: `options(raudio.sampling_freq = 44100)` changes it everywhere.
Tests: `Rscript -e 'testthat::test_local()'`.

To learn the audio behind it all, follow the [tourist's guide to digital audio](guide/README.md).

## Using this repository, step by step

This section assumes no experience with git or GitHub. Every command goes in
a terminal; lines starting with `#` are comments, and the text after
"You should see" is what the terminal answers when all is well.

### 1. Words you will meet

| Word | Meaning |
|---|---|
| **repository** ("repo") | a project folder plus its whole history; this page shows one |
| **git** | the program, on your computer, that records that history |
| **GitHub** | the website that hosts repositories and lets people work on them together |
| **clone** | your own complete copy of a repository, on your computer |
| **commit** | one saved step in the history: a set of changes with a message |
| **branch** | a parallel line of commits, to try things without touching `main` |
| **main** | the reference branch: the current, reviewed state of the project |
| **pull** | bring the latest commits from GitHub into your copy |
| **push** | send your commits from your copy to GitHub |
| **pull request** ("PR") | a proposal to bring a branch into `main`, with its changes shown for review |
| **fork** | your own copy of someone else's repository, on GitHub |
| **issue** | a bug report or a question, posted on the repository's Issues tab |

### 2. Just looking: no installation needed

- Browse the code by clicking through the folders above. `.md` files (like
  this one) are shown formatted.
- Read the guide to digital audio: [guide/README.md](guide/README.md).
- To get the files without git: green **Code** button, then **Download ZIP**.
  You get a snapshot; it will not update itself.

### 3. Getting your copy

Install the tools once (Debian or Ubuntu). `pipewire-bin` provides `pw-play`;
`r-cran-pkgload` and `r-cran-testthat` are the two R packages the project uses,
packaged by Debian:

    sudo apt install git r-base pipewire-bin r-cran-pkgload r-cran-testthat

Tell git who you are, once. It writes this name in your commits:

    git config --global user.name "Your Name"
    git config --global user.email "you@example.com"

Make the copy, and go into it:

    git clone https://github.com/QC84/Raudio.git
    cd Raudio

You should see `Cloning into 'Raudio'...` and then `done`. You now have a
folder `Raudio` with:

| Path | What it is |
|---|---|
| `R/` | the package code: one file per function (see step 8) |
| `tests/` | automatic checks of that code |
| `run.R` | the playground: all demos, by name |
| `DEMOS.md` | what each demo shows |
| `guide/` | the tourist's guide to digital audio |
| `out/` | created by the demos: the WAV files they save |

### 4. Playing the demos

From inside the `Raudio` folder:

    Rscript run.R                  # list the demos
    Rscript run.R sine saw         # play two of them

You should see a line of statistics per demo, then `[raudio] Saved out/sine.wav`,
then `[raudio] Playing...` and `[raudio] Done.` Open the WAV files in `out/`
with any audio player or editor.

### 5. Staying up to date

When the project changes on GitHub, bring the changes into your copy:

    git pull

You should see either `Already up to date.` or a list of changed files.

### 6. Experimenting safely

Change anything you like, for example a setting at the top of `run.R`. Then:

    git status            # which files changed
    git diff              # the changed lines: - removed, + added

To throw your changes away and get the original file back:

    git restore run.R

To keep your experiments, put them on a branch of your own:

    git switch -c my-tests                 # create the branch and move onto it
    git add run.R                          # choose what to save
    git commit -m "Try a slower attack"    # save it, with a message
    git switch main                        # back to the reference version
    git switch my-tests                    # and back to your experiments

`main` stays clean, so `git pull` keeps working on it.

### 7. Reviewing a pull request

Each pull request has a number, shown on the **Pull requests** tab. To try
pull request 15, for example, on your computer:

    git fetch origin pull/15/head:pr-15    # download it as a local branch pr-15
    git switch pr-15                       # move onto it
    Rscript -e 'testthat::test_local()'    # run the automatic tests
    Rscript run.R                          # and listen to its demos

You should see the tests end with `[ FAIL 0 | ... ]`. When done:

    git switch main
    git branch -D pr-15                    # delete the local copy

On the PR's page on GitHub, **Files changed** shows every changed line. Green
lines are added, red lines removed.

### 8. Contributing

1. Click **Fork** (top right) to get your own copy on GitHub.
2. Clone *your* fork, as in step 3, with your user name in the URL.
3. Make a branch, change things, commit (step 6).
4. Send the branch to your fork: `git push -u origin my-tests`.
   GitHub no longer accepts passwords here. The simplest way to sign in is the
   GitHub command line tool: `sudo apt install gh`, then `gh auth login`.
5. Back on GitHub, a yellow banner offers **Compare & pull request**. Click it,
   say what you changed and why, and submit.

Code layout in `R/`, so that every function is easy to find:

- one user-facing function per file, named after it: `note_to_freq()` lives in
  `R/note_to_freq.R`;
- a small internal helper (name starting with a dot) used by one function only
  stays in that function's file, e.g. `.seg()` in `R/apply_adsr.R`;
- helpers shared by several functions are grouped in one file per family:
  `R/checks.R` (`.check_*`, `.warn_*`), `R/options.R` (`.opt_*`),
  `R/waveforms.R` (anti-aliasing), `R/noise.R` (noise level).
  The header of each family file explains its rules.

Found a bug, or have a question? Open the **Issues** tab, then **New issue**.

### 9. When something goes wrong

| Message | What to do |
|---|---|
| `pw-play not found` | install PipeWire's tools: `sudo apt install pipewire-bin` |
| `there is no package called 'pkgload'` | `sudo apt install r-cran-pkgload` |
| `Your local changes ... would be overwritten` (on `git pull`) | put your changes aside, pull, take them back: `git stash`, `git pull`, `git stash pop` |
| `Permission denied (publickey)` | you cloned with an SSH address; switch to HTTPS: `git remote set-url origin https://github.com/QC84/Raudio.git` |
| `Authentication failed` (on `git push`) | passwords are refused; run `gh auth login` |
| `You are in 'detached HEAD' state` | you are looking at an old snapshot; `git switch main` brings you back |
| lost? | `git status` always says where you are and what changed |

## The signal chain

| Step | Functions | Role |
|---|---|---|
| Pitch and time | `note_to_freq()`, `beats_to_sec()` | note names to Hz, beats to seconds |
| Phase | `accumulate_phase()` | frequency to phase, one sample at a time |
| Source | `wave_sine/square/saw/triangle()`, `noise_white/pink/brown/colored()` | anti-aliased waveforms, coloured noise |
| Level | `normalize()`, `level_db()`, `gain()`, `gain_db()` | measure and set levels in dBFS |
| Filter | `biquad()`, `biquad_coefs()`, `biquad_response()`, `apply_biquad()` | the 7 RBJ cookbook filters |
| Envelope | `apply_adsr()` | attack, decay, sustain, release |
| Output | `inspect()`, `to_pcm()`, `write_wav()`, `play()` | stats, PCM bytes, WAV file, PipeWire |

## Roadmap

- State-variable filter (SVF) with a moving cutoff
- MS-20-style nonlinear filter (as in the Monotribe)
- Loudness in LUFS (K-weighting, ITU-R BS.1770)
- Sequencer: notes on a timeline, with the ADSR release starting at note-off
- Mixing and stereo panning
- Optional de-click fade
- Maybe Rcpp, for per-sample loops such as filters whose cutoff moves every sample

## License

GPL-3
