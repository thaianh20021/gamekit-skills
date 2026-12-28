# Several agents on one game

Only when the owner asks for it: every helper starts cold and costs their quota. One agent with good tools is often faster than three who wait for each other.

## What can be split
Parts that touch different files and need nothing from each other: one land each, one boss each, figures and sounds, the texts of two groups of people, English for five files.
Not: one screen by two people, a rule and its test (whoever writes the rule never sees the test fail), anything that needs a decision of taste.

## Before the split
1. The contract is written: ids, events, fields, numbers of the scale. Every name two helpers use stands there.
2. Each file has one owner. Shared files (`game.gd`, `CLAUDE.md`, the table of translations) belong to the lead; helpers send lines for them.
3. Ranges: seeds, slots of keys, numbers of lines, names of test saves. Two copies of the same test at once write the same save.
4. At most three copies of the game run at the same time, everybody together (`run.sh` counts them).

## The brief
A helper sees nothing of the talk with the owner. Write into one file:
- What it is for the player, in three sentences, and what the owner said about the look or feel, in their words.
- Read first: `CLAUDE.md`, the contract, the two files most like what is to be made.
- Files you may change (list). Everything else is read only.
- What done looks like: tests that must pass, pictures that must exist, numbers of the bots.
- Tests first; never loosen a test; look at your pictures yourself and mend what is ugly.
- What to send back: files changed, what was measured, what is not done, lines for the shared files.
- Nothing is committed, sent or deleted; no other helpers are started.

## What comes back is a report, not a fact
- Run their tests yourself. Open their pictures yourself, at full size.
- Read the difference: is a test weaker than before? Is a rule written twice?
- Put the shared lines in, run everything, then tell the owner. Never pass on "done" from a helper.
- Send faults back to the same helper: it still knows its part.

If a helper runs out of quota or stops: note what is finished, tell the owner, do not switch to another account by yourself.
