"""cast.py: who and what appears in THIS game. Change this file; doll.py, moves.py and shoot.py stay as they are.

python tools/figures/cast.py look NAME [moves...]    -> out/look_NAME.png, one row per move and view, three times enlarged: LOOK at it
python tools/figures/cast.py build all | NAMES...    -> assets/ch/NAME.png + NAME.json (then: bash run.sh import)
VIEW=s,e python ... look  shows only those views."""
import os
import sys
os.environ.setdefault('OPENBLAS_NUM_THREADS', '1')
from concurrent.futures import ProcessPoolExecutor
import numpy as np
from PIL import Image
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import moves
from doll import V, Doll, cycle, unit
from shoot import VIEWS, Body, material, pack, shoot

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'))

# ---- materials: one colour each, the four tones are made from it ----
for name, rgb in dict(cloth=(66, 116, 104), cloth2=(150, 88, 58), pants=(74, 66, 80), boot=(70, 50, 44), belt=(112, 76, 48), cape=(168, 72, 54), iron=(112, 120, 146), rust=(132, 104, 88),
                      jelly=(86, 158, 190), jelly2=(52, 104, 148), bark=(92, 70, 60), pine=(46, 92, 78), stone=(112, 114, 128), moss=(84, 118, 70), ash=(58, 54, 62)).items():
    material(name, rgb)
material('skin', ((150, 84, 78), (222, 156, 136), (252, 214, 188), (255, 232, 212)), soft=True)
material('hair', (92, 70, 62), hair=True)
material('hairtip', (150, 112, 78), hair=True)
material('blade', ((104, 116, 148), (166, 180, 208), (226, 234, 248), (255, 255, 255)), weight=2.6, thin=True)
material('wood', (128, 88, 60), weight=1.8, thin=True)
material('gold', (214, 160, 66), weight=1.5)
material('grass', (78, 122, 66), thin=True)
material('fire', ((206, 66, 24), (246, 128, 36), (255, 186, 70), (255, 240, 160)), weight=2.)
material('ember', ((130, 34, 26), (206, 74, 30), (250, 130, 44), (255, 206, 110)), weight=1.6)


# ---- pieces most people are made of ----
def legs(B, J, pants, boot, r):
    for q in 'rl':
        hip, knee, foot = J[q + '_hip'], J[q + '_knee'], J[q + '_foot']
        k = B.tube(hip, knee, r * 1.12, r * .92, pants)
        B.tube(knee, knee * .45 + foot * .55, r * .92, r * .9, pants, k)
        top = knee * .72 + foot * .28
        k = B.tube(top, foot, r * 1.12, r * 1.05, boot)
        B.tube(foot, foot + J['R'] @ V(0, -.006, .055), r, r * .82, boot, k)


def arms(B, J, sleeve, hand, r):
    for q in 'rl':
        k = B.tube(J[q + '_shoulder'], J[q + '_elbow'], r * 1.2, r, sleeve)
        B.tube(J[q + '_elbow'], J[q + '_hand'], r, r * .92, sleeve, k)
        B.ball(J[q + '_hand'], r * 1.18, hand)


def skirt(B, J, mat, hem, long=.115, top=.062, low=.108, n=12):
    """The coat below the belt: strips that follow the nearer leg."""
    k = B.new()
    for i in range(n):
        a = 2 * np.pi * i / n
        q = 'l' if np.sin(a) > 0 else 'r'
        leg, w = unit(J[q + '_knee'] - J[q + '_hip']), abs(np.sin(a)) * .5 + .35
        d = unit(V(0, -1, 0) * (1 - w) + leg * w)
        ring = lambda r: J['hip'] + J['R'] @ V(np.sin(a) * r, 0, np.cos(a) * r * .87)
        A, E = ring(top), ring(low) + d * long
        B.tube(A, E, .024, .021, mat, k)
        B.ball(E + (E - A) * .11, .0125, hem, k)


def cape_of(B, cape, mat, r=.015):
    k = B.new()
    for i in range(len(cape) - 1):
        for t in np.linspace(0, 1, 4):
            strip = cape[i] * (1 - t) + cape[i + 1] * t
            B.chain(strip[:-1] if (i + int(t * 3)) % 2 else strip, lambda u: r, mat, k)      # an uneven lower edge


# ---- the cast ----
def traveller(D, f, chains, B):
    J, r, (hair, cape) = D.joints(f), D.b['head'], chains
    H, Rh, Rc = J['head'], J['Rh'], J['Rc']
    at = lambda *v: H + Rh @ V(*v)
    legs(B, J, 'pants', 'boot', .032)
    arms(B, J, 'cloth', 'belt', .0265)
    skirt(B, J, 'cloth', 'gold')
    k = B.tube(J['hip'], J['chest'], .056, .066, 'cloth')
    B.tube(J['chest'], J['neck'], .058, .040, 'cloth', k)
    B.tube(J['hip'] + Rc @ V(0, .012, 0), J['hip'] + Rc @ V(0, .018, 0), .066, .066, 'belt', k)
    B.ball(J['hip'] + Rc @ V(0, .016, .060), .014, 'gold', k)
    B.tube(J['neck'] + Rc @ V(-.035, .0, .02), J['neck'] + Rc @ V(.035, .0, .02), .030, .030, 'cape')          # a scarf
    k = B.tube(at(0, .01, .004), at(0, -.050, .030), r * .92, r * .74, 'skin')
    cap = B.tube(at(0, .034, -.030), at(0, -.01, -.056), r * 1.03, r * .96, 'hair')
    for a, y, w in ((-1.30, -.085, .024), (-.95, -.020, .028), (-.56, .008, .030), (-.18, -.004, .031), (.22, .020, .030), (.62, .004, .030), (1.0, -.026, .028), (1.34, -.085, .024)):      # fringe
        top, mid = at(np.sin(a * .4) * r * .45, r * .86, np.cos(a * .4) * r * .40), at(np.sin(a) * r * .90, r * .50, np.cos(a) * r * .82)
        B.tube(top, mid, .040, w, 'hair', cap)
        B.tube(mid, at(np.sin(a + .06) * r * .97, y, np.cos(a + .06) * r * .95), w, .005, 'hair')
    for j, c in enumerate(hair):
        B.chain(c, (lambda t: .021 * (1 - t ** 3) + .005) if j >= 9 else (lambda t: .046 * max(0, 1 - t ** 2.6) + .007), 'hair', tip='hairtip')
    cape_of(B, cape, 'cape')
    for x in (-1, 1):
        B.eye(at(x * r * .40, -.036, r * .92), Rh @ V(x * .42, 0, .9), [[1, 1], [1, 2], [3, 4], [3, 4]], {1: (36, 26, 34), 2: (255, 250, 240), 3: (40, 84, 92), 4: (86, 160, 160)})
    if f['show'] > .5:
        h, d = J['r_hand'], J['blade']
        g = unit(np.cross(d, V(.3, .2, 1)))
        k = B.tube(h - d * .055, h + d * .03, .013, .013, 'wood')
        B.tube(h + d * .038 - g * .038, h + d * .038 + g * .038, .012, .012, 'gold', k)
        B.tube(h + d * .05, h + d * .46, .0185, .0165, 'blade')
        B.tube(h + d * .46, h + d * .52, .0165, .004, 'blade', B.part)


def husk(D, f, chains, B):
    """An empty suit of armour with a long axe."""
    J, r, (_, cape) = D.joints(f), D.b['head'], chains
    H, Rh, Rc = J['head'], J['Rh'], J['Rc']
    at = lambda *v: H + Rh @ V(*v)
    legs(B, J, 'iron', 'iron', .037)
    arms(B, J, 'iron', 'ash', .033)
    k = B.tube(J['hip'], J['chest'], .070, .086, 'cloth2')
    B.tube(J['chest'], J['neck'], .080, .05, 'iron', k)
    skirt(B, J, 'cloth2', 'rust', .13, .074, .112)
    for q, x in (('r', -1), ('l', 1)):
        k = B.ball(J[q + '_shoulder'] + Rc @ V(x * .016, .014, 0), .052, 'iron')
        B.ball(J[q + '_shoulder'] + Rc @ V(x * .034, -.026, 0), .043, 'iron', k)
    k = B.tube(at(0, .02, 0), at(0, -.05, .012), r * 1.06, r * .92, 'iron')
    B.tube(at(0, .03, -.01), at(0, r * 1.2, -.03), r * 1.02, .05, 'iron', k)
    k = B.tube(at(-.080, .010, r * .90), at(0, .010, r * 1.05), .024, .024, 'ash')
    B.tube(at(0, .010, r * 1.05), at(.080, .010, r * .90), .024, .024, 'ash', k)
    for x in (-1, 1):
        B.eye(at(x * .048, .008, r * 1.12), Rh @ V(x * .35, 0, .93), [[1, 1, 1], [2, 2, 1]], {1: (255, 150, 60), 2: (255, 236, 170)})
    cape_of(B, cape, 'cloth2', .017)
    h, d = J['r_hand'], J['blade']
    b = h + d * .60
    B.tube(h - d * .32, b, .0125, .0125, 'wood')
    e = unit(np.cross(d, V(0, 0, 1) if abs(d[2]) < .8 else V(1, 0, 0)))
    k = B.new()
    for t in np.linspace(-.07, .07, 13):
        B.tube(b + d * (t * .6 - .02), b + d * (t * 1.35 - .02) + e * (.100 - 5 * t * t), .013, .011, 'iron', k)
        B.ball(b + d * (t * 1.38 - .02) + e * (.112 - 5 * t * t), .011, 'blade', k)


def slime(a, move, t, B):
    """A creature without bones: a = angle of the loop, t = 0..1 through a move that plays once."""
    squash, hop, lean, low = .10 * np.sin(a), 0., 0., 0.
    if move == 'walk':
        squash, hop = .16 * np.sin(a), max(0, np.sin(a)) * .16
    elif move == 'bump':
        lean = .30 * np.sin(np.pi * min(1, max(0, (t - .3) / .5)))
        squash = -.28 * min(1, t / .3) if t < .3 else .22 * np.sin(np.pi * min(1, (t - .3) / .5))
    elif move == 'hurt':
        squash = -.30 * (1 - t)
    elif move == 'broken':
        squash = -.22 + .04 * np.sin(a)
    elif move == 'die':
        low = t
    w, h = .30 * (1 - squash * .6) * (1 + low * .55), .34 * (1 + squash) * (1 - low * .85)
    k = B.new()
    for i in range(9):
        y = i / 8
        B.ball(V(0, hop + h * y * .9 + .02, lean * y), max(w * np.sqrt(max(0, 1 - (y * .92) ** 2.4)), .02), 'jelly2' if y < .2 else 'jelly', k)
    c = V(0, hop + h * .62, lean * .7)
    B.ball(c + V(-.10, h * .30, w * .3), .035, 'blade', k)      # a wet light
    if low < .6:
        for x in (-1, 1):
            B.eye(c + V(x * .10, 0, w * .82), V(x * .3, .1, .95), [[1, 2], [1, 1], [1, 1]], {1: (24, 26, 48), 2: (240, 250, 255)})


def pine(a, move, t, B):
    B.tube(V(0, 0, 0), V(0, .35, 0), .035, .026, 'bark')
    for i in range(5):
        y, r = .24 + i * .145, .24 - i * .042
        k = B.new()
        for j in range(11):
            u = 2 * np.pi * (j / 11 + i * .13)
            B.tube(V(0, y + .15, 0), V(np.cos(u) * r, y - .02 + .02 * np.sin(u * 3), np.sin(u) * r), .045, .020, 'pine', k)


def rock(a, move, t, B):
    k = B.new()
    for x, y, z, r in ((0, .16, 0, .24), (-.20, .10, .06, .17), (.19, .11, .03, .18), (.05, .30, -.04, .15)):
        B.ball(V(x, y, z), r, 'stone', k)
    B.ball(V(-.02, .39, -.02), .10, 'moss', k)
    B.ball(V(.16, .24, .02), .09, 'moss', k)


def tuft(a, move, t, B):
    for i in range(9):
        u = (i - 4) / 4
        B.tube(V(u * .10, 0, .04 * np.cos(i * 2.1)), V(u * .34, .55 - .25 * abs(u) + .08 * np.sin(i * 3.3), .05), .030, .012, 'grass')


def fire(a, move, t, B):
    for i in range(5):
        u = 2 * np.pi * i / 5
        B.tube(V(np.cos(u) * .30, .02, np.sin(u) * .24), V(-np.cos(u) * .10, .13, -np.sin(u) * .08), .040, .034, 'bark')
    if move == 'out':
        B.ball(V(0, .07, 0), .10, 'ash')
        return
    for i, (x, z, h, r) in enumerate(((-.11, -.05, .34, .11), (.13, -.03, .30, .11), (0, 0, .56, .15), (-.05, .08, .24, .11), (.07, .09, .20, .10))):      # tongues: round below, thin and swaying above
        k, b = B.new(), a + i * 2.1
        high = h * (1 + .22 * np.sin(b * (2 if i % 2 else 1)))
        for j in range(12):
            y = j / 11
            B.ball(V(x * (1 - .5 * y) + .075 * np.sin(b - y * 3.0) * y, .08 + high * y, z), max(r * (1 - y) ** .75 * (.72 + .9 * y * (1 - y)), .010), 'fire' if y > .10 or i > 2 else 'ember', k)
    y = (a / (2 * np.pi)) % 1       # one spark on its way up
    B.ball(V(.10 * np.sin(a * 2), .45 + .40 * y, .02), .016, 'ember')


HERO_BODY = dict()
HUSK_BODY = dict(head=.142, neck=.070, shoulder=.108, chest=.19, hip=.335, hip_w=.055, upper=.115, fore=.12, grip=-.24, hair=False)
# draw: how it looks | body + moves: a jointed figure; without them draw(angle, move, t, B) makes a boneless thing
# use: move -> how many pictures | loop: moves that go round | blows: moves with the parts wind, hit, rest | few: views enough for a move
FIGURES = {
    'hero': dict(draw=traveller, body=HERO_BODY, moves=moves.HERO, ppu=44, loop=('idle', 'run'), blows=('blow1', 'blow2', 'blow3', 'heavy'), few=dict(die=('se', 'e'), drink=('se', 'e')),
                 use=dict(idle=10, run=12, blow1=14, blow2=14, blow3=16, heavy=18, dodge=9, hurt=6, parry=6, drink=10, die=14)),
    'husk': dict(draw=husk, body=HUSK_BODY, moves=moves.SOLDIER, ppu=50, loop=('idle', 'walk', 'broken'), blows=('chop', 'sweep'), few=dict(broken=('se', 'e'), die=('se', 'e')),
                 use=dict(idle=8, walk=12, chop=18, sweep=18, hurt=6, broken=8, die=14)),
    'slime': dict(draw=slime, ppu=44, tall=.6, loop=('idle', 'walk', 'broken'), blows=('bump',), few=dict(die=('se',), broken=('se',)), use=dict(idle=8, walk=10, bump=14, hurt=5, broken=6, die=8)),
    'pine': dict(draw=pine, ppu=150, size=(170, 200), foot=(85, 170), views=('s',), loop=('idle',), use=dict(idle=1)),
    'rock': dict(draw=rock, ppu=52, tall=.5, views=('s',), loop=('idle',), use=dict(idle=1)),
    'tuft': dict(draw=tuft, ppu=22, tall=.5, views=('s',), loop=('idle',), use=dict(idle=1)),
    'fire': dict(draw=fire, ppu=46, tall=.7, views=('s',), loop=('idle', 'out'), use=dict(idle=10, out=1)),
}


def job(a):
    name, move, view = a
    F = FIGURES[name]
    size, foot, n, pics = F.get('size', (132, 104)), F.get('foot', (66, 84)), F['use'][move], []
    take = lambda B: pics.append(shoot(B, VIEWS[view] if F.get('views') != ('s',) else 0., F['ppu'], size, foot))
    if 'moves' in F:
        D, poses = Doll(F['body']), F['moves'][move](n)
        loop = move in F['loop']
        for f, c in zip(poses, D.swing(poses, loop, .05 * (8 if loop else 10) / n)):
            B = Body()
            F['draw'](D, f, c, B)
            take(B)
    else:
        for i in range(n):
            B = Body()
            F['draw'](2 * np.pi * i / n, move, i / max(n - 1, 1), B)
            take(B)
    return move, view, pics


def jobs(name, only=()):
    F = FIGURES[name]
    see = os.environ.get('VIEW', '')
    return [(name, m, v) for m in F['use'] if not only or m in only for v in F.get('few', {}).get(m, F.get('views', tuple(VIEWS))) if not see or v in see.split(',')]


def look(name, made, zoom=3):
    al = np.any([i[..., 3] > 0 for *_, o in made for i in o], 0)
    y, x = np.nonzero(al)
    b = x.min(), y.min(), x.max() + 1, y.max() + 1
    w, h = b[2] - b[0], b[3] - b[1]
    s = Image.new('RGBA', (int(max(len(o) for *_, o in made) * w), int(len(made) * h)), (58, 62, 82, 255))
    for r, (_, _, o) in enumerate(made):
        for c, i in enumerate(o):
            s.alpha_composite(Image.fromarray(i[b[1]:b[3], b[0]:b[2]].copy()), (int(c * w), int(r * h)))
    os.makedirs(f'{ROOT}/out', exist_ok=True)
    s.resize((s.width * zoom, s.height * zoom), Image.NEAREST).convert('RGB').save(f'{ROOT}/out/look_{name}.png')
    print(f'out/look_{name}.png', [f'{m} {v}' for m, v, _ in made])


if __name__ == '__main__':
    what, names = sys.argv[1], sys.argv[2:]
    with ProcessPoolExecutor(int(os.environ.get('N', max(2, (os.cpu_count() or 4) - 2)))) as pool:
        if what == 'look':
            look(names[0], list(pool.map(job, jobs(names[0], names[1:]))))
        else:
            for name in (list(FIGURES) if names == ['all'] else names):
                F = FIGURES[name]
                pack(name, list(pool.map(job, jobs(name))), {**F, 'foot': F.get('foot', (66, 84))}, f'{ROOT}/assets/ch')
