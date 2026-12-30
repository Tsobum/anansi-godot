# Draws layer 44 of the shared sheet: "mine" cells (split rock, wooden tiles, a tunnel, carts, ore, rails, a winding wheel). Below them the forge cells.
# Run after make_keep_layers.py and before make_watercolour.py. Cell positions match kit/mine_parts.gd.
#   python3 tools/make_mine_layers.py [PREVIEW.png]
import os, math, random, sys
import numpy as np
from PIL import Image, ImageDraw
HERE = os.path.dirname(os.path.abspath(__file__)); SHEET = HERE + '/../../../assets/buildings/surfaces.png'
S, Q = 512, 4; INK = (58, 38, 30); random.seed(171)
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

def cut(c, pts):                                                     # makes a hole
    m = Image.new('L', c.im.size); ImageDraw.Draw(m).polygon([(a * Q, b * Q) for a, b in pts], fill=255); c.im.paste((0, 0, 0, 0), (0, 0), m)

BLOCK = (222, 212, 178); PALE = (234, 226, 198); SLATE = (100, 113, 134); PANE = (92, 122, 168); RED = (188, 48, 42); GOLD = (240, 186, 66); BLUE = (52, 92, 152)
def leaded(c, pts, step=7, col=PANE):                                # leaded diamonds inside an outline
    x0 = min(p[0] for p in pts); x1 = max(p[0] for p in pts); y0 = min(p[1] for p in pts); y1 = max(p[1] for p in pts)
    k = Image.new('RGBA', c.im.size); d = ImageDraw.Draw(k); m = Image.new('L', c.im.size); ImageDraw.Draw(m).polygon([(a * Q, b * Q) for a, b in pts], fill=255)
    for r in range(-1, int((y1 - y0) / step * 2) + 3):
        for q in range(-1, int((x1 - x0) / step) + 2):
            x = x0 + (q + .5 * (r % 2)) * step; y = y0 + r * step * .7; p = [(x * Q, (y - step * .7) * Q), ((x + step / 2) * Q, y * Q), (x * Q, (y + step * .7) * Q), ((x - step / 2) * Q, y * Q)]
            d.polygon(p, fill=mul(col, random.uniform(.82, 1.12)) + (255,)); d.line(p + [p[0]], fill=(48, 56, 78, 255), width=int(.8 * Q))
    c.im.paste(k, (0, 0), m); c.poly(pts, None, INK, 1.6)
def ogive(x0, x1, y0, y1, n=8):                                       # pointed arch
    w = x1 - x0; h = w * .9; l = [(x0 + w * .5 * (1 - math.cos(t / n * math.pi / 2)) ** .9, y0 + h - h * math.sin(t / n * math.pi / 2) ** .92) for t in range(n + 1)]
    return [(x0, y1)] + l + [(x1 + x0 - a, b) for a, b in l[::-1][1:]] + [(x1, y1)]
def dressed(c, x0, x1, y0, y1, w=7, n=5):                             # stones around a pointed opening
    i = ogive(x0, x1, y0, y1, n)[1:-1]; o = ogive(x0 - w, x1 + w, y0 - w * 1.3, y1, n)[1:-1]
    for k in range(len(i) - 1): c.poly([i[k], i[k + 1], o[k + 1], o[k]], mul(BLOCK, random.uniform(.94, 1.1)), INK, 1.2)
    y = i[0][1]; m = max(2, int((y1 - y) / 12)); h = (y1 - y) / m
    for k in range(m):
        for s, x in ((-1, x0), (1, x1)): q = w + 3 * (k % 2) - 1; c.rect(min(x, x + s * q), y + k * h, max(x, x + s * q), y + k * h + h, mul(BLOCK, random.uniform(.94, 1.1)), INK, 1.2)
def rubble(c, w, h, step=12.8, seed=1, joints=.55):                   # pale limestone, many joints worn away
    random.seed(seed); c.rect(-2, -2, w + 2, h + 2, BLOCK, None)
    for r in range(int(h / step) + 1):
        y = r * step; x = -random.uniform(0, 14); first = x; row = []
        while x < first + w - 7: q = random.uniform(12, 25); q = first + w - x if first + w - x - q < 9 else q; row.append((x, q, random.uniform(.94, 1.06), random.random() < joints)); x += q
        for x, q, f, j in row:
            for o in (0, w):
                c.rect(x + o, y, x + o + q, y + step, mul(BLOCK, f), None)
        for x, q, f, j in row:
            for o in (0, w):
                if j: c.line([(x + o + 1, y + step - .4), (x + o + q * .96, y + step - .4)], mul(BLOCK, .40), 1.7); c.line([(x + o, y + 1), (x + o, y + step)], mul(BLOCK, .44), 1.5)
def stains(c, w, h, n, cols, r0=8, r1=22, a=70):                      # soft wet stains; they wrap round
    from PIL import ImageFilter
    k = Image.new('RGBA', c.im.size, (0, 0, 0, 0)); acc = np.zeros((c.im.size[1], c.im.size[0], 4), float)
    for _ in range(n):
        col = random.choice(cols); x = random.uniform(0, w); y = random.uniform(0, h); r = random.uniform(r0, r1); m = Image.new('L', c.im.size); d = ImageDraw.Draw(m)
        for ox in (-w, 0, w):
            for oy in (-h, 0, h): d.ellipse([(x + ox - r) * Q, (y + oy - r * .6) * Q, (x + ox + r) * Q, (y + oy + r * .6) * Q], fill=a)
        base = c.im.convert('RGB'); m = m.filter(ImageFilter.GaussianBlur(4 * Q)); c.im.paste(Image.composite(Image.new('RGB', base.size, col), base, m).convert('RGBA'), (0, 0), None if c.im.getextrema()[3][0] == 255 else c.im.split()[3])
    c.d = ImageDraw.Draw(c.im)


STONE = (184, 182, 178); WOOD = (150, 104, 66); ORE = (168, 84, 58); random.seed(181)
def rocks(c, w, h, nx, ny, col, spread=.24, warm=.3, lines=1.7):      # facets of split rock with ink cracks between the blocks
    pts = [[(i * w / nx + random.uniform(-.34, .34) * w / nx, j * h / ny + random.uniform(-.34, .34) * h / ny) for i in range(-1, nx + 2)] for j in range(-1, ny + 2)]
    c.rect(-4, -4, w + 4, h + 4, col, None)
    for j in range(ny + 2):
        for i in range(nx + 2):
            p = [pts[j][i], pts[j][i + 1], pts[j + 1][i + 1], pts[j + 1][i]]; m = (sum(a for a, b in p) / 4 + random.uniform(-3, 3), sum(b for a, b in p) / 4 + random.uniform(-4, 4))
            for k, f in enumerate((1.10, .97, .86, 1.0)):
                b = mul(col, f * random.uniform(1 - spread / 3, 1 + spread / 3)); b = tuple(int(x * (1 - .5 * warm) + y * .5 * warm) for x, y in zip(b, (206, 188, 156))) if random.random() < warm else b
                c.poly([p[k], p[(k + 1) % 4], m], b, None)
            c.poly(p, None, (52, 48, 56), lines)
            for _ in range(2): x = random.choice(p); t = random.uniform(.3, .6); c.line([x, (x[0] + (m[0] - x[0]) * t + 2, x[1] + (m[1] - x[1]) * t)], mul(col, .5), 1)
def lumps(c, w, h, col, n=26):                                        # broken ore
    c.rect(-2, -2, w + 2, h + 2, mul(col, .45), None)
    for k in range(n):
        x = random.uniform(2, w - 2); y = random.uniform(2, h - 2); r = random.uniform(5, 9); p = [(x + r * random.uniform(.8, 1.1) * math.cos(a), y + r * random.uniform(.7, 1) * math.sin(a)) for a in [q * math.pi / 3 + .3 for q in range(6)]]
        c.poly(p, mul(col, random.uniform(.85, 1.15)), INK, 1.3); c.poly([p[4], p[5], (x, y), p[3]], mul(col, 1.4), None)
def grass(c, w, h, n, base=0, cols=((126, 146, 66), (158, 168, 84), (100, 124, 58))):
    for k in range(n): x = w * (.2 + .6 * k / (n - 1)); b = (x - w / 2) * .8 + random.uniform(-4, 4); t = h * random.uniform(.12, .5); c.poly([(x - 2.6, h - base), (x + b * .5, (h + t) / 2), (x + b, t), (x + b * .5 + 2.4, (h + t) / 2 + 2), (x + 2.6, h - base)], random.choice(cols), mul(cols[2], .6), .8)

c = Cell(0, 0, 192, 128); rocks(c, 192, 128, 5, 3, STONE); c.done()
c = Cell(192, 0, 160, 96); c.rect(-2, -2, 162, 98, mul(WOOD, .6), None)      # wooden tiles, repeat both ways
for r in range(8):
    for k in range(-1, 12): random.seed(r * 40 + k % 11); w = 160 / 11; x = (k + .5 * (r % 2)) * w; c.rect(x, r * 12 - 1, x + w, r * 12 + 10.6 + random.uniform(0, 1), mul(WOOD, random.uniform(.80, 1.18)), mul(WOOD, .34), 1.4)
c.done(); random.seed(182)
c = Cell(352, 0, 128, 112); rocks(c, 128, 112, 4, 4, mul(STONE, .50), .2, .1)      # looking into the tunnel
c.poly([(36, 114), (40, 34), (92, 34), (96, 114)], (50, 48, 60), None); c.poly([(48, 114), (50, 50), (60, 42), (74, 42), (84, 52), (86, 114)], (26, 24, 34), None); beam(c, [(34, 114), (38, 28)], mul(WOOD, .66), 7); beam(c, [(98, 114), (94, 28)], mul(WOOD, .66), 7); beam(c, [(28, 28), (104, 28)], mul(WOOD, .7), 9); beam(c, [(40, 52), (56, 34)], mul(WOOD, .6), 4.5); beam(c, [(92, 52), (76, 34)], mul(WOOD, .6), 4.5); c.done()
c = Cell(0, 128, 96, 64); c.rect(-2, -2, 98, 66, WOOD, None)          # side of a cart
for k in range(4): c.rect(-2, 8 + k * 13, 98, 21 + k * 13, mul(WOOD, random.uniform(.9, 1.12)), mul(WOOD, .4), 1.3)
for x in (5, 48, 91): c.rect(x - 5, -2, x + 5, 66, (128, 126, 132), INK, 1.5); [c.disc(x, y, 1.7, STEEL, INK, .7) for y in (16, 30, 44)]
for y in (4, 60): c.rect(-2, y - 5, 98, y + 5, (128, 126, 132), INK, 1.5); [c.disc(x, y, 1.6, STEEL, INK, .7) for x in (16, 30, 66, 80)]
c.done()
c = Cell(96, 128, 64, 48); lumps(c, 64, 48, ORE); c.done(); c = Cell(160, 128, 64, 48); lumps(c, 64, 48, (92, 92, 104)); c.done()
c = Cell(224, 128, 128, 128)                                          # winding wheel
for k in range(8): a = k * math.pi / 4 + .2; beam(c, [(64, 64), (64 + 54 * math.cos(a), 64 + 54 * math.sin(a))], WOOD, 7)
c.disc(64, 64, 61, None, INK, 14); c.disc(64, 64, 59.8, None, mul(WOOD, 1.02), 11.5); c.disc(64, 64, 55.5, None, mul(WOOD, .62), 1.6); c.disc(64, 64, 13, mul(WOOD, .9), INK, 2); c.disc(64, 64, 6, IRON, INK, 1.6); c.done()
c = Cell(352, 112, 64, 48); grass(c, 64, 48, 13); c.done()
c = Cell(416, 112, 64, 64); grass(c, 64, 64, 9)                       # lavender
for x, y in ((18, 14), (32, 6), (46, 18)): c.line([(32 + (x - 32) * .3, 62), (x, y)], (110, 130, 70), 1.6); [c.disc(x + (-1) ** k * 2.6, y + k * 4.4, 3.3, (190, 140, 206), (110, 70, 130), .8) for k in range(5)]
c.done()
c = Cell(0, 192, 96, 64)                                              # rails from above, running sideways; see-through between the sleepers
for k in range(5): x = 9.6 + 19.2 * k; c.rect(x - 5, 5, x + 5, 59, mul(WOOD, random.uniform(.8, 1.05)), INK, 1.4)
for y in (17, 47): c.rect(-2, y - 3.4, 98, y + 3.4, (122, 126, 138), INK, 1.4); c.line([(0, y - 1), (96, y - 1)], STEEL, 1.4)
c.done()
c = Cell(96, 176, 128, 80); c.rect(-2, -2, 130, 82, (228, 212, 176), None)      # cracked plaster over stone
for x, y in ((14, 20), (70, 12), (100, 40), (38, 48)): p = [(x, y)]; [p.append((p[-1][0] + random.uniform(-3, 8), p[-1][1] + random.uniform(4, 8))) for _ in range(3)]; c.line(p, (150, 128, 100), 1.2)
for r in range(2):
    x = -8.0 * r
    while x < 130: w = random.uniform(14, 24); c.rect(x, 62 + r * 10, x + w, 72 + r * 10, mul((190, 184, 168), random.uniform(.85, 1.1)), INK, 1.2) if r or random.random() < .55 else None; x += w
for x, y in ((56, 34), (104, 20), (20, 40)): [c.rect(x + a, y + b, x + a + 11, y + b + 7, mul((196, 188, 170), random.uniform(.9, 1.08)), (128, 112, 96), 1) for a, b in ((0, 0), (11, 0), (5, 7))]
c.done()
c = Cell(352, 176, 96, 96); around(c, 14, 82, 14, 98, 10, 9); c.poly(arch(14, 82, 14, 98), (58, 50, 54), INK, 2); c.poly([(18, 98), (80, 98), (80, 46), (48, 30)], (38, 32, 38), None); c.done()
c = Cell(448, 176, 44, 80); p = [(2, 78), (2, 16), (14, 7), (28, 3), (42, 2), (42, 78)]; c.poly(p, WOOD, INK, 2); [c.line([(x, 8), (x, 78)], mul(WOOD, .5), 1.4) for x in (12, 22, 32)]; beam(c, [(4, 26), (40, 26)], mul(WOOD, 1.1), 6); beam(c, [(4, 68), (40, 68)], mul(WOOD, 1.1), 6); beam(c, [(6, 64), (38, 30)], mul(WOOD, 1.05), 5); c.done()
c = Cell(0, 256, 64, 64); c.rect(4, 4, 60, 58, mul(WOOD, 1.02), INK, 1.8); leaded(c, [(13, 14), (51, 14), (51, 49), (13, 49)], 30); beam(c, [(32, 12), (32, 50)], WOOD, 4); beam(c, [(12, 31), (52, 31)], WOOD, 4); c.rect(1, 52, 63, 60, mul(WOOD, .9), INK, 1.6); c.rect(1, 3, 63, 11, mul(WOOD, .95), INK, 1.6); c.done()
c = Cell(64, 256, 40, 40); c.disc(20, 20, 18, (120, 124, 136), INK, 2); c.disc(20, 20, 12, (92, 80, 74), INK, 1.5); c.disc(20, 20, 5, STEEL, INK, 1.4); c.done()
c = Cell(112, 256, 192, 80); c.rect(-2, -2, 194, 82, (62, 48, 44), None)      # open truss of a gable; the triangle is cut by the model
for x in (48, 96, 144): beam(c, [(x, 80), (x, 0)], WOOD, 8)
beam(c, [(96, 70), (52, 34)], WOOD, 6); beam(c, [(96, 70), (140, 34)], WOOD, 6); beam(c, [(48, 74), (22, 60)], WOOD, 6); beam(c, [(144, 74), (170, 60)], WOOD, 6)
beam(c, [(-2, 82), (96, 3)], mul(WOOD, 1.05), 11); beam(c, [(194, 82), (96, 3)], mul(WOOD, 1.05), 11); beam(c, [(-2, 75), (194, 75)], mul(WOOD, 1.05), 11); c.done()
c = Cell(304, 272, 128, 64); c.rect(-2, -2, 130, 66, (150, 148, 142), None)      # dry stone wall
for r in range(4):
    x = -random.uniform(0, 14)
    while x < 130: w = random.uniform(18, 32); c.rect(x, r * 16, x + w, r * 16 + 16, mul((190, 188, 178), random.uniform(.84, 1.1)), INK, 1.6); x += w
c.done()

# Forge cells, in the lower part of the same layer (kit/forge_parts.gd)
random.seed(190); STRAWS = ((222, 184, 96), (206, 164, 78), (236, 204, 124), (188, 146, 70)); CANVAS = (232, 216, 180)
c = Cell(0, 344, 128, 80); c.rect(-2, -2, 130, 70, STRAWS[0], None)     # thatch, ragged below
for k in range(620): x = random.uniform(-3, 131); y = random.uniform(-6, 66); c.line([(x, y), (x + random.uniform(-3, 3), y + random.uniform(8, 15))], random.choice(STRAWS), random.uniform(1, 2.2))
for k in range(46): x = k * 2.9; c.poly([(x - 2.4, 62), (x + 2.6, 62), (x + random.uniform(-2, 2), random.uniform(70, 79))], random.choice(STRAWS), (120, 88, 44), .7)
for k in range(60): x = random.uniform(0, 128); y = random.uniform(4, 60); c.line([(x, y), (x + random.uniform(-2, 2), y + 8)], (138, 102, 50), .9)
c.done()
c = Cell(128, 344, 128, 80); c.rect(-2, -2, 130, 82, CANVAS, None)      # tent cloth with stains and seams
for k in range(9): x = random.uniform(0, 128); y = random.uniform(0, 80); r = random.uniform(7, 17); c.poly([(x + r * random.uniform(.7, 1.2) * math.cos(a), y + r * .6 * random.uniform(.7, 1.2) * math.sin(a)) for a in [q * math.pi / 5 for q in range(10)]], mul(CANVAS, random.uniform(.90, 1.06)), None)
for x in (32, 64, 96): c.line([(x, -2), (x + 2, 40), (x - 1, 82)], mul(CANVAS, .72), 1.2)
for k in range(9): x = random.uniform(4, 120); y = random.uniform(4, 60); c.line([(x, y), (x + random.uniform(4, 14), y + random.uniform(4, 18))], mul(CANVAS, .74), 1)
c.rect(-2, 74, 130, 82, mul(CANVAS, .86), None); c.done()
c = Cell(256, 344, 128, 48); c.rect(2, 3, 126, 9, WOOD, INK, 1.6)       # tongs and hammers on a rail
for k in range(5):
    x = 14 + 17 * k
    for s in (-1, 1): c.line([(x + s * 1.5, 8), (x + s * 5, 14), (x - s * 1, 20), (x - s * 5, 44)], INK, 3.4); c.line([(x + s * 1.5, 8), (x + s * 5, 14), (x - s * 1, 20), (x - s * 5, 44)], IRON, 1.7)
for x in (98, 114): c.rect(x - 1.8, 7, x + 1.8, 34, mul(WOOD, 1.1), INK, 1.2); c.rect(x - 7, 32, x + 7, 41, IRON, INK, 1.5)
c.done()
c = Cell(256, 392, 128, 24); c.rect(-2, -2, 130, 26, (178, 98, 74), None); c.rect(-2, 4, 130, 20, (218, 158, 124), INK, 1)      # fret band under the battlement
for k in range(8): x = 16 * k; c.line([(x + 2, 16), (x + 2, 8), (x + 12, 8), (x + 12, 13), (x + 7, 13)], (140, 70, 52), 1.6)
c.done()
c = Cell(384, 344, 64, 72); random.seed(191)                            # mouth of a brick oven
for r in range(9):
    for k in range(-1, 5): x = k * 16 + 8 * (r % 2); c.rect(x, r * 8, x + 16, r * 8 + 8, mul((182, 104, 78), random.uniform(.84, 1.12)), (110, 66, 52), 1)
for k in range(9): a, b = math.pi * k / 9, math.pi * (k + 1) / 9; c.poly([(32 - q * math.cos(t), 34 - q * math.sin(t)) for q, t in ((19, a), (28, a), (28, b), (19, b))], mul((200, 120, 88), random.uniform(.9, 1.12)), INK, 1.2)
c.poly(arch(13, 51, 15, 58), (66, 26, 22), INK, 1.8); c.poly([(15, 57), (15, 44), (21, 32), (25, 40), (31, 21), (37, 38), (43, 28), (49, 45), (49, 57)], (236, 104, 30), None); c.poly([(19, 57), (22, 44), (27, 49), (32, 33), (38, 48), (43, 42), (46, 57)], (255, 178, 52), None); c.poly([(26, 57), (32, 44), (39, 57)], (255, 232, 130), None)
c.rect(8, 57, 56, 64, (176, 168, 156), INK, 1.5); c.done()
c = Cell(448, 344, 64, 48); random.seed(192)                            # bellows on a stand
for k in range(3): c.poly([(6, 18 + 6 * k), (40, 16 + 4 * k), (40, 21 + 4 * k), (6, 25 + 6 * k)], mul((150, 92, 58), 1 - .12 * k), INK, 1.4)
c.poly([(4, 16), (12, 9), (42, 14), (42, 18)], mul(WOOD, 1.1), INK, 1.5); c.poly([(40, 15), (62, 21), (62, 24), (40, 27)], IRON, INK, 1.4); beam(c, [(14, 30), (12, 48)], WOOD, 4); beam(c, [(36, 26), (38, 48)], WOOD, 4); beam(c, [(2, 6), (40, 4)], WOOD, 2.6); c.done()
c = Cell(0, 424, 128, 48)                                               # pickets
for y in (16, 34): c.rect(-2, y, 130, y + 5, mul(WOOD, .8), INK, 1.2)
for k in range(8): x = 16 * k + 4; c.poly([(x, 50), (x, 8), (x + 4.5, 1), (x + 9, 8), (x + 9, 50)], mul(WOOD, random.uniform(.92, 1.14)), INK, 1.4)
c.done()
c = Cell(0, 472, 96, 40); c.rect(-2, -2, 98, 42, mul(WOOD, 1.1), None); [c.line([(-2, y), (98, y)], mul(WOOD, .6), 1.2) for y in (10, 20, 30)]      # work table from above
c.poly([(30, -2), (74, -2), (76, 42), (28, 42)], (176, 58, 54), (110, 34, 36), 1.6); c.poly([(36, 14), (62, 11), (68, 13), (62, 16), (36, 18)], STEEL, INK, 1.1); c.rect(30, 13, 36, 19, GOLD, INK, 1); c.line([(40, 30), (60, 26)], INK, 3.6); c.line([(40, 30), (60, 26)], mul(WOOD, .8), 2); c.rect(57, 21, 65, 30, IRON, INK, 1.2)
for x, y in ((8, 8), (14, 22), (84, 10), (82, 26)): c.rect(x, y, x + 9, y + 6, STEEL, INK, 1.1)
c.done()
c = Cell(128, 424, 96, 88); c.rect(-2, -2, 98, 90, mul(CANVAS, .92), None)      # tent wall in folds
for k in range(12): x = 8 * k + random.uniform(-1, 2); c.poly([(x, -2), (x + 3, -2), (x + 4, 90), (x - 1, 90)], mul(CANVAS, .80 if k % 2 else .86), None); c.line([(x, -2), (x - 1, 90)], mul(CANVAS, .62), .9)
c.rect(-2, 82, 98, 90, mul(CANVAS, .68), None); c.done()
c = Cell(224, 424, 96, 44)                                              # helmets, gauntlets and mail on a shelf
c.rect(0, 34, 96, 40, WOOD, INK, 1.5)
for x in (14, 38): c.poly([(x - 9, 34)] + [(x - 9 * math.cos(a), 20 - 14 * math.sin(a)) for a in [q * math.pi / 8 for q in range(9)]] + [(x + 9, 34)], STEEL, INK, 1.6); c.rect(x - 7, 20, x + 7, 24, (44, 46, 54), INK, .8); c.rect(x - 1.2, 20, x + 1.2, 34, (44, 46, 54), None)
c.poly([(52, 34), (54, 22), (62, 20), (68, 26), (66, 34)], mul(STEEL, .9), INK, 1.4)
for k in range(3): c.rect(72, 16 + 6 * k, 93, 22 + 6 * k, mul(IRON, .9 + .1 * k), INK, 1.3)
c.done()
c = Cell(320, 424, 112, 72); c.rect(2, 6, 110, 11, WOOD, INK, 1.4); c.rect(2, 44, 110, 49, WOOD, INK, 1.4)      # blades on the wall
for k in range(6):
    x = 11 + 18 * k; l = 66 - 9 * (k % 3); w = 3.4 if k % 2 else 2.6; c.poly([(x - w, 16), (x + w, 16), (x + w, l - 6), (x, l), (x - w, l - 6)], mul(STEEL, 1.08), INK, 1.3); c.line([(x, 18), (x, l - 7)], mul(STEEL, .7), 1); c.rect(x - 7, 13, x + 7, 16.5, GOLD if k % 2 else IRON, INK, 1.1); c.rect(x - 1.8, 3, x + 1.8, 13, (120, 74, 48), INK, 1)
c.done()
c = Cell(224, 468, 96, 44)                                              # shields leaning
for x, col in ((22, (128, 134, 146)), (70, (156, 104, 66))):
    if x < 40: c.poly([(4, 6), (22, 2), (40, 6), (39, 26), (22, 43), (5, 26)], col, INK, 2); c.line([(22, 4), (22, 40)], STEEL, 2)
    else: c.disc(x, 23, 20, col, INK, 2); c.disc(x, 23, 17, None, IRON, 2.4)
    c.disc(x, 22, 5, STEEL, INK, 1.4)
c.done()
c = Cell(432, 424, 72, 64); c.rect(18, 4, 54, 58, WOOD, INK, 1.6); leaded(c, [(23, 10), (49, 10), (49, 52), (23, 52)], 8, (246, 196, 92)); c.rect(14, 1, 58, 8, mul(WOOD, .9), INK, 1.6); c.rect(14, 54, 58, 62, mul(WOOD, .9), INK, 1.6)      # lit window with shutters
for x in (1, 55): c.rect(x, 8, x + 16, 55, mul(WOOD, 1.12), INK, 1.5); c.line([(x + 8, 9), (x + 8, 54)], mul(WOOD, .5), 1.2); [c.rect(x + 1, y, x + 15, y + 4, mul(WOOD, .8), INK, .8) for y in (15, 44)]
c.done()

a = np.array(page).astype(float); rgb = a[..., :3]; known = a[..., 3] > 128
for _ in range(24):
    acc = np.zeros_like(rgb); n = np.zeros(known.shape)
    for ax, s in ((0, 1), (0, -1), (1, 1), (1, -1)): k = np.roll(known, s, ax); acc += np.roll(rgb, s, ax) * k[..., None]; n += k
    new = ~known & (n > 0); rgb[new] = acc[new] / n[new][:, None]; known |= new
sheet = Image.open(SHEET).convert('RGBA'); sheet.paste(Image.fromarray(a.astype('uint8')), (4 * S, 8 * S)); sheet.save(SHEET)
if len(sys.argv) > 1: o = Image.new('RGBA', (S, S), (120, 160, 90, 255)); o.alpha_composite(page); o.convert('RGB').resize((1280, 1280)).save(sys.argv[1])
