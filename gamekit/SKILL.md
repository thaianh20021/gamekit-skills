---
name: gamekit
description: The whole way from an idea to a game that friends can play - direction, contracts, first playable, art, sound, balance, text, shipping, and the daily loop with the owner of the game. Read this first whenever somebody wants to make a game, start a new game, continue a gamekit game, plan its next stage, split its work between helpers, or asks "what should we add next" - also when they only describe a style, paste a film of a game they like, or say it in Vietnamese ("làm cho t 1 con game", "làm game mới", "lên plan game", "làm tiếp game", "game nên thêm gì"). It leads to the other gamekit skills (start, figures, art, sound, balance, text, test, ship). Not for remaking a browser game out of a gameplay recording (recording-to-game) and not for Unity projects.
---

# gamekit: making a game together with its owner

The set was drawn from a finished game: an HD-2D action RPG made by one owner who decides and plays, and Claude who builds, over some hundred rounds.
What made it work was not the engine but the order of things: **decide with the owner, write the names down, test first, look at every picture, let the owner play early, ship often.**

| Trade | Skill | Gives you |
|---|---|---|
| A project that runs in the first minute | `gamekit-start` | `new_game.py`: a playable Godot 4 template with tests, saves, menus, keys, two languages |
| Tests, pictures, hunting faults | `gamekit-test` | every test in a minute, a random player, trap finder |
| Hero, foes, animals, anything that moves | `gamekit-figures` | small smooth pixel figures rendered from code, every pose, five views |
| Props, icons, ground, story pictures | `gamekit-art` | drawings of an image model made into clean sprites and tiles |
| Sound and music | `gamekit-sound` | sounds and loops from numbers, measured |
| How hard is it | `gamekit-balance` | average players who fight a hundred times |
| Every sentence, translations | `gamekit-text` | plain voices, what is not translated yet |
| Export, zip, reports of players, films | `gamekit-ship` | one command from sources to a zip, tested as packed |

## Where are we? Then do that
Look at the folder before asking anything: `CLAUDE.md`, `DIRECTION.md`, `design/00_contract.md` say it.

1. **Nothing there yet** -> stage 1 below.
2. **A gamekit project** -> read those three files, then do what is asked with the daily loop. A big wish ("a new chapter", "add pets") gets a stage of its own.
3. **Another project** (own structure, other engine) -> keep its structure. Use the ways of working and single tools, do not pour the template over it.

## Stages of a new game
Full table with what "done" means for each: `references/roadmap.md`. In short:

1. **Direction** (one page, `DIRECTION.md`). Take apart what they showed: which *quality* do they like, light, size of figures, movement? A film is for style only: never its characters, names, maps or music.
   Decide the usual things yourself (engine, scale, keys) and say so in a line; ask only what is truly theirs: mood, hero, what it must not be.
2. **First playable** (`gamekit-start`): the template, their title, their hero, one place, one foe. Send them pictures the same day. Everything later grows on something that runs.
3. **Look**: hero and two foes in the real light, side by side with what they liked. Only go on when they like it; all later art copies this. Changing the look late costs most of all.
4. **Contract** (`design/00_contract.md`): parts, events, data fields, ids. Before the second system, not after the fifth.
5. **Systems, one whole slice at a time**: one weapon with blow, picture, sound, number, test, text; then the second. Never eight half ones.
6. **World and story** in stages that can be played to an end each. Plan on paper first (`design/NN_name.md`), let the owner say go.
7. **Owner plays.** From here on their screenshots lead the work, see the daily loop.
8. **Ship** after each day of changes: `bash tools/ship.sh`.

## The daily loop
1. **Understand the wish behind the words.** A screenshot with "stuck here" is a report: find the exact place and state, not a similar one. A question ("would it be good to add X?") wants an opinion, not X built.
2. **Test first**: the situation as a test, see it fail for the right reason. No test possible (a look)? Then a picture function first.
3. **Build the smallest thing that is whole**: rule, picture, sound, text in all languages, test.
4. **Look** at the pictures. Most ugly things pass every test.
5. **Run the related tests, then all** (`tools/run_all.sh`), fix what you broke.
6. **Ship** if they are waiting for it, and write into `CLAUDE.md` what the next session has to know.
7. **Tell the owner** in their language: what changed for the player, what you checked, what you did not. "Tests pass" is not "it is fun": say when nobody has played it by hand.

## Working with the owner
`references/owner.md` holds what was learned about this, the most useful page of the set. The three points that matter most:
- Their word is a decision: write it into `DIRECTION.md` with the date and their own words, "said no to" as well, and never bring a refused thing back.
- They do not want to read, neither do players: pictures and short names on screens, details in a card on hover.
- Do not send them to work: play it with bots, look at pictures, ask one clear question only when the answer changes what you do.

## Helpers
Other agents or accounts only when the owner wants that. Then `references/helpers.md`: who owns which file, the brief, checking what comes back.

## Rules that kept the game alive
Reasons and stories in `references/lessons.md`; read it once at the start of a project.
- Never lose a save, never touch the player's files in tests, never overwrite a build that is running.
- A rule lives in one place and is asked there (one key table, one "may she be struck now", one "is a boss fighting").
- Foes are honest: a warning one can read, a blow that lands where it was drawn, at most two strike at once.
- What a text says, the picture shows: who is told to sit sits.
- Beaten once is beaten for good; what falls once in a life cannot be lost.
- Other people's games teach how things are done, never what: no names, figures, maps, tunes.
