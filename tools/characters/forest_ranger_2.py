# The second forest ranger: carved leather with crossed straps, green cloak with a silver tree and a leaf brooch, two strips below each shoulder plate, long fair-brown hair. His quiver is gear of its own (headgear.py). Parts: Body, Shoulders, Cowl, Cape, Belt, Head, Hair; levels near, raid, far.
#   python3 tools/characters/forest_ranger_2.py PICTURE     PICTURE: front and back drawn on template/hero_template.png; writes assets/characters/forest_ranger_2.png and forest_ranger_2.glb
#   python3 tools/characters/forest_ranger_2.py             only the model
# He wears the first ranger's trunk, legs, arms, shoulder plates and pouches and the paladin's long hair, in his own paint.
import os, sys, math
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rig, paint, flat, plate_hero as H, paladin, forest_ranger as ranger
from rig import V
from plate_hero import put, grid, bind, pick, cell
from flat import seen, round_, laid, el, at, tri, all_round
from thief import spread
OUT = os.path.dirname(os.path.abspath(__file__)) + '/../../assets/characters/forest_ranger_2'
FLAT = {
    'torsoF': ('f', (405, 770, 885, 1200), (320, 286)), 'tunF': ('f', (370, 1110, 920, 1296), (320, 108)), 'cowlF': ('f', (335, 680, 955, 850), (384, 105)), 'cowlB': ('b', (293, 690, 913, 880), (384, 118)),
    'padF': ('f', (270, 735, 490, 865), (170, 100)), 'padB': ('b', (225, 715, 445, 865), (170, 116)), 'capeB': ('b', (355, 790, 851, 1485), (300, 420)), 'hairF': ('f', (375, 208, 915, 700), (324, 295)), 'hairB': ('b', (330, 208, 876, 840), (310, 359)),
}
CUT = {
    'lame': ('f', ((291, 826), (362, 859), (344, 884), (269, 851)), (96, 40)), 'sleeve': ('f', ((286, 928), (372, 962), (345, 1022), (258, 965)), (112, 80)), 'vambrace': ('f', ((219, 969), (286, 1001), (248, 1134), (186, 1116)), (96, 144)),
    'cuff': ('f', ((191, 1134), (243, 1141), (219, 1194), (167, 1184)), (72, 72)), 'wrap': ('f', ((294, 1012), (343, 1041), (301, 1126), (262, 1109)), (72, 96)), 'glove': ('f', ((178, 1198), (232, 1206), (230, 1232), (174, 1226)), (64, 40)),
    'pants': ('f', ((556, 1292), (612, 1285), (600, 1365), (556, 1372)), (112, 88)), 'bootcuff': ('f', ((548, 1398), (600, 1388), (590, 1442), (540, 1440)), (96, 44)), 'lace': ('f', ((480, 1450), (560, 1450), (560, 1525), (484, 1525)), (80, 80)), 'heel': ('b', ((408, 1470), (466, 1480), (466, 1520), (408, 1520)), (80, 80)),
    'foot': ('f', ((452, 1536), (556, 1534), (554, 1580), (402, 1582)), (144, 64)), 'knee': ('f', ((433, 1300), (549, 1300), (549, 1414), (433, 1414)), (112, 112)), 'leaf': ('f', ((574, 781), (682, 781), (682, 828), (574, 828)), (108, 48)),
    'pouch': ('f', ((810, 1070), (890, 1064), (898, 1172), (812, 1178)), (80, 104)), 'leather': ('f', ((456, 1043), (520, 1050), (520, 1074), (456, 1066)), (96, 32)), 'tag': ('f', ((749, 1100), (785, 1100), (789, 1236), (747, 1236)), (32, 112)), 'strands': ('b', ((560, 420), (680, 420), (680, 540), (560, 540)), (120, 112)),
}
MADE = {'face': (400, 347), 'skin': (96, 64), 'steel': (32, 16), 'boot': (160, 80)}
flat.setup(FLAT, CUT, MADE, {'hairB': (V(0, 11.0, 0), V(.93, .97, 1)), 'hairF': (V(0, 11.8, 0), V(.92, .95, 1))}, ('lace', 'heel'), {'hair': 'strands'})
HAIR = (178, 154, 122)
BROW = ((0, 7, 14, 25, 32, 39, 52, 66, 90, 180), (12.5, 12.56, 12.62, 12.45, 12.0, 11.55, 11.15, 11.0, 11.0, 11.0))     # where the hair ends over the brow and the ears


# ---------------------------------------------------------------- paint
def painted(path):
    from PIL import Image, ImageFilter
    pic = flat.pictures(path); im = Image.fromarray; rs = np.random.RandomState(4); cut = flat.straight(pic, CUT); blur = lambda q, r: np.array(im(np.clip(q, 0, 255).astype('uint8')).filter(ImageFilter.GaussianBlur(r))).astype(float); y, x = np.mgrid[0:1664, 0:1248]
    for k, (p, b, wh) in FLAT.items():
        a = pic[p][1].copy(); m = flat.MID[p]; both = lambda x0, x1, y0, y1: a.__setitem__((slice(y0, y1), slice(x0, x1)), a[y0:y1, 2 * m - x1:2 * m - x0][:, ::-1].copy())     # as on the other side
        mask = lambda f, n=9: im(np.where(f, 255, 0).astype('uint8')).filter(ImageFilter.MedianFilter(7)).filter(ImageFilter.MinFilter(n)); q = a.astype(int); green = q[:, :, 1] > q[:, :, 0] + 5
        if k == 'torsoF':     # pouches and sleeves are parts of their own: the leather beside them goes on
            a[1036:1200, 405:500] = a[1036:1200, 505:600][:, ::-1]; a[1036:1200, 790:885] = a[1036:1200, 505:600]; a[890:1036, 405:446] = a[890:1036, 446:487][:, ::-1]; a[890:1036, 844:885] = a[890:1036, 803:844][:, ::-1]
        if k == 'tunF': a[1110:1192, 370:500] = a[1192:1212, 420:500].mean((0, 1)); both(645, 920, 1110, 1296)
        if k == 'cowlF': n = (x > 560) & (x < 735) & (y < 778 - .35 * abs(x - 643)); o = a.copy(); a = spread(a, mask(green & (q.sum(2) > 150) & (y < 822) & ~((x > 560) & (x < 735) & (y < 790)) & ~((x > 566) & (x < 690) & (y > 776)), 7), b); n = blur(np.where(n, 255, 0), 2)[:, :, None] / 255; a = (o * n + a * (1 - n)).astype('uint8')     # hair and brooch are parts of their own
        if k == 'cowlB': a = spread(a, mask(green & (q.sum(2) > 170) & (y < 868)), b); both(293, 603, 690, 880)
        if k in ('padF', 'padB'): g = q.mean(2, keepdims=True) * (1.02, .99, .97); a = np.clip(q * .4 + g * .6, 0, 255).astype('uint8')     # less rust: a little of it covers the whole plate
        if k == 'padB': both(225, 445, 715, 865)     # the quiver hangs over it
        if k == 'capeB':     # without quiver, strap and hair: the cloth below goes on up, and one side is as the other
            f = lambda y0, y1: np.clip((np.arange(1664) - y0) / (y1 - y0), 0, 1)[:, None, None]; c = a.copy(); c[:, 603:665] = a[:, 665:727][:, ::-1]; a = (c * (1 - f(1130, 1200)) + a * f(1130, 1200)).astype('uint8')
            a[790:1200, 603:851] = np.array(im(a[960:1200, 603:851]).resize((248, 410), Image.BICUBIC)); c = a.copy(); both(355, 603, 790, 1485); a = (a * (1 - f(1130, 1200)) + c * f(1130, 1200)).astype('uint8')
        if k in ('hairF', 'hairB'):     # only the hair, spread over brow, ears and neck, with equal light on both sides, so that front and back meet
            X, Y = (x - m) / flat.DOT, (flat.FEET - y) / flat.DOT; g = np.degrees(np.arcsin(np.clip(X / 2.6, -1, 1))); e = np.interp(np.abs(g), *BROW) if p == 'f' else np.interp(np.abs(X), (0, .8, 1.6, 2.1, 2.6), (8.75, 8.8, 9.1, 10.6, 10.9)); s = q.sum(2)
            f = (Y > e) & (q[:, :, 0] > q[:, :, 1] + 6) & (q[:, :, 0] - q[:, :, 2] < 90) & ((s > 230) | (Y > e + .9)) & ((q[:, :, 0] - q[:, :, 1] < 36) & ~((s > 610) & (q[:, :, 0] - q[:, :, 2] > 36)) | (Y > e + 1.1)); f &= ~((p == 'b') & (x < 440 + .55 * (y - 650)) & (y > 640)); a = spread(a, mask(f), b)
            q = a[b[1]:b[3], b[0]:b[2]].astype(float); c = blur(q, 38); w = np.clip((np.abs(np.linspace(-1, 1, q.shape[1])) - .45) / .4, 0, 1)[None, :, None]; a[b[1]:b[3], b[0]:b[2]] = np.clip(q + (np.array(HAIR) - c) * w, 0, 255)
        cut[k] = im(a).crop(b).resize(wh, Image.LANCZOS)
    cut['boot'] = Image.new('RGB', MADE['boot']); cut['boot'].paste(cut['lace'], (0, 0)); cut['boot'].paste(cut['heel'], (80, 0))     # from the lacing in front to the heel
    u = np.abs(np.linspace(-1, 1, 96))[None, :, None]; q = blur(rs.rand(64, 96) * 255, 6); cut['skin'] = im(np.clip(np.array([252, 224, 199]) * (1 - u ** 2) + np.array([236, 188, 160]) * u ** 2 + (q - q.mean())[:, :, None] * .5, 0, 255).astype('uint8'))
    v = np.linspace(-1, 1, 16)[:, None, None]; cut['steel'] = im(np.clip(np.array([190, 190, 188]) - 60 * np.abs(v + .15) + 14 * rs.rand(1, 4, 1).repeat(8, 1), 0, 255).astype('uint8'))
    a = np.array(paint.face(*MADE['face'], rs, **{**paint.MAN, 'hair': (104, 78, 50)})); n = 95; a[:n] = a[n:n + 12].mean(0)[None] * np.linspace(.96, 1, n)[:, None, None]; cut['face'] = im(a); flat.sheet(cut, OUT + '.png')     # his brow is open: no shadow of a fringe


# ---------------------------------------------------------------- body: jerkin, tunic
trunk, tunic = ranger.trunk, ranger.tunic
def body():
    H.part('Body'); bind(rig.torso); mid = lambda m: V(0, m[1], 0)
    round_(lambda a, y: trunk(a, y), pick((9.1, 8.3, 7.4, 6.3, 5.2), (9.1, 7.9, 6.3, 5.2), (8.7, 5.2)), 'torsoF', 'torsoF', all_round(pick(16, 8, 4)), mid)
    if H.L < 2:     # two points of the jerkin below the belt
        for s in (1, -1): A = [s * a for a in pick((1, 8, 15, 32, 58), (1, 15, 58))]; laid([[tunic(a, 5.3, .16) for a in A], [tunic(a, y, .19) for a, y in zip(A, pick((4.86, 4.6, 4.37, 4.5, 4.62), (4.86, 4.37, 4.62)))]], 'torsoF', mid, False)
    # the tunic: open in front below the belt, with a turned edge
    bind(rig.skirt); B = list(np.linspace(.01, 359.99, pick(19, 9, 7))); low = lambda a: 3.3 + .62 * min(abs(a), 180 - min(abs(a), 90)) / 90 * .6
    def surf(a, t): s = 1 if a >= 0 else -1; g = 1 + 11 * t; b = s * (g + (180 - g) * abs(a) / 180); return tunic(b, 5.3 + (low(b) - 5.3) * t, .1 + (.05 * t * math.cos(math.radians(b * 9)) if H.L == 0 else 0))
    round_(surf, pick((0, .5, 1), (0, 1), (0, 1)), 'tunF', 'tunF', B, mid)
    if H.L == 0: G = [a if a <= 180 else a - 360 for a in B]; grid([[surf(a, 1) for a in G], [surf(a, 1) * V(.92, 1, .9) + V(0, .05, 0) for a in G]], lambda u, v: cell('pants', tri(u * 6), .5), V(0, 9, 0), dark=.35)
    for s in (1, -1): ranger.leg(s); ranger.arm(s)


# ---------------------------------------------------------------- shoulder plates, cowl with its brooch, cape
def shoulders(): ranger.shoulders(((-2.2, -1.22), (7.76, 7.82, 8.06), (-2.6, 8.68)), 2)


def cowl(a, r):
    if r == 0: return el(a, 1.42, 1.3, at(a, 9.12, 9.15, 9.2, 9.3, 9.3, 9.2, 9.15))
    if r == 1: return el(a, 2.05, 1.85, at(a, 8.75, 8.85, 9.1, 9.3, 9.2, 9.05, 9.0))
    if r == 2: return el(a, 2.75, 2.3, at(a, 8.38, 8.5, 8.8, 9.15, 8.8, 8.45, 8.3))
    return el(a, 2.98, 2.26 if abs(a) < 90 else 2.42, at(a, 8.03, 8.1, 8.42, 8.86, 8.35, 7.85, 7.64))
def scarf():
    H.part('Cowl'); follow = lambda q: (lambda t, k: {'Chest': 1 - .5 * t, 'Shoulder' + k: .5 * t})(rig.ramp(abs(q[0]), 1.6, 3.0), '.L' if q[0] > 0 else '.R'); bind(follow); A = all_round(pick(18, 8, 5)); round_(cowl, pick((0, 1, 2, 3), (0, 2, 3), (1, 3)), 'cowlF', 'cowlB', A, lambda m: V(m[0] * .6, m[1] - .8, m[2] * .5))
    if H.L: return
    grid([[cowl(a, 3) for a in A], [cowl(a, 3) * V(.82, 1, .84) + V(0, .12, 0) for a in A]], lambda u, v: cell('cowlB', .3 + .4 * tri(u * 6), .5), V(0, 12, 0), dark=.35)
    # a silver leaf
    bind(rig.torso); P = [(.02, .95), (.3, .5), (.48, .3), (.72, .16), (.98, .06), (.86, .5), (.66, .84), (.42, .9), (.3, .72)]; f = lambda u, v, z=0.0: V((560 + 136 * u - 645) / flat.DOT, (flat.FEET - 774 - 60 * v) / flat.DOT, 2.52 + z - .25 * abs(u - .5)); c = f(.6, .5, .12); n = len(P); put([(f(*P[i]), f(*P[(i + 1) % n]), c) for i in range(n)], [(cell('leaf', *P[i]), cell('leaf', *P[(i + 1) % n]), cell('leaf', .6, .5)) for i in range(n)], c - V(0, 0, 2), False)
    grid([[f(*p) for p in P + P[:1]], [f(*p, -.16) for p in P + P[:1]]], lambda u, v: cell('steel', u, v), c - V(0, 0, .15), smooth=False)


def cape():
    H.part('Cape'); hang = rig.cloth('ClothBack'); bind(lambda q: {'Chest': 1.0} if q[1] > 7.4 else rig.torso(q) if q[1] > 5.3 else hang(q)); U = np.linspace(-1, 1, pick(12, 6, 3) + 1)
    X = lambda y: float(np.interp(y, (1.2, 5.2, 8.3), (3.1, 2.45, 2.1))); Z = lambda y: -float(np.interp(y, (1.2, 5.2, 7.0, 8.3), (3.3, 2.5, 2.25, 1.95))); W = lambda y: float(np.interp(y, (1.2, 5.2, 8.2), (2.06, 1.76, 1.58)))     # W: half its width in the picture
    def rows(uv=False):
        out = []
        for y in pick((8.3, 6.8, 5.2, 3.9, 2.6, 0), (8.3, 5.2, 0), (8.3, 0)): h = lambda u: y or 1.24 + .5 * abs(u) ** 2.4; out.append([V(W(h(u)) * u, h(u), 0) if uv else V(X(h(u)) * u, h(u), Z(h(u)) + .5 * u * u + (.12 * math.cos(u * 12) * (8.4 - h(u)) / 7 if H.L == 0 else 0)) for u in U])
        return out
    P, Q = rows(), rows(True); T, S = [], []
    for A, B, C, D in zip(P, P[1:], Q, Q[1:]):
        for j in range(len(U) - 1): q = [A[j], A[j + 1], B[j + 1], B[j]]; w = [seen('capeB', k) for k in (C[j], C[j + 1], D[j + 1], D[j])]; T += [(q[0], q[1], q[2]), (q[0], q[2], q[3])]; S += [(w[0], w[1], w[2]), (w[0], w[2], w[3])]
    put(T, S, lambda m: m + V(0, 0, 2), H.L < 2)
    if H.L == 0: put([tuple(p + V(0, 0, .2) for p in t) for t in T], S, lambda m: m - V(0, 0, 2), True, .3)     # its inside, seen from the front


# ---------------------------------------------------------------- belt with its hanging end, buckles, pouches
def belt():
    H.part('Belt'); bind(rig.torso); mid = lambda m: V(0, m[1], 0)
    if H.L == 2: return
    f = lambda a, y: trunk(a, y, .1); A = all_round(pick(16, 8)); round_(f, (5.86, 5.2), 'torsoF', 'torsoF', A, mid)
    if H.L == 0:
        grid([[f(a, 5.86) for a in A], [trunk(a, 5.86) for a in A]], lambda u, v: cell('leather', tri(u * 6), v), V(0, 5, 0), dark=.2)
        for c, w, h, r, z in ((V(-.1, 5.45, 0), .32, .3, 0, 1.84), (V(-.19, 7.34, 0), .33, .27, -40, 1.98)):     # they stand out
            q = math.radians(r); k = [V(c[0] + (a * w) * math.cos(q) - (b * h) * math.sin(q), c[1] + (a * w) * math.sin(q) + (b * h) * math.cos(q), z) for a, b in ((-1, 1), (1, 1), (1, -1), (-1, -1))]; put([(k[0], k[1], k[2]), (k[0], k[2], k[3])], [[seen('torsoF', k[i]) for i in t] for t in ((0, 1, 2), (0, 2, 3))], V(0, c[1], 0), False); grid([k + k[:1], [p - V(0, 0, .2) for p in k + k[:1]]], lambda u, v: cell('steel', u, v), V(c[0], c[1], z - .1), smooth=False)
        bind(rig.skirt); R = [[V(1.26 + d, y, z) for d in (-w, w)] for y, w, z in ((5.25, .16, 1.75), (4.6, .16, 1.92), (3.95, .19, 2.08), (3.75, .02, 2.12))]; laid(R, None, lambda m: m - V(0, 0, 2), False, uv=lambda q: cell('tag', .5 + (q[0] - 1.26) / .4, (5.15 - q[1]) / 1.42)); grid([[r[0] for r in R] + [r[1] for r in R[::-1]], [r[0] - V(0, 0, .14) for r in R] + [r[1] - V(0, 0, .14) for r in R[::-1]]], lambda u, v: cell('leather', u, v), V(1.26, 4.5, 1.9), smooth=False, dark=.2)
    for a in (62, -62): ranger.pouch(tunic(a, 4.88, .4), V(.92, 1.15, .6))


# ---------------------------------------------------------------- head, hair
def head(): H.head(True)


def long_(a, r):
    """The hair behind: r 0 at the ears, 4 its ends, on the cowl."""
    d = 180 - abs(a); s = 1 if a >= 0 else -1; y, rx, rz, w = ((11.2, 2.45, 2.37, 90), (10.4, 2.58, 2.42, 90), (9.7, 2.68, 2.52, 86), (9.1, 2.7, 2.64, 80), (8.45, 2.6, 2.74, 74))[r]; f = 1 + (.035 * math.cos(math.radians(d * 9)) * r / 4 if H.L == 0 else 0)
    return el(s * (180 - d * w / 90), rx * f, rz * f, y - (.26 * math.cos(math.radians(d * 11)) if r == 4 and H.L == 0 else 0) + (.005 * d if r == 4 else 0), 2.5 if r > 1 else 2.0)


def locks():
    bind(paladin.follow)
    for s in (1, -1):
        M = lambda x, y, z: V(x * s, y, z); paladin.curl(pick([M(2.0, 11.35, 1.12), M(2.08, 10.6, 1.08), M(2.02, 9.9, 1.3), M(1.95, 9.3, 1.66), M(1.72, 8.85, 1.98), M(1.76, 8.5, 2.08)], [M(2.02, 11.3, 1.1), M(2.0, 9.9, 1.35), M(1.7, 8.5, 2.1)]), pick((.6, .82, .8, .66, .42, .03), (.75, .6, .05)))
        if H.L == 0:     # ends that turn outwards beside the neck
            for p, t, w in ((V(2.42, 10.5, -.55), V(3.12, 9.85, -.35), .75), (V(2.35, 9.9, -.7), V(2.85, 8.95, -.55), .8)): H.lockk(p * V(s, 1, 1), t * V(s, 1, 1), w, V(0, 10.6, -.4), V(-.1 * s, -.16, 0), 0, True)


def hair(): paladin.hair(False, locks, 101, BROW, long_)


if __name__ == '__main__':
    if len(sys.argv) > 1: painted(sys.argv[1])
    H.OUT = OUT; H.save(flat.build((body, shoulders, scarf, cape, belt, head, hair)))
