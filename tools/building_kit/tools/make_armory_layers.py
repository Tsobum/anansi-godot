# Draws the lower part of layer 38 of the shared sheet: "granary" cells for the armories (old slate, timbered gable, armour, helmets, round
# shields, patched cloth, ridge rail, carved board). Run after make_granary_layers.py and before make_watercolour.py; the granary's own cells
# above y = 288 stay as they are. Cell positions match kit/armory_parts.gd. Needs Pillow + numpy.
#   python3 tools/make_armory_layers.py [PREVIEW.png]
import os, math, random, sys
import numpy as np
from PIL import Image, ImageDraw
HERE = os.path.dirname(os.path.abspath(__file__)); SHEET = HERE + '/../../../assets/buildings/surfaces.png'
S, Q = 512, 4; INK = (58, 38, 30); random.seed(211)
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
def arch(x0, x1, y0, y1): r = (x1 - x0) / 2; return [(x0, y1)] + [(x0 + r - r * math.cos(t * math.pi / 10), y0 + r - r * math.sin(t * math.pi / 10)) for t in range(11)] + [(x1, y1)]
def leaded(c, pts, step=7, col=(92, 122, 168)):                                # leaded diamonds inside an outline
    x0 = min(p[0] for p in pts); x1 = max(p[0] for p in pts); y0 = min(p[1] for p in pts); y1 = max(p[1] for p in pts)
    k = Image.new('RGBA', c.im.size); d = ImageDraw.Draw(k); m = Image.new('L', c.im.size); ImageDraw.Draw(m).polygon([(a * Q, b * Q) for a, b in pts], fill=255)
    for r in range(-1, int((y1 - y0) / step * 2) + 3):
        for q in range(-1, int((x1 - x0) / step) + 2):
            x = x0 + (q + .5 * (r % 2)) * step; y = y0 + r * step * .7; p = [(x * Q, (y - step * .7) * Q), ((x + step / 2) * Q, y * Q), (x * Q, (y + step * .7) * Q), ((x - step / 2) * Q, y * Q)]
            d.polygon(p, fill=mul(col, random.uniform(.82, 1.12)) + (255,)); d.line(p + [p[0]], fill=(48, 56, 78, 255), width=int(.8 * Q))
    c.im.paste(k, (0, 0), m); c.poly(pts, None, INK, 1.6)
WOOD = (142, 98, 62); IRON = (84, 88, 98); STEEL = (190, 198, 208); CREAM = (236, 222, 190); GOLD = (214, 164, 74); TEAL = (84, 138, 150); LEATHER = (150, 88, 54); DARK = (58, 48, 48)
RED = (176, 66, 54); GREEN = (112, 140, 84); YELLOW = (214, 168, 78); SAIL = (228, 208, 164)
page = Image.new('RGBA', (S, S))
def mail(c, x0, y0, x1, y1, step=4):                                # rings of a mail shirt
    c.rect(x0, y0, x1, y1, (120, 124, 132), None); y = y0 + 1
    while y < y1: [c.disc(x + (step / 2 if int((y - y0) / 3) % 2 else 0), y, 1.7, None, (74, 78, 88), .8) for x in np.arange(x0, x1 + 1, step)]; y += 3

c = Cell(0, 288, 160, 96); c.rect(-3, -3, 163, 99, (92, 88, 92), None)      # old slate, grey and brown, with a little moss
for r in range(8):
    x = -20 * random.random()
    while x < 160: w = random.uniform(13, 21); c.rect(x, r * 12, x + w, r * 12 + 12.5, mul(random.choice([(132, 130, 136), (118, 118, 128), (142, 134, 130), (150, 134, 118), (108, 110, 122)]), random.uniform(.92, 1.1)), (70, 62, 66), 1.1); x += w
for x, y in ((34, 60), (112, 28)): [c.disc(x + random.gauss(0, 9), y + random.gauss(0, 5), random.uniform(1.5, 3.4), mul((126, 136, 76), random.uniform(.85, 1.1)), None) for _ in range(22)]
c.done()
c = Cell(160, 288, 160, 96); c.rect(-3, -3, 163, 99, CREAM, None)   # timbered gable with an arched window; the kit cuts it to the shape of the roof
[c.disc(random.uniform(0, 160), random.uniform(0, 96), random.uniform(3, 9), mul(CREAM, random.uniform(.93, 1.04)), None) for _ in range(40)]
for q in ([(-3, 91), (163, 91)], [(-3, 50), (163, 50)], [(80, 0), (80, 96)], [(38, 50), (38, 96)], [(122, 50), (122, 96)], [(40, 88), (10, 54)], [(120, 88), (150, 54)], [(44, 54), (60, 88)], [(116, 54), (100, 88)], [(76, 14), (44, 48)], [(84, 14), (116, 48)]): beam(c, q, WOOD, 7)
c.poly(arch(60, 100, 22, 84), mul(WOOD, .92), INK, 1.8); leaded(c, arch(67, 93, 30, 78), 9, TEAL); c.line([(80, 30), (80, 78)], WOOD, 2.4); c.rect(56, 80, 104, 87, mul(WOOD, 1.1), INK, 1.6); c.done()
c = Cell(320, 288, 64, 96); c.rect(-3, -3, 67, 99, CREAM, None)     # front of a dormer
for q in ([(-3, 92), (67, 92)], [(3, 0), (3, 96)], [(61, 0), (61, 96)], [(3, 40), (18, 56)], [(61, 40), (46, 56)], [(-3, 66), (67, 66)]): beam(c, q, WOOD, 6)
for x in range(2, 64, 10): c.rect(x, 70, x + 10, 90, mul(WOOD, random.uniform(.9, 1.1)), INK, 1)
c.poly(arch(14, 50, 12, 74), mul(WOOD, 1.05), INK, 1.8); leaded(c, arch(20, 44, 19, 68), 9, TEAL); c.line([(32, 19), (32, 68)], WOOD, 2.4); c.done()
c = Cell(384, 288, 128, 72)                                         # sailcloth sewn from pieces
for x0, y0, x1, y1, k in ((-3, -3, 52, 40, RED), (52, -3, 131, 34, SAIL), (-3, 40, 60, 75, SAIL), (60, 34, 131, 75, GREEN), (72, 8, 96, 26, (146, 160, 156))):
    c.rect(x0, y0, x1, y1, k, None); [c.line([(x, y0), (x + random.uniform(-4, 4), y1)], mul(k, random.choice([.88, 1.07])), 2.4) for x in np.arange(max(0, x0) + 5, x1, 9)]
    c.poly([(x0, y0), (x1, y0), (x1, y1), (x0, y1)], None, mul(k, .6), 1.2); [c.line([(x, y1 - 2), (x + 1, y1 + 2.5)], INK, .9) for x in np.arange(max(0, x0), x1, 5)]
c.done()
c = Cell(384, 360, 128, 16); c.rect(-3, -3, 131, 19, mul(WOOD, 1.12), None)      # carved board: two bands that cross
for s in (1, -1): c.line([(x, 8 + s * 4 * math.sin(x * math.pi / 8)) for x in range(-2, 131)], mul(WOOD, .55), 1.6)
c.line([(-2, 1), (130, 1)], INK, 1.2); c.line([(-2, 15), (130, 15)], INK, 1.2); c.done()

c = Cell(0, 384, 96, 96); mail(c, -2, 66, 98, 98)                   # suit of plate, unrolled: its front in the middle
c.rect(-2, -2, 98, 46, STEEL, None); [c.rect(-2, y, 98, y + 7, mul(STEEL, .98 - .05 * k), INK, 1.2) for k, y in enumerate((48, 55, 62))]
for x in (48, 0, 96): c.line([(x, 2), (x, 46)], mul(STEEL, .62), 1.8); c.line([(x + 3, 6), (x + 3, 40)], (232, 238, 244), 2)
for x in (24, 72): c.disc(x, 12, 15, mul(STEEL, .92), INK, 1.5); c.disc(x, 12, 9, None, mul(STEEL, .6), 1.4); c.line([(x, 28), (x, 46)], mul(STEEL, .5), 1.6)
c.line([(34, 20), (48, 30), (62, 20)], mul(STEEL, .6), 1.4); c.rect(-2, 43, 98, 49, LEATHER, INK, 1.3); c.rect(43, 42, 53, 50, GOLD, INK, 1.2); c.done()
c = Cell(96, 384, 96, 96); mail(c, -2, 62, 98, 98); c.rect(-2, -2, 98, 72, LEATHER, INK, 1.4)      # leather jerkin over mail
[c.line([(x, 0), (x + random.uniform(-3, 3), 70)], mul(LEATHER, .82), 1.6) for x in range(6, 96, 12)]; c.rect(-2, 40, 98, 47, mul(LEATHER, .62), INK, 1.2); c.rect(42, 38, 54, 49, GOLD, INK, 1.2)
for y in range(8, 38, 7): c.line([(43, y), (53, y + 5)], (236, 206, 150), 1.4); c.line([(53, y), (43, y + 5)], (236, 206, 150), 1.4)
for x in (24, 72): mail(c, x - 11, 0, x + 11, 22); c.poly([(x - 11, 0), (x + 11, 0), (x + 11, 22), (x - 11, 22)], None, INK, 1.3)
c.done()
c = Cell(192, 384, 96, 96); c.rect(1, 1, 95, 95, mul(WOOD, .5), INK, 1.8)      # shelves with helmets and greaves
for y in (32, 64, 92): c.rect(1, y, 95, y + 4, WOOD, INK, 1.2)
for r, y in enumerate((32, 64)):
    for k in range(3):
        x = 18 + 30 * k; c.poly([(x - 10, y)] + [(x - 10 * math.cos(a), y - 11 - 11 * math.sin(a)) for a in [q * math.pi / 8 for q in range(9)]] + [(x + 10, y)], mul(STEEL, 1 - .05 * k), INK, 1.5); c.rect(x - 7, y - 12, x + 7, y - 8, DARK, INK, .8)
        if (k + r) % 2: c.rect(x - 4, y - 8, x + 4, y, DARK, None)
        c.line([(x - 5, y - 16), (x - 2, y - 19)], (240, 244, 248), 1.8)
for x in (12, 26, 50, 64, 82): c.poly([(x - 4, 71), (x + 4, 71), (x + 3, 86), (x + 9, 92), (x - 4, 92)], mul(STEEL, .92), INK, 1.3)
c.rect(1, 1, 5, 95, WOOD, INK, 1.2); c.rect(91, 1, 95, 95, WOOD, INK, 1.2); c.done()
c = Cell(288, 384, 96, 64); c.rect(0, 2, 96, 7, WOOD, INK, 1.4)      # apron, mail shirt and straps on a rail
c.poly([(10, 8), (22, 8), (30, 24), (28, 60), (4, 60), (2, 24)], LEATHER, INK, 1.6); c.rect(8, 34, 24, 46, mul(LEATHER, .84), INK, 1)
m = Cell(0, 0, 96, 64); mail(m, 34, 8, 66, 58); k = Image.new('L', c.im.size); ImageDraw.Draw(k).polygon([(a * Q, b * Q) for a, b in ((42, 9), (58, 9), (67, 18), (65, 32), (60, 30), (61, 58), (39, 58), (40, 30), (35, 32), (33, 18))], fill=255); c.im.paste(m.im, (0, 0), k)
c.poly([(42, 9), (58, 9), (67, 18), (65, 32), (60, 30), (61, 58), (39, 58), (40, 30), (35, 32), (33, 18)], None, INK, 1.5)
for x, l in ((74, 44), (82, 34), (90, 50)): c.line([(x - 2, 6), (x - 3, l), (x, l + 3), (x + 2, l), (x + 2, 6)], INK, 3.4); c.line([(x - 2, 6), (x - 3, l), (x, l + 3), (x + 2, l), (x + 2, 6)], mul(LEATHER, 1.1), 1.8)
c.done()
c = Cell(384, 384, 64, 64)                                          # plates of steel, leaning
for p, k in (([(20, 62), (12, 12), (40, 4), (48, 58)], .84), ([(34, 62), (30, 18), (58, 14), (62, 60)], .98), ([(2, 63), (6, 26), (30, 30), (28, 63)], 1.06)): c.poly(p, mul(STEEL, k), INK, 1.7); (x0, y0), (x1, y1) = p[1], p[3]; c.line([(x0 + 7, y0 + 9), (x1 - 8, y1 - 14)], mul(STEEL, 1.16), 3); [c.disc(x0 * (1 - t) + x1 * t + 2, y0 * (1 - t) + y1 * t, 1.2, IRON, None) for t in (.12, .88)]
c.done()
c = Cell(448, 384, 48, 64); [c.rect(24 - 22 + (0 if y % 16 else 2), y, 46 - (0 if y % 16 else 2), y + 8, mul((190, 182, 166), random.uniform(.92, 1.08)), INK, 1.1) for y in range(16, 60, 8)]      # small arched window in stone
c.poly(arch(3, 45, 2, 24), (194, 186, 170), INK, 1.4); leaded(c, arch(11, 37, 9, 56), 8, TEAL); c.rect(1, 56, 47, 63, (204, 196, 180), INK, 1.4); c.done()
for n, cols in enumerate(((GREEN,), (RED,), (YELLOW,), (RED, SAIL, GREEN, SAIL))):      # round shields
    c = Cell(288 + 56 * n, 448, 56, 56); c.disc(28, 28, 26, IRON, INK, 1.6)
    for k in range(4): a = math.pi / 2 * k; c.poly([(28, 28)] + [(28 + 22.5 * math.cos(a + t * math.pi / 16), 28 + 22.5 * math.sin(a + t * math.pi / 16)) for t in range(9)], cols[k % len(cols)], INK if len(cols) > 1 else None, 1)
    [c.line([(x, 28 - math.sqrt(500 - (x - 28) ** 2)), (x, 28 + math.sqrt(500 - (x - 28) ** 2))], INK, .7) for x in (12, 20, 28, 36, 44)]
    c.disc(28, 28, 7, STEEL, INK, 1.5); c.disc(26, 26, 2.4, (240, 244, 248), None); [c.disc(28 + 24 * math.cos(k * math.pi / 4), 28 + 24 * math.sin(k * math.pi / 4), 1.3, STEEL, None) for k in range(8)]; c.done()
c = Cell(0, 480, 128, 32); beam(c, [(-3, 5), (131, 5)], WOOD, 3.4); beam(c, [(-3, 28), (131, 28)], WOOD, 3.4)      # rail along a ridge
for k in range(5): x = 32 * k; beam(c, [(x, 28), (x + 32, 5)], mul(WOOD, .92), 2.4); beam(c, [(x, 5), (x + 32, 28)], mul(WOOD, .92), 2.4); beam(c, [(x, 0), (x, 32)], WOOD, 4)
c.done()
c = Cell(128, 480, 64, 32); mail(c, -2, -2, 66, 34); [c.line([(x, -1), (x + 9, 33)], (80, 84, 94), 2.6) for x in (12, 34, 50)]; c.done()      # mail in a box

a = np.array(page).astype(float); rgb = a[..., :3]; known = a[..., 3] > 128
for _ in range(24):
    acc = np.zeros_like(rgb); n = np.zeros(known.shape)
    for ax, s in ((0, 1), (0, -1), (1, 1), (1, -1)): k = np.roll(known, s, ax); acc += np.roll(rgb, s, ax) * k[..., None]; n += k
    new = ~known & (n > 0); rgb[new] = acc[new] / n[new][:, None]; known |= new
sheet = Image.open(SHEET).convert('RGBA'); sheet.paste(Image.fromarray(a.astype('uint8')).crop((0, 288, S, S)), (3 * S, 7 * S + 288)); sheet.save(SHEET)
if len(sys.argv) > 1: o = Image.new('RGBA', (S, S), (120, 160, 90, 255)); o.alpha_composite(page); o.convert('RGB').crop((0, 288, S, S)).resize((1536, 672)).save(sys.argv[1])
