"""moves.py: key poses. Add a move by adding an entry: keyed([(when 0..1, dict(what changes)), ...]) or cycle(function of the angle).
Numbers: see REST in doll.py. A blow reads well when the coil is long and still, the cut takes one or two pictures, and the body follows the blade."""
import numpy as np
from doll import V, keyed, cycle


def run(a):
    """The LIFTED foot swings forward, the one on the ground goes back. The other way round looks like a moonwalk."""
    s, c = np.sin(a), np.cos(a); foot = lambda p: V(0, max(0, np.sin(p + .5)) * .15, -np.cos(p) * .19)
    return dict(hip=V(0, -.02 + .025 * abs(np.sin(a + .4)), 0), lean=.30, twist=.28 * c, hip_yaw=-.18 * c, rf=V(-.04, 0, -.02) + foot(a), lf=V(.04, 0, -.02) + foot(a + np.pi), rh=V(-.15, -.12 - .02 * c, -.10 + .06 * c), lh=V(.13, -.10 + .03 * c, .06 - .13 * c), blade=V(-.55, -.22 + .08 * c, -.9), head=V(0, .10), wind=V(.9 * s, .4 + .8 * c * c, -4.0))
def idle(a): s = np.sin(a); return dict(hip=V(0, -.012 + .006 * s, 0), lean=.06 + .012 * s, twist=-.22, rf=V(-.075, 0, -.05), lf=V(.07, 0, .06), rh=V(-.15, -.17 + .008 * s, .05), lh=V(.13, -.17 + .006 * s, .02), blade=V(-.42, -.62, .66), head=V(0, .05 + .01 * s), wind=V(1.1 * np.sin(a) + .6, .15, -.5))
HERO = {      # blade in the right hand, light body
 'idle': cycle(idle), 'run': cycle(run),
 # right to left cut: coil to the right, whip across, sink into the step
 'blow1': keyed([(0, dict(twist=-.75, lean=.05, rh=V(-.20, .02, -.10), lh=V(.10, -.04, .16), blade=V(-.55, .55, -.75), rf=V(-.09, 0, -.12), lf=V(.07, 0, .08), hip=V(0, -.03, -.02), wind=V(0, 0, 0))),
     (.28, dict(twist=-1.0, rh=V(-.21, .05, -.13), blade=V(-.35, .60, -1), hip=V(0, -.045, -.03))),
     (.42, dict(twist=.05, lean=.22, rh=V(-.08, -.01, .24), blade=V(-.55, .05, 1), hip=V(0, -.05, .05), lf=V(.06, 0, .20), wind=V(-7, 1, -3))),
     (.58, dict(twist=.85, lean=.26, rh=V(.12, -.04, .20), lh=V(.15, -.12, -.10), blade=V(1, -.05, .35), hip=V(.01, -.06, .07), wind=V(-6, 0, -2))),
     (.78, dict(twist=.95, rh=V(.14, -.08, .15), blade=V(.95, -.25, -.15), wind=V(-1, 0, 0))),
     (1, dict(twist=.25, lean=.1, rh=V(-.06, -.15, .14), blade=V(.1, -.5, .8), hip=V(0, -.02, .03), lf=V(.07, 0, .09)))]),
 # left to right backhand, rising
 'blow2': keyed([(0, dict(twist=.85, lean=.2, rh=V(.13, -.08, .14), lh=V(.13, -.10, -.06), blade=V(.8, -.35, -.35), rf=V(-.07, 0, -.10), lf=V(.07, 0, .14), hip=V(0, -.045, .03))),
     (.26, dict(twist=1.05, rh=V(.14, -.10, .10), blade=V(.75, -.45, -.6), hip=V(0, -.055, .02))),
     (.42, dict(twist=.0, lean=.12, rh=V(-.05, .0, .25), blade=V(.35, .1, 1), rf=V(-.07, 0, .18), lf=V(.07, 0, -.06), hip=V(0, -.05, .07), wind=V(7, 1, -3))),
     (.58, dict(twist=-.85, lean=.05, rh=V(-.22, .07, .10), lh=V(.10, -.10, .15), blade=V(-1, .38, .25), hip=V(0, -.045, .08), wind=V(6, 2, -2))),
     (.78, dict(twist=-.95, rh=V(-.22, .09, .02), blade=V(-.95, .5, -.25), wind=V(1, 0, 0))),
     (1, dict(twist=-.3, lean=.05, rh=V(-.16, -.12, .06), blade=V(-.5, -.3, .7), hip=V(0, -.02, .02), rf=V(-.07, 0, .06), lf=V(.07, 0, -.04)))]),
 # overhead chop with a long step
 'blow3': keyed([(0, dict(twist=-.5, lean=-.05, rh=V(-.12, .12, -.02), lh=V(-.02, .10, .04), blade=V(-.2, 1, -.5), rf=V(-.07, 0, -.08), lf=V(.07, 0, .04), hip=V(0, -.02, -.02))),
     (.30, dict(twist=-.45, lean=-.20, rh=V(-.08, .19, -.06), lh=V(.0, .17, -.02), blade=V(-.1, .7, -1), lf=V(.07, .08, .10), hip=V(0, .02, -.03))),
     (.46, dict(twist=.0, lean=.25, rh=V(-.03, .08, .24), lh=V(.03, .05, .22), blade=V(0, .5, 1), lf=V(.07, 0, .26), rf=V(-.07, 0, -.16), hip=V(0, -.06, .08), wind=V(0, 5, -5))),
     (.60, dict(twist=.15, lean=.55, rh=V(-.02, -.14, .20), lh=V(.04, -.15, .17), blade=V(.05, -.62, 1), hip=V(0, -.10, .10), wind=V(0, 7, -3))),
     (.80, dict(lean=.58, rh=V(-.02, -.16, .18), blade=V(.05, -.72, 1), wind=V(0, 0, 0))),
     (1, dict(twist=-.1, lean=.15, rh=V(-.12, -.16, .10), lh=V(.12, -.16, .04), blade=V(-.3, -.6, .8), hip=V(0, -.03, .04), lf=V(.07, 0, .12), rf=V(-.07, 0, -.06)))]),
 # heavy: a deep coil with the blade far behind, then a full wide sweep
 'heavy': keyed([(0, dict(twist=-.6, lean=.1, rh=V(-.17, -.06, -.06), lh=V(.02, -.04, .15), blade=V(-.6, .0, -.8), rf=V(-.10, 0, -.12), lf=V(.08, 0, .08), hip=V(0, -.04, -.01))),
     (.34, dict(twist=-1.25, lean=.22, rh=V(-.17, -.09, -.13), lh=V(-.05, -.04, .15), blade=V(-.15, -.12, -1), hip=V(0, -.085, -.04), rf=V(-.12, 0, -.16), lf=V(.09, 0, .12))),
     (.48, dict(twist=.0, lean=.3, rh=V(-.08, -.03, .25), lh=V(.02, -.05, .22), blade=V(-.6, .0, 1), lf=V(.08, 0, .27), hip=V(0, -.09, .08), wind=V(-9, 1, -4))),
     (.62, dict(twist=1.15, lean=.3, rh=V(.13, -.02, .19), lh=V(.18, -.05, .06), blade=V(1, .12, .1), hip=V(.02, -.09, .11), wind=V(-9, 1, 0))),
     (.82, dict(twist=1.3, rh=V(.15, -.03, .13), blade=V(.8, .2, -.5), wind=V(-1, 0, 0))),
     (1, dict(twist=.3, lean=.12, rh=V(-.06, -.15, .13), lh=V(.13, -.15, .02), blade=V(.0, -.6, .8), hip=V(0, -.03, .04), lf=V(.07, 0, .12)))]),
 # dodge: a low fast slide with the body stretched
 'dodge': keyed([(0, dict(lean=.45, hip=V(0, -.08, 0), rf=V(-.05, 0, -.14), lf=V(.06, 0, .08), rh=V(-.15, -.10, -.10), lh=V(.13, -.08, .08), blade=V(-.4, .1, -1), wind=V(0, 1, -9))),
     (.35, dict(lean=.85, hip=V(0, -.13, .02), rf=V(-.05, .03, -.24), lf=V(.06, 0, .16), rh=V(-.16, -.06, -.15), lh=V(.14, -.05, -.10), head=V(0, -.3), wind=V(0, 3, -13))),
     (.7, dict(lean=.7, hip=V(0, -.15, .03), rf=V(-.06, 0, -.20), lf=V(.07, 0, .18), wind=V(0, 2, -9))),
     (1, dict(lean=.25, hip=V(0, -.05, .02), rf=V(-.07, 0, -.08), lf=V(.07, 0, .09), rh=V(-.15, -.15, .03), lh=V(.13, -.15, .04), blade=V(-.4, -.4, .8), head=V(0, 0), wind=V(0, 0, -2)))]),
 'hurt': keyed([(0, dict(lean=-.30, twist=.35, hip=V(0, -.03, -.05), rh=V(-.18, -.05, .02), lh=V(.18, -.02, .06), rf=V(-.08, 0, -.14), lf=V(.08, .02, .06), blade=V(-.8, .1, .4), head=V(.2, -.35), wind=V(0, 0, 7))),
     (1, dict(lean=.1, twist=.1, hip=V(0, -.05, -.04), rh=V(-.16, -.14, .05), lh=V(.12, -.12, .10), lf=V(.08, 0, .06), blade=V(-.6, -.4, .6), head=V(0, .1), wind=V(0, 0, 1)))]),
 'parry': keyed([(0, dict(twist=-.2, lean=-.02, rh=V(-.05, .05, .20), lh=V(.04, .02, .18), blade=V(.75, .75, .15), rf=V(-.09, 0, -.10), lf=V(.08, 0, .08), hip=V(0, -.04, -.01), wind=V(0, 0, 4))),
     (1, dict(twist=.1, lean=-.08, rh=V(-.07, .08, .16), blade=V(.9, .55, -.1), hip=V(0, -.05, -.03), wind=V(0, 0, 1)))]),
 'drink': keyed([(0, dict(show=0, twist=.1, lh=V(.06, -.02, .16), rh=V(-.13, -.17, .03))),
     (.4, dict(lh=V(.03, .07, .13), head=V(0, -.30), lean=-.08)),
     (1, dict(lh=V(.03, .08, .13), head=V(0, -.38), lean=-.10))]),
 'die': keyed([(0, dict(lean=-.15, hip=V(0, -.04, -.02), rh=V(-.17, -.10, .05), lh=V(.16, -.08, .08), blade=V(-.6, -.5, .5), head=V(0, -.2))),
     (.4, dict(lean=.35, hip=V(0, -.17, -.02), rf=V(-.07, 0, -.18), lf=V(.07, 0, -.02), rh=V(-.14, -.17, .10), lh=V(.10, -.18, .12), blade=V(-.4, -.4, .9), head=V(0, .4))),
     (1, dict(lean=.75, hip=V(0, -.19, 0), rf=V(-.07, 0, -.20), lf=V(.07, 0, -.16), rh=V(-.12, -.20, .10), lh=V(.10, -.20, .12), blade=V(-.5, -.35, .9), head=V(0, .75)))])}


def soldier_walk(a): s, c = np.sin(a), np.cos(a); foot = lambda p: V(0, max(0, np.sin(p + .4)) * .09, -np.cos(p) * .15); return dict(hip=V(.012 * s, -.035 + .015 * abs(s), 0), lean=.16, twist=-.30 + .10 * c, rf=V(-.08, 0, 0) + foot(a), lf=V(.08, 0, 0) + foot(a + np.pi), rh=V(-.15, -.10, .14), blade=V(-.20, .92 + .03 * s, .28), head=V(0, .12), wind=V(0, 0, -1.6))
def soldier_idle(a): s = np.sin(a); return dict(hip=V(0, -.03 + .007 * s, 0), lean=.12 + .015 * s, twist=-.30, rf=V(-.09, 0, -.06), lf=V(.08, 0, .07), rh=V(-.15, -.11 + .008 * s, .14), blade=V(-.20, .95, .20), head=V(0, .10), wind=V(.7 * s, 0, -.4))
SOLDIER = {   # a long weapon in both hands, heavy body
 'idle': cycle(soldier_idle), 'walk': cycle(soldier_walk),
 # chop: the pole goes far up and back, hangs there, then falls straight ahead and sticks
 'chop': keyed([(0, dict(twist=-.3, lean=.05, rh=V(-.12, -.02, .12), blade=V(.1, 1, .2), rf=V(-.09, 0, -.08), lf=V(.08, 0, .06), hip=V(0, -.03, 0))),
     (.34, dict(twist=-.55, lean=-.28, rh=V(-.10, .17, -.02), blade=V(-.1, .75, -1), hip=V(0, -.01, -.05), rf=V(-.10, 0, -.14), lf=V(.08, .05, .05), head=V(0, -.1))),
     (.48, dict(twist=.0, lean=.30, rh=V(-.04, .06, .25), blade=V(0, .45, 1), lf=V(.08, 0, .24), hip=V(0, -.07, .08), wind=V(0, 5, -4))),
     (.60, dict(twist=.2, lean=.62, rh=V(-.02, -.14, .22), blade=V(.02, -.55, 1), hip=V(0, -.11, .10), wind=V(0, 5, -2))),
     (.82, dict(lean=.64, rh=V(-.02, -.15, .21), blade=V(.02, -.60, 1), wind=V(0, 0, 0))),
     (1, dict(twist=-.2, lean=.2, rh=V(-.11, -.12, .14), blade=V(.3, .4, .8), hip=V(0, -.04, .03), lf=V(.08, 0, .10), rf=V(-.09, 0, -.06)))]),
 # wide sweep from its right to its left
 'sweep': keyed([(0, dict(twist=-.7, lean=.1, rh=V(-.17, -.05, .04), blade=V(-1, .15, .0), rf=V(-.11, 0, -.08), lf=V(.09, 0, .08), hip=V(0, -.05, -.01))),
     (.34, dict(twist=-1.25, lean=.16, rh=V(-.17, -.05, -.04), blade=V(-.65, .10, -1), hip=V(-.01, -.08, -.03), rf=V(-.13, 0, -.14))),
     (.48, dict(twist=.0, lean=.25, rh=V(-.06, -.06, .23), blade=V(-.35, -.05, 1), lf=V(.09, 0, .20), hip=V(0, -.08, .06), wind=V(-7, 0, -2))),
     (.62, dict(twist=1.05, lean=.25, rh=V(.12, -.07, .17), blade=V(1, -.05, .1), hip=V(.01, -.08, .07), wind=V(-6, 0, 0))),
     (.82, dict(twist=1.2, rh=V(.13, -.08, .13), blade=V(.85, .0, -.4), wind=V(0, 0, 0))),
     (1, dict(twist=.0, lean=.14, rh=V(-.10, -.12, .14), blade=V(.5, .5, .6), hip=V(0, -.04, .02), lf=V(.08, 0, .09)))]),
 'hurt': keyed([(0, dict(lean=-.28, twist=.25, hip=V(0, -.03, -.05), rh=V(-.15, -.02, .08), blade=V(-.3, .9, .3), rf=V(-.09, 0, -.15), lf=V(.09, .03, .06), head=V(.3, -.3), wind=V(0, 0, 6))),
     (1, dict(lean=.05, twist=.0, hip=V(0, -.05, -.03), rh=V(-.13, -.10, .12), blade=V(.2, .9, .4), head=V(0, .1)))]),
 'broken': cycle(lambda a: dict(hip=V(.01 * np.sin(a), -.17, -.02), lean=.42 + .04 * np.sin(a), twist=-.1, rf=V(-.08, 0, -.17), lf=V(.09, 0, .07), rh=V(-.09, -.02, .18), blade=V(.1, 1, .22), head=V(.12 * np.sin(a), .35), wind=V(0, 0, -.5))),
 'die': keyed([(0, dict(lean=-.35, twist=.3, hip=V(0, -.05, -.05), rh=V(-.16, .0, .06), blade=V(-.5, .8, .1), rf=V(-.09, 0, -.14), lf=V(.09, .05, .06), head=V(.3, -.4), wind=V(0, 0, 6))),
     (.45, dict(lean=.3, hip=V(0, -.18, -.02), rf=V(-.08, 0, -.18), lf=V(.08, 0, -.04), rh=V(-.14, -.14, .12), blade=V(-.6, .1, .8), head=V(0, .5))),
     (1, dict(lean=1.15, hip=V(0, -.21, .02), rf=V(-.08, 0, -.22), lf=V(.08, 0, -.18), rh=V(-.12, -.12, .16), blade=V(-.6, -.12, .9), head=V(0, .5)))])}
