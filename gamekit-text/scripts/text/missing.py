"""Which sentences have no translation yet: python tools/text/missing.py vi > out/new_vi.tsv
One line each: sentence <tab> (empty) <tab> where. Fill in the second column, then: python tools/text/merge.py vi out/new_vi.tsv
Read from the code: every literal inside Lang.t(...), the fourth column of keys.gd, and the fields NAMES of data/*.json."""
import glob
import json
import os
import re
import sys
sys.stdout.reconfigure(encoding='utf-8', newline='\n')
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'))
NAMES = {'name', 'title', 'text', 'say', 'about', 'ask', 'answer'}      # fields of the data that the player reads
LITERAL = re.compile(r'"((?:[^"\\]|\\.)*)"')


def no_comment(l):
    quote = False
    for i, c in enumerate(l):
        if c == '"' and l[i - 1:i] != '\\':
            quote = not quote
        elif c == '#' and not quote:
            return l[:i]
    return l


def sentences():
    out = {}
    for f in sorted(glob.glob('src/*.gd')):
        s = '\n'.join(no_comment(l) for l in open(f, encoding='utf8').read().split('\n'))
        for m in re.finditer(r'\bLang\.t\(', s):
            i, depth, quote = m.end(), 1, False
            while depth and i < len(s):
                c = s[i]
                if c == '"' and s[i - 1] != '\\':
                    quote = not quote
                elif not quote:
                    depth += (c == '(') - (c == ')')
                i += 1
            for x in LITERAL.findall(s[m.end():i - 1]):
                if re.search(r'[ A-ZÀ-Ỹ\[]', x):      # "pause" inside is an id, "Paused" a sentence
                    out.setdefault(x.replace('\\n', '\n').replace('\\"', '"'), os.path.basename(f))
    if os.path.exists('src/keys.gd'):
        for x in re.findall(r'\["\w+", [^\[\]"]*\w[^\[\]"]*"([^"]+)"\]', open('src/keys.gd', encoding='utf8').read()):
            out.setdefault(x, 'keys.gd')

    def walk(o, f):
        for k, v in (o.items() if isinstance(o, dict) else enumerate(o)):
            if isinstance(v, (dict, list)):
                walk(v, f)
            elif isinstance(v, str) and k in NAMES:
                out.setdefault(v, f)
    for f in sorted(glob.glob('data/*.json')):
        if not os.path.basename(f).startswith('lang_'):
            walk(json.load(open(f, encoding='utf8')), os.path.basename(f))
    return out


if __name__ == '__main__':
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    p = f'data/lang_{sys.argv[1]}.json'
    have = json.load(open(p, encoding='utf8')) if os.path.exists(p) else {}
    for s, f in sentences().items():
        if s not in have:
            print(s.replace('\n', '\\n') + '\t\t' + f)
