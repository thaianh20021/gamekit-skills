"""A drawn or photographed surface -> a tile without seams, and its normal map.
  python tools/art/texture.py IN.png NAME [--normal 5] [--grey 0..1] [--bright 1.0] [--size 1024]     -> assets/tex/NAME.png, NAME_n.png, out/tile_NAME.jpg (3 x 3 tiles: look at it)
A tile called ground_LAND lies on the ground of that land by itself (src/world.gd). Image models never give a tile that really closes, whatever the prompt says."""
import argparse
import os

import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter as gf


def close(a, ov):
    """The right edge laid over the left one along the line where both look most alike, then the same for top and bottom."""
    for _ in range(2):
        W = a.shape[1]
        left, right = a[:, :ov], a[:, W - ov:]
        e = ((gf(left, (2, 2, 0)) - gf(right, (2, 2, 0))) ** 2).sum(2)
        H, c = e.shape[0], e.copy()
        for y in range(1, H):
            p = np.pad(c[y - 1], 1, constant_values=1e18)
            c[y] += np.minimum(np.minimum(p[:-2], p[1:-1]), p[2:])
        x = int(np.argmin(c[-1][8:-8])) + 8
        m = np.zeros((H, ov))
        for y in range(H - 1, -1, -1):
            m[y, x:] = 1.0
            if y:
                lo = max(x - 1, 4)
                x = lo + int(np.argmin(c[y - 1][lo:min(x + 2, ov - 4)]))
        m = gf(m, (1.2, 3.0))[..., None]
        a = np.concatenate([right * (1 - m) + left * m, a[:, ov:W - ov]], 1).transpose(1, 0, 2)
    return a


def seam(a):
    """How much the border jumps, measured against the ordinary step from one pixel to the next: about 1 = nothing to see."""
    g = a.mean(2)
    return max(np.abs(g[:, 0] - g[:, -1]).mean() / np.abs(np.diff(g, axis=1)).mean(), np.abs(g[0] - g[-1]).mean() / np.abs(np.diff(g, axis=0)).mean())


def make(src, name, normal=5.0, grey=0.0, bright=1.0, size=1024):
    a = np.asarray(Image.open(src).convert('RGB')).astype(float) / 255
    before = seam(a)
    a = close(a, max(32, round(a.shape[1] * .15)))
    lum = a.mean(2, keepdims=True)
    k = a.shape[1] / 11
    a = a * (.25 + .75 * lum.mean() / gf(lum, (k, k, 0), mode='wrap'))      # no light or dark patch that shows every time the tile comes again
    h0, w0, e = a.shape[0], a.shape[1], 16      # made to size with a piece of the neighbour tile all round, or the new border would show
    b = Image.fromarray((np.clip(np.pad(a, ((e, e), (e, e), (0, 0)), mode='wrap'), 0, 1) * 255).astype('uint8'))
    a = np.asarray(b.resize((size, size), Image.LANCZOS, box=(e, e, e + w0, e + h0))).astype(float) / 255
    g = a.mean(2)
    h = sum(q * (gf(g, s, mode='wrap') - gf(g, s * 6, mode='wrap')) for s, q in ((.8, .5), (2.2, 1.0), (6.0, 1.6))) * normal
    dx, dy = np.roll(h, -1, 1) - np.roll(h, 1, 1), np.roll(h, -1, 0) - np.roll(h, 1, 0)
    n = np.sqrt(dx * dx + dy * dy + 1)
    a = np.clip((a.mean(2, keepdims=True) * grey + a * (1 - grey)) * bright, 0, 1)
    os.makedirs('assets/tex', exist_ok=True)
    os.makedirs('out', exist_ok=True)
    i = Image.fromarray((a * 255).astype('uint8'))
    i.save(f'assets/tex/{name}.png')
    Image.fromarray(((np.dstack([-dx / n, dy / n, 1 / n]) + 1) * 127.5).astype('uint8')).save(f'assets/tex/{name}_n.png')
    s = i.resize((320, 320), Image.LANCZOS)
    t = Image.new('RGB', (960, 960))
    for q in range(9):
        t.paste(s, (q % 3 * 320, q // 3 * 320))
    t.save(f'out/tile_{name}.jpg', quality=90)
    after = seam(a)
    print(f'{"ok  " if after < 1.6 else "FAIL"} assets/tex/{name}.png  border before {before:.1f}, now {after:.1f} (1 = no seam)   look at out/tile_{name}.jpg' + ('' if after < 1.6 else '\n     planks and paving close only when the picture holds whole rows: crop it to a whole number of them first'))
    return after < 1.6


if __name__ == '__main__':
    q = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    q.add_argument('file')
    q.add_argument('name')
    q.add_argument('--normal', type=float, default=5.0)
    q.add_argument('--grey', type=float, default=0.0)
    q.add_argument('--bright', type=float, default=1.0)
    q.add_argument('--size', type=int, default=1024)
    o = q.parse_args()
    raise SystemExit(0 if make(o.file, o.name, o.normal, o.grey, o.bright, o.size) else 1)
