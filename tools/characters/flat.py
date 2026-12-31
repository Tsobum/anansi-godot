# For heroes painted from a picture drawn on template/hero_template.png (front on the left, back on the right): cuts the patches into one sheet, and lays paint on from the front and the back.
import math
import numpy as np
import paint, plate_hero as H
from rig import V
from plate_hero import put, ring, cell
N = 1024; DOT, FEET, MID = 95.68, 1591, {'f': 645, 'b': 603}     # dots to a unit, the ground, the middle of each half of the picture (1248 x 1664)
FLAT, INNER, CELL = {}, {}, {}


def setup(flat, cut, made, inner, helpers, also):
    """flat: patch -> picture, box in the picture, size in the sheet. cut: patch -> picture, corners top left, top right, bottom right, bottom left, size. made: patch -> size. inner: patches that keep off their rim: middle, share. helpers: cut, but not kept in the sheet. also: names plate_hero.py asks for."""
    global FLAT, INNER, CELL
    FLAT, INNER = flat, inner; CELL = places({**{k: v[2] for k, v in flat.items()}, **{k: v[2] for k, v in cut.items() if k not in helpers}, **made}); H.CELL = {**CELL, **{k: CELL[v] for k, v in also.items()}}


def places(size):
    """Every patch gets its place in the sheet, the tall ones first."""
    out, free = {}, [(0, 0, N, N)]
    for k, (w, h) in sorted(size.items(), key=lambda q: (-q[1][1], -q[1][0])):
        f = min((r for r in free if r[2] >= w and r[3] >= h), key=lambda r: (r[3] - h, r[2] - w)); free.remove(f); x, y, fw, fh = f; out[k] = (x, y, w, h)
        free += [(x + w, y, fw - w, h), (x, y + h, fw, fh - h)]
    return out


# ---------------------------------------------------------------- paint
def pictures(path, loose=0):
    """f, b: the picture, and the picture with the white round the figure and its outer ink line filled with the paint beside them. fh, bh: the same for the hair down to `loose`, without loose strands."""
    from PIL import Image, ImageDraw, ImageFilter
    both = Image.open(path).convert('RGB').resize((2496, 1664), Image.LANCZOS); pic = {}
    for n, x in (('f', 0), ('b', 1248)):
        c = both.crop((x, 0, x + 1248, 1664)); a = np.array(c); white = Image.fromarray(np.where(a.min(2) > 226, 255, 0).astype('uint8'))
        for q, jump in (('', 1), ('h', 11))[:2 if loose else 1]:
            m = white.filter(ImageFilter.MaxFilter(jump)) if jump > 1 else white.copy(); ImageDraw.floodfill(m, (4, 4), 128); fig = np.where(np.array(m) == 128, 0, 255).astype('uint8'); y = loose if q else 1664
            pic[n + q] = a[:y], np.array(paint.bleed(c.crop((0, 0, 1248, y)), Image.fromarray(fig[:y]).filter(ImageFilter.MinFilter(15)), 60 if q else 40))
    return pic


def straight(pic, cut):
    from PIL import Image
    return {k: Image.fromarray(pic[p][0]).transform((w * 2, h * 2), Image.QUAD, [*a, *d, *c, *b], Image.BICUBIC).resize((w, h), Image.LANCZOS) for k, (p, (a, b, c, d), (w, h)) in cut.items()}


def plain(a, areas, w=31, all_=False):
    """Takes thin dark marks, such as letters, out of the paint within the areas (corners in the picture). all_: the whole area gets even paint."""
    from PIL import Image, ImageDraw, ImageFilter
    im = Image.fromarray(a); f = Image.new('L', im.size); d = ImageDraw.Draw(f)
    for p in areas: d.polygon(p, fill=255)
    b = f.getbbox(); b = (b[0] - w, b[1] - w, b[2] + w, b[3] + w); q = im.crop(b); big = q.filter(ImageFilter.MedianFilter(w)); g = lambda i: np.array(i.convert('L')).astype(int)
    if all_: im.paste(big.filter(ImageFilter.GaussianBlur(4)), b[:2], f.crop(b).filter(ImageFilter.GaussianBlur(2))); return np.array(im)
    m = Image.fromarray(np.where((np.array(f.crop(b)) > 128) & (g(q) < g(big) - 9), 255, 0).astype('uint8')).filter(ImageFilter.MaxFilter(9)); m = Image.fromarray(np.minimum(np.array(m), np.array(f.crop(b)))); im.paste(paint.bleed(q, Image.fromarray(255 - np.array(m)), 24).filter(ImageFilter.GaussianBlur(1.5)), b[:2], m.filter(ImageFilter.GaussianBlur(1))); return np.array(im)


def sheet(cut, path):
    from PIL import Image
    s = Image.new('RGB', (N, N), (120, 110, 100))
    for k, (x, y, w, h) in CELL.items(): s.paste(cut[k], (x, y))
    s.save(path)


def mail(cloth, rings, shade=1.0):
    """Cloth turned into chain mail: rows of linked rings in steel grey, with the light and the folds of the cloth. cloth: a picture; rings: how many across and down."""
    from PIL import Image, ImageDraw, ImageFilter
    w, h = cloth.size; Q = 6; nx, ny = rings; dx, dy = w * Q / nx, h * Q / ny; o = Image.new('RGB', (w * Q, h * Q), (122, 118, 120)); d = ImageDraw.Draw(o); rs = np.random.RandomState(7); k = max(2, int(min(dx, dy) * .24))
    for j in range(-1, ny + 1):     # every other row lies on top, so that the rings link
        for i in range(-1, nx + 1):
            x, y = (i + .5 + .5 * (j % 2)) * dx, (j + .5) * dy; rx, ry = dx * .52, dy * .66; g = int(rs.randint(-10, 11)); box = lambda e: (x - rx + e, y - ry + e, x + rx - e, y + ry - e)
            d.ellipse(box(-Q * .35), outline=(84, 76, 76), width=k + int(Q * .7)); d.ellipse(box(0), outline=(184 + g, 182 + g, 180 + g), width=k); d.arc(box(0), 200, 300, fill=(232, 229, 223), width=k)
    a = np.array(o.resize((w, h), Image.LANCZOS)).astype(float); l = np.array(cloth.convert('L').filter(ImageFilter.GaussianBlur(5))).astype(float); return Image.fromarray(np.clip(a * np.clip(l / np.percentile(l, 80), .6, 1.08)[:, :, None] * shade, 0, 255).astype('uint8'))


# ---------------------------------------------------------------- shape
def seen(name, q):
    """Where a point lies on a patch seen straight on."""
    if name in INNER: c, k = INNER[name]; q = c + (np.asarray(q) - c) * k     # keeps off the rim of the hair
    p, (x0, y0, x1, y1), _ = FLAT[name]; return cell(name, (MID[p] + q[0] * DOT * (1 if p == 'f' else -1) - x0) / (x1 - x0), (FEET - q[1] * DOT - y0) / (y1 - y0))


def round_(surf, rows, front, back, angles, away, start=0.0, dark=0.0):
    """A shell seen from the front and the back: surf(a, row) gives its points; angle 0 is the front, 90 his left. Towards the sides the paint is spread, so that it doesn't smear."""
    def spread(a, r):
        s = 1 if a >= 0 else -1; a = abs(a); b = min(a, 180 - a); a0 = min(start(r) if callable(start) else start, 89) if a < 90 else 0; b = max(b, a0); k = math.sin(math.radians(a0)); x = k + (1 - k) * (.5 * (b - a0) / (90 - a0) + .5 * (math.sin(math.radians(b)) - k) / (1 - k)); b = math.degrees(math.asin(min(x, 1))); return s * (b if a < 90 else 180 - b)
    T, U = [], []
    for i in range(len(rows) - 1):
        for a, b in zip(angles, angles[1:]):
            n = front if abs(a + b) / 2 < 90 or abs(a + b) / 2 > 270 else back
            if n is None: continue
            c = [(k if k <= 180 else k - 360, rows[z]) for k, z in ((a, i), (b, i), (b, i + 1), (a, i + 1))]; q = [surf(*k) for k in c]; uv = [seen(n, surf(spread(*k), k[1])) for k in c]; T += [(q[0], q[1], q[2]), (q[0], q[2], q[3])]; U += [(uv[0], uv[1], uv[2]), (uv[0], uv[2], uv[3])]
    put(T, U, away, True, dark)


def laid(rows, name, away, smooth=True, dark=0.0, uv=None):
    """A grid of points with a patch laid on straight from the front or the back."""
    f = uv or (lambda q: seen(name, q)); T, U = [], []
    for A, B in zip(rows, rows[1:]):
        for j in range(len(A) - 1): q = [A[j], A[j + 1], B[j + 1], B[j]]; w = [f(k) for k in q]; T += [(q[0], q[1], q[2]), (q[0], q[2], q[3])]; U += [(w[0], w[1], w[2]), (w[0], w[2], w[3])]
    put(T, U, away, smooth, dark)


def el(a, rx, rz, y, sq=2.0): return ring((0, y, 0), rx, rz, a, a, 1, sq)[0]
KN = (0, 30, 60, 90, 120, 150, 180)
def at(a, *v): return float(np.interp(abs(a), KN, v))
def tri(x): return abs((x + 1) % 2 - 1)
def all_round(n): return list(np.linspace(-180, 180, n + 1))


def build(steps):
    out = {}
    for H.L, nm in enumerate(('near', 'raid', 'far')):
        H.parts = {}
        for f in steps: f()
        for p, m in H.parts.items():
            if m['p']: out[p + '_' + nm] = m
        print('STAT', nm, {p: len(m['p']) // 3 for p, m in H.parts.items()}, 'all', sum(len(m['p']) for m in H.parts.values()) // 3)
    return out
