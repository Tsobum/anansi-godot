# Draws layers 25 to 29 of the shared sheet: "hall" cells (half-timber, gates, leaded windows, hides, weapon racks), clay shingles,
# grey fieldstone, "villa" cells (niches, greek keys, oven; tree houses: foliage, copper roofs, coloured glass, rope), and round green shingles. Run after make_tree_cells.py and before make_watercolour.py.
#   python3 tools/make_hall_layers.py [PREVIEW.png]     Cell positions match kit/hall_parts.gd. Needs Pillow + numpy.
import os, math, random, sys
import numpy as np
from PIL import Image, ImageDraw
HERE = os.path.dirname(os.path.abspath(__file__)); SHEET = HERE + '/../../../assets/buildings/surfaces.png'
S, Q = 512, 4; INK = (58, 38, 30); random.seed(25)
def mul(c, f): return tuple(max(0, min(255, int(v * f))) for v in c[:3])
OAK = (134, 92, 58); OAK_D = (98, 66, 44); LIME = (232, 218, 188); STONE = (176, 168, 154); IRON = (92, 96, 104); GLASS = (74, 88, 104)
STEEL = (188, 194, 202); GOLD = (206, 158, 70); MARBLE = (222, 210, 190); TEAL = (62, 140, 146); BRICK = (170, 84, 58)
class Cell:
    def __init__(s, page, x, y, w, h): s.page, s.x, s.y, s.w, s.h = page, x, y, w, h; s.im = Image.new('RGBA', (w * Q, h * Q)); s.d = ImageDraw.Draw(s.im)
    def poly(s, p, c, o=INK, t=1.6):
        p = [(a * Q, b * Q) for a, b in p]; s.d.polygon(p, fill=c)
        if o: s.d.line(p + [p[0], p[1]], fill=o, width=int(t * Q), joint='curve')
    def rect(s, x0, y0, x1, y1, c, o=INK, t=1.6): s.poly([(x0, y0), (x1, y0), (x1, y1), (x0, y1)], c, o, t)
    def line(s, p, c, t): s.d.line([(a * Q, b * Q) for a, b in p], fill=c, width=max(1, int(t * Q)), joint='curve')
    def disc(s, x, y, r, c, o=INK, t=1.4): s.d.ellipse([(x - r) * Q, (y - r) * Q, (x + r) * Q, (y + r) * Q], fill=c, outline=o, width=int(t * Q))
    def arc(s, x, y, r, a, b, c, t): s.d.arc([(x - r) * Q, (y - r) * Q, (x + r) * Q, (y + r) * Q], a, b, fill=c, width=int(t * Q))
    def bar(s, a, b, w, c=OAK):      # timber from a to b
        d = math.hypot(b[0] - a[0], b[1] - a[1]); n = (-(b[1] - a[1]) / d * w / 2, (b[0] - a[0]) / d * w / 2)
        s.poly([(a[0] + n[0], a[1] + n[1]), (b[0] + n[0], b[1] + n[1]), (b[0] - n[0], b[1] - n[1]), (a[0] - n[0], a[1] - n[1])], c)
        for k in (-.2, .22): s.line([(a[0] + n[0] * k * 2, a[1] + n[1] * k * 2), (b[0] + n[0] * k * 2, b[1] + n[1] * k * 2)], mul(c, .8), 1)
    def bow(s, a, m, b, w, c=OAK):   # curved brace through m
        p = [((1 - t) ** 2 * a[0] + 2 * t * (1 - t) * m[0] + t * t * b[0], (1 - t) ** 2 * a[1] + 2 * t * (1 - t) * m[1] + t * t * b[1]) for t in [i / 10 for i in range(11)]]
        s.line(p, INK, w + 3); s.line(p, c, w); s.line(p, mul(c, .82), 1)
    def plaster(s, x0, y0, x1, y1):
        s.rect(x0, y0, x1, y1, LIME, None)
        for _ in range(int((x1 - x0) * (y1 - y0) / 1500) + 1):
            x, y = random.uniform(x0, x1), random.uniform(y0, y1); p = [(x, y)]
            for _ in range(4): x += random.uniform(-6, 6); y += random.uniform(3, 8); p.append((x, y))
            s.line(p, mul(LIME, .72), 1)
    def lead(s, x0, y0, x1, y1, n):  # window of n leaded lights
        s.rect(x0, y0, x1, y1, OAK_D); w = (x1 - x0 - 4) / n
        for i in range(n):
            a, b = x0 + 3 + i * w, x0 + 1 + (i + 1) * w; s.rect(a, y0 + 4, b, y1 - 4, GLASS, INK, 1.2); m = Image.new('L', s.im.size); l = Image.new('RGBA', s.im.size); dl = ImageDraw.Draw(l)
            ImageDraw.Draw(m).rectangle([a * Q + 4, (y0 + 4) * Q + 4, b * Q - 4, (y1 - 4) * Q - 4], fill=255)
            for k in range(-12, 24): dl.line([((a + k * 7) * Q, y0 * Q), ((a + k * 7 + (y1 - y0) * .6) * Q, y1 * Q)], fill=(150, 156, 158), width=4); dl.line([((a + k * 7) * Q, y1 * Q), ((a + k * 7 + (y1 - y0) * .6) * Q, y0 * Q)], fill=(150, 156, 158), width=4)
            s.im.paste(l, (0, 0), Image.fromarray(np.minimum(np.array(m), np.array(l)[..., 3])))
        s.rect(x0 - 4, y1 - 2, x1 + 4, y1 + 5, OAK)
    def planks(s, x0, y0, x1, y1, n, c=OAK):
        w = (x1 - x0) / n
        for i in range(n): s.rect(x0 + i * w, y0, x0 + (i + 1) * w, y1, mul(c, random.uniform(.9, 1.12)), INK, 1.2)
    def strap(s, x0, x1, y): s.poly([(x0, y - 2.5), (x1 - 5, y - 2.5), (x1, y), (x1 - 5, y + 2.5), (x0, y + 2.5)], IRON, INK, 1.1)
    def done(s): PAGES[s.page].paste(s.im.resize((s.w, s.h), Image.LANCZOS), (s.x, s.y))
PAGES = {'hall': Image.new('RGBA', (S, S)), 'villa': Image.new('RGBA', (S, S))}
def arch(cx, r, y0, base, k=1.0): return [(cx - r, base)] + [(cx - r * math.cos(math.pi * i / 16), y0 - r * k * math.sin(math.pi * i / 16)) for i in range(17)] + [(cx + r, base)]
def stones(c, cx, r, w, y0, base, col, n=9):      # surround of an arch
    c.poly(arch(cx, r + w, y0, base), col, INK, 1.8)
    for i in range(1, n): a = math.pi * i / n; c.line([(cx - r * math.cos(a), y0 - r * math.sin(a)), (cx - (r + w) * math.cos(a), y0 - (r + w) * math.sin(a))], mul(col, .55), 1.2)
    y = y0 + 9
    while y < base: c.line([(cx - r - w, y), (cx - r, y)], mul(col, .55), 1.2); c.line([(cx + r + w, y), (cx + r, y)], mul(col, .55), 1.2); y += 13

# ---- hall
c = Cell('hall', 0, 0, 160, 128); c.plaster(-2, -2, 162, 130)      # timber wall with a window
c.bow((20, 120), (22, 60), (54, 14), 9); c.bow((140, 120), (138, 60), (106, 14), 9); c.bar((52, 0), (52, 128), 10); c.bar((108, 0), (108, 128), 10); c.lead(58, 30, 102, 86, 2)
for x in (4, 156): c.bar((x, 0), (x, 128), 13)
c.bar((0, 6), (160, 6), 13); c.bar((0, 121), (160, 121), 15, mul(OAK, .92)); c.done()
c = Cell('hall', 160, 0, 96, 128); c.plaster(-2, -2, 98, 130)      # timber wall without one
c.bow((14, 120), (16, 60), (46, 14), 9); c.bow((82, 120), (80, 60), (50, 14), 9); c.bar((48, 0), (48, 128), 10)
for x in (3, 93): c.bar((x, 0), (x, 128), 11)
c.bar((0, 6), (96, 6), 13); c.bar((0, 121), (96, 121), 15, mul(OAK, .92)); c.done()
c = Cell('hall', 256, 0, 256, 144); c.plaster(-2, -2, 258, 146)    # gable
c.bow((66, 136), (76, 96), (120, 62), 11); c.bow((190, 136), (180, 96), (136, 62), 11); c.bar((128, 0), (128, 144), 13); c.bar((64, 78), (64, 144), 10); c.bar((192, 78), (192, 144), 10)
c.bar((0, 136), (256, 136), 15); c.bar((-4, 146), (128, 2), 17); c.bar((260, 146), (128, 2), 17); c.done()
c = Cell('hall', 0, 128, 144, 128)                                 # arched double door
stones(c, 72, 50, 17, 66, 129, STONE); m = Image.new('L', c.im.size); ImageDraw.Draw(m).polygon([(a * Q, b * Q) for a, b in arch(72, 67, 66, 129)], fill=255)
k = Cell('hall', 0, 0, 144, 128); k.planks(20, 10, 124, 130, 8, (146, 98, 60)); k.line([(72, 10), (72, 130)], INK, 2.6)
for y in (62, 106): k.strap(22, 62, y); k.poly([(122, y - 2.5), (87, y - 2.5), (82, y), (87, y + 2.5), (122, y + 2.5)], IRON, INK, 1.1)
k.disc(64, 86, 5, (0, 0, 0, 0), IRON, 2.4); k.disc(80, 86, 5, (0, 0, 0, 0), IRON, 2.4)
dm = Image.new('L', c.im.size); ImageDraw.Draw(dm).polygon([(a * Q, b * Q) for a, b in arch(72, 50, 66, 129)], fill=255); c.im.paste(k.im, (0, 0), dm); c.line(arch(72, 50, 66, 129), INK, 2); c.im.putalpha(m); c.done()
c = Cell('hall', 144, 128, 112, 112); c.rect(-3, -3, 115, 115, OAK_D); c.planks(5, 14, 107, 114, 8, (146, 98, 60)); c.line([(56, 14), (56, 114)], INK, 2.6); c.rect(-3, -3, 115, 14, mul(OAK, 1.1))   # square double door
for y in (32, 92): c.strap(5, 46, y); c.poly([(107, y - 2.5), (71, y - 2.5), (66, y), (71, y + 2.5), (107, y + 2.5)], IRON, INK, 1.1)
c.disc(48, 64, 5, (0, 0, 0, 0), IRON, 2.4); c.disc(64, 64, 5, (0, 0, 0, 0), IRON, 2.4); c.done()
c = Cell('hall', 256, 144, 128, 80); c.rect(-3, -3, 131, 83, OAK); c.lead(6, 6, 122, 68, 3); c.done()
c = Cell('hall', 384, 144, 64, 80); c.rect(1, 1, 63, 79, STONE)    # leaded light in stone
for y in range(10, 80, 13): c.line([(1, y), (63, y)], mul(STONE, .6), 1.2)
c.lead(14, 12, 50, 64, 2); c.done()
c = Cell('hall', 448, 144, 64, 80); stones(c, 32, 22, 9, 32, 81, STONE, 7)                                                  # two lights under one arch
c.poly(arch(32, 22, 32, 81), mul(STONE, 1.08), INK, 1.4); 
for x in (22, 42): c.poly(arch(x, 8, 36, 72), (64, 56, 54), INK, 1.4)
c.rect(29.5, 34, 34.5, 72, mul(STONE, 1.15), INK, 1); c.rect(4, 72, 60, 80, mul(STONE, 1.1)); m = Image.new('L', c.im.size); ImageDraw.Draw(m).polygon([(a * Q, b * Q) for a, b in arch(32, 31, 32, 81)], fill=255); c.im.putalpha(m); c.done()
def hide(x, y, a, b, spots):
    c = Cell('hall', x, y, 128, 96); o = [(10, 14), (30, 4), (52, 12), (76, 8), (100, 2), (120, 16), (110, 30), (116, 48), (126, 66), (112, 78), (98, 70), (92, 90), (80, 74), (66, 94), (52, 76), (38, 92), (30, 72), (12, 80), (4, 62), (16, 48), (8, 32)]
    c.poly(o, mul(b, .9), INK, 2.4); c.poly([(64 + (p - 64) * .84, 46 + (q - 46) * .82) for p, q in o], a, None)
    if spots: c.poly([(40, 14), (84, 14), (92, 40), (78, 66), (52, 68), (36, 42)], spots, None)
    for _ in range(90): u, v = random.uniform(16, 110), random.uniform(16, 68); c.line([(u, v), (u + random.uniform(-2, 2), v + random.uniform(4, 9))], mul(random.choice([a, spots or a]), random.uniform(.78, 1.2)), 1.2)
    c.done()
hide(0, 256, (142, 80, 50), (178, 118, 80), None); hide(128, 256, (222, 204, 178), (206, 186, 158), (138, 82, 52))
def blade(c, x, y0, y1, w=3.4): c.poly([(x - w, y0 + 7), (x, y0), (x + w, y0 + 7), (x + w, y1), (x - w, y1)], STEEL, INK, 1.2); c.line([(x, y0 + 5), (x, y1)], mul(STEEL, .75), 1); c.rect(x - 8, y1, x + 8, y1 + 4, GOLD, INK, 1); c.rect(x - 2, y1 + 4, x + 2, y1 + 16, OAK_D, INK, 1)
c = Cell('hall', 256, 224, 128, 96)                                # swords in a rack
for x in (10, 118): c.bar((x, 26), (x, 96), 8, OAK_D)
c.bar((4, 74), (124, 74), 9)
for i in range(5): x = 26 + i * 19; c.rect(x - 2, 6, x + 2, 20, OAK_D, INK, 1); c.rect(x - 8, 19, x + 8, 23, GOLD, INK, 1); c.poly([(x - 3.4, 23), (x + 3.4, 23), (x + 3.4, 80), (x, 90), (x - 3.4, 80)], STEEL, INK, 1.2); c.line([(x, 24), (x, 82)], mul(STEEL, .74), 1)
c.bar((4, 38), (124, 38), 8); c.done()
c = Cell('hall', 384, 224, 128, 112)                               # axes and spears in a rack
for i, x in enumerate((20, 42, 64, 86, 108)):
    c.bar((x, 22), (x, 108), 4.5, mul(OAK, 1.1))
    if i % 2 == 0: c.poly([(x - 6, 20), (x, 1), (x + 6, 20), (x, 27)], STEEL, INK, 1.3)
    else: c.poly([(x, 14), (x + 15, 8), (x + 17, 32), (x, 27)], STEEL, INK, 1.3); c.poly([(x, 16), (x - 11, 20), (x, 25)], STEEL, INK, 1.2)
for y in (52, 90): c.bar((3, y), (125, y), 8, OAK_D)
c.done()
c = Cell('hall', 0, 352, 128, 160)                                 # scaffold with a ladder
c.bar((12, 8), (116, 80), 5, mul(OAK, 1.2)); c.bar((116, 90), (12, 156), 5, mul(OAK, 1.2))
for y in (4, 84): c.bar((0, y + 4), (128, y + 4), 8, mul(OAK, 1.25))
for x in (8, 120): c.bar((x, 0), (x, 160), 7, mul(OAK, 1.15))
for y in range(18, 158, 14): c.bar((52, y), (80, y), 4, mul(OAK, 1.3))
for x in (50, 82): c.bar((x, 2), (x, 160), 5, mul(OAK, 1.3))
c.done()
c = Cell('hall', 128, 352, 96, 160); c.rect(-3, -3, 99, 163, mul(STONE, 1.16), None)                                       # carved niche
for x in (2, 80): c.rect(x, 40, x + 14, 160, mul(STONE, 1.26)); c.rect(x - 2, 40, x + 16, 50, mul(STONE, 1.3))
c.poly([(-2, 42), (48, 4), (98, 42)], mul(STONE, 1.26)); c.disc(48, 28, 7, mul(STONE, 1.1)); c.poly(arch(48, 28, 84, 150), mul(STONE, .72)); c.arc(48, 84, 33, 180, 360, mul(STONE, .7), 2)
P_ = mul(STONE, 1.22); c.poly([(34, 150), (38, 108), (44, 96), (54, 96), (60, 110), (64, 150)], P_); c.disc(49, 86, 8, P_); c.line([(42, 104), (34, 120), (46, 128)], P_, 6); c.line([(56, 104), (66, 118)], P_, 6); c.line([(46, 118), (44, 148)], mul(STONE, .8), 1.6); c.line([(54, 116), (56, 148)], mul(STONE, .8), 1.6)
c.rect(8, 150, 88, 160, mul(STONE, 1.2)); c.done()
c = Cell('hall', 224, 336, 128, 176); stones(c, 64, 42, 20, 68, 177, mul(STONE, 1.05), 11); c.poly(arch(64, 42, 68, 177), (50, 42, 42), INK, 2)                            # gate with a raised grille
for x in range(30, 104, 11): c.line([(x, 34), (x, 84)], INK, 6); c.line([(x, 34), (x, 84)], IRON, 3.4); c.poly([(x - 4, 84), (x + 4, 84), (x, 94)], IRON, INK, 1)
for y in (50, 70): c.line([(24, y), (104, y)], IRON, 4)
m = Image.new('L', c.im.size); ImageDraw.Draw(m).polygon([(a * Q, b * Q) for a, b in arch(64, 62, 68, 177)], fill=255); im = Image.new('RGBA', c.im.size); im.paste(c.im, (0, 0), m)
ring = Image.new('L', c.im.size); ImageDraw.Draw(ring).polygon([(a * Q, b * Q) for a, b in arch(64, 42, 68, 177)], fill=255); base = Image.new('RGBA', c.im.size); stones_ = Cell('hall', 0, 0, 128, 176); stones(stones_, 64, 42, 20, 68, 177, mul(STONE, 1.05), 11); base.paste(stones_.im, (0, 0), m); base.paste(im, (0, 0), ring); c.im = base; c.done()
c = Cell('hall', 352, 336, 64, 64); c.disc(32, 32, 30, IRON, INK, 2); c.disc(32, 32, 24, STEEL); c.line([(32, 9), (32, 55)], mul(STEEL, .78), 2); c.line([(9, 32), (55, 32)], mul(STEEL, .78), 2); c.disc(32, 32, 8, mul(STEEL, .85)); c.done()
c = Cell('hall', 416, 336, 80, 80)                                 # shield with horns
for s in (-1, 1): c.poly([(40 + s * 20, 24), (40 + s * 36, 18), (40 + s * 38, 2), (40 + s * 30, 12), (40 + s * 18, 14)], (226, 210, 176))
c.poly([(16, 18), (40, 12), (64, 18), (62, 48), (40, 78), (18, 48)], IRON); c.poly([(22, 23), (40, 18), (58, 23), (56, 46), (40, 68), (24, 46)], (128, 76, 52)); c.line([(40, 18), (40, 68)], IRON, 4); c.disc(40, 38, 7, STEEL); c.done()
c = Cell('hall', 352, 416, 160, 96)                                # roses
f = lambda x: 26 + 54 * math.exp(-((x - 40) / 16) ** 2) + 40 * math.exp(-((x - 112) / 15) ** 2) + 7 * math.sin(x * .3)
for _ in range(230): x = random.uniform(8, 152); y = random.uniform(8, f(x)); r = random.uniform(4.5, 7.5); c.disc(x, y, r + 1.2, (44, 56, 34), None); c.disc(x, y, r, mul((92, 130, 66), random.uniform(.75, 1.25)), None)
for _ in range(34):
    x = random.uniform(10, 150); y = random.uniform(10, f(x) - 3); q = random.choice([(206, 58, 74), (226, 92, 112), (238, 228, 212), (188, 44, 58)]); c.disc(x, y, 6, q, mul(q, .55), 1.2); c.arc(x, y, 3, 20, 300, mul(q, .7), 1.2)
c.done()

# ---- villa
c = Cell('villa', 0, 0, 128, 128); c.rect(-3, -3, 131, 131, mul(MARBLE, .98), None)                                       # wall with a blind arch between two pilasters
c.poly(arch(64, 36, 58, 118), mul(MARBLE, .80)); m = Image.new('L', c.im.size); ImageDraw.Draw(m).polygon([(a * Q, b * Q) for a, b in arch(64, 35, 58, 117)], fill=255); k = Cell('villa', 0, 0, 128, 128)
for r in range(9):
    for i in range(-1, 6): k.rect(i * 26 + 13 * (r % 2), r * 15, i * 26 + 26 + 13 * (r % 2), r * 15 + 15, mul(MARBLE, random.uniform(.76, .86)), mul(MARBLE, .6), 1)
c.im.paste(k.im, (0, 0), m); c.line(arch(64, 36, 58, 118), INK, 1.6); c.arc(64, 58, 41, 180, 360, mul(MARBLE, .7), 1.6)
for x in (-10, 118): c.rect(x, -3, x + 20, 131, mul(MARBLE, 1.06)); c.rect(x - 3, 8, x + 23, 32, GOLD); c.arc(x + 5, 20, 5, 0, 300, mul(GOLD, .65), 1.8); c.arc(x + 15, 20, 5, 240, 540, mul(GOLD, .65), 1.8)
c.rect(-3, 118, 131, 131, mul(MARBLE, .92)); c.rect(-3, -3, 131, 7, mul(MARBLE, 1.1)); c.done()
c = Cell('villa', 128, 0, 128, 128); c.rect(-3, -3, 131, 131, (222, 204, 170), None); r = (158, 92, 62)                    # path with a meander, runs upwards
for y in range(0, 129, 32): c.line([(0, y), (128, y)], mul((222, 204, 170), .8), 1.2)
for x in (0, 114): c.rect(x, -3, x + 14, 131, (206, 142, 92), INK, 1.2); [c.line([(x, y), (x + 14, y)], INK, 1) for y in range(0, 129, 21)]
for y in (0, 64): c.line([(30, y), (30, y + 40), (74, y + 40), (74, y + 18), (52, y + 18), (52, y + 28)], r, 3); c.line([(98, y + 64), (98, y + 8), (30, y + 8)], r, 3); c.disc(86, y + 52, 3, r, None)
c.done()
c = Cell('villa', 256, 0, 256, 96); c.rect(-3, -3, 259, 99, MARBLE, None); c.poly([(128, 4), (252, 94), (4, 94)], mul(MARBLE, .86), mul(MARBLE, 1.15), 6); c.disc(128, 60, 15, mul(MARBLE, 1.12)); c.disc(128, 60, 9, mul(MARBLE, .95))        # carved pediment
for s in (-1, 1):
    for i, (x, r_) in enumerate(((30, 11), (54, 9), (74, 6))): c.arc(128 + s * x, 72 + i * 4, r_, 0, 300, mul(MARBLE, .6), 3); c.arc(128 + s * x, 72 + i * 4, r_ * .5, 90, 360, mul(MARBLE, .6), 2)
c.done()
c = Cell('villa', 256, 96, 256, 48); c.rect(-3, -3, 259, 51, MARBLE, None); c.rect(-3, -3, 259, 10, mul(MARBLE, 1.1))     # entablature
for i in range(16): x = i * 16; c.rect(x + 3, 11, x + 11, 18, mul(MARBLE, 1.06), INK, 1)
for i in range(8): x = i * 32; [c.rect(x + 4 + k * 5, 22, x + 7 + k * 5, 38, mul(MARBLE, .72), None) for k in range(3)]; c.disc(x + 25, 30, 3.4, mul(MARBLE, .8), None)
c.rect(-3, 40, 259, 51, mul(MARBLE, .95)); c.done()
c = Cell('villa', 0, 128, 256, 48); c.rect(-3, -3, 259, 51, (156, 196, 190), None)                                        # pool rim: small tiles and a key pattern
for x in range(0, 257, 8): c.line([(x, 0), (x, 48)], (120, 164, 164), .8)
for y in range(0, 49, 8): c.line([(0, y), (256, y)], (120, 164, 164), .8)
c.rect(-3, -3, 259, 8, (62, 106, 132), None); c.rect(-3, 42, 259, 51, (62, 106, 132), None)
for i in range(8): x = i * 32; c.line([(x, 38), (x, 13), (x + 24, 13), (x + 24, 32), (x + 10, 32), (x + 10, 22), (x + 17, 22)], (46, 92, 118), 3.4); c.line([(x, 38), (x + 32, 38)], (46, 92, 118), 3.4)
c.done()
c = Cell('villa', 0, 176, 96, 96); c.rect(-3, -3, 99, 99, BRICK, None)                                                    # oven mouth
for r in range(9):
    for i in range(-1, 5): c.rect(i * 24 + 12 * (r % 2), r * 11, i * 24 + 24 + 12 * (r % 2), r * 11 + 11, mul(BRICK, random.uniform(.82, 1.15)), mul(BRICK, .5), 1)
stones(c, 48, 25, 11, 52, 88, mul(STONE, .95), 7); c.poly(arch(48, 25, 52, 88), (52, 30, 26))
for x, h in ((34, 24), (46, 38), (58, 30), (66, 18)): c.poly([(x - 9, 88), (x, 88 - h), (x + 9, 88)], (252, 138, 40), None); c.poly([(x - 5, 88), (x, 88 - h * .6), (x + 5, 88)], (255, 214, 96), None)
c.rect(-3, 88, 99, 99, mul(STONE, .9)); c.done()
c = Cell('villa', 96, 176, 64, 128); c.rect(-3, -3, 67, 131, mul(MARBLE, 1.02), None)                                     # fluted shaft
for x in range(4, 64, 8): c.rect(x, -3, x + 3, 131, mul(MARBLE, .74), None); c.line([(x + 4, 0), (x + 4, 128)], mul(MARBLE, 1.14), 1)
c.done()
c = Cell('villa', 256, 144, 128, 128); c.disc(64, 64, 70, (150, 196, 186), None)                                          # round mosaic under shallow water
for r in range(8, 70, 8): c.arc(64, 64, r, 0, 360, (116, 168, 164), 1); 
for i in range(34): a = i * TAU / 34 if (TAU := 2 * math.pi) else 0; c.disc(64 + 50 * math.cos(a), 64 + 50 * math.sin(a), 3.2, (44, 126, 132), None); c.disc(64 + 42 * math.cos(a + .1), 64 + 42 * math.sin(a + .1), 2.2, (214, 206, 176), None)
c.done()

# ---- tree houses (free places of the villa page)
keep_ = random.getstate(); random.seed(31); LEAF = (104, 146, 62)
def leafblob(c, x, y, r, col):      # one scalloped tuft
    p = []
    for i in range(18): a = i * math.pi / 9; q = r * (1.0 if i % 2 else .82) * random.uniform(.93, 1.07); p.append((x + q * math.cos(a), y + q * math.sin(a)))
    c.poly(p, col, mul(col, .52), 1.1)
c = Cell('villa', 0, 304, 160, 160)                                # crown from above: deep at the rim, sunny in the middle
c.disc(80, 80, 66, mul(LEAF, .62), None)
for ring, k, f in ((70, 26, .70), (58, 24, .84), (42, 18, 1.0), (26, 12, 1.16), (9, 5, 1.3)):
    for i in range(k):
        a = i * 2 * math.pi / k + random.uniform(-.15, .15); q = ring * random.uniform(.92, 1.04); leafblob(c, 80 + q * math.cos(a), 80 + q * math.sin(a), random.uniform(8.5, 12), mul(random.choice([LEAF, (120, 158, 66), (92, 138, 70)]), f * random.uniform(.92, 1.08)))
for _ in range(60): a, q = random.uniform(0, 6.28), 46 * math.sqrt(random.random()); c.disc(80 + q * math.cos(a), 80 + q * math.sin(a), random.uniform(1.2, 2.6), (206, 206, 104), None)
c.done()
c = Cell('villa', 160, 304, 128, 128); COP = (120, 182, 162); c.rect(-3, -3, 131, 131, COP, None)                          # copper panel gone green, gold tracery, a rib at each side
for i in range(9): c.line([(random.uniform(8, 120), 0), (random.uniform(8, 120), 128)], mul(COP, random.uniform(.88, 1.1)), random.uniform(3, 9))
for s_ in (-1, 1):
    c.bow((64, 122), (64 + s_ * 62, 88), (64, 50), 2, GOLD); c.bow((64, 84), (64 + s_ * 40, 48), (64, 10), 2, GOLD); c.arc(64 + s_ * 30, 26, 9, 0, 290, GOLD, 2.4); c.arc(64 + s_ * 34, 106, 10, 60, 350, GOLD, 2.4)
c.rect(-3, 118, 131, 131, OAK)
for x in (0, 128): c.rect(x - 6, -3, x + 6, 131, OAK)
c.done()
c = Cell('villa', 288, 304, 64, 96); r_ = arch(32, 30, 34, 97, 1.08); c.poly(r_, OAK, INK, 2)                              # round door with a small lit window
k = Cell('villa', 0, 0, 64, 96); k.planks(8, 6, 56, 98, 6, (158, 106, 64)); dm = Image.new('L', c.im.size); ImageDraw.Draw(dm).polygon([(a * Q, b * Q) for a, b in arch(32, 23, 34, 97, 1.1)], fill=255)
k.strap(8, 34, 62); k.strap(8, 34, 84); k.disc(32, 34, 8.5, (250, 198, 84), OAK_D, 2.4); k.line([(32, 26), (32, 42)], OAK_D, 1.6); k.line([(24, 34), (40, 34)], OAK_D, 1.6); k.disc(50, 66, 2.6, IRON); c.im.paste(k.im, (0, 0), dm); c.line(arch(32, 23, 34, 97, 1.1), INK, 1.8); c.done()
GLASSES = [(240, 176, 64), (228, 104, 72), (112, 178, 140), (150, 118, 196), (248, 214, 112), (104, 160, 206)]
def pane(c, shape, cells):      # coloured glass inside an outline
    k = Cell('villa', 0, 0, c.w, c.h)
    for q in cells: k.poly(q, random.choice(GLASSES), (70, 50, 40), 1.4)
    m = Image.new('L', c.im.size); ImageDraw.Draw(m).polygon([(a * Q, b * Q) for a, b in shape], fill=255); c.im.paste(k.im, (0, 0), m); c.line(shape + [shape[0]], INK, 1.6)
c = Cell('villa', 352, 304, 48, 72); c.poly(arch(24, 22, 26, 71), OAK, INK, 2)
pane(c, arch(24, 16, 26, 65), [[(x - 7, y), (x, y - 9), (x + 7, y), (x, y + 9)] for y in range(0, 80, 9) for x in range((y // 9 % 2) * 7, 56, 14)]); c.done()
c = Cell('villa', 400, 304, 48, 48); c.disc(24, 24, 22.5, OAK, INK, 2)
pane(c, [(24 + 17 * math.cos(i * math.pi / 12), 24 + 17 * math.sin(i * math.pi / 12)) for i in range(24)], [[(24, 24), (24 + 20 * math.cos(i * math.pi / 4), 24 + 20 * math.sin(i * math.pi / 4)), (24 + 20 * math.cos((i + 1) * math.pi / 4), 24 + 20 * math.sin((i + 1) * math.pi / 4))] for i in range(8)]); c.disc(24, 24, 5, (248, 214, 112)); c.done()
c = Cell('villa', 400, 352, 40, 48); c.poly(arch(20, 18, 21, 47), OAK, INK, 2); pane(c, arch(20, 13, 21, 42), [[(-2, -2), (42, -2), (42, 50), (-2, 50)]]); c.d.polygon([(a * Q, b * Q) for a, b in arch(20, 13, 21, 42)], fill=(246, 188, 82))      # amber light
for i in range(-3, 6): c.line([(max(7, 7), 8 * i + 6), (33, 8 * i + 26)], OAK_D, 1.1); c.line([(33, 8 * i + 6), (7, 8 * i + 26)], OAK_D, 1.1)
m = Image.new('L', c.im.size); ImageDraw.Draw(m).polygon([(a * Q, b * Q) for a, b in arch(20, 18, 21, 47)], fill=255); c.im.putalpha(m); c.done()
def wisteria(x, cols):
    c = Cell('villa', x, 144, 64, 96)
    for i in range(26): c.disc(random.uniform(8, 56), random.uniform(5, 17), random.uniform(4, 6.5), mul(LEAF, random.uniform(.7, 1.15)), mul(LEAF, .5), 1)
    for (u, l), col in zip(((14, 60), (33, 80), (51, 54)), cols):
        for i in range(34): t = i / 34; w = 8.5 * (1 - t) ** .7; c.disc(u + random.uniform(-w, w), 12 + l * t, 3.4 - t * 1.3, mul(col, random.uniform(.75, 1.2)), mul(col, .55), .8)
    c.done()
wisteria(384, [(150, 104, 190), (134, 92, 180), (168, 124, 204)]); wisteria(448, [(98, 144, 208), (232, 166, 62), (150, 104, 190)])
c = Cell('villa', 384, 240, 128, 56); f = lambda x: 28 + 13 * math.sin(x * .055)                                          # vine with flowers
c.line([(x, f(x)) for x in range(2, 127, 4)], (92, 104, 52), 3)
for i in range(44): x = random.uniform(5, 123); y = f(x) + random.uniform(-9, 9); c.poly([(x - 5, y), (x, y - 3), (x + 5, y), (x, y + 3)], mul(LEAF, random.uniform(.75, 1.15)), mul(LEAF, .5), .9)
for i in range(13):
    x = 7 + i * 9.5; y = f(x) + random.uniform(-7, 7); col = random.choice([(104, 140, 214), (176, 112, 200), (232, 176, 72), (214, 120, 170)])
    for a in range(5): c.disc(x + 3.4 * math.cos(a * 1.257), y + 3.4 * math.sin(a * 1.257), 2.7, col, mul(col, .55), .8)
    c.disc(x, y, 1.6, (248, 220, 120), None)
c.done()
c = Cell('villa', 288, 400, 128, 48); ROPE_ = (176, 142, 92)                                                              # side of a rope bridge
for y in (12, 26): c.line([(-2, y), (130, y)], INK, 4.4); c.line([(-2, y), (130, y)], ROPE_, 2.6)
for x in range(8, 128, 16): c.line([(x, 8), (x, 40)], INK, 5); c.line([(x, 9), (x, 40)], mul(ROPE_, .85), 3)
c.rect(-3, 38, 131, 48, OAK); c.done()
c = Cell('villa', 160, 432, 128, 40); c.rect(-3, 32, 131, 40, OAK_D); c.rect(-3, 2, 131, 10, mul(OAK, 1.12))              # balcony rail with little arches
for x in range(0, 129, 32): c.rect(x - 3.5, 4, x + 3.5, 38, OAK)
for x in range(16, 128, 32): c.arc(x, 30, 12, 180, 360, OAK_D, 4.4); c.arc(x, 30, 12, 180, 360, mul(OAK, 1.1), 2.6); c.rect(x - 1.6, 10, x + 1.6, 34, OAK, INK, 1)
c.done()
c = Cell('villa', 288, 448, 128, 40); g = lambda x: 5 + 14 * (1 - ((x - 64) / 64) ** 2); c.line([(x, g(x)) for x in range(0, 129, 4)], INK, 2.4)      # little flags, plain colours
for i in range(7): x = 10 + i * 18; col = ((206, 84, 66), (232, 184, 84), (92, 146, 160), (122, 156, 84))[i % 4]; c.poly([(x - 6, g(x - 6)), (x + 6, g(x + 6)), (x, g(x) + 17)], col, INK, 1.3)
c.done()
c = Cell('villa', 448, 304, 48, 128)                                                                                      # rope ladder
for x in (8, 40): c.line([(x, 0), (x, 128)], INK, 5); c.line([(x, 0), (x, 128)], ROPE_, 3)
for y in range(8, 128, 15): c.bar((3, y), (45, y), 5.5, mul(OAK, 1.2))
c.done()
c = Cell('villa', 416, 440, 96, 56); up = lambda x: 6 + 10 * (1 - ((x - 48) / 48) ** 2); lo = lambda x: 6 + 44 * (1 - ((x - 48) / 48) ** 2)      # hammock
c.poly([(x, up(x)) for x in range(2, 95, 4)] + [(x, lo(x)) for x in range(94, 1, -4)], (226, 206, 164), INK, 2)
for i in range(1, 12): x = i * 8; c.line([(x, up(x) + 2), (x + 6, lo(x + 6) - 2)], (184, 158, 112), 1.1); c.line([(x + 6, up(x + 6) + 2), (x, lo(x) - 2)], (184, 158, 112), 1.1)
c.done()
PINE_ = (206, 162, 108); c = Cell('villa', 160, 176, 96, 128); c.rect(-3, -3, 99, 131, PINE_, None)                         # light boards of the cabin
for i in range(8):
    y = i * 16; b_ = mul(PINE_, random.uniform(.90, 1.08)); c.rect(-3, y, 99, y + 16, b_, (112, 78, 50), 1.3); x = random.uniform(16, 84); c.line([(x, y), (x, y + 16)], (112, 78, 50), 1.3)
    for _ in range(3): u = random.uniform(0, 70); v = y + random.uniform(4, 13); c.line([(u, v), (u + random.uniform(10, 26), v + random.uniform(-.8, .8))], mul(b_, .82), .9)
c.done()
c = Cell('villa', 0, 464, 160, 48)                                                                                        # flower bed
for _ in range(120): x = random.uniform(6, 154); h = random.uniform(8, 26) * (1 - .35 * abs(x - 80) / 80); c.poly([(x - 2.4, 48), (x + random.uniform(-5, 5), 48 - h), (x + 2.4, 48)], mul(LEAF, random.uniform(.7, 1.25)), mul(LEAF, .5), .7)
for i in range(34):
    x = random.uniform(9, 151); y = random.uniform(9, 38) + 8 * abs(x - 80) / 80; col = random.choice([(232, 170, 54), (220, 92, 60), (206, 104, 168), (104, 132, 212), (244, 214, 110), (226, 126, 150)]); r = random.uniform(2.5, 3.5)
    for a in range(5): c.disc(x + r * math.cos(a * 1.257), y + r * math.sin(a * 1.257), r * .82, col, mul(col, .6), .7)
    c.disc(x, y, r * .5, (250, 226, 130), None)
c.done()
random.setstate(keep_)

# ---- seamless pages
def tile(draw):
    im = Image.new('RGB', (S * 2, S * 2)); draw(ImageDraw.Draw(im)); return im.resize((S, S), Image.LANCZOS).convert('RGBA')
def wrap(d, p, **k):
    for ox in (-1024, 0, 1024):
        for oy in (-1024, 0, 1024): d.polygon([(a + ox, b + oy) for a, b in p], **k)
def shingles(d):      # hand-cut clay shingles, row over row, with moss
    d.rectangle([0, 0, 1024, 1024], fill=(84, 40, 28)); rows, n = 8, 8; h = 128
    for r in range(rows - 1, -1, -1):
        for i in range(n):
            x = i * 128 + 64 * (r % 2) + random.uniform(-5, 5); y = r * h; j = random.uniform(-7, 9); base = random.choice([(190, 92, 58), (204, 106, 66), (174, 80, 52), (212, 122, 80), (160, 84, 62), (186, 100, 70)])
            wrap(d, [(x + 3, y - 6), (x + 125, y - 6), (x + 124 + random.uniform(-3, 3), y + h + j), (x + 5, y + h + j + random.uniform(-7, 7))], fill=base, outline=INK, width=6)
            wrap(d, [(x + 12, y + h + j - 18), (x + 116, y + h + j - 18), (x + 116, y + h + j - 9), (x + 12, y + h + j - 9)], fill=mul(base, 1.14))
            wrap(d, [(x + 6, y - 4), (x + 122, y - 4), (x + 122, y + 16), (x + 6, y + 16)], fill=mul(base, .72))
    for _ in range(5):
        mx, my = random.uniform(0, 1024), random.uniform(0, 1024)
        for _ in range(26): x, y, r = mx + random.gauss(0, 46), my + random.gauss(0, 32), random.uniform(5, 15); wrap(d, [(x + r * math.cos(a), y + r * .8 * math.sin(a)) for a in [k * .9 for k in range(7)]], fill=mul((146, 142, 62), random.uniform(.8, 1.15)))
def scales(d):        # round green shingles
    d.rectangle([0, 0, 1024, 1024], fill=(34, 62, 54)); keep = random.getstate(); random.seed(8)
    for r in range(8, -1, -1):
        for i in range(8):
            x = i * 128 + 64 * (r % 2) + 64; y = r * 128 - 60; base = mul(random.choice([(74, 128, 104), (88, 142, 112), (62, 112, 98), (102, 152, 112), (78, 132, 92)]), random.uniform(.92, 1.08))
            p = [(x - 62, y - 70)] + [(x + 62 * math.cos(math.pi - a * math.pi / 12), y + 84 * math.sin(a * math.pi / 12)) for a in range(13)] + [(x + 62, y - 70)]
            wrap(d, p, fill=base, outline=(38, 60, 52), width=6); wrap(d, [(x - 58, y - 50), (x + 58, y - 50), (x + 58, y - 20), (x - 58, y - 20)], fill=mul(base, .74)); wrap(d, [(x + 40 * math.cos(math.pi - a * math.pi / 12), y + 58 * math.sin(a * math.pi / 12)) for a in range(2, 11)], fill=mul(base, 1.14))
    random.setstate(keep)
def fieldstone(d):    # rough grey blocks in uneven rows
    d.rectangle([0, 0, 1024, 1024], fill=(104, 96, 88)); y = 0
    for h in (118, 142, 106, 134, 122, 150, 112, 140):
        w = [random.uniform(.7, 1.5) for _ in range(6)]; w = [v * 1024 / sum(w) for v in w]; x = random.uniform(0, 160)
        for v in w:
            base = mul(random.choice([(182, 174, 160), (168, 162, 152), (194, 182, 160), (158, 154, 148), (188, 172, 146)]), random.uniform(.93, 1.05)); e = 16; g = 6
            p = [(x + g + e, y + g), (x + v - g - e, y + g + random.uniform(0, 5)), (x + v - g, y + g + e), (x + v - g, y + h - g - e), (x + v - g - e, y + h - g), (x + g + e, y + h - g - random.uniform(0, 5)), (x + g, y + h - g - e), (x + g, y + g + e)]
            wrap(d, p, fill=base, outline=(74, 62, 54), width=5); wrap(d, [(x + g + e, y + g + 8), (x + v - g - e - 4, y + g + 10), (x + v - g - e - 12, y + g + 22), (x + g + e, y + g + 20)], fill=mul(base, 1.12)); x += v
        y += h
def bleed(im):
    a = np.array(im).astype(float); rgb = a[..., :3]; known = a[..., 3] > 128
    for _ in range(24):
        acc = np.zeros_like(rgb); n = np.zeros(known.shape)
        for ax, s in ((0, 1), (0, -1), (1, 1), (1, -1)): k = np.roll(known, s, ax); acc += np.roll(rgb, s, ax) * k[..., None]; n += k
        new = ~known & (n > 0); rgb[new] = acc[new] / n[new][:, None]; known |= new
    return Image.fromarray(a.astype('uint8'))
old = Image.open(SHEET).convert('RGBA'); sheet = Image.new('RGBA', (5 * S, 6 * S), (255, 255, 255, 255)); sheet.paste(old.crop((0, 0, 5 * S, 5 * S)), (0, 0))
for i, im in enumerate([bleed(PAGES['hall']), tile(shingles), tile(fieldstone), bleed(PAGES['villa']), tile(scales)]): sheet.paste(im, (i * S, 5 * S))
sheet.save(SHEET)
if len(sys.argv) > 1:
    o = Image.new('RGBA', (1024, 1024), (120, 160, 90, 255))
    for i, im in enumerate([PAGES['hall'], PAGES['villa'], tile(scales), tile(fieldstone)]): o.alpha_composite(im, (i % 2 * S, i // 2 * S))
    o.convert('RGB').resize((1536, 1536)).save(sys.argv[1])
