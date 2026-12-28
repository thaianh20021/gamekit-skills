"""Makes a new game project that runs from the first minute: python new_game.py FOLDER "Title" [--slug name] [--lang vi] [--no-build]

Copies the template, puts the tools of all gamekit skills into tools/, draws the figures, makes the sounds, imports, and runs every test.
--lang vi: the sentences in the code are Vietnamese and English is the translation (write the source in the language the owner reads)."""
import argparse
import json
import re
import shutil
import subprocess
import sys
import unicodedata
from pathlib import Path

sys.stdout.reconfigure(encoding='utf-8', line_buffering=True)
SKILLS = Path(__file__).resolve().parents[2]
TEMPLATE = Path(__file__).resolve().parents[1] / 'assets' / 'template'
TOOLS = ['gamekit-test', 'gamekit-figures', 'gamekit-art', 'gamekit-sound', 'gamekit-balance', 'gamekit-text', 'gamekit-ship']
TEXT = {'.gd', '.md', '.sh', '.godot', '.cfg', '.json', '.py', '.tscn', '.gdshader', ''}


def bash():
    """On Windows plain `bash` may be the one of WSL, which cannot see Godot: take the one of Git."""
    git = shutil.which('git')
    for p in ([Path(git).parents[1] / 'bin' / 'bash.exe', Path(git).parents[2] / 'bin' / 'bash.exe'] if git else []):
        if p.exists():
            return str(p)
    return shutil.which('bash') or 'bash'


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument('folder')
    a.add_argument('title')
    a.add_argument('--slug', help='name of the exe and the save folder, never changed later')
    a.add_argument('--lang', default='en', choices=['en', 'vi'])
    a.add_argument('--no-build', action='store_true', help='only the files')
    o = a.parse_args()
    to = Path(o.folder).resolve()
    if to.exists() and any(to.iterdir()):
        sys.exit(f'{to} is not empty: choose a new folder')
    plain = unicodedata.normalize('NFD', o.title.replace('đ', 'd').replace('Đ', 'D')).encode('ascii', 'ignore').decode()
    slug = o.slug or re.sub(r'[^A-Za-z0-9]+', '', plain.title()) or 'Game'
    shutil.copytree(TEMPLATE, to, dirs_exist_ok=True, ignore=shutil.ignore_patterns('.godot', '__pycache__', '*.uid', '*.import'))
    for s in TOOLS:
        src = SKILLS / s / 'scripts'
        if src.is_dir():
            shutil.copytree(src, to / 'tools', dirs_exist_ok=True, ignore=shutil.ignore_patterns('__pycache__'))
        else:
            print(f'note: skill {s} is not installed beside this one, its tools are left out')
    for p in to.rglob('*'):
        if p.is_file() and p.suffix in TEXT:
            t = p.read_text(encoding='utf8')
            n = t.replace('@TITLE@', o.title).replace('@SLUG@', slug).replace('@LANG@', o.lang)
            if n != t:
                p.write_text(n, encoding='utf8', newline='\n')
    if o.lang != 'en':      # turn source and translation round
        table = to / 'data' / f'lang_{o.lang}.json'
        d = json.loads(table.read_text(encoding='utf8'))
        for p in list((to / 'src').glob('*.gd')) + [to / 'data' / 'foes.json']:
            t = p.read_text(encoding='utf8')
            for en, other in d.items():
                t = t.replace(f'"{en}"', f'"{other}"')
            p.write_text(t, encoding='utf8', newline='\n')
        (to / 'data' / 'lang_en.json').write_text(json.dumps({v: k for k, v in d.items()}, ensure_ascii=False, indent=0), encoding='utf8')
        table.unlink()
    print('files:', to)
    if o.no_build:
        return
    py = sys.executable
    print('drawing the figures, making the sounds (about a minute)...')
    jobs = [subprocess.Popen([py, '-X', 'utf8', *c], cwd=to) for c in (['tools/figures/cast.py', 'build', 'all'], ['tools/sound/sounds.py'], ['tools/sound/music.py'])]
    if any([j.wait() for j in jobs]):
        sys.exit('a generator failed, see above (needs: pip install numpy scipy pillow)')
    sh = bash()
    subprocess.run([sh, 'run.sh', 'import'], cwd=to)
    print('running every test...')
    subprocess.run([sh, 'tools/run_all.sh'], cwd=to)
    r = subprocess.run([py, '-X', 'utf8', 'tools/failed.py', 'out/all.txt'], cwd=to).returncode
    print('READY. Next: bash run.sh shot   (look at out/shots), bash run.sh play, then DIRECTION.md' if r == 0 else 'NOT READY: see the lines above')
    sys.exit(r)


if __name__ == '__main__':
    main()
