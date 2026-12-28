---
name: gamekit-figures
description: Make small pixel-art characters, monsters, animals and props for a game with smooth whole-body animation in five views (mirrored to eight directions), rendered from Python code with no image model, no 3D program and no paid service - walk, run, blows, dodge, hurt, death, swinging hair and capes, always the same colours and size. Use when a game needs a hero, enemy, boss, pet, mount, NPC or a new move or weapon for one, when figures look bloated, stiff, creepy, walk like a moonwalk or change from frame to frame, or when the user says "tạo nhân vật", "làm mob mới", "làm pet", "hoạt ảnh", "sprite", "dáng chạy", "remodel". Works best inside a gamekit project but the scripts run alone too. Part of the gamekit set.
---

# gamekit-figures: figures that move

A figure is a small doll of joints with balls and tubes hung on it, photographed pixel by pixel from five sides. Because every picture comes from the same body, 200 pictures agree with each other. Image models do not manage that: they are for still things (`gamekit-art`).

| File in `tools/figures/` | Holds | Change it? |
|---|---|---|
| `cast.py` | who there is: colours, body, clothes, weapon, which moves | yes, always |
| `moves.py` | the key poses of every move | yes, for new moves |
| `doll.py` | joints, knees and elbows, hair that swings | rarely |
| `shoot.py` | light, outline, few colours, the sheet | rarely |

```bash
python tools/figures/cast.py look hero run blow1      # out/look_hero.png, three times enlarged: LOOK at it
VIEW=s,e python tools/figures/cast.py look husk       # only two views
python tools/figures/cast.py build hero               # assets/ch/hero.png + .json, about ten seconds
bash run.sh import && bash run.sh shot fight          # in the game, in its light, beside the others
```

## The way to a new figure
1. **Say it in one line** with the owner's words: who, build, weapon, two or three colours, one thing one recognises it by from ten metres (helmet, ears, lantern).
2. **Copy the nearest one** in `cast.py` (`traveller` light with hair, `husk` heavy with a pole, `slime` without bones) and change body, clothes, colours. `references/new-figure.md` shows each part.
3. **Look at one move in two views** before building all. Mend, look, mend. Usually three to six rounds.
4. **Walk before you strike**: the gait shows whether the proportions hold.
5. **Build, import, picture in the game** beside the hero, by night. Dark clothes on dark ground: lift them or give them a light edge.
6. **Show the owner** a sheet with old and new side by side.

## What makes it look good
- **Slim limbs, big head.** Head about a third of the height, limbs thin. When the owner says "bloated", take 15 % off every tube, not off the height.
- **One scale.** 52 sprite pixels = 1.7 m for all. A dog that is 60 pixels high because it looked nice is a horse.
- **Whole poses, never turned limbs.** Flat cut-out arms that turn round a pin look like a puppet; the owner of the first game found them creepy.
- **A blow has three parts**: a coil that is long and still, a cut of one or two pictures, a rest. The body goes first, the blade follows, hair and cape come last. The game stretches the three parts to the lengths in the data.
- **A gait**: the LIFTED foot swings forward, the planted one goes back. The other way round it slides backwards. Legs turn with the ground that passes, never with time.
- **Few colours**: a material has four tones, made by itself from one. Twelve materials are plenty.
- **Eyes** are stamped pixel by pixel, two or three pixels each, dark with one light. They carry the whole character.

## Forms that grow (companions, bosses)
Each stage changes the outline, not only the colour: size, posture, one new part (horns, wings, armour, a weapon that grows on the body). Stage three is proud and dangerous, not cuter. An animal stays an animal: head, paws and gait of the beast, never a person in a costume.
Put all stages in one picture and look at them as black shapes: can they be told apart?

## Riding, carrying, sitting, sleeping
Draw rider and animal, hands and thing as ONE figure: what lies over what is then right by itself. Whatever a text says ("she sits down by the fire") needs its pose.

## Many at once
`build all` uses all cores. A hundred figures: a few at a time on another machine with many cores; the scripts need only numpy, scipy, pillow.
