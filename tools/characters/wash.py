# What the sheets of the later heroes have in common: cut the patches from the owner's picture, finish hair and cloth outside their drawn outlines, take the paper away.
import numpy as np
import flat, archer, forest_ranger_3


def cloth(rs, c, deep=.7):
    """The cloth of archer.py without its blue shade. deep: how dark its folds are."""
    l = archer.cloth(rs, c)[:, :, :2].sum(2) / (c[0] + c[1]); l = 1 + (l - l.mean()) * deep; return np.array(c) * l[:, :, None] + np.array((10, 2, -8)) * (l[:, :, None] - 1) * 2


def image(a):
    from PIL import Image
    return Image.fromarray(np.clip(a, 0, 255).astype('uint8'))


def blur(a, r):
    from PIL import ImageFilter
    return np.array(image(a).filter(ImageFilter.GaussianBlur(r))).astype(float)


def even(rs, c, w, h, k): q = blur(rs.rand(h, w) * 255, 5); return image(np.array(c) + (q - q.mean())[:, :, None] * k)
def metal(rs, c): return image(np.array(c) - np.array([74, 72, 56]) * np.abs(np.linspace(-1, 1, 16)[:, None, None] + .1) + 16 * rs.rand(1, 4, 1).repeat(8, 1))
def skin(rs): u = np.abs(np.linspace(-1, 1, 64))[None, :, None]; q = blur(rs.rand(48, 64) * 255, 5); return image(np.array([250, 220, 190]) * (1 - u ** 2) + np.array([226, 168, 134]) * u ** 2 + (q - q.mean())[:, :, None] * .5)


def within(o, a):
    from PIL import Image, ImageDraw
    f = Image.new('L', (a.shape[1], a.shape[0])); [ImageDraw.Draw(f).polygon(p, fill=255) for p in (o if isinstance(o[0], list) else [o])]; return f


def patches(path, FLAT, CUT, rs, hair, fills, paper=205, light=(), before=None, white=244):
    """hair: outline of the face, outline of the nape, colour of the hair, colour of its lines. fills: patch -> its outline and the colour outside it. light: cuts of white cloth, white: what is paper there. before: changes the picture first."""
    from PIL import Image, ImageDraw, ImageFilter
    pic = flat.pictures(path); cut = flat.straight(pic, CUT)
    if before: before(pic)
    for k, (p, b, wh) in FLAT.items():
        h = k in ('hairF', 'hairB'); a = pic[p][1 if h else 0].copy()
        if h:
            f = within(hair[0] if p == 'f' else hair[1], a)
            if p == 'f': d = ImageDraw.Draw(f); ear = [(383, 548), (438, 545), (454, 600), (462, 642), (440, 665), (383, 665)]; [d.polygon([(x if s else 1290 - x, y) for x, y in ear], fill=255) for s in (0, 1)]
            f = image(255 - np.array(f)); f = blur(np.array(f.filter(ImageFilter.MinFilter(7))), 2)[b[1]:b[3], b[0]:b[2], None] / 255; q = forest_ranger_3.tresses(rs, b[2] - b[0], b[3] - b[1], tone=hair[2], line_=hair[3]); a[b[1]:b[3], b[0]:b[2]] = np.clip(a[b[1]:b[3], b[0]:b[2]] * f + q * (1 - f), 0, 255)
        elif k in fills: o, c = fills[k]; f = blur(np.array(within(o, a)), 1)[:, :, None] / 255; n = blur(rs.rand(*a.shape[:2]) * 255, 6)[:, :, None] / 127 - 1; a = np.clip(a * f + np.array(c) * (1 + 1.2 * n) * (1 - f), 0, 255).astype('uint8')
        cut[k] = Image.fromarray(a).crop(b).resize(wh, Image.LANCZOS)
    for k in CUT: c = np.array(cut[k]); f = np.array(image(np.where(c.min(2) > (white if k in light else paper), 255, 0)).filter(ImageFilter.MaxFilter(5))) > 128; c[f] = np.median(c[~f], 0); cut[k] = image(c)     # without the paper beside them
    cut['strands'] = image(forest_ranger_3.tresses(rs, 240, 100, tone=tuple(min(v * 1.06 + 4, 250) for v in hair[2]), line_=hair[3])[:, 80:160]); return cut


def over(pic, p, o, c, rs, r=3):
    """Cloth of colour c painted over the outline o: for hair and other things that are models of their own."""
    a = pic[p][0]; x0, y0, x1, y1 = min(x for x, _ in o) - 12, min(y for _, y in o) - 12, max(x for x, _ in o) + 12, max(y for _, y in o) + 12; m = blur(np.array(within(o, a)), r)[y0:y1, x0:x1, None] / 255; n = blur(rs.rand(y1 - y0, x1 - x0) * 255, 6)[:, :, None]; a[y0:y1, x0:x1] = np.clip(a[y0:y1, x0:x1] * (1 - m) + (np.array(c) + (n - n.mean()) * 2) * m, 0, 255)
