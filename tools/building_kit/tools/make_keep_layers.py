# Draws layer 43 of the shared sheet: "keep" cells (weathered limestone, corbels, a timber storey, blue slate, gothic windows, a portcullis,
# banners). Run after make_scribe_layers.py and before make_watercolour.py. Cell positions match kit/keep_parts.gd.
#   python3 tools/make_keep_layers.py [PREVIEW.png]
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

c = Cell(0, 0, 192, 128); rubble(c, 192, 128, 12.8, 3, .62); stains(c, 192, 128, 16, [(186, 196, 140), (226, 196, 176), (236, 230, 206), (196, 190, 168)]); c.done()
c = Cell(192, 0, 160, 32); c.rect(-2, -2, 162, 34, mul(BLOCK, .66), None); c.rect(-2, -2, 162, 8, PALE, INK, 1.4)      # corbel table
for k in range(8): x = 10 + 20 * k; c.poly([(x - 5, 8), (x + 5, 8), (x + 5, 14), (x + 2, 22), (x - 2, 22), (x - 5, 14)], PALE, INK, 1.4)
c.done()
c = Cell(352, 0, 160, 32); c.rect(-2, -2, 162, 34, mul(BLOCK, .60), None); beam(c, [(-4, 4), (164, 4)], OAK, 6)      # wooden brackets
for k in range(8): x = 10 + 20 * k; c.poly([(x - 4, 6), (x + 4, 6), (x + 3.5, 15), (x + 1, 27), (x - 3, 22)], mul(OAK, 1.05), INK, 1.5)
c.done()
c = Cell(192, 32, 160, 96); c.rect(-2, -2, 162, 98, CREAM, None); stains(c, 160, 96, 5, [(214, 192, 150), (240, 230, 206)])      # timber storey, repeats sideways
for x in (0, 20, 60, 80, 100, 120, 140, 160): beam(c, [(x, -2), (x, 98)], OAK, 5.4)
beam(c, [(103, 88), (117, 12)], OAK, 4.4); beam(c, [(157, 88), (143, 12)], OAK, 4.4); beam(c, [(20, 78), (60, 78)], OAK, 5); c.rect(27, 16, 53, 74, mul(OAK, .82), INK, 1.8); leaded(c, [(31, 20), (49, 20), (49, 70), (31, 70)], 7)
for y in (4, 92): beam(c, [(-4, y), (164, y)], OAK, 8)
c.done()
c = Cell(352, 32, 160, 96); c.rect(-2, -2, 162, 98, mul(SLATE, .7), None); random.seed(9)      # blue slate, repeats both ways
for r in range(9):
    y = r * 12; n = 13; w = 160 / n
    for k in range(-1, n + 1):
        random.seed(r * 50 + (k % n)); f = random.uniform(.78, 1.16); x = (k + .5 * (r % 2)) * w; c.rect(x, y - 1, x + w, y + 11.2, mul(SLATE, f), mul(SLATE, .30), 1.5)
c.done(); random.seed(12)
c = Cell(0, 128, 112, 144); dressed(c, 14, 98, 18, 132, 9, 6); c.poly(ogive(14, 98, 18, 132), PALE, INK, 1.8)      # great gothic window
for a, b in ((18, 53), (59, 94)): leaded(c, ogive(a + 3, b - 3, 62, 130), 8)
for k in range(4): c.disc(56 + 7 * math.cos(k * math.pi / 2), 45 + 7 * math.sin(k * math.pi / 2), 6.5, mul(PANE, .55), INK, 1.4)
c.disc(56, 45, 6, mul(PANE, .55), None)
c.rect(52, 74, 60, 132, PALE, INK, 1.4); c.rect(49, 68, 63, 75, PALE, INK, 1.3); c.rect(6, 131, 106, 140, PALE, INK, 1.6); c.done()
c = Cell(112, 128, 80, 80); c.poly([(4, 34), (4, 8), (76, 8), (76, 34), (69, 34), (69, 15), (11, 15), (11, 34)], PALE, INK, 1.4); c.rect(12, 16, 68, 72, PALE, INK, 1.4)      # small pair under a drip stone
for a, b in ((17, 37), (43, 63)): leaded(c, ogive(a, b, 21, 68), 6.5)
c.rect(8, 70, 72, 77, PALE, INK, 1.4); c.done()
c = Cell(192, 128, 40, 96)                                            # lancet in dressed stones
for k in range(6): q = 3 * (k % 2); c.rect(8 - q, 12 + k * 13, 32 + q, 25 + k * 13, mul(PALE, random.uniform(.94, 1.04)), INK, 1.2)
c.poly([(8, 12), (20, 3), (32, 12)], PALE, INK, 1.2); c.poly(ogive(14.5, 25.5, 16, 82), (56, 60, 78), INK, 1.7); c.poly([(16, 82), (24, 82), (24, 50)], (40, 42, 56), None); c.done()
c = Cell(232, 128, 128, 144); dressed(c, 20, 108, 18, 144, 12, 6); g = ogive(20, 108, 18, 146); c.poly(g, (74, 66, 66), INK, 2)      # gate with a half-raised portcullis
c.poly([(22, 146), (22, 86), (52, 78), (52, 146)], (120, 112, 104), INK, 1.4); c.poly([(52, 78), (106, 78), (106, 146), (52, 146)], (52, 46, 50), None)
for k in range(3): c.line([(22, 100 + 14 * k), (52, 94 + 14 * k)], (84, 78, 76), 1)
def inside(x): return min(b for a, b in g if abs(a - x) < 6)
for k in range(8): x = 27 + k * 10.6; y = inside(x) + 3; c.line([(x, y), (x, 78)], INK, 5); c.line([(x, y), (x, 78)], (140, 96, 66), 2.8); c.poly([(x - 3.4, 76), (x + 3.4, 76), (x, 86)], (92, 84, 88), INK, 1)
for y in (44, 56, 68): p = [a for a, b in g[1:-1] if b < y + 4]; a = min(p) + 3; b = max(p) - 3; c.line([(a, y), (b, y)], INK, 5); c.line([(a, y), (b, y)], (150, 104, 70), 2.8)
c.line(g[1:-1], INK, 2.4); c.done()
c = Cell(360, 128, 88, 128); dressed(c, 16, 72, 18, 126, 9, 5); g = ogive(16, 72, 18, 126); c.poly(g, (142, 90, 56), INK, 2)      # plank door
for x in (27, 38, 49, 60): c.line([(x, inside(x) + 2), (x, 126)], (92, 56, 38), 1.5)
for y in (58, 98): c.line([(18, y), (60, y)], INK, 4.6); c.line([(18, y), (60, y)], IRON, 2.6); [c.disc(x, y, 1.6, STEEL, None) for x in (24, 36, 48)]
c.disc(62, 82, 3, None, IRON, 1.6); c.done()
c = Cell(448, 128, 64, 64); c.rect(8, 8, 56, 56, PALE, INK, 1.5); c.rect(16, 15, 48, 50, (52, 52, 66), INK, 1.6); c.rect(5, 50, 59, 58, PALE, INK, 1.4)      # barred window
for x in (24, 32, 40): c.line([(x, 16), (x, 50)], INK, 3.4); c.line([(x, 16), (x, 50)], (128, 134, 148), 1.8)
c.line([(16, 32), (48, 32)], INK, 3); c.done()
c = Cell(448, 192, 64, 64); c.rect(-2, -2, 66, 66, CREAM, None); leaded(c, [(18, 14), (46, 14), (46, 52), (18, 52)], 8); c.rect(16, 12, 48, 54, None, mul(OAK, .9), 4)      # front of a slate dormer
beam(c, [(4, -2), (4, 66)], OAK, 6); beam(c, [(60, -2), (60, 66)], OAK, 6); beam(c, [(-2, 5), (66, 5)], OAK, 6); beam(c, [(-2, 60), (66, 60)], OAK, 7); c.done()
def star(c, x, y, r, col, n=8, k=.45): c.poly([(x + (r if i % 2 == 0 else r * k) * math.sin(i * math.pi / n), y - (r if i % 2 == 0 else r * k) * math.cos(i * math.pi / n)) for i in range(2 * n)], col, INK, 1)
def banner(x, draw):                                                  # hanging cloth with a swallow tail, on a rod
    c = Cell(x, 272, 40, 96); b = [(5, 7), (35, 7), (35, 92), (20, 78), (5, 92)]; m = Image.new('L', c.im.size); ImageDraw.Draw(m).polygon([(a * Q, e * Q) for a, e in b], fill=255)
    k = Cell(0, 0, 40, 96); draw(k); c.im.paste(k.im, (0, 0), m); c.poly(b, None, GOLD, 4); c.poly(b, None, INK, 1.4); c.line([(1, 6), (39, 6)], INK, 5); c.line([(2, 6), (38, 6)], mul(OAK, 1.1), 3); c.done()
def chevrons(k):
    k.rect(0, 0, 40, 96, RED, None)
    for y in (22, 40, 58): k.poly([(4, y + 14), (20, y), (36, y + 14), (36, y + 22), (20, y + 8), (4, y + 22)], GOLD, INK, .9)
def sun(k): k.rect(0, 0, 40, 96, BLUE, None); star(k, 20, 38, 13, GOLD); k.disc(20, 38, 5, mul(GOLD, 1.06), INK, .9)
def quarters(k): k.rect(0, 0, 20, 44, RED, None); k.rect(20, 0, 40, 44, GOLD, None); k.rect(0, 44, 20, 96, GOLD, None); k.rect(20, 44, 40, 96, RED, None)
def moon(k): k.rect(0, 0, 40, 96, RED, None); k.disc(20, 40, 12, GOLD, INK, 1.1); k.disc(24.5, 37, 9.5, RED, INK, 1.1)
def bars_(k): k.rect(0, 0, 40, 96, BLUE, None); [k.rect(0, y, 40, y + 9, GOLD if i % 2 else (232, 226, 208), INK, .9) for i, y in enumerate((20, 40, 60))]
for i, d in enumerate((chevrons, sun, quarters, moon, bars_)): banner(40 * i, d)
c = Cell(200, 272, 160, 48); b = [(2, 4), (60, 8), (112, 4), (158, 9), (138, 22), (156, 38), (108, 40), (60, 43), (2, 38)]; c.poly(b, RED, INK, 2)      # long pennant
c.poly([(4, 30), (60, 35), (108, 32), (150, 31), (156, 38), (108, 40), (60, 43), (2, 38)], mul(RED, .8), None); c.line(b + [b[0]], INK, 2); star(c, 28, 22, 10, GOLD, 4, .4); c.done()
c = Cell(200, 320, 160, 48); c.rect(-2, -2, 162, 50, mul(BLOCK, .98), None)      # paving of a yard, repeats sideways
for r in range(4):
    x = -8.0 * (r % 2)
    for k in range(9): w = [22, 18, 25, 20, 24, 17, 18, 16, 24][(k + r * 2) % 9]; c.rect(x, r * 12, x + w, r * 12 + 12, mul(BLOCK, random.uniform(.90, 1.05)), mul(BLOCK, .48), 1.3); x += w
c.done()

c = Cell(360, 320, 32, 96); c.rect(-2, -2, 34, 98, BLOCK, None)      # corner stones, long and short
for k in range(6): w = 30 if k % 2 else 20; c.rect(-3, k * 16, w, k * 16 + 16, mul(PALE, random.uniform(.93, 1.03)), mul(BLOCK, .42), 1.7)
c.done()
a = np.array(page).astype(float); rgb = a[..., :3]; known = a[..., 3] > 128
for _ in range(24):
    acc = np.zeros_like(rgb); n = np.zeros(known.shape)
    for ax, s in ((0, 1), (0, -1), (1, 1), (1, -1)): k = np.roll(known, s, ax); acc += np.roll(rgb, s, ax) * k[..., None]; n += k
    new = ~known & (n > 0); rgb[new] = acc[new] / n[new][:, None]; known |= new
sheet = Image.open(SHEET).convert('RGBA'); sheet.paste(Image.fromarray(a.astype('uint8')), (3 * S, 8 * S)); sheet.save(SHEET)
if len(sys.argv) > 1: o = Image.new('RGBA', (S, S), (120, 160, 90, 255)); o.alpha_composite(page); o.convert('RGB').resize((1280, 1280)).save(sys.argv[1])
