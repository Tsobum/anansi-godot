# Draws layer 30 of the shared sheet: "arena" cells (palisade, arches, seats, gallery, sand, drapes, plain flags, skulls).
# Run after make_hall_layers.py and before make_watercolour.py. Cell positions match kit/arena_parts.gd. Needs Pillow + numpy.
#   python3 tools/make_arena_layers.py [PREVIEW.png]
import os, math, random, sys
import numpy as np
from PIL import Image, ImageDraw
HERE = os.path.dirname(os.path.abspath(__file__)); SHEET = HERE + '/../../../assets/buildings/surfaces.png'
S, Q = 512, 4; INK = (58, 38, 30); random.seed(30)
def mul(c, f): return tuple(max(0, min(255, int(v * f))) for v in c[:3])
OAK = (134, 92, 58); OAK_D = (98, 66, 44); STONE = (212, 196, 164); GREY = (172, 164, 152); GOLD = (206, 158, 70); SAND = (222, 194, 140); BRICK = (188, 100, 72); ROPE = (188, 154, 104); BONE = (232, 220, 192); DARK = (64, 52, 48)
page = Image.new('RGBA', (S, S))
class Cell:
    def __init__(s, x, y, w, h): s.x, s.y, s.w, s.h = x, y, w, h; s.im = Image.new('RGBA', (w * Q, h * Q)); s.d = ImageDraw.Draw(s.im)
    def poly(s, p, c, o=INK, t=1.6):
        p = [(a * Q, b * Q) for a, b in p]; s.d.polygon(p, fill=c)
        if o: s.d.line(p + [p[0], p[1]], fill=o, width=int(t * Q), joint='curve')
    def rect(s, x0, y0, x1, y1, c, o=INK, t=1.6): s.poly([(x0, y0), (x1, y0), (x1, y1), (x0, y1)], c, o, t)
    def line(s, p, c, t): s.d.line([(a * Q, b * Q) for a, b in p], fill=c, width=max(1, int(t * Q)), joint='curve')
    def disc(s, x, y, r, c, o=INK, t=1.4): s.d.ellipse([(x - r) * Q, (y - r) * Q, (x + r) * Q, (y + r) * Q], fill=c, outline=o, width=int(t * Q))
    def bar(s, a, b, w, c=OAK):
        d = math.hypot(b[0] - a[0], b[1] - a[1]); n = (-(b[1] - a[1]) / d * w / 2, (b[0] - a[0]) / d * w / 2)
        s.poly([(a[0] + n[0], a[1] + n[1]), (b[0] + n[0], b[1] + n[1]), (b[0] - n[0], b[1] - n[1]), (a[0] - n[0], a[1] - n[1])], c)
    def done(s): page.paste(s.im.resize((s.w, s.h), Image.LANCZOS), (s.x, s.y))
def arch(cx, r, y0, base, k=1.0): return [(cx - r, base)] + [(cx - r * math.cos(math.pi * i / 16), y0 - r * k * math.sin(math.pi * i / 16)) for i in range(17)] + [(cx + r, base)]
def blocks(c, x0, y0, x1, y1, h, w, col, lo=.93, hi=1.06, ink=.74):
    r = 0; y = y0
    while y < y1:
        x = x0 - (w / 2 if r % 2 else 0)
        while x < x1: c.rect(max(x, x0), y, min(x + w, x1), min(y + h, y1), mul(col, random.uniform(lo, hi)), mul(col, ink), .9); x += w
        y += h; r += 1

c = Cell(0, 0, 256, 96)                                            # palisade: sharpened stakes, two lashed rails
for i in range(21):
    x = i * 12.2 + 6; top = random.choice([8, 14, 18, 12, 22]); col = mul(OAK, random.uniform(.82, 1.14)); cut = random.random() < .2
    c.poly([(x - 5.6, 97), (x - 5.6, top + 13), (x, top) if not cut else (x - 5.6, top + 9), (x, top) if not cut else (x + 5.6, top + 9), (x + 5.6, top + 13), (x + 5.6, 97)], col, INK, 1.5)
    if not cut: c.poly([(x - 5.6, top + 13), (x, top), (x + 5.6, top + 13), (x, top + 16)], (214, 176, 122), INK, 1)
    c.line([(x + 1.5, top + 20), (x + 1, 92)], mul(col, .76), 1)
for y in (38, 74): c.rect(-3, y, 259, y + 7, mul(OAK, 1.08)); [c.line([(x - 4, y - 2), (x + 4, y + 9)], ROPE, 1.8) or c.line([(x + 4, y - 2), (x - 4, y + 9)], ROPE, 1.8) for x in range(18, 256, 37)]
c.done()
def bay(x, statue=None, grille=False):                             # one arch of the outside, 96 wide, between half columns
    c = Cell(x, 96, 96, 128); c.rect(-3, -3, 99, 131, STONE, None); blocks(c, 0, 12, 96, 122, 11, 26, STONE)
    c.poly(arch(48, 33, 56, 122), mul(STONE, 1.08), INK, 1.5)
    for i in range(1, 8): a = math.pi * i / 8; c.line([(48 - 26 * math.cos(a), 56 - 26 * math.sin(a)), (48 - 33 * math.cos(a), 56 - 33 * math.sin(a))], mul(STONE, .6), 1)
    c.poly(arch(48, 26, 56, 122), DARK, INK, 1.5); c.poly([(22, 122), (22, 56), (30, 40), (32, 122)], mul(DARK, 1.35), None)
    if statue:
        P_ = mul(GREY, 1.08); c.rect(38, 108, 58, 122, mul(STONE, .95)); c.poly([(40, 108), (43, 78), (53, 78), (57, 108)], P_, INK, 1); c.disc(48, 71, 5, P_, INK, 1); c.line([(53, 82), (60, 92)], P_, 3)
    if grille:
        for q in range(26, 74, 8): c.line([(q, 34), (q, 122)], (108, 104, 104), 2.6)
        for q in (60, 84, 106): c.line([(22, q), (74, q)], (108, 104, 104), 2.6)
    for q in (0, 96): c.rect(q - 8, 10, q + 8, 124, mul(STONE, 1.1)); c.line([(q - 2, 18), (q - 2, 116)], mul(STONE, .82), 1.3); c.line([(q + 3, 18), (q + 3, 116)], mul(STONE, .82), 1.3); c.rect(q - 11, 8, q + 11, 17, mul(STONE, 1.16)); c.rect(q - 11, 114, q + 11, 124, mul(STONE, 1.12))
    c.rect(-3, -3, 99, 8, mul(STONE, 1.14)); c.rect(-3, 122, 99, 131, mul(STONE, .96)); c.done()
bay(0); bay(96, statue=True)
c = Cell(192, 96, 192, 96)                                         # top storey: two bays of plain wall, small windows, corbels
c.rect(-3, -3, 195, 99, STONE, None); blocks(c, 0, 6, 192, 92, 12, 32, STONE)
for x in (48, 144):
    c.rect(x - 9, 46, x + 9, 72, mul(STONE, 1.12)); c.rect(x - 5.5, 50, x + 5.5, 69, DARK)
    for i in range(4): c.rect(x - 30 + i * 17, 22, x - 22 + i * 17, 30, mul(STONE, 1.16), INK, 1.1)
for x in (0, 96, 192): c.rect(x - 7, 4, x + 7, 94, mul(STONE, 1.08)); c.rect(x - 9, 84, x + 9, 94, mul(STONE, 1.13))
c.rect(-3, -3, 195, 7, mul(STONE, 1.16)); c.rect(-3, 91, 195, 99, mul(STONE, 1.05)); c.done()
def seats(x, col, wood):                                           # rows of seats seen from the arena, with stairs at the left
    c = Cell(x, 0, 128, 96)
    for r in range(6):
        y = r * 16; c.rect(-3, y, 131, y + 8.5, mul(col, 1.12 - .02 * r), INK, 1); c.rect(-3, y + 8.5, 131, y + 16, mul(col, .70), None)
        for q in range(30, 130, 24 if wood else 32): c.line([(q + (r % 2) * 9, y), (q + (r % 2) * 9, y + 8.5)], mul(col, .8), .9)
    c.rect(-3, -3, 20, 99, mul(col, .92))
    for r in range(12): c.rect(0, r * 8, 19, r * 8 + 4.6, mul(col, 1.16), mul(INK, 1.2), .8)
    c.done()
seats(256, (206, 192, 162), False); seats(384, (164, 116, 74), True)
c = Cell(384, 96, 128, 96); c.rect(-3, -3, 131, 99, (214, 184, 148), None)                                                # worn brick over a stone foot
for r in range(9):
    for i in range(-1, 8):
        if random.random() < .72: x = i * 19 + 9.5 * (r % 2); c.rect(x + .6, r * 7.6 + .6, x + 18.4, r * 7.6 + 7, mul(BRICK, random.uniform(.82, 1.16)), mul(BRICK, .62), .8)
blocks(c, 0, 69, 128, 97, 14, 26, GREY, ink=.6); c.done()
c = Cell(0, 224, 128, 96)                                          # wooden gallery: two bays, planks below, open above
c.rect(-3, 52, 131, 90, OAK)
for i in range(15): c.rect(i * 9, 54, i * 9 + 9, 88, mul(OAK, random.uniform(.9, 1.12)), OAK_D, 1)
c.rect(-3, 48, 131, 56, mul(OAK, 1.16)); c.rect(-3, 86, 131, 97, mul(OAK, 1.02)); c.rect(-3, 2, 131, 13, mul(OAK, 1.2))
for x in (0, 64, 128): c.rect(x - 5, 6, x + 5, 92, mul(OAK, 1.08)); c.bar((x, 32), (x + 17, 11), 5); c.bar((x, 32), (x - 17, 11), 5)
c.done()
def flag(x, y, col):                                               # plain swallow-tailed flag
    c = Cell(x, y, 96, 48); up = [(2, 6), (24, 3), (48, 9), (70, 5), (94, 10)]; c.poly(up + [(78, 21), (92, 36), (68, 34), (46, 40), (24, 34), (2, 40)], col, INK, 2)
    c.line([(6, 12), (24, 9), (48, 15), (68, 11)], mul(col, 1.24), 2); c.line([(6, 33), (24, 28), (46, 34), (66, 28)], mul(col, .76), 2); c.done()
flag(128, 224, (196, 60, 54)); flag(128, 272, (228, 178, 70)); flag(224, 224, (84, 126, 160))
c = Cell(224, 272, 64, 48)                                         # plain red drape with a gold hem
c.poly([(3, 0), (61, 0), (61, 35), (32, 46), (3, 35)], GOLD, INK, 1.6); c.poly([(7, 0), (57, 0), (57, 32), (32, 41), (7, 32)], (180, 52, 48), None)
for x in (18, 32, 46): c.line([(x, 2), (x, 34)], (146, 40, 40), 1.6)
c.done()
c = Cell(320, 192, 96, 96)                                         # skull with horns on a lashed post
c.rect(42, 60, 54, 97, OAK)
for y in (66, 71, 76): c.line([(41, y), (55, y)], ROPE, 3)
for s in (-1, 1): c.poly([(48 + s * 14, 30), (48 + s * 32, 26), (48 + s * 40, 6), (48 + s * 44, 24), (48 + s * 34, 38), (48 + s * 15, 40)], (178, 150, 112), INK, 1.8)
c.poly([(32, 24), (48, 18), (64, 24), (62, 46), (55, 56), (54, 72), (42, 72), (41, 56), (34, 46)], BONE, INK, 2); c.disc(41, 40, 4.6, INK, None); c.disc(55, 40, 4.6, INK, None); c.line([(46, 58), (45, 66)], INK, 1.6); c.line([(50, 58), (51, 66)], INK, 1.6); c.done()
c = Cell(416, 192, 96, 96); c.rect(-3, -3, 99, 99, (222, 190, 138), None)                                                # sun sail
for i in range(1, 6): c.line([(i * 16, 0), (i * 16 + 2, 96)], (198, 162, 112), 1.6)
for x in (0, 96): c.rect(x - 4, -3, x + 4, 99, OAK_D)
c.rect(-3, 88, 99, 99, (204, 168, 116)); c.done()
c = Cell(0, 320, 128, 64); c.rect(-3, -3, 131, 67, mul(STONE, .98), None); blocks(c, 0, 10, 128, 56, 12, 30, STONE)         # low wall with a cornice
c.rect(-3, -3, 131, 9, mul(STONE, 1.15)); c.rect(-3, 56, 131, 67, mul(STONE, .92)); c.done()
c = Cell(128, 320, 128, 64); c.rect(-3, -3, 131, 67, STONE, None); blocks(c, 0, 8, 128, 60, 12, 30, STONE)                  # the same with openings to the seats
c.rect(-3, -3, 131, 8, mul(STONE, 1.14))
for x, r in ((22, 7), (64, 11), (106, 7)): c.poly(arch(x, r + 3.5, 30, 62), mul(STONE, 1.12), INK, 1.2); c.poly(arch(x, r, 30, 62), DARK, INK, 1.2)
c.done()
c = Cell(0, 384, 128, 64); c.rect(-3, -3, 131, 67, mul(STONE, .62), None); blocks(c, 0, 8, 128, 64, 12, 30, mul(STONE, .66)) # columns before the shaded top wall
for x in (32, 96): c.poly(arch(x, 7, 26, 42), (250, 246, 232), INK, 1.2)
for x in (0, 64, 128): c.rect(x - 5, 9, x + 5, 60, mul(STONE, 1.12)); c.rect(x - 8, 8, x + 8, 14, mul(STONE, 1.18)); c.rect(x - 8, 56, x + 8, 64, mul(STONE, 1.14))
c.rect(-3, -3, 131, 9, mul(STONE, 1.16)); c.done()
c = Cell(0, 448, 128, 48)                                          # two ropes between posts
for y in (12, 28): p = [(x, y + 7 * (1 - ((x - 64) / 64) ** 2)) for x in range(0, 129, 4)]; c.line(p, INK, 5); c.line(p, ROPE, 3)
c.done()
c = Cell(256, 320, 192, 192); c.rect(-3, -3, 195, 195, SAND, None)  # sand from above: grass at the rim, a trodden middle
for _ in range(26):
    a = random.uniform(0, 6.28); x, y = 96 + 92 * math.cos(a), 96 + 92 * math.sin(a); r = random.uniform(8, 19); c.poly([(x + r * random.uniform(.7, 1.1) * math.cos(k * .7), y + r * random.uniform(.7, 1.1) * math.sin(k * .7)) for k in range(9)], (150, 160, 84), None)
c.poly([(96 + 38 * random.uniform(.85, 1.1) * math.cos(k * .42), 96 + 32 * random.uniform(.85, 1.1) * math.sin(k * .42)) for k in range(15)], (202, 170, 118), (170, 138, 92), 1.2)
for _ in range(70): x, y, a, l = random.uniform(20, 172), random.uniform(20, 172), random.uniform(-.5, .5), random.uniform(5, 16); c.line([(x, y), (x + l * math.cos(a), y + l * math.sin(a))], mul(SAND, random.choice([.84, .9, 1.07])), random.uniform(1, 2.4))
for _ in range(9): x, y = random.uniform(40, 152), random.uniform(40, 152); c.disc(x, y, random.uniform(2, 4.4), GREY, mul(GREY, .6), 1)
c.done()

a = np.array(page).astype(float); rgb = a[..., :3]; known = a[..., 3] > 128
for _ in range(24):
    acc = np.zeros_like(rgb); n = np.zeros(known.shape)
    for ax, s in ((0, 1), (0, -1), (1, 1), (1, -1)): k = np.roll(known, s, ax); acc += np.roll(rgb, s, ax) * k[..., None]; n += k
    new = ~known & (n > 0); rgb[new] = acc[new] / n[new][:, None]; known |= new
old = Image.open(SHEET).convert('RGBA'); sheet = Image.new('RGBA', (5 * S, max(7 * S, old.height)), (255, 255, 255, 255)); sheet.paste(old, (0, 0)); sheet.paste(Image.fromarray(a.astype('uint8')), (0, 6 * S)); sheet.save(SHEET)
if len(sys.argv) > 1: o = Image.new('RGBA', (S, S), (120, 160, 90, 255)); o.alpha_composite(page); o.convert('RGB').resize((1280, 1280)).save(sys.argv[1])
