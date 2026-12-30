# Draws the lowest strip of layer 43 of the shared sheet: "keep" cells for the forester's camps (spruce boughs, log walls, moss roof, striped
# tent, log fence, paving). Run after the script for the keeps and before make_watercolour.py; everything above y = 416 stays as it is.
# Cell positions match kit/camp_parts.gd. Needs Pillow + numpy.   python3 tools/make_camp_layers.py [PREVIEW.png]
import os, math, random, sys
import numpy as np
from PIL import Image, ImageDraw
HERE = os.path.dirname(os.path.abspath(__file__)); SHEET = HERE + '/../../../assets/buildings/surfaces.png'
S, Q = 512, 4; INK = (58, 38, 30); random.seed(233)
def mul(c, f): return tuple(max(0, min(255, int(v * f))) for v in c[:3])
class Cell:
    def __init__(s, x, y, w, h): s.x, s.y, s.w, s.h = x, y, w, h; s.im = Image.new('RGBA', (w * Q, h * Q)); s.d = ImageDraw.Draw(s.im)
    def poly(s, p, c, o=INK, t=1.6):
        p = [(a * Q, b * Q) for a, b in p]
        if c: s.d.polygon(p, fill=c)
        if o: s.d.line(p + [p[0], p[1]], fill=o, width=int(t * Q), joint='curve')
    def rect(s, x0, y0, x1, y1, c, o=INK, t=1.6): s.poly([(x0, y0), (x1, y0), (x1, y1), (x0, y1)], c, o, t)
    def line(s, p, c, t): s.d.line([(a * Q, b * Q) for a, b in p], fill=c, width=max(1, int(t * Q)), joint='curve')
    def disc(s, x, y, r, c, o=INK, t=1.2): s.d.ellipse([(x - r) * Q, (y - r) * Q, (x + r) * Q, (y + r) * Q], fill=c, outline=o, width=int(t * Q))
    def done(s): page.paste(s.im.resize((s.w, s.h), Image.LANCZOS), (s.x, s.y))
def beam(c, p, col, w=8): c.line(p, INK, w + 2.8); c.line(p, col, w); c.line([(a - w * .1, b - w * .22) for a, b in p], mul(col, 1.18), w * .2)
WOOD = (150, 104, 66); CUT = (222, 180, 122); page = Image.new('RGBA', (S, S))
c = Cell(0, 416, 96, 96)                                            # one side of a skirt of spruce boughs: tip above, ragged below
c.rect(-3, -3, 99, 74, (62, 92, 62), None)
for x in range(-4, 104, 9): d = random.uniform(80, 95); c.poly([(x - 8, 66), (x + 8, 66), (x + random.uniform(-2, 2), d)], (62, 92, 62), None)
for r in range(9):
    y = 4 + r * 9.4
    for x in np.arange(-6 + 6 * (r % 2), 104, 12):
        g = mul(random.choice([(92, 124, 72), (78, 112, 72), (112, 138, 76)]), random.uniform(.86, 1.12)); dx = (x - 48) * .16; tip = (x + dx + random.uniform(-2, 2), min(94, y + 13 + random.uniform(0, 5)))
        c.poly([(x - 6, y), (x + 5, y - 2), tip], g, None); c.line([(x - 5, y + 2), tip], (46, 70, 54), 1.1); c.line([(x + 1, y), (tip[0] + 1, tip[1] - 4)], mul(g, 1.22), 1.3)
c.done()
c = Cell(96, 416, 96, 64); c.rect(-3, -3, 99, 67, (80, 54, 38), None)      # wall of logs
for k in range(6): y = k * 10.7; g = mul(WOOD, random.uniform(.92, 1.1)); c.rect(-3, y + .7, 99, y + 10.2, g, INK, 1); c.line([(-3, y + 3), (99, y + 3)], mul(g, 1.22), 1.8); [c.line([(x, y + 6), (x + random.uniform(8, 20), y + 6.5)], mul(g, .72), 1) for x in np.arange(random.uniform(0, 20), 96, 30)]
c.done()
c = Cell(192, 416, 128, 64); c.rect(-3, -3, 131, 67, (112, 124, 64), None)      # roof of moss and turf
for _ in range(420): x, y = random.uniform(-2, 130), random.uniform(-2, 66); g = mul(random.choice([(128, 142, 70), (108, 126, 62), (146, 150, 78), (92, 110, 60), (154, 122, 72)]), random.uniform(.88, 1.1)); a = random.uniform(.9, 2.2); l = random.uniform(3, 7); c.poly([(x - 1.8, y), (x + 1.8, y), (x + l * math.cos(a), y + l * math.sin(a))], g, mul(g, .72), .6)
c.done()
c = Cell(320, 416, 64, 64)                                          # striped sailcloth
for k in range(4): c.rect(16 * k - (3 if k == 0 else 0), -3, 16 * k + (19 if k == 3 else 16), 67, (184, 70, 62) if k % 2 else (226, 178, 98), None); [c.line([(16 * k + q, 0), (16 * k + q + random.uniform(-3, 3), 64)], mul((184, 70, 62) if k % 2 else (226, 178, 98), .86), 1.6) for q in (4, 11)]
c.done()
c = Cell(384, 416, 32, 64)                                          # ends of logs where two walls cross
for k in range(6): c.disc(16 + (1.5 if k % 2 else -1.5), 5.4 + 10.6 * k, 5.3, None, INK, 1); c.d.ellipse([(4) * Q, (10.6 * k + .4) * Q, (28) * Q, (10.6 * k + 10.4) * Q], fill=CUT, outline=INK, width=5); c.d.ellipse([(9) * Q, (10.6 * k + 2.7) * Q, (23) * Q, (10.6 * k + 8.1) * Q], outline=mul(CUT, .7), width=4)
c.done()
c = Cell(416, 416, 96, 96); c.rect(-3, -3, 99, 99, (150, 138, 104), None)      # paving in rings
for r0, r1, n in ((14, 25, 8), (26, 36, 12), (37, 47, 16)):
    for k in range(n):
        a, b = 2 * math.pi * (k + .06) / n, 2 * math.pi * (k + .94) / n; p = [(48 + r * math.cos(t), 48 + r * math.sin(t)) for r, t in ((r0, a), (r0, b), (r1, b), (r1, (a + b) / 2), (r1, a))]; c.poly(p, mul((184, 180, 170), random.uniform(.86, 1.1)), (96, 88, 78), 1.1)
c.disc(48, 48, 13, (92, 78, 66), None); c.done()
c = Cell(96, 480, 96, 32)                                           # fence of poles
for k in range(4): y = 1 + 7.8 * k; g = mul(WOOD, random.uniform(.9, 1.08)); c.rect(-3, y, 99, y + 6.4, g, INK, 1.1); c.line([(-3, y + 2), (99, y + 2)], mul(g, 1.2), 1.3)
c.done()
a = np.array(page).astype(float); rgb = a[..., :3]; known = a[..., 3] > 128
for _ in range(24):
    acc = np.zeros_like(rgb); n = np.zeros(known.shape)
    for ax, s in ((0, 1), (0, -1), (1, 1), (1, -1)): k = np.roll(known, s, ax); acc += np.roll(rgb, s, ax) * k[..., None]; n += k
    new = ~known & (n > 0); rgb[new] = acc[new] / n[new][:, None]; known |= new
sheet = Image.open(SHEET).convert('RGBA'); sheet.paste(Image.fromarray(a.astype('uint8')).crop((0, 416, S, S)), (3 * S, 8 * S + 416)); sheet.save(SHEET)
if len(sys.argv) > 1: o = Image.new('RGBA', (S, S), (120, 160, 90, 255)); o.alpha_composite(page); o.convert('RGB').crop((0, 416, S, S)).resize((1536, 288)).save(sys.argv[1])
