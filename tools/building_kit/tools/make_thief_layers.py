# Draws the last free corners of layer 43 of the shared sheet: "keep" cells for the thieves' houses (cracked plaster, boarded windows and
# door, holes in a roof, moss, carved railing). Run after the scripts for the keeps and camps and before make_watercolour.py.
# Cell positions match kit/thief_parts.gd. Needs Pillow + numpy.   python3 tools/make_thief_layers.py [PREVIEW.png]
import os, math, random, sys
import numpy as np
from PIL import Image, ImageDraw
HERE = os.path.dirname(os.path.abspath(__file__)); SHEET = HERE + '/../../../assets/buildings/surfaces.png'
S, Q = 512, 4; INK = (58, 38, 30); random.seed(263)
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
WOOD = (142, 106, 74); STONE = (164, 160, 150); page = Image.new('RGBA', (S, S))
def board(c, x0, y0, x1, y1, t): g = mul(WOOD, random.uniform(.95, 1.2)); n = math.hypot(x1 - x0, y1 - y0); dx, dy = -(y1 - y0) / n * t / 2, (x1 - x0) / n * t / 2; c.poly([(x0 + dx, y0 + dy), (x1 + dx, y1 + dy), (x1 - dx, y1 - dy), (x0 - dx, y0 - dy)], g, INK, 1.1); c.line([(x0 + 2, y0), (x1 - 2, y1)], mul(g, .78), .8); [c.disc(x, y, .8, INK, None) for x, y in ((x0 + (x1 - x0) * .08, y0 + (y1 - y0) * .08), (x0 + (x1 - x0) * .92, y0 + (y1 - y0) * .92))]
def crack(c, x, y, n):
    p = [(x, y)]
    for _ in range(n): p.append((p[-1][0] + random.uniform(-3, 3), p[-1][1] + random.uniform(2, 5)))
    c.line(p, (128, 104, 80), .9)
c = Cell(392, 256, 120, 64); c.rect(-3, -3, 123, 67, (228, 214, 186), None)      # cracked plaster, bricks bare at the foot
for _ in range(26): x, y, r = random.uniform(0, 120), random.uniform(0, 64), random.uniform(3, 9); c.d.ellipse([(x - r) * Q, (y - r * .6) * Q, (x + r) * Q, (y + r * .6) * Q], fill=mul((228, 214, 186), random.uniform(.90, 1.04)))
for x in range(4, 120, 9): c.line([(x, 0), (x + random.uniform(-1, 1), random.uniform(4, 16))], (196, 176, 146), 1.6)
for pts, box in (([(-3, 67), (-3, 34), (5, 38), (9, 47), (17, 50), (22, 58), (30, 61), (31, 67)], (0, 34, 32, 64)), ([(123, 67), (123, 28), (114, 33), (110, 44), (100, 48), (96, 58), (86, 61), (84, 67)], (84, 28, 120, 64))):
    m = Image.new('L', c.im.size); ImageDraw.Draw(m).polygon([(a * Q, b * Q) for a, b in pts], fill=255); b_ = Image.new('RGBA', c.im.size, (112, 74, 60, 255)); d = ImageDraw.Draw(b_)
    for r in range(17): [d.rectangle([(x + 5 * (r % 2)) * Q, (4 * r + .5) * Q, (x + 5 * (r % 2) + 9.2) * Q, (4 * r + 3.6) * Q], fill=mul((178, 106, 80), random.uniform(.86, 1.12))) for x in range(-10, 124, 10)]
    c.im.paste(b_, (0, 0), m); c.d = ImageDraw.Draw(c.im); c.line(pts[1:-1], (120, 92, 70), 1.2)
[crack(c, x, random.uniform(2, 30), 6) for x in (22, 41, 58, 77, 97)]; c.done()
c = Cell(392, 322, 40, 58)                                         # boarded window in a stone arch
c.poly([(2, 52), (2, 20)] + [(20 - 18 * math.cos(math.pi * k / 10), 20 - 18 * math.sin(math.pi * k / 10)) for k in range(11)] + [(38, 52)], STONE, INK, 1.2)
c.poly([(8, 52), (8, 20)] + [(20 - 12 * math.cos(math.pi * k / 10), 20 - 12 * math.sin(math.pi * k / 10)) for k in range(11)] + [(32, 52)], (112, 76, 52), INK, 1); [c.line([(x, 10), (x, 52)], INK, .8) for x in (14, 20, 26)]
[c.line([(20 - 12 * math.cos(a), 20 - 12 * math.sin(a)), (20 - 18 * math.cos(a), 20 - 18 * math.sin(a))], INK, .8) for a in (.5, 1, 1.57, 2.1, 2.6)]; [c.line([(x, y), (x + 6, y)], INK, .8) for y in (28, 36, 44) for x in (2, 32)]
c.rect(0, 51, 40, 57, mul(STONE, 1.12), INK, 1); board(c, 1, 21, 39, 26, 6.5); board(c, 1, 41, 39, 38, 6.5); c.done()
c = Cell(434, 322, 32, 50); c.rect(2, 2, 30, 48, WOOD, INK, 1.2); c.rect(6, 6, 26, 44, (46, 38, 40), INK, 1); [c.line([(x, 6), (x, 44)], (96, 76, 58), 1.4) for x in (12.6, 19.3)]      # boarded square window
board(c, 0, 10, 32, 8, 6); board(c, 2, 34, 30, 17, 6); board(c, 0, 24, 31, 27, 5); board(c, 0, 41, 32, 39, 6); c.done()
c = Cell(468, 322, 44, 76)                                         # boarded door in a stone arch
c.poly([(1, 76), (1, 23)] + [(22 - 21 * math.cos(math.pi * k / 10), 23 - 21 * math.sin(math.pi * k / 10)) for k in range(11)] + [(43, 76)], STONE, INK, 1.2)
[c.line([(22 - 14 * math.cos(a), 23 - 14 * math.sin(a)), (22 - 21 * math.cos(a), 23 - 21 * math.sin(a))], INK, .8) for a in (.4, .9, 1.35, 1.8, 2.25, 2.7)]; [c.line([(x, y), (x + 7, y)], INK, .8) for y in (32, 42, 53, 64) for x in (1, 36)]
c.poly([(8, 76), (8, 23)] + [(22 - 14 * math.cos(math.pi * k / 10), 23 - 14 * math.sin(math.pi * k / 10)) for k in range(11)] + [(36, 76)], (126, 84, 56), INK, 1); [c.line([(x, 12), (x, 76)], INK, .8) for x in (15, 22, 29)]
board(c, 7, 30, 37, 27, 6); board(c, 9, 62, 35, 36, 6); board(c, 7, 68, 37, 69, 6); c.disc(33, 48, 2, None, (60, 60, 66), 1.2); c.done()
for x, w in ((0, 60), (64, 52)):                                   # holes in a roof, laths showing
    c = Cell(x, 374, w, 38); p = [(3, 12), (w * .3, 9), (w * .34, 2), (w * .72, 3), (w * .75, 12), (w - 3, 14), (w - 4, 27), (w * .66, 28), (w * .62, 36), (w * .22, 35), (w * .2, 25), (2, 24)]; c.poly(p, (38, 30, 32), INK, 1.4)
    m = Image.new('L', c.im.size); ImageDraw.Draw(m).polygon([(a * Q, b * Q) for a, b in p], fill=255); b_ = c.im.copy(); d = ImageDraw.Draw(b_); [d.line([(0, y * Q), (w * Q, (y - 1) * Q)], fill=(116, 82, 58), width=9) for y in (12, 24)]; d.line([(w * .45 * Q, 0), (w * .5 * Q, 38 * Q)], fill=(136, 98, 68), width=12); c.im.paste(b_, (0, 0), m); c.done()
c = Cell(120, 372, 76, 44)                                         # moss, cut out
for x0, y0, w, h, n in ((26, 10, 15, 6, 60), (46, 18, 17, 7, 80), (30, 27, 14, 6, 50), (58, 31, 9, 6, 26), (12, 20, 6, 4, 12), (66, 12, 5, 4, 10)):      # ragged, longer down the slope
    for _ in range(n): a, r = random.uniform(0, 6.28), random.random() ** .8; g = mul(random.choice([(112, 116, 62), (128, 122, 66), (94, 100, 58), (138, 122, 74)]), random.uniform(.86, 1.08)); x, y = x0 + w * r * math.cos(a), y0 + h * r * math.sin(a); c.disc(x, y, random.uniform(.9, 2.1), g, None); c.line([(x, y), (x + random.uniform(-1, 1), y + random.uniform(1, 4))], g, 1)
c.done()
c = Cell(200, 372, 96, 40); c.rect(0, 1, 96, 7, WOOD, INK, 1); c.rect(0, 32, 96, 38, WOOD, INK, 1)      # carved railing, cut out
for k in range(6): x = 16 * k; [c.line([(x + 8 + s * 7 * math.cos(t / 8 * 1.57), 20 - 12 * math.sin(t / 8 * 1.57)) for t in range(9)], WOOD, 2.6) for s in (-1, 1)]; c.rect(x - 1.6, 7, x + 1.8, 32, mul(WOOD, .94), INK, .8); c.line([(x + 8, 14), (x + 8, 32)], WOOD, 2)
c.done()
a = np.array(page).astype(float); rgb = a[..., :3]; known = a[..., 3] > 128
for _ in range(24):
    acc = np.zeros_like(rgb); n = np.zeros(known.shape)
    for ax, s in ((0, 1), (0, -1), (1, 1), (1, -1)): k = np.roll(known, s, ax); acc += np.roll(rgb, s, ax) * k[..., None]; n += k
    new = ~known & (n > 0); rgb[new] = acc[new] / n[new][:, None]; known |= new
new = Image.fromarray(a.astype('uint8')); sheet = Image.open(SHEET).convert('RGBA')
for b in ((392, 256, 512, 416), (0, 372, 360, 416)): sheet.paste(new.crop(b), (3 * S + b[0], 8 * S + b[1]))
sheet.save(SHEET)
if len(sys.argv) > 1: o = Image.new('RGBA', (S, S), (120, 160, 90, 255)); o.alpha_composite(page); o.convert('RGB').crop((0, 256, S, 416)).resize((1536, 480)).save(sys.argv[1])
