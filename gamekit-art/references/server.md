# Drawing on a machine of your own

## Once
1. `bash tools/art/lab.sh setup` writes `~/.gamekit/lab.env`. The owner fills it in: `LAB_SSH` (with a key file; it must work without a password), `LAB_DIR`, `LAB_PY`, `LAB_GPUS`, `LAB_GB`, `LAB_MODEL`. It never goes into the project folder or a chat.
   Model already on the machine? Give its folder in `LAB_MODEL`, or it is downloaded again. Extra packages in a folder of their own: `LAB_PY="env PYTHONPATH=/home/ME/extra /home/ME/env/bin/python"` (whole paths).
2. On that machine: Python with `torch diffusers transformers accelerate pillow`, and the model. Installing and downloading there (a model has 10 to 20 GB): say size and place, wait for the owner's yes.
3. `bash tools/art/lab.sh look` shows the cards and who uses them.

## Every time
```bash
bash tools/art/lab.sh start                     # one worker a card; loading takes one to three minutes
bash tools/art/lab.sh put ref/fox.png           # only for jobs that look at a picture
bash tools/art/lab.sh job props1 < props1.tsv   # waits, then the pictures lie in out/draw/props1/
```
A line of the job: `id <tab> - or fox.png,coat.png <tab> 512x640 <tab> 11 <tab> prompt`. Write the file with a small script, prompts from one style sentence and a list.
Tried on two free cards: start, load and six pictures in 35 seconds; a third card that was full was left alone (`card1.log` says so) and its share went to the others.
FLUX.2 klein needs about two seconds a picture and 8 GB when its text part stays on the processor (the worker does that).
Longer than the waiting time (`WAIT=280` seconds)? Do not send it again: fetch it later with the same job name and an empty input (`< /dev/null`).
The worker leaves by itself after 25 minutes without work.

## Manners
Other people's work runs there too.
- Only the cards the owner named, only the free room: the worker takes at most `LAB_GB` and does not start when less is free.
- Never stop or slow down a process you did not start. `lab.sh stop` stops only the workers of this tool.
- Nothing is installed for the whole machine, no settings changed, no files outside `LAB_DIR`.
- When the machine does not answer, tell the owner and go on with work that needs no drawings. Do not try passwords, other ports or their VPN.
