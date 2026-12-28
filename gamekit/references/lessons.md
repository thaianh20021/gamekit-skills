# Lessons of the first game

Each cost hours or the owner's patience once. Grouped, so that you can read the part you are about to work on.

**Contents:** 1 Progress and saves · 2 Fight · 3 Errands and story · 4 Screens and keys · 5 Look · 6 Sound · 7 Numbers · 8 Code · 9 Way of working

## 1 Progress and saves
- Beside the old file, then rename; keep the one before. A half-written file has to fall back by itself.
- Keys of a save are only added. An old save opens in every later version: keep one real old save as a test file.
- Whatever is won once is written in the moment it is won, not when the scene after it is over: people close the game during the scene.
- What a boss dropped and still lies on the ground counts as owned. A gift that finds the bag full lies down with a mark, it does not vanish.
- "New game" never deletes: the old file lies beside it under another name.
- Tests have files of their own. A test once wrote into the player's save: never again.

## 2 Fight
- **A foe that flinches at every blow never strikes back.** Bots showed that new and good players won equally. Give it a time during which it stands firm (`firm`).
- A bar of stance that breaks after four cuts decides everything; more health alone changes nothing. Tune stance first.
- The warning is long and still, the cut short, the rest long enough to answer. A quarter of a second is the least a person can read, for heavy blows more.
- The figure turns to the hero only in the first part of the warning. Then the blow is set, or a dodge to the side means nothing.
- Two strike at once at most, the others walk round.
- After a dodge, a parry, a finisher something must open: the good moment is what makes a fight fun.
- Whatever goes past the floor of a boss's part (burning, poison) makes it immortal or skips a part: ask one function for every loss of health.
- While a boss fights the doors are shut, and one can see that they are. Afterwards they stay open.
- Nobody strikes while people talk.
- Foes that were fixed at the level of the first visit became easier and easier: the level of a land follows the hero.

## 3 Errands and story
- An errand is finished in one call; a change of land in the same call can swallow the rest. Test "stay, close the game, go home, fall" at every last step.
- Every errand is tried by a player who presses anything, walks out in the middle, dies, follows another one: is the next spot still there and can it be reached?
- Only one small game lies in a land at a time. Tell the names of the others once.
- The mark on the map says where to go now, at every step, also "walk along the prints". Something that needs a certain companion says so in the place, with the key that calls it.
- "Get off / use / talk / rest" on one key: write down who comes first, test the crowded place (a chest beside a bell beside a fire).
- What a text calls a cartridge case may not look like a flame.

## 4 Screens and keys
- Pictures and short names lie open; words live in a card on hover, for mouse, keys and gamepad alike.
- One table of keys. Texts carry signs (`[use]`), the screen draws the real key. Then changing keys is an evening, not a week.
- Any Control over the whole window needs `mouse_filter = IGNORE`, or it swallows the clicks.
- With a list and buttons beside it, a click has to hold the chosen thing, or the mouse changes it on the way to the button.
- Hints: only when something just became possible, one line, gone for ever after it was done once.
- Languages differ in length by a third: every screen has a test that measures it in all of them.
- Empty places say what fits there; a seed is a picture with a number, not a line of text.

## 5 Look
- One scale for everything (here 52 sprite pixels = 1.7 m). Two scales side by side look broken even to people who cannot say why.
- Real light on flat figures does most of the look: one warm lamp, one cool moon, dark between, a little fog. Pictures too bright are worse than too dark: measure them.
- Smooth movement comes from many whole poses, not from turning cut-out limbs. In a gait the LIFTED foot goes forward.
- Grown-up forms are cooler, not bigger and not cuter; an animal stays an animal, armour and weapon grow on the body.
- What stands before the hero becomes glassy round them.
- Marks of blows and circles on the ground are what the player reads in a fight: strong shape, one colour per meaning, gone quickly.
- Look at a new picture at the size in which it is seen, beside the hero, in the light of the place. Alone and enlarged everything looks fine.

## 6 Sound
- Three takes of everything heard often. Nothing shrill, nothing long that comes every second. No babbling voices.
- Calm and fight are two sheets of the same music that run together; only the loudness changes.
- Nobody here can hear: measure every file and let a listening tool judge (`gamekit-sound`).

## 7 Numbers
- Bots say "before against after", not "how hard it feels". Ten fights are a rumour: read the range in brackets.
- Change one number at a time and write down why.
- Rewards: one can finish without grinding; more is for people who want more.

## 8 Code
- Parts talk by events; pictures and sounds listen and never decide.
- After a change of land the world is a new object. Whoever kept the old one draws into nothing.
- Two GDScript traps the parser accepts cost a day each: `gamekit-start/references/godot-traps.md`.
- A program that falls over only while it closes is found by no test inside the game: one test starts the real thing and asks for the exit code.
- A test that failed "now and then" was a real fault each time it was hunted down. Fix the seed, run it five hundred times.

## 9 Way of working
- Tests first, for faults too. Never loosen a test to fit the code.
- Generators make data and pictures; nobody edits what they made. Say in the project file which script makes what.
- Two people never write one file. Two copies of one test never run at once.
- Export from a copy, test the packed game, open the real program in every language. A missing `data/*.json` shows only there.
- Write down decisions where the next session reads them, in the hour they are made.
