# Demos

    Rscript run.R              # list demos
    Rscript run.R saw sine     # run them in order

Each demo prints its stats, saves `out/<demo>.wav`, then plays it.
Every source sits at -20 dBFS RMS, so differences in loudness are real.
The note is Eb4 (311 Hz) unless stated; the sampling rate is 48 kHz (Nyquist 24 kHz).

## Envelopes

| Demo | Purpose | Hear | See |
|---|---|---|---|
| baseline | default ADSR on a triangle | a plain note | waveform: attack, sustain plateau, release |
| exp, linear | same ADSR, two curve shapes | exp is smoother, more natural | waveform: curved vs straight segments |
| pluck | instant attack, no sustain | a plucked string | waveform: sharp front, long decay |
| pad | slow attack, high sustain | a note that swells in and out | waveform: slow rise and fall |
| noenv | saw with no envelope | clean start, click at the end | spectrogram: vertical line at the end (broadband click) |

## Waveforms

| Demo | Purpose | Hear | See |
|---|---|---|---|
| sine | pure tone | flat, no colour | spectrum: one peak at 311 Hz |
| baseline | triangle | soft, flute-like | spectrum: odd harmonics, falling fast (1/n^2) |
| square | square | hollow, clarinet-like | spectrum: odd harmonics only (1/n) |
| saw | saw | bright, buzzy | spectrum: every harmonic (1/n) |
| stereo | L = sine, R = saw | a different timbre in each ear | waveform: two different channels |
| rate44k | 44.1 kHz instead of 48 kHz | same pitch as baseline | stats line: 44100 Hz; spectrum peak at the same frequency |
| phase90 | L = sine, R = same sine 90 deg ahead | one tone, no longer centred (use headphones) | waveform: R peaks a quarter cycle before L |

## Anti-aliasing

| Demo | Purpose | Hear | See |
|---|---|---|---|
| hi_saw_naive, hi_saw | saw at Eb7 (2489 Hz), naive vs PolyBLEP | naive has faint off-key tones | spectrum: extra peaks between harmonics in the naive one |
| sweep_saw_naive, sweep_saw | saw sweep 100 Hz -> 10 kHz | naive: tones going DOWN as the note goes up | spectrogram: lines folding back down from 24 kHz |
| sweep_square_naive, sweep_square | same, square | same | same |
| sweep_tri_naive, sweep_tri | same, triangle | aliases much fainter (harmonics fall faster) | same, dimmer lines |

## Noise

| Demo | Purpose | Hear | See |
|---|---|---|---|
| noise_white | flat spectrum | bright hiss | spectrum: flat (0 dB/octave) |
| noise_pink | 1/f | balanced, like rain | spectrum: -3 dB/octave |
| noise_brown | 1/f^2 | deep rumble, like surf | spectrum: -6 dB/octave |
| noise_brown_dc | brown without the 20 Hz floor | quieter than noise_brown | waveform: slow wander away from zero |
| noise_burst | white noise, very short envelope | a percussive "tss" | waveform: short burst |
| noise_wide | independent pink noise L and R | wide, all around you | waveform: L and R differ |
| noise_mono | identical pink noise L and R | a point in the centre | waveform: L and R identical |
| lineup_rms | sine, tri, saw, square, white, pink, brown at equal RMS | close in loudness | waveform: unequal peaks |
| lineup_peak | same at equal peak | square and white blast, pink and brown whisper | waveform: equal peaks |

## Filters

| Demo | Purpose | Hear | See |
|---|---|---|---|
| lp_cutoffs | saw through low-pass 250 Hz -> 8 kHz, 1 s each | dark -> bright | spectrogram: top edge of the harmonics climbs step by step |
| lp_noise | same on white noise | rumble -> hiss | spectrogram: top edge of the noise climbs |
| lp_resonance | low-pass at 800 Hz, Q 0.5 -> 10 | a whistle grows | spectrogram: bright band at 800 Hz |
| hp_hihat | high-pass 7 kHz on a noise burst | the real "tss" | spectrum: nothing much below 7 kHz |
| bp_wind | band-pass 1 kHz, Q 10, on noise | pitched hiss, like wind | spectrogram: narrow band at 1 kHz |
| notch_ab | notch at 1 kHz: off, on, off, on | the sound gets slightly hollow | spectrogram: gap at 1 kHz in seconds 2 and 4 |
| peak_ab | +12 dB peak at 2 kHz: off, on, off, on | nasal, honky | spectrogram: harmonics near 2 kHz brighter in seconds 2 and 4 |
| shelves | flat, low shelf +12 dB, high shelf +12 dB | flat, boomy, airy | spectrogram: bottom, then top, brighter |
| lp_stereo | low-pass on a stereo matrix | wide but muffled | waveform: both channels smoothed |
