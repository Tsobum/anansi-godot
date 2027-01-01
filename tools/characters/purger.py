# Purger the Firelord: a giant of cracked lava with a crest of fire, from the owner's picture with front, side and back.
#   python3 tools/characters/purger.py TURNAROUND     writes assets/figures/beasts/purger.glb and purger_near|raid|far.webp. Without a picture only the model.
# Units: 70 to a pixel of the turnaround (2000 wide), feet at 0, facing +z, its left is +x.
import os, sys, math
import numpy as np
from PIL import Image
from scipy.ndimage import binary_erosion, binary_closing, distance_transform_edt, gaussian_filter, label
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import beast, wyvern, rig, shared as K
from beast import fill, sample, keys, ramp, mix, S_
V = rig.V; OUT = beast.OUT; rig.SCALE = .129; U = 70; MID, BACK, DEEP = 405, 1610, 1050       # the middle of the front and back picture, and what lies over his feet in the side picture
at = lambda x, y, z: V(x / U, (1050 - y) / U, (DEEP - z) / U)       # x: pixels to his left of the middle, y and z: down and across in the side picture
LV = 0
def pick(*a): return a[LV]
B = {'Hips': (None, at(0, 740, 1070)), 'Spine': ('Hips', at(0, 660, 1060)), 'Chest': ('Spine', at(0, 560, 1045)), 'Head': ('Chest', at(0, 420, 925)), 'Fire1': ('Chest', at(0, 350, 1040)), 'Fire2': ('Fire1', at(0, 215, 1050))}
for s, k in ((1, '.L'), (-1, '.R')): B.update({'Arm' + k: ('Chest', at(s * 180, 440, 1045)), 'Fore' + k: ('Arm' + k, at(s * 245, 605, 1105)), 'Hand' + k: ('Fore' + k, at(s * 290, 745, 1078)), 'Thigh' + k: ('Hips', at(s * 90, 755, 1068)), 'Calf' + k: ('Thigh' + k, at(s * 118, 880, 1058)), 'Foot' + k: ('Calf' + k, at(s * 128, 1000, 1068))})
rig.BONES, rig.NAMES, rig.AT = B, list(B), {k: v[1] for k, v in B.items()}; beast.B, beast.AT = B, rig.AT; beast.LIGHT += ('Fore', 'Hand')
beast.SOLES = [('Foot' + k, at(s * x, 1050, z)) for s, k in ((1, '.L'), (-1, '.R')) for x in (95, 210) for z in (965, 1120)]


# ---------------------------------------------------------------- shape
TORSO, ARM, LEG, HEAD, DIRECT, CREST, CREST_SIDE, CREST_BACK = range(8)       # how a corner finds its paint
T_ = [(338, 965, 1125, 80), (360, 918, 1155, 150), (392, 890, 1180, 188), (440, 880, 1192, 196), (495, 880, 1194, 184), (545, 886, 1190, 164), (592, 905, 1180, 146), (640, 938, 1166, 122), (690, 962, 1162, 114), (740, 972, 1174, 124), (785, 988, 1166, 96), (808, 1025, 1118, 34)]       # height, front and back, half the width
A_ = [(368, 205, 262, 1045, 32), (390, 172, 284, 1045, 58), (435, 152, 292, 1045, 74), (488, 150, 286, 1048, 75), (530, 128, 262, 1065, 68), (575, 106, 240, 1090, 64), (612, 92, 214, 1108, 62), (652, 74, 207, 1115, 62), (692, 74, 185, 1105, 56), (732, 75, 165, 1085, 46), (775, 75, 164, 1068, 46), (822, 76, 152, 1058, 46), (852, 84, 142, 1056, 32)]       # height, outer and inner edge in the front picture, depth
L_ = [(700, 288, 345, 998, 1128), (752, 256, 372, 984, 1152), (805, 232, 382, 984, 1152), (850, 228, 353, 986, 1138), (888, 226, 342, 990, 1124), (930, 222, 340, 1008, 1122), (972, 228, 328, 1020, 1116), (1000, 216, 326, 1000, 1122), (1028, 188, 326, 962, 1124), (1050, 180, 326, 955, 1122)]
H_ = [(312, 842, 905, 26), (332, 810, 925, 48), (362, 794, 940, 62), (396, 785, 940, 66), (426, 792, 935, 62), (455, 799, 925, 57), (482, 804, 905, 42), (504, 814, 875, 22)]
CLAWS = [([(92, 800), (92, 870), (116, 894), (148, 908)], 1082, 17), ([(112, 800), (120, 864), (148, 880), (182, 892)], 1054, 18), ([(130, 795), (142, 850), (166, 864), (192, 872)], 1028, 16), ([(128, 752), (182, 780), (206, 812), (198, 850)], 1036, 17)]


def purger():
    o = wyvern.Wyvern(); near, mid = LV == 0, LV < 2
    def tube(R, n, skins, how, **k): a = len(o.how); o.tube(R, n, skins, **k); o.how[a:] = [how] * (len(o.how) - a)
    def part(T, J, n, skins, how, s=1, **k):       # level rings; the paint knows only height and how far round from the front
        R = []
        for j in J:
            y, *r = T[j]; x, w, f, b = (0, r[2], r[0], r[1]) if how in (TORSO, HEAD) else (s * (MID - (r[0] + r[1]) / 2), (r[1] - r[0]) / 2, *((r[2] - r[3], r[2] + r[3]) if how == ARM else r[2:])); R.append((at(x, y, (f + b) / 2), V(w / U, 0, 0), V(0, 0, (b - f) / 2 / U), V(0, y), V(1, y)))
        tube(R, n, [skins(T[j][0]) for j in J], how, **k)
    part(T_, pick(range(12), (0, 1, 3, 5, 7, 8, 9, 10), (0, 2, 4, 7, 9, 10)), pick(18, 11, 7), lambda y: mix({'Chest': 1.0}, {'Spine': 1.0}, ramp(y, 540, 620)) if y < 620 else mix({'Spine': 1.0}, {'Hips': 1.0}, ramp(y, 630, 720)), TORSO, sq=2.3)
    part(H_, pick(range(8), (0, 1, 3, 5, 6, 7), (0, 3, 5, 7)), pick(16, 10, 6), lambda y: {'Head': 1.0}, HEAD, big=1.7, sq=2.25)
    for s, k in ((1, '.L'), (-1, '.R')):
        arm = lambda y: mix({'Chest': .35, 'Arm' + k: .65}, {'Arm' + k: 1.0}, ramp(y, 390, 450)) if y < 500 else mix({'Arm' + k: 1.0}, {'Fore' + k: 1.0}, ramp(y, 560, 650)) if y < 660 else mix({'Fore' + k: 1.0}, {'Hand' + k: 1.0}, ramp(y, 715, 775))
        leg = lambda y: mix({'Hips': .7, 'Thigh' + k: .3}, {'Thigh' + k: 1.0}, ramp(y, 700, 790)) if y < 810 else mix({'Thigh' + k: 1.0}, {'Calf' + k: 1.0}, ramp(y, 835, 920)) if y < 940 else mix({'Calf' + k: 1.0}, {'Foot' + k: 1.0}, ramp(y, 965, 1005))
        part(A_, pick(range(13), (0, 1, 3, 4, 6, 7, 9, 11, 12), (0, 2, 4, 7, 9, 12)), pick(12, 8, 5), arm, ARM, s, sq=2.2); part(L_, pick(range(10), (0, 2, 3, 4, 6, 7, 8, 9), (0, 2, 4, 6, 9)), pick(12, 8, 5), leg, LEG, s, caps=(False, True), sq=2.4)
        for M, z, w in CLAWS[:pick(4, 4, 2)]:
            J = pick(range(4), (0, 2, 3), (0, 3)); b = len(o.how); o.line([at(s * (MID - M[j][0]), M[j][1], z) for j in J], [(w, w * .95, w * .62, .5)[j] / U for j in J], [(MID + s * (MID - M[j][0]), M[j][1]) for j in J], [(10, 10, 7, 1)[j] for j in J], pick(6, 4, 3), [{'Hand' + k: 1.0}] * len(J)); o.how[b:] = [DIRECT] * (len(o.how) - b)
        # flames at the elbow: one as seen from the front, one from the side
        f = {'Fore' + k: 1.0}
        if mid: P = [(52, 505), (118, 505), (118, 700), (52, 700)]; o.flat([at(s * (MID - x), y, 1112) for x, y in P], [(0, 1, 2), (0, 2, 3)], [f] * 4, [(MID + s * (MID - x), y) for x, y in P], CREST, .06, 1.0)
        P = [(1150, 528), (1242, 528), (1242, 690), (1150, 690)]; o.flat([at(s * 268, y, x - 8) for x, y in P], [(0, 1, 2), (0, 2, 3)], [f] * 4, P, CREST_SIDE, .06, 1.0)
    # the crest of fire: cut-out flames across and along, in layers
    def sheet(x0, x1, y0, y1, place, px, how, n=3, m=3):
        n, m = pick((n, m), (2, 2), (1, 2)); G = [(x0 + (x1 - x0) * i / n, y0 + (y1 - y0) * j / m) for j in range(m + 1) for i in range(n + 1)]; T = [t for j in range(m) for i in range(n) for a in [j * (n + 1) + i] for t in ((a, a + 1, a + n + 2), (a, a + n + 2, a + n + 1))]
        P = [place(x, y) for x, y in G]; skin = lambda p: mix(mix({'Fire2': 1.0}, {'Fire1': 1.0}, ramp(1050 - p[1] * U, 120, 290)), {'Chest': 1.0}, ramp(1050 - p[1] * U, 270, 400)); o.flat(P, T, [skin(p) for p in P], [px(x, y) for x, y in G], how, .035, .85)
    wide = lambda f, z, d=0: lambda x, y: at((x - MID) * f, y + d, z + abs(x - MID) * .12)
    sheet(150, 662, 60, 430, wide(1, 1075), lambda x, y: (x, y), CREST)
    sheet(795, 1245, 82, 520, lambda x, y: at(max(x - 960, 0) * .25, y, x), lambda x, y: (x, y), CREST_SIDE)
    if mid:
        sheet(150, 662, 60, 430, wide(.66, 985, 40), lambda x, y: (2 * MID - x, y), CREST, 2, 2); sheet(1355, 1865, 60, 430, lambda x, y: at((BACK - x) * .8, y + 45, 1150), lambda x, y: (x, y), CREST_BACK, 2, 2)
        for s in (1, -1): sheet(860, 1245, 105, 480, lambda x, y: at(s * (62 + (x - 860) * .28), 480 - (480 - y) * .72, x - 15), lambda x, y: (x, y), CREST_SIDE, 2, 2)
    return o.done()


# ---------------------------------------------------------------- paint
def paint(m, path):
    a = np.array(Image.open(path).convert('RGB')).astype(float); R, G, L = a[..., 0], a[..., 1], a[..., 2]; paper = (a.min(2) > 205) & (a.max(2) - a.min(2) < 42); paper |= (a.min(2) > 150) & (a.max(2) - a.min(2) < 14); lab, _ = label(~paper); size = np.bincount(lab.ravel()); size[0] = 0; on = np.isin(lab, np.argsort(size)[-3:]) ; body = fill(a, binary_erosion(on, iterations=3))
    fire = on & (R > 205) & (G > 88) & (R - L > 60); fire = binary_erosion(fire, iterations=1); glow = fill(a, fire); soft = np.stack([gaussian_filter(glow[..., i], 5) for i in range(3)], -1); glow = np.where(fire[..., None], a, soft); shown = binary_closing(fire, iterations=7) & ~paper; lab, _ = label(shown); size = np.bincount(lab.ravel()); size[0] = 0; shown = size[lab] > 90       # the flames without the rock between them
    for lv, small in K.SIZE.items():
        N = 2 * small if lv != 'near' else small; pic = np.zeros((N, N, 4)); p_ = m[lv]; P, pos, nor = K.texels(p_, N); nor /= np.maximum(np.linalg.norm(nor, axis=1), 1e-6)[:, None]; _, _, e = K.texels({**p_, 'n': p_['px']}, N); how = np.round(e[:, 2]).astype(int); q = pos / rig.SCALE; col = np.zeros((len(P), 4)); col[:, 3] = 255; x, y = e[:, 0], e[:, 1]
        for h, T in ((TORSO, T_), (ARM, A_), (LEG, L_)):
            k = how == h; Y = [r[0] for r in T]; s = np.sign(q[k, 0]); g = np.clip((x[k] - .07) / .86, 0, 1) * 2       # 0 in front, 1 at the side, 2 behind
            if h == TORSO: c, w, t = 0, np.interp(y[k], Y, [r[3] for r in T]), s
            else: lo, hi = (np.interp(y[k], Y, [r[i] for r in T]) for i in (1, 2)); c, w = s * (MID - (lo + hi) / 2), (hi - lo) / 2; t = np.sign(q[k, 0] * U - c)
            off = c + t * w * .93 * np.where(g < 1, g, 2 - g); b = np.clip((g - .86) / .28, 0, 1)[:, None]; yy = np.minimum(y[k], 1044); col[k, :3] = sample(body, MID + off, yy) * (1 - b) + sample(body, BACK - off, yy) * b
        k = how == HEAD; t = np.clip((nor[k, 2] - .3) / .25, 0, 1)[:, None]; fy, sx = 1050 - q[k, 1] * U, DEEP - q[k, 2] * U; col[k, :3] = sample(body, np.clip(sx, 792, 900), fy) * (1 - t) + sample(body, MID + q[k, 0] * U, fy) * t
        k = how == DIRECT; col[k, :3] = sample(body, x[k], y[k])
        for h in (CREST, CREST_SIDE, CREST_BACK): k = how == h; i, j = np.clip(y[k].round().astype(int), 0, 1124), np.clip(x[k].round().astype(int), 0, 1999); col[k, :3] = sample(glow, x[k], y[k]); col[k, 3] = 255. * shown[i, j]
        P = np.clip(P, 0, N - 1); got = np.zeros((N, N), bool); pic[P[:, 1], P[:, 0]] = col; got[P[:, 1], P[:, 0]] = True; i = distance_transform_edt(~got, return_distances=False, return_indices=True); pic = pic[i[0], i[1]]; pic = pic if N == small else pic.reshape(small, 2, small, 2, 4).mean((1, 3)); Image.fromarray(np.uint8(np.clip(pic, 0, 255).round()), 'RGBA').save(OUT + 'purger_' + lv + '.webp', quality=92, method=4, exact=True)


# ---------------------------------------------------------------- movements
def flow(t, much=1.0): return {'Fire1': (3 * much * S_(2 * t), 2 * S_(t), 3 * much * S_(t + .2)), 'Fire2': (7 * much * S_(2 * t - .2), 0, 7 * much * S_(3 * t))}
def stand(t):
    b = S_(t); d = {**flow(t), 'Chest': (1.5 * b, 0, 0), 'Head': (-1.5 * b, 4 * S_(t + .2), 0)}
    for s, k in ((1, '.L'), (-1, '.R')): d['Arm' + k] = (-2 - 1.5 * b, 0, s * (2 + 1.5 * b)); d['Fore' + k] = (-5 - 2 * S_(t - .1), 0, 0)
    return d, (0, 0)
def walk(t):       # heavy, swaying from foot to foot
    d = {**flow(t, 1.6), 'Hips': (4, 6 * S_(t), 4 * S_(t + .1)), 'Spine': (2 + 1.5 * S_(2 * t), -5 * S_(t), -3 * S_(t + .1)), 'Chest': (2, -7 * S_(t), -3 * S_(t + .1)), 'Head': (-4, 6 * S_(t), 2 * S_(t))}
    for s, k, p in ((1, '.L', 0), (-1, '.R', .5)):
        u = (t + p) % 1; g = -20 + 40 * u / .6 if u < .6 else 20 - 40 * beast.ease((u - .6) / .4); up = math.sin(math.pi * (u - .6) / .4) if u > .6 else 0; d['Thigh' + k] = (g - 22 * up - 6, 0, 0); d['Calf' + k] = (8 + 40 * up, 0, 0); d['Foot' + k] = (-.8 * g - 12 * up - 2, 0, 0)
        d['Arm' + k] = (-4 - 1.0 * g, 0, s * 5); d['Fore' + k] = (-14 - 8 * S_(t + p), 0, 0)
    return d, (0, 0)
def slam(t):       # both fists up and down on the ground
    b = lambda *q: keys(t, (0, 0), *q, (1, 0)); d = flow(t, 1.8); d.update({'Hips': (b((.36, -6), (.54, 16), (.7, 13)), 0, 0), 'Spine': (b((.36, -8), (.54, 14), (.7, 11)), 0, 0), 'Chest': (b((.36, -12), (.54, 16), (.7, 13)), 0, 0), 'Head': (b((.36, 10), (.54, -22), (.7, -18)), 0, 0)})
    for s, k in ((1, '.L'), (-1, '.R')): d['Arm' + k] = (-2 + b((.36, -158), (.54, -62), (.7, -56)), 0, s * b((.36, -8), (.54, -10))); d['Fore' + k] = (-5 + b((.36, -38), (.54, -12), (.7, -14)), 0, 0); d['Hand' + k] = (b((.36, 20), (.54, -8)), 0, 0); d['Thigh' + k] = (b((.36, 4), (.54, -36), (.7, -30)), 0, 0); d['Calf' + k] = (b((.54, 36), (.7, 30)), 0, 0); d['Foot' + k] = (b((.36, 2), (.54, -16), (.7, -13)), 0, 0)
    return d, (0, 0)
def rake(t):       # his right claw across from the side
    b = lambda *q: keys(t, (0, 0), *q, (1, 0)); d = flow(t, 1.8); d.update({'Hips': (b((.34, 2), (.52, 7)), b((.34, -12), (.52, 16), (.68, 13)), 0), 'Spine': (b((.52, 6)), b((.34, -12), (.52, 14), (.68, 12)), 0), 'Chest': (b((.52, 6)), b((.34, -20), (.52, 22), (.68, 18)), 0), 'Head': (0, b((.34, 30), (.52, -34), (.68, -28)), 0)})
    d['Arm.R'] = (-2 + b((.34, -62), (.46, -78), (.6, -58)), b((.34, -42), (.52, 38), (.66, 34)), -2 + b((.34, -22), (.52, -4))); d['Fore.R'] = (-5 + b((.34, -52), (.52, -14), (.66, -24)), 0, 0); d['Hand.R'] = (b((.34, 24), (.52, -18)), 0, 0); d['Arm.L'] = (-2 + b((.34, 14), (.52, 20)), 0, 2 + b((.34, 14), (.52, 8))); d['Fore.L'] = (-5 - b((.4, 26)), 0, 0)
    d['Thigh.L'] = (-b((.52, 14), (.68, 11)), b((.34, 10), (.52, -12)), 0); d['Calf.L'] = (b((.52, 16), (.68, 12)), 0, 0); d['Thigh.R'] = (b((.52, 4)), b((.34, 10), (.52, -12)), 0); return d, (0, b((.34, -.3), (.52, .7), (.68, .55)))

def hurt(t):       # a step back, one arm before the chest
    b = lambda *q: keys(t, (0, 0), *q, (1, 0)); d = flow(t, 2.4); d.update({'Hips': (b((.25, -8), (.6, -3)), b((.25, 9)), 0), 'Spine': (b((.25, -8), (.6, -3)), b((.25, 8)), 0), 'Chest': (b((.25, -10), (.6, 4)), b((.25, 12), (.6, 4)), 0), 'Head': (b((.25, -14), (.6, 10)), b((.22, 18), (.6, -6)), b((.25, -8)))})
    for s, k in ((1, '.L'), (-1, '.R')): d['Arm' + k] = (-2 + b((.25, -34 if s > 0 else 20), (.6, -14 if s > 0 else 8)), 0, s * (2 + b((.25, 20), (.6, 8)))); d['Fore' + k] = (-5 - b((.25, 46 if s > 0 else 12), (.6, 18)), 0, 0); d['Thigh' + k] = (b((.25, -8 if s > 0 else 20), (.6, -3 if s > 0 else 8)), 0, 0); d['Calf' + k] = (b((.25, 18 if s > 0 else 10)), 0, 0); d['Foot' + k] = (b((.25, -4 if s > 0 else -18), (.6, -6)), 0, 0)
    return d, (0, b((.25, -1.2), (.6, -.7)))
def fall(t):       # down on his knees, then flat on his face
    b = lambda *q: keys(t, (0, 0), *q); d = flow(t, max(.25, 2 - 2 * t)); d.update({'Hips': (b((.14, -7), (.4, 6), (.52, 12), (.78, 92), (.86, 84), (1, 86)), b((.5, 6), (1, 10)), 0), 'Spine': (b((.14, -6), (.42, 12), (.78, 0), (1, 0)), 0, 0), 'Chest': (b((.14, -9), (.42, 16), (.78, -4), (1, -3)), 0, 0), 'Head': (b((.14, -16), (.42, 20), (.72, -16), (.84, 4), (1, 0)), b((.6, 0), (.84, 34), (1, 38)), 0)})
    for s, k in ((1, '.L'), (-1, '.R')): d['Arm' + k] = (-2 + b((.14, 18), (.42, 6), (.66, -56), (.84, -118 if s > 0 else 8), (1, -122 if s > 0 else 12)), 0, s * (2 + b((.14, 22), (.42, 6), (.84, 22), (1, 24)))); d['Fore' + k] = (-5 - b((.42, 10), (.66, 30), (.84, 22), (1, 20)), 0, 0); d['Thigh' + k] = (b((.14, 2), (.4, -14), (.52, -12), (.78, 2), (1, 4)), 0, s * b((.8, 7), (1, 8))); d['Calf' + k] = (b((.14, 8), (.4, 92), (.52, 88), (.78, 14), (1, 6)), 0, 0); d['Foot' + k] = (b((.4, 36), (.78, 44), (1, 46)), 0, 0)
    return d, (0, b((.4, .2), (.8, .8), (1, .8)))
def call(t):       # both claws to the sky, the fire on his head flares: his elementals come
    b = lambda *q: keys(t, (0, 0), *q, (1, 0)); w = b((.36, 0), (.46, 1), (.74, 1)); d = flow(t, 1 + 2 * w); d.update({'Hips': (b((.2, 8), (.44, -5), (.76, -4)), 0, 0), 'Spine': (b((.2, 10), (.44, -7), (.76, -6)), 0, 0), 'Chest': (b((.2, 12), (.44, -12), (.76, -11)), 2 * S_(8 * t) * w, 0), 'Head': (b((.2, 12), (.44, -18), (.76, -16)), 3 * S_(8 * t) * w, 0)})
    for s, k in ((1, '.L'), (-1, '.R')): d['Arm' + k] = (-2 + b((.2, 12), (.44, -142), (.76, -138)) + 4 * S_(8 * t) * w, 0, s * (2 + b((.2, 6), (.44, -24), (.76, -24)))); d['Fore' + k] = (-5 - b((.2, 44), (.44, 16), (.76, 18)), 0, 0); d['Hand' + k] = (b((.44, 26), (.76, 24)), 0, 0); d['Thigh' + k] = (-b((.2, 20)), 0, s * b((.44, 6), (.76, 6))); d['Calf' + k] = (b((.2, 26)), 0, 0); d['Foot' + k] = (-b((.2, 14)), 0, -s * b((.44, 6), (.76, 6)))
    return d, (0, 0)


if __name__ == '__main__':
    out, kept = {}, {}
    for LV, lv in enumerate(K.SIZE): m = K.unwrap(purger(), (0, 0, 1024, 1024), 'px'); kept[lv] = m; out['body-purger_' + lv] = {**{k: v for k, v in m.items() if k != 'px'}, 'idx': m['idx'].ravel()}
    rig.write(OUT + 'purger.glb', out, {'purger_idle': beast.clip(90, stand), 'purger_walk': beast.clip(44, walk), 'purger_strike_1': beast.clip(36, slam), 'purger_strike_2': beast.clip(34, rake), **beast.once('purger', kept['far'], hurt, fall, call)}); print('purger', len(B), 'bones', '/'.join(str(len(m['idx'])) for m in kept.values()))
    if len(sys.argv) > 1: paint(kept, sys.argv[1])
