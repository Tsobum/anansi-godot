# Draws layers 20 to 22 of the shared sheet: soil, ploughed soil, and the "crops" cells (fields, fences, farm parts).
# Adds the fifth row if it isn't there; all other layers stay as they are.   python3 tools/make_farm_layers.py
# Cell positions match the Rect2 constants in kit/farm_parts.gd. Needs Pillow + numpy.
import os, math, random
import numpy as np
from PIL import Image, ImageDraw
HERE = os.path.dirname(os.path.abspath(__file__)); SHEET = HERE + '/../../../assets/buildings/surfaces.png'
S, Q = 512, 4; INK = (44, 28, 20); random.seed(5)
def mul(c, f): return tuple(max(0, min(255, int(v * f))) for v in c[:3])
def tile_noise(cells, seed):      # soft noise that repeats at the edges
    r = np.random.RandomState(seed); g = r.rand(cells, cells); y, x = np.mgrid[0:S, 0:S] / S * cells
    i, j = x.astype(int), y.astype(int); u, v = x - i, y - j; u, v = u * u * (3 - 2 * u), v * v * (3 - 2 * v); G = lambda a, b: g[b % cells, a % cells]
    return (G(i, j) * (1 - u) + G(i + 1, j) * u) * (1 - v) + (G(i, j + 1) * (1 - u) + G(i + 1, j + 1) * u) * v
n = .5 * tile_noise(6, 1) + .3 * tile_noise(14, 2) + .2 * tile_noise(40, 3)
def earth(base, amp): return Image.fromarray(np.clip(np.array(base)[None, None] * (1 - amp / 2 + amp * n[..., None]), 0, 255).astype('uint8')).convert('RGBA')
soil = earth((150, 110, 74), .45); d = ImageDraw.Draw(soil)
for _ in range(26):
    x, y, r = random.randint(20, 480), random.randint(20, 490), random.randint(4, 11); d.ellipse([x, y, x + r * 1.7, y + r], fill=mul((168, 150, 128), random.uniform(.85, 1.1)), outline=mul(INK, 1.7), width=2)
furrow = np.array(earth((128, 88, 58), .4)).astype(float); y = np.arange(S)[:, None, None]
furrow[..., :3] *= .84 + .26 * np.sin(y / S * 2 * math.pi * 3 + .25 * np.sin(np.arange(S)[None, :, None] / S * 2 * math.pi * 4)); furrow = Image.fromarray(np.clip(furrow, 0, 255).astype('uint8'))

crops = Image.new('RGBA', (S, S))
class Cell:
    def __init__(s, x, y, w, h): s.x, s.y, s.w, s.h = x, y, w, h; s.im = Image.new('RGBA', (w * Q, h * Q)); s.d = ImageDraw.Draw(s.im)
    def poly(s, p, c, o=INK, t=1.8):
        p = [(a * Q, b * Q) for a, b in p]; s.d.polygon(p, fill=c)
        if o: s.d.line(p + [p[0], p[1]], fill=o, width=int(t * Q), joint='curve')
    def rect(s, x0, y0, x1, y1, c, o=INK, t=1.8): s.poly([(x0, y0), (x1, y0), (x1, y1), (x0, y1)], c, o, t)
    def line(s, p, c, t): s.d.line([(a * Q, b * Q) for a, b in p], fill=c, width=max(1, int(t * Q)), joint='curve')
    def disc(s, x, y, r, c, o=INK, t=1.6, k=1.0): s.d.ellipse([(x - r) * Q, (y - r * k) * Q, (x + r) * Q, (y + r * k) * Q], fill=c, outline=o, width=int(t * Q))
    def timber(s, a, b, w, c):
        dx, dy = b[0] - a[0], b[1] - a[1]; L = math.hypot(dx, dy); nx, ny = -dy / L * w / 2, dx / L * w / 2
        s.poly([(a[0] + nx, a[1] + ny), (b[0] + nx, b[1] + ny), (b[0] - nx, b[1] - ny), (a[0] - nx, a[1] - ny)], c); s.line([(a[0] - nx * .4, a[1] - ny * .4), (b[0] - nx * .4, b[1] - ny * .4)], mul(c, 1.18), 1.4)
    def blade(s, x, y, lean, h, w, c):      # a curved leaf
        L = [(x + lean * t * t, y - h * t) for t in (0, .35, .7, 1)]; W = [w * .6, w, w * .7, 0]
        s.poly([(a - q, b) for (a, b), q in zip(L, W)] + [(a + q, b) for (a, b), q in list(zip(L, W))[::-1]], c, mul(INK, 1.2), 1.1)
    def leafy(s, x0, y0, x1, y1, n, base, r0=5, r1=9):
        pts = [(random.uniform(x0, x1), random.uniform(y0, y1)) for _ in range(n)]
        for (x, y) in pts: s.disc(x, y, random.uniform(r0, r1) + 1.5, mul(INK, 1.1), None)
        for i, (x, y) in enumerate(pts): s.disc(x, y, random.uniform(r0, r1), mul(base, random.uniform(.8, 1.22)), None, k=.8)
        for (x, y) in pts[::2]: s.line([(x - 3, y - 2), (x + 2, y - 4)], mul(base, 1.4), 1.3)
    def done(s): crops.paste(s.im.resize((s.w, s.h), Image.LANCZOS), (s.x, s.y))
WOOD = (139, 97, 62); PLASTER = (228, 214, 180); STONE = (186, 174, 152); GREEN = (104, 148, 62); GOLDEN = (206, 176, 70)

c = Cell(0, 0, 256, 64)             # rice, eight tufts
for i in range(8):
    for k, (l, h) in enumerate([(-11, 40), (11, 42), (-5, 54), (6, 56), (0, 60)]): c.blade(16 + i * 32, 64, l, h * random.uniform(.88, 1), 2.6, mul(GOLDEN if (k + i) % 3 == 0 else (128, 164, 66), random.uniform(.92, 1.12)))
c.done()
c = Cell(256, 0, 256, 128)          # corn, six plants
for i in range(6):
    x = 22 + i * 42; c.line([(x, 128), (x, 26)], INK, 6); c.line([(x, 128), (x, 26)], (122, 158, 70), 3.4)
    for y, s in [(104, 1), (90, -1), (72, 1), (56, -1), (42, 1)]:
        c.poly([(x, y), (x + s * 11, y - 15), (x + s * 21, y - 4), (x + s * 11, y - 8)], mul(GREEN, random.uniform(.9, 1.2)), INK, 1.2)
    c.poly([(x + 3, 66), (x + 9, 48), (x + 13, 52), (x + 9, 70)], (238, 190, 62), INK, 1.2)
    for l in (-7, 0, 7): c.blade(x, 30, l, 27, 2, GOLDEN)
c.done()
c = Cell(0, 64, 256, 64)            # root crops, five plants
for i in range(5):
    x = 26 + i * 51; c.disc(x, 58, 11, (226, 116, 44) if i % 2 else (176, 52, 112), INK, 1.6)
    for l, h in [(-20, 36), (20, 36), (-9, 48), (10, 48), (0, 52)]: c.blade(x, 50, l, h, 5, mul(GREEN, random.uniform(.88, 1.2)))
c.done()
c = Cell(0, 128, 256, 96)           # vines on wires
for x in (4, 128, 252): c.timber((x, 6), (x, 96), 8, WOOD)
for i in range(6): x = 24 + i * 42; c.line([(x, 96), (x + 4, 78), (x - 2, 60)], INK, 5); c.line([(x, 96), (x + 4, 78), (x - 2, 60)], (116, 80, 52), 2.6)
c.leafy(8, 14, 248, 52, 95, (112, 156, 62), 6, 10)
for i in range(9):
    x, y = 18 + i * 27.5, 50 + 6 * (i % 2)
    for a, b in [(-5, 0), (5, 0), (0, 1), (-3, 7), (3, 7), (0, 14)]: c.disc(x + a, y + b, 4.8, mul((98, 62, 142), random.uniform(.85, 1.25)), INK, 1)
c.done()
c = Cell(256, 128, 256, 96)         # berry bushes
c.leafy(9, 14, 247, 92, 170, (74, 124, 54), 6, 11)
for _ in range(58): x, y = random.uniform(10, 246), random.uniform(16, 88); c.disc(x, y, 4.6, mul((206, 44, 40), random.uniform(.85, 1.15)), INK, 1); c.disc(x - 1.4, y - 1.6, 1.2, (250, 170, 150), None)
c.done()
c = Cell(0, 224, 256, 64)           # crooked pole fence
for y in (22, 45): c.line([(0, y), (40, y - 5), (90, y + 3), (150, y - 4), (210, y + 4), (256, y)], INK, 9); c.line([(0, y), (40, y - 5), (90, y + 3), (150, y - 4), (210, y + 4), (256, y)], WOOD, 5.4)
for x in (6, 86, 168, 250): c.timber((x, 4), (x + 1, 64), 10, mul(WOOD, .95)); c.line([(x - 5, 20), (x + 5, 25)], (199, 168, 115), 2.5)
c.done()
c = Cell(256, 224, 256, 64)         # rail fence
for y in (18, 40): c.timber((0, y), (256, y), 9, WOOD)
for x in (6, 87, 169, 250): c.timber((x, 3), (x, 64), 12, mul(WOOD, .92))
c.done()
c = Cell(0, 288, 256, 64)           # iron fence on a low wall, with stone posts
for i in range(1, 24):
    if i % 12: x = i * 10.67; c.line([(x, 8), (x, 50)], (52, 52, 58), 3); c.poly([(x - 3, 10), (x, 2), (x + 3, 10)], (52, 52, 58), None)
for y in (16, 42): c.line([(0, y), (256, y)], (52, 52, 58), 3.4)
c.rect(-3, 49, 259, 66, STONE)
for x in (0, 128, 256): c.rect(x - 11, 4, x + 11, 66, mul(STONE, 1.04)); c.rect(x - 13, 2, x + 13, 11, mul(STONE, 1.12))
c.done()
c = Cell(256, 288, 192, 128)        # timbered gable, to be cut to a triangle
c.rect(0, 0, 192, 128, PLASTER)
for a, b in [((96, 0), (96, 128)), ((96, 60), (30, 122)), ((96, 60), (162, 122)), ((48, 80), (144, 80))]: c.timber(a, b, 9, WOOD)
c.timber((0, 122), (192, 122), 13, WOOD); c.timber((-2, 128), (96, -2), 15, mul(WOOD, .9)); c.timber((194, 128), (96, -2), 15, mul(WOOD, .9)); c.done()
c = Cell(448, 288, 64, 64)          # shuttered window
c.rect(14, 6, 50, 56, (58, 66, 76)); c.timber((32, 6), (32, 56), 3.5, WOOD); c.timber((14, 30), (50, 30), 3.5, WOOD); c.rect(1, 5, 14, 58, WOOD); c.rect(50, 5, 63, 58, WOOD); c.rect(10, 54, 54, 62, mul(WOOD, 1.1)); c.done()
c = Cell(0, 352, 128, 128)          # water wheel from the side
for i in range(8): a = math.pi * i / 4; c.line([(64, 64), (64 + 56 * math.cos(a), 64 + 56 * math.sin(a))], INK, 9); c.line([(64, 64), (64 + 56 * math.cos(a), 64 + 56 * math.sin(a))], WOOD, 5.6)
for r, w in ((58, 11), (34, 8)): c.disc(64, 64, r + 4, None, INK, w + 3); c.disc(64, 64, r + 2.4, None, WOOD, w)
c.disc(64, 64, 10, mul(WOOD, .8)); c.done()
c = Cell(128, 352, 64, 64); c.rect(0, 0, 64, 64, (166, 122, 78)); c.timber((6, 6), (58, 58), 10, WOOD)      # crate
for a, b in [((0, 5), (64, 5)), ((0, 59), (64, 59)), ((5, 0), (5, 64)), ((59, 0), (59, 64))]: c.timber(a, b, 10, WOOD)
c.done()
c = Cell(192, 352, 64, 64)          # cabbage from above
for r, f in ((29, .8), (22, 1.0), (15, 1.2), (8, 1.36)):
    for i in range(7): a = i * .9 + r; c.disc(32 + r * .42 * math.cos(a), 32 + r * .42 * math.sin(a), r * .56, mul((112, 164, 92), f), mul(INK, 1.6), 1)
c.done()
c = Cell(128, 416, 128, 96)         # arcade: two arches with a dark passage
c.rect(-3, -3, 131, 99, STONE)
for x0 in (34, 94): c.poly([(x0 - 24, 97)] + [(x0 - 24 * math.cos(math.pi * i / 12), 40 - 26 * math.sin(math.pi * i / 12)) for i in range(13)] + [(x0 + 24, 97)], (70, 56, 48), INK, 2.5)
for x0 in (4, 64, 124): c.rect(x0 - 8, 38, x0 + 8, 46, mul(STONE, 1.1))
c.done()
c = Cell(256, 416, 192, 96)         # stone ground floor with a cart door and a window
c.rect(-3, -3, 195, 99, mul(STONE, 1.08), None)
for i in range(26): x, y = random.uniform(0, 176), random.uniform(2, 86); c.rect(x, y, x + 15, y + 8, mul(STONE, random.uniform(.88, 1.02)), mul(STONE, .7), 1)
c.poly([(28, 97)] + [(66 - 38 * math.cos(math.pi * i / 12), 50 - 36 * math.sin(math.pi * i / 12)) for i in range(13)] + [(104, 97)], mul(STONE, .9), INK, 2)
c.poly([(35, 97)] + [(66 - 31 * math.cos(math.pi * i / 12), 52 - 30 * math.sin(math.pi * i / 12)) for i in range(13)] + [(97, 97)], (142, 92, 54), INK, 2.4); c.line([(66, 22), (66, 97)], INK, 2)
for y in (48, 78): c.line([(37, y), (95, y)], (84, 84, 90), 4)
c.rect(130, 34, 166, 74, (58, 66, 76)); c.timber((148, 34), (148, 74), 4, WOOD); c.timber((126, 32), (170, 32), 7, WOOD); c.timber((126, 76), (170, 76), 7, WOOD); c.done()

a = np.array(crops).astype(float); rgb = a[..., :3]; known = a[..., 3] > 128
for _ in range(24):
    acc = np.zeros_like(rgb); k_ = np.zeros(known.shape)
    for ax, s in ((0, 1), (0, -1), (1, 1), (1, -1)): k = np.roll(known, s, ax); acc += np.roll(rgb, s, ax) * k[..., None]; k_ += k
    new = ~known & (k_ > 0); rgb[new] = acc[new] / k_[new][:, None]; known |= new
crops = Image.fromarray(a.astype('uint8'))
old = Image.open(SHEET).convert('RGBA'); sheet = Image.new('RGBA', (5 * S, 5 * S), 'white'); sheet.paste(old, (0, 0))
for i, l in enumerate((soil, furrow, crops)): sheet.paste(l, (i * S, 4 * S))
sheet.save(SHEET)
if __name__ == '__main__':
    import sys
    if len(sys.argv) > 1: b = Image.new('RGBA', (S, S), (120, 160, 200, 255)); b.alpha_composite(crops); o = Image.new('RGBA', (1536, 1024)); o.paste(b.resize((1024, 1024)), (0, 0)); o.paste(soil, (1024, 0)); o.paste(furrow, (1024, 512)); o.save(sys.argv[1])
