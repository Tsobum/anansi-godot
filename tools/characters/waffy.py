# Waffy the Owlbear: a bear with an owl's face, from the owner's picture with front, side and back.
#   python3 tools/characters/waffy.py TURNAROUND     writes assets/figures/beasts/waffy.glb and waffy_near|raid|far.webp. Without a picture only the model.
# It moves like the other four-legged beasts (beast.py) and rears up to maul. Units: 55 to a pixel of the turnaround (2000 wide), feet at 0, facing +z, its left is +x.
import os, sys, math
import numpy as np
from PIL import Image
from scipy.ndimage import binary_erosion, distance_transform_edt, label
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import beast, wyvern, rig, shared as K
from beast import fill, sample, keys, ramp, mix, S_
V = rig.V; OUT = beast.OUT; rig.SCALE = .129; U, MID, BACK, FLOOR = 55, 310, 1698, 898       # the middle of the front and the back picture, and the ground
at = lambda x, y, side=0.0: V(side, (FLOOR - y) / U, (980 - x) / U)       # a place in the side picture
LV = 0
def pick(*a): return a[LV]
B = {'Hips': (None, at(1280, 560)), 'Spine': ('Hips', at(1130, 540)), 'Chest': ('Spine', at(950, 510)), 'Head': ('Chest', at(770, 400)), 'Tail1': ('Hips', at(1365, 480))}
for s, k in ((1, '.L'), (-1, '.R')): B.update({'Arm' + k: ('Chest', at(920, 500, s * 2.5)), 'Fore' + k: ('Arm' + k, at(955, 700, s * 2.7)), 'Paw' + k: ('Fore' + k, at(935, 848, s * 2.35)), 'Thigh' + k: ('Hips', at(1280, 570, s * 1.9)), 'Calf' + k: ('Thigh' + k, at(1275, 735, s * 1.85)), 'Foot' + k: ('Calf' + k, at(1335, 838, s * 1.9))})
rig.BONES, rig.NAMES, rig.AT = B, list(B), {k: v[1] for k, v in B.items()}; beast.B, beast.AT = B, rig.AT
beast.SOLES = [(b + k, at(x, FLOOR, s * 2.1)) for s, k in ((1, '.L'), (-1, '.R')) for b, w in (('Paw', (822, 972)), ('Foot', (1235, 1365))) for x in w]


# ---------------------------------------------------------------- shape
TRUNK, FACE, SIDE, LEG, CUT, TUFT = range(6)       # how a corner finds its paint: side picture with front and back, by its place in front and side picture, side picture, the same with front or back, side and front picture cut out
T_ = [(742, 276, 672, 482, 2.0), (790, 268, 706, 560, 2.5), (850, 264, 765, 630, 2.9), (920, 264, 850, 676, 3.15), (990, 286, 930, 690, 3.15), (1060, 335, 1030, 698, 3.05), (1120, 350, 1110, 706, 3.0), (1200, 352, 1190, 706, 3.15), (1278, 386, 1260, 700, 3.2), (1342, 450, 1315, 690, 2.85), (1378, 525, 1345, 650, 1.8)]
H_ = [(598, 362, 602, 432, .5), (616, 330, 614, 452, 1.1), (648, 302, 646, 470, 1.68), (696, 283, 684, 486, 2.1), (745, 275, 730, 500, 2.22)]
A_ = [(862, 405, 990, 405, .5, 2.45), (836, 470, 1020, 470, 1.0, 2.8), (836, 560, 1030, 560, 1.15, 2.85), (864, 640, 1040, 640, 1.25, 2.88), (888, 720, 1030, 720, 1.15, 2.68), (890, 785, 1002, 778, .97, 2.45), (880, 838, 988, 836, .95, 2.36), (840, 858, 984, 856, 1.1, 2.32), (818, 880, 980, 880, 1.2, 2.3), (824, 898, 970, 898, 1.1, 2.3)]
L_ = [(1195, 470, 1345, 470, .5, 1.95), (1188, 560, 1378, 560, 1.05, 2.05), (1190, 640, 1384, 640, 1.25, 1.9), (1205, 720, 1374, 715, 1.2, 1.8), (1254, 780, 1374, 768, .98, 1.8), (1278, 820, 1384, 812, .92, 1.84), (1272, 846, 1386, 846, .95, 1.9), (1235, 866, 1382, 866, 1.08, 1.98), (1228, 886, 1372, 886, 1.14, 2.0), (1234, 898, 1365, 898, 1.05, 2.0)]
def torso(x): return mix({'Head': .5, 'Chest': .5}, {'Chest': 1.0}, ramp(x, 742, 830)) if x < 850 else mix({'Chest': 1.0}, {'Spine': 1.0}, ramp(x, 980, 1100)) if x < 1110 else mix({'Spine': 1.0}, {'Hips': 1.0}, ramp(x, 1120, 1240))
def ring(a, b, c, d, w, side=0.0): p, q = at(a, b, side), at(c, d, side); return (p + q) / 2, V(w, 0, 0), (p - q) / 2, V(a, b), V(c, d)


def waffy():
    o = wyvern.Wyvern(); mid = LV < 2
    def tube(R, n, skins, how, **k): a = len(o.how); o.tube(R, n, skins, **k); o.how[a:] = [how] * (len(o.how) - a)
    def line(*a, **k): b = len(o.how); o.line(*a, **k); o.how[b:] = [SIDE] * (len(o.how) - b)
    I = pick(range(11), (0, 1, 2, 3, 5, 7, 8, 9, 10), (0, 2, 3, 5, 8, 10)); tube([ring(*T_[i]) for i in I], pick(18, 11, 7), [torso(T_[i][0]) for i in I], TRUNK, caps=(False, True), sq=2.2)
    I = pick(range(5), range(5), (0, 2, 4)); tube([ring(*H_[i]) for i in I], pick(18, 12, 7), [mix({'Head': 1.0}, {'Head': .6, 'Chest': .4}, i == 4) for i in I], FACE, caps=(True, False), big=1.8, sq=2.15)
    h = {'Head': 1.0}; J = pick(range(5), (0, 1, 3, 4), (0, 1, 4)); Q = [(606, 380, .2, 600, 398), (588, 404, .4, 594, 412), (579, 426, .36, 590, 424), (582, 444, .2, 587, 438), (590, 464, .01, 588, 456)]; line([at(*Q[j][:2]) for j in J], [Q[j][2] for j in J], [Q[j][3:] for j in J], [(6, 9, 9, 5, 1)[j] for j in J], pick(8, 6, 4), [h] * len(J), big=1.5)
    for s, k in ((1, '.L'), (-1, '.R')):
        P = [(42, 356, 622), (62, 322, 652), (92, 282, 690), (136, 246, 776), (124, 296, 742), (108, 326, 712), (76, 342, 664)]; o.flat([at(z, y, s * (x + 2) / U) for x, y, z in P], [(0, 1, 6), (1, 2, 5), (1, 5, 6), (2, 3, 4), (2, 4, 5)], [h] * 7, [(MID + s * x, y) for x, y, _ in P], TUFT, .05, 1.5)
        a = [mix({'Chest': .7, 'Arm' + k: .3}, {'Arm' + k: 1.0}, i > 0) for i in range(3)] + [{'Arm' + k: .8, 'Fore' + k: .2}, {'Arm' + k: .3, 'Fore' + k: .7}, {'Fore' + k: 1.0}, {'Fore' + k: .6, 'Paw' + k: .4}] + [{'Paw' + k: 1.0}] * 3; l = [{'Hips': .7, 'Thigh' + k: .3}, {'Hips': .25, 'Thigh' + k: .75}, {'Thigh' + k: 1.0}, {'Thigh' + k: .6, 'Calf' + k: .4}, {'Calf' + k: 1.0}, {'Calf' + k: .7, 'Foot' + k: .3}, {'Foot' + k: .8, 'Calf' + k: .2}] + [{'Foot' + k: 1.0}] * 3
        for R, G in ((A_, a), (L_, l)): J = pick(range(10), (0, 1, 3, 4, 6, 8, 9), (0, 1, 3, 5, 9)); tube([ring(*R[i][:5], s * R[i][5]) for i in J], pick(12, 8, 5), [G[i] for i in J], LEG, caps=(False, True), sq=2.25)
        if mid:
            for bone, x0, W_ in (('Paw', 842, (1.38, 2.0, 2.62, 3.24)), ('Foot', 1250, (1.15, 1.72, 2.28, 2.82))):
                for i, w in enumerate(W_): d = (6, 0, 0, 10)[i]; M = [(x0 + d, 866, .2), (x0 - 20 + d, 874, .17), (x0 - 36 + d, 902, .01)]; M = M if LV == 0 else [M[0], M[2]]; line([at(x, y, s * w) for x, y, _ in M], [r for *_, r in M], [(829, 870), (819, 880), (806, 893)] if LV == 0 else [(829, 870), (806, 893)], [5, 4, 1] if LV == 0 else [5, 1], pick(5, 3, 3), [{bone + k: 1.0}] * len(M))
    b = len(o.how); Q = [(1335, 455, .3), (1372, 535, .52), (1398, 592, .02)]; line([at(x, y) for x, y, _ in Q], [r for *_, r in Q], [(1345, 480), (1368, 530), (1386, 560)], [22, 14, 3], pick(7, 5, 3), [{'Hips': .5, 'Tail1': .5}, {'Tail1': 1.0}, {'Tail1': 1.0}]); o.how[b:] = [LEG] * (len(o.how) - b)
    if mid:       # feathers along the back, and fur at the elbow
        P = [(802, 244), (870, 240), (960, 246), (1070, 320), (1070, 352), (960, 300), (870, 292), (802, 296)]; o.flat([at(*p) for p in P], [(0, 1, 6), (0, 6, 7), (1, 2, 5), (1, 5, 6), (2, 3, 4), (2, 4, 5)], [torso(x) for x, _ in P], P, CUT, .03)
        for s, k in ((1, '.L'), (-1, '.R')): P = [(985, 590), (1050, 640), (1050, 790), (985, 840)]; f = {'Fore' + k: .7, 'Arm' + k: .3}; o.flat([at(x, y, s * 2.75) for x, y in P], [(0, 1, 2), (0, 2, 3)], [f, f, {'Fore' + k: 1.0}, {'Fore' + k: 1.0}], P, CUT, .03)
    return o.done()


# ---------------------------------------------------------------- paint
def paint(m, path):
    a = np.array(Image.open(path).convert('RGB')).astype(float); lab, _ = label(a.min(2) > 214); size = np.bincount(lab.ravel()); size[0] = 0; air = lab == size.argmax(); body = fill(a, binary_erosion(~air, iterations=3)); Y, X = np.mgrid[:a.shape[0], :a.shape[1]]
    clear = (X > 1040) & (X < 1215) & (Y > 690); hide = air | clear       # the far hind leg is not fur
    for lv, small in K.SIZE.items():
        N = 2 * small if lv != 'near' else small; pic = np.zeros((N, N, 4)); p_ = m[lv]; P, pos, nor = K.texels(p_, N); nor /= np.maximum(np.linalg.norm(nor, axis=1), 1e-6)[:, None]; _, _, e = K.texels({**p_, 'n': p_['px']}, N); how = np.round(e[:, 2]).astype(int); q = pos / rig.SCALE; col = np.zeros((len(P), 4)); col[:, 3] = 255; x, y = e[:, 0], e[:, 1]
        h = FLOOR - q[:, 1] * U; z = 980 - q[:, 2] * U; col[:, :3] = sample(body, x, y); k = how == FACE; col[k, :3] = sample(body, z[k], h[k])
        for k, mid, way, lo in ((how == FACE, MID, 1, .22), ((how == TRUNK) & (z < 900), MID, 1, .35), ((how == LEG) & (z < 1100), MID, 1, .5), ((how == TRUNK) & (z > 1150), BACK, -1, .4), ((how == LEG) & (z > 1100), BACK, -1, .5)): t = np.clip((nor[k, 2] * way - lo) / .22, 0, 1)[:, None]; col[k, :3] = col[k, :3] * (1 - t) + sample(body, mid + way * q[k, 0] * U, h[k]) * t
        k = (how == LEG) & (nor[:, 1] < -.8) & (h > FLOOR - 25); col[k, :3] = (74, 56, 46) + 8 * np.sin(q[k, 0] * 3 + q[k, 2] * 2)[:, None]       # the soles
        for w in (CUT, TUFT): k = how == w; i, j = np.clip(y[k].round().astype(int), 0, a.shape[0] - 1), np.clip(x[k].round().astype(int), 0, a.shape[1] - 1); col[k, 3] = 255. * ~hide[i, j]
        P = np.clip(P, 0, N - 1); got = np.zeros((N, N), bool); pic[P[:, 1], P[:, 0]] = col; got[P[:, 1], P[:, 0]] = True; i = distance_transform_edt(~got, return_distances=False, return_indices=True); pic = pic[i[0], i[1]]; pic = pic if N == small else pic.reshape(small, 2, small, 2, 4).mean((1, 3)); Image.fromarray(np.uint8(np.clip(pic, 0, 255).round()), 'RGBA').save(OUT + 'waffy_' + lv + '.webp', quality=92, method=4, exact=True)


# ---------------------------------------------------------------- movements: those of beast.py, and one of its own
def flow(t, much=1.0): return {'Tail1': (3 * S_(t), 8 * much * S_(2 * t), 0)}
beast.flow = flow
def maul(t):       # up on the hind legs, both paws high, and down
    b = lambda *q: keys(t, (0, 0), *q, (1, 0)); d = flow(t); hip = b((.38, -44), (.58, 5), (.72, 3)); d.update({'Hips': (hip, 0, 0), 'Spine': (b((.38, -12), (.58, 3)), 0, 0), 'Chest': (b((.38, -8), (.58, 6), (.72, 4)), 0, 0), 'Head': (4 + b((.38, 42), (.58, 4)), b((.3, 7), (.45, -7)), 0)})
    for s, k in ((1, '.L'), (-1, '.R')): d['Arm' + k] = (b((.38, -48), (.5, -40), (.6, -14), (.72, -10)), 0, s * b((.38, 12), (.58, 0))); d['Fore' + k] = (b((.38, -46), (.58, -4)), 0, 0); d['Paw' + k] = (b((.38, 30), (.58, 12), (.72, 8)), 0, 0); d['Thigh' + k] = (-hip * .78, 0, 0); d['Calf' + k] = (-hip * .3, 0, 0); d['Foot' + k] = (-hip * -.08, 0, 0)
    return d, (0, b((.38, -.6), (.58, 1.1), (.72, .9)))


if __name__ == '__main__':
    out, kept = {}, {}
    for LV, lv in enumerate(K.SIZE): m = K.unwrap(waffy(), (0, 0, 1024, 1024), 'px'); kept[lv] = m; out['body-waffy_' + lv] = {**{k: v for k, v in m.items() if k != 'px'}, 'idx': m['idx'].ravel()}
    rig.write(OUT + 'waffy.glb', out, {'waffy_idle': beast.clip(90, beast.stand), 'waffy_walk': beast.clip(46, beast.walk), 'waffy_strike_1': beast.clip(30, beast.bite), 'waffy_strike_2': beast.clip(38, maul), **beast.once('waffy', kept['far'])}); print('waffy', len(B), 'bones', '/'.join(str(len(m['idx'])) for m in kept.values()))
    if len(sys.argv) > 1: paint(kept, sys.argv[1])
