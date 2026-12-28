---
name: gamekit-art
description: Turn pictures from an image model into game art that fits together - props, buildings, plants, inventory and skill icons, portraits, seamless ground and wall textures with normal maps, story pictures - with prompts that work, clean cut-outs without halos, one pixel scale, and an optional drawing queue on the user's own GPU machine. Use when a game needs props, items, icons, tiles, backgrounds or illustrations, when generated images do not match each other in size, angle or colour, have halos, seams or magenta edges, or when the user says "gen ảnh cho game", "tạo asset", "làm icon", "ảnh lệch nhau", "cắt nền", "texture", or offers a GPU server for assets. Not for moving characters (gamekit-figures). Part of the gamekit set.
---

# gamekit-art: drawn things that fit together

An image model draws one lovely thing at a time and never two that match. So the model gives only the drawing; **size, colours, outline and place come from the tools.** Moving figures are not drawn this way at all: `gamekit-figures`.

## The way
1. **List what is needed**, with the real height in metres, how it is lit, what it stands beside. Twenty things in one batch look more alike than twenty batches.
2. **One sentence of style** for the whole game, the same words in every prompt. Prompts that worked, with the reason for each part: `references/prompts.md`.
3. **Two or three seeds each**, all on one sheet, choose. Do not mend a bad drawing with ten more words: other seed, or simpler thing.
4. **Cut and shrink**: `tools/art/cutout.py`.
5. **Look at it in the game** beside the hero, in the light of the place.

```bash
python tools/art/cutout.py prop out/draw/a/barrel.png barrel --metres 1.0     # assets/ch/barrel: w.prop("barrel", Vector3(2, 0, 1)) stands it there
python tools/art/cutout.py icon out/draw/a/potion.png potion --size 64        # assets/ui/potion.png
python tools/art/cutout.py wide out/draw/a/ending.png ending                  # assets/ui/ending.jpg
python tools/art/texture.py out/draw/a/moss.png ground_glade                  # a tile without seams + normal map; "ground_LAND" lies on that land by itself
bash run.sh import
```
A thing that blocks the way also needs its circle in `rounds` or its box in `walls` of the land.

## Where the drawings come from
Ask what the user has, and what it costs, before the first batch.
- **Their own machine with a GPU**: `bash tools/art/lab.sh setup` writes `~/.gamekit/lab.env`, which THEY fill in (address, key file, which cards). Then `start`, and `job NAME < jobs.tsv`. How, and how to behave on a machine others work on: `references/server.md`.
- **Other ways**: a model on this computer (ComfyUI or diffusers), a service they already pay for, any connected image tool. All that matters is a PNG on a flat ground; everything after that is the same.
- **None**: draw simple things from code. Rocks, trees, crates, lanterns come out well from `gamekit-figures` (see `pine`, `rock` in `cast.py`), icons from a few shapes. The template has no drawn picture in it at all.

## When it does not fit
| What one sees | Cause | Do |
|---|---|---|
| Things lean at different angles | the model chooses its own | "straight front view seen slightly from above" in every prompt; steep boxes are better built from boxes in the world |
| Too big, too fine beside the hero | pixels of another size | always `--metres`, never scale in the engine |
| Pink or white rim | half-mixed edge | the tool cuts two pixels in; plants on WHITE, everything else on magenta |
| Leaves with holes, pale parts gone | white thing on white | draw it on magenta, or darker |
| Colours of ten games | no common words, no palette | same style sentence; `--colours 16`; the light of the land pulls them together |
| Text, signs, watermarks | the model likes letters | "no text, no letters"; signs in the game are pictures anyway |
| Tile shows itself again and again | one bright spot in it | another seed; the tool already evens out light and dark patches |
| Two icons one cannot tell apart | same shape | another silhouette, not another colour |

## Style, not theft
Films and games the owner loves show a quality to aim for. Never put names of games, studios or living artists into a prompt, never redraw their figures or places.
