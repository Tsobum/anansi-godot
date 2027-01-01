# The forest ranger: leather armour with crossed straps, shoulder and knee plates, cowl, torn cape, dagger at the belt, on the skeleton of rig.py. His hood is headgear (headgear.py). Parts: Body, Shoulders, Cowl, Cape, Belt, Dagger, Head, Hair; levels near, raid, far.
#   python3 tools/characters/forest_ranger.py PICTURE     PICTURE: front and back drawn on template/hero_template.png; writes assets/characters/forest_ranger.png and forest_ranger.glb
#   python3 tools/characters/forest_ranger.py             only the model
import os, sys, math
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rig, paint, flat, plate_hero as H
from rig import V
from plate_hero import put, grid, ring, tube, box, bind, axes, pick, cell
from flat import seen, round_, laid, el, at, tri, all_round
OUT = os.path.dirname(os.path.abspath(__file__)) + '/../../assets/characters/forest_ranger'
FLAT = {
    'torsoF': ('f', (405, 770, 885, 1200), (320, 286)), 'torsoB': ('b', (363, 770, 843, 1200), (320, 286)), 'tunF': ('f', (370, 1110, 920, 1296), (320, 108)), 'tunB': ('b', (328, 1110, 878, 1296), (320, 108)),
    'cowlF': ('f', (335, 690, 955, 880), (384, 118)), 'cowlB': ('b', (293, 690, 913, 880), (384, 118)), 'padF': ('f', (265, 742, 465, 892), (160, 120)), 'padB': ('b', (225, 742, 412, 892), (150, 120)),
}
CUT = {
    'cape': ('b', ((400, 870), (512, 870), (520, 1250), (385, 1190)), (112, 304)), 'lame': ('f', ((290, 858), (360, 902), (344, 926), (268, 890)), (96, 40)), 'sleeve': ('f', ((286, 928), (372, 962), (345, 1022), (262, 985)), (112, 80)),
    'vambrace': ('f', ((224, 954), (292, 1016), (253, 1124), (180, 1118)), (96, 144)), 'cuff': ('f', ((180, 1130), (238, 1134), (206, 1192), (164, 1186)), (72, 72)), 'wrap': ('f', ((304, 1034), (356, 1060), (302, 1136), (262, 1110)), (72, 96)), 'glove': ('f', ((172, 1202), (236, 1196), (236, 1232), (170, 1234)), (64, 40)),
    'pants': ('b', ((380, 1292), (565, 1292), (558, 1388), (368, 1384)), (160, 88)), 'bootcuff': ('b', ((368, 1398), (546, 1403), (540, 1456), (364, 1450)), (144, 44)), 'boot': ('b', ((392, 1474), (510, 1474), (506, 1545), (392, 1545)), (128, 80)), 'knee': ('f', ((418, 1306), (548, 1306), (548, 1434), (418, 1434)), (120, 120)), 'foot': ('f', ((412, 1524), (520, 1520), (505, 1588), (396, 1590)), (144, 72)),
    'gem': ('f', ((764, 818), (834, 818), (834, 894), (764, 894)), (64, 72)), 'pouch': ('b', ((712, 1088), (808, 1078), (808, 1186), (712, 1186)), (88, 96)), 'leather': ('b', ((540, 1060), (690, 1058), (690, 1088), (540, 1090)), (96, 32)),
    'hair': ('f', ((598, 446), (682, 446), (682, 522), (610, 512)), (128, 80)), 'sheath': ('f', ((914, 1124), (998, 1332), (952, 1360), (866, 1168)), (160, 40)), 'grip': ('f', ((848, 1000), (878, 1078), (856, 1090), (824, 1012)), (72, 32)),
}
MADE = {'face': (400, 347), 'skin': (96, 64), 'steel': (32, 16)}
flat.setup(FLAT, CUT, MADE, {}, (), {})


# ---------------------------------------------------------------- paint
def painted(path):
    from PIL import Image, ImageFilter
    pic = flat.pictures(path); im = Image.fromarray; rs = np.random.RandomState(4); cut = flat.straight(pic, CUT)
    for k, (p, b, wh) in FLAT.items():
        a = pic[p][1].copy(); m = flat.MID[p]; both = lambda x0, x1, y0, y1: a.__setitem__((slice(y0, y1), slice(x0, x1)), a[y0:y1, 2 * m - x1:2 * m - x0][:, ::-1].copy())     # as on the other side
        if k == 'torsoF': both(802, 885, 940, 1200); both(735, 885, 780, 905)     # the brooch is a part of its own
        if k == 'cowlF': both(735, 955, 800, 880)
        if k == 'torsoB': both(363, 540, 840, 1200)
        if k == 'tunF': both(645, 920, 1110, 1296); a[1110:1215, 370:470] = a[1215:1240, 420:470].mean((0, 1)) * .95; both(645, 920, 1110, 1296)     # pouch and dagger are parts of their own
        if k == 'tunB': a[1080:1205, 690:880] = a[1205:1225, 690:740].mean((0, 1)); both(328, 603, 1110, 1296)
        cut[k] = im(a).crop(b).resize(wh, Image.LANCZOS)
    u = np.abs(np.linspace(-1, 1, 96))[None, :, None]; q = np.array(im((rs.rand(64, 96) * 255).astype('uint8')).filter(ImageFilter.GaussianBlur(6))).astype(float); cut['skin'] = im(np.clip(np.array([252, 224, 199]) * (1 - u ** 2) + np.array([236, 188, 160]) * u ** 2 + (q - q.mean())[:, :, None] * .5, 0, 255).astype('uint8'))
    v = np.linspace(-1, 1, 16)[:, None, None]; cut['steel'] = im(np.clip(np.array([190, 190, 188]) - 60 * np.abs(v + .15) + 14 * rs.rand(1, 4, 1).repeat(8, 1), 0, 255).astype('uint8'))
    cut['hair'] = cut['hair'].point(lambda v: int(v * .66)); cut['face'] = paint.face(*MADE['face'], rs, **{**paint.MAN, 'hair': (52, 40, 35)}); flat.sheet(cut, OUT + '.png')


# ---------------------------------------------------------------- body: jerkin, tunic, arms, legs
TOP = [(9.1, 1.4, 1.2), (8.3, 2.3, 1.62), (7.4, 2.4, 1.84), (6.3, 2.16, 1.66), (5.2, 2.02, 1.52)]
def trunk(a, y, off=0.0): ys = [r[0] for r in TOP][::-1]; return el(a, float(np.interp(y, ys, [r[1] for r in TOP][::-1])) + off, float(np.interp(y, ys, [r[2] for r in TOP][::-1])) + off, y, 2.3)
def tunic(a, y, off=0.0): t = 5.3 - y; return el(a, 2.04 + .3 * t + off, 1.56 + .3 * t + off, y, 2.2)


def body():
    H.part('Body'); bind(rig.torso); n = pick(16, 8, 4); mid = lambda m: V(0, m[1], 0)
    round_(lambda a, y: trunk(a, y), pick((9.1, 8.3, 7.4, 6.3, 5.2), (9.1, 7.9, 6.3, 5.2), (8.7, 5.2)), 'torsoF', 'torsoB', all_round(n), mid)
    # the point of the jerkin below the belt, over the trousers
    A = np.linspace(-34, 34, pick(5, 3, 3)); laid([[tunic(a, 5.3, .02) for a in A], [tunic(a, 4.17 + .5 * abs(a) / 34, .04) for a in A]], 'torsoF', mid, False)
    # the tunic, open in front, with a turned edge
    bind(rig.skirt); B = list(np.linspace(26, 334, pick(17, 8, 6))); y1 = lambda a: 3.32 - .06 * math.cos(math.radians(a * 2)); r = lambda a, t: tunic(a, 5.3 + (y1(a) - 5.3) * t, .1 + (.05 * t * math.cos(math.radians(a * 9)) if H.L == 0 else 0)); round_(r, pick((0, .5, 1), (0, 1), (0, 1)), 'tunF', 'tunB', B, mid)
    if H.L == 0: G = [a if a <= 180 else a - 360 for a in B]; grid([[r(a, 1) for a in G], [r(a, 1) * V(.92, 1, .9) + V(0, .05, 0) for a in G]], lambda u, v: cell('pants', tri(u * 6), .5), V(0, 9, 0), dark=.35)
    for s in (1, -1): leg(s); arm(s)


def leg(s, knee=True, low=False):
    """low: leggings down to a low shoe, no boot."""
    K = '.L' if s > 0 else '.R'; x = 1.6 * s; bind(rig.leg(K)); n = pick(9, 5, 3); mid = lambda m: V(x, m[1], 0)
    P = lambda y, r, dx=0.0, z=0.0: [V(x + dx * s + math.sin(q) * r, y, z + math.cos(q) * r) for q in np.linspace(0, 2 * math.pi, n + 1)]
    if H.L == 2 and low: grid([P(4.4, 1.05, -.25), P(.75, .9)], lambda u, v: cell('pants', tri(u * 2), v), mid); grid([P(.85, .85), P(.02, .95, 0, .35)], lambda u, v: cell('foot', tri(u * 2), v), mid); return
    if H.L == 2: grid([P(4.4, 1.05, -.25), P(2.2, 1.05)], lambda u, v: cell('pants', tri(u * 2), v), mid); grid([P(2.3, 1.0), P(.02, .95, 0, .35)], lambda u, v: cell('boot', tri(u * 2), v), mid); return
    if low: grid([P(*r) for r in pick([(4.7, 1.0, -.35), (3.5, 1.1, -.08), (2.6, 1.12, .02), (1.5, .98), (.62, .84, 0, .06)], [(4.6, 1.0, -.3), (2.7, 1.12), (.62, .84, 0, .06)])], lambda u, v: cell('pants', tri(u * 2), v), mid)
    else: grid([P(*r) for r in pick([(4.7, 1.0, -.35), (3.5, 1.1, -.08), (2.75, 1.16, .02), (2.2, .92)], [(4.6, 1.0, -.3), (2.9, 1.16), (2.2, .95)])], lambda u, v: cell('pants', tri(u * 2), v), mid)
    if not low: grid([P(*r) for r in pick([(1.62, .8), (.95, .78, 0, .03), (.45, .84, 0, .08)], [(1.6, .82), (.45, .84, 0, .08)])], lambda u, v: cell('boot', tri(u * 2), v), mid)
    if not low: grid([P(*r) for r in pick([(2.3, .95), (2.26, 1.08), (1.46, 1.02)], [(2.3, 1.06), (1.46, 1.02)])], lambda u, v: cell('bootcuff', tri(u * 2), v), mid)
    if H.L == 0 and not low: grid([P(1.46, 1.02), P(1.52, .8)], lambda u, v: cell('boot', tri(u * 2), .1), V(x, 3, 0), dark=.35)
    # knee plate: a hexagon with a ridge
    if knee: bind(lambda q: {'Calf' + K: .55, 'Thigh' + K: .45}); o = [(.5, 0), (.97, .27), (.98, .7), (.5, 1), (.02, .7), (.03, .27)]; c = V(x, 2.36, 1.52); k = [V(x + (u - .5) * 1.4, 3.02 - 1.36 * v, 1.26 - .42 * abs(u - .5) * 2) for u, v in o]; put([(k[i], k[(i + 1) % 6], c) for i in range(6)], [(cell('knee', *o[i]), cell('knee', *o[(i + 1) % 6]), cell('knee', .45, .42)) for i in range(6)], V(x, 2.36, .2), False)
    # boot
    bind(rig.only('Foot' + K)); B = [(-.95, .5, .6), (-.6, .82, .9), (.35, .9, .92), (1.05, .94, .7), (1.5, .74, .44), (1.68, .4, .25)] if H.L == 0 else [(-.9, .7, .8), (.4, .9, .88), (1.6, .66, .38)]; j_ = pick(6, 3); rows = [[V(x + w * math.cos(math.pi * j / j_), .02 + h * math.sin(math.pi * j / j_) ** .75, z) for j in range(j_ + 1)] for z, w, h in B]; low = lambda q: V(x, .1, min(max(q[2], -.6), 1.0))
    heel = 'heel' if 'heel' in H.CELL else 'boot'
    front = lambda q: cell('foot', .5 + .47 * (q[0] - x) / .94 * -s, .62 * max(q[2] - .1, 0) / 1.3 if q[2] < 1.4 else .62 + .34 * (1 - min((q[1] - .02) / .45, 1)))
    c = 2 if H.L == 0 else 1; laid(rows[c:], None, low, uv=front); laid(rows[:c + 1], None, low, uv=lambda q: cell(heel, .5 + .47 * (q[0] - x) / .9, 1 - .8 * q[1]))
    for e, w in ((rows[-1], 0), (rows[0], 1)): put([(e[j], e[j + 1], e[0]) for j in range(1, j_)], [tuple(front(q) if not w else cell(heel, .5 + .45 * (q[0] - x), 1 - .8 * q[1]) for q in (e[j], e[j + 1], e[0])) for j in range(1, j_)], V(x, .1, w), False)


def arm(s, plate=True, puff=0.0):
    """plate: over the back of the hand. puff: how much wider the sleeve is at the elbow."""
    K = '.L' if s > 0 else '.R'; M = lambda x, y, z: V(x * s, y, z); sh, e, wr = rig.AT['Arm' + K], rig.AT['Fore' + K], rig.AT['Hand' + K]; ua = (e - sh) / np.linalg.norm(e - sh); fa = (wr - e) / np.linalg.norm(wr - e); n = pick(8, 5, 3); side = M(1, 0, 0); bind(rig.arm(K))
    if H.L == 2: tube([sh + M(-.5, -.2, 0), e, wr], [.7, .85, .75], 3, 'sleeve', 1, False); bind(rig.only('Hand' + K)); tube([wr, wr + fa * 1.6], [.75, .45], 3, 'glove', 1, False); return
    r = [(sh + M(-.6, -.1, 0), .7), (sh + ua * .5, .8), (e - ua * .45, .86 + puff), (e + fa * .1, .86 + puff), (e + fa * .5, .7)] if H.L == 0 else [(sh + M(-.5, -.1, 0), .7), (e - ua * .1, .86 + puff), (e + fa * .5, .72)]
    tube([p for p, _ in r], [q for _, q in r], n, 'sleeve', 1, False, 2); tube([e + fa * .3, wr + fa * .05], [.76, .64], n, 'wrap', 1, False)
    # bracer and the plate over the back of the hand: on the outside of the arm
    x = side - fa * (side @ fa); x /= np.linalg.norm(x); z = V(0, 0, 1) - fa * fa[2]; z -= x * (z @ x); z /= np.linalg.norm(z); m = pick(6, 4)
    def shell(rows, name, c): grid([[c + fa * (t - k * abs(q - 90) / 90) + (x * math.sin(math.radians(q)) + z * math.cos(math.radians(q))) * w for q in np.linspace(-8, 188, m + 1)] for t, w, k in rows], lambda u, v: cell(name, .97 - .94 * tri(u * 2), v), lambda p: c + fa * ((p - c) @ fa), smooth=False)
    shell(pick([(-.32, 1.0, -.35), (.5, .92, 0), (1.45, .86, 0)], [(-.32, 1.0, -.35), (1.45, .88, 0)]), 'vambrace', e)
    bind(rig.only('Hand' + K))
    if plate: shell([(-.18, .84, 0), (.62, .9, .1)], 'cuff', wr)
    h = wr + fa * .62 + M(0, 0, .1)     # mitten hands in gloves without fingers
    if H.L == 0:
        tube([wr - fa * .1, wr + fa * .15, h, h + fa * .42], [.56, .6, .74, .74], 7, 'glove', .85, False, 1, 0, side); tube([h + fa * .4, h + fa * .75, h + fa * 1.05, h + fa * 1.2], [.68, .64, .48, .16], 7, 'skin', .85, True, 1, 0, side)
        tube([h + M(-.18, .2, .4), h + fa * .3 + M(-.3, 0, .72)], [.22, .3], 5, 'glove', 1, True); tube([h + fa * .28 + M(-.3, 0, .71), h + fa * .75 + M(-.38, 0, .68), h + fa * .95 + M(-.4, 0, .6)], [.26, .24, .06], 5, 'skin', 1, True, 1, .05)
    else: tube([wr, h + fa * .45], [.55, .78], 5, 'glove', .85, False, 1, 0, side); tube([h + fa * .4, h + fa * 1.15], [.72, .38], 5, 'skin', .85, True, 1, 0, side)


# ---------------------------------------------------------------- shoulder plates, cowl, cape
RIM = ((-2.42, -1.24), (7.6, 7.42, 8.02), (-2.75, 8.6))
def shoulders(rim_=RIM, lames=1, plate=True):
    """rim_: where the drawn plate lies: its rim across (start, width), its height in front, at .3 and outside, its top. lames: how many strips hang below it. plate: False leaves it out, where a cloak covers it."""
    H.part('Shoulders')
    for s in (1, -1):
        M = lambda x, y, z: V(x * s, y, z); K = '.L' if s > 0 else '.R'; bind(rig.shoulder(K)); up = M(.5, 1, 0); up /= np.linalg.norm(up); x = M(1, -.5, 0); x /= np.linalg.norm(x); b = np.stack([x, up, V(0, 0, 1)], 1); c = M(2.86, 7.75, 0); n = pick(12, 6, 4)
        def uv(q):     # the picture goes round the dome: rim to rim, foot to top
            d = b.T @ (q - c); f = abs(math.atan2(d[0], abs(d[2]) + 1e-9)) / (math.pi / 2); h = min(max((d[1] + .15) / 1.4, 0), 1) ** .85; rim = V(rim_[0][0] + rim_[0][1] * f, float(np.interp(f, (0, .3, 1), rim_[1])), 0); p = rim + (V(*rim_[2], 0) - rim) * h; return seen('padF', p) if q[2] > -.01 else seen('padB', V(-p[0], p[1], 0))
        E = pick((-7, 20, 50, 90), (-7, 42, 90), (0, 90)); rows = [[c + up * 1.25 * math.sin(math.radians(e)) - up * (.2 * max(0, math.cos(q * 2)) if e < 0 else 0) + b @ V(math.sin(q) * 1.5 * math.cos(math.radians(e)), 0, math.cos(q) * 1.62 * math.cos(math.radians(e))) * (1.05 if e < 0 else 1) for q in np.linspace(0, 2 * math.pi, n + 1)] for e in E]
        if plate: laid(rows, None, c - up * .4, H.L > 0, uv=uv)
        if H.L == 2: continue
        bind(rig.shoulder(K, .75))
        for i in range(lames): q = c - up * (.22 + .5 * i) + x * (.1 + .12 * i); grid([ring(q, 1.4, 1.5, 0, 180, pick(6, 3), 2.2, b), ring(q - up * .6 + x * .16, 1.42, 1.5, 0, 180, pick(6, 3), 2.2, b)], lambda u, v: cell('lame', .97 - .94 * tri(u * 2), v), q - x)


def cowl(a, r):
    b = math.cos(math.radians(a)) < 0
    if r == 0: return el(a, 1.75, 1.6, at(a, 8.75, 8.95, 9.2, 9.35, 9.3, 9.2, 9.15))
    if r == 1: return el(a, 2.35, 2.12, at(a, 8.72, 9.0, 9.28, 9.42, 9.35, 9.2, 9.15))
    if r == 2: return el(a, 2.95, 2.4, at(a, 8.35, 8.6, 8.88, 9.05, 8.85, 8.55, 8.4))
    return el(a, 3.02, 2.3 if not b else 2.42, at(a, 7.48, 7.75, 8.25, 8.52, 8.3, 7.85, 7.6))
def scarf():
    H.part('Cowl'); bind(lambda q: (lambda t, k: {'Chest': 1 - .5 * t, 'Shoulder' + k: .5 * t})(rig.ramp(abs(q[0]), 1.6, 3.0), '.L' if q[0] > 0 else '.R')); round_(cowl, pick((0, 1, 2, 3), (1, 2, 3), (1, 3)), 'cowlF', 'cowlB', all_round(pick(18, 8, 5)), lambda m: V(m[0] * .6, m[1] - .8, m[2] * .5))
    if H.L == 0: grid([[cowl(a, 3) for a in all_round(18)], [cowl(a, 3) * V(.82, 1, .84) + V(0, .12, 0) for a in all_round(18)]], lambda u, v: cell('cape', tri(u * 6), .1), V(0, 12, 0), dark=.3)


def cape(inside='cape', dark=.28, big=1.0, low=1.5, torn=True):
    """big: how much wider at the hem; low: where the hem is; torn: else an even hem in soft waves."""
    H.part('Cape'); hang = rig.cloth('ClothBack'); bind(lambda q: {'Chest': 1.0} if q[1] > 7.4 else rig.torso(q) if q[1] > 5.3 else hang(q)); n = pick(12, 6, 3)
    X = lambda y: float(np.interp(y, (1.6, 5.2, 8.2), (3.3 * big, 2.62 + 1.2 * (big - 1), 2.2))); Z = lambda y: -float(np.interp(y, (1.6, 5.2, 7.0, 8.2), (3.3, 2.55, 2.3, 2.0))); U = np.linspace(-1, 1, n + 1); teeth = [0, .95, .3, 1.1, .5, .85, .25, 1.0, .45, .9, .2, 1.05, .05]
    rows = [[V(X(y) * u, y + ((teeth[round(j * 12 / n)] if torn else .12 * math.cos(u * 9) + .1 * abs(u)) if y < 2 and H.L < 2 else 0), Z(y) + .5 * u * u + (.13 * math.cos(u * 14) * (8.4 - y) / 6.8 if H.L == 0 else 0)) for j, u in enumerate(U)] for y in pick((8.3, 6.8, 5.2, 3.4, low), (8.3, 5.2, low), (8.3, low + .4))]; T, W, I = [], [], []
    for i, (A, B) in enumerate(zip(rows, rows[1:])):
        for j in range(n): c = [(i, j), (i, j + 1), (i + 1, j + 1), (i + 1, j)]; q = [rows[a][b] for a, b in c]; w = [cell('cape', .04 + .92 * tri(b / n * (4 if H.L < 2 else 3)), (8.3 - rows[a][b][1]) / (8.3 - low)) for a, b in c]; T += [(q[0], q[1], q[2]), (q[0], q[2], q[3])]; W += [(w[0], w[1], w[2]), (w[0], w[2], w[3])]; w = [cell(inside, .04 + .92 * tri(b / n * 4), (8.3 - rows[a][b][1]) / 6.8) for a, b in c]; I += [(w[0], w[1], w[2]), (w[0], w[2], w[3])]
    put(T, W, lambda m: m + V(0, 0, 2), H.L < 2)
    if H.L == 0: put([tuple(p + V(0, 0, .2) for p in t) for t in T], W if inside == 'cape' else I, lambda m: m - V(0, 0, 2), True, dark)     # its inside, seen from the front


# ---------------------------------------------------------------- belt, brooch, pouches, dagger
def raised(k, tip, name, away): n = len(k); put([(k[i], k[(i + 1) % n], tip) for i in range(n)], [(seen(name, k[i]), seen(name, k[(i + 1) % n]), seen(name, tip)) for i in range(n)], away, False)
def pouch(p, size, follow=rig.skirt):
    g = follow(p); bind(lambda _: g); d = p - V(0, p[1], 0); d[2] *= 1.6; b = axes(d); box(p, size, b, 'pouch', 'leather')
    q = [p + b @ (V(x, y, -1) * size / 2) for x, y in ((1, 1), (-1, 1), (-1, -1), (1, -1))]; put([(q[0], q[1], q[2]), (q[0], q[2], q[3])], [[cell('leather', *c) for c in k] for k in (((0, 0), (1, 0), (1, 1)), ((0, 0), (1, 1), (0, 1)))], p, False, .1)
    if H.L == 0: grid([[p + b @ V(x * size[0] * .53, y + (size[1] - 1.05) / 2, z) for x in (-1, 1)] for y, z in ((.54, -.26), (.6, .1), (.46, .38), (.02, .4))], lambda u, v: cell('pouch', u, v * .5), p, smooth=False)


def belt():
    H.part('Belt'); bind(rig.torso)
    if H.L == 2: return
    mid = lambda m: V(0, m[1], 0); f = lambda a, y: trunk(a, y, .1); round_(f, (5.86, 5.2), 'torsoF', 'torsoB', all_round(pick(16, 8)), mid)
    if H.L == 0:
        grid([[f(a, 5.86) for a in all_round(16)], [trunk(a, 5.86) for a in all_round(16)]], lambda u, v: cell('leather', tri(u * 6), v), V(0, 5, 0), dark=.2)
        # buckles stand out: the belt's and that of the straps
        for c, w, h, r, z in ((V(-.03, 5.43, 0), .56, .42, 0, 1.84), (V(-.3, 7.03, 0), .4, .37, -33, 1.98)):
            q = math.radians(r); k = [V(c[0] + (a * w) * math.cos(q) - (b * h) * math.sin(q), c[1] + (a * w) * math.sin(q) + (b * h) * math.cos(q), z) for a, b in ((-1, 1), (1, 1), (1, -1), (-1, -1))]; put([(k[0], k[1], k[2]), (k[0], k[2], k[3])], [[seen('torsoF', k[i]) for i in t] for t in ((0, 1, 2), (0, 2, 3))], V(0, c[1], 0), False); grid([k + k[:1], [p - V(0, 0, .2) for p in k + k[:1]]], lambda u, v: cell('steel', u, v), V(c[0], c[1], z - .1), smooth=False)
    # the brooch: a blue crystal
    c = V(1.6, 7.72, 2.02); k = [c + V(0, .44, 0), c + V(.38, .02, -.16), c + V(0, -.44, 0), c + V(-.38, .02, .04)]; t = [(.5, .03), (.97, .47), (.48, .97), (.03, .5)]; put([(k[i], k[(i + 1) % 4], c + V(0, 0, .16)) for i in range(4)], [(cell('gem', *t[i]), cell('gem', *t[(i + 1) % 4]), cell('gem', .5, .48)) for i in range(4)], c - V(0, 0, 1), False)
    for a, y, w, o in ((38, 4.62, .95, .42), (-84, 4.85, .85, .4)):
        pouch(tunic(a, y, o), V(w, 1.05, .6))


def dagger():
    H.part('Dagger'); bind(rig.only('Scabbard')); a, b = V(1.86, 6.45, 2.12), V(3.78, 1.6, .1); L_ = np.linalg.norm(b - a); d = (b - a) / L_; P = lambda t: a + d * t; w = pick(6, 4, 3); x = np.cross(d, V(0, 0, 1)); x /= np.linalg.norm(x)
    if H.L == 2: tube([P(1.2), P(L_)], [.34, .1], 3, 'sheath', .6, False); return
    tube([P(1.42), P(4.5)] if H.L else [P(1.42), P(2.6), P(4.5)], [.36, .3] if H.L else [.38, .36, .31], w, 'sheath', .55, False); tube([P(4.4), P(4.75), P(L_)], [.35, .32, .03], w, 'steel', .55, False)
    tube([P(.22), P(1.3)], [.15, .18], w, 'grip', 1, False)
    if H.L == 0: tube([P(-.1), P(.05), P(.26)], [.12, .24, .14], 5, 'steel', 1, True); tube([P(1.6), P(2.05)], [.42, .41], 6, 'leather', .62, False)
    g = P(1.34); tube([g - x * .5, g, g + x * .5], [.09, .15, .09], 4, 'steel', .8, True)


# ---------------------------------------------------------------- head, hair
def head(): H.head()
def hair():
    H.part('Hair'); bind(rig.only('Head')); mid = V(0, 11, 0); F = lambda a, y, r: el(a, r, r * .95, y); n = pick(12, 7, 5)
    # the crown and the back, short; under the hood it stays hidden
    C = lambda a, r: el(a, 2.3 * math.cos(math.radians(r)) + .001, 2.2 * math.cos(math.radians(r)) + .001, 12.3 + 1.75 * math.sin(math.radians(r))); grid([[C(a, r) for a in np.linspace(0, 360, n + 1)] for r in pick((90, 50, 0), (90, 0), (90, 0))], lambda u, v: cell('hair', tri(u * 6), .1 + .6 * v), mid)
    grid([[F(a, y, r) for a in np.linspace(78, 282, pick(8, 4, 3))] for y, r in ((12.3, 2.3), (9.5 if H.L else 10.2, 2.3))], lambda u, v: cell('hair', tri(u * 4), .2 + .5 * v), lambda m: V(0, m[1], 0))
    if H.L == 2: return
    if H.L == 0:
        for i in range(8): a = 84 + 192 * (i + .5) / 8; H.lockk(F(a, 10.4, 2.3), F(a + (5 if i % 2 else -5), 9.3 + .2 * (i % 2), 2.3), 1.1, V(0, 10.4, 0))
    # fringe: tips as in the picture
    for a, y, b, t, w in ([(-52, 12.5, -47, 10.95, 1.0), (-30, 12.6, -39, 11.05, .8), (-18, 12.6, -8, 10.8, .95), (3, 12.6, 11, 10.5, 1.15), (24, 12.6, 19, 11.0, .8), (36, 12.6, 43, 10.9, .95), (56, 12.5, 54, 10.8, .9)] if H.L == 0 else [(-44, 12.5, -46, 10.9, 1.7), (2, 12.6, 9, 10.5, 1.9), (44, 12.5, 46, 10.85, 1.7)]): H.lockk(F(a, y, 1.98), F(b, t, 2.26), w, mid, V(0, 0, .1))
    for s in (1, -1):     # long at the ears
        for a, y, b, t, w in ([(66, 12.1, 62, 9.75, .95), (80, 12.0, 74, 9.4, 1.0)] if H.L == 0 else [(70, 12.1, 66, 9.5, 1.3)]): H.lockk(F(a * s, y, 2.1), F(b * s, t, 2.3), w, mid, V(.08 * s, 0, 0), 0, True)


if __name__ == '__main__':
    if len(sys.argv) > 1: painted(sys.argv[1])
    H.OUT = OUT; H.save(flat.build((body, shoulders, scarf, cape, belt, dagger, head, hair)))
