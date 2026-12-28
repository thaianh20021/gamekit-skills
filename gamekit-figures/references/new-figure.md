# Building a figure, part by part

Space: +z is forward, +y up, the figure's RIGHT hand is at -x. The figure is about 1.0 high; `ppu` in its entry of `FIGURES` says how many pixels 1.0 is (hero 44, a big soldier 50; hair and helmet come on top).

## 1. The entry
```python
FIGURES = {
    'guard': dict(draw=guard, body=dict(head=.170, hair=False), moves=moves.SOLDIER, ppu=47, loop=('idle', 'walk', 'broken'), blows=('chop', 'sweep'),
                  few=dict(broken=('se', 'e'), die=('se', 'e')), use=dict(idle=8, walk=12, chop=18, sweep=18, hurt=6, broken=8, die=14)),
```
`body` changes numbers of `BODY` in `doll.py` (head, hip = length of the legs' start, shoulder, upper, fore, thigh, shin, `hair`, `cape`, `tails`, `grip` for weapons held in both hands). `use` = move -> number of pictures; `loop` = moves that go round. `blows` = moves that have the parts wind, hit, rest; `parts=(.30, .66)` says where they are cut.
`views=('s',)` = seen from one side only (trees, stones), `few=dict(die=('s', 'e'))` = fewer sides for one move; the game takes the nearest view that is there. `tall` = its height in the game as a part of `ppu` (a low slime .6).
The cell is 132 x 104 pixels with the feet at (66, 84). A long pole or a big beast needs more: `size=(200, 160), foot=(100, 132)`; a picture cut off at the border means this.
A creature without bones has no `moves`: its function gets `(a, move, t, B)`, a = angle of the loop, t = 0..1 of a move that plays once.

## 2. Colours
`material('name', (r, g, b))` makes line, shade, base and light. `weight=2` wins a pixel against others (blades, eyes of fire), `thin=True` keeps poles and grass from vanishing, `soft=True` for skin, `hair=True` for a band of light.
Neighbours need different brightness, not only different colours: squint, or turn the picture grey.

## 3. The body
```python
def guard(D, f, chains, B):
    J, r, (hair, cape) = D.joints(f), D.b['head'], chains
    at = lambda *v: J['head'] + J['Rh'] @ V(*v)          # a place on the head: at(0, r, 0) = top
    legs(B, J, 'pants', 'boot', .030); arms(B, J, 'cloth', 'skin', .025); skirt(B, J, 'cloth', 'belt')
```
`J` holds the joints: `hip chest neck head r_hand l_hand r_foot l_knee ...`, the directions `blade blade2 shield`, the turns `R` (hips) `Rc` (chest) `Rh` (head). Put clothes on the chest with `J['chest'] + J['Rc'] @ V(...)`, so that they turn with it.
`B.tube(from, to, r1, r2, material, part)`, `B.ball(at, r, material, part)`, `B.chain(points, lambda t: radius, material)`. A `part` number (`k = B.new()`) keeps things together: where two parts lie over each other a dark line is drawn. So one number for the coat, another for the arm before it.

Order of work: legs, coat, arms, head, hair, weapon, ornaments. Look after each.

## 4. Things in the hand
From the hand along `J['blade']`: handle behind the hand, blade before it. A long pole: `b = h + d * length`. A shield: a flat ring of balls round `J['l_hand']`, facing `J['shield']`. A bow bends with `f['pull']`.
Whatever the hand lets go (arrow, bottle) has `f['show'] < .5` in the pictures after it.

## 5. A new move
```python
'kick': keyed([(0, dict(...first pose...)), (.3, dict(...coil...)), (.45, dict(...the kick...)), (.7, dict(...)), (1, dict(...back to rest...))]),
```
Every key starts from the one before it, so write only what changes. Numbers (see `REST` in `doll.py`): `hip` moves the body, `lean twist side hip_yaw` turn it (radians), `rh lh` hands from the chest, `rf lf` feet from the ground, `blade` a direction, `head` (yaw, pitch), `wind` pushes hair and cape.
The reach of an arm is .22: a hand farther away is pulled back by itself, that looks stiff. Feet that carry weight stay where they are between two keys.

## 6. Animals
Four legs: write a function like `slime` with `legs` of your own: for each leg `ik(shoulder, foot, l1, l2, pole)` gives the knee. Front and hind leg of one side do not move together in a walk (order: left hind, left front, right hind, right front, a quarter apart); in a run the two front and the two hind legs nearly do. The back bends in a run, the head stays level.
Tails and ears are chains: give `tails=[lambda J: (root, direction, length)]` to a doll, or bend them with a sine that comes a little later than the body.
Wings: when it flies the legs trail behind and the body lies on the air. A flying thing that runs with its legs looks wrong at once.

## 7. Checks
- Views `s e n` of the first, middle and last picture: does anything stick through the body? Does the hair cover the face?
- As a black shape: can one tell what it is and what it does?
- The loop: last and first picture must follow each other.
- In the game: size beside the hero, feet on the ground, visible in the dark, warning readable from the far edge of the picture.
