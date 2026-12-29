# Draws layer 34 of the shared sheet: "riad" cells (carved portal, star tiles, lattices, crests, rugs, awnings, plants).
# Run after make_chapel_layers.py and before make_watercolour.py. Cell positions match kit/riad_parts.gd. Needs Pillow + numpy.
#   python3 tools/make_riad_layers.py [PREVIEW.png]
import os, math, random, sys
import numpy as np
from PIL import Image, ImageDraw
HERE = os.path.dirname(os.path.abspath(__file__)); SHEET = HERE + '/../../../assets/buildings/surfaces.png'
S, Q = 512, 4; INK = (58, 38, 30); random.seed(52)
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
LIME = (232, 222, 202); SAND = (214, 194, 156); AMBER = (252, 204, 92); SEA = (62, 140, 160); NAVY = (44, 88, 132); PLUM = (124, 54, 118); RUST = (196, 92, 52); LEAFG = (104, 142, 62)
def weave(x0, y0, w, h, s): return [[(x, y - s), (x + s, y), (x, y + s), (x - s, y)] for r in range(int(h / s) + 3) for x in np.arange(x0 + s * (r % 2), x0 + w + s, s * 2) for y in (y0 + r * s,)]
def lattice(c, p, back, wood, s=5.5, w=1.9):                       # crossed laths in an outline
    m = Image.new('L', c.im.size); ImageDraw.Draw(m).polygon([(a * Q, b * Q) for a, b in p], fill=255); g = Image.new('RGBA', c.im.size, back + (255,)); d = ImageDraw.Draw(g)
    for k in np.arange(-c.h, c.w + c.h, s * 1.42): d.line([(k * Q, 0), ((k + c.h) * Q, c.h * Q)], fill=wood, width=int(w * Q)); d.line([(k * Q, c.h * Q), ((k + c.h) * Q, 0)], fill=mul(wood, .86), width=int(w * Q))
    c.im.paste(g, (0, 0), m); c.d = ImageDraw.Draw(c.im); c.poly(p, None, INK, 1.8)
def star(c, x, y, r, col, o=INK, t=1): c.poly([(x + (r if k % 2 == 0 else r * .62) * math.cos(k * math.pi / 8), y + (r if k % 2 == 0 else r * .62) * math.sin(k * math.pi / 8)) for k in range(16)], col, o, t)
def tiles(c, x0, y0, x1, y1, s):                                    # blue star tiles
    c.rect(x0, y0, x1, y1, SEA, None)
    for r in range(int((y1 - y0) / s) + 1):
        for k in range(int((x1 - x0) / s) + 1):
            x, y = x0 + k * s + s / 2, y0 + r * s + s / 2; c.disc(x + s / 2, y + s / 2, s * .2, (228, 196, 128), None); star(c, x, y, s * .46, [NAVY, (228, 226, 206)][(k + r) % 2], mul(NAVY, .7), .8); star(c, x, y, s * .2, [(120, 196, 200), SEA][(k + r) % 2], None)
def arch(x0, x1, y0, y1): return lancet(x0, x1, y0, y1)
def rounded(x0, x1, y0, y1): r = (x1 - x0) / 2; return [(x0, y1)] + [(x0 + r - r * math.cos(t * math.pi / 10), y0 + r - r * math.sin(t * math.pi / 10)) for t in range(11)] + [(x1, y1)]
# portal: carved frame, tiles over the door, light inside
c = Cell(0, 0, 128, 160); c.rect(1, 1, 127, 161, SAND, INK, 2.2); c.rect(8, 8, 120, 161, mul(SAND, .82), INK, 1.4)
for k in range(9): star(c, 14 + k * 12.5, 16, 5, mul(SAND, 1.14), mul(SAND, .5), .8)
for k in range(12): [star(c, x, 29 + k * 12, 5, mul(SAND, 1.14), mul(SAND, .5), .8) for x in (15, 113)]
c.rect(23, 25, 105, 161, mul(SAND, 1.08), INK, 1.8)
for x in (34, 94): star(c, x, 37, 8, SEA, INK, 1.2); star(c, x, 37, 3.6, (228, 226, 206), None)
c.poly(arch(27, 101, 32, 161), mul(SAND, 1.16), INK, 2); c.poly(arch(34, 94, 43, 161), mul(SAND, .74), INK, 1.8); p = arch(39, 89, 51, 161); c.poly(p, AMBER, INK, 1.8)
m = Cell(0, 0, 128, 160); tiles(m, 30, 48, 98, 92, 9); k = Image.new('L', c.im.size); ImageDraw.Draw(k).polygon([(a * Q, b * Q) for a, b in arch(39, 89, 51, 92)], fill=255); c.im.paste(m.im, (0, 0), k); c.d = ImageDraw.Draw(c.im); c.poly(p, None, INK, 1.8)
c.rect(38, 90, 90, 95, OAK, INK, 1.6); c.poly([(41, 95), (64, 98), (64, 157), (41, 161)], OAK, INK, 1.8); [c.rect(46, y, 60, y + 24, mul(OAK, 1.16), INK, 1.2) for y in (102, 131)]; c.poly([(76, 95), (88, 95), (88, 161), (80, 161)], mul(AMBER, .72), None)
c.done()
def tiled(x, y, w, h, fill):                                         # window in a field of tiles
    c = Cell(x, y, w, h); c.rect(1, 1, w - 1, h - 1, LIME, INK, 1.6); tiles(c, 5, 5, w - 5, h * .56, 9.5); c.rect(5, 5, w - 5, h * .56, None, INK, 1.2); c.poly(arch(6, w - 6, 12, h - 2), LIME, INK, 1.6); p = arch(13, w - 13, 23, h - 7); fill(c, p); c.rect(0, h - 7, w, h, mul(LIME, 1.05), INK, 1.2); c.done()
tiled(128, 0, 64, 96, lambda c, p: lattice(c, p, (66, 48, 40), mul(OAK, 1.1)))
def simple(x, w, h, fill): c = Cell(x, 0, w, h); c.poly(rounded(1, w - 1, 2, h - 2), mul(LIME, .96), INK, 1.6); fill(c, rounded(7, w - 7, 9, h - 7)); c.rect(0, h - 7, w, h, mul(LIME, 1.05), INK, 1.2); c.done()
simple(192, 48, 80, lambda c, p: lattice(c, p, (66, 48, 40), mul(OAK, 1.1)))
def amber(c, p): lattice(c, p, AMBER, (150, 106, 54), 6, 1.3); c.poly(p, None, (58, 128, 128), 4.4); c.line([(24, 10), (24, 74)], (58, 128, 128), 3); c.line([(8, 32), (40, 32)], (58, 128, 128), 3)
simple(240, 48, 80, amber)
def bars(c, p): c.poly(p, (222, 150, 70), INK, 1.8); [c.line([(x, 12 + abs(x - 24) * .5), (x, 73)], OAK_D, 2.6) for x in (13, 19, 25, 31, 36)]; [c.line([(8, y), (40, y)], OAK_D, 2.6) for y in (30, 52)]
simple(288, 48, 80, bars)
def coloured(c, p): glass(c, p, [(236, 96, 70), AMBER, (92, 186, 176), (240, 150, 70), (106, 150, 220)], weave(8, 20, 50, 80, 7)); c.poly(p, None, INK, 1.8)
tiled(336, 0, 64, 96, coloured)
c = Cell(400, 0, 112, 112); c.rect(-2, -2, 114, 114, OAK, None); c.rect(0, 0, 112, 9, mul(OAK, 1.2), INK, 1.6)      # lattice bay
for k in range(4):
    for y0, y1 in ((13, 34), (38, 82)): lattice(c, [(4 + k * 27, y0), (27 + k * 27, y0), (27 + k * 27, y1), (4 + k * 27, y1)], (60, 42, 34), mul(OAK, 1.16), 4.6, 1.5)
    c.rect(4 + k * 27, 87, 27 + k * 27, 106, mul(OAK, .88), INK, 1.4); star(c, 15.5 + k * 27, 96.5, 7, mul(OAK, 1.2), INK, 1)
c.done()
c = Cell(400, 112, 40, 48); c.rect(1, 1, 39, 47, mul(LIME, .95), INK, 1.6); lattice(c, [(6, 6), (34, 6), (34, 42), (6, 42)], (60, 44, 38), mul(OAK, 1.08), 4.6, 1.5); c.done()
c = Cell(440, 112, 32, 48); c.poly(arch(1, 31, 1, 47), LIME, INK, 1.6); lattice(c, arch(6, 26, 10, 43), (92, 160, 196), NAVY, 4.6, 1.2); c.done()
c = Cell(472, 112, 40, 48); c.rect(-2, -2, 42, 50, LIME, None); c.rect(-2, -2, 42, 5, mul(LIME, 1.08), INK, 1.2); k = Image.new('L', c.im.size, 255); ImageDraw.Draw(k).polygon([(a * Q, b * Q) for a, b in arch(7, 33, 11, 52)], fill=0); c.poly(arch(5, 35, 8, 52), mul(LIME, .84), INK, 1.4); e = Image.new('RGBA', c.im.size); e.paste(c.im, (0, 0), k); c.im = e; c.done()     # open arch in a wall
c = Cell(128, 96, 128, 48); tiles(c, -2, -2, 130, 50, 16); c.rect(-2, -2, 130, 5, LIME, INK, 1.4); c.done()
c = Cell(256, 96, 128, 24); c.rect(-2, -2, 130, 26, NAVY, None); [star(c, 8 + k * 16, 12, 7.4, SEA if k % 2 else (222, 214, 184), None) for k in range(8)]; [star(c, 8 + k * 16, 12, 3.4, NAVY, None) for k in range(8)]; [c.disc(k * 16, 12, 2, (228, 196, 128), None) for k in range(9)]; [c.rect(-2, y, 130, y + 4, LIME, INK, 1) for y in (-1, 21)]; c.done()
c = Cell(256, 120, 128, 32)                                          # ends of roof beams with their shadows
for k in range(6): x = 11 + k * 21.3; c.poly([(x - 4, 10), (x + 4, 10), (x - 3, 31), (x - 9, 31)], (176, 160, 140), None); c.disc(x, 9, 6.4, OAK, INK, 1.8); c.disc(x, 9, 3, mul(OAK, 1.3), None)
c.done()
c = Cell(0, 160, 256, 32)                                            # scalloped crest
c.rect(-2, 18, 258, 34, LIME, None)
for k in range(16): c.d.pieslice([(k * 16 + 1) * Q, 2 * Q, (k * 16 + 15) * Q, 30 * Q], 180, 360, fill=LIME, outline=INK, width=6); c.rect(k * 16 + 2, 15, k * 16 + 14, 20, LIME, None)
c.line([(0, 30), (256, 30)], mul(LIME, .6), 1.6); c.done()
c = Cell(0, 192, 256, 32); p = [(0, 33), (0, 1), (22, 1), (24, 8), (34, 9), (37, 15), (62, 15), (67, 21), (80, 22), (86, 15), (150, 14), (154, 20), (170, 22), (176, 15), (220, 15), (222, 9), (231, 8), (234, 1), (256, 1), (256, 33)]; c.poly(p, LIME, INK, 1.8)     # worn parapet
for x in (72, 162): c.poly([(x - 8, 24), (x, 21), (x + 10, 24), (x + 4, 30), (x - 6, 29)], (188, 148, 96), INK, 1)
c.done()
def door(x, y, w, h, col, shape): 
    c = Cell(x, y, w, h); c.poly(shape(0, w, 0, h + 3), mul(LIME, .84), INK, 1.8); p = shape(6, w - 6, 7, h + 3); c.poly(p, col, INK, 1.8)
    for u in np.arange(13, w - 6, 7): c.line([(u, 14 + abs(u - w / 2) * .55), (u, h)], mul(col, .68), 1.4)
    for v in (h * .42, h * .78): c.line([(8, v), (w - 14, v)], IRON, 3.2)
    c.disc(w - 13, h * .6, 2.4, GOLD, INK, .8); c.done()
door(256, 152, 56, 88, (62, 138, 138), rounded); door(312, 152, 48, 80, mul(OAK, .92), lambda a, b, y0, y1: [(a, y1), (a, y0), (b, y0), (b, y1)]); door(360, 160, 56, 88, OAK, arch)
c = Cell(416, 160, 96, 64); c.rect(-2, -2, 98, 66, LIME, None); tiles(c, -2, 2, 98, 30, 9.5)                                 # three open arches with a rail
for k in range(3): c.poly(arch(2 + k * 31, 32 + k * 31, 6, 66), LIME, INK, 1.4); c.poly(arch(7 + k * 31, 27 + k * 31, 15, 66), (86, 68, 60), INK, 1.4); [c.rect(8 + k * 31 + i * 5, 46, 11 + k * 31 + i * 5, 64, LIME, INK, .8) for i in range(4)]
c.rect(-2, 43, 98, 48, LIME, INK, 1.2); c.done()
def worn(x, seed, tall):                                              # plaster fallen off the foot of a wall
    random.seed(seed); c = Cell(x, 224, 128, 64); hs = [tall(i) for i in range(17)]; p = [(0, 66)] + [(i * 8, 64 - hs[i]) for i in range(17)] + [(128, 66)]; m = Image.new('L', c.im.size); ImageDraw.Draw(m).polygon([(a * Q, b * Q) for a, b in p], fill=255); g = Cell(0, 0, 128, 64)
    for r in range(8): [g.rect(k * 18 - 9 * (r % 2), r * 8, k * 18 + 18 - 9 * (r % 2), r * 8 + 8, mul((198, 162, 118), random.uniform(.84, 1.12)), mul((150, 116, 84), .8), 1.3) for k in range(9)]
    c.im.paste(g.im, (0, 0), m); c.d = ImageDraw.Draw(c.im); c.line(p[1:-1], mul(LIME, .6), 2); c.done()
worn(0, 3, lambda i: 58 * max(0.06, 1 - i / 9) * random.uniform(.8, 1.1)); worn(128, 5, lambda i: max(3, 46 * math.sin(i * .62 + .4) * random.uniform(.6, 1.1)))
c = Cell(256, 240, 128, 56); c.line([(0, 2), (64, 8), (128, 2)], (120, 96, 72), 1.6)                                            # washing
for i, (w, h, col) in enumerate([(24, 34, LIME), (15, 20, (240, 236, 226)), (24, 44, (240, 236, 226)), (20, 30, (222, 200, 160)), (26, 32, (236, 230, 216))]):
    x = 5 + i * 25; y = 5 + 2.6 * (1 - abs(i - 2) / 2); c.poly([(x, y), (x + w, y), (x + w + 1, y + h * .3), (x + w - 4, y + h * .32), (x + w - 3, y + h), (x + 3, y + h - 2), (x + 4, y + h * .32), (x - 1, y + h * .3)], col, INK, 1.4)
c.done()
c = Cell(384, 248, 128, 40); c.line([(0, 2), (128, 2)], (120, 96, 72), 1.8)                                                       # peppers, herbs and garlic on a string
for i in range(8):
    x = 9 + i * 16; col = [(196, 48, 40), (112, 138, 66), (238, 230, 212), (196, 48, 40), (176, 130, 70)][i % 5]
    for k in range(6): s = 1 - k * .11; [c.poly([(x, 4 + k * 5), (x + q * 6 * s, 8 + k * 5), (x + q * 2, 13 + k * 5)], mul(col, random.uniform(.85, 1.15)), INK, .8) for q in (-1, 1)]
c.done()
def rug(x, y, w, h, col, a, b):
    c = Cell(x, y, w, h); [c.line([(4 + i * 5, 0), (4 + i * 5, h)], mul(LIME, .84), 1.6) for i in range(w // 5)]; c.rect(1, 6, w - 1, h - 6, col, INK, 1.8); c.rect(6, 11, w - 6, h - 11, None, a, 2); c.rect(12, 17, w - 12, h - 17, mul(col, .86), a, 1.4)
    for k, s in ((0, .36), (1, .24), (2, .12)): c.poly([(w / 2 - w * s, h / 2), (w / 2, h / 2 - h * s), (w / 2 + w * s, h / 2), (w / 2, h / 2 + h * s)], [a, col, b][k], INK, 1)
    [star(c, u, v, 5.5, a, None) for u in (w * .25, w * .75) for v in (h * .24, h * .76)]; c.done()
rug(0, 288, 96, 128, PLUM, (218, 168, 92), (232, 210, 160)); rug(96, 288, 64, 96, (176, 56, 60), (226, 178, 96), PLUM)
def awn(x, y, col, a):                                                # cloth with a border and tassels
    c = Cell(x, y, 96, 64); c.rect(-2, -2, 98, 56, col, None); c.rect(4, 4, 92, 50, None, a, 2.4); c.rect(11, 11, 85, 43, None, mul(a, .8), 1.4); [star(c, 20 + k * 14, 27, 5.6, a, None) for k in range(5)]
    for k in range(12): c.poly([(k * 8, 53), (k * 8 + 8, 53), (k * 8 + 4, 63)], a, INK, .8)
    c.line([(0, 54), (96, 54)], INK, 1.6); c.done()
awn(160, 288, (218, 184, 126), (184, 116, 70)); awn(256, 296, PLUM, (226, 160, 84)); awn(352, 288, RUST, (236, 182, 100))
c = Cell(160, 352, 96, 32); c.line([(0, 16), (94, 16)], (110, 130, 60), 3)                                                         # palm leaf
for i in range(20): x = 6 + i * 4.4; l = 15 * math.sin(.35 + i / 20 * 2.5); [c.poly([(x, 16), (x + 7, 16 + q * l), (x + 5, 16)], mul((84, 146, 66), random.uniform(.8, 1.2)), (40, 74, 40), .7) for q in (-1, 1)]
c.done()
c = Cell(160, 384, 96, 48)                                             # baskets of grain from above
for i, col in enumerate(((230, 178, 78), (190, 66, 52), (150, 150, 74))): x = 17 + i * 31; c.disc(x, 24, 15.5, (170, 122, 76), INK, 1.8); c.disc(x, 24, 11.5, col, INK, 1); [c.disc(x + random.gauss(0, 4), 24 + random.gauss(0, 4), 1.6, mul(col, random.uniform(.8, 1.25)), None) for _ in range(24)]
c.done()
c = Cell(96, 384, 64, 48); c.rect(-2, 14, 66, 50, OAK, None); c.rect(-2, 22, 66, 38, PLUM, INK, 1.4); [c.poly([(k * 16 + 1, 6), (k * 16 + 14, 4), (k * 16 + 15, 21), (k * 16 + 2, 22)], [PLUM, AMBER, (86, 146, 186), RUST][k], INK, 1.4) for k in range(4)]; c.rect(-2, 38, 66, 41, GOLD, None); c.done()     # sofa with cushions
c = Cell(448, 288, 64, 64); c.line([(32, 63), (32, 40)], OAK_D, 5)                                                                 # orange tree
for _ in range(190): a, r = random.uniform(0, 6.28), 23 * random.random() ** .5; x, y = 32 + r * math.cos(a) * 1.15, 26 + r * math.sin(a); s = random.uniform(3, 5.4); t = random.uniform(0, 6.28); c.poly([(x, y), (x + s * math.cos(t - .6), y + s * math.sin(t - .6)), (x + 1.6 * s * math.cos(t), y + 1.6 * s * math.sin(t)), (x + s * math.cos(t + .6), y + s * math.sin(t + .6))], mul(LEAFG, random.uniform(.7, 1.3)), mul(LEAFG, .5), .7)
for a in range(10): c.disc(32 + 17 * math.cos(a * 2.4) * (a / 10 + .2), 26 + 17 * math.sin(a * 2.4) * (a / 10 + .2), 3.2, (238, 144, 44), INK, .9)
c.done()
c = Cell(256, 360, 128, 128)                                           # bougainvillea
for i in range(560): a, r = random.uniform(0, 6.28), 56 * random.random() ** .55; x, y = 64 + r * math.cos(a), 62 + r * math.sin(a) * .95; s = random.uniform(4, 7.5); t = random.uniform(0, 6.28); col = (206, 70, 118) if random.random() < .6 else LEAFG; c.poly([(x, y), (x + s * math.cos(t - .6), y + s * math.sin(t - .6)), (x + 1.6 * s * math.cos(t), y + 1.6 * s * math.sin(t)), (x + s * math.cos(t + .6), y + s * math.sin(t + .6))], mul(col, random.uniform(.74, 1.25)), mul(col, .5), .8)
c.done()
c = Cell(384, 352, 128, 128)                                           # eight-pointed star of tiles
p = [(64 + (62 if k % 2 == 0 else 47) * math.cos(k * math.pi / 8), 64 + (62 if k % 2 == 0 else 47) * math.sin(k * math.pi / 8)) for k in range(16)]; m = Image.new('L', c.im.size); ImageDraw.Draw(m).polygon([(a * Q, b * Q) for a, b in p], fill=255); g = Cell(0, 0, 128, 128); tiles(g, 0, 0, 128, 128, 12.8); c.im.paste(g.im, (0, 0), m); c.d = ImageDraw.Draw(c.im); c.poly(p, None, (190, 120, 80), 4); c.poly(p, None, INK, 1.2); c.done()
c = Cell(0, 416, 128, 64); c.rect(-2, -2, 130, 66, (84, 62, 48), None); c.rect(-2, 34, 130, 64, OAK, INK, 1.6)                     # stall
for k in range(5): x = 14 + k * 25; col = [CLAY, (96, 150, 180), RED, (222, 178, 84), TEAL][k]; c.disc(x, 26, 9, col, INK, 1.4); c.rect(x - 4, 10, x + 4, 18, col, INK, 1.2); c.poly([(x - 11, 34), (x + 11, 34), (x + 9, 50), (x - 9, 50)], mul([PLUM, (222, 178, 84), TEAL, RUST, (96, 150, 180)][k], 1.05), INK, 1.3)
c.done()
c = Cell(128, 432, 48, 64); c.line([(24, 40), (24, 62)], OAK, 4); c.line([(10, 61), (38, 61)], OAK, 4); c.poly([(12, 22), (36, 22), (42, 38), (35, 39), (36, 54), (12, 54), (13, 39), (6, 38)], (128, 136, 146), INK, 1.8)     # mail shirt on a stand
[c.line([(12, y), (36, y)], (96, 104, 114), 1) for y in range(26, 54, 4)]; c.line([(12, 40), (36, 40)], OAK, 3); c.disc(24, 13, 9, (156, 164, 174), INK, 1.8); c.disc(24, 16, 5, (206, 160, 120), INK, 1); c.done()
c = Cell(176, 432, 80, 32); [c.rect(-2, y, 82, y + 4, OAK, INK, 1.4) for y in (1, 26)]; [c.rect(k * 8 + 2, 5, k * 8 + 5.4, 26, mul(OAK, 1.08), INK, 1) for k in range(10)]; c.done()
c = Cell(176, 464, 80, 32); c.rect(-2, -2, 82, 34, OAK, None); [lattice(c, [(3 + k * 26, 5), (25 + k * 26, 5), (25 + k * 26, 27), (3 + k * 26, 27)], (70, 50, 40), mul(OAK, 1.2), 4.4, 1.5) for k in range(3)]; c.done()

a = np.array(page).astype(float); rgb = a[..., :3]; known = a[..., 3] > 128
for _ in range(24):
    acc = np.zeros_like(rgb); n = np.zeros(known.shape)
    for ax, s in ((0, 1), (0, -1), (1, 1), (1, -1)): k = np.roll(known, s, ax); acc += np.roll(rgb, s, ax) * k[..., None]; n += k
    new = ~known & (n > 0); rgb[new] = acc[new] / n[new][:, None]; known |= new
sheet = Image.open(SHEET).convert('RGBA'); assert sheet.height >= 7 * S, 'run make_chapel_layers.py first'
sheet.paste(Image.fromarray(a.astype('uint8')), (4 * S, 6 * S)); sheet.save(SHEET)
if len(sys.argv) > 1: o = Image.new('RGBA', (S, S), (120, 160, 90, 255)); o.alpha_composite(page); o.convert('RGB').resize((1280, 1280)).save(sys.argv[1])
