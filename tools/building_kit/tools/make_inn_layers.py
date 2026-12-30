# Draws layer 36 of the shared sheet: "inn" cells (blue timber frames, blue slates, bar, hearth, awning, logs, rails).
# Run after make_cottage_layers.py and before make_watercolour.py. Cell positions match kit/inn_parts.gd. Needs Pillow + numpy.
#   python3 tools/make_inn_layers.py [PREVIEW.png]
import os, math, random, sys
import numpy as np
from PIL import Image, ImageDraw
HERE = os.path.dirname(os.path.abspath(__file__)); SHEET = HERE + '/../../../assets/buildings/surfaces.png'
S, Q = 512, 4; INK = (58, 38, 30); random.seed(74)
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
BEAM = (84, 118, 146); WALL = (236, 226, 200)
def plaster(c): c.rect(-3, -3, c.w + 3, c.h + 3, WALL, None); [c.disc(random.uniform(0, c.w), random.uniform(0, c.h), random.uniform(6, 20), mul(WALL, random.uniform(.94, 1.03)), None) for _ in range(12)]
def beam(c, p, w=9, f=1.0): c.line(p, INK, w + 3); c.line(p, mul(BEAM, f), w); c.line([(a, b - w * .2) for a, b in p], mul(BEAM, f * 1.12), w * .22)
def bow(x0, y0, x1, y1, d): return [(x0 + (x1 - x0) * t / 10 + d * math.sin(math.pi * t / 10), y0 + (y1 - y0) * t / 10) for t in range(11)]
def leads(c, x0, y0, x1, y1, two=True, warm=True):                 # leaded glass, warm below
    h = y1 - y0; c.rect(x0, y0, x1, y1, (150, 166, 172), None)
    if warm: c.rect(x0, y0 + h * .28, x1, y1, (238, 188, 98), None); c.rect(x0, y0 + h * .5, x1, y1, AMBER, None)
    m = Image.new('L', c.im.size); ImageDraw.Draw(m).rectangle([x0 * Q, y0 * Q, x1 * Q, y1 * Q], fill=255); g = c.im.copy(); d = ImageDraw.Draw(g)
    for k in range(-200, 300, 9): d.line([((x0 + k) * Q, y0 * Q), ((x0 + k + h * .7) * Q, y1 * Q)], fill=(96, 78, 62), width=5); d.line([((x0 + k + h * .7) * Q, y0 * Q), ((x0 + k) * Q, y1 * Q)], fill=(96, 78, 62), width=5)
    c.im.paste(g, (0, 0), m); c.d = ImageDraw.Draw(c.im); c.rect(x0, y0, x1, y1, None, INK, 6); c.rect(x0, y0, x1, y1, None, (150, 100, 58), 3.6)
    if two: x = (x0 + x1) / 2; c.line([(x, y0), (x, y1)], INK, 5.4); c.line([(x, y0), (x, y1)], (150, 100, 58), 3.4)
def frame_(c, posts):
    for x in posts: beam(c, [(x, 0), (x, c.h)], 9, random.uniform(.94, 1.06))
    beam(c, [(-4, c.h - 7), (c.w + 4, c.h - 7)], 13); beam(c, [(-4, 5), (c.w + 4, 5)], 9)
def greens(c, x0, x1, y, hang=10): [leafy(c, random.uniform(x0, x1), y + random.random() ** 2 * hang * random.choice([.4, 1, 1.6]) - 5, random.uniform(3.4, 5.6), GREEN) for _ in range(int((x1 - x0) * 1.7))]
def box_(c, x0, x1, y): c.rect(x0, y, x1, y + 13, OAK, INK, 1.8); greens(c, x0 + 2, x1 - 2, y)
c = Cell(0, 0, 160, 128); plaster(c); frame_(c, (3, 40, 120, 157)); beam(c, [(3, 82), (157, 82)], 7)                              # panel with a window
leads(c, 47, 16, 113, 76); c.done()
c = Cell(160, 0, 160, 128); plaster(c); frame_(c, (3, 157)); beam(c, [(3, 86), (157, 86)], 7); leads(c, 48, 18, 112, 78)            # with shutters and a window box
for x in (20, 116): c.rect(x, 16, x + 24, 80, mul(BEAM, .92), INK, 1.8); [c.line([(x + u, 18), (x + u, 78)], mul(BEAM, .62), 1.2) for u in (8, 16)]; [c.rect(x + 1, y, x + 23, y + 6, mul(BEAM, 1.16), INK, 1) for y in (24, 66)]
box_(c, 42, 118, 86); c.done()
c = Cell(320, 0, 96, 128); plaster(c); beam(c, [(3, 78), (93, 78)], 7); beam(c, bow(12, 12, 84, 116, 22), 9); frame_(c, (3, 93)); c.done()          # with a bent brace
c = Cell(416, 0, 96, 128); plaster(c); beam(c, [(3, 66), (93, 66)], 7); beam(c, bow(12, 118, 46, 70, -9), 7); beam(c, bow(84, 118, 50, 70, 9), 7); frame_(c, (3, 48, 93)); c.done()     # with two small ones
c = Cell(0, 128, 256, 144); plaster(c); beam(c, bow(34, 138, 92, 44, 14), 9); beam(c, bow(222, 138, 164, 44, -14), 9)              # gable
for x in (98, 158): beam(c, [(x, 36), (x, 144)], 9)
beam(c, [(50, 92), (98, 92)], 7); beam(c, [(158, 92), (206, 92)], 7); beam(c, [(60, 40), (196, 40)], 9); beam(c, [(128, 0), (128, 38)], 9); leads(c, 107, 50, 149, 104, False); beam(c, [(98, 112), (158, 112)], 7); beam(c, [(-4, 137), (260, 137)], 13)
for s in (-1, 1): beam(c, [(128, 2), (128 + s * 128, 146)], 11)
c.done()
c = Cell(256, 128, 64, 64); plaster(c); leads(c, 13, 10, 51, 52); frame_(c, (4, 60)); c.done()
c = Cell(320, 128, 64, 40); plaster(c); [beam(c, [(32, 38), (32 + s * 16, 14)], 5) for s in (-1, 0, 1)]; beam(c, [(-4, 37), (68, 37)], 7); [beam(c, [(32, 1), (32 + s * 32, 41)], 7) for s in (-1, 1)]; c.done()
c = Cell(384, 128, 128, 128); c.rect(-3, -3, 131, 131, (84, 110, 144), None)                                                       # blue slates with moss
for r in range(8):
    for i in range(-1, 8): u = i * 18.3 + 9 * (r % 2); k = mul((92, 120, 154), random.uniform(.80, 1.18)); k = (142, 146, 122) if random.random() < .06 else k; c.rect(u, r * 16, u + 18.3, r * 16 + 16, k, (40, 54, 78), 1.5)
for _ in range(5): x, y = random.uniform(8, 120), random.uniform(8, 120); [c.disc(x + random.gauss(0, 9), y + random.gauss(0, 5), random.uniform(1.6, 4), mul((134, 148, 66), random.uniform(.85, 1.15)), None) for _ in range(16)]
c.done()
c = Cell(0, 272, 160, 80); c.rect(-3, -3, 163, 83, (120, 80, 50), None); c.rect(4, 6, 156, 76, (196, 132, 70), INK, 1.6)          # shelves behind the bar, lit
for y in (30, 54, 76):
    c.rect(4, y, 156, y + 4, OAK, INK, 1.3); u = 10
    while u < 148: h = random.uniform(11, 17); col = random.choice([(250, 204, 104), (236, 196, 120), (130, 160, 120), (206, 120, 70), (232, 214, 176)]); c.rect(u, y - h * .7, u + 7, y, col, INK, 1); c.rect(u + 2, y - h, u + 5, y - h * .7, col, INK, .8); u += random.uniform(9, 14)
c.done()
c = Cell(160, 272, 128, 112); c.poly([(20, 0), (108, 0), (124, 40), (4, 40)], mul(BLOCK, .92), INK, 2)                             # hearth with a hood and a fire
for r in range(4): [c.rect(24 + i * 20 - 6 * (r % 2) - r * 2, r * 10, 42 + i * 20 - 6 * (r % 2), r * 10 + 10, None, mul(BLOCK, .6), 1.1) for i in range(4)]
c.rect(0, 40, 128, 50, OAK, INK, 1.8)
for s in (0, 100): [c.rect(s, 50 + r * 15.5, s + 28, 65 + r * 15.5, mul(BLOCK, random.uniform(.86, 1.1)), INK, 1.4) for r in range(4)]
c.rect(28, 50, 100, 112, (74, 46, 38), INK, 1.8); [c.poly([(64 - w, 108), (64 - w * .8, 92), (64 - w * .3, 100 - h), (64, 106 - h * 1.25), (64 + w * .4, 98 - h), (64 + w * .9, 90), (64 + w, 108)], col, None) for w, h, col in ((30, 34, (236, 122, 44)), (21, 24, (250, 176, 66)), (11, 13, (255, 232, 140)))]
[c.line([(36 + k * 9, 110), (58 + k * 7, 103)], OAK_D, 4) for k in range(5)]; c.done()
c = Cell(288, 256, 96, 64)                                          # blue awning
for i in range(6): c.rect(i * 16, -2, i * 16 + 16, 56, mul((86, 122, 160), random.uniform(.92, 1.1)), None); c.line([(i * 16, 0), (i * 16, 55)], (214, 180, 110), 1.8)
for k in range(8): c.poly([(k * 12, 54), (k * 12 + 12, 54), (k * 12 + 6, 63)], (86, 122, 160), INK, 1)
c.line([(0, 54), (96, 54)], INK, 1.6); c.done()
c = Cell(384, 256, 48, 96); c.poly([(3, 4), (45, 4), (45, 80), (35, 72), (24, 93), (13, 72), (3, 80)], (72, 112, 156), INK, 1.8); c.line([(8, 7), (8, 68)], GOLD, 2.4); c.line([(40, 7), (40, 68)], GOLD, 2.4); c.rect(0, 0, 48, 7, OAK, INK, 1.4); c.done()     # plain banner
c = Cell(432, 256, 80, 96); surround(c, 14, 66, 14, 80, 11); p = rounded(14, 66, 14, 80); c.poly(p, (102, 116, 122), INK, 2); [c.line([(x, 18 + abs(x - 40) * .5), (x, 80)], IRON, 3) for x in (23, 32, 41, 50, 59)]; [c.line([(14, y), (66, y)], IRON, 3) for y in (38, 58)]; c.done()
c = Cell(0, 352, 64, 96); surround(c, 13, 51, 13, 82, 10); panes(c, 13, 51, 13, 82, AMBER, (128, 82, 50)); c.done()
c = Cell(64, 352, 64, 64); c.rect(2, 1, 62, 12, mul(BLOCK, 1.08), INK, 1.6); [c.rect(x, 12, x + 11, 52, mul(BLOCK, .96), INK, 1.4) for x in (3, 50)]; leads(c, 15, 14, 49, 51, False); c.rect(0, 53, 64, 62, mul(BLOCK, 1.1), INK, 1.6); c.done()
c = Cell(288, 320, 80, 112); c.rect(0, 0, 80, 14, mul(BLOCK, 1.08), INK, 1.8)                                                       # door under a lintel
for s in (0, 66): [c.rect(s - (3 if s == 0 and r % 2 else 0), 14 + r * 14, s + 14 + (3 if s and r % 2 else 0), 28 + r * 14, mul(BLOCK, random.uniform(.88, 1.1)), INK, 1.4) for r in range(7)]
c.rect(14, 14, 66, 114, (150, 104, 66), INK, 2); [c.line([(x, 15), (x, 112)], (98, 66, 44), 1.4) for x in (23, 32, 41, 50, 58)]
for y in (36, 88): c.line([(15, y), (50, y)], IRON, 4.2); c.poly([(48, y - 5), (56, y), (48, y + 5)], IRON, None)
c.disc(58, 64, 4, None, IRON, 2.4); c.done()
c = Cell(128, 384, 128, 64)                                         # stack of logs
for r in range(4):
    for i in range(8 - r): x = 9 + r * 7.7 + i * 15.4; c.disc(x, 56 - r * 13.4, 7.9, mul((178, 126, 80), random.uniform(.86, 1.12)), INK, 1.7); c.disc(x, 56 - r * 13.4, 4, None, mul(OAK, .8), 1.1)
c.done()
def rail(x, y, col, cross):
    c = Cell(x, y, 128, 48)
    for u in (0, 64, 128): c.line([(u, 0), (u, 48)], INK, 9); c.line([(u, 0), (u, 48)], col, 6)
    if cross: [(c.line(l, INK, 7), c.line(l, col, 4.4)) for u in (0, 64) for l in ([(u + 4, 10), (u + 60, 42)], [(u + 4, 42), (u + 60, 10)])]
    else: [c.rect(u, 6, u + 5, 42, col, INK, 1.3) for u in range(8, 124, 11) if abs(u - 62) > 4]
    [c.rect(-3, v, 131, v + 6, mul(col, 1.12), INK, 1.4) for v in (2, 40)]; c.done()
rail(0, 448, OAK, True); rail(128, 448, BEAM, False)
c = Cell(384, 352, 96, 96); c.rect(2, 4, 94, 11, OAK, INK, 1.6)                                                                      # pans, spoons, a broom and a spade
for x, l, r in ((12, 26, 8), (32, 20, 6), (50, 30, 7)): c.line([(x, 9), (x, 9 + l)], IRON, 3); c.disc(x, 13 + l + r * .6, r, (96, 100, 106), INK, 1.5)
c.line([(70, 12), (74, 72)], OAK, 4); c.poly([(68, 70), (81, 70), (85, 94), (66, 94)], (206, 166, 96), INK, 1.5); c.line([(88, 14), (88, 74)], OAK, 4); c.poly([(82, 72), (94, 72), (93, 90), (88, 95), (83, 90)], IRON, INK, 1.5); c.done()
c = Cell(384, 448, 128, 64); c.rect(0, 0, 128, 64, OAK, INK, 1.8); c.rect(6, 6, 122, 58, (108, 78, 54), INK, 1.4)                      # bed of vegetables from above
for r in range(3):
    for i in range(6): x, y = 17 + i * 19, 16 + r * 16; col = [(120, 158, 70), (92, 136, 62), (150, 174, 88)][(i + r) % 3]; [leafy(c, x, y, random.uniform(4, 6), col, a * .9) for a in range(8)]
c.done()
c = Cell(256, 432, 128, 24)                                         # ends of joists under a timber storey
for k in range(6): x = 5 + k * 21.3; c.rect(x, 0, x + 11, 17, mul(BEAM, .96), INK, 1.8); c.poly([(x, 17), (x + 11, 17), (x + 8, 23), (x + 3, 23)], mul(BEAM, .7), INK, 1)
c.done()

a = np.array(page).astype(float); rgb = a[..., :3]; known = a[..., 3] > 128
for _ in range(24):
    acc = np.zeros_like(rgb); n = np.zeros(known.shape)
    for ax, s in ((0, 1), (0, -1), (1, 1), (1, -1)): k = np.roll(known, s, ax); acc += np.roll(rgb, s, ax) * k[..., None]; n += k
    new = ~known & (n > 0); rgb[new] = acc[new] / n[new][:, None]; known |= new
sheet = Image.open(SHEET).convert('RGBA'); assert sheet.height >= 8 * S, 'run make_cottage_layers.py first'
sheet.paste(Image.fromarray(a.astype('uint8')), (S, 7 * S)); sheet.save(SHEET)
if len(sys.argv) > 1: o = Image.new('RGBA', (S, S), (120, 160, 90, 255)); o.alpha_composite(page); o.convert('RGB').resize((1280, 1280)).save(sys.argv[1])
