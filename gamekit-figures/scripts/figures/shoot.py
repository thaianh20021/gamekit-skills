"""shoot.py: balls -> pixel sprite, and sprites -> one sheet with a json the game reads.

A body is thousands of balls along bones. They are drawn into a depth picture at 5x5 samples a pixel, every sample gets one of the four
tones of its material, and the pixel takes the winner. No drawing model is involved, so every picture shows the same person."""
import colorsys
import json
import os
import numpy as np
from PIL import Image
from doll import V, rot

SAMPLES = 5
# Five drawn views; the game mirrors them for the other three. They are drawn looking to the RIGHT of the screen.
VIEWS = {'s': .22, 'se': .80, 'e': 1.42, 'ne': 2.30, 'n': np.pi - .22}
LIGHT = V(-.42, .74, .52)
LIGHT /= np.linalg.norm(LIGHT)
MATERIALS, NAMES, WEIGHTS, TWO_TONE, SOFT, THIN = {}, [], [], set(), set(), set()


def tones(rgb):
    """Four tones out of one colour: line, shade, base, light. Shades lean to blue and get stronger, lights lean to yellow."""
    h, l, s = colorsys.rgb_to_hls(*[c / 255 for c in rgb])

    def bend(target, k):      # turn the hue a little towards target, the short way round
        d = (target - h + .5) % 1 - .5
        return (h + d * k) % 1
    out = [(bend(.68, .22), l * .34, min(1, s * 1.10)), (bend(.68, .12), l * .64, min(1, s * 1.05)), (h, l, s), (bend(.13, .15), l + (1 - l) * .38, s)]
    return np.array([[c * 255 for c in colorsys.hls_to_rgb(*t)] for t in out])


def material(name, rgb, weight=1., thin=False, soft=False, hair=False):
    """weight > 1: this stuff wins the pixel more easily (blades, eyes of fire). thin: keeps its pixels where it covers little (poles).
    soft: skin, never in deep shade. hair: a wavy band of light. rgb may be four tones made by hand."""
    MATERIALS[name] = np.array(rgb, float) if np.ndim(rgb) == 2 else tones(rgb)
    if name not in NAMES:
        NAMES.append(name)
        WEIGHTS.append(1.)
    WEIGHTS[NAMES.index(name)] = weight
    for on, group in ((thin, THIN), (soft, SOFT), (hair, TWO_TONE)):
        if on:
            group.add(name)


class Body:
    """Collects balls: place, size, material and part number (parts that pass in front of each other get a darker edge)."""
    def __init__(self):
        self.p, self.r, self.m, self.k, self.eyes, self.part = [], [], [], [], [], 0

    def new(self):
        self.part += 1
        return self.part

    def tube(self, a, b, ra, rb, mat, part=None, step=.012):
        a, b = np.asarray(a, float), np.asarray(b, float)
        n = max(1, int(np.linalg.norm(b - a) / step) + 1)
        t = np.linspace(0, 1, n)[:, None]
        k = self.new() if part is None else part
        self.p.append(a + (b - a) * t)
        self.r.append(ra + (rb - ra) * t[:, 0])
        self.m.append(np.full(n, NAMES.index(mat)))
        self.k.append(np.full(n, k))
        return k

    def ball(self, a, r, mat, part=None):
        return self.tube(a, a, r, r, mat, part)

    def chain(self, pts, wide, mat, part=None, tip=None, tip_from=.7):
        k = self.new() if part is None else part
        n = len(pts) - 1
        for i in range(n):
            self.tube(pts[i], pts[i + 1], wide(i / n), wide((i + 1) / n), tip if tip and i / n >= tip_from else mat, k)
        return k

    def eye(self, at, normal, pixels, colours):
        """Eyes are stamped pixel by pixel, so they stay sharp. pixels = rows of colour numbers, 0 = nothing."""
        self.eyes.append(dict(at=np.asarray(at, float), n=np.asarray(normal, float), px=pixels, col=colours))


def shoot(B, yaw, ppu, size, foot, pitch=.26):
    """One picture (RGBA). ppu = sprite pixels per figure height, foot = the pixel under the figure."""
    W, H = size
    S = SAMPLES
    ramp = np.stack([MATERIALS[n] for n in NAMES])
    weight = np.array(WEIGHTS)
    M = rot(0, pitch) @ rot(yaw)
    P, R, K, N, u = np.concatenate(B.p) @ M.T, np.concatenate(B.r), np.concatenate(B.m), np.concatenate(B.k), ppu * S
    zb = np.full((H * S, W * S), -9e9)
    nx, ny, mat, part = np.zeros_like(zb), np.zeros_like(zb), np.full(zb.shape, -1), np.zeros(zb.shape, int)
    cx, cy, rr = foot[0] * S + P[:, 0] * u, foot[1] * S - P[:, 1] * u, np.maximum(R * u, 1.)
    for i in np.argsort(-P[:, 2]):
        x0, x1 = int(max(cx[i] - rr[i], 0)), int(min(cx[i] + rr[i] + 2, W * S))
        y0, y1 = int(max(cy[i] - rr[i], 0)), int(min(cy[i] + rr[i] + 2, H * S))
        if x0 >= x1 or y0 >= y1:
            continue
        dx, dy = (np.arange(x0, x1) - cx[i]) / rr[i], (np.arange(y0, y1) - cy[i])[:, None] / rr[i]
        dd = dx * dx + dy * dy
        z = P[i, 2] + R[i] * np.sqrt(np.clip(1 - dd, 0, 1))
        w = (slice(y0, y1), slice(x0, x1))
        on = (dd < 1) & (z > zb[w])
        zb[w][on], mat[w][on], part[w][on] = z[on], K[i], N[i]
        nx[w][on], ny[w][on] = np.broadcast_to(dx, dd.shape)[on], np.broadcast_to(-dy, dd.shape)[on]
    # light -> one of four tones per sample
    nz = np.sqrt(np.clip(1 - nx * nx - ny * ny, 0, 1))
    l = nx * LIGHT[0] + ny * LIGHT[1] + nz * LIGHT[2]
    is_ = lambda group: np.isin(mat, [NAMES.index(n) for n in group])
    l = np.where(is_(SOFT), l * .5 + .46, l)
    tone = np.where(l < .28, 1, np.where(l < .86, 2, 3))
    wave = .035 * np.sin(nx * 22 + part * 1.7)
    tone = np.where(is_(TWO_TONE), np.where(l < .34, 1, np.where((l > .80 + wave) & (l < .93 + wave), 3, 2)), tone)
    code = np.where(mat >= 0, mat * 4 + tone, -1)
    # samples -> pixels: the material and tone with the most weight wins
    cell = lambda a: a.reshape(H, S, W, S).transpose(0, 2, 1, 3).reshape(H, W, S * S)
    C, Q, Z = cell(code), cell(part), cell(zb)
    cover = (C >= 0).mean(-1)
    best, most = np.zeros((H, W), int), np.full((H, W), -1.)
    for c in np.unique(code):
        if c >= 0:
            v = (C == c).sum(-1) * weight[c // 4]
            g = v > most
            best[g], most[g] = c, v[g]
    thin = np.isin(best // 4, [NAMES.index(n) for n in THIN])
    a = (cover > .42) | (thin & (cover > .26))
    top, own = Z.max(-1), np.take_along_axis(Q, Z.argmax(-1)[..., None], -1)[..., 0]
    m, t = best // 4, best % 4
    around = ((0, 1), (0, -1), (1, 0), (-1, 0))
    for d in around:                       # darker where something nearer passes in front
        z2, o2, a2 = np.roll(top, d, (0, 1)), np.roll(own, d, (0, 1)), np.roll(a, d, (0, 1))
        t = np.where(a & a2 & (o2 != own) & (z2 > top + .035) & ~thin, np.minimum(t, 1) - (z2 > top + .09), t)
    out = np.zeros((H, W, 4), 'uint8')
    out[..., :3], out[..., 3] = ramp[m, t.clip(0, 3)], a * 255
    for e in B.eyes:
        q, n = M @ e['at'], M @ e['n']
        if n[2] < .16:
            continue
        rows = e['px'] if n[2] > .55 else [r[-1:] if n[0] > 0 else r[:1] for r in e['px']]      # from the side only one column is left
        x, y = int(round(foot[0] + q[0] * ppu - .5)) - len(rows[0]) // 2, int(round(foot[1] - q[1] * ppu - .5)) - len(rows) // 2
        for j, r in enumerate(rows):
            for i, c in enumerate(r):
                if c and 0 <= y + j < H and 0 <= x + i < W and a[y + j, x + i] and top[y + j, x + i] < q[2] + .045:
                    out[y + j, x + i, :3] = e['col'][c]
    # a dark line round everything, tinted by what it surrounds
    grown, near, cnt = a.copy(), np.zeros((H, W, 3)), np.zeros((H, W))
    for d in around:
        b = np.roll(a, d, (0, 1))
        grown |= b
        near += np.roll(out[..., :3], d, (0, 1)) * b[..., None]
        cnt += b
    line = grown & ~a
    out[line, :3] = (near[line] / cnt[line][:, None] * .16 + np.array([13, 9, 19])).astype('uint8')
    out[line, 3] = 255
    return out


def pack(name, made, spec, folder):
    """made = [(move, view, [pictures])] -> folder/name.png + .json: {cell, foot, tall, cols, count, moves: {move: {view: [..] or {wind, hit, rest}}}}"""
    al = np.any([i[..., 3] > 0 for *_, o in made for i in o], 0)
    y, x = np.nonzero(al)
    x0, x1, y0, y1 = int(x.min()), int(x.max()) + 1, int(y.min()), int(y.max()) + 1
    w, h, n = x1 - x0, y1 - y0, sum(len(o) for *_, o in made)
    cols = max(1, min(n, 4000 // w))
    sheet = np.zeros((-(-n // cols) * h, cols * w, 4), 'uint8')
    moves, k = {}, 0
    for move, view, pics in made:
        ids = []
        for i in pics:
            r, c = divmod(k, cols)
            sheet[r * h:(r + 1) * h, c * w:(c + 1) * w] = i[y0:y1, x0:x1]
            ids.append(k)
            k += 1
        if move in spec.get('blows', ()):      # a blow has three parts; the game stretches each to the length the rules want
            a, b = spec.get('parts', (.30, .66))
            t = [i / max(len(ids) - 1, 1) for i in range(len(ids))]
            ids = dict(wind=[i for i, q in zip(ids, t) if q <= a], hit=[i for i, q in zip(ids, t) if a < q <= b], rest=[i for i, q in zip(ids, t) if q > b])
        moves.setdefault(move, {})[view] = ids
    os.makedirs(folder, exist_ok=True)
    Image.fromarray(sheet).save(f'{folder}/{name}.png', optimize=True)
    json.dump(dict(cell=[w, h], foot=[spec['foot'][0] - x0, spec['foot'][1] - y0], tall=round(spec['ppu'] * spec.get('tall', 1.)), cols=cols, count=n, moves=moves),
              open(f'{folder}/{name}.json', 'w'))
    print(f'{name}: {n} pictures, cell {w}x{h}, sheet {sheet.shape[1]}x{sheet.shape[0]}')
