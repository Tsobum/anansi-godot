# Draws layer 38 of the shared sheet: "granary" cells (board walls, doors, brick in timber frames, hung tiles, basket, moss, rough stone).
# Run after make_dock_layers.py and before make_watercolour.py. Cell positions match kit/granary_parts.gd. Needs Pillow + numpy.
#   python3 tools/make_granary_layers.py [PREVIEW.png]
import os, math, random, sys
import numpy as np
from PIL import Image, ImageDraw
HERE = os.path.dirname(os.path.abspath(__file__)); SHEET = HERE + '/../../../assets/buildings/surfaces.png'
S, Q = 512, 4; INK = (58, 38, 30); random.seed(96)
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
REDW = (158, 90, 66); BRN = (152, 104, 68); GREYW = (136, 104, 76); BRICK = (200, 116, 84); MORTAR = (222, 196, 168); TILE = (196, 96, 66); CORN = (240, 194, 72)
def planks(c, col, x0, y0, x1, y1, w=8.5):
    c.rect(x0, y0, x1, y1, col, None); x = x0
    while x < x1: k = mul(col, random.uniform(.84, 1.14)); e = min(x1, x + w * random.uniform(.8, 1.2)); c.rect(x, y0, e, y1, k, mul(col, .5), 1.1); c.line([(x + (e - x) * .5, y0 + random.uniform(4, 20)), (x + (e - x) * .55, y1 - random.uniform(4, 20))], mul(k, .86), .9); x = e
def beam(c, p, col, w=8): c.line(p, INK, w + 2.8); c.line(p, col, w); c.line([(a - w * .1, b - w * .22) for a, b in p], mul(col, 1.18), w * .2)
def hinge(c, x, y, l): c.line([(x, y), (x + l, y)], IRON, 4); c.disc(x + l, y, 2.6, IRON, None)
c = Cell(0, 0, 128, 96); planks(c, REDW, -3, -3, 131, 99)                                      # wall of red boards between posts
for y in (4, 48, 92): beam(c, [(-4, y), (132, y)], mul(REDW, .98), 8 if y != 48 else 7)
for x in (2, 126): beam(c, [(x, -4), (x, 100)], mul(REDW, 1.05), 10)
c.done()
c = Cell(128, 0, 96, 96); planks(c, REDW, -3, -3, 99, 99)                                       # its end with the door
for x in (3, 93): beam(c, [(x, -4), (x, 100)], mul(REDW, 1.05), 10)
planks(c, mul(REDW, 1.12), 24, 12, 72, 90, 9); [beam(c, [(x, 8), (x, 94)], mul(REDW, .94), 7) for x in (21, 75)]; [beam(c, [(20, y), (76, y)], mul(REDW, .94), 7) for y in (10, 50, 90)]; c.line([(30, 50), (44, 50)], IRON, 4); c.disc(42, 58, 4, None, IRON, 2.4); beam(c, [(-4, 3), (100, 3)], REDW, 8); beam(c, [(-4, 94), (100, 94)], mul(REDW, 1.05), 9); c.done()
c = Cell(224, 0, 160, 80); planks(c, BRN, -3, -3, 163, 83)                                      # brown boards with braces
[beam(c, [(x, -4), (x, 84)], mul(BRN, 1.02), 9) for x in (3, 80, 157)]; beam(c, [(8, 6), (40, 74)], BRN, 8); beam(c, [(152, 6), (120, 74)], BRN, 8); beam(c, [(-4, 76), (164, 76)], mul(BRN, 1.08), 9); beam(c, [(-4, 3), (164, 3)], mul(BRN, .92), 7); c.done()
c = Cell(384, 0, 128, 80); planks(c, BRN, -3, -3, 131, 83); planks(c, mul(BRN, 1.14), 34, 8, 96, 74, 10); [beam(c, [(x, 4), (x, 78)], BRN, 7) for x in (31, 99)]     # with the double door
[hinge(c, *q) for q in ((36, 20, 18), (36, 62, 18))]; [(c.line([(94, y), (76, y)], IRON, 4), c.disc(76, y, 2.6, IRON, None)) for y in (20, 62)]; c.line([(65, 8), (65, 74)], INK, 2); c.line([(56, 40), (75, 40)], IRON, 4.4); c.disc(65, 46, 4, None, IRON, 2.4)
beam(c, [(6, 8), (28, 74)], BRN, 7); beam(c, [(122, 8), (104, 74)], BRN, 7); beam(c, [(-4, 77), (132, 77)], mul(BRN, 1.08), 8); beam(c, [(-4, 3), (132, 3)], mul(BRN, .92), 7); c.done()
def brick(c, x0, y0, x1, y1):
    c.rect(x0, y0, x1, y1, MORTAR, None)
    for r in range(int((y1 - y0) / 6) + 1):
        for k in range(-1, int((x1 - x0) / 13) + 1): x = x0 + k * 13 + 6.5 * (r % 2); c.rect(x + .7, y0 + r * 6 + .7, x + 12.3, y0 + r * 6 + 5.3, mul(BRICK, random.uniform(.8, 1.16)), None)
def arc(x0, y0, x1, y1, d): return [(x0 + (x1 - x0) * t / 10 + d * math.sin(math.pi * t / 10), y0 + (y1 - y0) * t / 10) for t in range(11)]
for x, kind in ((0, 0), (96, 1)):                                   # timber frame filled with brick
    c = Cell(x, 96, 96, 112); brick(c, -3, -3, 99, 115)
    if kind: beam(c, arc(10, 108, 86, 60, -8), GREYW, 8); beam(c, arc(10, 6, 86, 52, 8), GREYW, 8)
    else: beam(c, [(48, 0), (48, 112)], GREYW, 8); beam(c, [(8, 54), (44, 6)], GREYW, 7); beam(c, [(52, 106), (88, 60)], GREYW, 7)
    [beam(c, [(-4, y), (100, y)], GREYW, w) for y, w in ((3, 8), (56, 7), (107, 10))]; [beam(c, [(u, -4), (u, 116)], mul(GREYW, 1.04), 9) for u in (2, 94)]; c.done()
c = Cell(192, 96, 96, 112); planks(c, mul(GREYW, 1.12), -3, 6, 99, 115, 12); c.line([(48, 6), (48, 112)], INK, 2.4); [(hinge(c, 6, y, 28), c.line([(90, y), (62, y)], IRON, 4), c.disc(62, y, 2.6, IRON, None)) for y in (24, 92)]     # big barn door
c.disc(42, 60, 4, None, IRON, 2.6); c.disc(54, 60, 4, None, IRON, 2.6); [beam(c, [(u, -4), (u, 116)], GREYW, 9) for u in (2, 94)]; beam(c, [(-4, 4), (100, 4)], GREYW, 9); c.done()
def hung(c, w, h, col, rows, per):
    for r in range(rows):
        for i in range(-1, per + 1): u = i * w / per + w / per / 2 * (r % 2); c.poly([(u, r * h / rows), (u + w / per, r * h / rows), (u + w / per, (r + .72) * h / rows), (u + w / per * .5, (r + 1.06) * h / rows), (u, (r + .72) * h / rows)], mul(col, random.uniform(.84, 1.14)), mul(col, .5), 1.2)
c = Cell(288, 96, 160, 96); c.rect(-3, -3, 163, 99, mul(TILE, .7), None); hung(c, 160, 96, TILE, 9, 14); c.rect(60, 34, 100, 78, GREYW, INK, 2); c.rect(64, 38, 96, 72, (92, 108, 120), INK, 1.4); [c.line([(x, 38), (x, 72)], (206, 200, 186), 1.8) for x in (72, 80, 88)]; [c.line([(64, y), (96, y)], (206, 200, 186), 1.8) for y in (49, 60)]; c.done()     # gable hung with tiles
c = Cell(448, 96, 64, 80)                                           # basket with corn and wheat
for k in range(9): a = -1.57 + (k - 4) * .22; x, y = 32 + 40 * math.cos(a), 50 + 46 * math.sin(a); c.line([(32, 54), (x, y)], (206, 166, 84), 2); [c.poly([(x + q * 1.5, y + j * 4.4), (x + q * 6, y + j * 4.4 - 3), (x + q * 1.5, y + j * 4.4 + 4)], (232, 188, 96), (150, 110, 50), .8) for j in range(4) for q in (-1, 1)]
for x, t in ((25, -.2), (39, .25)): c.poly([(x - 7, 54), (x - 7 + 20 * t, 30), (x + 20 * t, 20), (x + 7 + 20 * t, 30), (x + 7, 54)], CORN, INK, 1.4); [c.line([(x - 6 + 20 * t * .5, y), (x + 6 + 20 * t * .5, y)], mul(CORN, .74), 1.1) for y in range(32, 54, 4)]; c.poly([(x - 9, 56), (x - 11, 34), (x - 2, 54)], (150, 170, 84), INK, 1)
c.poly([(6, 50), (58, 50), (52, 78), (12, 78)], (186, 134, 82), INK, 1.8)
for r in range(5): [c.d.ellipse([(8 + i * 8 + 4 * (r % 2)) * Q, (52 + r * 5) * Q, (16 + i * 8 + 4 * (r % 2)) * Q, (57 + r * 5) * Q], fill=mul((200, 148, 92), random.uniform(.88, 1.12)), outline=(140, 96, 56), width=4) for i in range(5)]
c.rect(3, 47, 61, 53, (206, 154, 96), INK, 1.5); c.done()
c = Cell(0, 224, 128, 64)                                           # moss on a roof, loose at the edge
for k in range(34):                                                 # broken up tile by tile, so that it lies on the roof
    x, y = round(random.gauss(64, 27) / 9) * 9, round(random.gauss(32, 13) / 8) * 8
    if 4 < x < 116 and 4 < y < 54: g = mul(random.choice([(128, 128, 66), (142, 134, 72), (120, 116, 62), (150, 122, 70)]), random.uniform(.84, 1.1)); c.d.rounded_rectangle([x * Q, y * Q, (x + random.uniform(7, 11)) * Q, (y + random.uniform(5, 8)) * Q], 3 * Q, fill=g); c.disc(x + 4, y + 6, random.uniform(2, 4), mul(g, 1.08), None)
c.done()
c = Cell(128, 224, 96, 48); [c.line([(48 + random.gauss(0, 17), 40 - abs(random.gauss(0, 9))), (48 + random.gauss(0, 24), 46 - abs(random.gauss(0, 7)))], mul((224, 184, 96), random.uniform(.74, 1.15)), 2) for _ in range(190)]; c.done()     # straw
c = Cell(224, 208, 64, 64); W = (178, 172, 158); c.rect(-3, -3, 67, 67, W, None); [c.disc(random.uniform(0, 64), random.uniform(0, 64), random.uniform(3, 10), mul(W, random.uniform(.9, 1.08)), None) for _ in range(34)]; [c.line([(x, 0), (x + random.uniform(-5, 5), random.uniform(20, 62))], mul(W, .72), 1.3) for x in range(6, 64, 13)]; c.done()     # rough stone
c = Cell(288, 192, 128, 64); y = 0                                  # dry stone wall with moss
c.rect(-3, -3, 131, 67, (92, 86, 74), None)
while y < 64:
    x = -8 * random.random(); h = random.uniform(8, 13)
    while x < 128: w = random.uniform(11, 24); c.d.rounded_rectangle([(x + .8) * Q, (y + .8) * Q, (x + w - .8) * Q, (y + h - .8) * Q], 3 * Q, fill=mul(random.choice([(178, 172, 154), (164, 156, 136), (186, 176, 146), (150, 150, 128)]), random.uniform(.88, 1.1)), outline=INK, width=4); x += w
    y += h
c.done()

a = np.array(page).astype(float); rgb = a[..., :3]; known = a[..., 3] > 128
for _ in range(24):
    acc = np.zeros_like(rgb); n = np.zeros(known.shape)
    for ax, s in ((0, 1), (0, -1), (1, 1), (1, -1)): k = np.roll(known, s, ax); acc += np.roll(rgb, s, ax) * k[..., None]; n += k
    new = ~known & (n > 0); rgb[new] = acc[new] / n[new][:, None]; known |= new
sheet = Image.open(SHEET).convert('RGBA'); assert sheet.height >= 8 * S, 'run make_dock_layers.py first'
sheet.paste(Image.fromarray(a.astype('uint8')), (3 * S, 7 * S)); sheet.save(SHEET)
if len(sys.argv) > 1: o = Image.new('RGBA', (S, S), (120, 160, 90, 255)); o.alpha_composite(page); o.convert('RGB').resize((1280, 1280)).save(sys.argv[1])
