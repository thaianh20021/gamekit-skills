"""Takes translations into the table of a language: python tools/text/merge.py vi FILE.tsv ...   (sentence <tab> translation)   -> data/lang_vi.json
Nothing is written while a line is wrong: %d and %s in the same order, the same [keys], the same spaces outside. Without a file: only checks the table."""
import json
import os
import re
import sys
sys.stdout.reconfigure(encoding='utf-8')
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from missing import sentences      # goes to the project folder
FORMAT, KEY = re.compile(r'%[-+0]?\d*(?:\.\d+)?[dsfcx%]'), re.compile(r'\[\w+\]')
lang, bad = sys.argv[1], 0
p = f'data/lang_{lang}.json'
have = json.load(open(p, encoding='utf8')) if os.path.exists(p) else {}
new = {}
for f in sys.argv[2:]:
    for i, l in enumerate(open(f, encoding='utf8').read().split('\n'), 1):
        o = [x.replace('\\n', '\n') for x in l.split('\t')]
        if len(o) < 2 or not o[1].strip():
            continue
        if o[0] in new and new[o[0]] != o[1]:
            print('TWICE  ', f, i, repr(o[0]), '|', new[o[0]], '|', o[1]); bad += 1
        new[o[0]] = o[1]
all_ = {**have, **new}
for s, t in all_.items():
    if FORMAT.findall(s) != FORMAT.findall(t): print('FORMAT ', repr(s), '->', repr(t)); bad += 1
    if sorted(KEY.findall(s)) != sorted(KEY.findall(t)): print('KEYS   ', repr(s), '->', repr(t)); bad += 1
    if (s[:1].isspace(), s[-1:].isspace()) != (t[:1].isspace(), t[-1:].isspace()): print('SPACES ', repr(s), '->', repr(t)); bad += 1
used = sentences()
print(f'{len(all_)} sentences, {len(new)} from the files, {len([s for s in used if s not in all_])} still missing, {len([s for s in all_ if s not in used])} no longer used, {bad} wrong')
if bad:
    sys.exit(1)
if new:
    json.dump(all_, open(p, 'w', encoding='utf8'), ensure_ascii=False, indent=0)
