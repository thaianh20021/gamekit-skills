"""What failed in lists written by run_all.sh: python tools/failed.py out/all.txt ...   A line without "0 FAIL" or with a script error counts as failed."""
import re
import sys
sys.stdout.reconfigure(encoding='utf-8')
wrong = 0
for f in sys.argv[1:] or ['out/all.txt']:
    lines = [x.rstrip('\n') for x in open(f, encoding='utf8', errors='replace') if '| errors: ' in x]
    bad = [x for x in lines if not re.search(r'(?<!\d)0 FAIL', x.split('| errors:')[0]) or not re.search(r'errors: 0\b', x)]
    wrong += len(bad)
    print(f'{f}: {len(lines)} groups, {len(bad)} failed')
    for x in bad:
        print('  ', x[:400])
sys.exit(1 if wrong else 0)
