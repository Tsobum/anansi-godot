# Draws layer 32 of the shared sheet: "woods" cells (glowing crystals, marked standing stones, ferns, lilies, hanging vines).
# Run after make_market_layers.py and before make_watercolour.py. Cell positions match kit/woods_parts.gd. Needs Pillow + numpy.
# The top 128 rows shine by themselves (see `magic` in game/shaders/weather.gdshaderinc).
#   python3 tools/make_woods_layers.py [PREVIEW.png]
import os, math, random, sys
import numpy as np
from PIL import Image, ImageDraw
HERE = os.path.dirname(os.path.abspath(__file__)); SHEET = HERE + '/../../../assets/buildings/surfaces.png'
S, Q = 512, 4; INK = (46, 40, 42); random.seed(32)
def mul(c, f): return tuple(max(0, min(255, int(v * f))) for v in c[:3])
page = Image.new('RGBA', (S, S))
class Cell:
    def __init__(s, x, y, w, h): s.x, s.y, s.w, s.h = x, y, w, h; s.im = Image.new('RGBA', (w * Q, h * Q)); s.d = ImageDraw.Draw(s.im)
    def poly(s, p, c, o=INK, t=1.4):
        p = [(a * Q, b * Q) for a, b in p]; s.d.polygon(p, fill=c)
        if o: s.d.line(p + [p[0], p[1]], fill=o, width=int(t * Q), joint='curve')
    def rect(s, x0, y0, x1, y1, c, o=INK, t=1.4): s.poly([(x0, y0), (x1, y0), (x1, y1), (x0, y1)], c, o, t)
    def line(s, p, c, t): s.d.line([(a * Q, b * Q) for a, b in p], fill=c, width=max(1, int(t * Q)), joint='curve')
    def disc(s, x, y, r, c, o=INK, t=1.2): s.d.ellipse([(x - r) * Q, (y - r) * Q, (x + r) * Q, (y + r) * Q], fill=c, outline=o, width=int(t * Q))
    def done(s): page.paste(s.im.resize((s.w, s.h), Image.LANCZOS), (s.x, s.y))
# One face of a crystal: violet, sea blue, amber, opal; colours run from foot to tip
for k, (lo, mid, hi) in enumerate([((104, 62, 176), (168, 104, 224), (226, 186, 250)), ((44, 128, 176), (96, 204, 224), (206, 246, 246)), ((196, 92, 46), (244, 160, 72), (254, 224, 158)), ((96, 104, 200), (132, 220, 204), (240, 206, 246))]):
    c = Cell(k * 64, 0, 64, 128); a = np.zeros((128 * Q, 64 * Q, 4)); v = np.linspace(1, 0, 128 * Q)[:, None]; u = np.linspace(0, 1, 64 * Q)[None, :]
    t = np.clip(v + .10 * np.sin(u * 9 + v * 7 + k), 0, 1)
    for i in range(3): a[..., i] = np.interp(t, [0, .5, 1], [lo[i], mid[i], hi[i]])
    a[..., 3] = 255; c.im = Image.fromarray(a.astype('uint8')); c.d = ImageDraw.Draw(c.im)
    for _ in range(7): x, y = random.uniform(6, 58), random.uniform(8, 118); c.poly([(x - 5, y), (x + random.uniform(-3, 3), y - random.uniform(12, 24)), (x + 5, y + 4)], mul(hi, random.uniform(.86, 1.05)), None)
    c.line([(4, 128), (4, 0)], (255, 250, 246), 3); c.line([(61, 128), (61, 0)], mul(lo, .8), 2.4); c.done()
c = Cell(256, 0, 128, 128)                                         # water of the well: rings of light
for r, col in ((90, (56, 132, 142)), (54, (84, 188, 186)), (42, (136, 226, 214)), (28, (196, 248, 232)), (14, (246, 255, 246))): c.disc(64, 64, r, col, None)
for r in (20, 35, 49): c.disc(64, 64, r, None, (232, 255, 246), 1.6)
c.done()
c = Cell(384, 0, 128, 128)                                         # marks for the stones: spirals and rings, no letters
G = (140, 244, 246)
def spiral(cx, cy, r, d): c.line([(cx + d * r * t * math.cos(t * 13), cy + r * t * math.sin(t * 13)) for t in [i / 60 for i in range(4, 61)]], G, 4.2)
spiral(32, 34, 21, 1); c.disc(32, 82, 12, None, G, 4); c.disc(32, 82, 3.4, G, None); c.disc(32, 110, 4, G, None)
spiral(96, 92, 21, -1); c.disc(96, 34, 14, None, G, 4); c.line([(96, 20), (96, 48)], G, 3.4); c.line([(82, 34), (110, 34)], G, 3.4); c.disc(96, 62, 3.4, G, None)
c.done()
c = Cell(0, 128, 128, 128); ST = (136, 134, 128); c.rect(-3, -3, 131, 131, ST, None)                                      # weathered stone with moss from the top
for _ in range(16): x, y, r = random.uniform(0, 128), random.uniform(0, 128), random.uniform(10, 26); c.poly([(x + r * random.uniform(.6, 1.1) * math.cos(i), y + r * random.uniform(.5, .9) * math.sin(i)) for i in range(6)], mul(ST, random.uniform(.84, 1.18)), None)
for _ in range(7): 
    x, y = random.uniform(0, 128), random.uniform(0, 110); p = [(x, y)]
    for _ in range(5): x += random.uniform(-9, 9); y += random.uniform(5, 13); p.append((x, y))
    c.line(p, mul(ST, .56), 1.6)
for _ in range(80): x = random.uniform(-4, 132); y = abs(random.gauss(0, 17)); c.disc(x, y, random.uniform(3.5, 7.5), mul((128, 150, 62), random.uniform(.74, 1.22)), None)
c.done()
c = Cell(128, 128, 128, 96)                                        # fern
for i in range(9):
    a = math.pi * (.08 + .84 * i / 8); l = 58 + 16 * math.sin(math.pi * i / 8); pts = [(64 + math.cos(a) * l * t, 94 - math.sin(a) * l * t * 1.25 + 34 * t * t) for t in [j / 9 for j in range(10)]]; col = mul((84, 134, 66), random.uniform(.8, 1.2))
    for j in range(1, 10):
        x, y = pts[j]; dx, dy = x - pts[j - 1][0], y - pts[j - 1][1]; n = math.hypot(dx, dy); dx, dy = dx / n, dy / n; w = 11 * (1.12 - j / 10)
        for s in (-1, 1): c.poly([(x - dx * 4, y - dy * 4), (x - s * dy * w + dx * 3, y + s * dx * w + dy * 3), (x + dx * 4, y + dy * 4)], col, mul(col, .55), .8)
    c.line(pts, mul(col, .6), 1.6)
c.done()
c = Cell(256, 128, 64, 64)                                         # lily pads from above
for x, y, r in ((22, 24, 17), (46, 42, 13), (20, 52, 9)): c.disc(x, y, r, (98, 150, 72), (52, 88, 48), 1.6); c.poly([(x, y), (x + r * 1.1, y - r * .4), (x + r * 1.1, y + r * .25)], (0, 0, 0, 0), None); c.line([(x - r * .7, y), (x, y)], (150, 190, 104), 1.4)
c.disc(47, 40, 4.6, (238, 180, 212), (150, 80, 120), 1); c.disc(47, 40, 1.8, (250, 224, 130), None); c.done()
c = Cell(320, 128, 128, 96)                                        # vines that hang in loops
for x0, x1, d in ((4, 58, 52), (44, 100, 74), (86, 126, 44)):
    p = [(x0 + (x1 - x0) * t, 4 + d * 4 * t * (1 - t)) for t in [i / 16 for i in range(17)]]; c.line(p, (50, 72, 38), 5); c.line(p, (104, 138, 62), 2.8)
    for i in range(2, 15, 2): x, y = p[i]; c.poly([(x, y), (x - 5, y + 6), (x, y + 12), (x + 5, y + 6)], mul((112, 152, 66), random.uniform(.8, 1.2)), (50, 72, 38), .9)
c.done()

# ---- carved stone circle, seen from above: rings of signs (no letters) around a wheel; the blue lines shine at night
random.seed(33); c = Cell(0, 256, 256, 256); RIM = (206, 199, 174); PIT = (112, 106, 92); M_ = 128
def ring(r0, r1, col, ink=INK): c.disc(M_, M_, r1, col, ink, 1.6); c.disc(M_, M_, r0, PIT, ink, 1.6)
c.disc(M_, M_, 128, PIT, None)
for i in range(72): a = i * math.pi / 36; c.line([(M_ + 116 * math.cos(a), M_ + 116 * math.sin(a)), (M_ + 126 * math.cos(a), M_ + 126 * math.sin(a))], mul(RIM, .62), 1.8)
ring(105, 115, RIM); ring(66, 74, RIM)
def at(a, r, u, v): ca, sa = math.cos(a), math.sin(a); return (M_ + ca * (r - v) - sa * u, M_ + sa * (r - v) + ca * u)     # u sideways, v towards the middle
def strokes(a, r, k, lines, w): 
    for l in lines: c.line([at(a, r, u * k, v * k) for u, v in l], INK, w + 2.4)
    for l in lines: c.line([at(a, r, u * k, v * k) for u, v in l], RIM, w)
circle = [(math.cos(i * .4), math.sin(i * .4)) for i in range(17)]; swirl = [(.12 * i * math.cos(i * .55) / 1.6, .12 * i * math.sin(i * .55) / 1.6) for i in range(15)]
SIGNS = [[circle, [(-1, 0), (1, 0)], [(0, -1), (0, 1)]], [swirl], [[(-1, .8), (0, -.6), (1, .8)], [(-1, 0), (0, -1.3), (1, 0)]], [[(0, -1.1), (.9, 0), (0, 1.1), (-.9, 0), (0, -1.1)], [(-.2, 0), (.2, 0)]], [[(math.cos(i * .3 + .9), math.sin(i * .3 + .9)) for i in range(16)], [(.1, 0), (.5, 0)]], [[(-1, -.8), (1, -.8), (0, 1), (-1, -.8)], [(-.2, -.3), (.2, -.3)]], [[(0, 0), (1.1 * math.cos(k * 1.047), 1.1 * math.sin(k * 1.047))] for k in range(6)]]
for i in range(16): strokes(i * math.pi / 8 + .1, 90, 10.5, SIGNS[(i * 3) % 7], 3.6)
for i in range(14): strokes(i * math.pi / 7, 56, 6.2, SIGNS[(i * 5 + 1) % 7], 2.6)
for s in (0, math.pi / 9):                                          # knot of two woven bands
    p = [(M_ + (43 if k % 2 else 34) * math.cos(k * math.pi / 9 + s), M_ + (43 if k % 2 else 34) * math.sin(k * math.pi / 9 + s)) for k in range(19)]; c.line(p, INK, 5.4); c.line(p, RIM, 3.2)
ring(22, 28, RIM); GL = (96, 214, 226)
for i in range(4): a = i * math.pi / 4 + .39; q = [(M_ + 20 * math.cos(a), M_ + 20 * math.sin(a)), (M_ - 20 * math.cos(a), M_ - 20 * math.sin(a))]; c.line(q, INK, 6); c.line(q, RIM, 3.8)
c.disc(M_, M_, 6, RIM); c.disc(M_, M_, 47.5, None, GL, 1.2); c.disc(M_, M_, 25, None, GL, 1.4)
for _ in range(60): a, r = random.uniform(0, 6.28), random.choice([110, 110, 70, 122]); c.disc(M_ + r * math.cos(a), M_ + r * math.sin(a), random.uniform(1.6, 4.2), mul((150, 148, 66), random.uniform(.75, 1.2)), None)
c.done()
SB = (186, 178, 154); c = Cell(256, 256, 256, 64); c.rect(-3, -3, 259, 67, SB, None); c.rect(-3, -3, 259, 10, mul(SB, 1.12)); c.rect(-3, 56, 259, 67, mul(SB, 1.08))     # frieze of the pedestal: garlands and fruit
for i in range(4):
    x = i * 64 + 32
    for w, k in ((9, .62), (6, 1.1)): c.line([(x - 32 + t * 6.4, 16 + 24 * 4 * (t / 10) * (1 - t / 10)) for t in range(11)], mul(SB, k), w)
    for _ in range(16): c.disc(x + random.gauss(0, 7), 41 + random.gauss(0, 5), random.uniform(3, 5), mul(SB, random.uniform(.78, 1.14)), mul(SB, .5), 1)
    c.disc(x - 32, 17, 6.5, mul(SB, 1.12), mul(SB, .5), 1.4); c.poly([(x - 37, 23), (x - 27, 23), (x - 25, 50), (x - 39, 50)], mul(SB, 1.04), mul(SB, .5), 1.2)
c.done()
c = Cell(256, 320, 256, 48); c.rect(-3, -3, 259, 51, mul(SB, .62), None)                                                  # swelling ring of rounded lobes
for i in range(12): x = i * 256 / 12; c.d.rounded_rectangle([(x + 1) * Q, 2 * Q, (x + 20.4) * Q, 46 * Q], 9 * Q, fill=mul(SB, random.uniform(.96, 1.08)), outline=mul(SB, .5), width=6); c.line([(x + 7, 10), (x + 7, 32)], mul(SB, 1.2), 2.4)
c.done()

a = np.array(page).astype(float); rgb = a[..., :3]; known = a[..., 3] > 128
for _ in range(24):
    acc = np.zeros_like(rgb); n = np.zeros(known.shape)
    for ax, s in ((0, 1), (0, -1), (1, 1), (1, -1)): k = np.roll(known, s, ax); acc += np.roll(rgb, s, ax) * k[..., None]; n += k
    new = ~known & (n > 0); rgb[new] = acc[new] / n[new][:, None]; known |= new
sheet = Image.open(SHEET).convert('RGBA'); assert sheet.height >= 7 * S, 'run make_arena_layers.py first'
sheet.paste(Image.fromarray(a.astype('uint8')), (2 * S, 6 * S)); sheet.save(SHEET)
if len(sys.argv) > 1: o = Image.new('RGBA', (S, S), (90, 110, 90, 255)); o.alpha_composite(page); o.convert('RGB').resize((1280, 1280)).save(sys.argv[1])
