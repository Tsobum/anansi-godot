# The Dire Wolf, raider and the Rangers' familiar, from the owner's picture with front, side and back.
#   python3 tools/characters/dire_wolf.py TURNAROUND     writes assets/figures/beasts/dire_wolf.glb and dire_wolf_near|raid|far.webp. Without a picture only the model.
# It moves like the other four-legged beasts (beast.py), leaps at its prey and howls. Units: 57 to a pixel of the turnaround (2000 wide), feet at 0, facing +z, its left is +x.
import os, sys, math
import numpy as np
from PIL import Image
from scipy.ndimage import binary_erosion, distance_transform_edt, label
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import beast, wyvern, rig, shared as K
from beast import fill, sample, keys, ramp, mix, S_
V = rig.V; OUT = beast.OUT; rig.SCALE = .129; U, MID, BACK, FLOOR, ZERO = 57, 289, 1720, 1000, 1010       # the middle of the front and the back picture, the ground, the middle of the body
sink = lambda x: 24 * np.clip((np.asarray(x, float) - 960) / 320, 0, 1)       # the side picture is seen a little from the front: its hind paws are drawn higher
at = lambda x, y, side=0.0: V(side / U, (FLOOR - y - float(sink(x))) / U, (ZERO - x) / U)       # a place in the side picture, side in pixels
LV = 0
def pick(*a): return a[LV]
B = {'Hips': (None, at(1290, 480)), 'Spine': ('Hips', at(1130, 470)), 'Chest': ('Spine', at(950, 480)), 'Head': ('Chest', at(790, 390)), 'Jaw': ('Head', at(690, 445)), 'Tail1': ('Hips', at(1385, 465)), 'Tail2': ('Tail1', at(1412, 610))}
for s, k in ((1, '.L'), (-1, '.R')): B.update({'Arm' + k: ('Chest', at(950, 530, s * 110)), 'Fore' + k: ('Arm' + k, at(955, 740, s * 96)), 'Paw' + k: ('Fore' + k, at(925, 930, s * 92)), 'Thigh' + k: ('Hips', at(1300, 530, s * 100)), 'Calf' + k: ('Thigh' + k, at(1310, 690, s * 98)), 'Foot' + k: ('Calf' + k, at(1368, 830, s * 92))})
rig.BONES, rig.NAMES, rig.AT = B, list(B), {k: v[1] for k, v in B.items()}; beast.B, beast.AT = B, rig.AT
beast.SOLES = [(b + k, V(s * 98 / U, 0, (ZERO - x) / U)) for s, k in ((1, '.L'), (-1, '.R')) for b, w in (('Paw', (850, 955)), ('Foot', (1300, 1385))) for x in w]


# ---------------------------------------------------------------- shape
TRUNK, FACE, SIDE, LEG, CUT, TUFT, GUM = range(7)       # how a corner finds its paint: side picture with front and back, by its place in front and side picture, side picture, the same with front or back, side and front picture cut out, the inside of the mouth
T_ = [(792, 232, 722, 528, 148), (850, 250, 742, 590, 176), (915, 288, 790, 652, 188), (985, 318, 868, 686, 188), (1060, 338, 985, 690, 174), (1120, 342, 1085, 688, 160), (1190, 346, 1165, 664, 152), (1258, 356, 1238, 645, 158), (1320, 384, 1306, 648, 150), (1366, 430, 1356, 630, 122), (1392, 495, 1388, 585, 66)]
H_ = [(548, 412, 549, 436, 17), (560, 404, 560, 450, 36), (592, 394, 590, 453, 46), (628, 380, 626, 455, 52), (652, 352, 654, 462, 66), (672, 308, 680, 476, 94), (700, 272, 696, 496, 118), (745, 246, 714, 514, 136), (792, 232, 722, 528, 148)]
J_ = [(568, 452, 574, 492, 26), (590, 451, 592, 507, 37), (628, 450, 628, 512, 42), (672, 446, 672, 506, 54), (705, 446, 705, 500, 64)]
A_ = [(905, 470, 1008, 470, 22, 128), (900, 560, 1016, 560, 52, 128), (900, 640, 1006, 640, 60, 116), (901, 715, 997, 715, 54, 100), (904, 790, 986, 790, 47, 94), (902, 865, 972, 865, 41, 90), (900, 912, 966, 910, 41, 89), (876, 938, 958, 938, 49, 94), (848, 968, 956, 968, 55, 98), (842, 988, 955, 988, 55, 99), (850, 1000, 950, 1000, 48, 99)]
L_ = [(1230, 450, 1370, 460, 30, 84), (1208, 545, 1388, 545, 58, 98), (1215, 620, 1388, 620, 62, 104), (1240, 685, 1380, 680, 54, 102), (1268, 735, 1372, 722, 44, 96), (1308, 785, 1386, 768, 37, 92), (1332, 820, 1400, 812, 35, 91), (1340, 865, 1397, 865, 36, 91), (1334, 908, 1394, 908, 40, 93), (1312, 934, 1391, 934, 49, 97), (1296, 958, 1389, 960, 53, 99), (1300, 976, 1384, 976, 47, 99)]
def torso(x): return mix({'Head': .55, 'Chest': .45}, {'Chest': 1.0}, ramp(x, 792, 900)) if x < 960 else mix({'Chest': 1.0}, {'Spine': 1.0}, ramp(x, 980, 1100)) if x < 1110 else mix({'Spine': 1.0}, {'Hips': 1.0}, ramp(x, 1120, 1240))
def ring(a, b, c, d, w, side=0.0): p, q = at(a, b, side), at(c, d, side); return (p + q) / 2, V(w / U, 0, 0), (p - q) / 2, V(a, b), V(c, d)


def wolf():
    o = wyvern.Wyvern(); mid = LV < 2
    def tube(R, n, skins, how, **k): a = len(o.how); o.tube(R, n, skins, **k); o.how[a:] = [how] * (len(o.how) - a)
    def line(*a, how=SIDE, **k): b = len(o.how); o.line(*a, **k); o.how[b:] = [how] * (len(o.how) - b)
    I = pick(range(11), (0, 1, 3, 4, 5, 7, 8, 9, 10), (0, 2, 4, 7, 9, 10)); tube([ring(*T_[i]) for i in I], pick(18, 11, 7), [torso(T_[i][0]) for i in I], TRUNK, caps=(False, True), sq=2.15)
    h = {'Head': 1.0}; I = pick(range(9), (0, 1, 3, 4, 5, 6, 7, 8), (0, 1, 3, 5, 6, 8)); tube([ring(*H_[i]) for i in I], pick(18, 11, 7), [{'Head': .55, 'Chest': .45} if i == 8 else h for i in I], FACE, caps=(True, False), big=2.1, sq=2.3)
    I = pick(range(5), (0, 1, 3, 4), (0, 2, 4)); tube([ring(*J_[i]) for i in I], pick(10, 7, 4), [mix({'Jaw': 1.0}, h, ramp(J_[i][0], 660, 705)) for i in I], FACE, caps=(True, False), big=1.9, sq=2.4)
    if mid:       # the fangs
        for x, y, w, l, r, b in ((572, 446, 27, 27, 6, 'Head'), (580, 474, 24, -22, 5, 'Jaw')):
            for s in (1, -1): line([at(x, y, s * w), at(x - 1, y + l, s * (w - 2))], [r / U, .2 / U], [(623, 470), (625, 474)], [1.5, 1], pick(5, 3), [{b: 1.0}] * 2)
    for s, k in ((1, '.L'), (-1, '.R')):
        P = [(36, 276, 706), (66, 228, 722), (104, 181, 748), (126, 204, 766), (131, 258, 776), (122, 306, 772), (84, 284, 762)]; T = [(0, 1, 6), (1, 2, 6), (2, 3, 6), (3, 4, 6), (4, 5, 6)]; o.flat([at(z, y, s * x) for x, y, z in P], T, [h] * 7, [(MID + s * x, y) for x, y, _ in P], TUFT, .05, 1.6)
        a = [mix({'Chest': .7, 'Arm' + k: .3}, {'Arm' + k: 1.0}, i / 2) for i in range(3)] + [{'Arm' + k: .6, 'Fore' + k: .4}, {'Fore' + k: 1.0}, {'Fore' + k: 1.0}, {'Fore' + k: .6, 'Paw' + k: .4}] + [{'Paw' + k: 1.0}] * 4; l = [{'Hips': .7, 'Thigh' + k: .3}, {'Hips': .25, 'Thigh' + k: .75}, {'Thigh' + k: 1.0}, {'Thigh' + k: .6, 'Calf' + k: .4}, {'Calf' + k: 1.0}, {'Calf' + k: .8, 'Foot' + k: .2}, {'Foot' + k: .6, 'Calf' + k: .4}] + [{'Foot' + k: 1.0}] * 5
        for R, G, J in ((A_, a, pick(range(11), (0, 1, 3, 5, 6, 8, 10), (0, 1, 3, 6, 10))), (L_, l, pick(range(12), (0, 1, 3, 5, 6, 8, 10, 11), (0, 1, 4, 6, 11)))): tube([ring(*R[i][:5], s * R[i][5]) for i in J], pick(11, 7, 5), [G[i] for i in J], LEG, caps=(False, True), sq=2.25)
    Q = [(1362, 440, 26), (1393, 505, 36), (1410, 590, 48), (1423, 665, 57), (1437, 728, 55), (1450, 778, 40), (1468, 831, 1)]; J = pick(range(7), (0, 1, 3, 4, 5, 6), (0, 2, 4, 6)); g = [{'Hips': .8, 'Tail1': .2}, {'Tail1': 1.0}, {'Tail1': .6, 'Tail2': .4}] + [{'Tail2': 1.0}] * 4; line([at(*Q[j][:2]) for j in J], [Q[j][2] / U for j in J], [Q[j][:2] for j in J], [Q[j][2] * .84 for j in J], pick(9, 6, 4), [g[j] for j in J], how=LEG)
    return o.done()


# ---------------------------------------------------------------- paint
def paint(m, path):
    a = Image.open(path).convert('RGB'); a = np.array(a.resize((2000, round(a.height * 2000 / a.width)), Image.LANCZOS)).astype(float); lab, _ = label(a.min(2) > 240); size = np.bincount(lab.ravel()); size[0] = 0; air = lab == size.argmax(); body = fill(a, binary_erosion(~air, iterations=4))
    for lv, small in K.SIZE.items():
        N = 2 * small if lv != 'near' else small; pic = np.zeros((N, N, 4)); p_ = m[lv]; P, pos, nor = K.texels(p_, N); nor /= np.maximum(np.linalg.norm(nor, axis=1), 1e-6)[:, None]; _, _, e = K.texels({**p_, 'n': p_['px']}, N); how = np.round(e[:, 2]).astype(int); q = pos / rig.SCALE; col = np.zeros((len(P), 4)); col[:, 3] = 255; x, y = e[:, 0], e[:, 1]
        h = FLOOR - q[:, 1] * U; z = ZERO - q[:, 2] * U; off = q[:, 0] * U; w = abs(off); col[:, :3] = sample(body, x, y)
        k = (how == TRUNK) & (z < 1000); t = np.clip((nor[k, 2] - .45) / .25, 0, 1)[:, None]; o_ = np.sign(off[k]) * w[k]; t *= np.clip((h[k] - 505) / 55, 0, 1)[:, None]; col[k, :3] = col[k, :3] * (1 - t) + sample(body, MID + o_, h[k]) * t       # the breast, below the head
        for k, mid, way, lo in (((how == LEG) & (z < 1100), MID, 1, .5), ((how == TRUNK) & (z > 1150), BACK, -1, .35), ((how == LEG) & (z > 1100), BACK, -1, .5)): t = np.clip((nor[k, 2] * way - lo) / .22, 0, 1)[:, None]; col[k, :3] = col[k, :3] * (1 - t) + sample(body, mid + way * off[k], h[k]) * t
        k = how == FACE; t = (np.clip((abs(nor[k, 0]) - .74) / .16, 0, 1) * np.where(z[k] < 655, np.clip((w[k] - 24) / 10, 0, 1), np.clip((w[k] - 84) / 20, 0, 1)))[:, None]; sx = np.interp(z[k], (545, 560, 600, 655, 700, 800), (604, 612, 630, 680, 715, 805)); col[k, :3] = sample(body, MID + off[k] * np.interp(w[k], (110, 148), (1, .93)), h[k]) * (1 - t) + sample(body, sx, h[k]) * t
        t = np.clip(1 - (792 - (h[k] - 232) * .236 - z[k]) / 62, 0, 1)[:, None]; col[k, :3] = col[k, :3] * (1 - t) + sample(body, x[k], y[k]) * t       # runs into the neck without a seam
        k = (how == FACE) & (abs(nor[:, 1]) > .75) & (z < 700) & (((nor[:, 1] < 0) & (h < 470) & (h > 440)) | ((nor[:, 1] > 0) & (h > 440))); col[k, :3] = (122, 62, 62)       # inside the mouth
        k = (how == LEG) & (nor[:, 1] < -.8) & (h > FLOOR - 25); col[k, :3] = (62, 58, 60)       # the soles
        k = (how == TUFT) & (nor[:, 2] < 0); col[k, :3] = sample(body, BACK - off[k] * .93, np.maximum(h[k], 190))       # the ears from behind
        for c in (CUT, TUFT): k = how == c; i, j = np.clip(y[k].round().astype(int), 0, a.shape[0] - 1), np.clip(x[k].round().astype(int), 0, a.shape[1] - 1); col[k, 3] = 255. * ~air[i, j]
        P = np.clip(P, 0, N - 1); got = np.zeros((N, N), bool); pic[P[:, 1], P[:, 0]] = col; got[P[:, 1], P[:, 0]] = True; i = distance_transform_edt(~got, return_distances=False, return_indices=True); pic = pic[i[0], i[1]]; pic = pic if N == small else pic.reshape(small, 2, small, 2, 4).mean((1, 3)); Image.fromarray(np.uint8(np.clip(pic, 0, 255).round()), 'RGBA').save(OUT + 'dire_wolf_' + lv + '.webp', quality=92, method=4, exact=True)


# ---------------------------------------------------------------- movements: those of beast.py, and two of its own
def flow(t, much=1.0): return {'Tail1': (3 * S_(t), 7 * much * S_(t), 0), 'Tail2': (5 * S_(t - .15), 9 * much * S_(t - .15), 0)}
beast.flow = flow
def leap(t):       # crouches, springs with both forepaws out, and lands
    b = lambda *q: keys(t, (0, 0), *q, (1, 0)); d = flow(t, 1.5); hip = b((.26, 6), (.46, -24), (.62, 6), (.78, 3)); d.update({'Hips': (hip, 0, 0), 'Spine': (b((.26, 5), (.46, -5)), 0, 0), 'Chest': (b((.26, 5), (.46, -4), (.62, 5)), 0, 0), 'Head': (4 + b((.26, -12), (.46, 14), (.62, 8)), 0, 0), 'Jaw': (3 + b((.3, 20), (.48, 26), (.6, -4)), 0, 0), 'Tail1': (b((.26, 10), (.46, -30), (.62, 6)), 0, 0)})
    for s, k in ((1, '.L'), (-1, '.R')): d['Arm' + k] = (b((.26, -30), (.46, -52), (.62, -16)) - hip * .5, 0, s * b((.46, 6))); d['Fore' + k] = (b((.26, 34), (.46, -18), (.62, 6)), 0, 0); d['Paw' + k] = (b((.26, -8), (.46, 30), (.62, 8)), 0, 0); d['Thigh' + k] = (b((.26, -26), (.46, 42), (.62, -12)) - hip, 0, 0); d['Calf' + k] = (b((.26, 44), (.46, 8), (.62, 22)), 0, 0); d['Foot' + k] = (b((.26, -22), (.46, 16), (.62, -12)), 0, 0)
    return d, (b((.3, 0), (.46, 2.4), (.6, 0)), b((.26, -1.0), (.46, 1.6), (.62, 2.2), (.78, 1.6)))
def howl(t):
    b = lambda *q: keys(t, (0, 0), *q, (1, 0)); w = b((.35, 1), (.75, 1)); d = flow(t, 1.5); hip = -6 * w; d.update({'Hips': (hip, 0, 0), 'Chest': (-7 * w, 0, 0), 'Head': (4 - 46 * w + 2 * S_(4 * t) * w, 0, 0), 'Jaw': (3 + 17 * w + 3 * S_(4 * t) * w, 0, 0)})
    for k in ('.L', '.R'): d['Arm' + k] = (13 * w, 0, 0); d['Thigh' + k] = (6 * w - 5 * w, 0, 0); d['Calf' + k] = (10 * w, 0, 0); d['Foot' + k] = (-5 * w, 0, 0)
    return d, (0, 0)


if __name__ == '__main__':
    out, kept = {}, {}
    for LV, lv in enumerate(K.SIZE): m = K.unwrap(wolf(), (0, 0, 1024, 1024), 'px'); kept[lv] = m; out['body-dire_wolf_' + lv] = {**{k: v for k, v in m.items() if k != 'px'}, 'idx': m['idx'].ravel()}
    rig.write(OUT + 'dire_wolf.glb', out, {'dire_wolf_idle': beast.clip(90, beast.stand), 'dire_wolf_walk': beast.clip(20, beast.run(.62, .6, .7, 1.2)), 'dire_wolf_strike_1': beast.clip(26, beast.bite), 'dire_wolf_strike_2': beast.clip(30, leap), **beast.once('dire_wolf', kept['far'], beast.hurt, beast.fall, howl)}); print('dire_wolf', len(B), 'bones', '/'.join(str(len(m['idx'])) for m in kept.values()))
    if len(sys.argv) > 1: paint(kept, sys.argv[1])
