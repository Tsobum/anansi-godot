# Pen and brush of the guild and casino layers: beams, plaster, panes, arches, shingles on one page of 512 x 512, and how the page goes
# into the shared sheet.
import os, math, random, sys
import numpy as np
from PIL import Image, ImageDraw
HERE = os.path.dirname(os.path.abspath(__file__)); SHEET = HERE + '/../../../assets/buildings/surfaces.png'
S, Q = 512, 4; INK = (54, 38, 32); random.seed(451)
WOOD = (124, 84, 60); PALE = (158, 122, 86); STONE = (178, 172, 154); PLASTER = (230, 216, 186); GLASS = (92, 104, 112); NIGHT = (44, 38, 42); IRON = (74, 74, 80); LEAF = [(98, 118, 58), (120, 136, 66), (80, 102, 52), (138, 144, 78)]
def mul(c, f): return tuple(max(0, min(255, int(v * f))) for v in c[:3])
def ran(a, b): return random.uniform(a, b)
class Cell:
    def __init__(s, x, y, w, h, back=None):
        s.x, s.y, s.w, s.h = x, y, w, h; s.im = Image.new('RGBA', (w * Q, h * Q), back + (255,) if back else (0, 0, 0, 0)); s.d = ImageDraw.Draw(s.im)
    def poly(s, p, c, o=INK, t=1.3):
        p = [(a * Q, b * Q) for a, b in p]
        if c: s.d.polygon(p, fill=c)
        if o: s.d.line(p + [p[0], p[1]], fill=o, width=int(t * Q), joint='curve')
    def rect(s, x0, y0, x1, y1, c, o=INK, t=1.3): s.poly([(x0, y0), (x1, y0), (x1, y1), (x0, y1)], c, o, t)
    def line(s, p, c, t): s.d.line([(a * Q, b * Q) for a, b in p], fill=c, width=max(1, int(t * Q)), joint='curve')
    def disc(s, x, y, r, c, o=None, t=1): s.d.ellipse([(x - r) * Q, (y - r) * Q, (x + r) * Q, (y + r) * Q], fill=c, outline=o, width=int(t * Q))
    def clip(s, p, draw):      # what `draw` paints, only inside p
        m = Image.new('L', s.im.size); ImageDraw.Draw(m).polygon([(a * Q, b * Q) for a, b in p], fill=255); o = Cell(0, 0, s.w, s.h); o.im = s.im.copy(); o.d = ImageDraw.Draw(o.im); draw(o); s.im.paste(o.im, (0, 0), m); s.d = ImageDraw.Draw(s.im)
    def done(s): page.paste(s.im.resize((s.w, s.h), Image.LANCZOS), (s.x, s.y))
page = Image.new('RGBA', (S, S))

def beam(c, x0, y0, x1, y1, t, col=WOOD):
    n = math.hypot(x1 - x0, y1 - y0); dx, dy = -(y1 - y0) / n * t / 2, (x1 - x0) / n * t / 2; g = mul(col, ran(.92, 1.1))
    c.poly([(x0 + dx, y0 + dy), (x1 + dx, y1 + dy), (x1 - dx, y1 - dy), (x0 - dx, y0 - dy)], g)
    for k in (-.22, .2): c.line([(x0 + dx * k * 2, y0 + dy * k * 2), (x1 + dx * k * 2, y1 + dy * k * 2)], mul(g, .8), .6)
def board(c, x0, y0, x1, y1, t=5): beam(c, x0, y0, x1, y1, t, PALE); [c.disc(x0 + (x1 - x0) * k, y0 + (y1 - y0) * k, .8, INK) for k in (.08, .92)]
def curve(c, x0, y0, x1, y1, bx, by, t):      # bent brace
    p = [((1 - k) ** 2 * x0 + 2 * k * (1 - k) * bx + k * k * x1, (1 - k) ** 2 * y0 + 2 * k * (1 - k) * by + k * k * y1) for k in [i / 10 for i in range(11)]]; c.line(p, INK, t + 2.4); c.line(p, mul(WOOD, 1.04), t)
def plaster(c, x0=0, y0=0, x1=None, y1=None):
    x1, y1 = x1 or c.w, y1 or c.h; c.rect(x0, y0, x1, y1, PLASTER, None)
    for _ in range(int((x1 - x0) * (y1 - y0) / 130)):
        x, y, r = ran(x0, x1), ran(y0, y1), ran(3, 9); c.d.ellipse([(x - r) * Q, (y - r * .6) * Q, (x + r) * Q, (y + r * .6) * Q], fill=mul(PLASTER, ran(.90, 1.04)))
    for _ in range(int((x1 - x0) * (y1 - y0) / 900)):      # damp and cracks
        x, y = ran(x0, x1), ran(y0, y1 - 12); c.line([(x, y), (x + ran(-1, 1), y + ran(5, 14))], (204, 184, 148), ran(1, 2.4)); p = [(x, y)]
        for _ in range(5): p.append((p[-1][0] + ran(-3.4, 3.4), p[-1][1] + ran(1.5, 5)))
        c.line(p, (132, 108, 84), .8)
def lattice(c, x0, y0, x1, y1, step=5):
    for k in range(-40, 80):
        c.line([(x0 + k * step, y0), (x0 + k * step + (y1 - y0), y1)], mul(GLASS, .58), .55); c.line([(x0 + k * step, y1), (x0 + k * step + (y1 - y0), y0)], mul(GLASS, .58), .55)
def pane(c, x0, y0, x1, y1, bars=2):
    c.rect(x0 - 2.6, y0 - 2.6, x1 + 2.6, y1 + 2.6, WOOD)
    def glass(o): o.rect(x0, y0, x1, y1, GLASS, None); o.poly([(x0, y1), (x1, y0), (x1, y0 + 8), (x0 + 6, y1)], mul(GLASS, 1.3), None); lattice(o, x0, y0, x1, y1)
    c.clip([(x0, y0), (x1, y0), (x1, y1), (x0, y1)], glass); c.rect(x0, y0, x1, y1, None, INK, 1)
    for i in range(1, bars): x = x0 + (x1 - x0) * i / bars; beam(c, x, y0, x, y1, 2.2)
    c.rect(x0 - 4, y1 + 1.6, x1 + 4, y1 + 4.6, mul(WOOD, 1.1), INK, 1)
def ogive(cx, w, y0, y1, n=7):      # pointed arch: from the lower left up, over and down
    l = [(cx + w / 2 - w * math.cos(math.pi / 3 * i / n), y0 + w * .866 - w * math.sin(math.pi / 3 * i / n)) for i in range(n + 1)]; return [(cx - w / 2, y1)] + l + [(2 * cx - x, y) for x, y in l[::-1]] + [(cx + w / 2, y1)]
def gothic(c, cx, w, y0, y1, boards=3, rim=3.2):
    c.poly(ogive(cx, w + rim * 2, y0 - rim * 1.3, y1), mul(WOOD, 1.08)); p = ogive(cx, w, y0, y1)
    def glass(o): o.rect(cx - w, y0 - 5, cx + w, y1, mul(GLASS, .82), None); lattice(o, cx - w, y0 - 5, cx + w, y1, 4.4)
    c.clip(p, glass); c.poly(p, None, INK, 1)
    if w > 14:
        beam(c, cx, y0 + w * .5, cx, y1, 1.8); [c.line([(cx + s * w * .25 + w * .25 * math.cos(math.pi * k / 8), y0 + w * .92 - w * .3 * math.sin(math.pi * k / 8)) for k in range(9)], WOOD, 1.8) for s in (-1, 1)]
    for i in range(boards):
        y = y0 + w * .6 + (y1 - y0 - w * .7) * (i + .5) / max(1, boards); s = ran(1.5, 5) * random.choice((-1, 1)); board(c, cx - w / 2 - 3.4, y + s, cx + w / 2 + 3.4, y - s, 4.4 if w > 14 else 3.4)
def round_(cx, w, y0, y1, n=12): return [(cx - w / 2, y1)] + [(cx - w / 2 * math.cos(math.pi * k / n), y0 + w / 2 - w / 2 * math.sin(math.pi * k / n)) for k in range(n + 1)] + [(cx + w / 2, y1)]
def stone_arch(c, cx, w, y0, y1, rim, stones=9):      # ring and jambs of cut stone; the opening is painted afterwards
    c.poly(round_(cx, w + 2 * rim, y0 - rim, y1), STONE); a0, b0 = w / 2, w / 2 + rim; cy = y0 + w / 2
    for k in range(stones):
        a, b = math.pi * k / stones, math.pi * (k + 1) / stones; c.poly([(cx - r * math.cos(t), cy - r * math.sin(t)) for r, t in ((a0, a), (b0, a), (b0, (a + b) / 2), (b0, b), (a0, b))], mul(STONE, ran(.92, 1.14)), INK, .9)
    y = cy
    while y < y1 - 2:
        e = min(y1, y + ran(7, 10))
        for s in (-1, 1): c.rect(*sorted((cx + s * a0, cx + s * b0))[:1], y, max(cx + s * a0, cx + s * b0), e, mul(STONE, ran(.92, 1.14)), INK, .9)
        y = e
def shingles(x, y, w, h, base, rows, per, moss, holes):
    c = Cell(x, y, w, h, mul(base, .42)); rh = h / rows; sw = w / per
    for r in range(rows):
        off = sw * (.5 if r % 2 else 0)
        for i in range(-1, per + 1):
            random.seed(r * 97 + (i % per) * 7 + x); g = mul(base, ran(.74, 1.24)); x0 = i * sw + off; low = ran(-1.2, .4) if r < rows - 1 else -.4
            c.poly([(x0 + .5, r * rh), (x0 + sw - .5, r * rh), (x0 + sw - .7, (r + 1) * rh + low), (x0 + .7, (r + 1) * rh + low)], g, mul(base, .34), .7); c.line([(x0 + 1.4, (r + 1) * rh + low - 1), (x0 + sw - 1.4, (r + 1) * rh + low - 1)], mul(g, 1.22), .7)
            if random.random() < .5: q = x0 + ran(2, sw - 2); c.line([(q, r * rh + 1), (q, (r + 1) * rh - 2)], mul(g, .76), .5)
    random.seed(x + 5)
    for _ in range(moss):
        mx, my = ran(14, w - 14), ran(12, h - 12)
        for _ in range(46): a, k = ran(0, 6.28), random.random(); g = mul(random.choice(LEAF), ran(.8, 1.0)); px, py = mx + 13 * k * math.cos(a), my + 7 * k * math.sin(a); c.disc(px, py, ran(.8, 1.8), g)
    c.done()

def finish(row, col=0):      # colour runs on under the see-through parts, then the page goes to its place in the sheet
    a = np.array(page).astype(float); rgb = a[..., :3]; known = a[..., 3] > 128
    for _ in range(24):      # colour runs on under the see-through parts
        acc = np.zeros_like(rgb); n = np.zeros(known.shape)
        for ax, s in ((0, 1), (0, -1), (1, 1), (1, -1)): k = np.roll(known, s, ax); acc += np.roll(rgb, s, ax) * k[..., None]; n += k
        new = ~known & (n > 0); rgb[new] = acc[new] / n[new][:, None]; known |= new
    sheet = Image.open(SHEET).convert('RGBA')
    high = max(10, row + 1) * S
    if sheet.height < high: tall = Image.new('RGBA', (5 * S, high), (255, 255, 255, 0)); tall.paste(sheet, (0, 0)); sheet = tall
    sheet.paste(Image.fromarray(a.astype('uint8')), (col * S, row * S)); sheet.save(SHEET)
    if len(sys.argv) > 1: o = Image.new('RGBA', (S, S), (120, 160, 90, 255)); o.alpha_composite(page); o.convert('RGB').resize((1024, 1024), Image.LANCZOS).save(sys.argv[1])
