"""Adds up the lines of tests/bot.gd: python tools/bots_sum.py out/bots.txt [out/bots_before.txt]
With a second file: before -> now. The band says how sure a share of wins is; two results whose bands overlap are the same result."""
import re
import sys
from collections import defaultdict


def read(p):
    d = defaultdict(list)
    for l in open(p, encoding='utf8', errors='ignore'):
        m = re.match(r'BOT (\w+) (\d+) (\w+) (\d+) (\d) ([\d.]+) (\d+)', l)
        if m:
            d[m[1], int(m[2]), m[3]].append((int(m[5]), float(m[6]), int(m[7])))
    return d


def band(k, n, z=1.64):      # Wilson, 90 %
    p, q = k / n, z * z / n
    mid, half = (p + q / 2) / (1 + q), z * (p * (1 - p) / n + q / (4 * n)) ** .5 / (1 + q)
    return f'{max(0, mid - half) * 100:.0f}..{min(1, mid + half) * 100:.0f} %'


now, old = read(sys.argv[1]), read(sys.argv[2]) if len(sys.argv) > 2 else {}
for k in sorted(now):
    l = now[k]
    w = sum(x[0] for x in l)
    left = [x[2] for x in l if x[0]]
    was = f'   before {sum(x[0] for x in old[k])}/{len(old[k])}' if k in old else ''
    print(f'{k[0]:10} x{k[1]} {k[2]:5} won {w}/{len(l)} ({band(w, len(l))})  {sum(x[1] for x in l) / len(l):5.1f} s  health left {sum(left) / len(left) if left else 0:3.0f}{was}')
if not now:
    print('no fights: look at out/log or run bash run.sh t bot by hand')
    sys.exit(1)
