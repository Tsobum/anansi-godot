# Draws foliage into the free lower part of layer 24: a patch of blossoms, a patch of maple leaves, a pine bough.
#   python3 tools/make_tree_cells.py, after make_bath_layers.py and before make_watercolour.py. Cells match kit/old_tree_parts.gd.
import os, math, random, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
SHEET = os.path.dirname(os.path.abspath(__file__)) + '/../../../assets/buildings/surfaces.png'; S, Q = 512, 4; random.seed(21)
INK = (72, 40, 34)
def mul(c, f): return tuple(max(0, min(255, int(v * f))) for v in c[:3])
def mix(a, b, t): return tuple(int(x + (y - x) * t) for x, y in zip(a, b))
def leaf(d, x, y, a, l, w, c, ink=INK, vein=True, t=3):      # pointed leaf from (x, y) in direction a
    ca, sa = math.cos(a), math.sin(a); P = lambda u, v: ((x + ca * u - sa * v) * Q, (y + sa * u + ca * v) * Q)
    p = [P(0, 0), P(l * .3, w * .8), P(l * .62, w * .72), P(l, 0), P(l * .62, -w * .72), P(l * .3, -w * .8)]
    d.polygon(p, fill=c); d.line(p + [p[0]], fill=ink, width=t, joint='curve')
    if vein: d.line([P(l * .1, 0), P(l * .85, 0)], fill=mul(c, .74), width=3)
def flower(d, x, y, r, tone):
    turn = random.uniform(0, 6)
    for k in range(6):
        a = turn + k * math.pi / 3; c = mix((250, 222, 214), (226, 138, 148), random.uniform(.05, .55)); c = mul(c, tone); leaf(d, x, y, a, r, r * .42, c, mul((176, 92, 98), tone), False, 4)
        d.line([(x * Q, y * Q), ((x + math.cos(a) * r * .5) * Q, (y + math.sin(a) * r * .5) * Q)], fill=mul((206, 96, 116), tone), width=5)
    for k in range(6): a = random.uniform(0, 6.3); q = random.uniform(1, r * .24); d.ellipse([(x + math.cos(a) * q - 1.1) * Q, (y + math.sin(a) * q - 1.1) * Q, (x + math.cos(a) * q + 1.1) * Q, (y + math.sin(a) * q + 1.1) * Q], fill=(206, 146, 62))
def ragged(n, r0, r1): return [((80 + math.cos(2 * math.pi * i / n) * (r1 if i % 2 else r0) * random.uniform(.94, 1.04)) * Q, (80 + math.sin(2 * math.pi * i / n) * (r1 if i % 2 else r0) * random.uniform(.94, 1.04)) * Q) for i in range(n)]

# Blossoms, seen from above: the middle of the picture is the top of a clump
b = Image.new('RGBA', (160 * Q, 160 * Q)); d = ImageDraw.Draw(b); d.polygon(ragged(44, 60, 68), fill=(128, 140, 84))
for _ in range(240):
    a, r = random.uniform(0, 6.3), 64 * math.sqrt(random.random()); x, y = 80 + math.cos(a) * r, 80 + math.sin(a) * r; q = random.uniform(3, 8)
    d.ellipse([(x - q) * Q, (y - q * .7) * Q, (x + q) * Q, (y + q * .7) * Q], fill=mul(random.choice([(236, 184, 178), (214, 150, 150), (150, 164, 96), (190, 186, 128), (112, 130, 78)]), 1.08 - r / 64 * .3))
for i in range(46): a = i * 2.4; r = 70 * math.sqrt((i + .5) / 46); leaf(d, 80 + math.cos(a) * r * .86, 80 + math.sin(a) * r * .86, a + random.uniform(-.9, .9), random.uniform(13, 18), 4.6, mul((126, 160, 74), random.uniform(.78, 1.16)))
for i in range(27): a = i * 2.39996 + .4; r = 63 * math.sqrt((i + .4) / 27); flower(d, 80 + math.cos(a) * r, 80 + math.sin(a) * r, random.uniform(10.5, 13.5), 1.06 - r / 63 * .16)

# Maple: leaves lie over each other from the rim to the middle, red outside, gold on top
m = Image.new('RGBA', (160 * Q, 160 * Q)); d = ImageDraw.Draw(m); d.polygon(ragged(50, 58, 66), fill=(134, 44, 32))
for ring in range(9):
    r = 62 - ring * 7.4; n = max(5, int(r * .62)); base = mix((172, 44, 34), (240, 164, 62), (ring / 8) ** .8)
    for i in range(n):
        a = 2 * math.pi * (i + random.uniform(-.3, .3) + ring * .5) / n; x, y = 80 + math.cos(a) * r, 80 + math.sin(a) * r; c = mix(base, random.choice([(206, 62, 40), (236, 138, 52), (150, 38, 36)]), random.uniform(0, .5))
        if ring < 3 and i % 3 == 0:
            for k in (-1.05, -.5, 0, .5, 1.05): leaf(d, x, y, a + k, 15 - abs(k) * 3, 3.8, c, (84, 26, 22), k == 0)
        else: leaf(d, x, y, a + random.uniform(-.4, .4), random.uniform(13, 18), 4.8, c, (92, 30, 22))

# Pine bough from above: stem from the left edge to the tip, side twigs full of needles
p = Image.new('RGBA', (192 * Q, 128 * Q)); d = ImageDraw.Draw(p)
def needles(x0, y0, a, l, w, dark):
    n = int(l * 1.0)
    for i in range(n):
        u = i / n; x, y = x0 + math.cos(a) * l * u, y0 + math.sin(a) * l * u; q = w * (1 - .45 * u) * random.uniform(.8, 1.1)
        for s in (-1, 1): e = a + s * random.uniform(.62, .95); leaf(d, x, y, e, q, 2.3, mul(random.choice([(86, 126, 66), (66, 108, 62), (112, 148, 76), (50, 88, 62)]), dark * random.uniform(.88, 1.12)), (30, 48, 36), False, 2)
    leaf(d, x0 + math.cos(a) * l * .95, y0 + math.sin(a) * l * .95, a, w * .8, 2.4, mul((112, 148, 76), dark), (30, 48, 36), False, 2)
    d.line([(x0 * Q, y0 * Q), ((x0 + math.cos(a) * l) * Q, (y0 + math.sin(a) * l) * Q)], fill=(116, 74, 50), width=6)
d.polygon([(8 * Q, 58 * Q), (60 * Q, 24 * Q), (120 * Q, 34 * Q), (176 * Q, 62 * Q), (120 * Q, 94 * Q), (60 * Q, 104 * Q), (8 * Q, 70 * Q)], fill=(42, 72, 52))
for u in (20, 48, 78, 108, 134):
    for s in (-1, 1): needles(u, 64, s * random.uniform(.72, .9), 62 - u * .30, 15, .9)
needles(4, 64, 0, 170, 17, 1.08)

sheet = Image.open(SHEET).convert('RGBA'); X, Y = 4 * S, 4 * S
sheet.paste(Image.new('RGBA', (512, 160)), (X, Y + 352))
def put(im, x, y, w, h): sheet.paste(im.resize((w, h), Image.LANCZOS), (X + x, Y + y))
put(b, 0, 352, 160, 160); put(m, 160, 352, 160, 160); put(p, 320, 352, 192, 128)
# spread colour into clear pixels
box = (X, Y + 352, X + 512, Y + 512); a = np.array(sheet.crop(box)).astype(float); rgb = a[..., :3]; known = a[..., 3] > 128
for _ in range(24):
    acc = np.zeros_like(rgb); n = np.zeros(known.shape)
    for ax, s in ((0, 1), (0, -1), (1, 1), (1, -1)): k = np.roll(known, s, ax); acc += np.roll(rgb, s, ax) * k[..., None]; n += k
    new = ~known & (n > 0); rgb[new] = acc[new] / n[new][:, None]; known |= new
sheet.paste(Image.fromarray(a.astype('uint8')), box[:2]); sheet.save(SHEET)
if len(sys.argv) > 1: c = sheet.crop(box); o = Image.new('RGBA', c.size, (170, 190, 150, 255)); o.alpha_composite(c); o.convert('RGB').resize((1536, 480)).save(sys.argv[1])
