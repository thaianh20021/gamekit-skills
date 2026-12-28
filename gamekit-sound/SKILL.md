---
name: gamekit-sound
description: Make all the sounds and music of a game from code, without recordings, licences or voices - steps, blows, hits, magic, foes, fires, menus, and two-sheet music that swells when a fight begins - then measure and judge them although nobody here can hear. Use when a game is silent, when sounds are shrill, dull, too loud, repetitive or late, when a new weapon, foe, place or boss needs its sound, or when the user says "thêm nhạc", "âm thanh nghe chán", "tiếng chém", "nhạc nền", "nhạc boss", "tiếng ồn quá". For recordings or everyday foley use the earshot skill, for film soundtracks real-sound. Part of the gamekit set.
---

# gamekit-sound: sounds from numbers

```bash
python tools/sound/sounds.py [names]       # assets/sfx/NAME.wav, or NAME_1..3 when it is heard often
python tools/sound/music.py                # musiccalm.ogg and musicfight.ogg (needs ffmpeg)
python tools/sound/check_sounds.py         # loudness, clicks, shrillness, loops; must say 0 FAIL
bash run.sh import
```
`tools/sound/synth.py` holds the pieces (`noise sweep ring thump layer room env swell low high`), `sounds.py` the sounds of THIS game, `src/sfx.gd` `MAP` says which event plays which file and how loud.

## A new sound
1. **What makes the noise?** Name the materials and the moments: "heel, then sole on grass", "string let go, then air". Two to four layers, each with its own start.
2. Build: a **body** (`thump`: pitch falls from f0 to f1), a **skin** (`noise` between two frequencies, falls in 20 to 60 ms), if metal or glass a **ring** (partials that are not multiples: 1, 2.76, 5.4), a little `room`.
3. Heard often? Three takes with slightly different numbers (`(3, step)` in `SOUNDS`): one take repeated sounds like a machine gun.
4. A line in `MAP`, import, `check_sounds.py`, and listen: see below.

Where things sit: steps -14 dB, swings -8, hits -3, the hero's pain -2, warnings -12, big moments 0. What comes every second must be quiet and short.
Every element or weapon has a colour of its own: fire low and rough, ice thin and high but below 6 kHz, lightning dry clicks, wind only `sweep`.
A **warning** must be heard before it is seen: another pitch per kind of blow, 0.3 to 0.4 s long, ending where the blow lands.

## Music
Two sheets with the same chords and length run all the time; `sfx.gd` only turns the second one up when somebody hunts the hero. No cut, no wrong bar.
`BARS` (chords) and `TUNE` (`note:beats`) in `music.py` are the piece; notes that ring over the end land at the start, so the loop has no joint.
- Calm: 60 to 80 beats a minute, few notes, long rests, one instrument with the tune. It is heard for hours: a tune that is too clever annoys after ten minutes.
- Fight: same speed felt twice as fast: drum on every beat, low strings in eighths. No high notes held long, they hurt.
- A boss or a place gets its own two sheets, 32 bars or more; under a minute one hears it going round.
- Mood of games the owner loves: yes (slow harp, warm strings, minor with a bright bar). A tune one could name: never.

No voices made of babble. The owner of the first game took them out within an hour; silence with good text is better.

## Judging without ears
Numbers find faults, not beauty. If the skill `earshot` is there, let it listen (what is it like, which of the two is closer to "sword on armour", does the loop breathe) and compare old with new. Say plainly to the owner that nobody has heard it by ear yet, and ask them to tell which sound annoys: that is worth more than any measuring.
