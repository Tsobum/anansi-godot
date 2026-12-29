# Draws the surface layer "extras" (thatch, timber walls, ladder, banner, shields...) and puts it in the free slot 19
# of the shared sheet. All other layers stay as they are.   python3 tools/make_tower_layer.py
# Cell positions match the Rect2 constants in kit/tower_parts.gd. Needs Pillow + numpy.
import os, math, random
import numpy as np
from PIL import Image, ImageDraw
HERE = os.path.dirname(os.path.abspath(__file__)); SHEET = HERE + '/../../../assets/buildings/surfaces.png'
S, Q = 512, 4
INK = (44, 28, 20)
random.seed(8)
layer = Image.new('RGBA', (S, S))

def mul(c, f): return tuple(max(0, min(255, int(v * f))) for v in c[:3])
class Cell:
    def __init__(s, x, y, w, h): s.x, s.y, s.w, s.h = x, y, w, h; s.im = Image.new('RGBA', (w * Q, h * Q)); s.d = ImageDraw.Draw(s.im)
    def poly(s, p, c, o=None, t=2):
        p = [(a * Q, b * Q) for a, b in p]; s.d.polygon(p, fill=c)
        if o: s.d.line(p + [p[0], p[1]], fill=o, width=int(t * Q), joint='curve')
    def rect(s, x0, y0, x1, y1, c, o=INK, t=2): s.poly([(x0, y0), (x1, y0), (x1, y1), (x0, y1)], c, o, t)
    def line(s, p, c, t): s.d.line([(a * Q, b * Q) for a, b in p], fill=c, width=max(1, int(t * Q)), joint='curve')
    def disc(s, x, y, r, c, o=None, t=2): s.d.ellipse([(x - r) * Q, (y - r) * Q, (x + r) * Q, (y + r) * Q], fill=c, outline=o, width=int(t * Q))
    def timber(s, a, b, w, c):      # a beam with ink edges and a light side
        dx, dy = b[0] - a[0], b[1] - a[1]; L = math.hypot(dx, dy); nx, ny = -dy / L * w / 2, dx / L * w / 2
        s.poly([(a[0] + nx, a[1] + ny), (b[0] + nx, b[1] + ny), (b[0] - nx, b[1] - ny), (a[0] - nx, a[1] - ny)], c, INK, 2)
        s.line([(a[0] - nx * .4, a[1] - ny * .4), (b[0] - nx * .4, b[1] - ny * .4)], mul(c, 1.18), 1.6)
    def done(s): layer.paste(s.im.resize((s.w, s.h), Image.LANCZOS), (s.x, s.y))

WOOD = (139, 97, 62); PLASTER = (228, 214, 180); STONE = (186, 174, 152); STRAW = (214, 178, 98); IRON = (120, 126, 134)

# Thatch: one roof side, ridge at the top, ragged eave at the bottom
c = Cell(0, 0, 320, 192); x = 0; edge = [(0, 0)]
while x < 320: edge += [(x, 160 + random.uniform(-4, 8)), (x + 6, 176 + random.uniform(-6, 14))]; x += 12
edge += [(320, 165), (320, 0)]; c.poly(edge, STRAW)
for row in range(9):
    y = row * 20
    for i in range(80):
        x = i * 4 + random.uniform(-2, 2); l = random.uniform(12, 26); f = random.choice([.8, .88, .95, 1.06, 1.14])
        c.line([(x, y), (x + random.uniform(-2, 2), y + l)], mul(STRAW, f), random.uniform(1.2, 2.6))
    if row:
        for i in range(27):
            x = i * 12 + random.uniform(-3, 3); c.line([(x, y - 3), (x + 5, y + random.uniform(1, 6))], mul(STRAW, .6), 1.6)
a = np.array(c.im); m = Image.new('L', c.im.size); ImageDraw.Draw(m).polygon([(p * Q, q * Q) for p, q in edge], fill=255); a[..., 3] = np.minimum(a[..., 3], np.array(m)); c.im = Image.fromarray(a); c.d = ImageDraw.Draw(c.im)
c.line(edge[1:-1], INK, 2.4); c.done()

# Half-timbered walls: 0 window with shutters, 1 open doorway
for k in range(2):
    c = Cell(320, 128 * k, 192, 128); c.rect(0, 0, 192, 128, PLASTER)
    for i in range(14): x, y = random.uniform(5, 180), random.uniform(10, 118); c.line([(x, y), (x + random.uniform(-6, 6), y + random.uniform(4, 9))], mul(PLASTER, .8), 1.2)
    for p, q in [((20, 14), (52, 60)), ((52, 68), (20, 114)), ((172, 14), (140, 60)), ((140, 68), (172, 114))]: c.timber(p, q, 9, WOOD)
    c.timber((8, 64), (60, 64), 9, WOOD); c.timber((132, 64), (184, 64), 9, WOOD)
    if k == 0:
        c.timber((60, 84), (132, 84), 9, WOOD); c.timber((62, 88), (96, 120), 8, WOOD); c.timber((130, 88), (96, 120), 8, WOOD)
        c.rect(70, 24, 122, 78, (52, 38, 32)); c.timber((96, 24), (96, 78), 6, WOOD); c.timber((66, 22), (126, 22), 8, WOOD)
        for x0 in (50, 122): c.rect(x0, 26, x0 + 20, 80, mul(WOOD, .92)); c.line([(x0 + 3, 38), (x0 + 17, 38)], INK, 3); c.line([(x0 + 3, 66), (x0 + 17, 66)], INK, 3)
    else:
        c.rect(68, 20, 124, 128, (52, 38, 32)); c.poly([(70, 128), (84, 104), (122, 104), (122, 128)], mul(WOOD, .7)); c.rect(70, 24, 86, 126, mul(WOOD, .85)); c.timber((62, 18), (130, 18), 10, WOOD)
    for x0 in (62, 130): c.timber((x0, 6), (x0, 124), 9, mul(WOOD, .95))
    c.timber((0, 5), (192, 5), 10, WOOD); c.timber((0, 122), (192, 122), 12, WOOD)
    for x0 in (6, 186): c.timber((x0, 0), (x0, 128), 13, mul(WOOD, .9))
    c.done()

# Plank fence with uneven tops
c = Cell(0, 192, 320, 64); x = 0
while x < 319:
    w = min(random.uniform(17, 23), 320 - x); t = random.uniform(2, 16); f = random.uniform(.86, 1.12)
    c.rect(x, t, x + w, 70, mul((158, 116, 74), f)); c.line([(x + w * .4, t + 8), (x + w * .45, 58)], mul((158, 116, 74), f * .78), 1.4); c.line([(x + 3, t + 4), (x + 3, 62)], mul((158, 116, 74), f * 1.15), 1.6); x += w
c.done()

# Railing with crosses (four bays)
c = Cell(0, 256, 256, 64)
for i in range(4): x = i * 64; c.timber((x + 4, 56), (x + 60, 14), 7, WOOD); c.timber((x + 4, 14), (x + 60, 56), 7, WOOD)
c.timber((0, 58), (256, 58), 9, mul(WOOD, .9)); c.timber((0, 8), (256, 8), 12, mul(WOOD, 1.1))
for i in range(5): x = i * 63 + 2; c.timber((x, 0), (x, 64), 10, WOOD)
c.done()

# Banner: swallow-tailed pennant with a gold tower
c = Cell(256, 256, 256, 96); RED = (188, 58, 44); GOLD = (232, 184, 78)
wave = lambda u: 7 * math.sin(u * 7.0)
top = [(4 + 240 * i / 24, 10 + wave(i / 24) + 16 * i / 24) for i in range(25)]; bot = [(4 + 240 * i / 24, 84 + wave(i / 24) - 10 * i / 24) for i in range(25)]
shape = top + [(178, 52 + wave(.74))] + bot[::-1]; c.poly(shape, RED, GOLD, 9); c.line(shape + shape[:2], INK, 2.5)
for i in range(2): x = 96 + i * 40; c.poly([(x, 24 + wave(x / 240)), (x + 14, 25 + wave(x / 240)), (x + 5, 74 + wave(x / 240)), (x - 9, 74 + wave(x / 240))], mul(RED, .86))
c.poly([(32, 74), (32, 48), (27, 48), (27, 30), (35, 30), (35, 37), (41, 37), (41, 30), (49, 30), (49, 37), (55, 37), (55, 30), (63, 30), (63, 48), (58, 48), (58, 74)], GOLD, INK, 1.5); c.rect(41, 58, 49, 74, RED, INK, 1.5); c.done()

# Ladder
c = Cell(0, 320, 56, 192)
for i in range(9): c.timber((4, 13 + i * 21), (52, 10 + i * 21), 7, mul(WOOD, 1.12))
c.timber((9, 0), (9, 192), 9, WOOD); c.timber((47, 0), (47, 192), 9, WOOD); c.done()

# Arched door in cut stone
c = Cell(64, 320, 112, 128)
def arch(r, x0=56, y0=56): return [(x0 - r, 128)] + [(x0 - r * math.cos(math.pi * i / 16), y0 - r * math.sin(math.pi * i / 16)) for i in range(17)] + [(x0 + r, 128)]
c.poly(arch(54), STONE, INK, 2.5)
for i in range(1, 8): a = math.pi * i / 8; c.line([(56 - 38 * math.cos(a), 56 - 38 * math.sin(a)), (56 - 53 * math.cos(a), 56 - 53 * math.sin(a))], mul(INK, 1.6), 2)
for y in (56, 80, 104): c.line([(3, y), (18, y)], mul(INK, 1.6), 2); c.line([(94, y), (109, y)], mul(INK, 1.6), 2)
c.poly(arch(37), (150, 92, 52), INK, 3)
for x in (32, 44, 56, 68, 80): c.line([(x, 56 - math.sqrt(36 ** 2 - (x - 56) ** 2)), (x, 128)], INK, 1.6)
for y in (58, 104): c.rect(21, y, 91, y + 8, IRON, INK, 1.8)
c.disc(76, 86, 6, None, INK, 2.5); c.done()

# Arrow slit in cut stone
c = Cell(64, 448, 48, 64); c.rect(8, 2, 40, 62, STONE); c.rect(2, 2, 46, 13, mul(STONE, 1.08)); c.rect(2, 51, 46, 62, mul(STONE, 1.08)); c.rect(19, 13, 29, 51, (46, 34, 30)); c.done()

# Shields: round and pointed
c = Cell(176, 320, 64, 64); c.disc(32, 32, 30, IRON, INK, 2.5); c.d.pieslice([8 * Q, 8 * Q, 56 * Q, 56 * Q], 0, 90, fill=(184, 74, 56)); c.d.pieslice([8 * Q, 8 * Q, 56 * Q, 56 * Q], 180, 270, fill=(184, 74, 56))
c.d.pieslice([8 * Q, 8 * Q, 56 * Q, 56 * Q], 90, 180, fill=(214, 200, 172)); c.d.pieslice([8 * Q, 8 * Q, 56 * Q, 56 * Q], 270, 360, fill=(214, 200, 172))
c.disc(32, 32, 24, None, INK, 1.8); c.disc(32, 32, 8, (190, 194, 200), INK, 2); c.done()
c = Cell(240, 352, 64, 80); out = [(4, 4), (32, 8), (60, 4), (60, 38), (50, 60), (32, 77), (14, 60), (4, 38)]
c.poly(out, (188, 194, 202), INK, 2.5); c.poly([(12, 13), (32, 16), (32, 67), (19, 54), (12, 37)], (190, 66, 52)); c.poly([(32, 16), (52, 13), (52, 37), (45, 54), (32, 67)], (140, 152, 166)); c.poly([(32, 26), (40, 36), (32, 50), (24, 36)], GOLD, INK, 1.6); c.done()

# Gable of a wooden dormer with a window
c = Cell(304, 352, 80, 80); c.poly([(40, 1), (79, 34), (79, 79), (1, 79), (1, 34)], PLASTER, INK, 2)
c.timber((40, 4), (76, 35), 9, WOOD); c.timber((40, 4), (4, 35), 9, WOOD); c.timber((6, 34), (6, 79), 10, WOOD); c.timber((74, 34), (74, 79), 10, WOOD); c.rect(20, 34, 60, 74, (52, 38, 32)); c.timber((40, 34), (40, 74), 5, WOOD); c.timber((16, 34), (64, 34), 8, WOOD); c.timber((14, 75), (66, 75), 8, WOOD); c.done()

# Stone corbels with dark arches between them, for under a battlement
c = Cell(112, 448, 192, 64); c.rect(0, 0, 192, 64, (92, 66, 54), None); c.rect(-3, -3, 195, 14, STONE, INK, 2)
for i in range(7):
    x = i * 32; c.poly([(x - 8, 14), (x + 8, 14), (x + 7, 34), (x + 4, 52), (x - 4, 52), (x - 7, 34)], mul(STONE, .94), INK, 2)
    c.poly([(x + 8, 14), (x + 24, 14), (x + 24, 26), (x + 20, 19), (x + 16, 17), (x + 12, 19), (x + 8, 26)], mul(STONE, .84), INK, 1.4)
c.done()

# Barrel side
c = Cell(384, 352, 128, 80)
for i in range(8): c.rect(i * 16, 0, i * 16 + 16, 80, mul((158, 106, 62), random.uniform(.9, 1.12)), INK, 1.5)
for y in (8, 62): c.rect(-4, y, 132, y + 10, mul(IRON, .8), INK, 1.8)
c.done()

# Rubble: round field stones, repeats sideways every 208 px; the cell is meant to be laid once over a wall's height
c = Cell(304, 432, 208, 80); c.rect(0, 0, 208, 80, (112, 102, 90), None)
for r in range(5):
    x = -13 * (r % 2); 
    while x < 208 - 13 * (r % 2) - 1:
        w = 26; f = [1.0, 1.08, .92, 1.04, .96, 1.1, .9, 1.02][(int(x / 26) * 3 + r * 5) % 8]; b = mul((178, 167, 148), f)
        for o in (0, 208): c.poly([(o + x + 4, r * 16 + 1), (o + x + w - 3, r * 16 + 1.5), (o + x + w - 1, r * 16 + 8), (o + x + w - 4, r * 16 + 15), (o + x + 3, r * 16 + 14.5), (o + x + 1, r * 16 + 7)], b, mul(INK, 1.5), 1.2); c.line([(o + x + 5, r * 16 + 4), (o + x + w - 6, r * 16 + 4)], mul(b, 1.12), 1.5)
        x += w
c.done()

# Spread colour into the clear pixels, so that edges stay clean when the picture shrinks
a = np.array(layer).astype(float); rgb = a[..., :3]; known = a[..., 3] > 128
for _ in range(24):
    acc = np.zeros_like(rgb); n = np.zeros(known.shape)
    for ax, s in ((0, 1), (0, -1), (1, 1), (1, -1)): k = np.roll(known, s, ax); acc += np.roll(rgb, s, ax) * k[..., None]; n += k
    new = ~known & (n > 0); rgb[new] = acc[new] / n[new][:, None]; known |= new
layer = Image.fromarray(a.astype('uint8'))
sheet = Image.open(SHEET).convert('RGBA'); before = np.array(sheet); sheet.paste(layer, (4 * S, 3 * S)); after = np.array(sheet)
assert (before[:3 * S] == after[:3 * S]).all() and (before[:, :4 * S] == after[:, :4 * S]).all()
sheet.save(SHEET)
