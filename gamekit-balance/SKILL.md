---
name: gamekit-balance
description: Find out how hard a game really is and tune it - average players made of rules (new, middling, good) fight each foe, group, boss and weapon many times at high speed; tables of wins, time and health left with honest error bands; how to change numbers without spoiling the feel. Use when fights feel too easy, too hard, too long or all the same, when a weapon or skill is too strong, before and after changing any number, when adding a boss, difficulty levels or leveling, or when the user says "boss dễ quá", "khó quá", "cân bằng", "càng về sau càng dễ", "imba", "tăng độ khó". Part of the gamekit set.
---

# gamekit-balance: numbers one can trust

```bash
bash tools/bots.sh "husk slime" "1 2 3" "new mid good" 12     # foes, how many at once, who plays, fights each -> out/bots.txt and a table
python tools/bots_sum.py out/bots.txt out/before.txt          # now beside before
```
`husk x3 new  won 4/8 (25..75 %)  6.7 s  health left 34`: the band in brackets is what eight fights can really say. Two results whose bands overlap are the same result. 12 fights show a big fault, 40 a small one.

The three players in `tests/bot.gd` differ only in how late and how often they answer a warning (`SKILL`). They never get bored, afraid or lost. So they answer **"is it different from before, and for whom"**, never "is it fun" or "how hard does it feel". Only the owner's hand says that.

## What to look for
| Table says | Means | Do |
|---|---|---|
| new = good | skill does not matter: foes never get to strike, or strikes cannot be avoided | look at stance and flinching first (`firm`), then at the warning |
| all win with 95 health | it is scenery | shorter gap between blows, two foes that strike in turn |
| good loses often | a blow without an answer | longer warning, narrower or slower blow, a rest after it |
| wins fine, 40 s for one small foe | a sponge | less health, more danger |
| one weapon far off | reach, or it stands still too long | measure all weapons against the same three foes |

**Aims that worked:** one ordinary foe: everybody wins, a new player loses a third of the health. A full camp of three: new about half, middling three quarters, good nearly always. A boss with fitting gear and no special skills: middling half to three quarters, 60 to 120 s, every weapon at least a third of its fights.

## Tuning
1. Measure before. Save the file.
2. Change **one** number. Order in which they work: stance and `firm` > gap between blows > length of the warning > damage > health.
3. Measure after, put both side by side.
4. Write down in the contract why it is so now.

- Wider and faster makes a boss harder in a good way, more health only longer.
- Warnings never shorter than a quarter of a second, and their colours mean the same on every level of difficulty.
- Difficulty levels change damage, health, pauses, rewards; not the rules one has learned.
- Growing with the hero: foes follow the hero's level a little slower than the hero grows, so one feels stronger but never bored. Test it: blows to kill and blows one survives, at level 5, 10, 20, 30, all within one band.
- Skills: damage per second over a whole fight including the time one stands still, measured by a bot that uses the skill as meant. One band for all, special ones pay for being special.
- Every foe asks one question ("can you wait?", "can you get behind it?"). Two foes that ask different questions make a camp; three of the same make a crowd.

## A bot for something new
A boss needs a bot that knows its one trick: copy `tests/bot.gd`, add the answer in `_think`. If you cannot write down in three lines how one beats it, a player will not find out either.
Bots of the first game found: a foe that could not strike back, a boss that could not die by fire, a room without a way out. Let them fight every new thing for a minute before the owner does.
