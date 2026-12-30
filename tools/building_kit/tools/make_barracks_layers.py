# Draws layer 39 of the shared sheet: "barracks" cells (rubble wall, worn thatch, mixed slates, weapon racks, targets, lit half-timber, flags, iron cresting).
# Run after make_granary_layers.py and before make_watercolour.py. Cell positions match kit/barracks_parts.gd. Needs Pillow + numpy.
#   python3 tools/make_barracks_layers.py [PREVIEW.png]
import os, math, random, sys
import numpy as np
from PIL import Image, ImageDraw
HERE = os.path.dirname(os.path.abspath(__file__)); SHEET = HERE + '/../../../assets/buildings/surfaces.png'
S, Q = 512, 4; INK = (58, 38, 30); random.seed(97)
def mul(c, f): return tuple(max(0, min(255, int(v * f))) for v in c[:3])
OAK = (134, 90, 58); CREAM = (234, 220, 188); IRON = (84, 88, 98); STEEL = (192, 200, 210); DARK = (58, 48, 48); BLOCK = (204, 196, 178); AMBER = (250, 200, 96); LEAD = (112, 78, 44); STRAW = (222, 184, 104)
page = Image.new('RGBA', (S, S))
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
def around(c, x0, x1, y0, y1, w=8, n=7):                            # stones around an arched opening
    r = (x1 - x0) / 2; cx = x0 + r; cy = y0 + r
    for k in range(n): a, b = math.pi * k / n, math.pi * (k + 1) / n; c.poly([(cx - q * math.cos(t), cy - q * math.sin(t)) for q, t in ((r, a), (r + w, a), (r + w, b), (r, b))], mul(BLOCK, random.uniform(.88, 1.1)), INK, 1.3)
    m = max(2, int((y1 - cy) / 12)); h = (y1 - cy) / m
    for k in range(m):
        for s, x in ((-1, x0), (1, x1)): q = w + 2 * (k % 2) - 1; c.rect(min(x, x + s * q), cy + k * h, max(x, x + s * q), cy + k * h + h, mul(BLOCK, random.uniform(.88, 1.1)), INK, 1.3)
def diamonds(c, x0, y0, x1, y1, step=8):                            # lit leaded glass
    c.rect(x0, y0, x1, y1, AMBER, None); m = Image.new('RGBA', c.im.size); d = ImageDraw.Draw(m)
    for k in range(-20, 40): [d.line([((x0 + k * step) * Q, y0 * Q), ((x0 + k * step + s * (y1 - y0) * .7) * Q, y1 * Q)], fill=LEAD + (255,), width=int(1.3 * Q)) for s in (-1, 1)]
    b = (int(x0 * Q), int(y0 * Q), int(x1 * Q), int(y1 * Q)); c.im.alpha_composite(m.crop(b), b[:2]); c.rect(x0, y0, x1, y1, None, mul(OAK, .8), 4); c.rect(x0 - 2, y0 - 2, x1 + 2, y1 + 2, None, INK, 1.2)

W, H = 192, 128; c = Cell(0, 0, W, H); MORTAR = (214, 208, 194); c.rect(-3, -3, W + 3, H + 3, MORTAR, None)     # pale wall with stones showing here and there; it repeats
for _ in range(90): x, y = random.uniform(0, W), random.uniform(0, H); c.disc(x, y, random.uniform(4, 12), mul(MORTAR, random.uniform(.95, 1.04)), None)
for r in range(16):
    x = random.uniform(0, 14)
    while x < W:
        w = random.uniform(9, 19)
        if random.random() < .68:
            f = mul(random.choice([(196, 186, 168), (184, 178, 168), (206, 192, 164), (176, 172, 166), (200, 178, 150)]), random.uniform(.92, 1.08)); y = r * 8 + random.uniform(0, 1.4)
            for dx in (0, -W): c.d.rounded_rectangle([(x + dx) * Q, y * Q, (x + w + dx) * Q, (y + 6) * Q], 2 * Q, fill=f, outline=mul(f, .56), width=4)
        x += w + random.uniform(2, 9)
c.done()
W, H = 192, 128; c = Cell(192, 0, W, H)                             # worn thatch with a ragged edge, moss and stones
c.rect(-3, -3, W + 3, H - 12, STRAW, None)
for row in range(12):
    y = row * 11
    for _ in range(150): x = random.uniform(-2, W + 2); l = random.uniform(9, 21); f = mul(STRAW, random.uniform(.74, 1.14)); y1 = min(H - 1, y + l + random.uniform(0, 5)); c.line([(x, y - 3), (x + random.uniform(-2, 2), y1)], f, random.uniform(1.2, 2.6))
    for _ in range(26): x = random.uniform(0, W); c.line([(x, y + 6), (x + random.uniform(-1.5, 1.5), y + 14)], mul(STRAW, .55), .9)
for x, y in ((58, 62), (150, 88), (28, 92)): c.poly([(x, y), (x + 13, y - 2), (x + 15, y + 9), (x + 2, y + 11)], (104, 74, 50), INK, 1.2); [c.line([(x + k * 4, y), (x + k * 4 + 1, y + 11)], (60, 42, 32), 1) for k in range(1, 4)]
for x, y, k in ((44, 48, 1), (112, 92, 1.3), (160, 60, .9), (128, 16, 1.1), (14, 24, .7)):
    for _ in range(int(34 * k)): g = mul(random.choice([(120, 142, 62), (136, 154, 74), (102, 126, 56)]), random.uniform(.88, 1.12)); c.disc(x + random.gauss(0, 9 * k), y + random.gauss(0, 6 * k), random.uniform(1.5, 4), g, None)
for x, y, r in ((30, 60, 5), (72, 30, 5), (84, 80, 7), (134, 70, 8), (172, 34, 6), (100, 46, 4), (176, 102, 5), (52, 104, 5)): c.poly([(x - r, y + r * .5), (x - r * .7, y - r * .5), (x + r * .3, y - r * .8), (x + r, y - r * .1), (x + r * .8, y + r * .6)], (168, 166, 158), INK, 1.2); c.poly([(x - r * .7, y - r * .4), (x + r * .3, y - r * .7), (x + r * .5, y - r * .1), (x - r * .4, y + r * .1)], (194, 192, 184), None)
c.done()
c = Cell(384, 0, 128, 128); c.rect(-3, -3, 131, 131, (84, 94, 112), None)                       # slates of many greys and blues, some rusty
for r in range(12):
    for i in range(-1, 11):
        x = i * 12.8 + 6.4 * (r % 2); f = mul(random.choice([(124, 138, 160)] * 5 + [(142, 150, 160)] * 3 + [(110, 124, 150)] * 3 + [(158, 142, 132)]), random.uniform(.88, 1.1)); random.seed(r * 31 + i % 10); c.rect(x + .4, r * 10.7, x + 12.2, r * 10.7 + 11 + random.uniform(-1, .6), f, mul(f, .5), 1.2)
random.seed(98); c.done()
WOOD = (128, 82, 54)
def spear(c, x, y, y1, k=1): c.line([(x, y + 12), (x, y1)], INK, 4); c.line([(x, y + 12), (x, y1)], WOOD, 2.4); c.poly([(x, y), (x + 4.5 * k, y + 11), (x, y + 17), (x - 4.5 * k, y + 11)], STEEL, INK, 1.3); c.line([(x, y + 2), (x, y + 15)], mul(STEEL, .76), 1)
def halberd(c, x, y, y1): spear(c, x, y, y1, .8); c.poly([(x + 1, y + 20), (x + 13, y + 14), (x + 14, y + 32), (x + 1, y + 27)], STEEL, INK, 1.3); c.poly([(x - 1, y + 21), (x - 10, y + 24), (x - 1, y + 27)], STEEL, INK, 1.3)
def axe(c, x, y, y1): c.line([(x, y), (x, y1)], INK, 5); c.line([(x, y), (x, y1)], WOOD, 3); [c.poly([(x + s, y + 7), (x + s * 14, y), (x + s * 16, y + 22), (x + s, y + 16)], STEEL, INK, 1.4) for s in (-1, 1)]
def sword(c, x, y, y1): c.poly([(x - 3.4, y + 17), (x + 3.4, y + 17), (x + 2.8, y1 - 7), (x, y1), (x - 2.8, y1 - 7)], STEEL, INK, 1.3); c.line([(x, y + 18), (x, y1 - 8)], mul(STEEL, .74), 1.1); c.line([(x, y + 4), (x, y + 15)], INK, 4.6); c.line([(x, y + 4), (x, y + 15)], (120, 62, 48), 2.8); c.line([(x - 8, y + 16), (x + 8, y + 16)], INK, 4.6); c.line([(x - 7, y + 16), (x + 7, y + 16)], (170, 160, 140), 2.6); c.disc(x, y + 3, 3, (176, 168, 150))
def shield(c, x, y, r): c.disc(x, y, r, (138, 78, 56), INK, 1.6); c.poly([(x, y - r), (x + r * .7, y - r * .7), (x + r, y), (x, y)], (122, 126, 132), None); c.poly([(x, y + r), (x - r * .7, y + r * .7), (x - r, y), (x, y)], (122, 126, 132), None); c.disc(x, y, r, None, IRON, 3.4); c.disc(x, y, r, None, INK, 1.1); c.disc(x, y, r * .28, STEEL)
def rack(c, w, h, y0, y1): [beam(c, [(2, y), (w - 2, y)], WOOD, 5.5) for y in (y0, y1)]; [beam(c, [(x, y0 - 8), (x, h + 4)], mul(WOOD, 1.08), 7) for x in (7, w - 7)]
c = Cell(0, 128, 128, 128); halberd(c, 26, 8, 122); spear(c, 46, 26, 122, .9); spear(c, 66, 0, 122, 1.1); spear(c, 86, 20, 122, .9); spear(c, 104, 8, 122); rack(c, 128, 128, 66, 108); shield(c, 100, 98, 19); c.done()
c = Cell(128, 128, 96, 128); axe(c, 28, 10, 122); sword(c, 50, 26, 108); axe(c, 72, 24, 122); rack(c, 96, 128, 58, 106); c.done()
c = Cell(224, 128, 128, 96); rack(c, 128, 96, 22, 72); [sword(c, x, y, z) for x, y, z in ((52, 2, 84), (70, 12, 64), (86, 8, 78), (104, 2, 88))]; shield(c, 26, 60, 21); c.done()
c = Cell(352, 128, 80, 80)                                          # target, front and back
c.disc(40, 40, 38, (222, 180, 96), INK, 1.8); [c.disc(40, 40, r, f, mul(f, .7), .9) for r, f in ((33, (232, 196, 116)), (28, (196, 82, 58)), (22, (236, 206, 134)), (16, (196, 82, 58)), (10, (236, 206, 134)), (5, (190, 70, 50)))]
for x, y, a, b in ((34, 36, 6, 22), (46, 44, 72, 60), (40, 26, 30, 4)): c.line([(x, y), (a, b)], INK, 3); c.line([(x, y), (a, b)], (176, 124, 78), 1.6); c.disc(a, b, 3.4, (226, 218, 206), INK, 1)
c.done(); c = Cell(432, 128, 80, 80); c.disc(40, 40, 38, (196, 148, 88), INK, 1.8); [c.line([(x, 40 - math.sqrt(max(0, 1296 - (x - 40) ** 2))), (x, 40 + math.sqrt(max(0, 1296 - (x - 40) ** 2)))], (128, 88, 54), 1.3) for x in range(10, 74, 9)]; [beam(c, [(8 + abs(y - 40) * .2, y), (72 - abs(y - 40) * .2, y)], OAK, 6) for y in (24, 56)]; c.done()
c = Cell(224, 224, 128, 32); I = (74, 78, 92); c.line([(0, 28), (128, 28)], I, 3)                  # iron cresting
for k in range(4): x = 16 + k * 32; c.line([(x, 28), (x, 8)], I, 2.6); c.poly([(x, 0), (x + 4, 8), (x, 13), (x - 4, 8)], I, None); [c.disc(x + s * 8, 20, 6.4, None, I, 2) for s in (-1, 1)]; c.line([(x + 16, 28), (x + 16, 13)], I, 2); c.disc(x + 16, 12, 2, I, None)
c.done()
c = Cell(352, 208, 160, 32); c.rect(-3, -3, 163, 9, mul(BLOCK, 1.02), INK, 1.4); c.rect(-3, 9, 163, 35, (120, 112, 104), None)     # corbels in a row
for k in range(8): x = k * 20 + 4; c.poly([(x, 8), (x + 12, 8), (x + 12, 20), (x + 9, 28), (x + 3, 28), (x, 20)], mul(BLOCK, random.uniform(.9, 1.06)), INK, 1.4)
c.done()
for x, bars in ((0, 0), (48, 1)):                                   # small square-headed windows, open or barred
    c = Cell(x, 256, 48, 64); c.rect(5, 2, 43, 13, mul(BLOCK, 1.05), INK, 1.4); c.rect(3, 53, 45, 62, mul(BLOCK, 1.08), INK, 1.4); [c.rect(a, 13 + k * 13.3, a + 9 + (k % 2), 26.3 + k * 13.3, mul(BLOCK, random.uniform(.9, 1.08)), INK, 1.3) for a in (5, 33) for k in range(3)]; c.rect(14, 13, 34, 53, DARK, INK, 1.6)
    c.line([(16, 15), (16, 51)], (92, 84, 84), 2)
    if bars: [c.line([(u, 13), (u, 53)], (142, 146, 154), 1.8) for u in (19, 24, 29)]; [c.line([(14, v), (34, v)], (142, 146, 154), 1.6) for v in (26, 40)]
    c.done()
c = Cell(96, 256, 40, 72); around(c, 11, 29, 11, 60, 8, 5); c.poly(arch(11, 29, 11, 60), DARK, INK, 1.5); c.line([(13, 22), (13, 58)], (92, 84, 84), 1.6); c.rect(4, 60, 36, 68, mul(BLOCK, 1.08), INK, 1.4); c.done()     # arched window
c = Cell(136, 256, 80, 112); around(c, 14, 66, 14, 113, 11, 9); c.poly(arch(14, 66, 14, 113), OAK, INK, 1.8)     # door with iron straps
[c.line([(u, 24 if 22 < u < 58 else 34), (u, 111)], mul(OAK, .6), 1.4) for u in (24, 34, 44, 54)]; [(c.line([(16, y), (58, y)], INK, 6.4), c.line([(16, y), (57, y)], IRON, 4)) for y in (44, 74, 100)]; c.disc(57, 64, 4, None, IRON, 2.6); c.done()
c = Cell(216, 256, 80, 96); around(c, 12, 68, 12, 97, 11, 9); c.poly(arch(12, 68, 12, 97), (66, 54, 52), INK, 1.8); c.poly(arch(20, 68, 18, 97), (44, 36, 38), None); c.done()     # open arch
def plaster(c, w, h): c.rect(-3, -3, w + 3, h + 3, CREAM, None); [c.disc(random.uniform(0, w), random.uniform(0, h), random.uniform(3, 12), mul(CREAM, random.uniform(.96, 1.03)), None) for _ in range(30)]
c = Cell(296, 256, 128, 112); plaster(c, 128, 112); [beam(c, [(u, -4), (u, 116)], OAK, 8) for u in (3, 40, 88, 125)]; beam(c, [(8, 104), (36, 40)], OAK, 7); beam(c, [(120, 104), (92, 40)], OAK, 7); beam(c, [(40, 82), (88, 82)], OAK, 7); diamonds(c, 48, 18, 80, 74); [beam(c, [(-4, y), (132, y)], mul(OAK, .95), 9) for y in (4, 107)]; c.done()     # half-timber with a lit window
c = Cell(424, 256, 88, 112); plaster(c, 88, 112); [beam(c, [(u, -4), (u, 116)], OAK, 8) for u in (3, 44, 85)]; beam(c, [(8, 34), (40, 100)], OAK, 7); beam(c, [(80, 34), (48, 100)], OAK, 7); beam(c, [(3, 30), (85, 30)], OAK, 6); [beam(c, [(-4, y), (92, y)], mul(OAK, .95), 9) for y in (4, 107)]; c.done()     # and without
c = Cell(0, 368, 192, 112); plaster(c, 192, 112); [beam(c, [(u, 10), (u, 112)], OAK, 8) for u in (36, 72, 120, 156)]; beam(c, [(20, 66), (172, 66)], OAK, 7); beam(c, [(40, 104), (68, 70)], OAK, 6); beam(c, [(152, 104), (124, 70)], OAK, 6); diamonds(c, 80, 26, 112, 92); beam(c, [(-4, 107), (196, 107)], OAK, 9); beam(c, [(0, 110), (96, -2)], mul(OAK, .95), 11); beam(c, [(192, 110), (96, -2)], mul(OAK, .95), 11); c.done()     # gable
c = Cell(192, 368, 64, 80); plaster(c, 64, 80); beam(c, [(20, 22), (44, 22)], OAK, 6); diamonds(c, 17, 32, 47, 70, 7); [beam(c, [(u, 28), (u, 84)], OAK, 7) for u in (4, 60)]; beam(c, [(-4, 76), (68, 76)], OAK, 7); beam(c, [(0, 32), (32, -2)], OAK, 8); beam(c, [(64, 32), (32, -2)], OAK, 8); c.done()     # front of a dormer
def flag(x, y, a, b):                                               # swallow-tailed flag; pole at the left
    c = Cell(x, y, 96, 48); top = [(k * 9.6, 4 + 4 * math.sin(k * .75)) for k in range(11)]; low = [(k * 9.6, 32 + 5 * math.sin(k * .75) - k * .3) for k in range(11)]; l = top + [(66, 22)] + low[::-1]; c.poly(l, a, None)
    if b:
        for k in range(0, 10, 3):
            for q in (0, 1):
                if (k // 3 + q) % 2: m = lambda i, t: (top[i][0], top[i][1] + (low[i][1] - top[i][1]) * t); c.poly([m(i, q / 2) for i in range(k, min(10, k + 3) + 1)] + [m(i, (q + 1) / 2) for i in range(min(10, k + 3), k - 1, -1)], b, None)
        c.d.polygon([(v * Q, w * Q) for v, w in (top[10], (66, 22), low[10])], fill=(0, 0, 0, 0))
    else: [c.poly([top[k], top[k + 1], low[k + 1], low[k]], mul(a, 1.14 if k % 4 else .86), None) for k in (1, 4, 5)]; c.d.polygon([(v * Q, w * Q) for v, w in (top[10], (66, 22), low[10])], fill=(0, 0, 0, 0))
    c.poly(l, None, INK, 1.5); c.done()
GREEN = (74, 128, 84); PALE = (232, 224, 196)
flag(256, 368, GREEN, PALE); flag(352, 368, (196, 66, 60), None); flag(256, 416, (92, 104, 140), None)
c = Cell(448, 368, 48, 96); s = [(4, 6), (44, 6), (44, 78), (24, 93), (4, 78)]; c.poly(s, GREEN, None); c.rect(4, 6, 24, 34, PALE, None); c.rect(24, 34, 44, 62, PALE, None); c.poly([(4, 62), (24, 62), (24, 93), (4, 78)], PALE, None); c.poly(s, None, INK, 1.6); beam(c, [(0, 5), (48, 5)], OAK, 4.5); c.done()     # hanging banner
c = Cell(352, 416, 96, 48)                                          # striped awning with a scalloped hem
for k in range(6): f = (206, 74, 64) if k % 2 == 0 else (240, 230, 206); c.rect(k * 16, -3, k * 16 + 16, 38, f, None); c.disc(k * 16 + 8, 38, 8, f, INK, 1.2); c.rect(k * 16 + .5, 26, k * 16 + 15.5, 38, f, None); c.line([(k * 16, 0), (k * 16, 38)], INK, 1)
c.done()

a = np.array(page).astype(float); rgb = a[..., :3]; known = a[..., 3] > 128
for _ in range(24):
    acc = np.zeros_like(rgb); n = np.zeros(known.shape)
    for ax, s in ((0, 1), (0, -1), (1, 1), (1, -1)): k = np.roll(known, s, ax); acc += np.roll(rgb, s, ax) * k[..., None]; n += k
    new = ~known & (n > 0); rgb[new] = acc[new] / n[new][:, None]; known |= new
sheet = Image.open(SHEET).convert('RGBA'); assert sheet.height >= 8 * S, 'run make_dock_layers.py first'
sheet.paste(Image.fromarray(a.astype('uint8')), (4 * S, 7 * S)); sheet.save(SHEET)
if len(sys.argv) > 1: o = Image.new('RGBA', (S, S), (120, 160, 90, 255)); o.alpha_composite(page); o.convert('RGB').resize((1280, 1280)).save(sys.argv[1])
