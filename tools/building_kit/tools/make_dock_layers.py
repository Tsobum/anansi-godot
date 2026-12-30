# Draws layer 37 of the shared sheet: "dock" cells (cranes, gears, pipes, balloon, hull, sails, wreck, iron and stone, tents).
# Run after make_inn_layers.py and before make_watercolour.py. Cell positions match kit/dock_parts.gd. Needs Pillow + numpy.
#   python3 tools/make_dock_layers.py [PREVIEW.png]
import os, math, random, sys
import numpy as np
from PIL import Image, ImageDraw
HERE = os.path.dirname(os.path.abspath(__file__)); SHEET = HERE + '/../../../assets/buildings/surfaces.png'
S, Q = 512, 4; INK = (58, 38, 30); random.seed(85)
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
STEEL_ = (136, 142, 150); COPPER = (190, 112, 66); BRASS = (214, 160, 82); CANVAS = (236, 222, 188); HULL = (150, 100, 60); ROPE = (188, 150, 100)
def bar(c, p, col, w): c.line(p, INK, w + 2.6); c.line(p, col, w); c.line([(a, b - w * .2) for a, b in p], mul(col, 1.2), max(.8, w * .22))
def wheel(c, x, y, r, col): c.disc(x, y, r, col, INK, 1.6); c.disc(x, y, r * .42, mul(col, .7), INK, 1)
def cog(c, x, y, r, col, n=12):
    p = []
    for k in range(n * 2):
        for d in (-.2, .2): a = (k + d) * math.pi / n; q = r if k % 2 else r * .8; p.append((x + q * math.cos(a), y + q * math.sin(a)))
    c.poly(p, col, INK, 1.4); c.disc(x, y, r * .56, mul(col, .62), INK, 1.1); [c.line([(x, y), (x + r * .56 * math.cos(k * math.pi / 3), y + r * .56 * math.sin(k * math.pi / 3))], col, r * .15) for k in range(6)]; c.disc(x, y, r * .18, mul(col, 1.2), INK, 1)
# arched crane, foot at the lower right, hook at the left; drawn pale, so that it can be iron or copper
c = Cell(0, 0, 160, 128); G = (206, 208, 212); q = lambda t, r: (152 - (152 - 16) * math.sin(t * math.pi / 2) * r - (1 - r) * 66 * (1 - t), 122 - 106 * (1 - math.cos(t * math.pi / 2) ** 1.0) * 0 - (108 * math.sin(math.pi * (.5 * t)) ** .72) * (1 if r == 1 else .86) + 9 * t)
A = [(150 - 134 * (1 - math.cos(t / 14 * math.pi / 2)) , 124 - 112 * math.sin(t / 14 * math.pi / 2)) for t in range(15)]; B = [(126 - 108 * (1 - math.cos(t / 14 * math.pi / 2)), 124 - 94 * math.sin(t / 14 * math.pi / 2)) for t in range(15)]
for t in range(0, 14, 2): bar(c, [A[t], B[t + 1]], G, 3); bar(c, [B[t + 1], A[t + 2]], G, 3)
bar(c, A, G, 6); bar(c, B, G, 6); wheel(c, 16, 20, 9, G); c.line([(12, 28), (12, 88)], INK, 1.8); c.line([(19, 28), (17, 88)], INK, 1.8); c.poly([(9, 86), (21, 86), (20, 98), (10, 98)], G, INK, 1.6); c.line([(15, 98), (15, 106), (21, 110), (19, 117), (12, 117), (9, 111)], INK, 5); c.line([(15, 98), (15, 106), (21, 110), (19, 117), (12, 117), (9, 111)], G, 2.6); c.poly([(118, 127), (126, 98), (152, 98), (158, 127)], G, INK, 2); c.disc(139, 114, 6, mul(G, .8), INK, 1.4); c.done()
# straight crane of copper, foot at the lower left
c = Cell(160, 0, 112, 112); P = [(22, 88), (96, 14)]
for o in (0, 1): bar(c, [(16 + o * 13, 88 + o * 4), (94 + o * 5, 10 + o * 6)], COPPER, 3.6)
for k in range(9): t = k / 9; x, y = 18 + 78 * t, 90 - 78 * t; bar(c, [(x, y - 1), (x + 9 - 4 * t, y - 1 if k % 2 else y + 3)], COPPER, 2)
c.line([(20, 66), (94, 10)], INK, 1.6); wheel(c, 97, 13, 8, COPPER); c.line([(100, 20), (100, 74)], INK, 1.8); c.poly([(95, 72), (105, 72), (104, 82), (96, 82)], COPPER, INK, 1.4); c.line([(100, 82), (100, 88), (105, 92), (101, 98), (95, 95)], INK, 4.4); c.line([(100, 82), (100, 88), (105, 92), (101, 98), (95, 95)], STEEL_, 2.2)
c.poly([(4, 111), (9, 84), (33, 84), (40, 111)], BRASS, INK, 2); wheel(c, 21, 74, 13, COPPER); c.disc(21, 98, 5, COPPER, INK, 1.4); c.done()
c = Cell(272, 0, 96, 80); [cog(c, x, y, r, mul(BRASS, f)) for x, y, r, f in ((16, 20, 17, .8), (80, 18, 15, .8), (46, 30, 26, 1.0), (22, 60, 17, 1.05), (74, 58, 19, .94))]; c.done()
def pipes(x, w, runs, extra):
    c = Cell(x, 0, w, 128)
    for p in runs: c.line(p, INK, 14.5); c.line(p, COPPER, 11.5); c.line([(a - 2, b - 1) for a, b in p], (232, 164, 116), 2.6); [c.rect(a - 8, b - 3.4, a + 8, b + 3.4, mul(COPPER, .86), INK, 1.3) for a, b in (p[0], p[-1])]
    extra(c); c.done()
def gauge(c, x, y): c.disc(x, y, 8.6, BRASS, INK, 1.5); c.disc(x, y, 6, (246, 240, 220), INK, .8); c.line([(x, y), (x + 3.4, y - 3)], INK, 1.3)
def valve(c, x, y): c.disc(x, y, 10, None, INK, 4.6); c.disc(x, y, 9.4, None, (150, 74, 48), 2.4); [c.line([(x, y), (x + 9 * math.cos(a), y + 9 * math.sin(a))], (150, 74, 48), 2) for a in (0, 1.57, 3.14, 4.71)]
pipes(368, 80, [[(20, 124), (20, 40), (24, 32), (56, 24), (62, 18), (62, 6)], [(52, 124), (52, 84), (48, 76), (48, 52)]], lambda c: (gauge(c, 68, 62), valve(c, 20, 84), c.rect(8, 56, 32, 62, mul(COPPER, .86), INK, 1.2)))
pipes(448, 64, [[(14, 4), (14, 60), (22, 70), (46, 74), (50, 82), (50, 124)], [(14, 124), (14, 98)]], lambda c: (gauge(c, 42, 40), c.line([(42, 48), (42, 60), (20, 60)], INK, 4), c.line([(42, 48), (42, 60), (20, 60)], COPPER, 2.2)))
c = Cell(0, 128, 128, 128); c.rect(-3, -3, 131, 131, CANVAS, None)                                                               # balloon: canvas between copper hoops
for y in range(0, 129, 8): c.line([(0, y), (128, y)], mul(CANVAS, random.uniform(.88, 1.05)), 5)
[c.line([(x, 0), (x, 128)], mul(CANVAS, .72), 1.3) for x in (32, 64, 96)]; [c.line([(0, y), (128, y)], mul(CANVAS, .7), 1.3) for y in (0, 128)]
for x in (0, 128): c.rect(x - 6, -3, x + 6, 131, COPPER, INK, 1.8); [c.disc(x + (3 if x == 0 else -3), y, 1.3, (238, 180, 130), None) for y in range(6, 128, 14)]
c.done()
c = Cell(128, 128, 128, 64); c.rect(-3, -3, 131, 67, HULL, None)                                                                 # side of a ship
for r in range(8): c.rect(-3, r * 8, 131, r * 8 + 8, mul(HULL, random.uniform(.84, 1.14)), mul(HULL, .5), 1.2)
c.rect(-3, -2, 131, 7, mul(HULL, 1.3), INK, 1.5); c.rect(-3, 26, 131, 31, mul(HULL, .7), INK, 1.1); [c.rect(x, 13, x + 10, 22, (252, 204, 104), INK, 1.6) for x in (18, 50, 82, 112)]; c.done()
c = Cell(256, 128, 64, 64); c.rect(-3, -3, 67, 67, mul(HULL, .94), None); c.rect(0, 0, 64, 9, BRASS, INK, 1.5); [(c.rect(6 + k * 19, 16, 20 + k * 19, 38, (252, 204, 104), INK, 1.7), c.line([(13 + k * 19, 16), (13 + k * 19, 38)], INK, 1.2)) for k in range(3)]; c.rect(-3, 43, 67, 49, BRASS, INK, 1.2); c.done()
def cloth(c, p, folds):
    c.poly(p, CANVAS, INK, 1.9)
    for a, b in folds: c.line([a, b], mul(CANVAS, .84), 2.4)
c = Cell(320, 128, 96, 112); c.line([(10, 0), (10, 112)], INK, 6); c.line([(10, 0), (10, 112)], OAK, 3.6); cloth(c, [(14, 22), (90, 4), (84, 50), (92, 98), (14, 92)], [((26, 30), (22, 86)), ((48, 24), (44, 88)), ((70, 18), (68, 92))]); c.line([(12, 94), (94, 101)], INK, 4.6); c.line([(12, 94), (94, 101)], OAK, 2.6); c.line([(12, 20), (92, 2)], INK, 4); c.line([(12, 20), (92, 2)], OAK, 2.2); c.done()
c = Cell(416, 128, 96, 112); [cloth(c, p, [((p[0][0], p[0][1] + 14), (p[1][0] + 12, p[1][1] - 6))]) for p in ([(94, 6), (4, 100), (40, 92)], [(94, 24), (34, 100), (66, 92)], [(94, 44), (62, 100), (90, 94)])]; c.line([(95, 0), (1, 104)], INK, 1.4); c.line([(0, 104), (95, 111)], INK, 3); c.done()
c = Cell(0, 256, 160, 96)                                           # wreck: planks below, bare ribs above
for k in range(8): x = 12 + k * 19; h = [6, 22, 12, 30, 16, 6, 26, 14][k]; bar(c, [(x + 5, 88), (x - 1, 50), (x + (k - 4) * 1.4, h)], mul(HULL, .9), 6)
for r in range(5): x0, x1 = [(4, 150), (0, 128), (2, 156), (5, 142), (10, 134)][r]; y = 42 + r * 10; c.poly([(x0, y), (x1, y + 1), (x1 + 6, y + 5), (x1 - 3, y + 7), (x1 + 2, y + 10), (x0 + 2, y + 10)], mul(HULL, random.uniform(.88, 1.12)), INK, 1.4)
c.done()
c = Cell(160, 256, 128, 40); [c.rect(-3, y, 131, y + t, STEEL_, INK, 1.3) for y, t in ((2, 4), (19, 2.4), (35, 4))]; [c.rect(x - 2, 2, x + 2, 40, mul(STEEL_, 1.08), INK, 1.2) for x in range(0, 129, 16)]; c.done()
c = Cell(288, 256, 96, 64); bar(c, [(4, 60)] + [(4 + 88 * math.sin(t * .157), 60 - 54 * (1 - math.cos(t * .157))) for t in range(11)], OAK, 7); bar(c, [(4, 4), (4, 62)], OAK, 6); bar(c, [(2, 5), (94, 5)], OAK, 6); bar(c, [(34, 6), (46, 46)], OAK, 4); bar(c, [(62, 6), (76, 28)], OAK, 4); c.done()
c = Cell(384, 256, 48, 48); [c.poly([(24, 24), (24 + 22 * math.cos(a - .34), 24 + 22 * math.sin(a - .34)), (24 + 23 * math.cos(a + .1), 24 + 23 * math.sin(a + .1))], BRASS, INK, 1.4) for a in (k * math.pi / 2.5 for k in range(5))]; c.disc(24, 24, 5, COPPER, INK, 1.4); c.done()
def chain(c, x, y0, y1): [c.disc(x, y, 2.9, None, IRON, 1.9) for y in np.arange(y0, y1, 5)]
c = Cell(432, 256, 32, 80); chain(c, 16, 3, 46); c.line([(16, 46), (16, 72)], IRON, 4); c.line([(8, 52), (24, 52)], IRON, 3.4); c.line([(4, 60), (7, 70), (16, 75), (25, 70), (28, 60)], IRON, 4.4); c.done()
c = Cell(464, 256, 16, 80); chain(c, 8, 3, 78); c.done()
c = Cell(480, 256, 32, 56); c.line([(16, 0), (16, 56)], BRASS, 2.6); c.disc(16, 4, 3.4, BRASS, INK, 1); c.line([(2, 26), (30, 18)], BRASS, 2.4); c.poly([(0, 26), (7, 20), (8, 29)], BRASS, INK, 1); c.poly([(24, 14), (32, 13), (31, 23), (24, 23)], BRASS, INK, 1); c.line([(6, 14), (26, 30)], BRASS, 2); c.done()
c = Cell(256, 192, 64, 64); [c.line([(x0, 0), ((x0 + x1) / 2 + (x1 - x0) * .18, 34), (x1, 64)], ROPE, 2.6) for x0, x1 in ((22, 3), (28, 22), (36, 42), (42, 61))]; c.done()     # mooring lines
c = Cell(128, 192, 128, 64); c.rect(-3, -3, 131, 67, mul(OAK, 1.06), None); [c.rect(x, -3, x + 10.7, 67, mul(OAK, random.uniform(.9, 1.2)), mul(OAK, .6), 1.1) for x in np.arange(0, 128, 10.7)]; [c.rect(-3, y, 131, y + 7, STEEL_, INK, 1.4) for y in (-3, 60)]; c.done()     # planks of a pier between iron edges
c = Cell(160, 296, 96, 48); c.rect(-3, -3, 99, 51, (255, 206, 92), None); c.disc(48, 26, 17, (255, 226, 116), None); [c.rect(x - 2.6, -3, x + 2.6, 51, BRASS, INK, 1.4) for x in (0, 24, 48, 72, 96)]; [c.rect(-3, y, 99, y + 5, BRASS, INK, 1.3) for y in (-1, 44)]; c.done()
c = Cell(0, 352, 256, 24); c.rect(-3, -3, 259, 27, STEEL_, None); c.rect(-3, 1, 259, 23, mul(STEEL_, 1.04), INK, 1.5); [c.disc(x, 12, 2.5, mul(STEEL_, 1.3), INK, .9) for x in range(8, 256, 16)]; c.done()
def stone(x, win):                                                   # stone between riveted iron posts
    c = Cell(x, 376, 96, 128); W = (206, 194, 164); c.rect(-3, -3, 99, 131, W, None)
    for r in range(11): [c.rect(k * 24 - 12 * (r % 2), r * 12, k * 24 + 24 - 12 * (r % 2), r * 12 + 12, mul(W, random.uniform(.92, 1.06)), mul(W, .72), 1.1) for k in range(5) if random.random() < .62]
    if win: surround(c, 32, 64, 34, 92, 9); panes(c, 32, 64, 34, 92, AMBER, (128, 82, 50), 4)
    for u in (0, 96): c.rect(u - 7, -3, u + 7, 131, STEEL_, INK, 1.7); [c.disc(u + (3.4 if u == 0 else -3.4), y, 1.7, mul(STEEL_, 1.35), INK, .7) for y in range(8, 128, 14)]
    [c.rect(-3, y, 99, y + 9, STEEL_, INK, 1.6) for y in (-2, 119)]; c.done()
stone(0, False); stone(96, True)
def tent(x, y, w, h, stripes, door):
    c = Cell(x, y, w, h); c.rect(-3, -3, w + 3, h + 3, CANVAS, None)
    if stripes: [c.rect(u, -3, u + 9.6, h + 3, (112, 140, 168), None) for u in np.arange(0, w, 19.2)]
    [c.line([(u, 0), (u + random.uniform(-5, 5), h)], mul(CANVAS, .86), 1.4) for u in range(8, w, 15)]
    if door: c.poly([(w * .5, 6), (w * .36, h + 2), (w * .66, h + 2)], (70, 56, 48), INK, 1.6); c.poly([(w * .5, 6), (w * .66, h + 2), (w * .8, h + 2)], mul(CANVAS, 1.04), INK, 1.4)
    c.rect(-3, h - 4, w + 3, h + 3, mul(CANVAS, .78), None); c.done()
tent(256, 344, 80, 56, True, False); tent(336, 336, 64, 64, True, True); tent(256, 400, 80, 48, False, False); tent(336, 400, 64, 64, False, True)
c = Cell(192, 376, 64, 64); [c.rect((i * 16 + 1), r * 10.6 + 1, i * 16 + 15, r * 10.6 + 10, mul((186, 134, 84), random.uniform(.84, 1.14)), INK, 1.5) for r in range(6) for i in range(4)]; c.done()             # ends of a pile of beams
c = Cell(192, 440, 64, 64); [c.rect(-3, r * 10.6, 67, r * 10.6 + 10.6, mul((178, 126, 78), random.uniform(.86, 1.14)), INK, 1.5) for r in range(6)]; [c.rect(x, -3, x + 5, 67, mul(OAK, .7), INK, 1.2) for x in (12, 46)]; c.done()     # and their sides
c = Cell(400, 336, 32, 32); [c.disc(16, 16, r, None, mul(ROPE, f), 2.6) for r, f in ((15, .8), (12.4, 1.1), (9.8, .84), (7.2, 1.12))]; c.done()
c = Cell(256, 448, 80, 64); [bar(c, l, OAK, 4.6) for l in ([(4, 0), (4, 64)], [(76, 0), (76, 64)], [(6, 56), (74, 14)], [(6, 14), (74, 56)], [(0, 8), (80, 8)], [(0, 58), (80, 58)])]; c.done()       # cross-braced scaffold
c = Cell(400, 368, 112, 96); c.rect(-3, -3, 115, 99, COPPER, None); c.rect(14, -3, 26, 99, mul(COPPER, 1.25), None); c.rect(80, -3, 100, 99, mul(COPPER, .82), None); [(c.rect(-3, y, 115, y + 9, mul(COPPER, .84), INK, 1.5), [c.disc(x, y + 4.5, 1.7, (240, 180, 128), INK, .6) for x in range(6, 112, 11)]) for y in (2, 44, 86)]; gauge(c, 56, 27); c.done()
c = Cell(336, 464, 48, 48); [c.rect(-3, k * 9.6, 51, k * 9.6 + 9.6, mul((200, 164, 112), random.uniform(.9, 1.1)), mul(OAK, .7), 1.2) for k in range(5)]; c.done()

a = np.array(page).astype(float); rgb = a[..., :3]; known = a[..., 3] > 128
for _ in range(24):
    acc = np.zeros_like(rgb); n = np.zeros(known.shape)
    for ax, s in ((0, 1), (0, -1), (1, 1), (1, -1)): k = np.roll(known, s, ax); acc += np.roll(rgb, s, ax) * k[..., None]; n += k
    new = ~known & (n > 0); rgb[new] = acc[new] / n[new][:, None]; known |= new
sheet = Image.open(SHEET).convert('RGBA'); assert sheet.height >= 8 * S, 'run make_inn_layers.py first'
sheet.paste(Image.fromarray(a.astype('uint8')), (2 * S, 7 * S)); sheet.save(SHEET)
if len(sys.argv) > 1: o = Image.new('RGBA', (S, S), (120, 160, 90, 255)); o.alpha_composite(page); o.convert('RGB').resize((1280, 1280)).save(sys.argv[1])
