# The archer: steel breastplate with a slanting strap, plates on shoulders, hips, knees and shins, mail, green tabards before and behind, long green cloak with two round clasps. His green hood is headgear (headgear.py). Parts: Body, Shoulders, Skirt, Cowl, Cape, Belt, Head, Hair; levels near, raid, far.
#   python3 tools/characters/archer.py PICTURE     PICTURE: front and back drawn on template/hero_template.png; writes assets/characters/archer.png and archer.glb
#   python3 tools/characters/archer.py             only the model
# He wears the forest ranger's trunk, legs, arms, shoulder plates and hair and the second assassin's shin plates in his own paint. The paint of the cloak is made here: the picture doesn't show it from behind.
import os, sys, math
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rig, paint, flat, plate_hero as H, forest_ranger as ranger, assassin_2
from rig import V
from plate_hero import put, grid, bind, pick, cell
from flat import seen, round_, laid, el, at, tri, all_round
from thief import spread
OUT = os.path.dirname(os.path.abspath(__file__)) + '/../../assets/characters/archer'
FLAT = {
    'torsoF': ('f', (405, 780, 885, 1115), (330, 230)), 'torsoB': ('b', (363, 780, 843, 1115), (330, 230)), 'padF': ('f', (255, 735, 475, 870), (180, 110)), 'padB': ('b', (213, 735, 433, 870), (180, 110)), 'tab': ('f', (540, 1100, 750, 1396), (170, 240)),
    'cowlF': ('f', (310, 690, 980, 866), (400, 105)), 'cowlB': ('b', (268, 690, 938, 866), (400, 105)),
}
CUT = {
    'lame': ('f', ((283, 837), (374, 860), (352, 888), (273, 868)), (112, 40)), 'sleeve': ('f', ((270, 916), (372, 946), (352, 1008), (258, 956)), (120, 88)), 'vambrace': ('f', ((232, 956), (292, 1006), (248, 1130), (184, 1124)), (104, 152)), 'cuff': ('f', ((190, 1135), (236, 1141), (219, 1192), (167, 1184)), (72, 72)),
    'wrap': ('f', ((301, 1010), (349, 1040), (294, 1140), (255, 1130)), (76, 104)), 'glove': ('f', ((178, 1202), (238, 1202), (238, 1231), (175, 1228)), (64, 40)), 'pants': ('b', ((378, 1300), (545, 1300), (542, 1346), (380, 1346)), (150, 64)), 'bootcuff': ('b', ((400, 1400), (538, 1402), (532, 1448), (400, 1446)), (144, 48)),
    'boot': ('b', ((400, 1456), (518, 1456), (514, 1546), (406, 1546)), (128, 88)), 'shin': ('f', ((417, 1400), (551, 1402), (549, 1522), (418, 1502)), (128, 136)), 'knee': ('f', ((420, 1308), (540, 1308), (540, 1424), (420, 1424)), (124, 120)), 'foot': ('f', ((416, 1536), (540, 1534), (524, 1580), (388, 1582)), (144, 64)),
    'plate': ('f', ((455, 1103), (529, 1110), (515, 1142), (402, 1162)), (112, 60)), 'mail': ('f', ((496, 1200), (530, 1200), (530, 1254), (496, 1254)), (56, 88)), 'leather': ('b', ((520, 1056), (640, 1060), (640, 1082), (520, 1078)), (112, 24)), 'sling': ('b', ((478, 1106), (690, 1066), (690, 1090), (478, 1134)), (170, 28)),
}
MADE = {'face': (400, 347), 'skin': (96, 64), 'steel': (32, 16), 'hair': (128, 80), 'cape': (260, 330), 'disc': (72, 72)}
flat.setup(FLAT, CUT, MADE, {'torsoF': (V(0, 7, 0), V(.93, 1, 1)), 'torsoB': (V(0, 7, 0), V(.93, 1, 1))}, (), {})


# ---------------------------------------------------------------- paint
def cloth(rs, colour=(78, 106, 80)):
    """A cloak of 260 x 330 dots: long folds, washes of paint, a lighter seam."""
    from PIL import Image, ImageFilter
    im = Image.fromarray; blur = lambda q, r: np.array(im(np.clip(q, 0, 255).astype('uint8')).filter(ImageFilter.GaussianBlur(r))).astype(float)
    n = lambda h, w: np.array(im((rs.rand(h, w) * 255).astype('uint8')).resize((260, 330), Image.BICUBIC)).astype(float) / 255 - .5; t = np.linspace(0, 1, 330)[:, None]; f = np.sin(np.linspace(0, 1, 260)[None] * 2 * math.pi * 5.5 + 1.6 * n(3, 4)); l = 1 + .2 * f * (.4 + .6 * t)
    for h_, w_, k in ((7, 5, .13), (11, 9, .1), (5, 12, .1)): q = blur(255.0 * (n(h_, w_) + .25 * n(40, 34) + .22 * f > .03), .8) / 255; l += k * (q - .5) - .1 * np.clip(blur(q * 255, 2.2) / 255 - q, 0, 1)     # washes of paint with darker rims
    a = np.array(colour) * (l + .07 * n(110, 90))[:, :, None] + np.array((-10, -2, 14)) * np.clip(-f, 0, 1)[:, :, None]; g = np.clip(1 - np.abs(f + .95) / .035, 0, 1) * np.clip(t * 2.2 - .5 + n(4, 12), 0, 1); a *= 1 - .5 * blur(g * 255, .6)[:, :, None] / 255
    e = np.minimum(np.arange(260), 259 - np.arange(260))[None, :, None]; a = np.where((e > 5) & (e < 8), a * .66, np.where(e <= 5, a * 1.2, a)); h = (330 - np.arange(330))[:, None, None]; a = np.where((h > 7) & (h < 10), a * .66, np.where(h <= 7, a * 1.2, a))
    return a


def painted(path):
    from PIL import Image, ImageFilter
    pic = flat.pictures(path); im = Image.fromarray; rs = np.random.RandomState(4); cut = flat.straight(pic, CUT); blur = lambda q, r: np.array(im(np.clip(q, 0, 255).astype('uint8')).filter(ImageFilter.GaussianBlur(r))).astype(float); y, x = np.mgrid[0:1664, 0:1248]
    for k, (p, b, wh) in FLAT.items():
        a = pic[p][1].copy(); m = flat.MID[p]; both = lambda x0, x1, y0, y1: a.__setitem__((slice(y0, y1), slice(x0, x1)), a[y0:y1, 2 * m - x1:2 * m - x0][:, ::-1].copy())     # as on the other side
        if k == 'torsoF': a = flat.plain(a, [[(588, 926), (640, 926), (640, 976), (588, 976)]])     # without the scratches that look like letters
        if k == 'cowlF': f = np.hypot(np.minimum(abs(x - 492), abs(x - 798)), y - 789) > 43; f &= ~((y < 742 - .1 * abs(x - 645)) & (abs(x - 645) < 200)) & (a[:, :, 1] > a[:, :, 0].astype(int) + 4) & (a.sum(2) > 90) & (abs(x - 645) < 235); a = spread(a, im(np.where(f, 255, 0).astype('uint8')), b)     # the clasps are parts of their own; no dark face above it
        if k == 'tab': both(645, 750, 1100, 1396)     # the slanting belt lies over the other half
        cut[k] = im(a).crop(b).resize(wh, Image.LANCZOS)
    q = np.array(im(pic['f'][0][752:826, 455:529]).resize((72, 72), Image.LANCZOS)).astype(float); v, u = np.mgrid[0:72, 0:72] - 35.5; r = np.hypot(u, v); lum = np.interp(r, range(37), [np.median(q[(r >= i - 1) & (r < i + 1)].mean(1)) for i in range(37)]); lum = (lum - lum.mean()) * 1.5 + 122 + 14 * np.cos(np.arctan2(v, u) * 8) * ((r > 17) & (r < 28)) + 26 * (-(u + v) / 50) + 60 * np.exp(-((u + 5) ** 2 + (v + 5) ** 2) / 22); cut['disc'] = im(np.clip(lum[:, :, None] * (1, .99, .97), 0, 255).astype('uint8'))     # the clasp without its signs: even all round
    # the cloak: green cloth of the picture's colours in long folds
    cut['cape'] = im(np.clip(cloth(rs), 0, 255).astype('uint8'))
    u = np.abs(np.linspace(-1, 1, 96))[None, :, None]; q = blur(rs.rand(64, 96) * 255, 6); cut['skin'] = im(np.clip(np.array([252, 224, 199]) * (1 - u ** 2) + np.array([236, 188, 160]) * u ** 2 + (q - q.mean())[:, :, None] * .5, 0, 255).astype('uint8'))
    v = np.linspace(-1, 1, 16)[:, None, None]; cut['steel'] = im(np.clip(np.array([190, 190, 188]) - 60 * np.abs(v + .15) + 14 * rs.rand(1, 4, 1).repeat(8, 1), 0, 255).astype('uint8'))
    q = np.array(im((rs.rand(3, 40) * 255).astype('uint8')).resize((128, 80), Image.BICUBIC)).astype(float) / 255 - .5; cut['hair'] = im(np.clip(np.array([112, 76, 50]) + 60 * q[:, :, None] * (1, .85, .7), 0, 255).astype('uint8'))     # not in the picture: brown
    cut['face'] = paint.face(*MADE['face'], rs, **{**paint.MAN, 'hair': (84, 56, 38)}); flat.sheet(cut, OUT + '.png')


# ---------------------------------------------------------------- body: breastplate, legs, arms; shoulder plates
trunk = ranger.trunk
def body():
    H.part('Body'); bind(rig.torso); mid = lambda m: V(0, m[1], 0)
    round_(lambda a, y: trunk(a, y), pick((8.75, 8.2, 7.4, 6.3, 5.0), (8.75, 7.9, 6.3, 5.0), (8.6, 5.0)), 'torsoF', 'torsoB', all_round(pick(16, 8, 4)), mid)
    for s in (1, -1): ranger.leg(s); ranger.arm(s); assassin_2.shin(s, False)


def shoulders(): ranger.shoulders(((-2.1, -1.55), (8.1, 7.88, 8.14), (-2.95, 8.66)), 2)


# ---------------------------------------------------------------- mail, three hip plates on each side, tabards
wide = assassin_2.wide
def skirt():
    H.part('Skirt'); mid = lambda m: V(0, m[1] + .3, 0); bind(rig.skirt); S = all_round(pick(16, 8, 5)); low = pick(3.22, 3.22, 3.3)
    grid([[wide(a, y, -.1 - .1 * (5.2 - y)) for a in S] for y in pick((5.1, 4.2, low), (5.1, low), (5.1, low))], lambda u, v: cell('mail', tri(round(u * (len(S) - 1)) * 1.0), tri(v * 2)), mid)
    if H.L == 0: grid([[wide(a, low, -.3) for a in S], [wide(a, low, -.3) * V(.86, 1, .86) for a in S]], lambda u, v: cell('mail', tri(round(u * (len(S) - 1)) * 1.0), 1), V(0, 9, 0), dark=.45)
    A = pick((0, .22, .5, .78, 1), (0, .5, 1), (0, .5, 1)); Y = pick(((5.1, 4.46, 31), (4.62, 3.9, 37), (4.06, 3.3, 43)), ((5.1, 4.2, 32), (4.3, 3.3, 41)), ((5.1, 3.3, 38),))
    for s in (1, -1):
        for y0, y1, a0 in Y:
            g = lambda y, o, d: [wide(s * (a0 + d + (180 - 2 * a0 - 2 * d) * t), y - .16 * math.sin(math.pi * t) * (y == y1), o) for t in A]
            R = [g(y0, .06, 0), g(y1, .2, 5)]; grid(R, lambda u, v: cell('plate', abs(2 * u - 1), v), mid, smooth=False)
            if H.L == 0: grid([R[1], [p * V(.95, 1, .95) for p in R[1]]], lambda u, v: cell('steel', tri(u * 4), v), V(0, 9, 0), smooth=False, dark=.25)
    for z, b in ((1, 'ClothFront'), (-1, 'ClothBack')):
        bind(rig.cloth(b)); U = pick((-1, -.5, 0, .5, 1), (-1, 0, 1), (-1, 0, 1)); Z = lambda y: 1.8 + .27 * (5.0 - y); low_ = lambda u: 2.1 + .8 * abs(u); pt = lambda u, y: V((.96 + .02 * (5 - (y or low_(u)))) * u, y or low_(u), z * (Z(y or low_(u)) - .12 * abs(u) + (.05 * math.cos(u * 6) * (5 - (y or 2.4)) / 3 if H.L == 0 else 0))); R = [[pt(u, y) for u in U] for y in pick((5.0, 4.1, 3.2, 0), (5.0, 0), (5.0, 0))]
        laid(R, None, lambda m: m - V(0, 0, 2 * z), H.L == 0, uv=lambda q: seen('tab', V(q[0] * z, q[1], 0)))
        if H.L == 0: laid([[p - V(0, 0, .1 * z) for p in r] for r in R], None, lambda m: m + V(0, 0, 2 * z), uv=lambda q: cell('pants', .5 + .4 * q[0], .5), dark=.35)


# ---------------------------------------------------------------- cowl with its clasps, cloak
def cowl(a, r):
    if r == 0: return el(a, 1.4, 1.3, at(a, 9.0, 9.05, 9.2, 9.3, 9.3, 9.2, 9.15))
    if r == 1: return el(a, 2.05, 1.85, at(a, 8.7, 8.8, 9.05, 9.3, 9.2, 9.05, 9.0))
    if r == 2: return el(a, 2.75, 2.3, at(a, 8.22, 8.38, 8.78, 9.2, 8.8, 8.45, 8.3))
    return el(a, 3.02, 2.3 if abs(a) < 90 else 2.46, at(a, 7.68, 7.8, 8.24, 8.92, 8.2, 7.8, 7.66))
def scarf():
    H.part('Cowl'); bind(lambda q: (lambda t, k: {'Chest': 1 - .5 * t, 'Shoulder' + k: .5 * t})(rig.ramp(abs(q[0]), 1.6, 3.0), '.L' if q[0] > 0 else '.R')); A = all_round(pick(18, 8, 5)); round_(cowl, pick((0, 1, 2, 3), (0, 2, 3), (1, 3)), 'cowlF', 'cowlB', A, lambda m: V(m[0] * .6, m[1] - .8, m[2] * .5))
    if H.L == 0: grid([[cowl(a, 3) for a in A], [cowl(a, 3) * V(.82, 1, .84) + V(0, .12, 0) for a in A]], lambda u, v: cell('cowlB', .3 + .4 * tri(u * 6), .5), V(0, 12, 0), dark=.35)
    if H.L == 2: return
    n = pick(10, 6)
    for s in (1, -1):     # round clasps
        c = V(1.58 * s, 8.36, 2.06); o = V(.3 * s, .25, 1); o /= np.linalg.norm(o); b = H.axes(o); f = lambda r, d: [c + o * d + b @ V(math.cos(2 * math.pi * i / n) * r, math.sin(2 * math.pi * i / n) * r, 0) for i in range(n)]; uv = lambda i, r: cell('disc', .5 + r * math.cos(2 * math.pi * i / n), .5 - r * math.sin(2 * math.pi * i / n)); k = f(.36, .06); put([(k[i], k[(i + 1) % n], c + o * .2) for i in range(n)], [(uv(i, .47), uv(i + 1, .47), cell('disc', .46, .46)) for i in range(n)], c - o, H.L == 0)
        if H.L == 0: e = f(.36, -.2); grid([k + k[:1], e + e[:1]], lambda u, v: cell('steel', tri(u * 4), v), c, smooth=False, dark=.2)


def cape():
    H.part('Cape'); hang = rig.cloth('ClothBack'); bind(lambda q: {'Chest': 1.0} if q[1] > 7.4 else rig.torso(q) if q[1] > 5.3 else hang(q)); n = pick(14, 6, 4); U = np.linspace(-1, 1, n + 1); hem = lambda u: 1.0 - .28 * abs(u) ** 5 + (.1 * math.cos(u * 16) if H.L == 0 else 0)
    X = lambda y: float(np.interp(y, (.9, 5.2, 8.5), (3.95, 2.85, 2.25))); Z = lambda y: -float(np.interp(y, (.9, 5.2, 7.0, 8.5), (3.5, 2.6, 2.3, 1.95))); P, W = [], []
    for y in pick((8.5, 7.0, 5.2, 3.8, 2.4, 0), (8.5, 5.2, 0), (8.5, 0)): h = lambda u: y or hem(u); P.append([V(X(h(u)) * math.sin(u * 1.25) / math.sin(1.25), h(u), Z(h(u)) + 1.25 * abs(u) ** 2.4 * (1 + .1 * (8.5 - h(u)) / 2) + (.16 * math.cos(u * 17) * (8.6 - h(u)) / 7.4 if H.L == 0 else 0)) for u in U]); W.append([cell('cape', .5 + .5 * u, (8.5 - (y or 1.0)) / 7.5) for u in U])
    T, S = [], []
    for A, B, C, D in zip(P, P[1:], W, W[1:]):
        for j in range(n): q, w = [A[j], A[j + 1], B[j + 1], B[j]], [C[j], C[j + 1], D[j + 1], D[j]]; T += [(q[0], q[1], q[2]), (q[0], q[2], q[3])]; S += [(w[0], w[1], w[2]), (w[0], w[2], w[3])]
    put(T, S, lambda m: V(m[0] * .3, m[1], .5), H.L < 2)
    if H.L < 2: put([tuple(p * V(.985, 1, 1) + V(0, 0, .16) for p in t) for t in T], S, lambda m: m + (m - V(m[0] * .3, m[1], .5)) * 2, True, .32)     # its inside, seen from the front


# ---------------------------------------------------------------- belts
def belt():
    H.part('Belt'); bind(rig.torso); mid = lambda m: V(0, m[1], 0)
    if H.L == 2: return
    f = lambda a, y: trunk(a, y, .12); A = all_round(pick(16, 8)); round_(f, (5.72, 5.08), 'torsoF', 'torsoB', A, mid)
    if H.L == 0:
        for y in (5.72, 5.08): grid([[f(a, y) for a in A], [f(a, y) * V(.93, 1, .92) for a in A]], lambda u, v: cell('leather', tri(u * 6), v), V(0, 5.4, 0), dark=.2)
        for c, w, h, r, z in ((V(-.18, 5.29, 0), .39, .31, 0, 1.88), (V(-.02, 7.2, 0), .31, .27, -33, 1.98)):     # buckles stand out
            q = math.radians(r); k = [V(c[0] + (a * w) * math.cos(q) - (b * h) * math.sin(q), c[1] + (a * w) * math.sin(q) + (b * h) * math.cos(q), z) for a, b in ((-1, 1), (1, 1), (1, -1), (-1, -1))]; put([(k[0], k[1], k[2]), (k[0], k[2], k[3])], [[seen('torsoF', k[i]) for i in t] for t in ((0, 1, 2), (0, 2, 3))], V(0, c[1], 0), False); grid([k + k[:1], [p - V(0, 0, .2) for p in k + k[:1]]], lambda u, v: cell('steel', u, v), V(c[0], c[1], z - .1), smooth=False)
    bind(rig.skirt); g = lambda a, d: wide(a, 4.92 - .26 * math.sin(math.radians(a)) + d, .24); R = [[g(a, .15) for a in A], [g(a, -.16) for a in A]]; grid(R, lambda u, v: cell('sling', tri(u * 6), v), mid)
    if H.L == 0: grid([R[1], [p * V(.93, 1, .92) for p in R[1]]], lambda u, v: cell('leather', tri(u * 6), v), V(0, 6, 0), dark=.3)


def head(): H.head()


if __name__ == '__main__':
    if len(sys.argv) > 1: painted(sys.argv[1])
    H.OUT = OUT; H.save(flat.build((body, shoulders, skirt, scarf, cape, belt, head, ranger.hair)))
