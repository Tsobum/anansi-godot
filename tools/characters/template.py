# The blank body every hero shares, as a sheet to draw on: front and back, straight on, 92 dots to a unit of rig.py (feet 70 dots above the lower edge, middles at 620 and 1780).
#   python3 tools/characters/template.py     writes template/hero_template.png (to draw on) and template/hero_template_guide.png (what goes where)
import os, sys, math
import numpy as np
from PIL import Image, ImageDraw, ImageFont
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from rig import V, AT
HERE = os.path.dirname(os.path.abspath(__file__)); W, HI, DOT, FEET = 2400, 1600, 92, 1530; MID = (620, 1780); INK = (40, 36, 36)
shapes = []     # (part number, rows of points)


def smooth(rows, k=6):
    """More rows between the given ones, on a soft curve."""
    r = np.array(rows, float); r = np.vstack([2 * r[0] - r[1], r, 2 * r[-1] - r[-2]]); out = []
    for i in range(1, len(r) - 2):
        a, b, c, d = r[i - 1:i + 3]
        for t in np.arange(k) / k: out.append(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    return np.array(out + [r[-2]])
def solid(part, rows, sq=2.0, n=40):
    """rows: middle x y z, half width, half depth; level rings."""
    a = np.arange(n) * 2 * math.pi / n; s, c = np.sin(a), np.cos(a); f = (np.abs(s) ** sq + np.abs(c) ** sq) ** (-1 / sq)
    shapes.append((part, [np.stack([x + s * f * max(w, .001), np.full(n, y), z + c * f * max(d, .001)], 1) for x, y, z, w, d in smooth(rows)]))
def limb(part, line, flat=1.0, side=V(1, 0, 0), n=30):
    """line: point and thickness."""
    q = smooth([[*p, r] for p, r in line]); a = np.arange(n) * 2 * math.pi / n; out = []
    for i in range(len(q)):
        d = q[min(i + 1, len(q) - 1), :3] - q[max(i - 1, 0), :3]; d /= np.linalg.norm(d); t = np.cross(d, side); t /= np.linalg.norm(t); s = np.cross(t, d); out.append(q[i, :3] + (np.outer(np.cos(a), s) * flat + np.outer(np.sin(a), t)) * max(q[i, 3], .001))
    shapes.append((part, out))


def body():
    solid(1, [(0, 3.75, 0, .9, .8), (0, 4.0, 0, 1.75, 1.35), (0, 4.6, 0, 2.05, 1.5), (0, 5.3, 0, 1.98, 1.42), (0, 6.3, 0, 2.05, 1.5), (0, 7.3, 0, 2.25, 1.65), (0, 8.1, 0, 2.3, 1.6), (0, 8.75, 0, 1.75, 1.3), (0, 9.05, 0, 1.0, .95), (0, 9.6, 0, .9, .9)], 2.3)
    solid(4, [(0, 8.95, 0, .02, .02), (0, 9.0, 0, .8, .75), (0, 9.25, 0, 1.4, 1.3), (0, 9.7, 0, 1.84, 1.72), (0, 10.4, 0, 2.1, 1.96), (0, 11.4, 0, 2.18, 2.05), (0, 12.4, 0, 2.12, 2.02), (0, 13.3, 0, 1.8, 1.72), (0, 13.95, 0, 1.2, 1.15), (0, 14.25, 0, .6, .55), (0, 14.32, 0, .02, .02)], 2.3)
    for s in (1, -1):
        M = lambda x, y, z: V(x * s, y, z); k = '.L' if s > 0 else '.R'; sh, el, wr = AT['Arm' + k], AT['Fore' + k], AT['Hand' + k]; fa = (wr - el) / np.linalg.norm(wr - el); x = 1.62 * s; h = wr + fa * .62 + M(0, 0, .1)
        limb(1, [(sh + M(-.38, .02, 0), .02), (sh + M(-.34, -.06, 0), .5), (sh + M(-.2, -.3, 0), .84), ((sh + el) / 2, .8), (el, .72), ((el + wr) / 2, .68), (wr, .56), (wr + fa * .3, .5)])
        solid(1, [(1.98 * s, 8.35 + .86 * math.cos(t), 0, .95 * math.sin(t), .88 * math.sin(t)) for t in np.linspace(math.pi, 0, 9)])
        limb(2, [(wr - fa * .06, .02), (wr - fa * .02, .55), (wr + fa * .2, .6), (h, .74), (h + fa * .6, .72), (h + fa * 1.05, .5), (h + fa * 1.25, .2), (h + fa * 1.3, .02)], .85)
        limb(5, [(h + M(-.12, .3, .4), .02), (h + M(-.2, .15, .5), .24), (h + fa * .4 + M(-.32, 0, .75), .29), (h + fa * .85 + M(-.4, 0, .7), .22), (h + fa * 1.02 + M(-.42, 0, .66), .02)])
        solid(1, [(x - .45 * s, 4.7, 0, .7, .8), (x - .3 * s, 4.2, 0, 1.08, 1.1), (x - .1 * s, 3.4, .02, 1.12, 1.1), (x, 2.5, .05, .96, .95), (x, 1.6, 0, .88, .86), (x, .9, 0, .82, .8), (x, .4, 0, .7, .7)])
        rows = [(z, w, t) for z, w, t in smooth([(-1.0, .02, .02), (-.95, .45, .5), (-.6, .82, 1.0), (.2, .92, 1.05), (.9, .95, .85), (1.4, .8, .6), (1.66, .4, .35), (1.72, .02, .02)])]
        shapes.append((3, [np.array([[x + max(w, .01) * math.cos(a), max(t, .01) * max(0, math.sin(a)) ** .8 if a <= math.pi else 0, z] for a in np.arange(40) * 2 * math.pi / 40]) for z, w, t in rows]))


def look(way, big=2):
    """The body seen straight from the front (way 1) or the back (-1): a drawing 1100 wide."""
    w, h = 1100 * big, HI * big; deep = np.full((h, w), -99.0); lit = np.ones((h, w)); part = np.zeros((h, w), int); light = V(-.45, .65, .62); light /= np.linalg.norm(light)
    for num, rows in shapes:
        R = np.array(rows) * V(way, 1, way); a = np.roll(R, -1, 1) - np.roll(R, 1, 1); b = np.gradient(R, axis=0); N = np.cross(a, b); N /= np.maximum(np.linalg.norm(N, axis=2, keepdims=True), 1e-9)
        if (N * (R - R.mean(1, keepdims=True))).sum() < 0: N = -N
        S = np.stack([w / 2 + R[..., 0] * DOT * big, h - (HI - FEET + R[..., 1] * DOT) * big, R[..., 2], .5 + .5 * (N @ light)], 2); n = R.shape[1]
        for i in range(len(R) - 1):
            for j in range(n):
                k = (j + 1) % n
                for t in ((S[i, j], S[i, k], S[i + 1, k]), (S[i, j], S[i + 1, k], S[i + 1, j])):
                    (ax, ay, *_), (bx, by, *_), (cx, cy, *_) = t; ar = (bx - ax) * (cy - ay) - (cx - ax) * (by - ay)
                    if abs(ar) < 1e-6: continue
                    x0, x1, y0, y1 = int(min(ax, bx, cx)), int(max(ax, bx, cx)) + 2, int(min(ay, by, cy)), int(max(ay, by, cy)) + 2; X, Y = np.meshgrid(np.arange(x0, x1) + .5, np.arange(y0, y1) + .5)
                    v = ((X - ax) * (cy - ay) - (cx - ax) * (Y - ay)) / ar; q = ((bx - ax) * (Y - ay) - (X - ax) * (by - ay)) / ar; u = 1 - v - q; z = u * t[0][2] + v * t[1][2] + q * t[2][2]; box = np.s_[y0:y1, x0:x1]; m = (u >= -1e-4) & (v >= -1e-4) & (q >= -1e-4) & (z > deep[box])
                    deep[box][m] = z[m]; lit[box][m] = (u * t[0][3] + v * t[1][3] + q * t[2][3])[m]; part[box][m] = num
    line = np.zeros((h, w), bool)
    for ax in (0, 1):     # a line where a part ends or something stands well in front of something else
        d = np.abs(np.diff(deep, axis=ax)) > .3; p = np.diff(part, axis=ax) != 0; e = d | p; line[tuple(slice(0, -1) if i == ax else slice(None) for i in (0, 1))] |= e
    r = 3 * big // 2; Y, X = np.mgrid[-r:r + 1, -r:r + 1]; fat = np.zeros_like(line)
    for y, x in zip(Y.ravel(), X.ravel()):
        if x * x + y * y <= r * r: fat |= np.roll(line, (y, x), (0, 1))
    c = np.array([236, 233, 229]) * (.80 + .22 * np.clip(lit, 0, 1))[..., None] - np.array([10, 7, 0]) * (1 - np.clip(lit, 0, 1))[..., None]; c = np.where((part == 0)[..., None], 255, c); c = np.where(fat[..., None], np.array([78, 70, 68]), c)
    return Image.fromarray(np.clip(c, 0, 255).astype('uint8')).resize((1100, HI), Image.LANCZOS)


def sheet():
    body(); im = Image.new('RGB', (W, HI), 'white')
    for way, x in zip((1, -1), MID): p = look(way); im.paste(p, (x - 550, 0))
    d = ImageDraw.Draw(im); at = lambda k, x, y: (MID[k] + x * DOT, FEET - y * DOT)
    for s in (1, -1): a, b = at(0, s * 1.0, 10.5); d.ellipse([a - 17, b - 31, a + 17, b + 31], fill=(110, 104, 104)); d.ellipse([a - 11, b - 24, a + 3, b - 6], fill='white')     # the shared face: two eyes, no nose
    a, b = at(0, 0, 10.12); d.arc([a - 30, b - 24, a + 30, b + 8], 25, 155, fill=(110, 104, 104), width=5)
    im.save(HERE + '/template/hero_template.png', optimize=True)
    d = ImageDraw.Draw(im, 'RGBA'); f = ImageFont.truetype(HERE + '/../../assets/fonts/sans700.woff2', 36)
    def zone(k, x0, x1, y0, y1, c): d.rounded_rectangle([*at(k, x0, y1), *at(k, x1, y0)], 16, fill=(*c, 50), outline=(*c, 255), width=4)
    def note(y, text, c, x):
        """The word stands between the two figures, a line runs to each."""
        w = d.textlength(text, font=f) / 2 + 12; b = FEET - y * DOT; a0, a1 = at(0, x, y)[0], at(1, -x, y)[0]
        if W / 2 - w > a0: d.line([a0, b, W / 2 - w, b], fill=(*c, 255), width=4); d.line([W / 2 + w, b, a1, b], fill=(*c, 255), width=4)
        d.text((W / 2, b), text, font=f, fill=INK, anchor='mm')
    purple, orange, red, blue, green, brown, grey = (150, 90, 190), (205, 130, 30), (200, 70, 60), (50, 120, 190), (60, 150, 90), (140, 90, 50), (90, 100, 110)
    for y0, y1, w, text, c in ((14.1, 16.3, 2.6, 'Bun, crest, hat top', purple), (12.1, 13.9, 2.9, 'Headgear', orange), (8.25, 9.2, 2.3, 'Scarf, collar', blue), (5.1, 5.9, 2.4, 'Belt', brown), (.0, 2.2, 2.9, 'Boots', grey)):
        for k in (0, 1): zone(k, -w, w, y0, y1, c)
        note((y0 + y1) / 2, text, c, w)
    for s in (1, -1): zone(0, *sorted((s * 1.55, s * 2.7)), 9.35, 11.95, red)
    zone(1, -2.7, 2.7, 9.35, 11.95, red); note(10.65, 'Hair', red, 2.7)
    for k in (0, 1):
        for s in (1, -1): zone(k, *sorted((s * 1.75, s * 4.4)), 6.7, 8.75, green); zone(k, *sorted((s * 3.3, s * 5.15)), 2.75, 4.95, green)
    note(7.6, 'Shoulder', green, 4.4); note(3.85, 'Weapon', green, 5.15)
    zone(1, -1.6, 1.6, 6.05, 8.1, purple); d.text(at(1, 0, 7.08), 'Cloak,\nquiver', font=f, fill=INK, anchor='mm', align='center')
    for k, t in enumerate(('FRONT', 'BACK')): d.text((MID[k], HI - 34), t, font=f, fill=INK, anchor='mm')
    im.save(HERE + '/template/hero_template_guide.png', optimize=True)


if __name__ == '__main__': sheet()
