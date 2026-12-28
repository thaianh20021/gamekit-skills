"""doll.py: a jointed 3D mannequin. It knows bones, poses, moves and swinging hair; it draws nothing (shoot.py does).

Units: the figure is 1.0 high. Its own space: +z forward, +y up, its RIGHT hand is at -x.
A move is a function of n (how many pictures you want) -> a list of n poses, so the same move can be made with 8 or 20 pictures.
Hair and cape are chains that swing by themselves; they are run through all pictures, so they flow from one to the next."""
import numpy as np


def V(*a):
    return np.array(a, float)


def rot(yaw=0., pitch=0., roll=0.):
    """pitch > 0 bends forward, yaw > 0 turns to its own left (+x)."""
    cy, sy, cp, sp, cr, sr = np.cos(yaw), np.sin(yaw), np.cos(pitch), np.sin(pitch), np.cos(roll), np.sin(roll)
    return (np.array([[cy, 0, sy], [0, 1, 0], [-sy, 0, cy]]) @ np.array([[1, 0, 0], [0, cp, -sp], [0, sp, cp]])
            @ np.array([[cr, -sr, 0], [sr, cr, 0], [0, 0, 1]]))


def unit(v):
    return v / max(np.linalg.norm(v), 1e-6)


def ik(a, b, l1, l2, pole):
    """The middle joint between a and b (elbow, knee), bent towards `pole`. Returns it and the reached end."""
    d = b - a
    n = max(np.linalg.norm(d), 1e-6)
    u = d / n
    m = min(n, (l1 + l2) * .999)
    x = (l1 * l1 - l2 * l2 + m * m) / (2 * m)
    h = np.sqrt(max(l1 * l1 - x * x, 0))
    return a + u * x + unit(pole - u * np.dot(pole, u)) * h, a + u * m


# Proportions. A big head and a small body read well at 40 to 50 pixels; keep the limbs thin.
BODY = dict(hip=.325, chest=.185, neck=.082, head=.182, shoulder=.074, hip_w=.040, upper=.105, fore=.115, thigh=.165, shin=.165,
            grip=None,      # distance along the shaft at which the left hand also holds a two-handed weapon
            hair=True, cape=True, tails=())

# Every number a pose can change. hands and feet are offsets: hands from the chest, feet from the ground under the hip.
REST = dict(hip=V(0, 0, 0), lean=0., twist=0., hip_yaw=0., side=0., head=V(0, 0),
            rh=V(-.13, -.19, .06), lh=V(.13, -.19, .03), rf=V(-.06, 0, -.03), lf=V(.07, 0, .04),
            blade=V(-.35, -.75, .55), blade2=V(.35, -.75, .55), shield=V(.35, 0, .94), pull=0., grip2=1.,
            wind=V(0, 0, 0), spin=0., show=1.)


def _tidy(poses):
    for f in poses:
        f['blade'] = unit(f['blade'])
        f['show'] = float(f['show'] > .5)
    return poses


def move(keys, n, loop=False):
    """keys: [(position 0..1, {changed numbers})]; every key starts from the one before it.
    One smooth curve runs through all keys (no stop at each key), so the joints flow."""
    from scipy.interpolate import PchipInterpolator
    full, now = [], dict(REST)
    for p, k in keys:
        now = {**now, **k}
        full.append((p, now))
    if loop:
        full.append((1., full[0][1]))
    x = np.array([p for p, _ in full])
    at = np.array([i / (n if loop else max(n - 1, 1)) for i in range(n)]).clip(x[0], x[-1])
    out = [{} for _ in range(n)]
    for k in REST:
        v = PchipInterpolator(x, np.array([np.atleast_1d(f[k]) for _, f in full], float))(at)
        for i in range(n):
            out[i][k] = v[i] if np.ndim(REST[k]) else float(v[i][0])
    return _tidy(out)


def keyed(keys, loop=False):
    """A move from key poses, e.g. a blow: coil, whip across, settle."""
    return lambda n: move(keys, n, loop)


def cycle(f):
    """A looping move from a function of the angle 0..2 pi, e.g. a gait."""
    return lambda n: _tidy([{**REST, **f(2 * np.pi * i / n)} for i in range(n)])


class Doll:
    def __init__(self, body=None):
        self.b = {**BODY, **(body or {})}

    def joints(self, f):
        b = self.b
        turn = rot(f['spin'] * 2 * np.pi)
        R = turn @ rot(f['hip_yaw'])                                   # hips
        Rc = turn @ rot(f['twist'], f['lean'], f['side'])              # chest
        hip = V(0, b['hip'], 0) + f['hip']
        ch = hip + Rc @ V(0, b['chest'], 0)
        J = dict(hip=hip, chest=ch, neck=ch + Rc @ V(0, .03, 0), R=R, Rc=Rc)
        J['Rh'] = Rc @ rot(f['head'][0] - f['twist'] * .75, f['head'][1] - f['lean'] * .7)      # the head keeps looking ahead
        J['head'] = J['neck'] + Rc @ V(0, b['neck'], 0) + J['Rh'] @ V(0, b['head'] * .62, .012)
        J['blade'], J['blade2'], J['shield'] = turn @ f['blade'], turn @ unit(f['blade2']), Rc @ f['shield']
        for q, x in (('r', -1), ('l', 1)):
            sh = ch + Rc @ V(x * b['shoulder'], -.005, 0)
            to = ch + Rc @ f[q + 'h']
            if q == 'l' and b['grip'] is not None:
                to = to + (J['r_hand'] + J['blade'] * b['grip'] - to) * np.clip(f['grip2'], 0, 1)
            J[q + '_shoulder'] = sh
            J[q + '_elbow'], J[q + '_hand'] = ik(sh, to, b['upper'], b['fore'], Rc @ V(x * .8, -.5, -.6))
            top = hip + R @ V(x * b['hip_w'], -.01, 0)
            J[q + '_hip'] = top
            J[q + '_knee'], J[q + '_foot'] = ik(top, R @ f[q + 'f'] + V(0, .03, 0), b['thigh'], b['shin'], R @ V(x * .25, .1, 1))
        return J

    # --- hair, cape, tails: chains pulled along by the body ---
    def roots(self, J):
        H, Rh, Rc, c, r = J['head'], J['Rh'], J['Rc'], J['chest'], self.b['head']
        hair, cape = [], []
        if self.b['hair']:      # nine locks at the back, two thin ones before the ears: (root, direction, length)
            for a, long in ((-1.6, .36), (-1.2, .44), (-.8, .50), (-.4, .54), (0, .56), (.4, .54), (.8, .50), (1.2, .44), (1.6, .36)):
                hair.append((H + Rh @ V(np.sin(a) * r * .86, r * (.30 - abs(a) * .16), -np.cos(a) * r * .74),
                             Rh @ V(np.sin(a) * .22, -.8, -.42 * np.cos(a) - .08), long * self.b.get('hair_long', 1.)))
            hair += [(H + Rh @ V(x * r * .93, r * .06, r * .42), Rh @ V(x * .10, -1, .05), .25) for x in (-1, 1)]
        hair += [g(J) for g in self.b['tails']]
        if self.b['cape']:
            cape = [(c + Rc @ V(x, .01, -.05), Rc @ V(x * .8, -1, -.35), .34) for x in (-.09, -.03, .03, .09)]
        return hair, cape

    def swing(self, poses, loop=False, dt=.05):
        """Runs the chains through all pictures (a loop first runs a few rounds to settle). Returns (hair, cape) per picture."""
        N, P, old, out = 7, None, None, {}
        for i in list(range(len(poses))) * (5 if loop else 1):
            J = self.joints(poses[i])
            h, c = self.roots(J)
            al = h + c
            if not al:
                out[i] = ([], [])
                continue
            root, d0 = np.array([a[0] for a in al]), np.array([unit(a[1]) for a in al])
            seg = np.array([a[2] / N for a in al])
            if P is None:
                P = root[:, None] + d0[:, None] * seg[:, None, None] * np.arange(N + 1)[None, :, None]
                old = P.copy()
            for _ in range(4):
                v, old = (P - old) * .80, P.copy()
                g = V(0, -3.2, 0) + poses[i]['wind'] * (1 + .25 * np.sin(i * 1.9 + np.arange(N + 1)[None, :, None] * .9))
                P = P + v + g * (dt / 4) ** 2 * 6
                P[:, 0] = root
                P[:, 1] += (root + d0 * seg[:, None] - P[:, 1]) * .5
                for _ in range(5):
                    for k in range(1, N + 1):
                        e = P[:, k] - P[:, k - 1]
                        P[:, k] = P[:, k - 1] + e / np.maximum(np.linalg.norm(e, axis=1, keepdims=True), 1e-6) * seg[:, None]
                        for ctr, rad in ((J['head'], self.b['head'] * .9), (J['chest'], .085), (J['hip'], .08)):      # not through the body
                            q = P[:, k] - ctr
                            far = np.linalg.norm(q, axis=1, keepdims=True)
                            P[:, k] = np.where(far < rad, ctr + q / np.maximum(far, 1e-6) * rad, P[:, k])
                        P[:, k, 1] = np.maximum(P[:, k, 1], .02)
            out[i] = (P[:len(h)].copy(), P[len(h):].copy())
        return [out[i] for i in range(len(poses))]
