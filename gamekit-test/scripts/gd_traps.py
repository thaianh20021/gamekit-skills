"""Finds two GDScript traps the parser accepts.
1. A one-line `if a: x; if b: y` followed by `elif`/`else` at the same depth.
   The `else` belongs to the INNER if, so it silently never runs (this once made every arrow of a game invisible for a day).
2. `x = func(): return a; b = 1`: the function takes everything after its `;`, so `b = 1` never runs.
python tools/gd_traps.py [folders]   Lines that begin with a match label are usually fine; look at each."""
import glob
import re
import sys
sys.stdout.reconfigure(encoding='utf-8')
found = 0
for p in sorted(f for d in (sys.argv[1:] or ['src', 'tests']) for f in glob.glob(d + '/**/*.gd', recursive=True)):
    lines = open(p, encoding='utf8').read().split('\n')
    for i, l in enumerate(lines):
        s = re.sub(r'"(\\.|[^"\\])*"', '""', l).split('#')[0]
        for m in re.finditer(r'\bfunc\s*\([^)]*\)[^:]*:', s):
            if s[:m.start()].count('(') + s[:m.start()].count('[') + s[:m.start()].count('{') > s[:m.start()].count(')') + s[:m.start()].count(']') + s[:m.start()].count('}'):
                continue        # inside a call: ends at the bracket
            if re.search(r'(^|;)\s*return\b[^;]*;\s*\S', s[m.end():]):
                found += 1
                print(f'{p}:{i + 1}  swallowed after return: {l.strip()[:150]}')
    for i in range(1, len(lines)):
        m = re.match(r'(\t*)(elif|else)\b', lines[i])
        if not m:
            continue
        j = i - 1
        while j >= 0 and (not lines[j].strip() or lines[j].strip().startswith('#')):
            j -= 1
        q = lines[j]
        if len(q) - len(q.lstrip('\t')) != len(m.group(1)):
            continue
        s = re.sub(r'"(\\.|[^"\\])*"', '""', q).split('#')[0]
        if re.search(r'[:;]\s*(if|for|while)\b[^:]*:', s[s.find(':'):] if ':' in s else ''):
            found += 1
            print(f'{p}:{j + 1}  {q.strip()[:170]}')
print(found, 'places')
