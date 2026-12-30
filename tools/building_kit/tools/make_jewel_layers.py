# Draws the free corners of layer 42 of the shared sheet: "scribe" cells for the jewellers (bow windows with a lit display, sash window,
# shop door, shelves, velvet, hanging necklaces, trays of rings). Run after the script for the scribes and before make_watercolour.py;
# the other cells of the layer stay as they are. Cell positions match kit/jewel_parts.gd. Needs Pillow + numpy.   [PREVIEW.png]
import os, math, random, sys
import numpy as np
from PIL import Image, ImageDraw
HERE = os.path.dirname(os.path.abspath(__file__)); SHEET = HERE + '/../../../assets/buildings/surfaces.png'
S, Q = 512, 4; INK = (58, 38, 30); random.seed(251)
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
WOOD = (150, 104, 66); COPPER = (134, 86, 58); GOLD = (232, 186, 84); page = Image.new('RGBA', (S, S))
GEMS = [(196, 58, 66), (64, 158, 124), (74, 122, 196), (146, 98, 190), (230, 146, 58), (232, 206, 96)]
def gem(c, x, y, r, col=None): col = col or random.choice(GEMS); c.poly([(x, y - r * 1.3), (x + r, y - r * .3), (x, y + r * 1.3), (x - r, y - r * .3)], col, INK, .8); c.poly([(x, y - r), (x + r * .6, y - r * .3), (x, y)], mul(col, 1.35), None)
def crystal(c, x, y, h, col): [c.poly([(x + d - w, y), (x + d - w * 1.1, y - h * k * .7), (x + d, y - h * k), (x + d + w * 1.1, y - h * k * .7), (x + d + w, y)], mul(col, f), INK, .8) for d, w, k, f in ((-h * .28, h * .13, .65, .86), (h * .28, h * .13, .6, 1.12), (0, h * .18, 1, 1))]
def chain(c, x, y, w, h, col):
    for i in range(13): t = i / 12; c.disc(x - w + 2 * w * t, y + h * math.sin(math.pi * t) ** .75, 1.05, col, INK, .35)
    gem(c, x, y + h + 3, 2.6)
def bust(c, x, y, h): c.poly([(x - h * .3, y), (x - h * .42, y - h * .45), (x - h * .12, y - h * .62), (x - h * .1, y - h), (x + h * .1, y - h), (x + h * .12, y - h * .62), (x + h * .42, y - h * .45), (x + h * .3, y)], (92, 82, 88), INK, .9); chain(c, x, y - h * .62, h * .2, h * .22, GOLD)
def box(c, x, y, w, h): c.rect(x, y - h, x + w, y, (176, 118, 66), INK, .9); c.line([(x, y - h * .55), (x + w, y - h * .55)], INK, .7); c.disc(x + w / 2, y - h * .5, 1.2, GOLD, INK, .5)
def cup(c, x, y, h): c.poly([(x - h * .28, y - h), (x + h * .28, y - h), (x + h * .2, y - h * .55), (x + 1, y - h * .45), (x + 1, y - 1.5), (x + h * .2, y), (x - h * .2, y), (x - 1, y - 1.5), (x - 1, y - h * .45), (x - h * .2, y - h * .55)], (196, 200, 208), INK, .8)
def flask(c, x, y, h, col): c.rect(x - 1.3, y - h, x + 1.3, y - h * .5, (206, 222, 214), INK, .7); c.disc(x, y - h * .3, h * .3, col, INK, .8)
def glow(c, w, h): [c.rect(-3, h * k / 24 - 1, w + 3, h * (k + 1) / 24 + 1, (int(252 - 10 * abs(k - 9) / 9), int(214 - 26 * abs(k - 8) / 9), int(118 - 26 * abs(k - 8) / 9)), None) for k in range(24)]
def grid(c, w, h, nx, ny): [c.line([(w * i / nx, 0), (w * i / nx, h)], COPPER, 2.6) for i in range(nx + 1)]; [c.line([(0, h * j / ny), (w, h * j / ny)], COPPER, 2.6) for j in range(ny + 1)]; c.line([(0, 1), (w, 1)], INK, 1); c.line([(0, h - 1), (w, h - 1)], INK, 1)
c = Cell(352, 0, 128, 80); glow(c, 128, 80)                         # bow window of the shop: necklaces, busts, cups, boxes
for y in (41, 61, 79): c.rect(-3, y, 131, y + 2.5, (170, 92, 56), INK, .8)
for x in (18, 42, 66, 90, 112): chain(c, x, 3, 6, 13, random.choice([(214, 150, 70), (110, 150, 120), (190, 80, 70)]))
crystal(c, 14, 41, 12, (128, 176, 214)); bust(c, 38, 41, 16); crystal(c, 62, 41, 10, (168, 128, 206)); bust(c, 86, 41, 16); cup(c, 112, 41, 12)
for x in (14, 34): cup(c, x, 61, 13)
box(c, 50, 61, 18, 9); flask(c, 82, 61, 13, (98, 168, 140)); box(c, 96, 61, 20, 10); box(c, 8, 79, 18, 9); crystal(c, 44, 79, 12, (150, 104, 192)); box(c, 62, 79, 20, 9); crystal(c, 98, 79, 11, (210, 110, 140)); cup(c, 116, 79, 10)
grid(c, 128, 80, 5, 4); c.done()
c = Cell(352, 80, 128, 48); glow(c, 128, 48)                        # bow window upstairs: curtains, racks of rings, stones on the sill
for y in (14, 25, 36): c.line([(40, y), (90, y)], (176, 108, 62), 2); [c.disc(43 + 6 * k, y - 3, 2.2, None, (170, 110, 52), 1.2) for k in range(8)]
for x0, d in ((0, 1), (128, -1)): c.poly([(x0, 0), (x0 + 22 * d, 0), (x0 + 16 * d, 22), (x0 + 7 * d, 48), (x0, 48)], (238, 206, 150), (170, 120, 72), 1); [c.line([(x0 + q * d, 1), (x0 + q * .5 * d, 46)], (204, 160, 104), 1.2) for q in (6, 12, 17)]
crystal(c, 28, 47, 12, (160, 116, 204)); box(c, 50, 47, 22, 8); crystal(c, 100, 47, 12, (150, 104, 192)); gem(c, 84, 43, 3)
grid(c, 128, 48, 5, 3); c.done()
c = Cell(480, 0, 32, 64); c.rect(-3, -3, 35, 67, (176, 172, 160), None)      # sash window in dressed stone
for k in range(5): x = 6.4 * k; c.poly([(x, 0), (x + 6.4, 0), (4.6 + 4.6 * (k + 1), 8), (4.6 + 4.6 * k, 8)], mul((196, 192, 178), random.uniform(.92, 1.06)), INK, .9)
c.rect(5, 8, 27, 57, COPPER, INK, 1); c.rect(7, 10, 25, 55, (250, 206, 108), None); [c.line([(7, y), (25, y)], COPPER, 1.7) for y in (21, 32.5, 44)]; [c.line([(x, 10), (x, 55)], COPPER, 1.7) for x in (13, 19)]; c.rect(1, 57, 31, 63, (204, 200, 188), INK, 1); c.done()
c = Cell(480, 64, 32, 64); c.rect(-3, -3, 35, 67, WOOD, None); c.rect(1, 1, 31, 6, mul(WOOD, 1.14), INK, 1)      # shop door with lit panes and a leaded light above
c.rect(5, 8, 27, 17, (246, 204, 116), INK, 1); [c.line([(5 + k * 5.5, 8), (10.5 + k * 5.5, 17)], COPPER, .8) for k in range(4)]; [c.line([(10.5 + k * 5.5, 8), (5 + k * 5.5, 17)], COPPER, .8) for k in range(4)]
c.rect(5, 19, 27, 64, mul(WOOD, .88), INK, 1.1); c.rect(8.5, 22, 23.5, 42, (250, 206, 108), INK, .9); [c.line([(x, 22), (x, 42)], WOOD, 1.4) for x in (13.5, 18.5)]; [c.line([(8, y), (24, y)], WOOD, 1.4) for y in (28.6, 35.3)]; c.rect(8.5, 46, 14.8, 60, mul(WOOD, .78), INK, .8); c.rect(17.2, 46, 23.5, 60, mul(WOOD, .78), INK, .8); c.disc(7.2, 44, 1.2, GOLD, INK, .5); c.done()
c = Cell(0, 432, 128, 80); c.rect(-3, -3, 131, 83, (222, 200, 166), None); c.rect(-3, -3, 131, 5, (176, 146, 112), None)      # shelves of the stall
for y in (22, 42, 62): c.rect(-3, y + 1, 131, y + 8, (188, 160, 126), None); c.rect(-3, y, 131, y + 3.4, WOOD, INK, 1)
box(c, 6, 22, 20, 11); flask(c, 34, 22, 14, (92, 156, 120)); box(c, 44, 22, 22, 13); cup(c, 76, 22, 14); crystal(c, 92, 22, 14, (160, 116, 204)); cup(c, 108, 22, 14); crystal(c, 121, 22, 10, (150, 104, 160))
box(c, 5, 42, 22, 10); flask(c, 34, 42, 13, (226, 150, 74)); flask(c, 46, 42, 11, (190, 90, 160)); crystal(c, 64, 42, 15, (156, 190, 222)); c.rect(79, 32, 81, 42, (246, 236, 206), INK, .7); c.disc(80, 29.5, 1.8, (255, 214, 92), None); flask(c, 92, 42, 11, (146, 98, 190)); bust(c, 112, 42, 15)
for x, k in ((5, (178, 56, 66)), (30, WOOD)): c.rect(x, 54, x + 21, 62, k, INK, .9); c.rect(x + 1, 46, x + 20, 53, mul(k, .72), INK, .9); [c.disc(x + 4 + 6.5 * q, 54, 2, None, GOLD, 1) for q in range(3)]
c.rect(58, 50, 76, 54, GOLD, INK, .8); c.rect(66, 54, 68, 62, GOLD, INK, .7); bust(c, 90, 62, 16); c.disc(113, 56, 5, (240, 226, 190), INK, 1); c.line([(113, 56), (113, 52.5)], INK, .8)
for i in range(4): x = 3 + 31 * i; c.rect(x, 66, x + 28, 79, (170, 114, 66), INK, 1); c.rect(x + 2, 68, x + 26, 77, (228, 200, 160), None); [gem(c, x + 5 + 6 * (q % 4), 70.5 + 4.4 * (q // 4), 1.9) for q in range(8)]
c.done()
c = Cell(128, 432, 64, 80); c.rect(-3, -3, 67, 83, (128, 52, 72), None)      # velvet with necklaces
for x in range(2, 64, 7): c.line([(x, 0), (x + random.uniform(-1, 1), 80)], (106, 40, 60), 1.5)
c.rect(0, 4, 64, 7, WOOD, INK, .9)
for i, x in enumerate((9, 22, 35, 48, 58)): chain(c, x, 7, 4.4, 24 + 7 * (i % 2), random.choice([GOLD, (98, 160, 146), (222, 140, 70), (206, 206, 214)]))
c.rect(12, 50, 52, 52.5, WOOD, INK, .8); [c.line([(x, 52), (x, 57)], INK, .7) or gem(c, x, 60, 2.2) for x in range(16, 52, 7)]; c.done()
c = Cell(320, 448, 128, 64); c.rect(0, 2, 128, 5.5, WOOD, INK, 1)                # necklaces on a rail, cut out
for i, x in enumerate(range(9, 126, 12)): chain(c, x, 5, 4.6, (24, 34, 28, 38)[i % 4], [(206, 96, 74), GOLD, (86, 160, 146), (204, 206, 216)][i % 4])
c.done()
c = Cell(448, 448, 64, 64); c.rect(-3, -3, 67, 67, mul(WOOD, 1.06), None); [c.line([(0, y), (64, y)], mul(WOOD, .74), 1) for y in (16, 32, 48)]      # table top: trays and loose stones
c.rect(20, -3, 44, 67, (142, 50, 70), INK, .9); c.line([(23, 0), (23, 64)], GOLD, 1); c.line([(41, 0), (41, 64)], GOLD, 1)
for x, y in ((3, 4), (3, 36), (46, 20)): c.rect(x, y, x + 16, y + 22, (184, 128, 78), INK, 1); c.rect(x + 2, y + 2, x + 14, y + 20, (232, 208, 170), None); [gem(c, x + 5 + 6 * (q % 2), y + 5 + 5 * (q // 2), 2) for q in range(6)]
for x, y in ((28, 10), (36, 22), (29, 40), (37, 54), (52, 8), (54, 52)): gem(c, x, y, 3.4)
c.done()
a = np.array(page).astype(float); rgb = a[..., :3]; known = a[..., 3] > 128
for _ in range(24):
    acc = np.zeros_like(rgb); n = np.zeros(known.shape)
    for ax, s in ((0, 1), (0, -1), (1, 1), (1, -1)): k = np.roll(known, s, ax); acc += np.roll(rgb, s, ax) * k[..., None]; n += k
    new = ~known & (n > 0); rgb[new] = acc[new] / n[new][:, None]; known |= new
new = Image.fromarray(a.astype('uint8')); sheet = Image.open(SHEET).convert('RGBA')
for b in ((352, 0, 512, 128), (0, 432, 192, 512), (320, 448, 512, 512)): sheet.paste(new.crop(b), (2 * S + b[0], 8 * S + b[1]))
sheet.save(SHEET)
if len(sys.argv) > 1: o = Image.new('RGBA', (S, S), (120, 160, 90, 255)); o.alpha_composite(page); o.convert('RGB').resize((1536, 1536)).save(sys.argv[1])
