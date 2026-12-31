# Paints the shared sheet in watercolour: assets/buildings/surfaces.png -> surfaces_wet.png, and makes assets/paint/wash.png,
# the tiling washes that the shaders lay over buildings, land and trees. Run it again after any change to the sheet.
#   python3 tools/make_watercolour.py        Needs Pillow + numpy.
import os, multiprocessing
import numpy as np
from PIL import Image
R = os.path.dirname(os.path.abspath(__file__)) + '/../../../assets/'; S = 512
FY, FX = np.meshgrid(np.fft.fftfreq(S), np.fft.fftfreq(S), indexing='ij')
def blur(a, s):      # wraps around, so repeating surfaces stay seamless
    if a.ndim == 3: return np.dstack([blur(a[..., i], s) for i in range(a.shape[2])])
    return np.real(np.fft.ifft2(np.fft.fft2(a) * np.exp(-2 * (np.pi * s) ** 2 * (FX ** 2 + FY ** 2))))
def noise(c, seed):
    g = np.random.RandomState(seed).rand(c, c); y, x = np.mgrid[0:S, 0:S] / S * c; i, j = x.astype(int), y.astype(int); f = lambda t: t * t * t * (t * (t * 6 - 15) + 10); u, v = f(x - i), f(y - j); G = lambda a, b: g[b % c, a % c]
    return (G(i, j) * (1 - u) + G(i + 1, j) * u) * (1 - v) + (G(i, j + 1) * (1 - u) + G(i + 1, j + 1) * u) * v
def fbm(c, seed, o=5): return sum(.55 ** n * noise(min(c * 2 ** n, S), seed + n) for n in range(o)) / sum(.55 ** n for n in range(o))
def warp(a, dx, dy):
    y, x = np.mgrid[0:S, 0:S]; return a[(y + np.rint(dy)).astype(int) % S, (x + np.rint(dx)).astype(int) % S]
def level(a): lo, hi = np.percentile(a, (1, 99)); return np.clip((a - lo) / (hi - lo), 0, 1)
c_ = lambda a: a - .5

# Washes: R water (thin to thick), G cool or warm pigment, B rims of dried puddles, A paper tooth
A = level(warp(fbm(3, 1), c_(fbm(4, 20)) * 190, c_(fbm(4, 30)) * 190)); B = level(warp(fbm(4, 50), c_(fbm(5, 60)) * 170, c_(fbm(5, 70)) * 170))
rim = level(np.exp(-(((A * 3 % 1) - .5) / .07) ** 2) * level(fbm(5, 90))); tooth = level(.6 * noise(128, 7) + .4 * np.random.RandomState(3).rand(S, S))
Image.fromarray((np.dstack([A, B, rim, tooth]) * 255).astype('uint8')).save(R + 'paint/wash.png')

PAPER = np.array([.955, .93, .87]); SEPIA = np.array([.25, .17, .13]); lum = lambda a: a @ np.array([.3, .59, .11])
def paint(layer, seed, leafy):
    a = np.array(layer).astype(float) / 255; rgb, alpha = a[..., :3], a[..., 3:]
    # Ink: thin dark drawing, lifted off the colour
    around = lum(blur(rgb, 7)); ink = np.clip((around - lum(rgb) - .10) * 3.2, 0, 1); keep = (1 - ink)[..., None] + .02
    under = blur(rgb * keep, 2.2) / blur(keep, 2.2)
    # Even out each patch of colour but keep its borders (guided filter)
    g = lum(under); m = blur(g, 5); var = blur(g * g, 5) - m * m; k = np.clip(var / (var + .0016), 0, 1); k = blur(k, 2)[..., None]
    flat = under * k + blur(under, 5) * (1 - k)
    # Colour misses the line a little, and neighbours run together where the paper is wettest
    dx, dy = c_(fbm(9, seed)) * 11, c_(fbm(9, seed + 40)) * 11; flat = np.dstack([warp(flat[..., i], dx, dy) for i in range(3)])
    wet = (level(fbm(6, seed + 80)) ** 1.5)[..., None]; flat = flat * (1 - .42 * wet) + blur(flat, 9) * .42 * wet
    # Pigment gathers at the border of every patch
    gy, gx = np.gradient(blur(lum(flat), 1)); pool = np.clip(blur(np.hypot(gx, gy), 1.4) * 9, 0, 1)
    dens = (.58 if leafy else .70) + .40 * level(fbm(5, seed + 120)) + (.32 if leafy else .50) * pool * level(fbm(11, seed + 160))
    out = np.clip(flat * np.array([1.02, 1.0, 1.0]), .02, 1); grey = lum(out)[..., None]; out = grey + (out - grey) * (1.12 if leafy else .90)
    out = PAPER * np.clip(out / PAPER, .02, 1) ** dens[..., None]
    broken = (.55 + .45 * level(fbm(20, seed + 200)))[..., None] * .82
    out = out * (1 - ink[..., None] * broken) + SEPIA * ink[..., None] * broken
    return Image.fromarray((np.dstack([np.clip(out, 0, 1), alpha]) * 255 + .5).astype('uint8'))
sheet = Image.open(R + 'buildings/surfaces.png').convert('RGBA'); out = sheet.copy()
def layer(i):
    l = sheet.crop((i % 5 * S, i // 5 * S, i % 5 * S + S, i // 5 * S + S))
    if np.array(l)[..., :3].min() >= 250: return l     # nothing drawn here
    p = paint(l, 7 + i * 3, i in (11, 14, 22))
    if i == 24: p.paste(Image.blend(paint(l, 7 + i * 3, True), l, .52).crop((0, 352, S, S)), (0, 352))     # foliage of the old trees: finer, so half of the drawing stays
    if i == 25: p.paste(Image.blend(paint(l, 7 + i * 3, True), l, .60).crop((352, 416, S, S)), (352, 416))     # roses
    if i == 32: p.paste(l.crop((0, 0, S, 128)), (0, 0)); p.paste(Image.blend(p, l, .8).crop((0, 256, S, S)), (0, 256))     # what shines stays clear, and the fine carving
    if i == 33: p.paste(Image.blend(p, l, .62).crop((0, 0, S, 128)), (0, 0)); p.paste(Image.blend(paint(l, 7 + i * 3, True), l, .5).crop((384, 384, S, S)), (384, 384))     # coloured glass and leaves
    if i == 34: p = Image.blend(p, l, .72)     # small patterns all over
    if i == 35:
        for box in ((0, 128, S, 240), (0, 240, 160, 336), (160, 240, S, 368), (0, 336, S, S)): p.paste(Image.blend(p, l, .62).crop(box), box[:2])     # windows and plants; the roofs stay wet
    if i == 36:
        keep = np.array(p.crop((384, 128, S, 256))); keep[:, :8] = keep[:, 8:16][:, ::-1]; keep[:, -8:] = keep[:, -16:-8][:, ::-1]     # the slates stay wet, but nothing from next door runs into them
        p = Image.blend(p, l, .8); p.paste(Image.fromarray(keep), (384, 128))
    if i == 37: p = Image.blend(p, l, .66)     # thin iron and ropes
    if i == 38: p = Image.blend(p, l, .6)     # boards, bricks and small tiles
    if i == 39: p = Image.blend(p, l, .62)     # weapons, leaded glass
    if i == 40: p = Image.blend(p, l, .6)     # sails, leaded glass, small tiles
    if i == 41: p = Image.blend(p, l, .6)     # bubbles, thin columns, gold lines
    if i in (45, 46): p = Image.blend(p, l, .6)     # leaded glass, boards, small shingles
    if i in (47, 48, 49, 50, 51, 52): p = Image.blend(p, l, .7)     # murals, mosaics, tiles, coloured glass
    if i == 28:
        fine = Image.blend(paint(l, 7 + i * 3, True), l, .55)     # crowns, flowers and coloured glass
        for box in ((0, 304, 160, 512), (384, 144, 512, 296), (288, 304, 448, 400)): p.paste(fine.crop(box), box[:2])
    return p
with multiprocessing.get_context('fork').Pool() as pool:
    for i, p in enumerate(pool.map(layer, range((sheet.width // S) * (sheet.height // S)), 1)): out.paste(p, (i % 5 * S, i // 5 * S))
out.save(R + 'buildings/surfaces_wet.png')
