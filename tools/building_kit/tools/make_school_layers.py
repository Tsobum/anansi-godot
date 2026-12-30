# Draws layer 41 of the shared sheet: "school" cells (domes of glass bubbles, arcades, gold roofs, gothic windows, stone to be tinted). Run after
# make_mill_layers.py and before make_watercolour.py. Cell positions match kit/school_parts.gd. Needs Pillow + numpy.
#   python3 tools/make_school_layers.py [PREVIEW.png]
import os, math, random, sys
import numpy as np
from PIL import Image, ImageDraw
HERE = os.path.dirname(os.path.abspath(__file__)); SHEET = HERE + '/../../../assets/buildings/surfaces.png'
S, Q = 512, 4; INK = (58, 38, 30); random.seed(141)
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

MARBLE = (222, 217, 211); SHADE = (196, 192, 198); GILT = (214, 164, 72); GLASS = (104, 160, 208); TEAL = (84, 158, 160); PANE = (66, 72, 96); HEDGE = (104, 138, 70)
def wall(c, w, h, col=MARBLE, step=16, seed=1):                      # large smooth blocks, hardly drawn
    random.seed(seed); c.rect(-2, -2, w + 2, h + 2, col, None)
    for r in range(h // step + 1):
        c.line([(0, r * step), (w, r * step)], mul(col, .87), .8)
        for k in range(3): x = (k + .5 * (r % 2)) * w / 2.0; c.line([(x, r * step), (x, r * step + step)], mul(col, .88), .8)
def lancet(x0, x1, y0, y1):                                          # pointed arch
    w = x1 - x0; m = (x0 + x1) / 2; r = [(x0 + w * (1 - math.cos(t * math.pi / 3 / 8)), y0 + w * .87 - w * math.sin(t * math.pi / 3 / 8)) for t in range(9)]
    return [(x0, y1)] + r + [(2 * m - x, y) for x, y in r[::-1]] + [(x1, y1)]
def bubble(c, x, y, r, col, rim, stretch=1.0, turn=0.0):             # glass or pearl; on the edge of a dome it is drawn flatter
    pts = lambda q, ox=0, oy=0: [(x + ox + math.cos(turn) * math.cos(t) * q - math.sin(turn) * math.sin(t) * q * stretch, y + oy + math.sin(turn) * math.cos(t) * q + math.cos(turn) * math.sin(t) * q * stretch) for t in [k * math.pi / 9 for k in range(18)]]
    c.poly(pts(r), rim, INK, 1.1); c.poly(pts(r * .82), mul(col, .86), None); c.poly(pts(r * .62, -r * .08, -r * .08), col, None); c.poly(pts(r * .25, -r * .26, -r * .28), (246, 250, 252), None)
def dome(x, y, size, seed, sizes, keep, colour, base, rim):          # seen from above, the angle from the top is the distance to the middle
    c = Cell(x, y, size, size); c.rect(-2, -2, size + 2, size + 2, base, None); m = size / 2; random.seed(seed); had = []
    for r in sizes:
        for _ in range(900):
            a, d = random.uniform(0, 2 * math.pi), math.sqrt(random.random()) * (m - 2); px, py = m + math.cos(a) * d, m + math.sin(a) * d
            if keep(a, d / m, r / m) and all(math.hypot(px - q[0], py - q[1]) > r + q[2] + .8 for q in had): had.append((px, py, r, a, d / m))
    for px, py, r, a, d in had: k, col = colour(d, r / m); bubble(c, px, py, r, col, rim(k), 1 / (1 + .25 * d * d), a + math.pi / 2)
    c.done()
PEARL = (212, 208, 218)
def shell_keep(a, d, r):
    drip = abs(((a / (2 * math.pi) * 9) % 1) - .5) * 2               # nine strings of drops run down
    return d > .16 and d + r < .64 + .22 * drip ** 3 and (d < .6 or r < .05)
def shell_colour(d, r): glass = r > .06 or random.random() < .22; return glass, GLASS if glass else PEARL
dome(0, 0, 256, 3, (12, 9.5, 7, 5, 3.4, 2.2), shell_keep, shell_colour, (226, 219, 208), lambda k: GILT if k and random.random() < .4 else SHADE)
dome(256, 0, 160, 5, (12, 9, 6.5, 4.5, 3, 2), lambda a, d, r: d > .14 and d + r < .97, lambda d, r: (True, GLASS), (224, 222, 222), lambda k: (192, 192, 204))

c = Cell(416, 0, 96, 64); c.rect(-2, -2, 98, 66, MARBLE, None)       # egg dome: two rows of oval stones between gold ribs
for k in range(4):
    x = 12 + 24 * k; c.line([(x - 12, 0), (x - 12, 64)], INK, 3.6); c.line([(x - 12, 0), (x - 12, 64)], GILT, 2.2)
    for y, r in ((44, 9), (18, 7)): c.d.ellipse([(x - r * .8 - 1.5) * Q, (y - r * 1.35 - 1.5) * Q, (x + r * .8 + 1.5) * Q, (y + r * 1.35 + 1.5) * Q], fill=GILT, outline=INK, width=4); c.d.ellipse([(x - r * .8) * Q, (y - r * 1.35) * Q, (x + r * .8) * Q, (y + r * 1.35) * Q], fill=GLASS); c.disc(x - 2.2, y - 4, 2, (240, 248, 252), None)
c.line([(96, 0), (96, 64)], GILT, 2.2); c.done()
c = Cell(416, 64, 96, 48); wall(c, 96, 48)                           # row of small windows
for k in range(3): x = 16 + 32 * k; c.poly(lancet(x - 9, x + 9, 7, 46), mul(MARBLE, 1.06), INK, 1.3); c.poly(lancet(x - 6, x + 6, 12, 46), PANE, INK, 1.2); c.line([(x, 14), (x, 46)], SHADE, 1.2)
c.done()
c = Cell(416, 112, 96, 48); c.rect(-2, -2, 98, 50, (128, 184, 206), None)     # glass roof
for k in range(7): x = k * 16; c.line([(x, 0), (x, 48)], INK, 3); c.line([(x, 0), (x, 48)], GILT if k % 2 == 0 else (222, 232, 236), 1.8)
for y in (16, 32): c.line([(0, y), (96, y)], (206, 226, 234), 1.4)
for k in range(6): c.poly([(k * 16 + 3, 14), (k * 16 + 9, 2), (k * 16 + 12, 2), (k * 16 + 6, 14)], (188, 222, 236), None)
c.rect(-2, 43, 98, 50, GILT, INK, 1.4); c.done()

def columns(x, y, w, h, n, high):                                    # arches on slim columns with a balustrade; see-through
    c = Cell(x, y, w, h); b_ = w / n; s = max(3.2, b_ * .085); c.rect(-2, -2, w + 2, high, MARBLE, None)
    for k in range(n):
        x0 = k * b_; hole = Image.new('L', c.im.size); p = lancet(x0 + s, x0 + b_ - s, 9 + h * .04, h + 4)
        c.rect(x0, high - 2, x0 + s, h, MARBLE, None); c.rect(x0 + b_ - s, high - 2, x0 + b_, h, MARBLE, None); c.rect(x0 + s, high - 2, x0 + b_ - s, h * .55, MARBLE, None)
        ImageDraw.Draw(hole).polygon([(a * Q, b * Q) for a, b in p], fill=255); c.im.paste((0, 0, 0, 0), (0, 0), hole); c.line(p[1:-1], INK, 1.6)
        for o in (-1, 1): m = x0 + b_ / 2; c.poly([(m + o * b_ * .46, high * .30), (m + o * b_ * .20, high * .32), (m + o * b_ * .43, high * .86)], GILT, INK, .9)
        for q in (x0 + s, x0 + b_ - s): c.line([(q, h * .42), (q, h)], INK, 1.3)
        for q, o in ((x0, 1), (x0 + b_, -1)): c.rect(min(q, q + o * (s + 1.6)), h * .39, max(q, q + o * (s + 1.6)), h * .45, GILT, INK, 1); c.rect(min(q, q + o * (s + 1.6)), h * .95, max(q, q + o * (s + 1.6)), h + 2, SHADE, INK, 1)
        t = h * .80; c.rect(x0 + s, t, x0 + b_ - s, t + 3.4, MARBLE, INK, 1); [c.line([(x0 + s + 3 + j * 4.6, t + 4), (x0 + s + 3 + j * 4.6, h)], INK, 2.8) or c.line([(x0 + s + 3 + j * 4.6, t + 4), (x0 + s + 3 + j * 4.6, h)], MARBLE, 1.5) for j in range(int((b_ - 2 * s - 2) / 4.6))]
    c.rect(-2, -2, w + 2, 4, GILT, INK, 1.2); c.done()
columns(256, 160, 128, 96, 2, 40); columns(384, 160, 128, 64, 4, 26)
c = Cell(384, 224, 128, 32); c.rect(-2, -2, 130, 34, MARBLE, None)   # band of gold scrolls under a rail
c.rect(-2, 6, 130, 24, mul(MARBLE, .95), INK, 1.2); [c.d.arc([(k * 16 + 2) * Q, (9 + 2 * (k % 2)) * Q, (k * 16 + 14) * Q, (19 + 2 * (k % 2)) * Q], 0 if k % 2 else 180, 180 if k % 2 else 360, fill=mul(GILT, .9), width=9) for k in range(8)]; [c.disc(k * 16, 15, 2, GILT, INK, .7) for k in range(9)]
for y in (3, 27): c.line([(0, y), (128, y)], INK, 3.6); c.line([(0, y), (128, y)], GILT, 2)
c.done()
c = Cell(0, 256, 128, 96); wall(c, 128, 96, mul(MARBLE, .84), 16, 4) # the wall behind the arches
for k in range(2): x = 32 + 64 * k; c.poly(lancet(x - 14, x + 14, 20, 82), GILT, INK, 1.3); c.poly(lancet(x - 11, x + 11, 26, 79), PANE, INK, 1.2); c.line([(x, 28), (x, 79)], SHADE, 1.6); [c.line([(x - 11, y), (x + 11, y)], SHADE, 1.2) for y in (48, 63)]
c.done()
c = Cell(128, 256, 64, 96)                                           # gold oval window
E = lambda rx, ry, f, o=INK, t=5: c.d.ellipse([(32 - rx) * Q, (48 - ry) * Q, (32 + rx) * Q, (48 + ry) * Q], fill=f, outline=o, width=t)
for x, y in ((32, 3), (32, 93), (3, 48), (61, 48)): c.disc(x, y, 3.2, GILT)
E(28, 44, GILT); E(22, 38, mul(TEAL, .8)); E(15, 28, TEAL, None); E(8, 16, (150, 208, 196), None)
for t in range(8): a = t * math.pi / 4 + .39; c.line([(32 + 10 * math.cos(a), 48 + 19 * math.sin(a)), (32 + 22 * math.cos(a), 48 + 38 * math.sin(a))], mul(GILT, .9), 1.8)
E(10, 19, None, mul(GILT, .9), 7); E(22, 38, None, INK, 4); c.done()

def ogee(w, y0, y1, k=1.0): return [(w / 2 + s * w / 2 * k * x, y0 + (y1 - y0) * (1 - y)) for s, seq in ((-1, OG), (1, OG[::-1])) for x, y in seq]
OG = ((1, 0), (.55, .30), (.22, .66), (0, 1))
c = Cell(192, 256, 96, 128); wall(c, 96, 128, MARBLE, 14, 8)         # face of the great tower: gable above, two lights and a rose below
c.poly(lancet(16, 80, 34, 126), mul(MARBLE, .92), INK, 1.5); [c.poly(lancet(x - 12, x + 12, 66, 126), mul(PANE, .95), INK, 1.4) for x in (33, 63)]; [c.line([(x, 70), (x, 126)], SHADE, 1.6) for x in (33, 63)]; c.disc(48, 55, 8, PANE, INK, 1.6); c.disc(48, 55, 3, (120, 140, 180), None)
g = ogee(96, 2, 62); c.line(g, INK, 9); c.line(g, mul(MARBLE, 1.06), 6.6); c.line(ogee(96, 9, 66, .96), mul(GILT, .95), 1.6)
for x in (3, 93): c.rect(x - 4, 62, x + 4, 130, mul(MARBLE, .96), INK, 1.2)
c.done()
c = Cell(288, 256, 128, 160); wall(c, 128, 160, MARBLE, 16, 9)       # front of the porch: open arch between columns
for q in range(6): c.d.arc([(34 + q * 3) * Q, (26 + q * 9) * Q, (94 - q * 3) * Q, (70 + q * 7) * Q], 190, 350, fill=mul(GILT, .95), width=5)
c.disc(64, 40, 7, GILT, INK, 1.3); c.disc(64, 40, 4.6, GLASS, INK, 1)
p = lancet(30, 98, 62, 166); c.poly(lancet(22, 106, 52, 166), mul(MARBLE, .94), INK, 1.6); hole = Image.new('L', c.im.size); ImageDraw.Draw(hole).polygon([(a * Q, b * Q) for a, b in p], fill=255); c.im.paste((0, 0, 0, 0), (0, 0), hole); c.line(p, INK, 1.8)
g = ogee(128, 2, 78); c.line(g, INK, 11); c.line(g, mul(MARBLE, 1.06), 8.4); c.line(ogee(128, 11, 82, .95), GILT, 2)
for x in (8, 26, 102, 120): c.rect(x - 4.5, 92, x + 4.5, 160, mul(MARBLE, 1.03), INK, 1.3); c.rect(x - 6.5, 84, x + 6.5, 92, GILT, INK, 1.2); c.rect(x - 6.5, 153, x + 6.5, 162, SHADE, INK, 1.2); c.line([(x - 1.5, 94), (x - 1.5, 152)], SHADE, 1)
c.done()
c = Cell(416, 256, 64, 112); p = lancet(1, 63, 1, 114); c.poly(p, mul(MARBLE, .95), INK, 1.4); p = lancet(6, 58, 8, 114); c.poly(p, mul(GILT, .86), INK, 1.6); c.line([(32, 10), (32, 112)], INK, 2)      # gilded door
for s in (-1, 1):
    for y in (42, 62, 82, 100): c.d.arc([(32 + s * 13 - 8) * Q, (y - 8) * Q, (32 + s * 13 + 8) * Q, (y + 8) * Q], 0, 290, fill=mul(GILT, 1.18), width=8); c.disc(32 + s * 13, y, 2.2, mul(GILT, .6), None)
c.done()
c = Cell(480, 256, 32, 96); c.poly(lancet(2, 30, 3, 95), (232, 232, 232), INK, 1.4); c.poly(lancet(7, 25, 13, 90), PANE, INK, 1.4); c.line([(16, 16), (16, 90)], (190, 190, 196), 1.4); c.done()      # single light, to be tinted
def scales(x, y, w, h, col, edge, sx, sy, seed, vary):               # rounded roof scales
    c = Cell(x, y, w, h); random.seed(seed); c.rect(-2, -2, w + 2, h + 2, col, None); n = w // sx; tint = [[random.uniform(1 - vary, 1 + vary) for _ in range(n)] for _ in range(h // sy + 3)]
    for r in range(h // sy + 1, -2, -1):
        for k in range(-1, n + 1): q = (k + .5 * (r % 2)) * sx; c.poly([(q, r * sy)] + [(q + sx / 2 - sx / 2 * math.cos(t * math.pi / 6), r * sy + sy * .4 + sy * .9 * math.sin(t * math.pi / 6)) for t in range(7)] + [(q + sx, r * sy)], mul(col, tint[r % len(tint)][k % n]), edge, 1.1)
    return c
scales(0, 352, 128, 80, (220, 172, 78), (128, 84, 40), 16, 10, 2, .08).done()
c = scales(128, 384, 128, 96, (228, 222, 212), (176, 166, 160), 16, 12, 6, .03)      # white scales with gold lines
for k in range(4):
    x = 16 + 32 * k; c.line([(x + 9 * math.sin(t / 3.2 + k), t * 4) for t in range(26)], mul(GILT, .95), 2)
    for y in (14, 44, 74): c.line([(x, y), (x + 12, y + 7), (x + 14, y + 16)], mul(GILT, .95), 1.5)
c.done()
c = Cell(0, 432, 128, 48); random.seed(21); c.rect(-2, -2, 130, 50, mul(HEDGE, .74), None)      # clipped hedge
for k in range(330):
    x, y = random.uniform(0, 128), random.uniform(0, 48); r = random.uniform(2, 4.2); f = mul(HEDGE, 1.22 - y / 90 + random.uniform(-.14, .12))
    for o in (-128, 0, 128): c.disc(x + o, y, r, f, mul(HEDGE, .55) if k % 4 == 0 else None, .7)
c.done()
c = Cell(0, 480, 128, 32); [c.poly([(x - 2, 6), (x + 2, 6), (x + 3, 16), (x + 1.6, 24), (x + 2.4, 28), (x - 2.4, 28), (x - 1.6, 24), (x - 3, 16)], MARBLE, INK, 1) for x in range(4, 128, 8)]; c.rect(-2, 0, 130, 6, mul(MARBLE, 1.05), INK, 1.2); c.rect(-2, 27, 130, 34, SHADE, INK, 1.2); c.done()      # balustrade
c = Cell(256, 416, 96, 64); up = [(96 * t / 12, 61 - 52 * math.sin(t / 12 * math.pi / 2)) for t in range(13)]; c.poly([(0, 40)] + [(x, max(0, y - 14 - x * .02)) for x, y in up] + up[::-1], (226, 226, 226), INK, 1.7); c.line([(x, max(3, y - 9)) for x, y in up], (190, 190, 194), 1.4); c.done()      # flying buttress: foot at the left, to be tinted
c = Cell(352, 416, 64, 96); wall(c, 64, 96, (226, 226, 226), 12, 12); c.poly(lancet(16, 48, 14, 90), (246, 246, 246), INK, 1.5); c.poly(lancet(21, 43, 23, 90), (96, 96, 112), INK, 1.5); c.poly([(21, 90), (43, 90), (43, 60)], (70, 70, 88), None); c.line([(0, 93), (64, 93)], INK, 2); c.done()      # bell storey, to be tinted
c = Cell(416, 368, 96, 80); random.seed(31); c.rect(-2, -2, 98, 82, (214, 214, 214), None)      # tall wall of cut stone, to be tinted
for r in range(8):
    for k in range(5): x = (k - .5 * (r % 2)) * 24; c.rect(x, r * 10, x + 24, r * 10 + 10, mul((222, 222, 222), random.uniform(.93, 1.05)), (150, 146, 146), .9)
c.done()
c = Cell(416, 448, 48, 64); c.poly(lancet(1, 47, 1, 66), (222, 216, 208), INK, 1.4); c.poly(lancet(7, 41, 10, 66), (142, 94, 62), INK, 1.5); [c.line([(x, 14), (x, 64)], mul((142, 94, 62), .62), 1.2) for x in (15, 24, 33)]; [c.line([(8, y), (40, y)], (70, 60, 58), 2.4) for y in (34, 54)]; c.disc(34, 44, 1.8, GILT, INK, .7); c.done()      # wooden door
c = Cell(464, 448, 48, 64); [c.rect(-2, y, 50, y + 8, mul(MARBLE, 1.04), None) or c.rect(-2, y + 5, 50, y + 8, mul(SHADE, .86), None) or c.line([(0, y + 8), (48, y + 8)], INK, 1) for y in range(0, 64, 8)]; c.done()      # flight of steps

a = np.array(page).astype(float); rgb = a[..., :3]; known = a[..., 3] > 128
for _ in range(24):
    acc = np.zeros_like(rgb); n = np.zeros(known.shape)
    for ax, s in ((0, 1), (0, -1), (1, 1), (1, -1)): k = np.roll(known, s, ax); acc += np.roll(rgb, s, ax) * k[..., None]; n += k
    new = ~known & (n > 0); rgb[new] = acc[new] / n[new][:, None]; known |= new
sheet = Image.open(SHEET).convert('RGBA'); sheet.paste(Image.fromarray(a.astype('uint8')), (S, 8 * S)); sheet.save(SHEET)
if len(sys.argv) > 1: o = Image.new('RGBA', (S, S), (120, 160, 90, 255)); o.alpha_composite(page); o.convert('RGB').resize((1280, 1280)).save(sys.argv[1])
