"""Drawn pictures (from any image model) -> clean pixel sprites on the scale of the game.

  python tools/art/cutout.py prop IN.png NAME --metres 1.4 [--colours 20]     -> assets/ch/NAME.png + .json: w.prop("NAME", at) stands it in the world
  python tools/art/cutout.py icon IN.png NAME [--size 64]                     -> assets/ui/NAME.png, painted look kept, ground gone
  python tools/art/cutout.py wide IN.png NAME [--size 1024x576]               -> assets/ui/NAME.jpg, a whole picture (story, sky), only cropped and made smaller
  python tools/art/cutout.py test                                             -> checks itself with a drawn figure

The ground of the drawing is found by itself: flat magenta (#FF00FF, for most things) or white (for plants, or magenta shines through the leaves).
--metres = the real height of the thing: a door 2.1, a barrel 1.0. Judge the result in the game beside the hero, never alone on a white page."""
import argparse
import json
import os
import sys

import numpy as np
from PIL import Image
from scipy import ndimage as nd

PX = 52 / 1.7       # sprite pixels per metre: the same number as PX in src/figure.gd
LINE = (22, 16, 26)


def cut(img, holes=True):
    a = np.asarray(img.convert('RGB')).astype(int)
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    rim = np.concatenate([a[0], a[-1], a[:, 0], a[:, -1]])
    magenta = np.median(np.minimum(rim[:, 0], rim[:, 2]) - rim[:, 1]) > 45
    if magenta:     # magenta of any darkness, so a shadow drawn on the ground goes too
        m = (np.minimum(r, b) - g > 45) & (np.abs(r - b) < 150) & (r > 80) & (r > b - 30)
    elif np.median(rim) > 236:
        m = a.min(2) > 236
    else:
        sys.exit(f'the ground is neither magenta nor white (rim colour about {np.median(rim, 0).astype(int)}): draw it again, or use rembg')
    lab, _ = nd.label(m)
    edge = np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))
    size = np.bincount(lab.ravel())
    out = np.isin(lab, [e for e in edge if e]) | (m & (size[lab] > (60 if magenta else 6)) & holes)
    al = ~nd.binary_dilation(out, iterations=2)         # two pixels in: the mixed edge goes with the ground
    lab, _ = nd.label(al)
    s = np.bincount(lab.ravel())
    s[0] = 0
    al = s[lab] > s.max() * .004                        # crumbs
    if magenta:     # the ground shines on the thing: what is pinker than it can be loses that part; blue-violet things keep their colour
        pink = np.clip(np.minimum(r, b) - g - 8, 0, None) * (r > b - 30)
        a = np.dstack([r - pink, g, b - pink])
    a = np.dstack([a, al * 255]).astype('uint8')
    y, x = np.nonzero(al)
    return a[y.min():y.max() + 1, x.min():x.max() + 1]


def palette(im, n):
    px = im[im[..., 3] > 0][:, :3]
    px = px[np.random.default_rng(1).choice(len(px), min(len(px), 90000), False)]
    q = Image.fromarray(px.reshape(-1, 1, 3)).quantize(n, method=Image.Quantize.MEDIANCUT, kmeans=3)
    p = np.array(q.getpalette()[:n * 3]).reshape(-1, 3).astype(float)
    dark = np.clip((70 - p.mean(1, keepdims=True)) / 70, 0, 1)      # readable at night: near-black gets a little blue, only the outline stays black
    return np.clip(p + dark * np.array([[14, 16, 34]]), 0, 255)


def small(im, high, pal, pad=2):
    """Every sprite pixel takes the palette colour that covers most of its cell: no mush as from ordinary resizing."""
    k = high / im.shape[0]
    W, H, S = max(1, round(im.shape[1] * k)), max(1, round(im.shape[0] * k)), 6
    big = np.asarray(Image.fromarray(im).resize((W * S, H * S), Image.BOX if k * S < 1 else Image.NEAREST)).astype(float)
    idx = ((big[..., None, :3] - pal[None, None]) ** 2 * [.9, 1.5, .8]).sum(-1).argmin(-1)
    on = big[..., 3] > 127
    c = np.stack([((idx == i) & on).reshape(H, S, W, S).sum((1, 3)) for i in range(len(pal))], -1).astype(float)
    c[..., pal.sum(1) < 120] *= .72                     # the drawn line would eat the small shapes
    al = on.reshape(H, S, W, S).sum((1, 3)) / S / S > .45
    out = np.zeros((H + pad * 2, W + pad * 2, 4), 'uint8')
    out[pad:-pad, pad:-pad, :3] = pal[c.argmax(-1)]
    out[pad:-pad, pad:-pad, 3] = al * 255
    a = out[..., 3] > 0
    out[nd.binary_dilation(a) & ~a] = (*LINE, 255)
    return out


def prop(img, name, metres, colours=20):
    a = cut(img)
    p = small(a, round(metres * PX), palette(a, colours))
    y, x = np.nonzero(p[..., 3])
    feet = x[y > y.max() - 4]
    os.makedirs('assets/ch', exist_ok=True)
    Image.fromarray(p).save(f'assets/ch/{name}.png', optimize=True)
    d = dict(cell=[p.shape[1], p.shape[0]], foot=[int(round((feet.min() + feet.max()) / 2)), int(y.max())], tall=round(metres * PX), cols=1, count=1, moves=dict(idle=dict(s=[0])))
    json.dump(d, open(f'assets/ch/{name}.json', 'w'))
    print(f'assets/ch/{name}.png  {p.shape[1]}x{p.shape[0]}, {metres} m high')
    return p


def icon(img, name, size=64):
    a = Image.fromarray(cut(img))
    a.thumbnail((size - 4, size - 4), Image.LANCZOS)
    o = Image.new('RGBA', (size, size))
    o.paste(a, ((size - a.width) // 2, (size - a.height) // 2))
    os.makedirs('assets/ui', exist_ok=True)
    o.save(f'assets/ui/{name}.png', optimize=True)
    print(f'assets/ui/{name}.png  {size}x{size}')
    return np.asarray(o)


def wide(img, name, size):
    w, h = map(int, size.split('x'))
    k = max(w / img.width, h / img.height)
    i = img.convert('RGB').resize((round(img.width * k), round(img.height * k)), Image.LANCZOS)
    x, y = (i.width - w) // 2, (i.height - h) // 2
    os.makedirs('assets/ui', exist_ok=True)
    i.crop((x, y, x + w, y + h)).save(f'assets/ui/{name}.jpg', quality=92)
    print(f'assets/ui/{name}.jpg  {size}')


def selftest():
    from PIL import ImageDraw
    bad = 0
    for ground in ((255, 0, 255), (255, 255, 255)):
        i = Image.new('RGB', (512, 512), ground)
        d = ImageDraw.Draw(i)
        d.ellipse((120, 420, 400, 470), fill=tuple(int(c * .55) for c in ground) if ground[1] == 0 else ground)      # its shadow
        d.rounded_rectangle((160, 120, 360, 450), 30, fill=(120, 80, 50), outline=(30, 20, 20), width=8)
        d.rectangle((180, 390, 340, 435), fill=(104, 58, 88) if ground[1] == 0 else (120, 80, 50))      # the ground shines on it from below
        d.rectangle((220, 200, 300, 280), fill=ground)      # a hole
        a = cut(i)
        p = small(a, 40, palette(a, 8))
        al = p[..., 3] > 0
        for what, yes in (('height', abs(al.any(1).sum() - 42) <= 1), ('the hole is open', not al[al.shape[0] // 4 + 3, al.shape[1] // 2]),
                          ('nothing of the ground', not ((np.minimum(p[..., 0], p[..., 2]).astype(int) - p[..., 1] > 60) & al).any()), ('no pink shine', not ((np.minimum(p[..., 0], p[..., 2]).astype(int) - p[..., 1] > 20) & al).any()), ('few colours', len(np.unique(p[al][:, :3], axis=0)) <= 9)):
            bad += not yes
            print('ok  ' if yes else 'FAIL', 'magenta' if ground[1] == 0 else 'white', what)
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    q = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    q.add_argument('kind', choices=['prop', 'icon', 'wide', 'test'])
    q.add_argument('file', nargs='?')
    q.add_argument('name', nargs='?')
    q.add_argument('--metres', type=float, default=1.0)
    q.add_argument('--colours', type=int, default=20)
    q.add_argument('--size')
    o = q.parse_args()
    if o.kind == 'test':
        selftest()
    if not o.file or not o.name:
        q.error('IN.png and NAME are needed')
    im = Image.open(o.file)
    if o.kind == 'prop':
        prop(im, o.name, o.metres, o.colours)
    elif o.kind == 'icon':
        icon(im, o.name, int(o.size or 64))
    else:
        wide(im, o.name, o.size or '1024x576')
