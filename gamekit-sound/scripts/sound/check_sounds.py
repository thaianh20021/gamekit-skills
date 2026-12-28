"""check_sounds.py: measures every file, because nobody here can simply listen. python tools/sound/check_sounds.py   ends with "N FAIL"
Loud enough and not clipped, no click at the ends, not shrill, a loop that begins as loud as it ends."""
import glob
import os
import shutil
import subprocess
import sys
import numpy as np
from scipy.io import wavfile
SR, bad = 44100, 0
FOLDER = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'assets', 'sfx')


def read(p):
    if p.endswith('.wav'):
        r, x = wavfile.read(p)
        return (x if x.ndim == 1 else x.mean(1)) / 32768
    raw = subprocess.run(['ffmpeg', '-v', 'error', '-i', p, '-f', 'f32le', '-ac', '1', '-ar', str(SR), '-'], capture_output=True, check=True).stdout
    return np.frombuffer(raw, np.float32).astype(float)


db = lambda x: 20 * np.log10(np.sqrt(np.mean(x ** 2)) + 1e-9)
for p in sorted(glob.glob(FOLDER + '/*.wav') + (glob.glob(FOLDER + '/*.ogg') if shutil.which('ffmpeg') else [])):
    x, name = read(p), os.path.basename(p)
    f, q = np.fft.rfftfreq(len(x), 1 / SR), np.abs(np.fft.rfft(x)) ** 2
    shrill, peak, why = q[f > 5000].sum() / q.sum(), np.abs(x).max(), []
    if peak > .995: why.append('clipped')
    if peak < .1: why.append('too quiet')
    if shrill > .45: why.append(f'shrill: {shrill * 100:.0f} % over 5 kHz')
    if name.startswith('music'):
        if db(x[:SR]) - db(x[-SR:]) > 5: why.append('begins again much louder than it ends')
        if abs(x[0] - x[-1]) > np.percentile(np.abs(np.diff(x)), 99.9) * 1.5: why.append('a click at the joint')
    elif abs(x[0]) > .05 or abs(x[-1]) > .02: why.append('a click at the ends')
    bad += bool(why)
    print('FAIL' if why else 'ok  ', f'{name:18} {len(x) / SR:6.2f} s  peak {20 * np.log10(peak + 1e-9):5.1f}  mean {db(x):6.1f} dB  centre {np.sum(f * q) / q.sum():6.0f} Hz', '; '.join(why))
print(bad, 'FAIL')
sys.exit(1 if bad else 0)
