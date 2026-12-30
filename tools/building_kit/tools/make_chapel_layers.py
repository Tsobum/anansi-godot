# Draws layer 33 of the shared sheet: "chapel" cells (coloured glass, bells, copper, slate, portals, stall and store).
# Run after make_woods_layers.py and before make_watercolour.py. Cell positions match kit/chapel_parts.gd. Needs Pillow + numpy.
#   python3 tools/make_chapel_layers.py [PREVIEW.png]
import os, math, random, sys
import numpy as np
from PIL import Image, ImageDraw
HERE = os.path.dirname(os.path.abspath(__file__)); SHEET = HERE + '/../../../assets/buildings/surfaces.png'
S, Q = 512, 4; INK = (58, 38, 30); random.seed(41)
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
ROSY = [(226, 88, 104), (244, 178, 66), (92, 190, 196), (150, 100, 204), (124, 196, 98), (238, 128, 72)]; LILAC = [(168, 104, 214), (228, 110, 170), (110, 200, 150), (96, 158, 226), (244, 196, 92)]
def diamonds(w, h, s): return [[(x, y - s * 1.35), (x + s, y), (x, y + s * 1.35), (x - s, y)] for r in range(int(h / s / 1.35) + 2) for x in range(int(s) * (r % 2), w + int(s), int(s) * 2) for y in (r * s * 1.35,)]
c = Cell(0, 0, 64, 128); window(c, 3, 61, 2, 122, ROSY, diamonds(64, 128, 11)); c.rect(0, 119, 64, 127, mul(STONE, 1.08)); c.done()
c = Cell(64, 0, 64, 128)                                            # flowing petals
cells = []
for k in range(5):
    y = 116 - k * 22
    for s in (-1, 1): cells += [[(32, y + 14), (32 + s * 11, y + 2), (32 + s * 10, y - 12), (32, y - 22)], [(32 + s * 11, y + 14), (32 + s * 32, y + 6), (32 + s * 32, y - 16), (32 + s * 10, y - 8)]]
window(c, 3, 61, 2, 122, LILAC, cells); c.rect(0, 119, 64, 127, mul(STONE, 1.08)); c.done()
c = Cell(128, 0, 96, 128); c.poly(lancet(3, 93, 2, 122), STONE, INK, 1.8)                # two lights and a small rose above
for x0, x1 in ((10, 45), (51, 86)): p = lancet(x0, x1, 46, 118); glass(c, p, LILAC if x0 < 40 else ROSY[::-1], [[(a + x0, b + 44) for a, b in q] for q in diamonds(36, 80, 9)]); c.poly(p, None, INK, 1.4)
for i in range(6): a = i * math.pi / 3; c.disc(48 + 9 * math.cos(a), 32 + 9 * math.sin(a), 6, ROSY[i], LEAD, 1.4)
c.disc(48, 32, 4.4, (250, 220, 130), LEAD, 1.2); c.rect(0, 119, 96, 127, mul(STONE, 1.08)); c.done()
c = Cell(224, 0, 96, 96); c.disc(48, 48, 47, STONE, INK, 1.8); c.disc(48, 48, 40, LEAD, INK, 1.4)                                   # rose window
for i in range(12):
    a = i * math.pi / 6; p = [(48 + r * math.cos(a + t), 48 + r * math.sin(a + t)) for r, t in ((13, -.18), (25, -.23), (36, -.16), (39, 0), (36, .16), (25, .23), (13, .18))]; c.poly(p, mul(ROSY[i % 6], 1.05), LEAD, 1.2); b = a + math.pi / 12; c.disc(48 + 37 * math.cos(b), 48 + 37 * math.sin(b), 2.6, LILAC[i % 5], None)
c.disc(48, 48, 11, (250, 214, 116), LEAD, 1.6); c.disc(48, 48, 5, (232, 110, 90), LEAD, 1.2); c.done()
c = Cell(320, 0, 64, 64); c.disc(32, 32, 31, STONE, INK, 1.8); c.disc(32, 32, 24, LEAD, INK, 1.4)                                   # round window with a sun
for i in range(8): a = i * math.pi / 4 + .39; c.poly([(32 + r * math.cos(a + t), 32 + r * math.sin(a + t)) for r, t in ((9, -.3), (22, -.32), (22, .32), (9, .3))], [(110, 178, 214), (246, 206, 96)][i % 2], LEAD, 1.2)
c.disc(32, 32, 8, (252, 226, 130), LEAD, 1.4); c.done()
c = Cell(320, 64, 64, 64); c.rect(-3, -3, 67, 67, mul(STONE, .94), None)                                                             # open gallery
for x in (3, 34): p = lancet(x, x + 27, 4, 64); c.poly(p, STONE, INK, 1.6); c.poly(lancet(x + 4, x + 23, 11, 68), (66, 58, 60), INK, 1.4)
c.done()
c = Cell(384, 0, 128, 128); c.rect(-3, -3, 131, 131, mul(STONE, .97), None); p = lancet(14, 114, 6, 122); c.poly(p, mul(STONE, 1.1), INK, 2.2); c.poly(lancet(25, 103, 20, 122), (70, 62, 66), INK, 2)     # bell in its arch
c.rect(24, 44, 104, 51, OAK, INK, 1.6); c.rect(59, 48, 69, 58, IRON, INK, 1.4); c.poly([(64 - 9, 57), (73, 57), (80, 68), (82, 88), (92, 100), (36, 100), (46, 88), (48, 68)], (226, 172, 66), INK, 2.2); c.line([(55, 64), (52, 88)], (252, 222, 130), 4.5); c.rect(35, 97, 93, 103, (206, 150, 54), INK, 1.6); c.disc(64, 107, 5.5, (150, 100, 44), INK, 1.4)
c.rect(-3, 118, 131, 131, mul(STONE, 1.08)); c.done()
def shingles(x, y, col, rows, per, ribs=None, wave=False):
    c = Cell(x, y, 128, 128); c.rect(-3, -3, 131, 131, col, None); h = 128 / rows; w = 128 / per
    for r in range(rows):
        for i in range(-1, per + 1):
            a = i * w + w / 2 * (r % 2) * (not wave); k = mul(col, random.uniform(.86, 1.14))
            if wave: c.rect(a, r * h, a + w, r * h + h, k, None); c.rect(a + w * .16, r * h, a + w * .48, r * h + h, mul(k, 1.18), None); c.line([(a + w - 1, r * h), (a + w - 1, r * h + h)], mul(col, .5), 2.4); c.line([(a, r * h + h - 1), (a + w * .5, r * h + h + 1.5), (a + w, r * h + h - 1)], INK, 1.6)
            else: c.rect(a, r * h, a + w, r * h + h, k, mul(col, .46), 1.5)
    if ribs:
        for u in ribs: c.rect(u - 5, -3, u + 5, 131, (222, 164, 82), INK, 1.8); c.line([(u - 1.5, 0), (u - 1.5, 128)], (248, 210, 130), 1.8)
    c.done()
shingles(0, 128, COPPER, 5, 4, (0, 128)); shingles(128, 128, (92, 110, 138), 8, 7)
c = Cell(256, 128, 128, 128); c.rect(-3, -3, 131, 131, (186, 104, 70), None)                                                         # copper sheets with standing seams
for i in range(9): c.rect(i * 14.3, -3, i * 14.3 + 14.3, 131, mul((186, 104, 70), random.uniform(.88, 1.12)), None); c.line([(i * 14.3, 0), (i * 14.3, 128)], INK, 2.2); c.line([(i * 14.3 + 2, 0), (i * 14.3 + 2, 128)], (222, 146, 104), 1.6); [c.line([(i * 14.3, y), (i * 14.3 + 14.3, y)], mul(COPPER, .62), 1.2) for y in (random.uniform(10, 118),)]
c.done()
c = Cell(384, 128, 128, 128)                                                                                                       # portal with stepped arches
for k, f in ((0, 1.08), (8, .84), (15, 1.02), (22, .74)): c.poly(lancet(4 + k, 124 - k, 2 + k * 1.35, 132), mul(STONE, f), INK, 1.8)
p = lancet(33, 95, 44, 132); c.poly(p, (150, 96, 58), INK, 2)
for x in range(41, 95, 9): c.line([(x, 66 + abs(x - 64) * .2), (x, 128)], mul((150, 96, 58), .66), 1.4)
c.line([(64, 46), (64, 128)], INK, 2.4)
for y in (80, 108): [c.line([(64 + s * 4, y), (64 + s * 26, y)], IRON, 4) for s in (-1, 1)]
for s in (-1, 1): c.disc(64 + s * 6, 95, 2.8, GOLD, INK, 1)
c.done()
shingles(0, 256, (204, 98, 62), 8, 10, wave=True)
c = Cell(128, 256, 48, 96); c.poly([(3, 3), (45, 3), (45, 74), (24, 93), (3, 74)], (184, 48, 44), INK, 1.8); c.line([(8, 6), (8, 72), (24, 86), (40, 72), (40, 6)], GOLD, 2.6); c.rect(1, 0, 47, 6, GOLD, INK, 1.2); c.poly([(24, 34), (32, 45), (24, 56), (16, 45)], GOLD, INK, 1.2); c.done()     # plain banner
c = Cell(176, 256, 80, 96)                                                                                                         # brass works on a wall
for l in ([(20, 50), (20, 8), (34, 8), (34, 2)], [(56, 50), (56, 20), (70, 20), (70, 4)], [(26, 74), (26, 96)], [(56, 74), (56, 96)], [(66, 62), (80, 62)]): c.line(l, INK, 9); c.line(l, COPPER, 6); c.line([(a - 1.4, b) for a, b in l], (228, 160, 112), 1.8)
c.rect(10, 42, 68, 80, (212, 154, 72), INK, 2.2); c.rect(14, 46, 64, 76, None, mul(GOLD, .7), 1.6); c.disc(38, 61, 11.5, (244, 234, 206), INK, 2); c.line([(38, 61), (44, 54)], INK, 1.8); [c.disc(x, y, 2, (246, 208, 120), INK, .8) for x in (15, 63) for y in (47, 75)]; c.done()
c = Cell(256, 256, 128, 48); c.rect(-3, -3, 131, 9, mul(STONE, 1.08)); c.rect(-3, 40, 131, 51, mul(STONE, 1.02))                       # pierced parapet
for i in range(6): x = i * 21.33; c.rect(x, 8, x + 21.33, 41, STONE, None); p = lancet(x + 4, x + 17.3, 13, 40); c.poly(p, (112, 98, 90), INK, 1.4); c.disc(x, 14, 2.2, (112, 98, 90), None)
c.done()
c = Cell(256, 304, 128, 48); c.rect(-3, -3, 131, 51, mul(STONE, .98), None); c.rect(-3, -3, 131, 12, mul(STONE, 1.12))                  # row of small arches under a cornice
for i in range(8): x = i * 16; c.d.pieslice([(x + 1.5) * Q, 18 * Q, (x + 14.5) * Q, 44 * Q], 180, 360, fill=mul(STONE, .7), outline=INK, width=6)
c.done()
c = Cell(384, 256, 48, 96); window(c, 2, 46, 2, 92, [(112, 160, 204), (140, 184, 220), (96, 140, 190), (232, 196, 116)], diamonds(48, 96, 9), 6); c.rect(0, 89, 48, 95, mul(STONE, 1.08)); c.done()
c = Cell(432, 256, 80, 96); c.poly(lancet(3, 77, 2, 99), STONE, INK, 2); p = lancet(14, 66, 18, 99); c.poly(p, (146, 98, 62), INK, 1.8)       # small door
for x in range(22, 66, 9): c.line([(x, 36 + abs(x - 40) * .4), (x, 96)], mul(OAK, .7), 1.3)
for y in (52, 80): c.line([(16, y), (56, y)], IRON, 3.6)
c.disc(58, 68, 2.8, GOLD, INK, 1); c.done()
c = Cell(0, 384, 128, 96); c.rect(-3, -3, 131, 99, (78, 58, 46), None); c.line([(0, 14), (128, 14)], (222, 200, 160), 1.6)                 # stall with clothes on a line
for i, col in enumerate(((226, 212, 180), (112, 150, 190), (196, 84, 74), (138, 168, 112), (232, 190, 96))): x = 6 + i * 24; c.poly([(x, 14), (x + 20, 14), (x + 21, 24), (x + 16, 24), (x + 17, 44 + i % 3 * 5), (x + 3, 44 + i % 3 * 5), (x + 4, 24), (x - 1, 24)], col, INK, 1.5)
c.rect(-3, 54, 131, 62, mul(OAK, 1.2)); [c.rect(i * 14.2, 62, i * 14.2 + 14.2, 99, mul(OAK, random.uniform(.86, 1.08)), INK, 1.5) for i in range(9)]
[c.rect(x, 0, x + 6, 99, OAK, INK, 1.6) for x in (0, 122)]; c.done()
c = Cell(128, 384, 128, 96); c.rect(-3, -3, 131, 99, (74, 56, 46), None); c.rect(-3, 44, 131, 50, mul(OAK, 1.15))                          # store: crates, loaves, logs
for i in range(3): x = 10 + i * 38; c.rect(x, 18, x + 32, 44, mul((190, 144, 92), random.uniform(.9, 1.1)), INK, 1.6); c.line([(x, 31), (x + 32, 31)], mul(OAK, .7), 1.4); [c.disc(x + 6 + j * 7, 16, 5, random.choice([(206, 150, 82), (150, 172, 84), (204, 96, 66)]), INK, 1) for j in range(4)]
for r in range(4):
    for i in range(9 - r % 2): c.disc(12 + i * 13 + 6.5 * (r % 2), 90 - r * 10.5, 6.6, mul((176, 126, 80), random.uniform(.85, 1.1)), INK, 1.5); c.disc(12 + i * 13 + 6.5 * (r % 2), 90 - r * 10.5, 3, None, mul(OAK, .75), 1)
[c.rect(x, 0, x + 6, 99, OAK, INK, 1.6) for x in (0, 122)]; c.done()
c = Cell(384, 384, 128, 128)                                                                                                       # leaves of a pergola, loose at the edge
for _ in range(620):
    x, y = random.uniform(4, 124), min(121, max(6, random.gauss(62, 34))); a = random.uniform(0, 6.28); s = random.uniform(5, 9); col = mul((112, 150, 62), random.uniform(.68, 1.28)); c.poly([(x, y), (x + s * math.cos(a - .5), y + s * math.sin(a - .5)), (x + 1.7 * s * math.cos(a), y + 1.7 * s * math.sin(a)), (x + s * math.cos(a + .5), y + s * math.sin(a + .5))], col, mul(col, .5), .9)
c.done()

a = np.array(page).astype(float); rgb = a[..., :3]; known = a[..., 3] > 128
for _ in range(24):
    acc = np.zeros_like(rgb); n = np.zeros(known.shape)
    for ax, s in ((0, 1), (0, -1), (1, 1), (1, -1)): k = np.roll(known, s, ax); acc += np.roll(rgb, s, ax) * k[..., None]; n += k
    new = ~known & (n > 0); rgb[new] = acc[new] / n[new][:, None]; known |= new
sheet = Image.open(SHEET).convert('RGBA'); assert sheet.height >= 7 * S, 'run make_woods_layers.py first'
sheet.paste(Image.fromarray(a.astype('uint8')), (3 * S, 6 * S)); sheet.save(SHEET)
if len(sys.argv) > 1: o = Image.new('RGBA', (S, S), (120, 160, 90, 255)); o.alpha_composite(page); o.convert('RGB').resize((1280, 1280)).save(sys.argv[1])
