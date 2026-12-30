# Draws layer 31 of the shared sheet: "market" cells (cloth roofs, big tent, goods, rugs, shelves, iron gate).
# Run after make_arena_layers.py and before make_watercolour.py. Cell positions match kit/market_parts.gd. Needs Pillow + numpy.
#   python3 tools/make_market_layers.py [PREVIEW.png]
import os, math, random, sys
import numpy as np
from PIL import Image, ImageDraw
HERE = os.path.dirname(os.path.abspath(__file__)); SHEET = HERE + '/../../../assets/buildings/surfaces.png'
S, Q = 512, 4; INK = (58, 38, 30); random.seed(31)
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
FRUIT = [(122, 164, 62), (204, 66, 48), (226, 140, 48), (220, 184, 70)]
c = Cell(0, 0, 256, 64)                                            # four open boxes of fruit and spice, from above
for k in range(4):
    x = k * 64; c.rect(x + 2, 2, x + 62, 62, OAK, INK, 2); c.rect(x + 7, 7, x + 57, 57, DARK)
    for _ in range(30): c.disc(x + random.uniform(12, 52), random.uniform(12, 52), random.uniform(5, 7), mul(FRUIT[k], random.uniform(.82, 1.18)), mul(FRUIT[k], .5), 1)
c.done()
def scallop(n, y, d): 
    p = []
    for i in range(n): p += [((i + .5 - .5 * math.cos(math.pi * t / 6)) * 96 / n, y + d * math.sin(math.pi * t / 6)) for t in range(7)]
    return p
def cloth(x, y, stripes, trim=None, patches=()):                   # roof cloth: ridge at the top, scalloped rim at the bottom
    c = Cell(x, y, 96, 96); shape = [(0, -2), (96, -2), (96, 82)] + scallop(6, 82, 11)[::-1] + [(0, 82)]
    k = Cell(0, 0, 96, 96); u = 0; tot = sum(w for w, _ in stripes)
    for w, col in stripes: k.rect(u * 96 / tot, -3, (u + w) * 96 / tot, 99, col, None); u += w
    for i in range(5): a = 10 + i * 19; k.line([(a, -2), (a + random.uniform(-3, 3), 40), (a + random.uniform(-4, 4), 96)], (0, 0, 0, 255), .01)
    for px, py, w, h in patches: k.rect(px, py, px + w, py + h, (176, 156, 116), INK, 1.4); [k.line([(px + q, py - 2), (px + q, py + 3)], INK, 1) or k.line([(px + q, py + h - 3), (px + q, py + h + 2)], INK, 1) for q in range(3, int(w), 5)]
    im = np.array(k.im).astype(float); xs = np.linspace(0, 1, 96 * Q); fold = 1 + .07 * np.sin(xs * 31 + 1) + .05 * np.sin(xs * 13); im[..., :3] = np.clip(im[..., :3] * fold[None, :, None], 0, 255); k.im = Image.fromarray(im.astype('uint8'))
    k.d = ImageDraw.Draw(k.im)
    if trim: k.line([(0, 78), (96, 78)], trim, 3)
    m = Image.new('L', c.im.size); ImageDraw.Draw(m).polygon([(a * Q, b * Q) for a, b in shape], fill=255); c.im.paste(k.im, (0, 0), m); c.line(scallop(6, 82, 11), INK, 1.8); c.done()
two = lambda a, b, n: [(1, a if i % 2 == 0 else b) for i in range(n)]
cloth(0, 64, [(1, (240, 236, 226))])                               # plain, takes any tint
cloth(96, 64, two(TEAL, CREAM, 7)); cloth(192, 64, two(RED, CREAM, 9)); cloth(288, 64, two((70, 122, 160), (110, 168, 146), 7), BLUE)
cloth(384, 64, [(1.2, (232, 196, 110)), (1, (202, 104, 62)), (1.2, (232, 190, 98)), (1, (160, 74, 96)), (1.3, (234, 198, 110)), (1, (194, 88, 60))], None, ((26, 44, 15, 13), (66, 18, 17, 17)))
cloth(0, 160, two((156, 66, 108), (226, 164, 72), 9)); cloth(96, 160, [(1, CREAM), (.12, GOLD), (1.1, (196, 72, 50)), (.12, GOLD), (1, CREAM)])
cloth(192, 160, two((214, 96, 52), CREAM, 7)); cloth(288, 160, [(1, (188, 54, 56)), (.1, GOLD), (.9, (150, 72, 130)), (.1, GOLD), (.8, (214, 100, 52)), (.1, GOLD), (1, (182, 52, 60))], GOLD)
c = Cell(384, 160, 96, 96); c.rect(-3, -3, 99, 99, (198, 74, 46), None)      # orange cloth with a woven pattern
for r in (8, 80): c.rect(-3, r, 99, r + 7, GOLD, INK, 1)
for i in range(4):
    x = 12 + i * 24; c.poly([(x - 9, 48), (x, 28), (x + 9, 48), (x, 68)], (226, 168, 82), INK, 1.2); c.poly([(x - 4, 48), (x, 39), (x + 4, 48), (x, 57)], WINE, None)
c.done()
c = Cell(0, 256, 128, 128)                                         # big tent: a cream and a wine panel, gold tracery, scalloped rim
for k, col in enumerate((CREAM, WINE)):
    x = k * 64; c.rect(x, -3, x + 64, 116, col, INK, 1.6)
    for i in range(3): c.line([(x + 14 + i * 18, 0), (x + 12 + i * 20, 112)], mul(col, .88), 2.2)
    if k:
        for y in (34, 74): c.poly([(x + 32, y - 17), (x + 45, y), (x + 32, y + 17), (x + 19, y)], None, GOLD, 2.2); c.disc(x + 32, y, 5, GOLD, None)
c.rect(-3, 98, 131, 112, mul(WINE, .92)); c.line([(0, 98), (128, 98)], GOLD, 2.6); c.line([(0, 112), (128, 112)], GOLD, 2.6)
for i in range(8): c.d.pieslice([(i * 16) * Q, 104 * Q, (i * 16 + 16) * Q, 124 * Q], 0, 180, fill=mul(WINE, .92), outline=GOLD, width=7)
c.done()
c = Cell(128, 256, 128, 96); c.rect(-3, -3, 131, 99, mul(CREAM, .9), None)   # tent wall: cream with blue curtains
for i in range(8): c.line([(8 + i * 16, 0), (8 + i * 16, 96)], mul(CREAM, .74), 2)
for x in (0, 64, 128): c.poly([(x - 18, -2), (x + 18, -2), (x + 8, 52), (x + 14, 98), (x - 14, 98), (x - 8, 52)], BLUE, INK, 1.6); c.line([(x - 5, 0), (x - 3, 96)], mul(BLUE, .72), 2); c.line([(x + 6, 0), (x + 4, 96)], mul(BLUE, .72), 2); c.rect(x - 9, 50, x + 9, 55, GOLD, INK, 1)
c.done()
c = Cell(256, 256, 96, 128); c.rect(-3, -3, 99, 131, DARK, None)   # entrance of the big tent
c.poly([(34, 128), (40, 74), (56, 74), (62, 128)], (176, 60, 52), INK, 1.4); c.line([(39, 126), (43, 78)], GOLD, 1.8); c.line([(57, 126), (53, 78)], GOLD, 1.8); c.disc(48, 58, 4.5, (252, 206, 100), None)
for s in (0, 1):
    p = [(0, 28), (46, 28), (30, 66), (15, 88), (22, 128), (0, 128)]; p = [(96 - a, b) if s else (a, b) for a, b in p]; c.poly(p, RED, INK, 2)
    for a in range(4): q = [(5 + a * 10, 30), (5 + a * 7, 62), (4 + a * 3, 86)]; c.line([(96 - u, v) if s else (u, v) for u, v in q], mul(RED, .68), 2)
    c.rect(*((80, 84, 97, 90) if s else (-1, 84, 16, 90)), GOLD)
c.poly([(-2, 30), (48, 4), (98, 30)], GOLD, INK, 2); c.poly([(16, 27), (48, 11), (80, 27)], mul(WINE, 1.1), INK, 1.2)
for i in range(6): c.d.pieslice([(i * 16) * Q, 22 * Q, (i * 16 + 16) * Q, 42 * Q], 0, 180, fill=WINE, outline=GOLD, width=6)
c.done()
def rug(x, col, a, b):                                             # rug or cloth that hangs or lies
    c = Cell(x, 256, 80, 96); 
    for i in range(16): c.line([(4 + i * 4.8, 0), (4 + i * 4.8, 96)], mul(col, .8), 1.4)
    c.rect(1, 6, 79, 90, col, INK, 1.8); c.rect(7, 12, 73, 84, None, a, 2.6)
    for y in (30, 48, 66): c.poly([(40 - 20, y), (40, y - 10), (60, y), (40, y + 10)], a, INK, 1); c.poly([(40 - 9, y), (40, y - 4.5), (49, y), (40, y + 4.5)], b, None)
    for y in (22, 74): [c.disc(16 + i * 12, y, 2.4, b, None) for i in range(5)]
    c.done()
rug(352, (166, 50, 46), GOLD, (58, 76, 110)); rug(432, (72, 98, 140), (222, 204, 160), (190, 84, 54))
def shelf(x, y, what):                                             # shelves with goods, seen from the front
    c = Cell(x, y, 128, 64); c.rect(-3, -3, 131, 67, OAK_D, None)
    for r in range(2):
        yy = 4 + r * 30; c.rect(3, yy, 125, yy + 25, DARK, INK, 1); u = 7
        while u < 116:
            if what: w = random.uniform(13, 19); [c.rect(u, yy + 25 - 6 * (i + 1), u + w, yy + 25 - 6 * i, mul(random.choice([RED, TEAL, BLUE, (222, 170, 72), (132, 84, 150), (112, 150, 82)]), random.uniform(.85, 1.1)), INK, .9) for i in range(random.choice([2, 3, 3]))]
            else: w = random.uniform(10, 14); col = random.choice([CLAY, (88, 124, 160), CREAM, (110, 156, 140)]); c.disc(u + w / 2, yy + 17, w / 2, col, INK, 1); c.rect(u + w / 2 - 2.4, yy + 6, u + w / 2 + 2.4, yy + 13, col, INK, .9)
            u += w + 3
    for yy in (0, 30, 60): c.rect(-3, yy, 131, yy + 4, OAK, INK, 1)
    c.done()
shelf(0, 384, True); shelf(128, 384, False)
c = Cell(256, 384, 128, 48); c.line([(0, 3), (128, 3)], INK, 3.4); c.line([(0, 3), (128, 3)], (182, 148, 100), 2)          # things that hang from the eaves
for i, x in enumerate(range(9, 128, 16)):
    k = i % 4; l = random.uniform(8, 13); c.line([(x, 3), (x, l)], (182, 148, 100), 1.6)
    if k == 0: [c.disc(x + random.uniform(-3, 3), l + 3 + j * 4.4, 4, (238, 230, 214), INK, 1) for j in range(5)]
    elif k == 1: [c.poly([(x, l + j * 5), (x + s * 7, l + j * 5 + 9), (x + s * 1, l + j * 5 + 8)], (104, 138, 66), INK, .8) for j in range(4) for s in (-1, 1)]
    elif k == 2: c.poly([(x - 2, l), (x + 2, l), (x + 7, l + 18), (x, l + 25), (x - 7, l + 18)], (186, 78, 66), INK, 1.2); c.disc(x, l + 16, 2.6, (238, 210, 190), None)
    else: c.disc(x, l + 9, 6.5, (96, 160, 160), INK, 1.2); c.rect(x - 2.5, l, x + 2.5, l + 4, GOLD, INK, .8)
c.done()
c = Cell(384, 384, 128, 48)                                        # jugs and flasks in a row
for i, x in enumerate((12, 32, 52, 72, 94, 114)):
    col = [CLAY, (86, 122, 158), mul(CLAY, 1.1), (150, 186, 176), mul(CLAY, .9), (206, 190, 150)][i]; h = [30, 24, 34, 28, 36, 22][i]; y = 47 - h; c.poly([(x - 3, y), (x + 3, y), (x + 2.6, y + h * .3), (x + 8, y + h * .55), (x + 5, 47), (x - 5, 47), (x - 8, y + h * .55), (x - 2.6, y + h * .3)], col, INK, 1.4); c.line([(x - 4, y + h * .55), (x - 3, 44)], mul(col, 1.25), 1.6)
c.done()
c = Cell(0, 448, 96, 64)                                           # leaf of an iron gate
for i in range(8): x = 6 + i * 12; y = 6 + 9 * abs(i - 3.5) / 3.5; c.line([(x, y + 6), (x, 63)], IRON, 3); c.poly([(x - 3, y + 7), (x, y - 3), (x + 3, y + 7)], IRON, INK, .8)
for y in (24, 54): c.line([(0, y), (96, y)], IRON, 3.4)
c.done()
c = Cell(96, 448, 128, 64)                                         # fence of beams with crossed struts
c.line([(6, 54), (58, 16)], INK, 7); c.line([(6, 54), (58, 16)], OAK, 4.6); c.line([(122, 54), (70, 16)], INK, 7); c.line([(122, 54), (70, 16)], OAK, 4.6)
for y in (8, 50): c.rect(-3, y, 131, y + 9, mul(OAK, 1.06))
for x in (0, 64, 128): c.rect(x - 5, 2, x + 5, 64, mul(OAK, .96))
c.done()
c = Cell(224, 448, 96, 48); c.rect(-3, -3, 99, 51, (178, 134, 84), None)      # wicker
for r in range(8):
    for i in range(-1, 13): c.d.ellipse([(i * 8 + 4 * (r % 2)) * Q, (r * 6) * Q, (i * 8 + 9 + 4 * (r % 2)) * Q, (r * 6 + 6) * Q], fill=mul((190, 144, 90), random.uniform(.88, 1.12)), outline=mul((150, 106, 62), .8), width=4)
c.rect(-3, -3, 99, 5, (160, 114, 68)); c.done()
c = Cell(320, 448, 128, 64); c.rect(-3, -3, 131, 67, OAK, None)     # counter of upright planks
for i in range(11): c.rect(i * 12, 6, i * 12 + 12, 66, mul(OAK, random.uniform(.86, 1.1)), INK, 1.1)
c.rect(-3, -3, 131, 9, mul(OAK, 1.18)); c.done()

a = np.array(page).astype(float); rgb = a[..., :3]; known = a[..., 3] > 128
for _ in range(24):
    acc = np.zeros_like(rgb); n = np.zeros(known.shape)
    for ax, s in ((0, 1), (0, -1), (1, 1), (1, -1)): k = np.roll(known, s, ax); acc += np.roll(rgb, s, ax) * k[..., None]; n += k
    new = ~known & (n > 0); rgb[new] = acc[new] / n[new][:, None]; known |= new
sheet = Image.open(SHEET).convert('RGBA'); assert sheet.height >= 7 * S, 'run make_arena_layers.py first'
sheet.paste(Image.fromarray(a.astype('uint8')), (S, 6 * S)); sheet.save(SHEET)
if len(sys.argv) > 1: o = Image.new('RGBA', (S, S), (120, 160, 90, 255)); o.alpha_composite(page); o.convert('RGB').resize((1280, 1280)).save(sys.argv[1])
