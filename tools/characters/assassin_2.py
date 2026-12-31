# The second assassin: dark leather with crossed straps and mail, steel collar, shoulder, knee and shin plates, torn coat skirts with a studded tab before and behind. His black hood and the mask of a skull are headgear (headgear.py). Parts: Body, Shoulders, Skirt, Belt, Head, Hair; levels near, raid, far.
#   python3 tools/characters/assassin_2.py PICTURE     PICTURE: front and back drawn on template/hero_template.png; writes assets/characters/assassin_2.png and assassin_2.glb
#   python3 tools/characters/assassin_2.py             only the model
# He wears the forest ranger's trunk, legs, arms, shoulder plates and pouches in his own paint.
import os, sys, math
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rig, paint, flat, plate_hero as H, forest_ranger as ranger
from rig import V
from plate_hero import put, grid, bind, pick, cell
from flat import seen, round_, laid, el, tri, all_round
OUT = os.path.dirname(os.path.abspath(__file__)) + '/../../assets/characters/assassin_2'
FLAT = {
    'torsoF': ('f', (405, 745, 885, 1105), (330, 248)), 'torsoB': ('b', (363, 745, 843, 1105), (330, 248)), 'padF': ('f', (262, 690, 502, 850), (190, 126)), 'padB': ('b', (220, 690, 460, 850), (190, 126)), 'tab': ('f', (545, 1105, 745, 1335), (174, 200)),
}
CUT = {
    'lame': ('f', ((276, 852), (384, 870), (372, 898), (264, 874)), (112, 40)), 'sleeve': ('f', ((300, 912), (400, 940), (362, 1008), (258, 950)), (120, 88)), 'vambrace': ('f', ((214, 956), (288, 1002), (243, 1126), (182, 1118)), (104, 152)), 'cuff': ('f', ((186, 1128), (232, 1136), (216, 1186), (166, 1180)), (72, 72)),
    'wrap': ('f', ((292, 1014), (346, 1038), (298, 1128), (256, 1104)), (76, 104)), 'glove': ('f', ((180, 1194), (232, 1200), (230, 1228), (172, 1224)), (64, 40)), 'pants': ('b', ((400, 1296), (550, 1296), (540, 1346), (398, 1346)), (150, 64)), 'bootcuff': ('b', ((392, 1402), (538, 1404), (528, 1448), (396, 1446)), (144, 48)),
    'boot': ('b', ((400, 1456), (516, 1456), (512, 1540), (400, 1540)), (128, 88)), 'shin': ('f', ((440, 1398), (552, 1398), (556, 1518), (446, 1500)), (128, 136)), 'knee': ('f', ((433, 1299), (550, 1299), (550, 1412), (433, 1412)), (124, 120)), 'foot': ('f', ((440, 1530), (556, 1528), (548, 1576), (404, 1580)), (144, 64)),
    'pouch': ('f', ((822, 1062), (893, 1058), (908, 1176), (832, 1180)), (88, 128)), 'leather': ('b', ((560, 1062), (740, 1060), (740, 1082), (560, 1084)), (112, 24)), 'coat': ('b', ((716, 1150), (820, 1160), (850, 1276), (752, 1272)), (120, 168)), 'mail': ('f', ((456, 985), (508, 985), (508, 1036), (456, 1036)), (80, 80)),
    'sling': ('b', ((640, 1086), (812, 1114), (812, 1138), (640, 1110)), (150, 28)), 'thigh': ('f', ((500, 1244), (550, 1254), (548, 1280), (496, 1270)), (72, 36)), 'cloth': ('b', ((470, 420), (590, 420), (590, 520), (470, 520)), (112, 96)),
}
MADE = {'face': (400, 347), 'skin': (96, 64), 'steel': (32, 16), 'hair': (128, 80)}
flat.setup(FLAT, CUT, MADE, {'torsoF': (V(0, 7, 0), V(.92, 1, 1)), 'torsoB': (V(0, 7, 0), V(.92, 1, 1))}, (), {})


# ---------------------------------------------------------------- paint
def painted(path):
    from PIL import Image, ImageFilter
    pic = flat.pictures(path); im = Image.fromarray; rs = np.random.RandomState(4); cut = flat.straight(pic, CUT); blur = lambda q, r: np.array(im(np.clip(q, 0, 255).astype('uint8')).filter(ImageFilter.GaussianBlur(r))).astype(float)
    for k, (p, b, wh) in FLAT.items():
        a = pic[p][1].copy(); m = flat.MID[p]; both = lambda x0, x1, y0, y1: a.__setitem__((slice(y0, y1), slice(x0, x1)), a[y0:y1, 2 * m - x1:2 * m - x0][:, ::-1].copy())     # as on the other side
        if k == 'torsoF': a = flat.plain(a, [[(566, 780), (640, 802), (640, 824), (572, 806)], [(650, 802), (724, 780), (718, 806), (650, 824)], [(590, 822), (638, 834), (638, 900), (628, 900)], [(652, 834), (700, 822), (662, 900), (652, 900)]], 35, True); both(790, 885, 1040, 1105)     # the collar without its signs; the pouch is a part of its own
        if k == 'torsoB': both(363, 520, 1030, 1105)
        if k == 'tab':     # the slanting belt over it is a part of its own
            a[1105:1160] = a[1199:1254]
        cut[k] = im(a).crop(b).resize(wh, Image.LANCZOS)
    u = np.abs(np.linspace(-1, 1, 96))[None, :, None]; q = blur(rs.rand(64, 96) * 255, 6); cut['skin'] = im(np.clip(np.array([252, 224, 199]) * (1 - u ** 2) + np.array([236, 188, 160]) * u ** 2 + (q - q.mean())[:, :, None] * .5, 0, 255).astype('uint8'))
    v = np.linspace(-1, 1, 16)[:, None, None]; cut['steel'] = im(np.clip(np.array([176, 174, 172]) - 60 * np.abs(v + .15) + 14 * rs.rand(1, 4, 1).repeat(8, 1), 0, 255).astype('uint8'))
    q = np.array(im((rs.rand(3, 40) * 255).astype('uint8')).resize((128, 80), Image.BICUBIC)).astype(float) / 255 - .5; cut['hair'] = im(np.clip(np.array([56, 46, 44]) + 44 * q[:, :, None] * (1, .9, .85), 0, 255).astype('uint8'))     # not in the picture: the hood hides it
    cut['face'] = paint.face(*MADE['face'], rs, **{**paint.MAN, 'hair': (52, 42, 40)}); flat.sheet(cut, OUT + '.png')


# ---------------------------------------------------------------- body: jerkin, the cloth round the neck, legs with shin plates, arms
trunk = ranger.trunk
def body():
    H.part('Body'); bind(rig.torso); mid = lambda m: V(0, m[1], 0)
    round_(lambda a, y: trunk(a, y), pick((8.95, 8.3, 7.4, 6.3, 5.1), (8.95, 7.9, 6.3, 5.1), (8.7, 5.1)), 'torsoF', 'torsoB', all_round(pick(16, 8, 4)), mid)
    A = all_round(pick(14, 7, 4)); c = lambda a, r: el(a, *pick(((1.45, 1.35), (2.0, 1.85), (2.12, 1.95), (1.75, 1.6)), ((1.45, 1.35), (2.12, 1.95), (1.75, 1.6)), ((1.5, 1.4), (2.1, 1.9)))[r], (9.3, 9.2, 8.86, 8.5)[r if H.L == 0 else (0, 2, 3)[r]] - .16 * max(0, math.cos(math.radians(a))))
    bind(rig.only('Chest')); grid([[c(a, r) for a in A] for r in range(pick(4, 3, 2))], lambda u, v: cell('cloth', tri(u * 4), v), lambda m: V(m[0] * .7, m[1] - .3, m[2] * .7))
    for s in (1, -1): ranger.leg(s); ranger.arm(s); shin(s)


def shin(s, strap=1.0):
    """strap: how wide that round the thigh is; 0 leaves it out."""
    if H.L == 2: return
    K = '.L' if s > 0 else '.R'; x = 1.6 * s; bind(rig.leg(K)); Q = np.linspace(-68, 68, pick(5, 4)); mid = lambda m: V(x, m[1], 0)
    R = [[V(x + math.sin(math.radians(q)) * r, y + d * abs(q) / 68, z + math.cos(math.radians(q)) * r * (1.12 if q == 0 else 1)) for q in Q] for y, d, r, z in pick([(1.92, .2, 1.1, .02), (1.4, .06, .98, .1), (.88, -.16, 1.0, .22)], [(1.92, .2, 1.1, .02), (.88, -.16, 1.0, .22)])]
    grid(R, lambda u, v: cell('shin', u if s < 0 else 1 - u, v), mid, smooth=False)
    if H.L == 0: rim = R[-1]; grid([rim, [mid(p) + (p - mid(p)) * .84 for p in rim]], lambda u, v: cell('boot', tri(u * 2), .1), V(x, 3, 0), dark=.3)
    if H.L == 0 and strap: grid([[V(x + math.sin(q) * r * strap, y, -.02 + math.cos(q) * r * strap) for q in np.linspace(0, 2 * math.pi, 9)] for y, r in ((3.52, 1.13), (3.22, 1.17))], lambda u, v: cell('thigh', tri(u * 4), v), mid)     # the strap round the thigh


def shoulders(): ranger.shoulders(((-2.3, -1.4), (7.86, 7.86, 8.0), (-2.72, 8.8)), 2)


# ---------------------------------------------------------------- coat skirts, mail below the belt, studded tabs
def wide(a, y, off=0.0): t = max(5.3 - y, 0); return el(a, 2.06 + .37 * t + off, 1.6 + .37 * t + off, y, 2.15)
def edge(y): return float(np.interp(y, (2.0, 2.9, 4.0, 5.2), (69, 60, 43, 27)))     # where they open in front
def skirt():
    H.part('Skirt'); mid = lambda m: V(0, m[1] + .3, 0); bind(rig.skirt); S = all_round(pick(14, 7, 5))
    grid([[wide(a, y, -.14) for a in S] for y in pick((5.2, 4.1), (5.2, 4.1), (5.2, 3.9))], lambda u, v: cell('mail', tri(u * 16), tri(v * 1.8)), mid)
    if H.L == 0: grid([[wide(a, 4.1, -.14) for a in S], [wide(a, 4.1, -.14) * V(.85, 1, .85) for a in S]], lambda u, v: cell('mail', tri(u * 8), 1), V(0, 9, 0), dark=.45)
    C = pick((0, .1, .2, .3, .42, .54, .66, .76, .88, 1), (0, .2, .42, .7, 1), (0, .45, 1)); hem = pick((1.95, 2.55, 2.3, 2.75, 2.3, 2.7, 2.2, 2.85, 2.95, 3.12), (1.95, 2.5, 2.4, 2.45, 3.1), (2.0, 2.5, 3.0)); rows = pick((0, .35, .7, 1), (0, .5, 1), (0, 1))
    for s in (1, -1):
        def surf(i, t): y = 5.25 + (hem[i] - 5.25) * t; a0, a1 = edge(y), float(np.interp(y, (3.0, 5.0), (144, 154))); return wide(s * (a0 + (a1 - a0) * C[i]), y, .05 + (.06 * t * math.cos(i * 2.4) if H.L == 0 else 0))
        P = [[surf(i, t) for i in range(len(C))] for t in rows]; uv = lambda q: cell('coat', 0, 0); f = lambda u, v: cell('coat', .96 * (1 - abs(2 * C[min(round(u * (len(C) - 1)), len(C) - 1)] - 1)) + .02, rows[min(round(v * (len(rows) - 1)), len(rows) - 1)])
        grid(P, f, mid)
        if H.L == 0: grid([[p * V(.94, 1, .94) + V(0, .05, 0) for p in r] for r in P], f, lambda m: m + V(m[0], 0, m[2]) * 2, dark=.3); grid([[P[r][0] for r in range(4)], [P[r][0] * V(.94, 1, .94) for r in range(4)]], lambda u, v: cell('leather', u, v), V(3 * s, 3, 0), dark=.1)     # their inside and the edge in front
    for z, b in ((1, 'ClothFront'), (-1, 'ClothBack')):
        bind(rig.cloth(b)); U = pick((-1, -.5, 0, .5, 1), (-1, 0, 1), (-1, 0, 1)); Z = lambda y: 1.82 + .27 * (5.0 - y); pt = lambda u, y: V(.96 * u, y or 2.69 + .74 * abs(u), z * (Z(y or 2.69 + .74 * abs(u)) - .12 * abs(u))); R = [[pt(u, y) for u in U] for y in pick((5.0, 4.2, 0), (5.0, 0), (5.0, 0))]
        laid(R, None, lambda m: m - V(0, 0, 2 * z), False, uv=lambda q: seen('tab', V(q[0] * z, q[1], 0)))
        if H.L == 0: E = [r[0] for r in R] + R[-1][1:-1] + [r[-1] for r in R[::-1]]; grid([E, [p - V(0, 0, .14 * z) for p in E]], lambda u, v: cell('leather', tri(u * 3), v), V(0, 3.9, z * 2.1), smooth=False, dark=.2); laid([[p - V(0, 0, .14 * z) for p in r] for r in R], None, lambda m: m + V(0, 0, 2 * z), uv=lambda q: cell('coat', .5 + .4 * q[0], .5), dark=.4)


# ---------------------------------------------------------------- belt with its buckle, the slanting belt, pouches
def belt():
    H.part('Belt'); bind(rig.torso); mid = lambda m: V(0, m[1], 0)
    if H.L == 2: return
    f = lambda a, y: trunk(a, y, .12); A = all_round(pick(16, 8)); round_(f, (5.78, 5.12), 'torsoF', 'torsoB', A, mid)
    if H.L == 0:
        for y in (5.78, 5.12): grid([[f(a, y) for a in A], [f(a, y) * V(.93, 1, .92) for a in A]], lambda u, v: cell('leather', tri(u * 6), v), V(0, 5.45, 0), dark=.2)
        for c, w, h, z in ((V(-.12, 5.35, 0), .36, .3, 1.88), (V(-.13, 6.55, 0), .24, .18, 1.86), (V(-.13, 6.0, 0), .24, .18, 1.82)):     # buckles stand out
            k = [c + V(a * w, b * h, z) for a, b in ((-1, 1), (1, 1), (1, -1), (-1, -1))]; put([(k[0], k[1], k[2]), (k[0], k[2], k[3])], [[seen('torsoF', k[i]) for i in t] for t in ((0, 1, 2), (0, 2, 3))], V(0, c[1], 0), False); grid([k + k[:1], [p - V(0, 0, .2) for p in k + k[:1]]], lambda u, v: cell('steel', u, v), c + V(0, 0, z - .1), smooth=False)
    bind(rig.skirt); g = lambda a, d: wide(a, 4.98 + .24 * math.sin(math.radians(a)) + d, .17); R = [[g(a, .15) for a in A], [g(a, -.16) for a in A]]; grid(R, lambda u, v: cell('sling', tri(u * 6), v), mid)
    if H.L == 0: grid([R[1], [p * V(.94, 1, .93) for p in R[1]]], lambda u, v: cell('leather', tri(u * 6), v), V(0, 6, 0), dark=.3)
    for a in (62, -84): ranger.pouch(wide(a, 4.8, .42), V(.92, 1.25, .62))


# ---------------------------------------------------------------- head, hair
def head(): H.head()
def hair():
    """Short and close to the head, so that a mask fits over it."""
    H.part('Hair'); bind(rig.only('Head')); mid = V(0, 11, 0); F = lambda a, y, r: el(a, r, r * .95, y)
    C = lambda a, r: el(a, 2.12 * math.cos(math.radians(r)) + .001, 2.04 * math.cos(math.radians(r)) + .001, 11.9 + 2.0 * math.sin(math.radians(r))); grid([[C(a, r) for a in np.linspace(0, 360, pick(12, 7, 5) + 1)] for r in pick((90, 50, 0), (90, 0), (90, 0))], lambda u, v: cell('hair', tri(u * 6), .1 + .6 * v), mid)
    grid([[F(a, y, 2.12) for a in np.linspace(78, 282, pick(8, 4, 3))] for y in (11.9, pick(10.2, 9.5, 9.5))], lambda u, v: cell('hair', tri(u * 4), .2 + .5 * v), lambda m: V(0, m[1], 0))
    if H.L == 2: return
    if H.L == 0:
        for i in range(7): a = 84 + 192 * (i + .5) / 7; H.lockk(F(a, 10.4, 2.24), F(a + (5 if i % 2 else -5), 9.4 + .2 * (i % 2), 2.24), 1.2, V(0, 10.4, 0))
    for a, y, b, t, w in ([(-48, 12.5, -44, 11.5, 1.2), (-24, 12.6, -30, 11.7, 1.0), (-4, 12.6, 4, 11.45, 1.1), (20, 12.6, 24, 11.7, 1.0), (44, 12.5, 46, 11.45, 1.2)] if H.L == 0 else [(-36, 12.5, -36, 11.4, 2.0), (18, 12.6, 22, 11.4, 2.2)]): H.lockk(F(a, y, 1.94), F(b, t, 2.04), w, mid, V(0, 0, .04))
    for s in (1, -1): H.lockk(F(74 * s, 12.1, 2.05), F(70 * s, 10.3, 2.16), 1.1, mid, V(.05 * s, 0, 0), 0, True)


if __name__ == '__main__':
    if len(sys.argv) > 1: painted(sys.argv[1])
    H.OUT = OUT; H.save(flat.build((body, shoulders, skirt, belt, head, hair)))
