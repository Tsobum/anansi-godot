# The pirate: linen shirt, laced corset, torn wine-red sash with two belts, long green cloak with a golden tree, big red curls. Parts: Body, Mantle, Cape, Belt, Pendant, Head, Hair; levels near, raid, far.
#   python3 tools/characters/pirate.py PICTURE     PICTURE: front and back drawn on template/hero_template.png; writes assets/characters/pirate.png and pirate.glb
#   python3 tools/characters/pirate.py             only the model
# She wears the forest ranger's trunk, legs, arms and pouches and the paladin's ears and curls in her own paint.
import os, sys, math
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rig, paint, flat, plate_hero as H, paladin, forest_ranger as ranger
from rig import V
from plate_hero import put, grid, ring, bind, pick, cell
from flat import seen, round_, laid, el, tri, all_round
from thief import spread
OUT = os.path.dirname(os.path.abspath(__file__)) + '/../../assets/characters/pirate'
FLAT = {
    'torsoF': ('f', (405, 725, 885, 1180), (310, 294)), 'hip': ('f', (370, 1085, 920, 1350), (340, 164)), 'mantle': ('f', (235, 690, 560, 905), (230, 152)), 'capeB': ('b', (365, 815, 841, 1218), (330, 280)),
    'hairF': ('f', (335, 165, 955, 560), (330, 210)), 'hairB': ('b', (215, 165, 991, 905), (370, 353)),
}
CUT = {
    'sleeve': ('f', ((265, 915), (375, 950), (340, 1030), (235, 965)), (112, 80)), 'vambrace': ('f', ((215, 1008), (287, 1028), (256, 1146), (188, 1139)), (96, 144)), 'wrap': ('f', ((298, 1025), (347, 1050), (291, 1150), (259, 1146)), (72, 96)), 'glove': ('f', ((200, 1155), (275, 1160), (262, 1200), (180, 1205)), (72, 48)),
    'pants': ('f', ((440, 1312), (560, 1314), (560, 1346), (440, 1346)), (150, 64)), 'bootcuff': ('b', ((372, 1398), (540, 1396), (540, 1434), (368, 1432)), (144, 40)), 'lace': ('f', ((490, 1450), (430, 1450), (425, 1520), (490, 1520)), (80, 80)), 'heel': ('b', ((520, 1460), (455, 1460), (455, 1515), (515, 1515)), (80, 80)), 'foot': ('f', ((440, 1530), (550, 1532), (556, 1575), (402, 1578)), (144, 64)),
    'pouch': ('f', ((826, 1078), (900, 1070), (916, 1160), (838, 1180)), (88, 100)), 'leather': ('f', ((450, 1062), (530, 1075), (530, 1098), (450, 1085)), (96, 28)), 'strap': ('f', ((416, 1257), (608, 1278), (608, 1303), (416, 1285)), (144, 24)), 'tail': ('f', ((752, 1150), (800, 1150), (796, 1290), (748, 1290)), (48, 120)),
    'gem': ('f', ((767, 1084), (807, 1084), (807, 1148), (767, 1148)), (48, 76)), 'drop': ('f', ((622, 795), (663, 795), (663, 847), (622, 847)), (48, 60)), 'strands': ('b', ((640, 560), (740, 560), (740, 690), (640, 690)), (112, 128)),
}
MADE = {'face': (400, 347), 'skin': (96, 64), 'steel': (32, 16), 'boot': (160, 80)}
flat.setup(FLAT, CUT, MADE, {'hairB': (V(0, 11.0, 0), V(.95, .97, 1)), 'hairF': (V(0, 12.4, 0), V(.95, .96, 1))}, ('lace', 'heel'), {'hair': 'strands', 'gold': 'steel'})
RED = (208, 104, 60)
HX, HY = (262, 301, 373, 458, 551), (889, 850, 832, 821, 807)     # the hem of the mantle in the picture, from outside to the pin
NX, NY = (392, 408, 440, 490, 535), (722, 712, 706, 712, 745)     # and where it begins at the neck
# the end of the hair over brow and ears: angle (0 in front, 90 her left), height; parted on her left, with a curl that falls on the brow
ENDS = [(-180, 11.0), (-150, 11.0), (-122, 11.0), (-100, 11.1), (-75, 11.15), (-58, 11.2), (-45, 11.42), (-36, 11.75), (-28, 12.0), (-19, 12.3), (-12, 11.9), (-6, 11.45), (-3, 12.8), (4, 12.92), (11, 12.95), (18, 12.95), (24, 12.8), (27, 12.3), (32, 11.9), (39, 11.5), (48, 11.3), (60, 11.15), (75, 11.15), (100, 11.1), (122, 11.0), (150, 11.0), (180, 11.0)]
def ends(a): return np.interp(a, [k for k, _ in ENDS], [v for _, v in ENDS])


# ---------------------------------------------------------------- paint
def painted(path):
    from PIL import Image, ImageFilter
    pic = flat.pictures(path); im = Image.fromarray; rs = np.random.RandomState(4); cut = flat.straight(pic, CUT); blur = lambda q, r: np.array(im(np.clip(q, 0, 255).astype('uint8')).filter(ImageFilter.GaussianBlur(r))).astype(float); y, x = np.mgrid[0:1664, 0:1248]
    for k, (p, b, wh) in FLAT.items():
        a = pic[p][1].copy(); m = flat.MID[p]; q = a.astype(int); R, G, B = q[:, :, 0], q[:, :, 1], q[:, :, 2]; s = q.sum(2); mask = lambda f, n=7: im(np.where(f, 255, 0).astype('uint8')).filter(ImageFilter.MedianFilter(5)).filter(ImageFilter.MinFilter(n))
        green = (G > R + 4) & (s > 120); gold = (R - G < 60) & (R - B > 52) & (s > 300) & (B < 150)
        if k == 'torsoF':     # pouches, pendant and gem are parts of their own: what is beside them goes on
            a[1040:1180, 405:448] = a[1040:1180, 448:491][:, ::-1]; a[1040:1180, 822:885] = a[1040:1180, 808:822].mean(1)[:, None]; f = im(np.where((x > 616) & (x < 670) & (y > 790) & (y < 852), 0, 255).astype('uint8')); a = spread(a, f, (590, 780, 696, 862)); f = im(np.where((x > 760) & (x < 814) & (y > 1078) & (y < 1156), 0, 255).astype('uint8')); a = spread(a, f, (735, 1070, 840, 1165))
        if k == 'hip': a = spread(a, mask((R > G + 30) & (B > G + 4) & (R > B + 25) & (s > 150), 3), b)
        if k == 'mantle': o = a; e = np.interp(x, HX, HY); a = spread(a, mask(green & (s > 170) & (y < e), 5), b); w = blur(np.where((green | gold & (y > 760)) & (y < e) & (y > 720), 255, 0), 1)[:, :, None] / 255; a = (o * w + a * (1 - w)).astype('uint8')     # the gold on the green
        if k == 'capeB': a = spread(a, mask((green & (s > 200) | (gold | green) & (y > 912) | (gold | green) & (np.abs(x - m) > 140) & (y > 840)) & (np.abs(x - m) < np.interp(y, (836, 1007, 1171, 1218), (188, 202, 229, 236))), 3), b)
        if k in ('hairF', 'hairB'):     # only the hair, spread over brow, ears and neck, with equal light on both sides, so that front and back meet
            f = (R - G > 42) & (R - B > 64) & (B < 172) & (s > 215)
            if p == 'f': Y = (flat.FEET - y) / flat.DOT; f &= Y > ends(np.degrees(np.arcsin(np.clip((x - m) / flat.DOT / 3.0, -1, 1)))) + .04
            a = spread(a, mask(f), b); q = a[b[1]:b[3], b[0]:b[2]].astype(float); c = blur(q, 38); w = np.clip((np.abs(np.linspace(-1, 1, q.shape[1])) - .5) / .35, 0, 1)[None, :, None]; a[b[1]:b[3], b[0]:b[2]] = np.clip(q + (np.array(RED) - c) * w, 0, 255)
        cut[k] = im(a).crop(b).resize(wh, Image.LANCZOS)
    for k in ('lace', 'vambrace', 'wrap'): c = np.array(cut[k]); w = c.min(2) > 150; w = np.array(im(np.where(w, 255, 0).astype('uint8')).filter(ImageFilter.MaxFilter(5))) > 128; c[w] = np.median(c[~w], 0); cut[k] = im(c)     # without the paper beside them
    cut['boot'] = Image.new('RGB', MADE['boot']); cut['boot'].paste(cut['lace'], (0, 0)); cut['boot'].paste(cut['heel'], (80, 0))     # from the shin to the heel
    u = np.abs(np.linspace(-1, 1, 96))[None, :, None]; q = blur(rs.rand(64, 96) * 255, 6); cut['skin'] = im(np.clip(np.array([252, 226, 204]) * (1 - u ** 2) + np.array([238, 192, 168]) * u ** 2 + (q - q.mean())[:, :, None] * .5, 0, 255).astype('uint8'))
    v = np.linspace(-1, 1, 16)[:, None, None]; cut['steel'] = im(np.clip(np.array([196, 164, 108]) - 60 * np.abs(v + .15) + 14 * rs.rand(1, 4, 1).repeat(8, 1), 0, 255).astype('uint8'))
    a = np.array(paint.face(*MADE['face'], rs, **{**paint.WOMAN, 'hair': (150, 70, 38)})); n = 95; a[:n] = a[n:n + 12].mean(0)[None] * np.linspace(.96, 1, n)[:, None, None]; cut['face'] = im(a); flat.sheet(cut, OUT + '.png')     # her brow is open: no shadow of a fringe


# ---------------------------------------------------------------- body: shirt, corset, trousers, torn sash
trunk, tunic = ranger.trunk, ranger.tunic
TORN = [(-180, 3.9), (-150, 3.8), (-120, 3.75), (-90, 3.8), (-62, 3.9), (-35, 4.2), (-6, 4.62), (6, 4.4), (16, 4.0), (24, 4.1), (34, 3.62), (44, 3.72), (55, 3.35), (66, 3.55), (78, 2.95), (90, 3.1), (100, 2.6), (112, 3.05), (124, 2.75), (138, 3.3), (150, 3.2), (165, 3.7), (180, 3.9)]
def body():
    H.part('Body'); bind(rig.torso); mid = lambda m: V(0, m[1], 0)
    round_(lambda a, y: trunk(a, y), pick((9.1, 8.3, 7.4, 6.3, 5.2), (9.1, 7.9, 6.3, 5.2), (8.7, 5.2)), 'torsoF', 'torsoF', all_round(pick(16, 8, 4)), mid)
    bind(rig.skirt)
    if H.L < 2: grid([[el(a, r, r * .8, y) for a in np.linspace(0, 360, pick(12, 6) + 1)] for y, r in ((5.1, 2.0), (3.7, 2.12))], lambda u, v: cell('pants', tri(u * 6), v), mid, dark=.15)
    A = [a for a, _ in TORN] if H.L == 0 else pick(0, [-180, -120, -60, -6, 34, 78, 100, 138, 180], [-180, -90, -6, 60, 110, 180]); low = lambda a: float(np.interp(a, *zip(*TORN))); f = lambda a, t: tunic(a, 5.2 + (low(a) - 5.2) * t, .06 + (.05 * t * math.cos(math.radians(a * 8)) if H.L == 0 else 0)); round_(f, pick((0, .5, 1), (0, 1), (0, 1)), 'hip', 'hip', A, mid)
    if H.L == 0:
        grid([[f(a, 1) for a in A], [f(a, 1) * V(.93, 1, .92) + V(0, .08, 0) for a in A]], lambda u, v: cell('tail', .5, tri(u * 6)), V(0, 9, 0), dark=.35)
        q = [tunic(a, y, .02) for a, y in ((-36, 4.5), (-4, 4.8), (-15, 4.0))]; put([tuple(q)], [[cell('sleeve', *c) for c in ((.3, .3), (.7, .3), (.5, .6))]], V(0, 4.4, 0), False)     # a corner of the shirt
    for s in (1, -1):
        ranger.leg(s, False); ranger.arm(s, False, .04)
        if H.L == 0:     # a band round the sleeve
            K = '.L' if s > 0 else '.R'; sh, e = rig.AT['Arm' + K], rig.AT['Fore' + K]; d = (e - sh) / np.linalg.norm(e - sh); bind(rig.arm(K)); H.tube([sh + d * 1.28, sh + d * 1.5], [.93, .95], 8, 'leather', 1, False)


# ---------------------------------------------------------------- mantle over the shoulders, cape
ROWS = ((40, 1.4, 1.3, (9.2, 9.25, 9.3, 9.3, 9.25)), (27, 2.45, 1.9, (8.92, 9.05, 9.12, 9.02, 8.9)), (21, 3.62, 2.25, (8.5, 8.6, 8.62, 8.4, 8.3)), (18, 4.32, 2.35, (8.12, 7.8, 7.15, 7.65, 7.95)))     # where it opens, how wide, how deep, its height at 0, 45, 90, 135 and 180 degrees
def mantle():
    H.part('Mantle'); n = pick(9, 5, 3)
    for s in (1, -1):
        K = '.L' if s > 0 else '.R'; bind(lambda q: (lambda t: {'Chest': 1 - t, 'Shoulder' + K: .45 * t, 'Arm' + K: .55 * t})(rig.ramp(abs(q[0]), 1.5, 3.6)))
        def at_(c, r): g, rx, rz, y = ROWS[r]; a = g + (180 - g) * c; return el(s * a, rx, rz, float(np.interp(a, (0, 45, 90, 135, 180), y)) + (.05 * math.cos(c * 22) if H.L == 0 and r == 3 else 0), 2.0)
        def uv(c, r): g = ROWS[r][0]; a = g + (180 - g) * c; k = (90 - a) / (90 - g) if a < 90 else (a - 90) / 90; k *= 4; t = (.02, .3, .62, .97)[r]; i = (0, 1, 2, 3, 4); px, py = [float(np.interp(k, i, n_)) * (1 - t) + float(np.interp(k, i, h_)) * t for n_, h_ in ((NX, HX), (NY, HY))]; return seen('mantle', V((px - 645) / flat.DOT, (flat.FEET - py) / flat.DOT, 0))     # hem on hem, neck on neck; behind as in front
        P = [[at_(c, r) for c in np.linspace(0, 1, n + 1)] for r in pick((0, 1, 2, 3), (0, 1, 3), (1, 3))]; W = [[uv(c, r) for c in np.linspace(0, 1, n + 1)] for r in pick((0, 1, 2, 3), (0, 1, 3), (1, 3))]; T, S = [], []
        for A, B, C, D in zip(P, P[1:], W, W[1:]):
            for k in range(n): T += [(A[k], A[k + 1], B[k + 1]), (A[k], B[k + 1], B[k])]; S += [(C[k], C[k + 1], D[k + 1]), (C[k], D[k + 1], D[k])]
        put(T, S, lambda m: V(m[0] * .6, m[1] - 1, m[2] * .4))
        if H.L == 0: grid([P[-1], [q * V(.9, 1, .9) + V(0, .12, 0) for q in P[-1]]], lambda u, v: cell('capeB', .3 + .4 * tri(u * 3), .9), V(2 * s, 12, 0), dark=.35)


def cape():
    H.part('Cape'); hang = rig.cloth('ClothBack'); bind(lambda q: {'Chest': 1.0} if q[1] > 7.4 else rig.torso(q) if q[1] > 5.3 else hang(q)); U = np.linspace(-1, 1, pick(12, 6, 3) + 1); BIG = 1.33     # the drawn cape is shorter behind than in front: here it is as long as in front, its pattern larger
    X = lambda y: float(np.interp(y, (1.2, 5.2, 8.3), (3.2, 2.5, 2.1))); Z = lambda y: -float(np.interp(y, (1.2, 5.2, 7.0, 8.3), (3.3, 2.5, 2.25, 1.95)))
    def uv(u, y): p = max(1210 - (y - 1.2) * flat.DOT / BIG, 822); return seen('capeB', V(-u * float(np.interp(p, (836, 1007, 1171), (186, 200, 226))) / flat.DOT * -1, (flat.FEET - p) / flat.DOT, 0))
    P, W = [], []
    for y in pick((8.3, 6.8, 5.2, 3.9, 2.6, 0), (8.3, 5.2, 0), (8.3, 0)): h = [y or 1.2 + .5 * abs(u) ** 2.2 for u in U]; P.append([V(X(k) * u, k, Z(k) + .5 * u * u + (.12 * math.cos(u * 12) * (8.4 - k) / 7 if H.L == 0 else 0)) for u, k in zip(U, h)]); W.append([uv(u, k) for u, k in zip(U, h)])
    T, S = [], []
    for A, B, C, D in zip(P, P[1:], W, W[1:]):
        for j in range(len(U) - 1): T += [(A[j], A[j + 1], B[j + 1]), (A[j], B[j + 1], B[j])]; S += [(C[j], C[j + 1], D[j + 1]), (C[j], D[j + 1], D[j])]
    put(T, S, lambda m: m + V(0, 0, 2), H.L < 2)
    if H.L == 0: put([tuple(p + V(0, 0, .2) for p in t) for t in T], S, lambda m: m - V(0, 0, 2), True, .3)     # its inside, seen from the front


# ---------------------------------------------------------------- belts, gems, ends of the sash, pouches, strap round the thigh
def jewel(name, c, w, h): k = [c + V(0, h, 0), c + V(w, 0, 0), c - V(0, h, 0), c - V(w, 0, 0)]; t = [(.5, .02), (.98, .5), (.5, .98), (.02, .5)]; put([(k[i], k[(i + 1) % 4], c + V(0, 0, .14)) for i in range(4)], [(cell(name, *t[i]), cell(name, *t[(i + 1) % 4]), cell(name, .5, .5)) for i in range(4)], c - V(0, 0, 1), False)


def belt():
    H.part('Belt'); bind(rig.torso); mid = lambda m: V(0, m[1], 0)
    if H.L == 2: return
    top = lambda a: 5.52 + .4 * math.sin(math.radians(a)) ** 2; f = lambda a, y: trunk(a, top(a), .1) if y > 5.25 else tunic(a, y, .13); A = all_round(pick(16, 8)); Y = pick((5.95, 5.2, 4.7), (5.95, 4.7)); round_(f, Y, 'torsoF', 'torsoF', A, mid)
    if H.L == 0:
        grid([[f(a, 5.95) for a in A], [trunk(a, top(a)) for a in A]], lambda u, v: cell('tail', .5, tri(u * 6)), V(0, 5, 0), dark=.2); grid([[f(a, 4.7) for a in A], [tunic(a, 4.7) for a in A]], lambda u, v: cell('leather', tri(u * 6), v), V(0, 9, 0), dark=.3)
        c = V(-.46, 5.18, 1.86); k = [c + V(a * .34, b * .26 - a * .02, 0) for a, b in ((-1, 1), (1, 1), (1, -1), (-1, -1))]; put([(k[0], k[1], k[2]), (k[0], k[2], k[3])], [[seen('torsoF', k[i]) for i in t] for t in ((0, 1, 2), (0, 2, 3))], V(0, 5.2, 0), False); grid([k + k[:1], [p - V(0, 0, .2) for p in k + k[:1]]], lambda u, v: cell('steel', u, v), c - V(0, 0, .1), smooth=False)
        jewel('gem', V(1.46, 4.98, 1.52), .22, .34)
    bind(rig.skirt)     # the torn ends below the gem
    for R in (((1.44, 4.75, .2, 1.6), (1.36, 3.9, .34, 1.98), (1.24, 3.1, .4, 2.2), (1.02, 2.4, .02, 2.3)), ((1.62, 4.75, .18, 1.5), (1.86, 4.0, .34, 1.72), (2.0, 3.4, .36, 1.86), (2.2, 2.95, .02, 1.9)))[:pick(2, 1)]:
        R = R if H.L == 0 else R[::3][:1] + R[2:]; P = [[V(x - w, y, z - .04), V(x, y, z + .1), V(x + w, y, z - .1)] for x, y, w, z in R]; laid(P, None, lambda m: m - V(0, 0, 2), False, uv=lambda q: cell('tail', min(max(.5 + (q[0] - float(np.interp(-q[1], [-r[1] for r in R], [r[0] for r in R]))) / .84, .03), .97), (4.75 - q[1]) / 2.4))
        if H.L == 0: laid([[p - V(0, 0, .1) for p in r] for r in P], None, lambda m: m + V(0, 0, 2), False, .35, lambda q: cell('tail', .5, (4.75 - q[1]) / 2.4))
    for a in (62, -62): ranger.pouch(tunic(a, 4.82, .4), V(.92, 1.2, .62))
    if H.L == 0: leg = rig.leg('.R'); bind(leg); c = V(-1.62, 0, .02); grid([ring(c + V(0, y, 0), 1.18, 1.18, 0, 360, 10) for y in (3.38, 3.06)], lambda u, v: cell('strap', .5 + .47 * math.sin(2 * math.pi * u), v), lambda m: V(-1.62, m[1], 0)); ranger.pouch(V(-3.0, 3.22, .1), V(.66, 1.05, .5), leg)


def pendant():
    if H.L == 0: H.part('Pendant'); bind(rig.torso); jewel('drop', V(-.03, 8.05, 1.74), .2, .27)


# ---------------------------------------------------------------- head, hair
def head(): H.head(True)
def cap(a, r):
    """The hair on the head: r 0 the crown, 1 its ends."""
    yb = float(ends(a)); top, e = 14.75, 12.0; y = yb + (top - yb) * math.sin(math.radians(90 * (1 - r))); k = math.sqrt(max(0, 1 - ((y - e) / (top + .0001 - e)) ** 2)) if y > e else 1.0; front = math.cos(math.radians(a)) > 0
    w = 1 + (.03 * math.cos(math.radians(a * 7)) * r if H.L == 0 else 0); return el(a, float(np.interp(y, (11, 12), (3.12, 3.05))) * k * w + .001, float(np.interp(y, (11, 12), (2.3, 2.46) if front else (2.66, 2.6))) * k * w + .001, y, 2.0)
def long_(a, r):
    """The curls behind: r 0 at the ears, 4 their ends."""
    d = 180 - abs(a); s = 1 if a >= 0 else -1; y, rx, rz, w = ((11.25, 3.1, 2.64, 90), (10.2, 3.36, 2.84, 90), (9.2, 3.55, 3.0, 87), (8.35, 3.5, 3.12, 78), (7.55, 3.3, 3.16, 70))[r]; f = 1 + (.045 * math.cos(math.radians(d * 8 + r * 70)) if H.L == 0 and r else 0)
    return el(s * (180 - d * w / 90), rx * f, rz * f, y - (.32 * math.cos(math.radians(d * 12)) if r == 4 and H.L == 0 else 0) + (.009 * d if r == 4 else 0), 2.2)


def flick(P, W):
    """A curl that stands away at the side, broad to the eye from in front and behind."""
    rows = []
    for i, (p, w) in enumerate(zip(P, W)): d = P[min(i + 1, len(P) - 1)] - P[max(i - 1, 0)]; t = V(-d[1], d[0], 0); t /= np.linalg.norm(t); z = V(0, 0, w * .3); rows.append([p + t * w / 2, p + z, p - t * w / 2, p - z, p + t * w / 2])
    grid(rows, lambda u, v: cell('strands', .1 + .7 * tri(u * 2), .02 + .96 * v), lambda m: min(P, key=lambda q: np.linalg.norm(q - m)), smooth=False)


def hair():
    H.part('Hair'); bind(rig.only('Head')); mid = lambda m: V(0, min(m[1], 12) - .3, 0); A = [a for a, _ in ENDS] if H.L == 0 else pick(0, [-180, -122, -75, -45, -19, -6, -3, 24, 39, 75, 122, 180], [-180, -100, -45, -3, 24, 48, 100, 180])
    round_(cap, pick((0, .25, .5, .75, 1), (0, .5, 1), (0, .55, 1)), 'hairF', 'hairB', A, mid)
    bind(paladin.follow); B = list(np.linspace(100, 260, pick(17, 7, 5))); round_(long_, pick((0, 1, 2, 3, 4), (0, 2, 4), (0, 4)), None, 'hairB', B, lambda m: V(0, m[1] + .2, 0))
    if H.L == 2: return
    # the inside, seen below the ears and round the brow
    G = np.linspace(100, 260, pick(7, 4)); grid([[long_(a if a <= 180 else a - 360, q) * V(.86, 1, .85) for a in G] for q in pick((0, 2, 3), (0, 3))], lambda u, v: cell('strands', tri(u * 3), v), lambda m: V(0, m[1], 0) + V(m[0], 0, m[2]) * 3, dark=.3)
    curl = paladin.curl
    if H.L == 0: bind(rig.only('Head')); E = [a for a in A if abs(a) <= 100]; grid([[cap(a, 1) for a in E], [cap(a, 1) * V(.76, 1, .84) + V(0, .15, 0) for a in E]], lambda u, v: cell('strands', tri(u * 5), .5), V(0, 14, 0), dark=.25)
    for s in (1, -1):
        M = lambda x, y, z: V(x * s, y, z); bind(paladin.follow)
        # a long curl before each ear, on the mantle
        curl(pick([M(2.15, 11.4, 1.25), M(2.0, 10.6, 1.3), M(2.22, 9.9, 1.4), M(2.0, 9.2, 1.85), M(1.8, 8.6, 2.2), M(2.05, 8.1, 2.36), M(1.9, 7.8, 2.4)], [M(2.1, 11.4, 1.2), M(2.05, 9.6, 1.5), M(1.9, 7.9, 2.35)]), pick((.7, .8, .78, .7, .55, .34, .03), (.85, .7, .05)))
        if H.L: continue
        # ends that turn up and away all the way down
        for x, y, z, r, up in ((2.75, 12.9, -.2, .9, 1), (2.95, 11.75, -.6, 1.1, -1), (3.1, 10.75, -.5, 1.2, 1), (3.25, 9.75, -.8, 1.25, 1), (3.2, 8.8, -1.0, 1.3, -1), (2.75, 8.1, -1.6, 1.2, 1)): flick([M(x - .25, y + .5 * r, z), M(x + .22, y + .12, z), M(x + .55 * r, y - .16 * r, z + .05), M(x + .84 * r, y + (.02 if up > 0 else -.5) * r, z + .1), M(x + (.92 if up > 0 else .8) * r, y + (.3 if up > 0 else -.78) * r, z + .1)], (.95 * r, .8 * r, .52 * r, .28 * r, .03))
    if H.L == 0: bind(rig.only('Head')); flick([V(-1.5, 14.05, .1), V(-2.15, 13.75, .2), V(-2.6, 13.72, .2), V(-2.82, 13.98, .2), V(-2.72, 14.3, .2)], (.8, .6, .4, .24, .03))
    paladin.ears()


if __name__ == '__main__':
    if len(sys.argv) > 1: painted(sys.argv[1])
    H.OUT = OUT; H.save(flat.build((body, mantle, cape, belt, pendant, head, hair)))
