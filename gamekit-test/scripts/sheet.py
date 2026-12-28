"""Many pictures on one sheet, so they can be looked at in one go: python tools/sheet.py OUT.jpg COLUMNS WIDTH files..."""
import sys
from PIL import Image
if len(sys.argv) < 5:
    sys.exit(__doc__)
out, cols, width = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
l = [Image.open(f).convert('RGB') for f in sys.argv[4:]]
l = [i.resize((width, i.height * width // i.width), Image.LANCZOS) for i in l]
h = max(i.height for i in l)
s = Image.new('RGB', (cols * width, -(-len(l) // cols) * h))
for k, i in enumerate(l):
    s.paste(i, (k % cols * width, k // cols * h))
s.save(out, quality=90)
print(out, s.size)
