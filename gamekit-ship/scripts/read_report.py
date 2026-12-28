"""Reads a report a player sent (key F8): python -I tools/read_report.py report.zip [OUT_FOLDER]   (default out/report)
The zip comes from somebody else: only names we know, only small files, nothing is run."""
import os
import sys
import zipfile
sys.stdout.reconfigure(encoding='utf-8')
KNOWN, MOST = {'state.txt': 1, 'diary.txt': 2, 'picture.jpg': 20, 'game.save': 20, 'settings.cfg': 1}, 1 << 20
src, to = sys.argv[1], sys.argv[2] if len(sys.argv) > 2 else os.path.join('out', 'report')
os.makedirs(to, exist_ok=True)
with zipfile.ZipFile(src) as z:
    for i in z.infolist():
        if i.filename not in KNOWN or i.file_size > KNOWN[i.filename] * MOST:
            print('left out:', repr(i.filename[:60]), i.file_size)
            continue
        b = z.read(i)
        open(os.path.join(to, i.filename), 'wb').write(b)
        if i.filename.endswith('.txt'):
            t = b.decode('utf8', 'replace').split('\n')
            print(f'--- {i.filename}')
            print('\n'.join(t if i.filename == 'state.txt' else t[-40:]))
print(f'files in {to}: look at picture.jpg. To play this save: copy game.save into an empty folder as\n  FOLDER/Godot/app_userdata/<slug>/game.save   and start the game with APPDATA=FOLDER (never into the real one)')
