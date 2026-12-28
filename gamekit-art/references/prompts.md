# Prompts that worked

Written for FLUX-like models (whole sentences, no lists of quality words, no negative prompt). Replace the words in capitals. Keep STYLE the same through the whole game.

STYLE for a dark fairy tale: `dark fantasy storybook, painterly cel shading, muted natural colours, crisp dark outline`

## A thing that stands in the world
> Game prop sprite, STYLE, whole object inside the picture, straight front view seen slightly from above, A SHORT OLD OAK BARREL WITH TWO RUSTY IRON HOOPS, on a flat pure magenta (#FF00FF) background, no shadow, no ground, no text, no people.

Thin things (ropes, chains, wires) fall to crumbs at sprite size: ask for "one thick rope" or leave them out.

- "whole object inside the picture": else the feet are cut off.
- "seen slightly from above": the camera of the game looks down; fully from the front looks like cardboard.
- "no shadow, no ground": the engine casts the real one.
- Size 512x640 for upright, 768x512 for wide things. Bigger does not help: it becomes 30 to 100 pixels high.

## Plants, hair, anything with gaps
> one single A WIDE GREEN FERN WITH CURLED TIPS, front view, hand painted game sprite, dark fantasy storybook, clean dark outline, isolated on plain pure white background, no shadow, no text, no people

White, because magenta shines through between the leaves.

## Item
> Game inventory icon, painterly cel shading, muted natural colours, crisp dark outline, one object in the middle, large, seen from the front, A ROUND RED POTION BOTTLE WITH A CORK, on a plain white background, no text

## Skill
> Dark fantasy RPG skill icon, one bold simple glowing symbol filling the square, painterly, strong contrast, dark navy background, no frame, no text, no letters: A SICKLE OF FIRE SWEEPING FROM LEFT TO RIGHT

Seen at 40 pixels: one shape, one colour of light. Describe the movement of the skill, not its name.

## Portrait of somebody the game already has
Give the figure of the game (enlarged, on plain ground) as the reference picture:
> Square game portrait icon of the same CREATURE as in the picture: close-up of its head and shoulders filling the frame, looking at the viewer. Keep its colours, armour and weapon. Smooth painterly cel shading, bold dark outline, dark navy background, no text, no frame.

For an animal add "It is an animal, not a person", or it gets a human face.

## Ground and walls
> Photograph of a natural surface used as a tileable game texture, straight top-down orthographic view, flat overcast lighting, no cast shadows, no objects standing up, no text, high detail, muted desaturated natural colours: DARK FOREST FLOOR, MOSS, SHORT GRASS, A FEW BROWN LEAVES

1024x1024, then `texture.py`: no model gives a tile that really closes. Planks and paving: crop to whole rows first.

## Story picture
> Wide cinematic story illustration, STYLE, deep navy night, soft glow, no text, no frame, no border: PLACE FIRST, THEN WHO, DOING WHAT, THEN THE LIGHT AND WHERE IT COMES FROM

1024x576. Persons who appear in several pictures need the same twelve words every time (age, hair, coat, one mark), or a reference picture. Three seeds; hands and number of people are what goes wrong.

## Logo, cover
The model draws the scene without letters; the title is set with a real font and put together by a script. Letters drawn by a model have mistakes in them, above all in Vietnamese.

## Choosing
All seeds of one thing in a row, shrunk to the size of the game. Choose by outline first, then by light, last by detail: detail is gone at 40 pixels.
