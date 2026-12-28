"""music.py: loops made from numbers. python tools/sound/music.py   -> assets/sfx/musiccalm.ogg and musicfight.ogg
Both have the same beats and length and run together in the game; only their loudness changes, so the fight comes in without a cut.
Built on a circle: what rings over the end lands at the start, so there is no joint. The tune is your own: never rebuild one you know."""
import os
import sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import synth as s
from synth import SR, env, high, low, noise, ring, thump, tt

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'assets', 'sfx')
BEAT = 60 / 80
NOTE = {n: i for i, n in enumerate('C C# D Eb E F F# G Ab A Bb B'.split())}
hz = lambda n: 440 * 2 ** ((NOTE[n[:-1]] + 12 * (int(n[-1]) + 1) - 69) / 12)
CHORDS = {'Am': 'A C E', 'F': 'F A C', 'C': 'C E G', 'G': 'G B D', 'Dm': 'D F A', 'E': 'E Ab B'}
BARS = 'Am F C G Am Dm E E  Am F C G Dm F E Am'.split()
TUNE = ('A4:2 C5:1 E5:1 F5:3 E5:1 D5:1 C5:1 G4:2 B4:3 -:1 C5:2 A4:1 C5:1 D5:2 F5:2 E5:3 D5:1 B4:4 '
        'E5:2 C5:1 E5:1 A5:3 G5:1 E5:2 C5:2 D5:3 B4:1 F5:2 D5:1 F5:1 A5:2 G5:1 F5:1 E5:2 Ab4:2 A4:4')


class Circle:
    def __init__(self, beats):
        self.x = np.zeros(int(beats * BEAT * SR))

    def put(self, beat, sound, g=1.):
        i = (int(beat * BEAT * SR) + np.arange(len(sound))) % len(self.x)
        np.add.at(self.x, i, g * sound)


def bow(f, d, bright=5.):      # strings: a few players a little apart
    t, x = tt(d), 0
    for _ in range(3):
        p = 2 * np.pi * np.cumsum(f * (1 + s.rng.uniform(-.003, .003)) * (1 + .0035 * np.sin(2 * np.pi * 5.2 * t + s.rng.uniform(0, 6)))) / SR
        x = x + sum(np.sin(k * p) / k * np.exp(-k / bright) for k in range(1, 1 + min(10, int(8000 / f))))
    return x / 3 * np.sin(np.clip(np.minimum(t / .25, (d - t) / .5), 0, 1) * np.pi / 2) ** 2


def pluck(f, d=2.2):
    return ring(d, [f, 2 * f, 3 * f, 4.01 * f], [1, .5, .2, .1], [.9, .5, .25, .15])


def tones(chord, octave):
    out, last = [], -1
    for n in CHORDS[chord].split():
        octave += NOTE[n] < last
        last = NOTE[n]
        out.append(hz(n + str(octave)))
    return out


def sheet(fight):
    s.seed('music')
    c = Circle(len(BARS) * 4)
    for i, h in enumerate(BARS):
        c.put(i * 4, bow(tones(h, 2)[0], 4 * BEAT + .5, 3), .30)
        for f in tones(h, 3):
            c.put(i * 4, bow(f, 4 * BEAT + .5, 4), .10 if not fight else .13)
        for j in range(8):
            f = (tones(h, 3) + tones(h, 4))[[0, 2, 3, 4, 5, 4, 3, 2][j]]
            c.put(i * 4 + j * .5, pluck(f), .10 if not fight else .05)
        if fight:
            for b in (0, 1.5, 2, 3.5):
                c.put(i * 4 + b, thump(.6, 110, 46, .14), .50)
            for b in np.arange(0, 4, .5):
                c.put(i * 4 + b, bow(tones(h, 2)[0], .30, 5), .20)
                c.put(i * 4 + b + .25, high(noise(.08, 3000, 9000) * env(.08, .001, .02), 2000), .10)
    b = 0.
    for x in TUNE.split():
        n, l = x.split(':')
        if n != '-':
            c.put(b, bow(hz(n) * (.5 if fight else 1), float(l) * BEAT + .15, 6), .22 if not fight else .30)
        b += float(l)
    assert b == len(BARS) * 4, ('the tune and the chords have different lengths', b)
    return low(c.x, 9000)


if __name__ == '__main__':
    for name, fight in (('musiccalm', False), ('musicfight', True)):
        s.save(f'{OUT}/{name}.ogg', sheet(fight), -6 if not fight else -4)
    print('written, seconds:', len(BARS) * 4 * BEAT)
