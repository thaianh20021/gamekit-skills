"""sounds.py: every sound of THIS game. python tools/sound/sounds.py [names]  -> assets/sfx/NAME.wav (then: bash run.sh import)
Three takes of whatever is heard often (step_1, step_2, ...), or the ear hears the machine. Which event plays which file: src/sfx.gd MAP."""
import os
import sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import synth as s
from synth import env, high, layer, low, noise, ring, room, swell, sweep, thump, tt

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'assets', 'sfx')


def step(i):      # heel, then the sole on dry grass
    k = 1 + .07 * i
    return layer((0, .9, thump(.12, 120 * k, 70, .025)), (.005, .55, noise(.10, 700, 4200 * k, -.5) * env(.10, .004, .022)), (.045, .30, noise(.10, 1500, 6000, -.3) * env(.10, .012, .025)))


def swing(i):
    d = .26 + .02 * i
    return high(sweep(d, [500, 1700 + 250 * i, 2600, 900], .6) * swell(d, .55, 2.4), 250)


def hit(i):
    return layer((0, 1.2, thump(.22, 190 + 15 * i, 62, .055)), (0, 1.1, noise(.12, 500, 5200, -.5) * env(.12, .001, .024)), (.004, .22, ring(.3, [880 + 60 * i, 2430, 4100], [1, .5, .3], [.05, .03, .02])))


def brk():      # the stance breaks: a plate gives way
    return room(layer((0, 1.2, thump(.35, 160, 48, .10)), (0, .5, ring(.9, [523, 1444, 2830, 4270], [1, .7, .4, .2], [.30, .18, .10, .06])), (.02, .8, noise(.25, 900, 6000, -.4) * env(.25, .002, .05))))


def ouch():      # a blow that lands on the hero: dull, no voice
    return layer((0, 1.4, thump(.32, 140, 45, .09)), (0, .8, noise(.16, 200, 1800, -.6) * env(.16, .002, .04)))


def warn():      # a foe winds up: something is drawn back
    return low(sweep(.42, [240, 420, 800], .5) * swell(.42, .8, 1.6), 1800)


def fall():
    return room(layer((0, 1., thump(.30, 110, 42, .08)), (.10, .7, noise(.4, 300, 2600, -.6) * env(.4, .02, .10)), (.22, .8, thump(.25, 90, 40, .07))))


def ignite():
    d = 1.6
    return layer((0, 1., sweep(d, [220, 900, 1500, 700, 500], .9) * env(d, .10, .45)), (.05, .9, thump(.6, 95, 45, .20)), *[(.25 + .1 * j + s.rng.uniform(0, .06), .5, noise(.03, 1800, 8000) * env(.03, .001, .006)) for j in range(9)])


def rest():
    return room(layer(*[(i * .16, .5, ring(1.6, [f, 2 * f, 3 * f], [1, .35, .12], [.55, .3, .15])) for i, f in enumerate((392, 493.9, 587.3))]), .6)


SOUNDS = {'step': (3, step), 'swing': (3, swing), 'hit': (3, hit), 'break': (0, brk), 'ouch': (0, ouch), 'warn': (0, warn), 'fall': (0, fall), 'ignite': (0, ignite), 'rest': (0, rest),
          'dodge': (0, lambda: high(sweep(.24, [350, 1100, 500], .7) * swell(.24, .35, 1.8), 150)), 'ring': (0, lambda: ring(.7, [1318, 2637, 3951], [1, .4, .2], [.22, .12, .06])),
          'down': (0, lambda: room(layer((0, 1., thump(1.2, 120, 36, .35)), (0, .5, low(noise(1.0, 80, 900, -.6), 700) * env(1.0, .02, .3))), .8))}

if __name__ == '__main__':
    for name in sys.argv[1:] or SOUNDS:
        takes, f = SOUNDS[name]
        for i in range(max(takes, 1)):
            s.seed(f'{name}{i}')
            s.save(f'{OUT}/{name}_{i + 1}.wav' if takes else f'{OUT}/{name}.wav', f(i) if takes else f())
    print('written', len(sys.argv[1:] or SOUNDS), 'sounds')
