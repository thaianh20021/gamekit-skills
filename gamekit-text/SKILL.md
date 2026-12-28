---
name: gamekit-text
description: Write and translate everything a player reads - dialogue, quests, skill and item names, menus, hints - in plain living language that does not sound like an AI, keep every person's voice, and find and merge missing translations safely. Use when writing or fixing any game text, story, quest or name, when the user says the text sounds stiff, silly, poetic or machine-made ("văn AI quá", "tiếng Việt ngố", "khó hiểu", "đổi tên chiêu", "viết lời thoại", "viết cốt truyện", "thêm tiếng Anh"), or when a game needs a second language. Strong on natural Vietnamese. Part of the gamekit set.
---

# gamekit-text: words players do not have to read twice

Three rules, in this order:
1. **Fewer.** A picture and a short name on the screen, the detail in a card for whoever wants it. If a line can go without anybody missing it, it goes.
2. **Plain.** People say what they want, in the words they would use while doing something else.
3. **One voice each.** One can tell who speaks without the name above.

Read `references/voice.md` before writing or rewriting Vietnamese text, or when somebody says that a text sounds like a machine: it lists what gives it away and what to write instead.

## How texts live in the project
- Every sentence stands in the code or data in ONE language, the one the owner reads, inside `Lang.t("...")` or in a field `name title text say about ask answer` of `data/*.json`.
- Other languages are tables: `data/lang_en.json` = sentence -> translation. A missing one shows the source and is noted in `Lang.missing`.
- Keys are written `[use]`, numbers `%d`, names `%s`. Whole sentences with places in them, never sentences glued together from halves: other languages have another order.

```bash
python tools/text/missing.py en > out/new_en.tsv        # sentence <tab> (empty) <tab> where
# fill in the second column by hand, sentence by sentence
python tools/text/merge.py en out/new_en.tsv            # refuses a wrong %d, [key] or space
bash run.sh t screens                                   # does it still fit on every screen, in every language?
```
Changing a sentence of the source makes its translation an orphan: `merge.py en` counts "no longer used"; move the translation over.

## Writing a scene
1. What does the player know after it that they did not know before? One thing. What do they do next? If neither: no scene.
2. Two to six lines, each under about fifteen words. The most important thing first or last, never in the middle.
3. Read it aloud. Would this person, tired, at this moment, say that? Else say it differently.
4. An errand line (`Go to the mill and light the lamp`) starts with a verb and names a place that is on the map under the same name.
5. What a text claims the picture must show: "she sits down" needs her sitting, a "cartridge case" must not look like a flame.

Story grows from what somebody wants and cannot have, not from ancient prophecies. Give every secret a first small sign, a second one, and an answer. Say nothing before its time: list in the contract who may know what from when.

## Names
Short, sayable, different at the first letter. Skills may be a little grand, descriptions stay plain. When the owner gives examples of the taste ("like Cửu Hoả, Nhất Trảm"), make all of them in that way and show the whole list at once.
Never names out of other games, films or books.

## Translating
Translate what is meant, at the same length. Keep a small list of fixed words (stance, forge, errand) so that one thing has one name. Two people may say the same source sentence: then the translation must fit both, or make the source differ.
Vietnamese is often a third longer than English, German more: the test of the screens measures it.
