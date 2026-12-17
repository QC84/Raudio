# 3. Notes and time

*From "Eb4, two beats" to "311.13 Hz, one second".*

Musicians speak in notes and beats; oscillators want hertz and seconds. This
stop builds the two small converters between them.

## Octaves and semitones

An octave is a doubling of frequency (chapter 1). Western music splits it into
12 **semitones**. In *equal temperament* every semitone is the same ratio $r$,
and 12 of them make a doubling:

```math
r^{12} = 2 \quad\Longrightarrow\quad r = 2^{1/12} \approx 1.0595
```

Each semitone is about 6 % higher than the one below. Smaller steps are
measured in **cents**: 100 cents per semitone, 1200 per octave. A trained ear
notices a few cents.

## Numbering the notes

We give each note a number $m$, one per semitone (the MIDI numbering), and pin
one reference: A4 = 440 Hz = note 69. Then every note follows:

```math
f = 440 \cdot 2^{(m - 69)/12}
```

and $c$ cents of fine tuning simply add $c/100$ semitones:

```math
f = 440 \cdot 2^{(m - 69 + c/100)/12}
```

## Names to numbers

Raudio writes notes the way trackers do: a letter, an accidental, an octave.
`"C-4"` (natural), `"F#4"` (sharp), `"Bb3"` (flat). Octaves follow the
scientific convention: C4 is middle C (261.63 Hz), and A4 is 440 Hz.

The note number is the octave plus one, times 12, plus the letter's place in
the octave, plus the accidental (the "+ 1" makes the C of octave -1 note 0, as in MIDI):

```math
m = 12\,(\text{octave} + 1) + \text{letter} + \text{accidental}
```

with C = 0, D = 2, E = 4, F = 5, G = 7, A = 9, B = 11, and sharp = +1,
flat = -1. For Eb4: $m = 12 \cdot 5 + 4 - 1 = 63$, so
$f = 440 \cdot 2^{-6/12} \approx 311.13$ Hz.

## The code

`R/note_to_freq.R`, checks left out:

```r
note_to_freq <- function(note = "A-4", fine_tune = 0, a4 = 440) {
  semis <- c(C = 0, D = 2, E = 4, F = 5, G = 7, A = 9, B = 11)
  accid <- c("-" = 0, "#" = 1, "b" = -1)

  letter <- substr(note, 1, 1)
  acc    <- substr(note, 2, 2)
  octave <- as.integer(substring(note, 3))

  midi <- 12 * (octave + 1) + semis[letter] + accid[acc]   # A-4 = MIDI 69
  unname(a4 * 2^((midi - 69 + fine_tune / 100) / 12))
}
```

It is vectorised: `note_to_freq(c("C-4", "E-4", "G-4"))` returns a whole chord.
`a4` lets you retune the reference (432 Hz, baroque 415 Hz...).

## Beats to seconds

Tempo is given in **beats per minute** (bpm); a beat is a quarter note. One beat
lasts $60 / \text{bpm}$ seconds:

```math
t = \text{beats} \cdot \frac{60}{\text{bpm}}
```

```r
beats_to_sec <- function(beats = 1, bpm = 120) beats * 60 / bpm   # checks left out
```

At 120 bpm, 4 beats (one bar of 4/4) last 2 seconds: that is the length of
most demos in `run.R`.

```r
dur <- beats_to_sec(4, bpm = 120)                  # 2 s
f   <- note_to_freq("Eb4")                         # 311.13 Hz
```

## Hear and see

| Demo | Hear | See |
|---|---|---|
| `sine` | Eb4 for 4 beats at 120 bpm | summary line: 2.00 s; spectrum peak at 311 Hz |
| `hi_saw` | Eb7, three octaves up | spectrum: fundamental at 2489 Hz, that is 311.13 x 8 |

## Takeaways

- An octave doubles the frequency; a semitone multiplies it by $2^{1/12}$.
- Number the notes, pin A4 = 440 Hz = 69, and every pitch follows from one formula.
- Tempo turns beats into seconds: $t = \text{beats} \cdot 60 / \text{bpm}$.
