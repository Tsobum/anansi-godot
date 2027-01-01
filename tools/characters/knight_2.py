# The male knight: blackened plate with golden lines, closed helmet with a crest, spiked shoulder plates, tabard, hip plates, full torn cloak.
# He wears the shared plate body, skirt and cloak (shared.py); only helmet and shoulder plates are his own. The picture is laid on the shared shapes directly, so he has no single model.
#   python3 tools/characters/knight_2.py PICTURE THREE_QUARTER_PICTURE     after shared.py: adds his two pieces to shared_heroes.glb, his look to looks.json, and paints knight_2_near|raid|far.webp
#   python3 tools/characters/knight_2.py                                   only the pieces and the look (shared.py does this itself)
# Under the closed helmet is no head. The cloak is painted with the cloth of the second picture.
import os, sys, json
import numpy as np
from PIL import Image, ImageDraw
from scipy.ndimage import binary_dilation, binary_erosion, distance_transform_edt, label
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rig, shared as K
V = rig.V; PX, FRONT, BACK, FLOOR = 69.3, 517, 1482, 1280       # pixels to a unit, the middle of both figures and the floor in the picture
DOWN = .75       # helmet and shoulders are drawn this much higher than they sit on the shared body
LOOK = ['body-plate', 'helmet-knight_2', 'cape-archer_2', 'skirt-all', 'shoulders-knight_2']; PLACE = {'helmet': (704, 0, 320, 704), 'shoulders': (576, 704, 448, 320)}
LV = 0
def pick(*a): return a[LV]
def half(s): return .5 * s + np.arcsin(np.clip(s, -1, 1)) / np.pi       # how far from the middle of the picture, going round a limb: less smeared at the sides than looking straight on
at = lambda x, t: np.interp(x, *zip(*sorted(t)))


class Piece:
    def __init__(s): s.p, s.b, s.t, s.px = [], [], [], []
    def add(s, P, T, skin, away, px=None):
        """away: a point inside, or a function of the middle of a triangle. px: where each corner is in the picture (else found by its place)."""
        o = len(s.p); s.p += [V(*q) for q in P]; s.b += [rig.four(skin(V(*q))) for q in P]; s.px += px or [(-1, -1)] * len(P)
        for a, b, c in T:
            A, B, C = (V(*P[i]) for i in (a, b, c)); n = np.cross(B - A, C - A)
            if n @ n < 1e-9: continue
            m = (A + B + C) / 3; s.t.append([o + i for i in ((a, b, c) if n @ (m - (away(m) if callable(away) else away)) > 0 else (a, c, b))])
    def grid(s, R, skin, away, closed=False):
        n = len(R[0]); s.add([q for r in R for q in r], [t for i in range(len(R) - 1) for j in range(n if closed else n - 1) for k in [(j + 1) % n] for t in ((i * n + j, i * n + k, (i + 1) * n + k), (i * n + j, (i + 1) * n + k, (i + 1) * n + j))], skin, away)
    def spike(s, foot, tip, r, n, skin, px):
        foot, tip = V(*foot), V(*tip); d = tip - foot; d /= np.linalg.norm(d); u = np.cross(d, V(0, .3, 1)); u /= np.linalg.norm(u); w = np.cross(d, u); q = [foot + r * (u * np.cos(a) + w * np.sin(a)) for a in 2 * np.pi * np.arange(n) / n]
        for i in range(n): s.add([q[i], q[(i + 1) % n], tip], [(0, 1, 2)], skin, foot, [px[1], px[2], px[0]])
    def done(s):
        p = np.array(s.p) * rig.SCALE; t = np.array(s.t); fn = np.cross(p[t[:, 1]] - p[t[:, 0]], p[t[:, 2]] - p[t[:, 0]]); key = np.unique(np.round(p, 4), axis=0, return_inverse=True)[1].ravel(); N = np.zeros((key.max() + 1, 3))
        for i in range(3): np.add.at(N, key[t[:, i]], fn)
        n = N[key]; n /= np.maximum(np.linalg.norm(n, axis=1), 1e-9)[:, None]; return {'p': p, 'n': n, 'way': n, 'shade': np.ones(len(p)), 'b': np.array(s.b, float), 'idx': t, 'px': np.array(s.px, float)}


def helmet():
    """Skull, pointed visor and flared neck guard in one, closed below; the crest."""
    o = Piece(); f = rig.only('Head'); W = [(15.9, .55), (15.55, 1.25), (15.0, 1.75), (14.2, 2.2), (13.2, 2.46), (12.4, 2.48), (11.5, 2.42), (10.95, 2.66), (9.8, 2.6)]
    X = pick((0, .33, .68, 1), (0, .5, 1), (0, 1)); A = pick((84, 102, 125, 152, 180), (95, 135, 180), (110, 180)); cols = [(x, None) for x in X] + [(None, a) for a in A]; cols += [(-x if x else x, -a if a else a) for x, a in cols[::-1] if x != 0 and a != 180]
    def point(c, y, low):
        x, a = c; w = at(y, W)
        if a is not None: y = max(y, 10.9 + .22 * max(0, abs(a) - 90) / 90) if low else y; return (w * np.sin(np.radians(a)), y - DOWN, 1.03 * w * np.cos(np.radians(a)))
        k = at(y, [(15.0, 0), (14.2, .35), (13.3, .85), (12.3, 1), (9.8, .9)]); e = 2.2 * x * min(1, w / 2.3)
        if low: e = 1.86 * x; y = 9.84 + .6 * abs(e)
        round_ = 1.03 * (max(w * w - e * e, 0)) ** .5; return (e, y - DOWN, round_ * (1 - k) + k * (3.1 - (abs(e) * .98)))
    Y = pick((15.9, 15.55, 15.0, 14.2, 13.3, 12.35, 11.6, 0), (15.9, 15.2, 14.0, 12.5, 0), (15.8, 14.2, 12.3, 0)); R = [[point(c, y or 10.95, not y) for c in cols] for y in Y]; o.grid(R, f, lambda m: V(0, min(m[1], 12.6), 0), True)
    n = len(cols); o.add(R[0] + [(0, 15.98 - DOWN, 0)], [(i, (i + 1) % n, n) for i in range(n)], f, V(0, 10, 0)); o.add(R[-1] + [(0, 9.0, 0)], [(i, (i + 1) % n, n) for i in range(n)], f, lambda m: m + V(0, 3, 0), [(517, 436)] * (n + 1))
    B = [(0, 14.95, 1.95), (.66, 15.6, .2), (0, 15.3, -1.5), (-.66, 15.6, .2)]; M = [(0, 15.95, .95), (.27, 16.15, 0), (0, 15.95, -.85), (-.27, 16.15, 0)]; R = [B, M] if LV == 0 else [B]; R = [[(x, y - DOWN, z) for x, y, z in r] for r in R]; c = V(0, 14.5, 0)
    if LV == 0: o.grid(R, f, lambda m: V(0, m[1] - .3, m[2] * .5), True)
    o.add(R[-1] + [(0, 16.95 - DOWN, -.35)], [(i, (i + 1) % 4, 4) for i in range(4)], f, c); return o.done()


def shoulders():
    """A domed plate over each shoulder, its inner edge standing up beside the neck, with a spike; the guard round each elbow with its point."""
    o = Piece(); T = [(2.38, 10.62, 1.62, 9.0, 1.3), (2.62, 10.12, 2.02, 8.42, 1.62), (3.2, 10.16, 2.94, 8.56, 1.68), (3.84, 9.8, 3.65, 8.72, 1.42), (4.2, 9.0, 4.14, 8.86, .95)]; T = [T[i] for i in pick(range(5), range(5), (0, 2, 4))]; Q = np.radians(np.linspace(-90, 90, pick(9, 7, 4)))
    for s in (1, -1):
        k = '.L' if s > 0 else '.R'; f = rig.shoulder(k); m = lambda x, y, z: (s * (x * 1.08 - .1), y - DOWN, z); R = [[m(bx + (tx - bx) * np.cos(q), by + (ty - by) * np.cos(q), d * np.sin(q)) for q in Q] for tx, ty, bx, by, d in T]; c = V(*m(2.7, 8.4, 0)); o.grid(R, f, c)
        g = lambda x, y: (FRONT - s * x * PX, FLOOR - y * PX)
        if LV == 2: continue
        o.add(R[-1] + [m(4.2, 8.7, 0)], [(i, i + 1, len(Q)) for i in range(len(Q) - 1)], f, c)
        for z in (.0,): o.spike(m(3.45, 9.55, z + .1), m(4.0, 10.55, z + .25), .36, 4, f, [(FRONT + s * x, y) for x, y in ((-271, 575), (-257, 612), (-236, 597))])
        e, h = rig.AT['Fore' + k], rig.AT['Hand' + k]; d = h - e; d /= np.linalg.norm(d); u = V(s, 0, 0) - d * d[0] * s; u /= np.linalg.norm(u); w = np.cross(u, d); n = pick(8, 6, 4); a = 2 * np.pi * (np.arange(n) + .5) / n
        o.grid([[e + d * t + r * (u * np.cos(q) + w * np.sin(q)) for q in a] for t, r in ((-.42, .9), (.1, 1.06), (.5, 1.2))], rig.only('Fore' + k), lambda p: e + d * ((p - e) @ d), True)
        o.spike(e + u * .9 - d * .05, e + u * 1.6 - d * .3, .42, 4, rig.only('Fore' + k), [(FRONT + s * x, y) for x, y in ((-343, 748), (-340, 790), (-318, 760))])
    return o.done()


def join():
    """His two pieces and his look, added to the shared file."""
    global LV
    M = K.load(K.OUT + 'shared_heroes.glb'); M = {k: m for k, m in M.items() if not k.endswith(tuple('knight_2_' + l for l in K.SIZE))}; own = {}
    for LV, lv in enumerate(K.SIZE):
        for s, make in (('helmet', helmet), ('shoulders', shoulders)): own[s + '-knight_2_' + lv] = K.unwrap(make(), PLACE[s], 'px')
    rig.write(K.OUT + 'shared_heroes.glb', {**{k: {**m, 'idx': m['idx'].ravel()} for k, m in M.items()}, **{k: {**{a: b for a, b in m.items() if a != 'px'}, 'idx': m['idx'].ravel()} for k, m in own.items()}})
    L = json.load(open(K.OUT + 'looks.json')); L['knight_2'] = LOOK; json.dump(L, open(K.OUT + 'looks.json', 'w'), indent=0); return {**M, **own}


def fill(a, good): i = distance_transform_edt(~good, return_distances=False, return_indices=True); return a[i[0], i[1]]
def sample(a, x, y):
    x, y = np.clip(x, 0, a.shape[1] - 1.01), np.clip(y, 0, a.shape[0] - 1.01); i, j = x.astype(int), y.astype(int); u, v = (x - i)[:, None], (y - j)[:, None]; return (a[j, i] * (1 - u) + a[j, i + 1] * u) * (1 - v) + (a[j + 1, i] * (1 - u) + a[j + 1, i + 1] * u) * v


# the arm: its line on the shared body, in the picture (from the middle, and height), half its width on the body and in the picture
ARM = [((2.4, 8.7), (205, 640), .95, 58), ((3.1, 7.5), (232, 738), .85, 50), ((3.62, 6.65), (281, 782), .85, 64), ((3.85, 5.8), (294, 850), .85, 50), ((4.05, 4.95), (319, 910), .78, 44), ((4.25, 4.1), (330, 962), .75, 50), ((4.4, 3.2), (350, 1030), .55, 26)]
def arm(x, y, wide=1.0):
    A = np.array([a[0] for a in ARM], float); B = np.array([a[1] for a in ARM], float); best = np.full(len(x), 1e9); X, Y = np.zeros(len(x)), np.zeros(len(x)); q = np.stack([x, y], 1)
    for i in range(len(A) - 1):
        d = A[i + 1] - A[i]; l = np.linalg.norm(d); t = np.clip((q - A[i]) @ d / l ** 2, 0, 1); r = q - A[i] - t[:, None] * d; far = np.linalg.norm(r, axis=1); side = np.sign(r @ V(-d[1], d[0])); e = B[i + 1] - B[i]; n = V(-e[1], e[0]) / np.linalg.norm(e); n = n * np.sign(n[0])
        h = ARM[i][2] * (1 - t) + ARM[i + 1][2] * t; w = ARM[i][3] * (1 - t) + ARM[i + 1][3] * t; s = half(np.clip(side * far / (h * wide), -1, 1)) * w * .9; k = far < best; best[k] = far[k]; X[k] = (B[i][0] + t * e[0] + s * n[0])[k]; Y[k] = (B[i][1] + t * e[1] + s * n[1])[k]
    return X, Y


def paint(pieces, path, other):
    a = np.array(Image.open(path).convert('RGB')).astype(float); lab, _ = label(a.min(2) > 200); paper = lab == lab[2, 2]; c = fill(a, binary_erosion(~paper, iterations=9)); dark = np.array(Image.open(other).convert('RGB')).astype(float); dark = fill(dark, ~binary_dilation(dark.min(2) > 175, iterations=8))       # without the hole in the cloth
    def both(x, y, z): w = np.clip(.5 + z * 5, 0, 1)[:, None]; return sample(c, FRONT + x, y) * w + sample(c, BACK - x, y) * (1 - w)       # x from the middle towards his left
    def body(q, n, w):
        s = np.sign(q[:, 0]) + (q[:, 0] == 0); x = abs(q[:, 0]); y = at(q[:, 1], [(9.25, 574), (8.5, 662), (7.2, 752), (5.9, 838), (5.3, 878), (4.7, 912), (4.0, 950)]); wide = at(q[:, 1], [(9.3, 1.3), (8.6, 2.0), (7.5, 2.5), (6, 2.35), (4.5, 2.3)]); X = half(np.clip(x / wide, 0, 1)) * at(y, [(574, 86), (610, 100), (650, 103), (690, 126), (740, 150), (800, 138), (838, 132), (880, 136), (950, 145)]); z = n[:, 2].copy()
        l = (w[:, 1] > .5) & (q[:, 1] < 4.1); ly = at(q[:, 1], [(4.1, 1004), (3.3, 1036), (2.45, 1096), (1.6, 1162), (1.0, 1206), (.45, 1246), (0, 1274)]); k = half(np.clip((x - 1.62) / 1.02, -1, 1)); X[l] = (at(ly, [(1004, 122), (1096, 122), (1162, 113), (1206, 116), (1250, 128)]) + k * at(ly, [(1004, 46), (1096, 50), (1206, 48), (1250, 56)]))[l]; y[l] = ly[l]
        r = w[:, 0] > .4; u, v = arm(x, q[:, 1]); X[r] = u[r]; y[r] = v[r]; return both(s * X, y, z), np.full(len(q), 255.)
    def head(q, n, w):
        u = q[:, 1] + DOWN; y = FLOOR - u * PX; a = np.arctan2(abs(q[:, 0]), q[:, 2]); s = np.sin(a); X = half(s) * at(u, [(15.9, .9), (15.5, 1.3), (15.0, 1.8), (14.2, 2.22), (13.2, 2.42), (12.5, 2.58), (11.8, 2.48), (10.9, 2.5), (9.8, 2.5)]) * PX; k = (u > 15.3) & (abs(q[:, 0]) < .8); X = np.where(k, np.minimum(abs(q[:, 0]) * PX, at(u, [(17, 1), (16.3, 16), (15.8, 40), (15.3, 50)])), X); return both(np.sign(q[:, 0]) * X, np.maximum(y, 118), np.where(k, n[:, 2], q[:, 2] - .15)), np.full(len(q), 255.)
    def plates(q, n, w):
        s = np.sign(q[:, 0]); x = (abs(q[:, 0]) + .1) / 1.08; k = np.clip((x - 2.9) / 1.3, 0, 1); X = np.where(x > 2.9, 2.9 + 1.13 * half(k), x) * PX; y = FLOOR - (q[:, 1] + DOWN) * PX; r = q[:, 1] < 7.3; u, v = arm(abs(q[:, 0]), q[:, 1], 1.4); X[r] = (u + (u - 281) * .08)[r]; y[r] = v[r]; return both(s * X, y, n[:, 2]), np.full(len(q), 255.)
    def skirt(q, n, w):
        y = FLOOR - q[:, 1] * PX; s = np.sin(np.arctan2(q[:, 0], q[:, 2])); X = half(s) * at(y, [(867, 168), (950, 205), (1045, 214), (1185, 295)]); d = abs(X); f = q[:, 2] > 0
        hem = np.where(f, at(d, [(0, 1188), (66, 1156), (71, 1150), (72, 1016), (120, 1014), (138, 1020), (216, 1048)]), at(d, [(0, 1148), (30, 1140), (38, 1150), (48, 1105), (60, 1136), (75, 1126), (91, 1150), (93, 1024), (120, 1016), (138, 1022), (216, 1048)])); return both(X, y, q[:, 2]), 255. * (y < hem)
    def cape(q, n, w):
        x, y = q[:, 0], q[:, 1]; u = np.clip(abs(x) / at(y, [(.7, 3.95), (5, 3.1), (8.5, 2.2)]), 0, 1); v = np.clip((8.5 - y) / 7.7, 0, 1); C = np.array([(738, 1120), (668, 1150), (492, 1620), (712, 1612)]) * 2000 / 1932; p = ((1 - u) * (1 - v))[:, None] * C[0] + (u * (1 - v))[:, None] * C[1] + (u * v)[:, None] * C[2] + ((1 - u) * v)[:, None] * C[3]       # the cloth seen under his right arm is half of the cloak
        col = sample(dark, p[:, 0], p[:, 1]); col = np.minimum(col, 150) * 1.12 + 5; hem = at(x, [(-4, .75), (-3.6, 1.5), (-3.2, 1.0), (-2.7, 1.35), (-2.45, 1.95), (-2.2, 1.1), (-1.5, 1.3), (-1.1, .95), (-.6, 1.25), (-.35, 1.7), (-.1, 1.05), (.7, 1.3), (1.2, .95), (1.55, 1.55), (1.8, 1.15), (2.5, 1.3), (2.9, 1.0), (3.2, 1.8), (3.45, 1.2), (4, .8)]); col[(y < hem + .07)] = (34, 28, 28); return col * np.where(n[:, 2] > .05, .62, 1)[:, None], 255. * (y > hem)
    ids = [[i for i, b in enumerate(rig.NAMES) if b[:3] in g] for g in (('Arm', 'For', 'Han'), ('Thi', 'Cal', 'Foo'))]
    for lv, small in K.SIZE.items():
        N = 1024 if lv == 'near' else small * 2; pic = np.zeros((N, N, 4)); got = np.zeros((N, N), bool)
        for name, f in zip(LOOK, (body, head, cape, skirt, plates)):
            m = pieces[name + '_' + lv]; w = np.stack([sum(np.isin(m['b'][:, i], g) * m['b'][:, 4 + i] for i in range(4)) / m['b'][:, 4:].sum(1) for g in ids] + [np.zeros(len(m['p']))], 1); P, pos, nor = K.texels(m, N); _, _, w = K.texels({**m, 'n': w}, N); nor /= np.maximum(np.linalg.norm(nor, axis=1), 1e-6)[:, None]; rgb, al = f(pos / rig.SCALE, nor, w)
            if 'px' in m: _, _, e = K.texels({**m, 'n': np.hstack([m['px'], np.zeros((len(m['p']), 1))])}, N); k = e[:, 0] >= 0; rgb[k] = sample(c, e[k, 0], e[k, 1])
            P = np.clip(P, 0, N - 1); pic[P[:, 1], P[:, 0], :3] = rgb; pic[P[:, 1], P[:, 0], 3] = al; got[P[:, 1], P[:, 0]] = True
        i = distance_transform_edt(~got, return_distances=False, return_indices=True); pic = pic[i[0], i[1]]; pic = pic if N == small else pic.reshape(small, 2, small, 2, 4).mean((1, 3)); Image.fromarray(np.uint8(np.clip(pic, 0, 255).round()), 'RGBA').save(K.OUT + 'knight_2_' + lv + '.webp', quality=92, method=4, exact=True)


if __name__ == '__main__':
    M = join(); print('knight_2', '/'.join(str(sum(len(M[n + '_' + lv]['idx']) for n in LOOK if n + '_' + lv in M)) for lv in K.SIZE))
    if len(sys.argv) > 2: paint(M, *sys.argv[1:3])
