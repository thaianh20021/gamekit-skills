"""python tools/zip_build.py FOLDER NAME OUT.zip    everything of FOLDER under NAME/ in one zip, read back once to be sure"""
import os
import sys
import zipfile
folder, name, out = sys.argv[1:4]
with zipfile.ZipFile(out, 'w', zipfile.ZIP_DEFLATED, compresslevel=6) as z:
    for f in sorted(x for x in os.listdir(folder) if not x.startswith('.')):
        z.write(os.path.join(folder, f), f'{name}/{f}')
with zipfile.ZipFile(out) as z:
    wrong = z.testzip()
    print('ok   zip:' if wrong is None else 'FAIL zip:', ', '.join(z.namelist()))
sys.exit(1 if wrong else 0)
