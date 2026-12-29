# Draws layer 35 of the shared sheet: "cottage" cells (turf and mossy slates, arched windows, roses, ferns, iron rail) and adds
# the eighth row; layers 36 to 39 are free. Run after make_riad_layers.py and before make_watercolour.py.
# Cell positions match kit/cottage_parts.gd. Needs Pillow + numpy.
#   python3 tools/make_cottage_layers.py [PREVIEW.png]
import os, math, random, sys
import numpy as np
from PIL import Image, ImageDraw
HERE = os.path.dirname(os.path.abspath(__file__)); SHEET = HERE + '/../../../assets/buildings/surfaces.png'
S, Q = 512, 4; INK = (58, 38, 30); random.seed(63)
def mul(c, f): return tuple(max(0, min(255, int(v * f))) for v in c[:3])
OAK = (146, 100, 62); OAK_D = (98, 66, 44); CREAM = (236, 222, 190); GOLD = (206, 158, 70); RED = (186, 58, 52); WINE = (142, 52, 70); TEAL = (74, 158, 150); BLUE = (64, 100, 156); CLAY = (190, 104, 66); IRON = (74, 78, 86); DARK = (62, 46, 42)
page = Image.new('RGBA', (S, S))
class Cell:
    def __init__(s, x, y, w, h): s.x, s.y, s.w, s.h = x, y, w, h; s.im = Image.new('RGBA', (w * Q, h * Q)); s.d = ImageDraw.Draw(s.im)
    def poly(s, p, c, o=INK, t=1.6):
        p = [(a * Q, b * Q) for a, b in p]; s.d.polygon(p, fill=c)
        if o: s.d.line(p + [p[0], p[1]], fill=o, width=int(t * Q), joint='curve')
    def rect(s, x0, y0, x1, y1, c, o=INK, t=1.6): s.poly([(x0, y0), (x1, y0), (x1, y1), (x0, y1)], c, o, t)
    def line(s, p, c, t): s.d.line([(a * Q, b * Q) for a, b in p], fill=c, width=max(1, int(t * Q)), joint='curve')
    def disc(s, x, y, r, c, o=INK, t=1.2): s.d.ellipse([(x - r) * Q, (y - r) * Q, (x + r) * Q, (y + r) * Q], fill=c, outline=o, width=int(t * Q))
    def done(s): page.paste(s.im.resize((s.w, s.h), Image.LANCZOS), (s.x, s.y))
STONE = (206, 196, 172); LEAD = (52, 44, 50); COPPER = (190, 108, 66)
def glass(c, inside, cols, cells):                                  # panes in an outline: `cells` are polygons, cut to the shape of the window
    m = Image.new('L', c.im.size); ImageDraw.Draw(m).polygon([(a * Q, b * Q) for a, b in inside], fill=255)
    g = Image.new('RGBA', c.im.size, LEAD + (255,)); d = ImageDraw.Draw(g)
    for n, p in enumerate(cells):
        p = [(a * Q, b * Q) for a, b in p]; d.polygon(p, fill=mul(cols[n % len(cols)], random.uniform(.92, 1.12))); d.line(p + [p[0], p[1]], fill=LEAD, width=int(1.5 * Q), joint='curve')
    c.im.paste(g, (0, 0), m); c.d = ImageDraw.Draw(c.im)
def lancet(x0, x1, y0, y1, n=9):                                    # pointed arch
    w = x1 - x0; h = w * .95; l = [(x0 + w / 2 - w / 2 * math.cos(t) , 0) for t in ()]
    left = [(x0 + w / 2 * (i / n) ** 1.9, y0 + h * (1 - i / n) ** 1.0 * (1 - .28 * (i / n))) for i in range(n + 1)]
    return [(x0, y1)] + left + [(x1 - (a - x0), b) for a, b in left[::-1]] + [(x1, y1)]
def window(c, x0, x1, y0, y1, cols, cells, rim=5):
    c.poly(lancet(x0, x1, y0, y1), STONE, INK, 1.8); inner = lancet(x0 + rim, x1 - rim, y0 + rim * 1.7, y1 - rim); glass(c, inner, cols, cells); c.poly(inner, None, INK, 1.4)
GREEN = (104, 140, 58); DEEPG = (70, 106, 52); SAGE = (150, 178, 152); BLOCK = (196, 184, 156); AMBER = (253, 206, 104); PINKR = (232, 132, 144); GLASS_ = (92, 112, 128)
def leafy(c, x, y, s, col, a=None): a = random.uniform(0, 6.28) if a is None else a; c.poly([(x, y), (x + s * math.cos(a - .6), y + s * math.sin(a - .6)), (x + 1.6 * s * math.cos(a), y + 1.6 * s * math.sin(a)), (x + s * math.cos(a + .6), y + s * math.sin(a + .6))], mul(col, random.uniform(.72, 1.28)), mul(col, .5), .8)
def rose(c, x, y, r, col=PINKR): c.disc(x, y, r, col, mul(col, .55), 1.1); c.disc(x, y, r * .62, mul(col, 1.12), mul(col, .7), .9); c.disc(x, y, r * .25, mul(col, .8), None)
def rounded(x0, x1, y0, y1): r = (x1 - x0) / 2; return [(x0, y1)] + [(x0 + r - r * math.cos(t * math.pi / 10), y0 + r - r * math.sin(t * math.pi / 10)) for t in range(11)] + [(x1, y1)]
def surround(c, x0, x1, y0, y1, w=9, sill=True):                   # stones around an arched opening
    r = (x1 - x0) / 2; cx = x0 + r; cy = y0 + r
    for k in range(9):
        a, b = math.pi * k / 9, math.pi * (k + 1) / 9; c.poly([(cx - q * math.cos(t), cy - q * math.sin(t)) for q, t in ((r, a), (r + w, a), (r + w, b), (r, b))], mul(BLOCK, random.uniform(.88, 1.1)), INK, 1.3)
    n = max(2, int((y1 - cy) / 12)); h = (y1 - cy) / n
    for k in range(n):
        for s, x in ((-1, x0), (1, x1)): q = w + 2 * (k % 2); c.rect(min(x, x + s * q), cy + k * h, max(x, x + s * q), cy + k * h + h, mul(BLOCK, random.uniform(.88, 1.1)), INK, 1.3)
    if sill: c.rect(x0 - w - 2, y1, x1 + w + 2, y1 + 8, mul(BLOCK, 1.1), INK, 1.5)
def panes(c, x0, x1, y0, y1, glass, wood, rows=3, t=3.2):
    p = rounded(x0, x1, y0, y1); c.poly(p, glass, INK, 1.6)
    c.poly([(x0 + 2, y1 - 2), (x0 + (x1 - x0) * .5, y1 - 2), (x0 + 2, y0 + (y1 - y0) * .5)], mul(glass, 1.08), None); c.line([((x0 + x1) / 2, y0), ((x0 + x1) / 2, y1)], wood, t + 1); r = (x1 - x0) / 2
    for k in range(1, rows): y = y0 + (y1 - y0) * k / rows; c.line([(x0, y), (x1, y)], wood, t * .8)
    c.poly(p, None, wood, t + 1); c.poly(p, None, INK, 1)
# roofs
c = Cell(0, 0, 256, 128); p = [(-2, -2), (258, -2), (258, 112)] + [(256 - i * 4, 116 + (9 if i % 2 else -2) * random.uniform(.6, 1.2)) for i in range(65)] + [(-2, 112)]; c.poly(p, (120, 142, 62), None)        # turf with a loose edge
for _ in range(60): c.disc(random.uniform(0, 256), random.uniform(0, 104), random.uniform(8, 22), random.choice([(132, 154, 66), (104, 130, 56), (146, 160, 74), (92, 120, 58)]), None)
for _ in range(620): x, y = random.uniform(0, 256), random.uniform(0, 116); c.line([(x, y), (x + random.uniform(-3, 3), y + random.uniform(4, 9))], mul(random.choice([(150, 170, 78), (92, 118, 50), (118, 142, 60)]), random.uniform(.85, 1.15)), 1.5)
for _ in range(110): x = random.gauss(random.choice([40, 200]), 26); leafy(c, x, random.uniform(4, 108), random.uniform(4, 6.5), DEEPG)
c.done()
def slates(x, base, moss):
    c = Cell(x, 0, 128, 128); c.rect(-3, -3, 131, 131, base, None)
    for r in range(8):
        for i in range(-1, 8): u = i * 18.3 + 9 * (r % 2); k = mul(base, random.uniform(.82, 1.16)); k = tuple(int(a * .55 + b * .45) for a, b in zip(k, moss)) if random.random() < .24 else k; c.rect(u, r * 16, u + 18.3, r * 16 + 16, k, mul(base, .45), 1.5)
    c.done()
slates(256, (166, 152, 124), (142, 146, 62)); slates(384, (130, 140, 140), (134, 146, 70))
# windows and doors
c = Cell(0, 128, 112, 112)                                          # lit window with open shutters
for s, x in ((-1, 2), (1, 82)):
    c.poly([(x, 24 if s < 0 else 12), (x + 28, 12 if s < 0 else 24), (x + 28, 100), (x, 100)], OAK, INK, 2); [c.line([(u, 24), (u, 98)], mul(OAK, .66), 1.4) for u in (x + 9, x + 19)]; [c.rect(x + 1, y, x + 27, y + 7, mul(OAK, 1.14), INK, 1.2) for y in (30, 86)]; c.line([(x + 3, 84), (x + 25, 39)], mul(OAK, 1.14), 5)
surround(c, 38, 74, 14, 98, 8); panes(c, 38, 74, 14, 98, AMBER, (128, 82, 50)); c.done()
c = Cell(112, 128, 128, 96)                                         # sage window with shutters, a lamp inside
c.rect(24, 0, 104, 10, (168, 132, 92), INK, 1.8); c.rect(27, 10, 101, 84, SAGE, INK, 1.8)
for k in range(2):
    x = 32 + k * 34; c.rect(x, 15, x + 30, 80, (222, 150, 78), INK, 1.4); c.rect(x, 34, x + 30, 80, (252, 190, 92) if k == 0 else (240, 170, 84), None)
    if k == 0: c.poly([(x + 9, 52), (x + 21, 52), (x + 25, 64), (x + 5, 64)], (255, 226, 140), INK, 1); c.line([(x + 15, 64), (x + 15, 78)], OAK_D, 3)
    [c.line([(x, y), (x + 30, y)], SAGE, 3) for y in (31, 47, 63)]; c.line([(x + 15, 15), (x + 15, 80)], SAGE, 3); c.rect(x, 15, x + 30, 80, None, INK, 1.2)
for x in (1, 104): c.rect(x, 12, x + 23, 84, mul(SAGE, .94), INK, 1.8); [c.line([(x + u, 14), (x + u, 82)], mul(SAGE, .68), 1.3) for u in (8, 15)]; [c.rect(x + 1, y, x + 22, y + 6, mul(SAGE, 1.1), INK, 1) for y in (20, 70)]
c.rect(20, 84, 108, 93, mul(BLOCK, 1.1), INK, 1.6); c.done()
c = Cell(240, 128, 64, 80); c.rect(3, 2, 61, 70, SAGE, INK, 1.8)
for k in range(2): x = 8 + k * 25; c.rect(x, 7, x + 22, 65, GLASS_, INK, 1.3); c.poly([(x, 7), (x + 9, 7), (x + 4, 45), (x, 60)], (226, 222, 210), None); [c.line([(x, y), (x + 22, y)], SAGE, 2.8) for y in (26, 45)]; c.line([(x + 11, 7), (x + 11, 65)], SAGE, 2.8)
c.rect(-1, 70, 65, 78, mul(BLOCK, 1.08), INK, 1.5); c.done()
c = Cell(304, 128, 64, 112); c.rect(0, 0, 64, 114, (176, 142, 102), INK, 1.8); c.rect(6, 6, 58, 114, mul(SAGE, 1.06), INK, 1.8)
for x in (12, 35): [c.rect(x, y0, x + 17, y1, mul(SAGE, .92), mul(SAGE, .55), 1.4) for y0, y1 in ((14, 50), (66, 102))]
c.disc(32, 34, 5, None, IRON, 2.4); c.line([(11, 56), (18, 56)], IRON, 3); c.done()
c = Cell(368, 128, 80, 112); surround(c, 14, 66, 14, 114, 11, False); p = rounded(14, 66, 14, 116); c.poly(p, (150, 104, 66), INK, 2)
for x in range(23, 66, 9): c.line([(x, 20 + abs(x - 40) * .5), (x, 112)], (98, 66, 44), 1.4)
for y in (44, 92): c.line([(15, y), (48, y)], IRON, 4.4); c.disc(49, y, 3, IRON, None)
c.disc(57, 68, 4, None, IRON, 2.4); c.done()
c = Cell(448, 128, 64, 96); surround(c, 13, 51, 13, 82, 10); panes(c, 13, 51, 13, 82, GLASS_, (132, 86, 54)); c.done()
def leaded(x, col):
    c = Cell(x, 240, 80, 96); surround(c, 14, 66, 14, 80, 11); p = rounded(14, 66, 14, 80); c.poly(p, col, INK, 2); m = Image.new('L', c.im.size); ImageDraw.Draw(m).polygon([(a * Q, b * Q) for a, b in p], fill=255); g = c.im.copy(); d = ImageDraw.Draw(g)
    d.ellipse([24 * Q, 36 * Q, 56 * Q, 84 * Q], fill=mul(col, 1.1))
    for k in range(-80, 160, 11): d.line([(k * Q, 0), ((k + 96) * Q, 96 * Q)], fill=mul(col, .42), width=6); d.line([(k * Q, 96 * Q), ((k + 96) * Q, 0)], fill=mul(col, .42), width=6)
    c.im.paste(g, (0, 0), m); c.d = ImageDraw.Draw(c.im); c.poly(p, None, (132, 86, 54), 4); c.poly(p, None, INK, 1.2); c.done()
leaded(0, AMBER); leaded(80, (142, 162, 170))
c = Cell(160, 240, 96, 48); c.poly([(6, 24), (90, 24), (84, 46), (12, 46)], OAK, INK, 1.8); [c.line([(8, y), (88, y)], mul(OAK, .7), 1.3) for y in (32, 39)]     # window box
for _ in range(130): leafy(c, random.uniform(8, 88), random.uniform(10, 28), random.uniform(3.4, 5.4), GREEN)
for k in range(11): rose(c, 9 + k * 8, 9 + 9 * ((k * 5) % 3) / 2, 4.2)
c.done()
# plants
c = Cell(256, 240, 256, 128)                                        # climbing roses that hang over a front
def top(x): return 6 + 10 * math.sin(x * .03)
for _ in range(1500):
    x = random.uniform(4, 252); d = 104 * math.exp(-x / 62) + 26 + 12 * math.sin(x * .11); leafy(c, x, top(x) + random.random() ** 1.3 * d, random.uniform(4, 7), GREEN if random.random() < .6 else DEEPG)
for _ in range(46): x = random.uniform(8, 248); d = 100 * math.exp(-x / 62) + 24 + 12 * math.sin(x * .11); rose(c, x, top(x) + 5 + random.random() * d, random.uniform(4.6, 7.4), random.choice([PINKR, (238, 158, 164), (222, 112, 132)]))
c.done()
c = Cell(0, 336, 128, 144)                                          # rose tree against a wall
for a in (-26, -8, 12, 30): c.line([(64, 143), (64 + a * .5, 96), (64 + a * 1.4, 40)], (112, 82, 58), 3)
for _ in range(620): y = random.uniform(6, 124); w = 14 + 40 * math.sin(min(1, y / 110) * 2.6); leafy(c, 64 + random.gauss(0, .5) * w + 8 * math.sin(y * .07), y, random.uniform(3.8, 6.6), GREEN if random.random() < .6 else DEEPG)
for _ in range(24): y = random.uniform(12, 116); w = 14 + 40 * math.sin(min(1, y / 110) * 2.6); rose(c, 64 + random.uniform(-.9, .9) * w + 8 * math.sin(y * .07), y, random.uniform(4.6, 7), random.choice([PINKR, (240, 166, 170)]))
c.done()
def tub(x, y, w, h, col, by): c = Cell(x, y, w, h); m = w / 2; c.poly([(m - w * .32, h * .66), (m + w * .32, h * .66), (m + w * .24, h - 1), (m - w * .24, h - 1)], col, INK, 1.8); c.rect(m - w * .36, h * .62, m + w * .36, h * .7, mul(col, 1.12), INK, 1.4); by(c, m); c.done()
def ball(c, m): c.disc(m, 32, 29, DEEPG, INK, 1.8); [leafy(c, m + r * math.cos(a), 32 + r * math.sin(a), 3.4, GREEN) for r, a in ((27 * random.random() ** .5, random.uniform(0, 6.28)) for _ in range(300))]
def white(c, m): [leafy(c, random.uniform(5, 59), random.uniform(16, 52), random.uniform(4, 6.5), DEEPG) for _ in range(130)]; [(c.disc(x, y, 7.4, (244, 242, 230), (150, 156, 132), 1.2), [c.disc(x + random.uniform(-4, 4), y + random.uniform(-4, 4), 1.7, (222, 224, 206), None) for _ in range(6)]) for x, y in ((14, 24), (30, 14), (48, 22), (22, 38), (40, 36), (54, 40))]
tub(128, 336, 64, 96, CLAY, ball); tub(192, 336, 64, 80, (176, 130, 80), white)
c = Cell(256, 368, 128, 48)                                         # wrought iron rail
[c.line([(0, y), (128, y)], IRON, t) for y, t in ((3, 5), (45, 3))]
for k in range(8): x = 8 + k * 16; c.line([(x, 3), (x, 46)], IRON, 2.6); c.line([(x + 1 + 6 * math.sin(t * .5) * (1 - t / 16), 8 + t) for t in range(15)], IRON, 1.8)
c.done()
c = Cell(384, 368, 128, 80)                                         # fern
for k in range(9):
    a = math.pi * (.06 + .88 * k / 8); L = 62 + 12 * math.sin(k * 2.1); e = lambda t: (64 + L * t * math.cos(a), 79 - L * t * math.sin(a) + 20 * t * t * abs(math.cos(a)))
    c.line([e(t / 10) for t in range(11)], mul(GREEN, .7), 2)
    for t in range(2, 20): x, y = e(t / 20); s = 11 * math.sin(math.pi * min(1, .15 + t / 21)); [c.poly([(x, y), (x + s * math.cos(a + q) * .5 + 1.4, y - s * math.sin(a + q) * .5), (x + s * math.cos(a + q), y - s * math.sin(a + q))], mul(GREEN, random.uniform(.8, 1.2)), mul(GREEN, .5), .7) for q in (-1.1, 1.1)]
c.done()
c = Cell(128, 432, 128, 48)                                         # low flowers
for _ in range(300): x = random.uniform(2, 126); leafy(c, x, random.uniform(20 + 8 * math.sin(x * .1), 47), random.uniform(3.4, 6), GREEN, random.uniform(-2.4, -.7))
for _ in range(30): x, y, col = random.uniform(5, 123), random.uniform(10, 38), random.choice([(236, 142, 66), (238, 188, 84), (226, 104, 78)]); c.disc(x, y, 4, col, mul(col, .55), 1); c.disc(x, y, 1.5, (250, 226, 140), None)
c.done()
c = Cell(256, 416, 128, 48); c.rect(-3, -3, 131, 51, GREEN, None); [leafy(c, random.uniform(0, 128), random.uniform(0, 48), random.uniform(3, 4.8), GREEN if random.random() < .6 else DEEPG) for _ in range(620)]; c.done()     # clipped hedge
c = Cell(384, 448, 96, 60)                                          # iron bench with a cushion
[c.line(l, IRON, 3.4) for l in ([(8, 58), (8, 10), (48, 3), (88, 10), (88, 58)], [(4, 38), (92, 38)], [(8, 26), (88, 26)])]; [c.line([(14 + k * 8.5, 9), (18 + k * 8.5, 26)], IRON, 2) for k in range(9)]; c.rect(4, 36, 92, 42, (108, 112, 118), INK, 1.4); c.poly([(18, 16), (42, 14), (44, 37), (20, 38)], (236, 218, 214), INK, 1.6); [c.disc(random.uniform(23, 39), random.uniform(19, 34), 2, PINKR, None) for _ in range(8)]; c.done()
c = Cell(0, 480, 256, 32); x = 2                                    # edging of round stones
while x < 240: w = random.uniform(18, 28); h = random.uniform(16, 27); k = mul((172, 168, 154), random.uniform(.84, 1.12)); c.d.ellipse([x * Q, (32 - h) * Q, (x + w) * Q, (36 + h * .3) * Q], fill=k, outline=INK, width=7); c.line([(x + w * .28, 32 - h * .7), (x + w * .6, 32 - h * .8)], mul(k, 1.18), 3); x += w - 2
c.done()
c = Cell(256, 464, 128, 48); [leafy(c, x, y, random.uniform(3.6, 6.2), GREEN if random.random() < .5 else DEEPG) for x, y in ((q, random.random() ** 1.7 * (20 + 22 * abs(math.sin(q * .09 + 1)))) for q in (random.uniform(0, 128) for _ in range(480)))]; c.done()     # ivy that hangs from an eave

a = np.array(page).astype(float); rgb = a[..., :3]; known = a[..., 3] > 128
for _ in range(24):
    acc = np.zeros_like(rgb); n = np.zeros(known.shape)
    for ax, s in ((0, 1), (0, -1), (1, 1), (1, -1)): k = np.roll(known, s, ax); acc += np.roll(rgb, s, ax) * k[..., None]; n += k
    new = ~known & (n > 0); rgb[new] = acc[new] / n[new][:, None]; known |= new
old = Image.open(SHEET).convert('RGBA'); assert old.height >= 7 * S, 'run make_riad_layers.py first'
sheet = Image.new('RGBA', (5 * S, max(8 * S, old.height)), (255, 255, 255, 255)); sheet.paste(old, (0, 0)); sheet.paste(Image.fromarray(a.astype('uint8')), (0, 7 * S)); sheet.save(SHEET)
if len(sys.argv) > 1: o = Image.new('RGBA', (S, S), (120, 160, 90, 255)); o.alpha_composite(page); o.convert('RGB').resize((1280, 1280)).save(sys.argv[1])
