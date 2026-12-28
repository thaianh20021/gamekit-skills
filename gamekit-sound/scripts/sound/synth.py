"""synth.py: bricks for sounds made from numbers (44.1 kHz). Everything returns a numpy array; layer() mixes, save() writes.
A blow = a thump (weight) + a crack (surface) + a tail (place). One sine wave with a decay always sounds like a toy: use two or three bricks."""
import os
import shutil
import subprocess
import tempfile
import zlib
import numpy as np
from scipy import signal
from scipy.io import wavfile

SR = 44100
rng = np.random.default_rng(1)


def seed(name):
    """The same name gives the same sound every time."""
    global rng
    rng = np.random.default_rng(zlib.crc32(name.encode()))


def tt(d):
    return np.arange(int(round(d * SR))) / SR


def env(d, attack, fall, hold=0.):
    """Attack, hold, then an exponential fall; the last 8 ms go to zero (no click)."""
    t = tt(d)
    e = np.minimum(t / max(attack, 1e-4), 1.) * np.exp(-np.maximum(t - attack - hold, 0) / fall)
    k = min(int(.008 * SR), len(e))
    e[-k:] *= np.linspace(1, 0, k)
    return e


def swell(d, peak=.45, sharp=2.):
    """Rises and falls: something passing by. peak = where the top is, 0..1."""
    x = np.linspace(0, 1, len(tt(d)))
    return np.sin(np.where(x < peak, x / peak, (1 - x) / (1 - peak)) * np.pi / 2) ** sharp


def noise(d, lo, hi, tilt=0.):
    """Noise between lo and hi Hz. It is made on a circle, so a loop of it has no joint. tilt < 0 = darker."""
    n = len(tt(d))
    f = np.fft.rfftfreq(n, 1 / SR)
    g = 1 / (1 + (lo / np.maximum(f, 1)) ** 6) / (1 + (f / hi) ** 6)
    x = np.fft.irfft(np.fft.rfft(rng.standard_normal(n)) * np.sqrt(g) * np.maximum(f / 1000, .02) ** tilt, n)
    return x / (np.sqrt(np.mean(x ** 2)) + 1e-9) * .3


def sweep(d, curve, width=.5):
    """Noise whose centre moves along curve (Hz over the length): blades through air, wind, fire catching."""
    n = len(tt(d))
    f, t, z = signal.stft(rng.standard_normal(n + 1024), SR, nperseg=512, noverlap=384)
    c = np.exp(np.interp(np.linspace(0, 1, len(t)), np.linspace(0, 1, len(curve)), np.log(curve)))
    z *= np.exp(-.5 * (np.log2(np.maximum(f, 20)[:, None] / c[None, :]) / width) ** 2)
    x = signal.istft(z, SR, nperseg=512, noverlap=384)[1][:n]
    return x / (np.sqrt(np.mean(x ** 2)) + 1e-9) * .3


def ring(d, freqs, amps, falls):
    """Struck metal, wood, glass: every partial falls at its own speed. Metal: partials like 1, 2.76, 5.4; wood falls fast."""
    t = tt(d)
    x = sum(a * np.exp(-t / k) * np.sin(2 * np.pi * f * t + rng.uniform(0, 6.28)) for f, a, k in zip(freqs, amps, falls))
    k = int(.01 * SR)
    x[:44] *= np.linspace(0, 1, 44)
    x[-k:] *= np.linspace(1, 0, k)
    return x


def thump(d, f0, f1, fall, bend=.04):
    """A drum skin or a body: the pitch drops from f0 to f1."""
    t = tt(d)
    return np.sin(2 * np.pi * np.cumsum(f1 + (f0 - f1) * np.exp(-t / bend)) / SR) * env(d, .002, fall)


def layer(*parts, d=None):
    """(start in s, loudness, sound), ... -> one sound."""
    n = int(d * SR) if d else max(int(a * SR) + len(x) for a, _, x in parts)
    out = np.zeros(n)
    for a, g, x in parts:
        i = int(a * SR)
        x = x[:max(0, n - i)]
        out[i:i + len(x)] += g * x
    return out


def low(x, f):
    return signal.sosfilt(signal.butter(2, f, 'low', fs=SR, output='sos'), x)


def high(x, f):
    return signal.sosfilt(signal.butter(2, f, 'high', fs=SR, output='sos'), x)


def room(x, tail=.35, wet=.18):
    """A little place around a dry sound."""
    h = noise(tail, 200, 5000, -.4) * np.exp(-tt(tail) / (tail / 4))
    y = signal.fftconvolve(np.concatenate([x, np.zeros(len(h))]), h / np.sqrt((h ** 2).sum()))[:len(x) + len(h)]
    out = np.concatenate([x, np.zeros(len(h))]) + wet * y
    k = int(.05 * SR)
    out[-k:] *= np.linspace(1, 0, k)
    return out


def save(path, x, peak=-3.):
    """peak in dB. Name.wav, or .ogg when ffmpeg is there and the path says so."""
    x = np.asarray(x, float)
    x = x / (np.abs(x).max() + 1e-9) * 10 ** (peak / 20)
    os.makedirs(os.path.dirname(path) or '.', exist_ok=True)
    pcm = (x * 32767).astype('int16')
    if path.endswith('.ogg'):
        if not shutil.which('ffmpeg'):
            return wavfile.write(path[:-4] + '.wav', SR, pcm)
        with tempfile.TemporaryDirectory() as t:
            wavfile.write(f'{t}/a.wav', SR, pcm)
            subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', f'{t}/a.wav', '-c:a', 'libvorbis', '-q:a', '5', path], check=True)
    else:
        wavfile.write(path, SR, pcm)
