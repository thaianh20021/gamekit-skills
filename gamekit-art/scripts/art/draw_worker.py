"""Runs ON THE MACHINE WITH THE GPU (started by lab.sh): draws the pictures of the job files in q/ into out/JOB/.
One line a picture: id <tab> reference pictures in in/ (a,b or -) <tab> WxH <tab> seed <tab> prompt
Built for a card that others use too: the text part of the model stays on the processor, the picture part takes at most GAMEKIT_GB (default 10) and it leaves after
25 minutes without work. Several workers (one a card) share the queue: a job is taken by renaming its file. Written for FLUX.2 klein (4 steps); another model of
diffusers needs only load() and draw() changed."""
import glob
import os
import time

import torch
from PIL import Image

MODEL = os.environ.get('GAMEKIT_MODEL', 'black-forest-labs/FLUX.2-klein-4B')      # a name of the hub or a folder
GB = float(os.environ.get('GAMEKIT_GB', '10'))
STEPS = int(os.environ.get('GAMEKIT_STEPS', '4'))
for d in ('in', 'q', 'run', 'done', 'out'):
    os.makedirs(d, exist_ok=True)
free, total = torch.cuda.mem_get_info(0)
if free / 2 ** 30 < GB + 1:
    raise SystemExit(f'only {free / 2 ** 30:.0f} GB of this card are free, {GB:.0f} are needed: somebody else is working here, leaving')
torch.cuda.set_per_process_memory_fraction(GB * 2 ** 30 / total, 0)


def load():
    from diffusers import Flux2KleinPipeline as P
    kind = torch.bfloat16
    return P.from_pretrained(MODEL, torch_dtype=kind, transformer=None, vae=None), P.from_pretrained(MODEL, torch_dtype=kind, text_encoder=None, tokenizer=None).to('cuda')


reader, painter = load()
painter.set_progress_bar_config(disable=True)
known = {}


def draw(text, size, seed, refs):
    if text not in known:
        with torch.no_grad():
            known[text] = reader.encode_prompt(prompt=text, device='cpu')[0]
    more = {'image': [Image.open('in/' + r).convert('RGB') for r in refs]} if refs else {}
    return painter(prompt_embeds=known[text].to('cuda'), width=size[0], height=size[1], num_inference_steps=STEPS, guidance_scale=1.0, generator=torch.Generator('cuda').manual_seed(seed), **more).images[0]


print('ready', flush=True)
last = time.time()
while time.time() - last < 1500:
    todo = sorted(glob.glob('q/*.tsv'))
    if not todo:
        time.sleep(1)
        continue
    name = os.path.basename(todo[0])[:-4]
    mine = f'run/{name}.tsv'
    try:
        os.rename(todo[0], mine)
    except FileNotFoundError:
        continue            # another worker was faster
    folder = 'out/' + name.split('~')[0]
    os.makedirs(folder, exist_ok=True)
    for line in open(mine, encoding='utf8'):
        o = line.rstrip('\n').split('\t')
        if len(o) != 5:
            if line.strip():
                print(name, 'BAD line, 5 fields wanted:', line[:80], flush=True)
            continue
        t = time.time()
        try:
            draw(o[4], tuple(map(int, o[2].split('x'))), int(o[3]), [] if o[1] == '-' else [os.path.basename(r) for r in o[1].split(',')]).save(f'{folder}/{os.path.basename(o[0])}.png')
            print(name, o[0], 'ok', round(time.time() - t, 1), 's', flush=True)
        except Exception as e:
            print(name, o[0], 'BAD', repr(e)[:300], flush=True)
            torch.cuda.empty_cache()
    os.replace(mine, f'done/{name}.tsv')
    print(name, 'END', flush=True)
    last = time.time()
print('nothing to do, leaving', flush=True)
