# Headgear: models of their own that any hero can wear, on the Head bone of rig.py, with one small sheet for all of them. Levels near, raid, far.
#   python3 tools/characters/headgear.py     writes assets/characters/headgear.png and tiara.glb
import os, sys, math
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rig, flat, plate_hero as H
from rig import V
from plate_hero import put, bind, pick, cell
OUT = os.path.dirname(os.path.abspath(__file__)) + '/../../assets/characters/'
H.N = 128; H.CELL = {'gold': (0, 0, 128, 32)}     # across a stroke of metal


def painted():
    from PIL import Image
    rs = np.random.RandomState(4); a = np.zeros((128, 128, 3)) + 120; v = np.linspace(-1, 1, 32)[:, None, None]; a[:32] = np.array([238, 200, 116]) - np.array([74, 82, 78]) * np.abs(v) ** 1.5 + 14 * (np.array(Image.fromarray((rs.rand(1, 12) * 255).astype('uint8')).resize((128, 1), Image.BICUBIC)).astype(float) / 255 - .5)[:, :, None]
    Image.fromarray(np.clip(a, 0, 255).astype('uint8')).save(OUT + 'headgear.png')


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


if __name__ == '__main__': painted(); H.OUT = OUT + 'tiara'; H.save(flat.build((tiara,)))
