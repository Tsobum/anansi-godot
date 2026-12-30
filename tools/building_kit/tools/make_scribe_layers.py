# Draws layer 42 of the shared sheet: "scribe" cells (squared stone, a boarded fighting gallery, coloured glass under round arches, a loggia, a cornice,
# a big open arch, a bay window). Run after make_school_layers.py and before make_watercolour.py. Cell positions match kit/scribe_parts.gd.
#   python3 tools/make_scribe_layers.py [PREVIEW.png]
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

MARBLE = (222, 217, 211)
def wall(c, w, h, col=MARBLE, step=16, seed=1):                      # large smooth blocks, hardly drawn
    random.seed(seed); c.rect(-2, -2, w + 2, h + 2, col, None)
    for r in range(h // step + 1):
        c.line([(0, r * step), (w, r * step)], mul(col, .87), .8)
        for k in range(3): x = (k + .5 * (r % 2)) * w / 2.0; c.line([(x, r * step), (x, r * step + step)], mul(col, .88), .8)

BLOCK = (206, 203, 192); PALE = (222, 219, 208); random.seed(142)
GEMS = [(226, 62, 48), (250, 178, 40), (44, 132, 206), (84, 172, 84), (244, 118, 40), (134, 84, 188), (252, 212, 84)]
def cut(c, pts):                                                     # makes a hole
    m = Image.new('L', c.im.size); ImageDraw.Draw(m).polygon([(a * Q, b * Q) for a, b in pts], fill=255); c.im.paste((0, 0, 0, 0), (0, 0), m)
def glass(c, pts, x0, y0, x1, y1, step=12, cols=GEMS):                # coloured diamonds inside an outline
    k = Image.new('RGBA', c.im.size); d = ImageDraw.Draw(k); m = Image.new('L', c.im.size); ImageDraw.Draw(m).polygon([(a * Q, b * Q) for a, b in pts], fill=255); h = step * 1.35
    for r in range(-1, int((y1 - y0) / h * 2) + 3):
        for q in range(-1, int((x1 - x0) / step) + 2):
            x = x0 + (q + .5 * (r % 2)) * step; y = y0 + r * h / 2; p = [(x * Q, (y - h / 2) * Q), ((x + step / 2) * Q, y * Q), (x * Q, (y + h / 2) * Q), ((x - step / 2) * Q, y * Q)]
            d.polygon(p, fill=mul(random.choice(cols), random.uniform(.94, 1.1)) + (255,)); d.line(p + [p[0]], fill=(74, 58, 62, 255), width=int(1.0 * Q))
    c.im.paste(k, (0, 0), m); c.poly(pts, None, INK, 1.8)
def sill(c, x0, x1, y): c.rect(x0, y, x1, y + 6, PALE, INK, 1.4); [c.poly([(x - 3, y + 6), (x + 3, y + 6), (x + 2, y + 11), (x - 2, y + 11)], mul(BLOCK, .9), INK, 1.1) for x in (x0 + 9, x1 - 9)]

c = Cell(0, 0, 192, 128); c.rect(-2, -2, 194, 130, mul(BLOCK, .88), None)      # squared stone in courses; repeats both ways
for r in range(10):
    y = r * 12.8; x = -random.uniform(0, 16); first = x; row = []
    while x < first + 192 - 9: w = random.uniform(17, 29); w = first + 192 - x if first + 192 - x - w < 12 else w; row.append((x, w, mul((206, 202, 188) if random.random() < .7 else (190, 192, 190), random.uniform(.80, 1.02)))); x += w
    for q, w, f in row:
        for o in (0, 192): c.rect(q + o, y, q + o + w, y + 12.8, f, None)
        if random.random() < .86:
            for o in (0, 192): c.line([(q + o + 1, y + 12.6), (q + o + w * random.uniform(.55, 1), y + 12.6)], mul(BLOCK, .50), 1.3); c.line([(q + o, y + 1), (q + o, y + 12)], mul(BLOCK, .54), 1.2)
c.done()
c = Cell(192, 0, 160, 64); c.rect(-2, -2, 162, 66, OAK, None)        # boarded gallery with square holes
for k in range(20): c.rect(k * 8, -2, k * 8 + 8, 66, mul(OAK, random.uniform(.92, 1.16)), mul(OAK, .58), .9)
for k in range(4): x = 20 + 40 * k; c.rect(x - 8, 18, x + 8, 38, mul(OAK, .7), INK, 1.2); c.rect(x - 5.5, 20.5, x + 5.5, 35.5, (46, 38, 40), INK, 1); c.line([(x + 20, 0), (x + 20, 64)], INK, 5.4); c.line([(x + 20, 0), (x + 20, 64)], mul(OAK, .92), 3.2)
c.rect(-2, -2, 162, 5, mul(OAK, .8), INK, 1.4); c.rect(-2, 54, 162, 66, mul(OAK, .95), INK, 1.6); c.done()
c = Cell(192, 64, 160, 32); c.rect(-2, -2, 162, 34, mul(BLOCK, .62), None)     # wooden brackets in the gallery's shadow
for k in range(8): x = 10 + 20 * k; c.poly([(x - 4, -2), (x + 4, -2), (x + 3, 14), (x, 25), (x - 3, 14)], mul(OAK, .98), INK, 1.5)
c.done()
def twin(x, lit):                                                    # two round-headed lights
    c = Cell(x, 128, 96, 112); around(c, 10, 47, 12, 96, 7); around(c, 49, 86, 12, 96, 7); c.rect(8, 94, 88, 98, mul(BLOCK, .8), None)
    for a, b in ((11, 44), (52, 85)):
        p = arch(a, b, 13, 97); c.poly(p, (62, 58, 66), INK, 1.8); q = arch(a + 5, b - 1 if a < 20 else b - 5, 20, 97)
        if lit: glass(c, q, a, 13, b, 98)
        else: c.poly([(a + 4, 97), (b - 3, 97), (b - 3, 60)], (48, 45, 54), None)
    c.rect(44.5, 40, 51.5, 95, PALE, INK, 1.4); c.rect(42, 33, 54, 40, PALE, INK, 1.3); c.rect(42.5, 90, 53.5, 97, PALE, INK, 1.3); sill(c, 4, 92, 97); c.done()
twin(0, True); twin(272, False)
c = Cell(96, 128, 72, 112); around(c, 11, 61, 12, 98, 8, 9); c.poly(arch(11, 61, 12, 98), OAK, INK, 1.8); glass(c, arch(15, 57, 16, 97), 15, 16, 57, 98, 14)      # large light with tracery
for a, b in ((15, 36), (36, 57)): c.line(arch(a, b, 42, 98)[1:-1], INK, 5); c.line(arch(a, b, 42, 98)[1:-1], (92, 104, 140), 3)
c.line([(36, 50), (36, 98)], INK, 5); c.line([(36, 50), (36, 98)], (92, 104, 140), 3); c.disc(36, 31, 9, (92, 104, 140), INK, 1.4); c.disc(36, 31, 6, GEMS[1], INK, 1); c.disc(36, 31, 2.5, GEMS[0], None); sill(c, 4, 68, 98); c.done()
c = Cell(168, 128, 40, 96); around(c, 10, 30, 10, 84, 6, 5); glass(c, arch(10, 30, 10, 84), 10, 10, 30, 84, 11); sill(c, 3, 37, 84); c.done()
c = Cell(208, 128, 64, 64)                                           # round window
for k in range(14): a, b = 2 * math.pi * k / 14, 2 * math.pi * (k + 1) / 14; c.poly([(32 + q * math.cos(t), 32 + q * math.sin(t)) for q, t in ((22, a), (31, a), (31, b), (22, b))], mul(BLOCK, random.uniform(.9, 1.1)), INK, 1.2)
for k in range(8): a, b = math.pi * k / 4, math.pi * (k + 1) / 4; c.poly([(32, 32)] + [(32 + 22 * math.cos(t), 32 + 22 * math.sin(t)) for t in (a, (a + b) / 2, b)], GEMS[k % 7], INK, 1.2)
c.disc(32, 32, 12, GEMS[2], INK, 1.5); c.poly([(32, 20), (44, 32), (32, 44), (20, 32)], GEMS[1], INK, 1.2); c.disc(32, 32, 4, GEMS[0], INK, 1); c.done()
c = Cell(368, 128, 128, 96); wall(c, 128, 96, mul(BLOCK, 1.02), 16, 3)         # three dark arches in a frame
c.rect(8, 8, 120, 88, mul(BLOCK, .94), INK, 1.5)
for k in range(3): x = 14 + 34 * k; around(c, x + 3, x + 29, 20, 84, 5, 5); c.poly(arch(x + 3, x + 29, 20, 84), (66, 62, 70), INK, 1.6); c.poly([(x + 4, 83), (x + 28, 83), (x + 28, 52)], (50, 46, 56), None)
for k in range(4): x = 14 + 34 * k - 1; c.rect(x - 3, 46, x + 3, 84, PALE, INK, 1.3); c.rect(x - 5, 40, x + 5, 46, PALE, INK, 1.2)
c.rect(6, 84, 122, 91, PALE, INK, 1.4); c.done()
c = Cell(0, 240, 192, 96); wall(c, 192, 96, BLOCK, 16, 5)            # loggia: four arches over a balustrade, dark behind
for k in range(4):
    x = 6 + 45 * k; around(c, x + 5, x + 40, 14, 92, 6, 7); c.poly(arch(x + 5, x + 40, 14, 92), (88, 84, 88), INK, 1.8); c.poly([(x + 6, 92), (x + 39, 92), (x + 39, 40)], (62, 58, 66), None)
    c.rect(x + 5, 64, x + 40, 68, PALE, INK, 1.2); [c.rect(x + 7 + j * 6.4, 68, x + 10.6 + j * 6.4, 90, PALE, INK, 1) for j in range(5)]
for k in range(5): x = 6 + 45 * k; c.rect(x - 4, 38, x + 4, 92, PALE, INK, 1.4); c.rect(x - 6.5, 31, x + 6.5, 38, PALE, INK, 1.3)
c.rect(-2, 89, 194, 98, PALE, INK, 1.6); c.done()
c = Cell(192, 240, 160, 32); c.rect(-2, -2, 162, 34, BLOCK, None); c.rect(-2, -2, 162, 7, PALE, INK, 1.4)      # cornice with teeth
for k in range(16): c.rect(k * 10 + 2, 8, k * 10 + 7.5, 15, PALE, INK, 1)
c.line([(0, 16), (160, 16)], INK, 1.4); c.line([(0, 25), (160, 25)], mul(BLOCK, .7), 1.2); c.rect(-2, 28, 162, 34, mul(BLOCK, .92), INK, 1.2); c.done()
c = Cell(192, 272, 160, 64); wall(c, 160, 64, mul(BLOCK, 1.02), 14, 7)         # pediment; the triangle is cut by the model
for q, f, t in ((0, INK, 13), (0, PALE, 10), (9, INK, 1.4)): c.line([(q * 2.6, 62 - q * .5), (80, 2 + q * 1.3), (160 - q * 2.6, 62 - q * .5)], f, t)
c.rect(-2, 57, 162, 66, PALE, INK, 1.5); c.done()
c = Cell(352, 272, 64, 32); c.rect(-2, -2, 66, 34, mul(BLOCK, .62), None)      # stone lattice
for k in range(3): x = 5 + 18 * k; c.line([(x, 6), (x + 18, 26)], INK, 4.4); c.line([(x + 18, 6), (x, 26)], INK, 4.4); c.line([(x, 6), (x + 18, 26)], PALE, 2.6); c.line([(x + 18, 6), (x, 26)], PALE, 2.6)
c.rect(1, 1, 63, 31, None, INK, 9); c.rect(1, 1, 63, 31, None, PALE, 6); c.done()
c = Cell(0, 336, 128, 96); c.rect(-2, -2, 130, 98, CREAM, None)      # bay window
for k in range(3): x = 8 + 40 * k; glass(c, [(x, 8), (x + 32, 8), (x + 32, 58), (x, 58)], x, 8, x + 32, 58, 8, [(104, 146, 190), (128, 170, 206), (92, 130, 178)]); beam(c, [(x, 66), (x + 32, 90)], mul(OAK, .95), 4.5); beam(c, [(x + 32, 66), (x, 90)], mul(OAK, .95), 4.5)
for k in range(4): beam(c, [(4 + 40 * k, -2), (4 + 40 * k, 98)], OAK, 7)
for y in (3, 62, 93): beam(c, [(-4, y), (132, y)], OAK, 7)
c.done()
c = Cell(128, 336, 64, 96); wall(c, 64, 96, mul(BLOCK, 1.03), 16, 9); c.rect(4, 6, 14, 94, PALE, INK, 1.2); c.rect(50, 6, 60, 94, PALE, INK, 1.2); c.rect(20, 16, 44, 80, PALE, INK, 1.5); c.rect(25, 22, 39, 76, (66, 62, 70), INK, 1.5); c.rect(-2, -2, 66, 6, PALE, INK, 1.3); c.rect(-2, 88, 66, 98, PALE, INK, 1.4); c.done()      # side of the small tower
c = Cell(192, 336, 128, 144); c.im.paste(Image.new('RGBA', (1, 1)), (0, 0)); wall(c, 128, 144, BLOCK, 13, 11)      # big open arch
for x in (0, 105): [c.rect(x - 2, y, x + 25, y + 14, mul(BLOCK, random.uniform(.93, 1.08)), INK, 1.4) for y in range(60, 116, 14)]; c.rect(x - 2, 114, x + 25, 146, mul(PALE, .97), INK, 1.7); c.rect(x - 2, 106, x + 25, 115, PALE, INK, 1.6)
around(c, 25, 103, 22, 146, 15, 9); cut(c, arch(25, 103, 22, 150)); c.line(arch(25, 103, 22, 150), INK, 2); c.poly([(55, 2), (73, 2), (70, 25), (58, 25)], PALE, INK, 1.8); c.rect(-2, 112, 26, 146, mul(PALE, .96), INK, 1.6); c.rect(102, 112, 130, 146, mul(PALE, .96), INK, 1.6); c.done()
c = Cell(320, 336, 128, 112); c.rect(-2, -2, 130, 114, CREAM, None)            # timber frame with coloured glass
for p in ([(4, -2), (4, 114)], [(44, -2), (44, 114)], [(84, -2), (84, 114)], [(124, -2), (124, 114)], [(84, 88), (124, 88)], [(4, 88), (44, 88)]): beam(c, p, OAK, 7)
beam(c, [(8, 84), (40, 30)], OAK, 6); beam(c, [(120, 84), (88, 30)], OAK, 6); p = arch(50, 78, 20, 88); c.poly(arch(47, 81, 16, 88), mul(OAK, .86), INK, 1.6); glass(c, p, 50, 20, 78, 88, 13); beam(c, [(44, 90), (84, 90)], OAK, 6)
for y in (4, 107): beam(c, [(-4, y), (132, y)], OAK, 9)
c.done()
c = Cell(448, 336, 64, 48)                                           # stacked logs, seen from the end
for r in range(4):
    for k in range(6 - r): x = 7 + r * 5 + k * 10; y = 42 - r * 9.5; c.disc(x, y, 5.6, (206, 158, 104), INK, 1.4); c.disc(x, y, 3, None, (150, 104, 66), 1)
c.done()

a = np.array(page).astype(float); rgb = a[..., :3]; known = a[..., 3] > 128
for _ in range(24):
    acc = np.zeros_like(rgb); n = np.zeros(known.shape)
    for ax, s in ((0, 1), (0, -1), (1, 1), (1, -1)): k = np.roll(known, s, ax); acc += np.roll(rgb, s, ax) * k[..., None]; n += k
    new = ~known & (n > 0); rgb[new] = acc[new] / n[new][:, None]; known |= new
sheet = Image.open(SHEET).convert('RGBA'); sheet.paste(Image.fromarray(a.astype('uint8')), (2 * S, 8 * S)); sheet.save(SHEET)
if len(sys.argv) > 1: o = Image.new('RGBA', (S, S), (120, 160, 90, 255)); o.alpha_composite(page); o.convert('RGB').resize((1280, 1280)).save(sys.argv[1])
