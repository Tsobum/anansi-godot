# Headgear and the quiver: models of their own that any hero can wear, on the Head or Chest bone of rig.py, with one small sheet for all of them. Levels near, raid, far.
#   python3 tools/characters/headgear.py [veil PICTURE] [hood PICTURE] [quiver PICTURE]     writes assets/characters/tiara.glb, veil.glb, hood.glb and quiver.glb; with the picture of the astrologer, the forest ranger or the second forest ranger also their patches in the sheet, headgear.png
import os, sys, math
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rig, paladin, flat, plate_hero as H
from rig import V
from plate_hero import put, grid, bind, pick, cell
from flat import tri
OUT = os.path.dirname(os.path.abspath(__file__)) + '/../../assets/characters/'
H.N = 512; H.CELL = {'gold': (0, 0, 128, 32), 'border': (136, 0, 200, 48), 'veil': (0, 56, 248, 412), 'hoodF': (256, 56, 252, 216), 'hoodB': (256, 276, 252, 232), 'quiver': (336, 0, 176, 52), 'arrow': (0, 470, 176, 40), 'shaft': (184, 470, 64, 16), 'strap': (184, 490, 64, 20)}     # gold: across a stroke of metal


flat.FLAT = {**flat.FLAT, 'hoodF': ('f', (352, 192, 938, 712), (252, 216)), 'hoodB': ('b', (314, 192, 892, 736), (252, 232))}
flat.INNER.update({'hoodB': (V(0, 11.8, 0), V(.88, .95, 1))})     # keeps off its light rim


def painted(what, path):
    from PIL import Image, ImageFilter
    rs = np.random.RandomState(4); a = np.zeros((32, 128, 3)); v = np.linspace(-1, 1, 32)[:, None, None]; a[:32] = np.array([238, 200, 116]) - np.array([74, 82, 78]) * np.abs(v) ** 1.5 + 14 * (np.array(Image.fromarray((rs.rand(1, 12) * 255).astype('uint8')).resize((128, 1), Image.BICUBIC)).astype(float) / 255 - .5)[:, :, None]
    pic = flat.pictures(path); s = Image.open(OUT + 'headgear.png').convert('RGB') if os.path.exists(OUT + 'headgear.png') else Image.new('RGB', (512, 512), (90, 90, 96)); s.paste(Image.fromarray(np.clip(a, 0, 255).astype('uint8')), (0, 0))
    if what == 'quiver':
        q = {'quiver': ('b', ((414, 662), (634, 1034), (548, 1092), (312, 728)), (176, 52)), 'arrow': ('f', ((973, 562), (944, 637), (931, 626), (953, 562)), (176, 40)), 'shaft': ('b', ((300, 652), (306, 648), (330, 690), (323, 694)), (64, 16)), 'strap': ('b', ((600, 906), (690, 836), (702, 852), (612, 926)), (64, 20))}
        for k, c in flat.straight(pic, q).items():
            if k == 'arrow': c = np.array(c); m = c.min(2) > 205; c[m] = np.median(c[~m], 0); c = Image.fromarray(c).filter(ImageFilter.GaussianBlur(1))     # without the paper beside it
            s.paste(c, H.CELL[k][:2])
        s.save(OUT + 'headgear.png'); return
    if what == 'hood':
        for k in ('hoodF', 'hoodB'): p, b, wh = flat.FLAT[k]; c = Image.fromarray(pic[p][1]).crop(b); s.paste((c if p == 'f' else c.transpose(Image.FLIP_LEFT_RIGHT))     # so that the light of both meets at the sides
               .resize(wh, Image.LANCZOS), H.CELL[k][:2])
        s.save(OUT + 'headgear.png'); return
    a = pic['b'][1]; q = Image.fromarray(a[770:900, 560:680]); m = Image.fromarray(np.where(np.array(q).min(2) > 188, 255, 0).astype('uint8')).filter(ImageFilter.MaxFilter(13)).filter(ImageFilter.GaussianBlur(3)); a[770:900, 560:680] = np.array(Image.composite(q.filter(ImageFilter.MedianFilter(41)), q, m))     # without the bare spots of the paper
    s.paste(flat.straight(pic, {'b': ('b', ((429, 606), (423, 796), (467, 796), (469, 606)), (200, 48))})['b'], (136, 0)); s.paste(Image.fromarray(pic['b'][1]).crop((395, 215, 811, 905)).resize((248, 412), Image.LANCZOS), (0, 56)); s.save(OUT + 'headgear.png')


# ---------------------------------------------------------------- tiara: strokes as in the owner's picture, right half; dots from the middle, height above the ground in dots
BASE = [(0, 1287), (28, 1292), (60, 1296), (95, 1293), (125, 1281), (150, 1268), (178, 1240)]
STROKES = [
    (BASE, (10, 8, 7, 7, 7, 7, 3)), ([(0, 1294), (28, 1318), (46, 1326), (84, 1329)], (7, 7, 6, 7)), ([(84, 1329), (100, 1306), (118, 1297), (136, 1297)], (7, 6, 6, 7)), ([(136, 1297), (148, 1276), (161, 1267)], (6, 6, 6)),
    ([(28, 1318), (13, 1332), (3, 1352)], (7, 7, 8)), ([(41, 1324), (40, 1339)], (6, 9)), ([(83, 1327), (89, 1351)], (9, 3)), ([(136, 1297), (138, 1313)], (6, 9)), ([(161, 1266), (166, 1277)], (5, 8)),
    ([(0, 1397), (12, 1367), (0, 1348)], (4, 7, 6)), ([(5, 1350), (14, 1360), (25, 1356), (24, 1345)], (6, 7, 8, 6)), ([(62, 1296), (59, 1314), (72, 1310)], (6, 6, 4)), ([(100, 1306), (89, 1295)], (5, 5)), ([(136, 1297), (124, 1282)], (5, 5)),
]
def stand(x, y):
    """A dot of the picture, on the hair, leaning back a little: as far out as the hair at the foot of the tiara."""
    b = float(np.interp(abs(x), *zip(*BASE))) / flat.DOT - .06; k = math.sqrt(1 - ((b - 11.9) / 2.4) ** 2); x /= flat.DOT; return V(x, y / flat.DOT, 2.42 * k * math.sqrt(max(0, 1 - (x / (2.5 * k)) ** 2)) + .1 - .32 * max(0, y / flat.DOT - b - .06))


def tiara():
    H.part('Tiara'); bind(rig.only('Head')); T, U, back = [], [], []; c = lambda v: cell('gold', .5, v)
    for s in (1, -1):
        if H.L:     # from afar: a band with points
            P = [stand(s * x, y) for x, y in ((0, 1284), (60, 1292), (125, 1278), (166, 1254))][::pick(1, 1, 3)]; Q = [stand(s * x, y) for x, y in ((0, 1306), (60, 1312), (125, 1294), (166, 1254))][::pick(1, 1, 3)]
            for i in range(len(P) - 1):
                T.append((P[i], P[i + 1], Q[i])); U.append((c(.2), c(.2), c(.6)))
                if i < len(P) - 2: T.append((P[i + 1], Q[i + 1], Q[i])); U.append((c(.2), c(.6), c(.6)))
            for x, w, y, y1 in ((0, 17, 1300, 1397), (86, 12, 1300, 1350), (138, 9, 1282, 1313))[:pick(3, 3, 1)]: T.append((stand(s * max(x - w, 0), y), stand(s * (x + w), y), stand(s * x, y1))); U.append((c(.3), c(.8), c(.5)))
            continue
        for line, wide in STROKES:     # every stroke has a ridge
            q = [np.array(p, float) for p in line]; rows = []
            for i, p in enumerate(q):
                d = q[min(i + 1, len(q) - 1)] - q[max(i - 1, 0)]; o = np.array([-d[1], d[0]]) / np.linalg.norm(d) * wide[i] * .74; m = stand(s * p[0], p[1]); up = m - V(0, m[1], 0); rows.append([stand(s * (p[0] + o[0]), p[1] + o[1]), m + up / np.linalg.norm(up) * .08, stand(s * (p[0] - o[0]), p[1] - o[1])])
            for A, B in zip(rows, rows[1:]):
                for j, (v0, v1) in enumerate(((0, .5), (.5, 1))): T += [(A[j], A[j + 1], B[j + 1]), (A[j], B[j + 1], B[j])]; U += [(c(v0), c(v1), c(v1)), (c(v0), c(v1), c(v0))]
                back += [(A[0], A[2], B[2]), (A[0], B[2], B[0])]
    put(T, U, lambda m: V(m[0] * .5, m[1], m[2] * .5), False)
    if back: put(back, [(c(.3), c(.7), c(.7)), (c(.3), c(.7), c(.3))] * (len(back) // 2), lambda m: V(m[0] * 1.5, m[1], m[2] * 1.5), False, .1)


# ---------------------------------------------------------------- veil: over the crown, open at the face, down the back. Rows from the brow to the hem, each from the middle to his left edge
VEIL = np.array([
    [(0, 13.62, 1.95), (1.02, 13.36, 1.93), (2.02, 12.55, 1.55), (2.72, 11.3, .4), (3.0, 9.75, -.15)],
    [(0, 14.52, .6), (1.15, 14.2, .5), (2.1, 13.5, .35), (2.78, 11.75, -.25), (2.98, 9.65, -.65)],
    [(0, 14.35, -1.1), (1.15, 14.0, -1.15), (2.12, 13.05, -1.12), (2.74, 11.3, -1.05), (2.84, 9.6, -1.35)],
    [(0, 12.95, -2.5), (1.1, 12.75, -2.38), (2.02, 12.0, -1.98), (2.5, 10.7, -1.8), (2.5, 9.2, -2.05)],
    [(0, 10.7, -2.82), (1.05, 10.55, -2.76), (1.72, 10.15, -2.6), (2.08, 9.4, -2.55), (2.14, 8.55, -2.6)],
    [(0, 8.7, -2.98), (1.0, 8.6, -2.98), (1.55, 8.4, -2.95), (1.84, 8.05, -2.93), (1.93, 7.7, -2.92)],
    [(0, 6.72, -3.12), (1.0, 6.85, -3.08), (1.5, 6.95, -3.05), (1.76, 7.05, -3.03), (1.88, 7.1, -3.02)]], float)


def curve(P, t):
    """A smooth line through the points P, t 0..1."""
    n = len(P) - 1; t = min(max(t, 0), 1) * n; i = min(int(t), n - 1); f = t - i; g = lambda k: P[k] if 0 <= k <= n else (2 * P[0] - P[1] if k < 0 else 2 * P[n] - P[n - 1]); a, b, c, d = g(i - 1), g(i), g(i + 1), g(i + 2); return .5 * (2 * b + (c - a) * f + (2 * a - 5 * b + 4 * c - d) * f * f + (3 * b - a - 3 * c + d) * f ** 3)


def veil():
    H.part('Veil'); bind(lambda q: paladin.follow(q) if q[1] < 9.7 else {'Head': 1.0}); W = .4
    def at(u, v, d=0.0):
        a = abs(u); q = curve([curve(r, a) for r in VEIL], v); q = q * V(math.copysign(1, u) if u else 0, 1, 1); k = max(0, v - .5) * 2
        if H.L == 0: q = q + V(0, .1 * k * math.cos(u * 9), -.09 * k * math.cos(u * 11))
        q = V(0, 11.5, 0) + (q - V(0, 11.5, 0)) * pick(1, 1.08, 1.1)     # with fewer corners it stands off, so that the hair stays under it
        return q * V(1 - d / 2.7, 1, 1 - d / 2.7) - V(0, d * .7 * max(0, 1 - 2 * v), 0)
    line = lambda f: sum(np.linalg.norm(f((i + 1) / 24) - f(i / 24)) for i in range(24)); U = np.linspace(0, 1, pick(7, 4, 3)); Vs = np.linspace(0, 1, pick(9, 5, 4))
    ub = lambda v: 1 - W / line(lambda t: at(t, v)); vb = lambda u: W / line(lambda t: at(u, t))
    for s in (1, -1):
        def grid_(us, vs, uv, d=0.0, dark=0.0): P = [[at(s * u(v) if callable(u) else s * u, v, d) for u in us] for v in vs]; grid(P, uv, lambda m: V(0, min(m[1], 12), 0) if not d else m * V(3, 1, 3), dark=dark)
        # the middle
        lo, hi = vb(.5), 1 - vb(.5) * 1.05; half = lambda v: float(np.interp(v, (0, .12, .3, .5, 1), (.3, .6, .78, .66, .6)))
        grid_([(lambda v, k=k: k * ub(v)) for k in U], [lo + (hi - lo) * v for v in Vs], lambda u, v: cell('veil', .5 - s * .5 * u * half(v), .02 + .95 * v))
        if H.L == 2: continue
        # the border: along the face, down the edge, along the hem
        along = lambda i, n: tri(i * n * .5)
        n = len(U) - 1; grid_(U, (0, lo), lambda u, v: cell('border', along(u, n), v)); grid_(U, (1, hi), lambda u, v: cell('border', along(u, n // 2), v))
        e = [lo + (hi - lo) * v for v in Vs[::2]] if H.L == 0 else (lo, hi); grid_((lambda v: 1, ub), e, lambda u, v: cell('border', along(v, 2), u))
        if H.L == 0: grid_((.45, .7, 1), np.linspace(0, 1, 7), lambda u, v: cell('veil', .5 - s * (.2 + .2 * u), .3 + .5 * v), .2, .3)     # its inside


# ---------------------------------------------------------------- hood: pointed, open at the face, with a tip behind; it ends in a cowl
EDGE = ((0, 12, 26, 38, 47, 54, 60, 68, 180), (12.62, 12.5, 12.05, 11.6, 11.1, 10.4, 9.75, 9.15, 9.15))     # where it ends, from the brow to the shoulders
WIDE = ((9.15, 9.6, 10.2, 11.4, 12.45, 13.5, 13.95, 14.35, 14.62), (2.45, 2.72, 2.9, 2.68, 2.46, 2.05, 1.55, .8, .001))
def hooded(a, f):
    """a: angle, 0 in front; f: 0 the edge, 1 the point"""
    yb = float(np.interp(abs(a), *EDGE)); y = yb + (14.62 - yb) * f; r = float(np.interp(y, *WIDE)); q = flat.el(a, r, r * (1.03 if abs(a) < 90 else .95), y); t = 1.15 * math.exp(-((180 - abs(a)) / 20) ** 2 - ((y - 12.75) / .55) ** 2); return q - V(0, .1 * t, t)


def hood():
    H.part('Hood'); bind(rig.only('Head')); A = pick([-180, -156, -132, -108, -84, -68, -60, -54, -47, -38, -26, -12, 0, 12, 26, 38, 47, 54, 60, 68, 84, 108, 132, 156, 180], [-180, -145, -105, -68, -54, -38, 0, 38, 54, 68, 105, 145, 180], [-180, -110, -62, -38, 0, 38, 62, 110, 180]); mid = lambda m: V(0, min(m[1], 12.5) - .3, 0)
    flat.round_(hooded, pick((1, .9, .8, .66, .45, .2, 0), (1, .82, .66, .3, 0), (1, .75, 0)), 'hoodF', 'hoodB', A, mid)
    if H.L == 2: return
    E = [a for a in A if abs(a) <= 68]; edge = [hooded(a, 0) for a in E]; turn = lambda k, y: [p * V(k, 1, k) + V(0, y, 0) for p in edge]     # the turned edge and the inside round the face
    grid([edge, turn(.93, -.05)], lambda u, v: cell('hoodF', .3 + .4 * tri(u * 4), .12), V(0, 13.5, 0), dark=.1)
    if H.L == 0: grid([turn(.93, -.05), turn(.84, .35)], lambda u, v: cell('hoodB', .3 + .4 * tri(u * 4), .85), lambda m: m * V(2, 1, 2), dark=.35)


# ---------------------------------------------------------------- quiver: across the back, over a cape, with arrows at his left shoulder and a strap to the right one
def quiver():
    H.part('Quiver'); bind(rig.only('Chest')); a, b = V(2.5, 9.35, -2.95), V(.15, 5.45, -3.12); d = (b - a) / np.linalg.norm(b - a); x = np.cross(d, V(0, 0, 1)); x /= np.linalg.norm(x); z = np.cross(x, d); z *= -np.sign(z[2]); n = pick(10, 6, 4); long = np.linalg.norm(b - a)
    side = lambda q: .5 + .47 * float(np.clip(q @ x_, -1, 1)); x_ = x if x[0] < 0 else -x     # the picture lies on it from behind
    R = lambda t, r: [a + d * long * t + (x * math.cos(q) + z * math.sin(q)) * r for q in np.linspace(0, 2 * math.pi, n + 1)]
    def shell(rows, dark=0.0, out=True):
        P = [R(t, r) for t, r in rows]; T, U = [], []; uv = lambda p, i: cell('quiver', min(max(rows[i][0], .01), .99), .5 - .47 * float(np.clip((p - a) @ x_ / .72, -1, 1)))
        for i in range(len(P) - 1):
            for j in range(n): c = [(i, j), (i, j + 1), (i + 1, j + 1), (i + 1, j)]; q = [P[k][l] for k, l in c]; w = [uv(p, k) for p, (k, _) in zip(q, c)]; T += [(q[0], q[1], q[2]), (q[0], q[2], q[3])]; U += [(w[0], w[1], w[2]), (w[0], w[2], w[3])]
        ax = lambda m: a + d * ((m - a) @ d); put(T, U, ax if out else (lambda m: 2 * m - ax(m)), True, dark)
    shell(pick([(0, .7), (.1, .74), (.12, .68), (.86, .62), (.88, .68), (1, .64)], [(0, .72), (1, .62)], [(0, .72), (1, .62)])); shell([(1, pick(.64, .62, .62)), (1.02, .001)], .15)
    if H.L == 0: shell([(0, .7), (.0, .58), (.14, .56)], .4, False); shell([(.14, .57), (.13, .001)], .6)
    # arrows: a shaft and its feathers
    A = [(-.3, .1, -.05, 1.75), (.02, .3, .12, 2.1), (.3, .05, .1, 1.95), (-.05, -.25, -.12, 1.6), (.28, -.28, .22, 1.5)] if H.L == 0 else [(-.2, .1, -.05, 1.8), (.22, 0, .15, 1.9)][:pick(5, 2, 1)]
    for u, v, lean, up in A:
        p = a + x * u + z * v + d * .3; t = a + x * (u + lean) + z * v * 1.3 - d * up
        if H.L == 0: H.tube([p, t], [.055, .055], 4, 'shaft', 1, True)
        e = (p - t) / np.linalg.norm(t - p); H.tube([t, t + e * .8, t + e * 1.05], [.27, .25, .05] if H.L == 0 else [.34, .3, .05], 4, 'arrow', .4, True, 2)     # feathers
    if H.L < 2:     # its strap, up to his right shoulder
        S = [V(.95, 6.6, -2.55), V(-.1, 7.35, -2.62), V(-1.2, 8.15, -2.56), V(-1.95, 8.75, -2.1)][::pick(1, 3)]; grid([[q + V(.09, .15, 0), q - V(.09, .15, 0)] for q in S], lambda u, v: cell('strap', v, u), lambda m: m + V(0, 0, 1), smooth=False)


if __name__ == '__main__':
    for k in range(1, len(sys.argv) - 1, 2): painted(sys.argv[k], sys.argv[k + 1])
    for name, f in (('tiara', tiara), ('veil', veil), ('hood', hood), ('quiver', quiver)): H.OUT = OUT + name; H.save(flat.build((f,)))
