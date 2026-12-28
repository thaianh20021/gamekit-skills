"""Puts the gamekit skills where Claude Code finds them: python install.py [--to FOLDER] [--check]
Standard folder: ~/.claude/skills. Replaces only folders of this set; a skill of the same name that is not ours stops it. --check only looks."""
import argparse
import re
import shutil
import sys
from pathlib import Path

sys.stdout.reconfigure(encoding='utf-8')
HERE = Path(__file__).resolve().parent
SKIP = shutil.ignore_patterns('__pycache__', '.godot', '*.uid', '*.import')


def ours(folder):
    p = folder / 'SKILL.md'
    return p.exists() and ('Part of the gamekit set' in p.read_text(encoding='utf8') or folder.name == 'gamekit' and '# gamekit: making a game together' in p.read_text(encoding='utf8'))


def wrong(folder):
    """What Claude would stumble over: head of SKILL.md, files that are named but not there."""
    t = (folder / 'SKILL.md').read_text(encoding='utf8')
    m = re.match(r'---\nname: ([a-z0-9-]+)\ndescription: ([^\n]+)\n---\n', t)
    out = [] if m else ['the head of SKILL.md is not name + description']
    if m and m[1] != folder.name:
        out.append(f'name {m[1]} is not the folder name')
    if m and (len(m[2]) > 1024 or '<' in m[2] or '>' in m[2] or ': ' in m[2]):
        out.append(f'description: at most 1024 signs (now {len(m[2])}), no < > and no ": "')
    if t.count('\n') > 500:
        out.append('SKILL.md is longer than 500 lines')
    pages = [folder / 'SKILL.md', *(folder / 'references').glob('*.md')]
    for p in pages:
        for r in re.findall(r'`((?:gamekit[a-z-]*/)?references/[\w-]+\.md)`', p.read_text(encoding='utf8')):
            at = HERE / r if r.startswith('gamekit') else folder / r
            if not at.exists():
                out.append(f'{p.name} names {r}, which is not there')
    for p in (folder / 'references').glob('*.md') if (folder / 'references').exists() else []:
        if not any(p.name in q.read_text(encoding='utf8') for q in pages if q != p):
            out.append(f'references/{p.name} is named nowhere')
    return out


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument('--to', default=str(Path.home() / '.claude' / 'skills'))
    a.add_argument('--check', action='store_true')
    o = a.parse_args()
    to, skills = Path(o.to), sorted(p for p in HERE.iterdir() if p.is_dir() and p.name.startswith('gamekit'))
    bad = [f'{s.name}: {w}' for s in skills for w in wrong(s)]
    bad += [f'{to / s.name} is there already and not from this set: rename one of them' for s in skills if (to / s.name).exists() and not ours(to / s.name)]
    print('\n'.join('WRONG ' + b for b in bad) or f'{len(skills)} skills in order')
    if bad or o.check:
        sys.exit(1 if bad else 0)
    to.mkdir(parents=True, exist_ok=True)
    for s in skills:
        new, old = to / f'.{s.name}.new', to / f'.{s.name}.old'
        for p in (new, old):
            shutil.rmtree(p, ignore_errors=True)
        shutil.copytree(s, new, ignore=SKIP)
        if (to / s.name).exists():
            (to / s.name).rename(old)
        new.rename(to / s.name)
        shutil.rmtree(old, ignore_errors=True)
        print('installed', to / s.name)
    print('A new Claude session finds them by itself; in one that runs already they show up after a restart.')


if __name__ == '__main__':
    main()
