# Draws layer 40 of the shared sheet: "mill" cells (sails, water wheel, old plaster on field stones, mossy tiles, boards, windows, bulrushes), and adds
# the ninth row of layers. Run after make_barracks_layers.py and before make_watercolour.py. Cell positions match kit/mill_parts.gd. Needs Pillow + numpy.
#   python3 tools/make_mill_layers.py [PREVIEW.png]
import os, math, random, sys
import numpy as np
from PIL import Image, ImageDraw
HERE = os.path.dirname(os.path.abspath(__file__)); SHEET = HERE + '/../../../assets/buildings/surfaces.png'
S, Q = 512, 4; INK = (58, 38, 30); random.seed(131)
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

CLOTH = (240, 226, 192); WOOD = (138, 92, 60); AMB = (250, 200, 96)
def window(c, x0, y0, x1, y1, cols=2, rows=2, lit=True):            # plain panes
    c.rect(x0, y0, x1, y1, AMB if lit else DARK, INK, 1.4); [c.line([(x0 + (x1 - x0) * k / cols, y0), (x0 + (x1 - x0) * k / cols, y1)], WOOD, 2.4) for k in range(1, cols)]; [c.line([(x0, y0 + (y1 - y0) * k / rows), (x1, y0 + (y1 - y0) * k / rows)], WOOD, 2.4) for k in range(1, rows)]
def cloth(c, x0, x1, ys):                                            # tied to the rungs, so its edges hang in between
    for a, b in zip(ys, ys[1:]):
        m = (a + b) / 2; c.poly([(x0, a), (x1, a), (x1 - 3, m), (x1, b), (x0, b), (x0 + 2, m)], mul(CLOTH, random.uniform(.96, 1.03)), INK, 1.2)
        c.line([(x0 + 4, a + 3), (x0 + 9, m)], mul(CLOTH, .84), 1.4); c.line([(x1 - 5, b - 3), (x1 - 10, m + 3)], mul(CLOTH, .84), 1.4)
c = Cell(0, 0, 64, 256)                                             # long sail: tip at the top, lattice on both sides of the spar, cloth on one
for x in (4, 18, 46, 60): c.line([(x, 6), (x, 226)], INK, 3.8); c.line([(x, 6), (x, 226)], WOOD, 2)
for y in range(8, 228, 18): c.line([(1, y), (63, y)], INK, 4); c.line([(1, y), (63, y)], mul(WOOD, 1.08), 2.2)
cloth(c, 35, 62, [62, 98, 134, 170, 206, 226]); beam(c, [(32, 0), (32, 256)], WOOD, 6); c.done()
c = Cell(64, 0, 48, 192)                                            # short sail: cloth all along
beam(c, [(8, 0), (8, 192)], WOOD, 6); cloth(c, 10, 42, [8, 46, 84, 122, 160]); [beam(c, [(2, y), (46, y)], mul(WOOD, 1.06), 3.4) for y in (8, 46, 84, 122, 160)]; c.done()
FIELD = [(188, 178, 160), (170, 164, 154), (200, 186, 158), (160, 156, 150), (192, 170, 142), (178, 176, 170)]
def stones(c, W, H, seed, keep=lambda x, y: True):                   # rounded field stones; sideways it repeats
    random.seed(seed)
    for r in range(H // 12 + 1):
        xs = [0]
        while xs[-1] < W - 14: xs.append(xs[-1] + random.uniform(15, 26))
        xs = [x * W / xs[-1] + 7 * (r % 2) for x in xs]
        for a, b in zip(xs, xs[1:]):
            f = mul(random.choice(FIELD), random.uniform(.92, 1.08))
            if keep((a + b) / 2 % W, r * 12 + 6): [(c.d.rounded_rectangle([(a + dx + .6) * Q, (r * 12 + .6) * Q, (b + dx - .6) * Q, (r * 12 + 11.4) * Q], 4 * Q, fill=f, outline=mul(f, .5), width=5), c.line([(a + dx + 4, r * 12 + 3.2), (b + dx - 5, r * 12 + 3)], mul(f, 1.12), 1.4)) for dx in (0, -W)]
PLASTER = (238, 228, 204); MORT = (150, 140, 126)
edge = lambda x: 66 + 16 * math.sin(x / 192 * 2 * math.pi * 2 + 1) + 9 * math.sin(x / 192 * 2 * math.pi * 5)
c = Cell(112, 0, 192, 128); c.rect(-3, -3, 195, 131, MORT, None); stones(c, 192, 132, 5)      # old plaster over field stones
c.poly([(x, edge(x)) for x in range(-4, 200, 4)] + [(200, -4), (-4, -4)], PLASTER, None); c.line([(x, edge(x)) for x in range(-4, 200, 4)], (140, 116, 92), 2)
for _ in range(34): x, y = random.uniform(4, 188), random.uniform(0, 44); c.disc(x, y, random.uniform(3, 10), mul(PLASTER, random.uniform(.94, 1.03)), None)
for x, y in ((40, 26), (128, 20), (166, 40)): c.poly([(x, y), (x + 13, y - 4), (x + 22, y + 3), (x + 17, y + 13), (x + 3, y + 11)], MORT, (140, 116, 92), 1.6); c.d.rounded_rectangle([(x + 3) * Q, (y + 1) * Q, (x + 12) * Q, (y + 8) * Q], 2 * Q, fill=FIELD[2], outline=mul(FIELD[2], .5), width=4)
for x in (18, 92, 150): c.line([(x, 0), (x + 4, 12), (x - 1, 22), (x + 5, 34)], (170, 146, 120), 1.1)
c.done(); c = Cell(304, 0, 192, 128); c.rect(-3, -3, 195, 131, MORT, None); stones(c, 192, 132, 6); c.done()
def tiles(x, y, W, H, rows, cols, base, moss, seed):                 # rows of small tiles with moss
    c = Cell(x, y, W, H); random.seed(seed); c.rect(-3, -3, W + 3, H + 3, mul(base[0], .5), None); h = H / rows; w = W / cols
    for r in range(rows):
        s = [(random.choice(base), random.uniform(.88, 1.1), random.uniform(-1, .6)) for _ in range(cols)]
        for i in range(-1, cols + 1): f = mul(s[i % cols][0], s[i % cols][1]); u = i * w + w / 2 * (r % 2); c.rect(u + .4, r * h, u + w - .4, r * h + h + s[i % cols][2], f, mul(f, .5), 1.2)
    for u, v, k in moss:
        for _ in range(int(60 * k)): g = mul(random.choice([(124, 146, 66), (140, 158, 78), (106, 130, 58)]), random.uniform(.88, 1.12)); c.disc(u + random.gauss(0, 11 * k), v + random.gauss(0, 7 * k), random.uniform(1.6, 4), g, None)
    c.done()
tiles(112, 128, 192, 128, 11, 14, [(164, 116, 82), (150, 104, 74), (176, 128, 90), (142, 108, 84)], ((46, 26, 1.1), (128, 58, 1.2), (60, 104, 1.1), (164, 104, .7)), 11)
tiles(416, 128, 96, 128, 11, 9, [(116, 92, 76), (104, 84, 72), (128, 100, 80), (98, 82, 74)], (), 12)
def boards(c, W, H, n, col):
    for k in range(n): f = mul(col, random.uniform(.9, 1.1)); u = k * W / n; c.rect(u, -4, u + W / n, H + 4, f, mul(f, .56), 1.3); [c.line([(u + q, random.uniform(0, H * .5)), (u + q + .6, random.uniform(H * .5, H))], mul(f, .8), .9) for q in (W / n * .35, W / n * .7)]
PLANK = (166, 118, 78)
c = Cell(304, 128, 112, 128); boards(c, 112, 128, 11, PLANK); c.done()
c = Cell(0, 256, 160, 160)                                          # big wheel
c.disc(80, 80, 78, WOOD, INK, 2); c.disc(80, 80, 72, None, mul(WOOD, 1.2), 1.5); c.d.ellipse([15 * Q, 15 * Q, 145 * Q, 145 * Q], fill=(0, 0, 0, 0), outline=INK, width=8)
for k in range(12): a = math.pi * k / 6; beam(c, [(80, 80), (80 + 67 * math.cos(a), 80 + 67 * math.sin(a))], mul(WOOD, 1.08), 6)
for k in range(8): a = math.pi * (k + .5) / 4; e = lambda r, t: (80 + r * math.cos(a + t), 80 + r * math.sin(a + t)); c.poly([e(77, -.06), e(77, .06), e(66, .07), e(66, -.07)], IRON, INK, 1.4)
c.disc(80, 80, 16, mul(WOOD, .86), INK, 2); c.disc(80, 80, 11, mul(WOOD, 1.1), INK, 1.2); [c.disc(80 + 13 * math.cos(k), 80 + 13 * math.sin(k), 1.2, IRON, None) for k in range(6)]; c.disc(80, 80, 5, IRON, INK, 1.4); c.done()
c = Cell(0, 416, 128, 32); c.rect(-3, -3, 131, 35, (92, 62, 44), None); [(c.rect(k * 32 + 4, 0, k * 32 + 24, 32, mul(WOOD, .9), INK, 1.4), c.rect(k * 32 + 18, 0, k * 32 + 25, 32, mul(WOOD, 1.22), INK, 1.3)) for k in range(4)]; [c.rect(-3, y, 131, y + 5, mul(WOOD, 1.05), INK, 1.3) for y in (-1, 28)]; c.done()     # its buckets
c = Cell(160, 256, 96, 96); c.poly([(8, 54), (8, 30), (22, 12), (74, 12), (88, 30), (88, 54)], (0, 0, 0, 0), None); [c.line([(x, 14), (48, 14), (96 - x, 14)], WOOD, 9) for x in (2,)]     # open top of the mill: arch between two posts over a boarded rail
for s in (-1, 1): c.line([(48 + s * (38 - 26 * math.sin(t / 8 * math.pi / 2)) , 40 - 24 * (1 - math.cos(t / 8 * math.pi / 2))) for t in range(9)], INK, 8); c.line([(48 + s * (38 - 26 * math.sin(t / 8 * math.pi / 2)), 40 - 24 * (1 - math.cos(t / 8 * math.pi / 2))) for t in range(9)], WOOD, 5)
random.seed(14)
for k in range(9): f = mul(PLANK, random.uniform(.86, 1.06)); c.rect(k * 10.7, 60, k * 10.7 + 10.7, 99, f, mul(f, .5), 1.2)
[beam(c, [(u, -4), (u, 100)], WOOD, 8) for u in (4, 92)]; [beam(c, [(-4, y), (100, y)], mul(WOOD, 1.06), 7) for y in (4, 59, 92)]; c.done()
BRICK = (206, 124, 94); c = Cell(256, 256, 56, 80)                   # arched window in red brick, lamplight inside
for k in range(9): a, b = math.pi * k / 9, math.pi * (k + 1) / 9; c.poly([(28 - q * math.cos(t), 28 - q * math.sin(t)) for q, t in ((13, a), (24, a), (24, b), (13, b))], mul(BRICK, random.uniform(.88, 1.12)), INK, 1.2)
[c.rect(x, 28 + k * 8, x + 11, 36 + k * 8, mul(BRICK, random.uniform(.88, 1.12)), INK, 1.2) for x in (4, 41) for k in range(5)]
c.poly(arch(15, 41, 15, 67), WOOD, INK, 1.4); c.poly(arch(19, 37, 20, 66), AMB, INK, 1.2); c.line([(28, 20), (28, 66)], WOOD, 2); c.line([(19, 44), (37, 44)], WOOD, 2); c.rect(1, 67, 55, 77, (206, 200, 186), INK, 1.4); c.done()
c = Cell(312, 256, 88, 72); [(c.rect(x, 12, x + 19, 62, mul(PLANK, .95), INK, 1.5), [c.line([(x + q, 13), (x + q, 61)], mul(PLANK, .62), 1.1) for q in (6, 12)], c.rect(x, 20, x + 19, 25, WOOD, INK, 1), c.rect(x, 48, x + 19, 53, WOOD, INK, 1)) for x in (2, 67)]     # window with shutters
c.rect(21, 8, 67, 64, WOOD, INK, 1.6); window(c, 27, 14, 61, 58); beam(c, [(18, 6), (70, 6)], WOOD, 6); beam(c, [(18, 66), (70, 66)], WOOD, 6); c.done()
c = Cell(400, 256, 48, 64); c.rect(6, 6, 42, 58, WOOD, INK, 1.6); window(c, 12, 12, 36, 52, 2, 2, False); beam(c, [(2, 6), (46, 6)], WOOD, 6); beam(c, [(2, 58), (46, 58)], WOOD, 6); c.done()     # dark window
c = Cell(448, 256, 64, 80)                                          # bulrushes
for x, y, b in ((10, 26, -4), (20, 6, -2), (32, 14, 0), (44, 2, 3), (54, 24, 5), (26, 34, -7), (40, 36, 8), (4, 46, -4), (60, 44, 4)): f = mul((116, 146, 72), random.uniform(.84, 1.14)); c.poly([(32 + (x - 32) * .4 - 2.4, 81), (x + b, y), (32 + (x - 32) * .4 + 2.4, 81)], f, mul(f, .5), .9)
for x, y in ((18, 12), (34, 4), (48, 16)): c.line([(32 + (x - 32) * .5, 80), (x, y)], (96, 110, 58), 1.8); c.line([(x, y + 4), (x - (x - 32) * .1, y + 22)], INK, 7); c.line([(x, y + 4), (x - (x - 32) * .1, y + 22)], (140, 88, 52), 4.6)
c.done()
def plast(c, W, H): c.rect(-3, -3, W + 3, H + 3, CREAM, None); [c.disc(random.uniform(0, W), random.uniform(0, H), random.uniform(3, 9), mul(CREAM, random.uniform(.96, 1.03)), None) for _ in range(16)]
for x, kind in ((160, 0), (224, 1)):                                 # storey of the round tower: braces, leaded window
    c = Cell(x, 352, 64, 96); plast(c, 64, 96)
    if kind: diamonds(c, 20, 24, 44, 64); [beam(c, [(a, b), (d, e)], OAK, 6) for a, b, d, e in ((4, 74, 60, 74), (4, 16, 60, 16))]
    else: beam(c, [(4, 8), (60, 88)], OAK, 7); beam(c, [(60, 8), (4, 88)], OAK, 7)
    [beam(c, [(u, -4), (u, 100)], OAK, 7) for u in (2, 62)]; [beam(c, [(-4, y), (68, y)], mul(OAK, .95), 9) for y in (4, 92)]; c.done()
c = Cell(288, 352, 192, 112); boards(c, 192, 112, 19, PLANK); beam(c, [(-4, 107), (196, 107)], WOOD, 9); beam(c, [(48, 104), (70, 58)], WOOD, 7); beam(c, [(144, 104), (122, 58)], WOOD, 7); c.rect(80, 44, 112, 90, WOOD, INK, 1.6); window(c, 86, 50, 106, 84, 1, 2, False); beam(c, [(74, 43), (118, 43)], WOOD, 6); beam(c, [(74, 91), (118, 91)], WOOD, 6); beam(c, [(0, 110), (96, -2)], mul(WOOD, .9), 10); beam(c, [(192, 110), (96, -2)], mul(WOOD, .9), 10); c.done()     # boarded gable
c = Cell(160, 448, 64, 64); boards(c, 64, 64, 6, PLANK); diamonds(c, 14, 12, 50, 50, 7); beam(c, [(30, 12), (30, 50)], WOOD, 3); beam(c, [(8, 8), (56, 8)], WOOD, 6); beam(c, [(6, 55), (58, 55)], WOOD, 7); [beam(c, [(u, -4), (u, 68)], WOOD, 6) for u in (2, 62)]; c.done()     # front of a dormer
c = Cell(224, 464, 64, 48); boards(c, 64, 48, 6, mul(PLANK, .92)); [c.line([(3, y), (28, y)], IRON, 4) or c.line([(61, y), (36, y)], IRON, 4) for y in (12, 36)]; c.line([(32, 0), (32, 48)], INK, 3); c.rect(1, 1, 63, 47, None, INK, 2); c.done()     # cellar hatch
c = Cell(0, 448, 160, 64); random.seed(15); c.rect(-3, 34, 163, 67, (190, 142, 62), None)      # ripe wheat
for k in range(64):
    x = k * 2.55 + random.uniform(-1, 1); y = random.uniform(4, 22); b = random.uniform(-5, 5); f = mul((226, 178, 88), random.uniform(.84, 1.12)); c.line([(x, 66), (x + b * .4, y + 12)], mul(f, .72), 1.8)
    for q in range(5): [c.poly([(x + b * .5 + s * .3, y + q * 3.4 + 4), (x + b * .5 + s * 3.4, y + q * 3.4 - 1), (x + b * .5 + s * 1.2, y + q * 3.4 + 5)], f, mul(f, .6), .8) for s in (-1, 1)]
c.done()

a = np.array(page).astype(float); rgb = a[..., :3]; known = a[..., 3] > 128
for _ in range(24):
    acc = np.zeros_like(rgb); n = np.zeros(known.shape)
    for ax, s in ((0, 1), (0, -1), (1, 1), (1, -1)): k = np.roll(known, s, ax); acc += np.roll(rgb, s, ax) * k[..., None]; n += k
    new = ~known & (n > 0); rgb[new] = acc[new] / n[new][:, None]; known |= new
sheet = Image.open(SHEET).convert('RGBA')
if sheet.height < 9 * S: big = Image.new('RGBA', (sheet.width, 9 * S), (255, 255, 255, 255)); big.paste(sheet, (0, 0)); sheet = big     # a ninth row of layers: also slices/vertical=9 in the .import files
sheet.paste(Image.fromarray(a.astype('uint8')), (0, 8 * S)); sheet.save(SHEET)
if len(sys.argv) > 1: o = Image.new('RGBA', (S, S), (120, 160, 90, 255)); o.alpha_composite(page); o.convert('RGB').resize((1280, 1280)).save(sys.argv[1])
