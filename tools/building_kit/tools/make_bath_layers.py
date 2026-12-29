# Draws layers 23 and 24 of the shared sheet: teal roof tiles, and the "bath" cells (marble, gold friezes, curtains, dome, falls).
#   python3 tools/make_bath_layers.py, then make_watercolour.py. Cell positions match kit/bath_parts.gd. Needs Pillow + numpy.
import os, math, random, sys
import numpy as np
from PIL import Image, ImageDraw
HERE = os.path.dirname(os.path.abspath(__file__)); SHEET = HERE + '/../../../assets/buildings/surfaces.png'
S, Q = 512, 4; INK = (58, 38, 30); random.seed(11)
def mul(c, f): return tuple(max(0, min(255, int(v * f))) for v in c[:3])
MARBLE = (232, 216, 198); GOLD = (206, 158, 70); TEAL = (52, 134, 128); RED = (176, 62, 66); DARK = (62, 44, 40)
sheet = Image.open(SHEET).convert('RGBA')
# Teal tiles: the clay tiles with their light and shade kept and their colour changed
t = np.array(sheet.crop((3 * S, S, 4 * S, 2 * S))).astype(float); l = t[..., :3] @ [.35, .45, .2]
stops = [(20, (18, 48, 52)), (70, (28, 78, 82)), (110, (44, 122, 118)), (150, (82, 164, 150)), (210, (150, 208, 190))]
for i in range(3): t[..., i] = np.interp(l, [s for s, _ in stops], [c[i] for _, c in stops])
teal = Image.fromarray(t.astype('uint8'))

bath = Image.new('RGBA', (S, S))
class Cell:
    def __init__(s, x, y, w, h): s.x, s.y, s.w, s.h = x, y, w, h; s.im = Image.new('RGBA', (w * Q, h * Q)); s.d = ImageDraw.Draw(s.im)
    def poly(s, p, c, o=INK, t=1.6):
        p = [(a * Q, b * Q) for a, b in p]; s.d.polygon(p, fill=c)
        if o: s.d.line(p + [p[0], p[1]], fill=o, width=int(t * Q), joint='curve')
    def rect(s, x0, y0, x1, y1, c, o=INK, t=1.6): s.poly([(x0, y0), (x1, y0), (x1, y1), (x0, y1)], c, o, t)
    def line(s, p, c, t): s.d.line([(a * Q, b * Q) for a, b in p], fill=c, width=max(1, int(t * Q)), joint='curve')
    def disc(s, x, y, r, c, o=INK, t=1.4): s.d.ellipse([(x - r) * Q, (y - r) * Q, (x + r) * Q, (y + r) * Q], fill=c, outline=o, width=int(t * Q))
    def arc(s, x, y, r, a, b, c, t): s.d.arc([(x - r) * Q, (y - r) * Q, (x + r) * Q, (y + r) * Q], a, b, fill=c, width=int(t * Q))
    def done(s): bath.paste(s.im.resize((s.w, s.h), Image.LANCZOS), (s.x, s.y))

c = Cell(0, 0, 256, 128); c.rect(-3, -3, 259, 131, MARBLE, None)          # marble blocks with rosy veins
for r in range(4):
    for i in range(-1, 5): x = i * 64 + 32 * (r % 2); c.rect(x, r * 32, x + 64, r * 32 + 32, mul(MARBLE, random.uniform(.95, 1.05)), mul(MARBLE, .72), 1.2)
for _ in range(16):
    x, y = random.uniform(0, 250), random.uniform(0, 120); p = [(x, y)]
    for _ in range(5): x += random.uniform(5, 14); y += random.uniform(-9, 9); p.append((x, y))
    c.line(p, (214, 164, 150), random.uniform(.8, 2))
c.done()
c = Cell(256, 0, 256, 48); c.rect(-3, 0, 259, 48, mul(MARBLE, 1.02)); c.rect(-3, 0, 259, 9, GOLD); c.rect(-3, 40, 259, 48, mul(GOLD, .92))   # gold frieze
for i in range(8):
    x = 16 + i * 32; c.disc(x, 25, 6, GOLD); c.arc(x + 16, 20, 7, 0, 250, mul(GOLD, .8), 2.4); c.arc(x + 12, 30, 5, 120, 360, mul(GOLD, .8), 2.2)
c.done()
c = Cell(256, 48, 256, 48); c.rect(-3, 0, 259, 48, (92, 158, 158))                # mosaic band
for y in (0, 40): c.rect(-3, y, 259, y + 8, (222, 206, 176), INK, 1.2)
for i in range(8):
    x = 16 + i * 32; c.poly([(x - 16, 24), (x, 9), (x + 16, 24), (x, 39)], (214, 198, 170), mul(INK, 1.4), 1.2); c.poly([(x - 9, 24), (x, 15), (x + 9, 24), (x, 33)], (38, 104, 116), mul(INK, 1.4), 1); c.disc(x, 24, 3, GOLD, None)
c.done()
for k, col in enumerate((RED, TEAL)):                                             # curtains, tied to the left
    c = Cell(256 + k * 64, 96, 64, 128); out = [(2, 0), (62, 0), (50, 34), (30, 70), (18, 84), (22, 100), (26, 128), (2, 128)]; c.poly(out, col, INK, 2)
    for a in range(5): u = 8 + a * 11; c.line([(u, 2), (u * .8, 34), (4 + u * .28, 80)], mul(col, .68), 2); c.line([(u + 4, 2), (u * .8 + 3, 34), (7 + u * .28, 78)], mul(col, 1.3), 1.6)
    for a in range(3): c.line([(6 + a * 6, 90), (6 + a * 7, 126)], mul(col, .7), 1.8)
    c.rect(2, 80, 20, 87, GOLD); c.done()
c = Cell(384, 96, 128, 128); c.rect(-3, -3, 131, 131, MARBLE, None)               # pediment with gold scrolls, cut to a triangle
c.poly([(64, 4), (126, 126), (2, 126)], mul(MARBLE, 1.03), GOLD, 7); c.disc(64, 84, 15, GOLD); c.disc(64, 84, 9, DARK)
for s in (-1, 1): c.arc(64 + s * 28, 102, 10, 0, 300, GOLD, 3.5); c.arc(64 + s * 42, 112, 6, 60, 360, GOLD, 3); c.arc(64 + s * 10, 54, 8, 90, 380, GOLD, 3)
c.done()
c = Cell(0, 128, 128, 128); c.rect(-3, -3, 131, 131, TEAL, None)                  # one panel of the dome: scales, a gold rib at each side
for r in range(9):
    for i in range(-1, 6): x = i * 26 + 13 * (r % 2); f = 1.28 - r * .07 + random.uniform(-.06, .06); c.d.pieslice([(x) * Q, (r * 15 - 14) * Q, (x + 26) * Q, (r * 15 + 16) * Q], 0, 180, fill=mul(TEAL, f), outline=mul(TEAL, .55), width=5)
for i in range(4): x = 16 + i * 32; c.arc(x, 128, 15, 180, 360, GOLD, 4); c.line([(x, 113), (x, 96)], GOLD, 3.4); c.disc(x, 95, 4, GOLD, None)
c.rect(-3, 120, 131, 131, GOLD); 
for x in (0, 128): c.rect(x - 7, -3, x + 7, 131, GOLD)
c.done()
c = Cell(128, 128, 64, 128)                                                      # falling water
c.poly([(3, 0), (61, 0), (62, 118), (54, 126), (44, 120), (32, 127), (20, 120), (10, 126), (2, 118)], (150, 212, 208), None)
for i in range(15): x = 5 + i * 3.9; c.line([(x, random.uniform(0, 30)), (x + random.uniform(-1, 1), random.uniform(70, 124))], random.choice([(236, 250, 248), (108, 184, 186), (206, 238, 234)]), random.uniform(1.2, 3))
c.done()
c = Cell(192, 128, 64, 96); c.rect(-3, -3, 67, 99, MARBLE, None)                   # double door under a gold fan
o = lambda r, y0=40: [(32 - r, 97)] + [(32 - r * math.cos(math.pi * i / 14), y0 - r * math.sin(math.pi * i / 14)) for i in range(15)] + [(32 + r, 97)]
c.poly(o(29), mul(MARBLE, 1.05), INK, 2); c.poly(o(22), (134, 82, 50), INK, 2); c.d.pieslice([12 * Q, 20 * Q, 52 * Q, 60 * Q], 180, 360, fill=(64, 116, 116), outline=GOLD, width=9)
for a in range(1, 6): c.line([(32, 40), (32 - 20 * math.cos(math.pi * a / 6), 40 - 20 * math.sin(math.pi * a / 6))], GOLD, 1.6)
c.line([(32, 40), (32, 97)], INK, 2)
for x in (15, 36): c.rect(x, 46, x + 13, 66, (152, 98, 60), INK, 1.2); c.rect(x, 71, x + 13, 92, (152, 98, 60), INK, 1.2)
c.disc(29, 69, 2, GOLD, None); c.disc(35, 69, 2, GOLD, None); c.done()
c = Cell(0, 256, 48, 80); r_ = lambda r: [(24 - r, 72)] + [(24 - r * math.cos(math.pi * i / 12), 26 - r * math.sin(math.pi * i / 12)) for i in range(13)] + [(24 + r, 72)]
c.poly(r_(21), mul(MARBLE, 1.08), INK, 2); c.poly(r_(13), (58, 66, 70), INK, 1.6)                      # latticed window
for i in range(-4, 9): c.line([(11, i * 9), (37, i * 9 + 26)], (172, 142, 92), 1); c.line([(37, i * 9), (11, i * 9 + 26)], (172, 142, 92), 1)
m = Image.new('L', c.im.size); ImageDraw.Draw(m).polygon([(a * Q, b * Q) for a, b in r_(21)], fill=255); c.im.putalpha(m); c.rect(1, 70, 47, 78, mul(MARBLE, 1.1)); c.done()
c = Cell(48, 256, 80, 80)                                                        # sun for the top of the dome
for i in range(16): a = math.pi * i / 8; R = 38 if i % 2 == 0 else 28; c.poly([(40 + 17 * math.cos(a - .17), 40 + 17 * math.sin(a - .17)), (40 + R * math.cos(a), 40 + R * math.sin(a)), (40 + 17 * math.cos(a + .17), 40 + 17 * math.sin(a + .17))], GOLD, INK, 1.4)
c.disc(40, 40, 18, mul(GOLD, 1.1)); c.done()
c = Cell(128, 256, 128, 96)                                                      # hanging flowers
for i in range(130):
    u = random.random(); x = 64 + (u - .5) * 116; h = 34 + 54 * math.exp(-((x - 74) / 20) ** 2) + 12 * math.sin(x * .2); y = random.uniform(6, h); r = random.uniform(5, 8); c.disc(x, y, r + 1.2, mul(INK, 1.2), None); c.disc(x, y, r, mul((88, 132, 64), random.uniform(.8, 1.25)), None)
for i in range(46): x = random.uniform(8, 120); h = 30 + 48 * math.exp(-((x - 74) / 20) ** 2); c.disc(x, random.uniform(6, h), random.uniform(2.6, 4), random.choice([(222, 92, 128), (206, 66, 76), (150, 110, 196), (238, 150, 170)]), None)
c.done()
c = Cell(256, 224, 128, 64); c.rect(-3, -3, 131, 67, mul(MARBLE, .9)); c.rect(-3, -3, 131, 9, mul(MARBLE, 1.05)); c.rect(-3, 55, 131, 67, mul(MARBLE, .98))       # carved planter
for x in (32, 96): c.arc(x - 9, 32, 9, 0, 300, mul(MARBLE, .6), 2.6); c.arc(x + 9, 32, 9, 240, 540, mul(MARBLE, .6), 2.6); c.disc(x, 24, 4, mul(MARBLE, .7), None)
c.done()
c = Cell(384, 224, 128, 64); c.rect(-3, -3, 131, 67, (70, 48, 42)); c.rect(-3, -3, 131, 14, mul(MARBLE, .96)); c.rect(-3, 52, 131, 67, mul(MARBLE, .9))  # fireplace
c.poly([(30, 53), (30, 30), (64, 18), (98, 30), (98, 53)], DARK)
for x, h in ((48, 20), (60, 28), (72, 23), (82, 16)): c.poly([(x - 7, 53), (x, 53 - h), (x + 7, 53)], (242, 150, 50), None); c.poly([(x - 4, 53), (x, 53 - h * .55), (x + 4, 53)], (252, 218, 110), None)
c.rect(-3, 14, 30, 52, mul(MARBLE, .84)); c.rect(98, 14, 131, 52, mul(MARBLE, .84)); c.done()

a = np.array(bath).astype(float); rgb = a[..., :3]; known = a[..., 3] > 128
for _ in range(24):
    acc = np.zeros_like(rgb); n = np.zeros(known.shape)
    for ax, s in ((0, 1), (0, -1), (1, 1), (1, -1)): k = np.roll(known, s, ax); acc += np.roll(rgb, s, ax) * k[..., None]; n += k
    new = ~known & (n > 0); rgb[new] = acc[new] / n[new][:, None]; known |= new
bath = Image.fromarray(a.astype('uint8')); sheet.paste(teal, (3 * S, 4 * S)); sheet.paste(bath, (4 * S, 4 * S)); sheet.save(SHEET)
if len(sys.argv) > 1: b = Image.new('RGBA', (S, S), (120, 160, 90, 255)); b.alpha_composite(bath); o = Image.new('RGB', (1536, 1024)); o.paste(b.convert('RGB').resize((1024, 1024)), (0, 0)); o.paste(teal.convert('RGB'), (1024, 0)); o.save(sys.argv[1])
