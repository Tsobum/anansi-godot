# Four-legged raiders: one skeleton with its own walk, stand, bite and blow of the paw, and every beast's model and sheet of paint made from the owner's pictures (side, front, back).
#   python3 tools/characters/beast.py shadow_feral SIDE FRONT BACK THREE_QUARTER     writes assets/figures/beasts/beasts.glb and shadow_feral_near|raid|far.webp
# Units: a hundredth of the side picture, feet at 0, facing +z, his left is +x. Without SIDE only the model.
import os, sys, math
import numpy as np
from PIL import Image
from scipy.ndimage import binary_dilation, binary_erosion, distance_transform_edt, gaussian_filter, label
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rig, shared as K, knight_2 as Q
from knight_2 import half, fill, sample
from moves import turn, quat
V = rig.V; OUT = os.path.dirname(os.path.abspath(__file__)) + '/../../assets/figures/beasts/'; rig.SCALE = .129
at = lambda x, y: V(0, (1600 - y) / 100, (950 - x) / 100)       # a place in the side picture
B = {'Hips': (None, at(1380, 930)), 'Spine': ('Hips', at(1130, 930)), 'Chest': ('Spine', at(880, 930)), 'Head': ('Chest', at(560, 920)), 'Jaw': ('Head', at(400, 1060)), 'Tail1': ('Hips', at(1510, 900)), 'Tail2': ('Tail1', at(1670, 985)), 'Tail3': ('Tail2', at(1820, 850))}
for s, k in ((1, '.L'), (-1, '.R')):
    side = lambda x, y, w: at(x, y) + V(s * w, 0, 0)
    B.update({'Arm' + k: ('Chest', side(800, 960, 1.5)), 'Fore' + k: ('Arm' + k, side(865, 1220, 1.5)), 'Paw' + k: ('Fore' + k, side(830, 1490, 1.45)), 'Thigh' + k: ('Hips', side(1410, 950, 1.3)), 'Calf' + k: ('Thigh' + k, side(1440, 1190, 1.3)), 'Foot' + k: ('Calf' + k, side(1660, 1345, 1.3)),
              'Smoke1' + k: ('Chest', side(640, 830, 1.5)), 'Smoke2' + k: ('Smoke1' + k, side(1060, 625, 2.9))})
rig.BONES, rig.NAMES, rig.AT = B, list(B), {k: v[1] for k, v in B.items()}; AT = rig.AT
ramp, mix, only = rig.ramp, rig.mix, rig.only; BIG, NECK, EYES = 1.0, at(520, 950), 1.0       # how much larger than drawn head and eyes are
LV = 0
def pick(*a): return a[LV]


# ---------------------------------------------------------------- shape
SIDE, FRONT, BACK, TORSO, LEG, HEAD, CREST, EAR = range(8)       # how a corner finds its paint; the first three: a place in that picture
def torso(q):
    z = q[2]; return mix({'Hips': 1.0}, {'Spine': 1.0}, ramp(z, -3.8, -2.2)) if z < -2.2 else mix({'Spine': 1.0}, {'Chest': 1.0}, ramp(z, -1.6, .4)) if z < 2.6 else mix({'Chest': 1.0}, {'Head': 1.0}, .8 * ramp(z, 2.8, 4.2))
class Beast(Q.Piece):
    def __init__(s): super().__init__(); s.how, s.k = [], []
    def loft(s, rings, n, skin, how, big=1.0, px=None, caps=(True, True)):
        """rings: middle, across, up (vectors), squareness; px(corner, middle) -> place in a picture."""
        P, M = [], []
        for c, x, y, sq in rings:
            for j in range(n): a = 2 * np.pi * (j + .5) / n; u, v = np.sin(a), np.cos(a); f = (abs(u) ** sq + abs(v) ** sq) ** (-1 / sq); P.append(c + (x * u + y * v) * f); M.append(c)
        m = len(rings); T = [t for i in range(m - 1) for j in range(n) for k in [(j + 1) % n] for t in ((i * n + j, i * n + k, (i + 1) * n + k), (i * n + j, (i + 1) * n + k, (i + 1) * n + j))]; C = [(i // n, min(i // n + 1, m - 1)) for i in range(len(P))]
        for e, o in ((0, caps[0]), (m - 1, caps[1])):
            if o: P.append(rings[e][0]); M.append(rings[e][0]); T += [(e * n + j, e * n + (j + 1) % n, len(P) - 1) for j in range(n)]
        mids = [r[0] for r in rings]; o = len(s.p); g = [(mids[min(t[0] // n, m - 1)] + mids[min(t[2] // n, m - 1)]) / 2 for t in T]; g = [(mids[1] if t[2] == m * n and caps[0] else mids[-2]) if t[2] >= m * n else q for t, q in zip(T, g)]
        for t, q in zip(T, g): s.raw(P, t, q, o)
        s.p += P; s.b += [rig.four(skin(q)) for q in P]; s.px += [px(q, c) if px else (0, 0) for q, c in zip(P, M)]; s.how += [how] * len(P); s.k += [big] * len(P)
    def raw(s, P, t, away, o):
        A, C, D = (P[i] for i in t); n = np.cross(C - A, D - A)
        if n @ n > 1e-9: s.t.append([o + i for i in (t if n @ ((A + C + D) / 3 - away) > 0 else t[::-1])])
    def card(s, P, T, skin, how, px, away, big=1.0):
        o = len(s.p); P = [V(*q) for q in P]
        for t in T: s.raw(P, t, V(*away), o)
        s.p += P; s.b += [rig.four(skin(q)) for q in P]; s.px += px; s.how += [how] * len(P); s.k += [big] * len(P)
    def done(s):
        m = super().done(); m['px'] = np.hstack([m['px'], np.array(s.how, float)[:, None]]); m['k'] = np.array(s.k, float); return m
def level(x, y, w, h, z, sq=2.2): return at(x, y) + V(w, 0, 0), V(h, 0, 0), V(0, 0, z), sq       # a level ring of a leg
def curve(o, M, R, n, skin, tip=True, big=1.0):
    """A tube along points, painted as it lies in the side picture."""
    M = [V(*q) for q in M]; rings = []
    for i, c in enumerate(M): d = M[min(i + 1, len(M) - 1)] - M[max(i - 1, 0)]; d /= np.linalg.norm(d); a = np.cross(V(0, 1, 0) if abs(d[1]) < .9 else V(0, 0, 1), d); a /= np.linalg.norm(a); rings.append((c, a * R[i], np.cross(d, a) * R[i], 2.0))
    o.loft(rings, n, skin, SIDE, big, lambda q, c: (950 - 100 * (c[2] + (q[2] - c[2]) * .75), 1600 - 100 * (c[1] + (q[1] - c[1]) * .75)), (False, tip))


TRUNK = [(520, 760, 1130, 1.5), (600, 700, 1240, 1.95), (720, 690, 1285, 2.25), (860, 742, 1250, 2.2), (1000, 785, 1220, 2.05), (1150, 788, 1185, 2.0), (1300, 785, 1165, 2.08), (1420, 815, 1150, 2.0), (1500, 868, 1115, 1.65), (1552, 930, 1045, .9)]
ARM = [(790, 900, 1.55, .72, 1.3), (815, 1050, 1.62, .86, 1.42), (850, 1200, 1.58, .78, 1.05), (845, 1320, 1.54, .68, .8), (828, 1440, 1.5, .6, .68), (800, 1520, 1.48, .74, .95), (778, 1570, 1.48, .88, 1.08), (776, 1600, 1.48, .84, 1.02)]
HIND = [(1390, 845, 1.0, .5, .85), (1425, 1020, 1.34, .92, 1.45), (1465, 1160, 1.34, .84, 1.3), (1560, 1270, 1.32, .64, .9), (1655, 1370, 1.3, .48, .56), (1664, 1470, 1.32, .48, .58), (1645, 1535, 1.38, .66, .88), (1640, 1572, 1.4, .74, .95), (1640, 1600, 1.4, .7, .9)]
def front(x, y): return 965 + x * 150, 500 + (y - 735) * 1.5       # from his own place (x across, y down the side picture) to the front picture
def grow(q): return NECK + (V(*q) - NECK) * BIG


def shadow_feral():
    o = Beast(); I = pick(range(10), (0, 2, 3, 5, 7, 8, 9), (0, 2, 5, 7, 9)); o.loft([(at(x, (a + b) / 2), V(w, 0, 0), V(0, (b - a) / 200, 0), 2.3) for x, a, b, w in [TRUNK[i] for i in I]], pick(14, 9, 6), torso, TORSO)
    for s, k in ((1, '.L'), (-1, '.R')):
        f = lambda q: mix({'Chest': 1.0}, {'Arm' + k: 1.0}, ramp(-q[1], -7.0, -5.2)) if q[1] > 5.2 else mix({'Arm' + k: 1.0}, {'Fore' + k: 1.0}, ramp(-q[1], -4.5, -3.1)) if q[1] > 2.2 else mix({'Fore' + k: 1.0}, {'Paw' + k: 1.0}, ramp(-q[1], -1.7, -.9))
        g = lambda q: mix({'Hips': 1.0}, {'Thigh' + k: 1.0}, ramp(-q[1], -7.1, -5.4)) if q[1] > 5.4 else mix({'Thigh' + k: 1.0}, {'Calf' + k: 1.0}, ramp(-q[1], -4.8, -3.5)) if q[1] > 3.3 else mix({'Calf' + k: 1.0}, {'Foot' + k: 1.0}, ramp(-q[1], -3.0, -2.1))
        for R, h, J in ((ARM, f, pick(range(8), (0, 1, 3, 4, 6, 7), (0, 2, 4, 7))), (HIND, g, pick(range(9), (0, 1, 2, 4, 6, 8), (0, 2, 4, 8)))): o.loft([level(x, y, s * w, a, z) for x, y, w, a, z in [R[i] for i in J]], pick(9, 6, 4), h, LEG)
        # the two arms of smoke that grow from his shoulders, with a thin flame beside each
        M = [(640, 850, 1.3, .6), (740, 730, 1.9, .48), (880, 655, 2.5, .42), (1010, 652, 2.95, .42), (1100, 590, 3.2, .44), (1142, 482, 3.3, .42), (1230, 420, 3.15, .38), (1350, 408, 3.0, .33), (1470, 452, 3.05, .26), (1570, 440, 3.3, .18), (1638, 382, 3.5, .12), (1622, 325, 3.5, .08), (1690, 300, 3.4, .01)]; M = [M[i] for i in pick(range(13), (0, 2, 4, 5, 7, 9, 10, 12), (0, 3, 5, 8, 12))]
        smoke = lambda q: mix({'Chest': 1.0}, {'Smoke1' + k: 1.0}, ramp(-q[2], -3.3, -2.2)) if q[2] > 1.2 else mix({'Smoke1' + k: 1.0}, {'Smoke2' + k: 1.0}, ramp(-q[2], .2, 2.2)); curve(o, [at(x, y) + V(s * w, 0, 0) for x, y, w, _ in M], [m[3] for m in M], pick(7, 5, 3), smoke)
        if LV < 2:
            for L in ([(790, 690, 2.2, .1), (850, 620, 2.5, .2), (950, 590, 2.7, .15), (1000, 555, 2.8, .09), (1005, 515, 2.9, .05), (1035, 490, 2.9, .01)], [(1150, 660, 3.0, .2), (1220, 620, 2.8, .15), (1270, 555, 2.7, .09), (1335, 518, 2.6, .01)]): curve(o, [at(x, y) + V(s * w, 0, 0) for x, y, w, _ in L], [l[3] for l in L], 3, smoke)
            # smoke behind the hind paws
            c = [at(x, y) + V(s * 1.45, 0, 0) for x, y in ((1690, 1585), (1870, 1585), (1870, 1035), (1690, 1035))]; [o.card([q + V(w, 0, 0) for q in c], [(0, 1, 2), (0, 2, 3)], only('Foot' + k), SIDE, [(1690, 1585), (1870, 1585), (1870, 1035), (1690, 1035)], (-w * 900, 3, -8)) for w in (.02, -.02)]
    T = [(1490, 905, .5), (1560, 955, .45), (1660, 984, .42), (1745, 962, .41), (1810, 890, .4), (1822, 800, .4), (1785, 710, .42), (1720, 655, .47), (1640, 640, .5), (1590, 650, .38), (1545, 672, .04)]; T = [T[i] for i in pick(range(11), (0, 2, 4, 6, 8, 10), (0, 2, 4, 7, 10))]
    curve(o, [at(x, y) for x, y, _ in T], [t[2] for t in T], pick(8, 5, 4), lambda q: mix({'Hips': 1.0}, {'Tail1': 1.0}, ramp(-q[2], 5.2, 6.0)) if q[2] > -6.4 else mix({'Tail1': 1.0}, {'Tail2': 1.0}, ramp(-q[2], 6.6, 7.8)) if q[1] < 7.0 else mix({'Tail2': 1.0}, {'Tail3': 1.0}, ramp(q[1], 7.0, 8.2)))
    # head: skull with cheeks and muzzle in one, lower jaw, the drawn mouth between them, four fangs, ears, and the fur that stands out round the cheeks
    f = only('Head'); W = [(560, 905, 1.55, 1.55), (470, 905, 2.02, 1.82), (390, 900, 2.0, 1.8), (315, 905, 1.7, 1.62), (262, 915, 1.35, 1.22), (212, 945, 1.0, .88), (165, 968, .84, .66), (140, 975, .62, .46)]; W = [W[i] for i in pick(range(8), (0, 1, 2, 4, 6, 7), (0, 2, 4, 7))]
    o.loft([(grow(at(x, y)), V(w, 0, 0) * BIG, V(0, h, 0) * BIG, 2.4) for x, y, w, h in W], pick(16, 10, 6), f, HEAD, 1.9)
    jaw = only('Jaw'); J = [(400, 1095, .72, .42), (300, 1125, .66, .36), (235, 1133, .52, .32), (212, 1135, .36, .22)]; J = [J[i] for i in pick(range(4), (0, 1, 3), (0, 3))]; o.loft([(grow(at(x, y)), V(w, 0, 0) * BIG, V(0, h, 0) * BIG, 2.6) for x, y, w, h in J], pick(10, 6, 4), jaw, HEAD, 1.9)
    if LV < 2: P = [(x, y) for y in (1012, 1122) for x in (-.66, 0, .66)]; o.card([grow(at(305, y) + V(x, 0, 0)) for x, y in P], [(0, 1, 4), (0, 4, 3), (1, 2, 5), (1, 5, 4)], lambda q: {'Head': .5, 'Jaw': .5}, FRONT, [front(x, y) for x, y in P], grow(at(900, 1060)), 1.6)
    for s in (1, -1):
        for x, y, l, w, r, b in ((196, 1015, .52, .5, .13, 'Head'), (226, 1112, -.42, .42, .11, 'Jaw'))[:pick(2, 2, 0)]:
            c = at(x, y) + V(s * w, 0, 0); r_ = [c + V(r * np.sin(a), 0, r * np.cos(a)) for a in 2 * np.pi * np.arange(4) / 4]; px = (965 + s * (66 if l > 0 else 50), 985 if l > 0 else 1040); o.card([grow(q) for q in r_ + [c - V(0, l, 0)]], [(i, (i + 1) % 4, 4) for i in range(4)], only(b), FRONT, [(px[0] + d, px[1]) for d in (-5, 0, 5, 0)] + [(px[0], px[1] + (12 if l > 0 else -12))], grow(c + V(0, l * .1, 0)))
        E = [(1.05, 790), (1.18, 712), (1.55, 690), (1.92, 738), (1.9, 860)]; z = [430, 440, 447, 440, 420]; e = [grow(at(a, y) + V(s * x, 0, 0)) for (x, y), a in zip(E, z)]; c = grow(at(470, 810) + V(s * 1.5, 0, 0)); n = len(e)
        o.card(e + [grow(at(452, 800) + V(s * 1.5, 0, 0))], [(i, i + 1, n) for i in range(n - 1)], f, EAR, [(0, 0)] * (n + 1), grow(at(700, 800)), 1.5); o.card(e + [c + V(0, .1, -.55)], [(i, i + 1, n) for i in range(n - 1)], f, EAR, [(0, 0)] * (n + 1), grow(at(100, 700)), 1.2)
        if LV < 2:
            F = [(1.35, 760), (2.35, 760), (1.35, 1130), (2.35, 1130)]; G = [grow(at(a, y) + V(s * x, 0, 0)) for (x, y), a in zip(F, (400, 470, 400, 470))]
            for way in (1, -1): o.card([q + V(0, 0, .02 * way) for q in G], [(0, 1, 3), (0, 3, 2)], f, FRONT, [front(s * x, y) for x, y in F], G[0] + V(0, 0, -9 * way), 1.2)
    # the hair that stands up along his neck and shoulders
    C = [(600, 700), (700, 690), (800, 715), (905, 760)]; C = C if LV == 0 else [C[0], C[3]]; P = [at(x, y + .25 * 100) for x, y in C] + [at(x + 22, y - 115) for x, y in C]; n = len(C); px = [(540 + (x - 600) * 1.3, 815 - (x - 600) * .36) for x, _ in C]; px = px + [(u + 12, v - 165) for u, v in px]
    if LV < 2:
        for s in (1, -1): o.card([q + V(s * .02, 0, 0) for q in P], [t for i in range(n - 1) for t in ((i, i + 1, n + i + 1), (i, n + i + 1, n + i))], torso, CREST, px, (-9 * s, 8, 2))
    return o.done()


# ---------------------------------------------------------------- paint
def green(a, c=(.42, 1.12, .36)):
    """The purple marks, in green; grey fur and the pink of nose and mouth stay."""
    r, g, b = a[..., 0], a[..., 1], a[..., 2]; k = np.clip((np.minimum(r, b) - g - 9) / 42, 0, 1) * np.clip((b - r * .9) / 12, 0, 1); k = np.maximum(k, np.clip((b - g - 26) / 30, 0, 1) * (r > g * .88)); v = np.maximum(b, r)[..., None]; return a * (1 - k[..., None]) + np.clip(v * np.array(c), 0, 255) * k[..., None]
def double(a, x, y):
    """An eye EYES times as large, its surroundings drawn together."""
    if EYES == 1: return a
    Y, X = np.mgrid[y - 120:y + 121, x - 150:x + 151]; u, v = X - x, Y - y; r = np.hypot(u / 148, v / 116); f = 1 / EYES + (1 - 1 / EYES) * np.clip((r - .52) / .48, 0, 1) ** 1.2; o = a.copy(); o[Y, X] = sample(a, (x + u * f).ravel(), (y + v * f).ravel()).reshape(*X.shape, 3); return o


def paint_shadow_feral(m, paths):
    side, face, rump, three = (green(np.array(Image.open(p).convert('RGB').resize((1932, 1932), Image.LANCZOS)).astype(float)) for p in paths)
    def clean(a, n=7, keep=None): solid = a.min(2) < 150; lab, c = label(solid); big = np.bincount(lab.ravel()); big[0] = 0; ok = binary_erosion(distance_transform_edt(lab != big.argmax()) < 4, iterations=n); return fill(a, ok if keep is None else ok & keep)
    Y, X = np.mgrid[:1932, :1932]; raw = side.copy(); arms = fill(side, binary_erosion(side.min(2) < 105, iterations=3)); body = clean(side, 6, ~((X < 560) & (Y > 690)) & (a_smoke(X, Y))); back = clean(rump); chest = clean(face, 7, ~((X > 625) & (X < 1305) & (Y < 1170))); face = double(double(face, 855, 748), 1075, 748); head = clean(face, 5)
    for lv, small in K.SIZE.items():
        N = 1024 if lv == 'near' else small * 2; pic = np.zeros((N, N, 4)); p_ = m[lv]; P, pos, nor = K.texels(p_, N); nor /= np.maximum(np.linalg.norm(nor, axis=1), 1e-6)[:, None]; _, _, e = K.texels({**p_, 'n': p_['px']}, N); how = np.round(e[:, 2]).astype(int); q = pos / rig.SCALE; col = np.zeros((len(P), 4)); col[:, 3] = 255; x, y, z = q.T; sx, sy = 950 - 100 * z, 1600 - 100 * y
        k = how == SIDE; c = sample(raw, e[k, 0], e[k, 1]); near = sample(arms, e[k, 0], e[k, 1]); far = (e[k, 0] > 1685) & (e[k, 1] > 1030); col[k, :3] = c; col[k, 3] = np.where(far, 255. * (c.min(1) < 165), 255); col[k, :3] = np.where(far[:, None], c, near)
        k = how == FRONT; c = sample(face, e[k, 0], e[k, 1]); col[k, :3] = c; edge = abs(e[k, 0] - 965) > 190; col[k, 3] = np.where(edge, 255. * (c.min(1) < 236) * inside(e[k, 0], e[k, 1]), 255)
        k = how == CREST; c = sample(three, e[k, 0], e[k, 1]); col[k, :3] = np.minimum(c, 130); col[k, 3] = 255. * (c.min(1) < 125)
        k = how == TORSO; T = np.array(TRUNK, float); a, b = (np.interp(sx[k], T[:, 0], T[:, i]) for i in (1, 2)); mid = (a + b) / 2; s = half((sy[k] - mid) / ((b - a) / 2)) * (b - a) / 2 * .95; c = sample(body, sx[k], mid + s); n = nor[k]
        t = np.clip((n[:, 2] - .55) / .2, 0, 1)[:, None]; c = c * (1 - t) + sample(chest, 965 + x[k] * 159, 1850 - y[k] * 159) * t; t = np.clip((-n[:, 2] - .5) / .25, 0, 1)[:, None]; col[k, :3] = c * (1 - t) + sample(back, 965 - x[k] * 128, 1830 - y[k] * 128) * t
        for R, g in ((ARM, sx < 1100), (HIND, sx >= 1100)): k = (how == LEG) & g; R = np.array(R); mid, d = np.interp(sy[k], R[:, 1], R[:, 0]), np.interp(sy[k], R[:, 1], R[:, 4]) * 100; w = np.interp(sy[k], R[:, 1], R[:, 2]); c = sample(body, mid + half((sx[k] - mid) / d) * d * .84, sy[k]); col[k, :3] = c * np.where(abs(x[k]) < w, .72, 1)[:, None]       # darker on the inner side
        h = (q - NECK) / BIG + NECK; hx, hy, hz = h[:, 0], 1600 - 100 * h[:, 1], h[:, 2]; k = how == HEAD; u = abs(hx[k]); t = np.clip((u - .9) / .4, 0, 1) * (.5 * np.clip((u - 1.3) / .7, 0, 1) + .5 * np.clip((6.6 - hz[k]) / 1.7, 0, 1)); X_ = np.minimum(u, 1.3) + .75 * t; s = np.sign(hx[k]); fx, fy = front(s * X_, hy[k]); c = sample(head, fx, fy); n = nor[k]
        t = (np.clip((abs(n[:, 0]) - .72) / .15, 0, 1) * (hz[k] > 6.45) * (hy[k] > 950))[:, None]; c = c * (1 - t) + sample(raw, 950 - 100 * hz[k], hy[k]) * t; t = np.clip(-n[:, 2] * 3 - .6, 0, 1)[:, None]; col[k, :3] = c * (1 - t) + sample(back, 965 - hx[k] * 129, 410 + (hy[k] - 735) * 1.29) * t
        k = how == EAR; t = np.clip(nor[k, 2] * 4 + .5, 0, 1)[:, None]; fx, fy = front(hx[k], hy[k] + 20); col[k, :3] = sample(head, fx, np.maximum(fy, 480)) * t + sample(back, 965 - np.sign(hx[k]) * (abs(hx[k]) * 129 - 20), np.maximum(395, 410 + (hy[k] - 712) * 1.29)) * (1 - t)
        P = np.clip(P, 0, N - 1); got = np.zeros((N, N), bool); pic[P[:, 1], P[:, 0]] = col; got[P[:, 1], P[:, 0]] = True; i = distance_transform_edt(~got, return_distances=False, return_indices=True); pic = pic[i[0], i[1]]; pic = pic if N == small else pic.reshape(small, 2, small, 2, 4).mean((1, 3)); Image.fromarray(np.uint8(np.clip(pic, 0, 255).round()), 'RGBA').save(OUT + 'shadow_feral_' + lv + '.webp', quality=92, method=4, exact=True)
def a_smoke(X, Y): return Y > np.interp(X, [0, 560, 860, 920, 1932], [690, 690, 740, 780, 780])       # the smoke above his back is no fur
def inside(x, y):
    """The outline of his head in the front picture, with tips of fur."""
    return abs(x - 965) < np.interp(y, [560, 640, 700, 760, 800, 850, 900, 960, 1000, 1050, 1100, 1130], [235, 255, 292, 318, 326, 318, 300, 284, 262, 225, 150, 60]) + 16 * (abs(y / 34 % 1 - .5) * 4 - 1)


# ---------------------------------------------------------------- movements: degrees about x (+: what hangs down swings back, what looks ahead dips), y, z for each bone; the body is set so that the lowest paw is on the ground
def pose(d):
    G, O = {}, {}
    for k, (p, c) in B.items():
        x, y, z = d.get(k, (0, 0, 0)); r = turn((0, 1, 0), y) @ turn((1, 0, 0), x) @ turn((0, 0, 1), z); O[k] = r; G[k] = (r, c.copy()) if p is None else (G[p][0] @ r, G[p][1] + G[p][0] @ (c - B[p][1]))
    return O, G
SOLES = [(b + k, V(s * w, 0, (950 - x) / 100)) for s, k in ((1, '.L'), (-1, '.R')) for b, w, x in (('Paw', 1.48, 690), ('Paw', 1.48, 860), ('Foot', 1.4, 1560), ('Foot', 1.4, 1720))]
def clip(n, f, free=(), loop=True):
    R, H = {k: [] for k in B}, []
    for i in range(n + 1):
        d, move = f(i / n); O, G = pose(d); low = min((G[b][1] + G[b][0] @ (q - AT[b]))[1] for b, q in SOLES if b not in free); [R[k].append(quat(O[k])) for k in B]; H.append((AT['Hips'] + V(0, move[0] - low, move[1])) * rig.SCALE)
    for k in B:
        for i in range(1, n + 1):
            if R[k][i] @ R[k][i - 1] < 0: R[k][i] = -R[k][i]
    return np.arange(n + 1) / 30, {k: np.array(v) for k, v in R.items()}, np.array(H)
S_ = lambda t: math.sin(2 * math.pi * t); ease = lambda t: t * t * (3 - 2 * t)
def keys(t, *K_): i = max(j for j, k in enumerate(K_) if k[0] <= t + 1e-9); a, b = K_[i], K_[min(i + 1, len(K_) - 1)]; return a[1] + (b[1] - a[1]) * (ease((t - a[0]) / (b[0] - a[0])) if b[0] > a[0] else 0)
def flow(t, much=1.0):
    d = {'Tail1': (3 * S_(t), 12 * S_(t), 0), 'Tail2': (4 * S_(t - .15), 14 * S_(t - .15), 0), 'Tail3': (6 * S_(t - .3), 16 * S_(t - .3), 0)}
    for s, k in ((1, '.L'), (-1, '.R')): d['Smoke1' + k] = (7 * much * S_(t + .1 * s), 5 * s * S_(t + .2), 0); d['Smoke2' + k] = (11 * much * S_(t - .22 + .1 * s), 9 * s * S_(t), 0)
    return d
def stand(t): b = S_(t); return {**flow(t), 'Chest': (1.2 * b, 0, 0), 'Head': (4 - 2.2 * b, 3 * S_(t + .2), 0), 'Jaw': (3 + 3 * b, 0, 0), 'Arm.L': (-1.2 * b, 0, 0), 'Arm.R': (-1.2 * b, 0, 0)}, (0, 0)
def walk(t):
    d = {**flow(t), 'Hips': (1.5 * S_(2 * t), 3.5 * S_(t), 2.5 * S_(t)), 'Spine': (0, -3 * S_(t), 0), 'Chest': (-1.5 * S_(2 * t + .2), -4 * S_(t + .1), -3 * S_(t + .1)), 'Head': (4 + 2 * S_(2 * t + .3), 3 * S_(t), 0), 'Jaw': (2, 0, 0)}
    for k, o in (('.L', 0), ('.R', .5)):
        for hind in (1, 0):
            p = (t + o + (0 if hind else .25)) % 1; a = 21 if hind else 24; u = p / .6 if p < .6 else (p - .6) / .4; g = -a + 2 * a * u if p < .6 else a - 2 * a * ease(u); up = math.sin(math.pi * u) if p >= .6 else 0
            if hind: d['Thigh' + k] = (g - 8 - 14 * up, 0, 0); d['Calf' + k] = (34 * up - .25 * g, 0, 0); d['Foot' + k] = (-22 * up - .5 * g + 8, 0, 0)
            else: d['Arm' + k] = (g - 6 * up, 0, 0); d['Fore' + k] = (-34 * up, 0, 0); d['Paw' + k] = (62 * up - .55 * g, 0, 0)
    return d, (0, 0)
# The run of a real cat's skeleton ("Lowpoly Cat Running" by DailyLowpoly, free for commercial projects): how far each part of the body turns against standing, in degrees, as waves over one leap
# (middle, then cosine and sine of 1 to 4 times); '' is the height of the lowest paw, in hundredths of the cat's shoulder height x 17.
RUN = {'Hips': [-13.2, 8.0, 8.2, -1.9, 3.9, 1.3, 0.6, 1.4, 1.5],
       'Spine': [7.4, -6.6, 13.4, 3.5, -0.4, -2.7, -0.1, 0.8, 1.4],
       'Chest': [7.6, -3.6, 7.7, -0.3, -3.0, -0.9, 0.2, -1.1, -3.0],
       'Head': [15.8, 5.1, 7.3, 1.4, 2.8, -0.6, -1.6, 1.4, 1.0],
       'Arm.L': [-22.2, -37.5, 32.1, 1.0, 0.6, -8.9, -1.0, 1.7, -2.2],
       'Fore.L': [-0.6, -68.5, 36.9, 10.5, -5.0, -3.7, 2.8, 1.2, -1.1],
       'Paw.L': [46.3, -87.8, -1.2, 5.1, -17.7, 10.4, 5.3, -6.1, 2.8],
       'Thigh.L': [35.8, 19.0, 11.3, -1.3, -1.4, 3.4, -2.5, -0.8, 2.6],
       'Calf.L': [39.4, 31.2, 37.1, 2.9, -2.7, -2.4, -5.5, 4.7, 5.5],
       'Foot.L': [27.4, 66.9, 35.3, -2.6, -3.1, -4.8, 0.3, 3.9, -0.3],
       'Arm.R': [-7.3, -57.9, -15.6, -12.5, -8.9, 2.3, 1.8, 3.4, 5.6],
       'Fore.R': [-21.9, -71.4, -1.2, 19.4, 14.2, 6.8, -3.4, 1.8, -3.1],
       'Paw.R': [12.7, -62.4, -39.1, 7.5, 18.8, 1.7, -6.3, 0.0, -1.4],
       'Thigh.R': [21.2, 45.5, 7.9, -10.5, -6.7, 0.4, 2.9, 4.3, -0.2],
       'Calf.R': [38.1, 37.7, 24.2, -18.0, -8.7, 10.8, 4.8, 0.4, -0.1],
       'Foot.R': [42.6, 57.5, 17.4, -2.1, -10.4, -4.3, -7.5, -1.8, 6.1],
       '': [1.8, -0.2, 0.0, 2.2, -0.4, -0.2, -0.3, 1.0, -0.2]}
def wave(k, t): c = RUN[k]; return c[0] + sum(c[2 * h - 1] * math.cos(2 * math.pi * h * t) + c[2 * h] * math.sin(2 * math.pi * h * t) for h in range(1, 5))
def run(legs, back, leap, much=1.8):
    """A leap of the cat with its legs and back turned only so far (1 = all the way) and so high."""
    def f(t):
        g = {k: wave(k, t) * (back if k in ('Hips', 'Spine', 'Chest', 'Head') else legs * (.75 if k[:3] in ('Paw', 'Foo') else 1)) for k in RUN if k}; up = {'Spine': 'Hips', 'Chest': 'Spine', 'Head': 'Chest', 'Arm': 'Chest', 'Fore': 'Arm', 'Paw': 'Fore', 'Thigh': 'Hips', 'Calf': 'Thigh', 'Foot': 'Calf'}; d = flow(t, much)
        for k in g: b, dot, s = k.partition('.'); p = up.get(b); p = p if p in g else (p or '') + dot + s; d[k] = (g[k] - g.get(p, 0), 0, 0)
        d['Head'] = (4 - .75 * g['Chest'], 0, 0); d['Jaw'] = (6 + 4 * S_(t), 0, 0); return d, (max(wave('', t), 0) * leap, 0)
    return f
def bite(t):
    b = lambda *q: keys(t, (0, 0), *q, (1, 0)); d = flow(t, 2.6); hip = b((.28, 7), (.48, -9), (.62, -6)); fwd = b((.28, -1.3), (.48, 2.3), (.62, 1.9)); arm = b((.28, -16), (.48, 20), (.62, 15)); leg = b((.28, -12), (.48, 24), (.62, 18))
    d.update({'Hips': (hip, 0, 0), 'Chest': (b((.28, 4), (.48, -3)), 0, 0), 'Head': (4 + b((.28, -20), (.44, -12), (.54, 16), (.66, 10)), b((.54, 0), (.62, 9), (.7, -9), (.8, 5)), 0), 'Jaw': (3 + b((.3, 26), (.44, 30), (.52, -9), (.7, -7)), 0, 0)})
    for k in ('.L', '.R'): d['Arm' + k] = (arm - hip, 0, 0); d['Fore' + k] = (-b((.28, 10)), 0, 0); d['Paw' + k] = (-arm * .7, 0, 0); d['Thigh' + k] = (leg - hip, 0, 0); d['Calf' + k] = (b((.28, 16), (.48, -6)), 0, 0); d['Foot' + k] = (-leg * .6, 0, 0)
    return d, (0, fwd)
def blow(t):
    b = lambda *q: keys(t, (0, 0), *q, (1, 0)); d = flow(t, 2.6); d.update({'Hips': (-b((.35, 7), (.55, 2)), b((.35, -6), (.55, 9)), 0), 'Chest': (-b((.35, 9), (.55, -3)), b((.35, -9), (.55, 15), (.7, 10)), 0), 'Head': (4 + b((.35, 6), (.55, 8)), b((.35, 8), (.55, -12)), 0), 'Jaw': (3 + b((.35, 22), (.6, 24)), 0, 0),
        'Arm.R': (b((.35, -78), (.53, -52), (.66, 4)), b((.35, -26), (.55, 34), (.7, 20)), 0), 'Fore.R': (b((.35, -34), (.53, -8)), 0, 0), 'Paw.R': (b((.35, 44), (.5, -22), (.66, 0)), 0, 0), 'Arm.L': (b((.35, 12), (.55, 10)), 0, 0), 'Thigh.L': (b((.35, 8), (.55, 6)), 0, 0), 'Thigh.R': (b((.35, 8), (.55, 6)), 0, 0)}); return d, (0, b((.35, -.5), (.55, .9)))

# Movements that are played once: hurt, dying (ends lying down) and the call when a boss uses its power
LIGHT = ('Smoke', 'Wing', 'Tail', 'Fire', 'Jaw', 'Feel', 'RArm', 'RFore')       # may sink into the ground a little when the body lies on it
def solid(m):
    """The points of a model that come to rest on the ground, with their bones."""
    names = list(B); first = m['b'][np.arange(len(m['b'])), m['b'][:, 4:].argmax(1)].astype(int); ok = np.array([not names[i].startswith(LIGHT) for i in first]); return m['p'][ok] / rig.SCALE, m['b'][ok]
def lowest(d, skin):
    _, G = pose(d); p, b = skin; y = np.zeros(len(p)); M = [(G[k][0][1], G[k][1][1] - G[k][0][1] @ AT[k]) for k in B]; R, T = np.array([m[0] for m in M]), np.array([m[1] for m in M])
    for c in range(4): i = b[:, c].astype(int); y += b[:, 4 + c] * ((R[i] * p).sum(1) + T[i])
    return y.min()
def dying(n, f, skin):
    """As clip(), but from the first stagger on the body itself lies on the ground, not the paws."""
    def g(t): d, move = f(t); _, G = pose(d); paws = min((G[b][1] + G[b][0] @ (q - AT[b]))[1] for b, q in SOLES); w = ease(min(1, t / .3)); return d, (move[0] + w * (paws - lowest(d, skin)), move[1])
    return clip(n, g)
def hurt(t):       # jerks back and throws the head aside
    b = lambda *q: keys(t, (0, 0), *q, (1, 0)); d = flow(t, 2.2); hip = b((.25, -7), (.55, -3)); d.update({'Hips': (hip, b((.25, 5)), b((.25, -4))), 'Chest': (b((.25, -6)), b((.25, 8), (.6, 3)), b((.25, -5))), 'Head': (4 + b((.25, -20), (.6, 9)), b((.22, 26), (.6, -8)), b((.25, -10))), 'Jaw': (3 + b((.2, 24), (.6, 14)), 0, 0)})
    for k in ('.L', '.R'): d['Arm' + k] = (b((.25, -20), (.6, -8)) - hip, 0, 0); d['Fore' + k] = (-b((.25, 12)), 0, 0); d['Paw' + k] = (b((.25, 16)), 0, 0); d['Thigh' + k] = (b((.25, -16), (.6, -7)) - hip, 0, 0); d['Calf' + k] = (b((.25, 14)), 0, 0); d['Foot' + k] = (b((.25, 6)), 0, 0)
    return d, (0, b((.25, -1.3), (.6, -.7)))
def fall(t):       # staggers, gives way and rolls onto the side
    b = lambda *q: keys(t, (0, 0), *q); d = flow(t, max(0, 1.5 - 2 * t)); roll = b((.22, -7), (.62, 92), (.72, 80), (.82, 86), (1, 86)); d.update({'Hips': (b((.2, -6), (.5, 5), (.7, 0), (1, 0)), b((.6, 8), (1, 8)), roll), 'Chest': (b((.2, -6), (.6, 5), (1, 5)), 0, b((.25, 5), (.5, -12), (.7, 2), (1, 2))), 'Head': (4 + b((.2, -24), (.5, -6), (.7, 14), (1, 14)), b((.25, 14), (.6, -10), (1, -6)), b((.5, -22), (.72, 8), (1, 8))), 'Jaw': (3 + b((.2, 26), (.6, 10), (.8, 18), (1, 18)), 0, 0),
        'Tail1': (b((.7, -8), (1, -8)), b((.7, 16), (1, 16)), 0), 'Tail2': (b((.7, -6), (1, -6)), b((.7, 20), (1, 20)), 0)})
    for s, k in ((1, '.L'), (-1, '.R')):       # the legs give way, then stretch out limp; the upper ones sink down
        u = 1 if s > 0 else .35; d['Arm' + k] = (b((.25, 14), (.5, -34), (.75, -30 * u - 8), (1, -30 * u - 8)), 0, -s * b((.5, 0), (.75, 14 * u), (1, 14 * u))); d['Fore' + k] = (-b((.45, 46), (.75, 20), (1, 20)), 0, 0); d['Paw' + k] = (b((.45, 40), (.75, 30), (1, 30)), 0, 0)
        d['Thigh' + k] = (b((.25, -10), (.5, -30), (.75, 22 * u - 6), (1, 22 * u - 6)), 0, -s * b((.5, 0), (.75, 14 * u), (1, 14 * u))); d['Calf' + k] = (b((.45, 30), (.75, 14), (1, 14)), 0, 0); d['Foot' + k] = (b((.45, -10), (.75, 16), (1, 16)), 0, 0)
        if 'Wing1' + k in B: d['Wing1' + k] = (0, 0, s * b((.3, 30), (.5, 40), (.75, 84 if s > 0 else 24), (1, 84 if s > 0 else 24))); d['Wing2' + k] = (0, 0, s * b((.3, 20), (.75, 14), (1, 14)))
    return d, (0, b((.25, -.8), (.7, -.4), (1, -.4)))
def call(t):       # crouches, then head up and a long roar
    b = lambda *q: keys(t, (0, 0), *q, (1, 0)); shake = 2.5 * S_(9 * t) * b((.4, 0), (.5, 1), (.72, 1)); d = flow(t, 2.4); hip = b((.2, 4), (.42, -13), (.76, -12)); d.update({'Hips': (hip, 0, 0), 'Chest': (b((.2, 6), (.42, -9), (.76, -8)), shake * .5, 0), 'Head': (4 + b((.2, 18), (.42, -30), (.76, -27)), shake * 1.6, 0), 'Jaw': (3 + b((.2, -3), (.42, 32), (.76, 30)), 0, 0)})
    for s, k in ((1, '.L'), (-1, '.R')):
        d['Arm' + k] = (b((.2, -6), (.42, -6), (.76, -6)) - hip, 0, s * b((.42, 5), (.76, 5))); d['Fore' + k] = (-b((.2, 12)), 0, 0); d['Paw' + k] = (b((.2, 14), (.42, 4), (.76, 4)), 0, 0); d['Thigh' + k] = (b((.2, -8), (.42, 3), (.76, 3)) - hip, 0, 0); d['Calf' + k] = (b((.2, 10)), 0, 0); d['Foot' + k] = (b((.2, -3), (.42, -3), (.76, -3)), 0, 0)
        if 'Wing1' + k in B: d['Wing1' + k] = (0, 0, s * (b((.2, -14), (.42, 46), (.76, 40)) + shake)); d['Wing2' + k] = (0, 0, s * b((.2, -12), (.42, 22), (.76, 18)))
    return d, (0, b((.2, -.5), (.42, .3), (.76, .3)))
def once(move, m, *own):
    """hurt, dying and call of one kind, ready to be written."""
    h, f, c = own or (hurt, fall, call); return {move + '_hurt': clip(17, h), move + '_fall': dying(42, f, solid(m)), move + '_call': clip(46, c)}


if __name__ == '__main__':
    name = sys.argv[1]; os.makedirs(OUT, exist_ok=True); out, kept = {}, {}
    for LV, lv in enumerate(K.SIZE): m = K.unwrap(shadow_feral(), (0, 0, 1024, 1024), 'px'); kept[lv] = m; out['body-' + name + '_' + lv] = {**{k: v for k, v in m.items() if k != 'px'}, 'idx': m['idx'].ravel()}
    rig.write(OUT + 'beasts.glb', out, {'beast_idle': clip(90, stand), 'beast_walk': clip(52, run(.5, .75, .28)), 'beast_strike_1': clip(30, bite), 'beast_strike_2': clip(32, blow, ('Paw.R',)), **once('beast', kept['far'])}); print(name, '/'.join(str(len(m['idx'])) for m in kept.values()))
    if len(sys.argv) > 2: paint_shadow_feral(kept, sys.argv[2:])
