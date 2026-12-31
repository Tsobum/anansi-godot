# The mage: black dress with golden stars and a spider's web, lace, frilled shoulder cape with a hood, puffed sleeves with purple bows, laced boots, green and blue hair tied on her left. Her hat is headgear (headgear.py). Parts: Body, Skirt, Mantle, Brooch, Head, Hair; levels near, raid, far.
#   python3 tools/characters/mage.py PICTURE     PICTURE: front and back drawn on template/hero_template.png; writes assets/characters/mage.png and mage.glb
#   python3 tools/characters/mage.py             only the model
# She wears the forest ranger's legs in her own paint, and the paladin's and the pirate's curls.
import os, sys, math
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rig, paint, flat, plate_hero as H, paladin, pirate, forest_ranger as ranger
from rig import V
from plate_hero import put, grid, ring, tube, bind, pick, cell
from flat import seen, round_, laid, el, tri, all_round
from thief import spread
OUT = os.path.dirname(os.path.abspath(__file__)) + '/../../assets/characters/mage'
FLAT = {
    'torso': ('f', (480, 655, 810, 950), (220, 196)), 'skF': ('f', (300, 930, 990, 1300), (400, 214)), 'skB': ('b', (258, 960, 948, 1300), (400, 197)), 'capF': ('f', (230, 650, 1060, 955), (400, 147)), 'capB': ('b', (188, 650, 1018, 1005), (400, 171)),
    'hairF': ('f', (335, 95, 955, 560), (340, 255)), 'hairB': ('b', (215, 95, 985, 690), (360, 278)),
}
CUT = {
    'sleeve': ('f', ((290, 922), (396, 948), (345, 1080), (226, 1035)), (128, 120)), 'cuff': ('f', ((238, 1064), (320, 1102), (303, 1164), (184, 1116)), (96, 72)), 'bow': ('f', ((1013, 1060), (1111, 1025), (1129, 1075), (1031, 1110)), (80, 48)), 'tie': ('f', ((1060, 1085), (1086, 1085), (1086, 1155), (1060, 1155)), (24, 64)), 'knot': ('f', ((903, 684), (1013, 614), (1037, 652), (927, 722)), (96, 40)),
    'pants': ('f', ((800, 1290), (874, 1290), (868, 1396), (800, 1398)), (80, 100)), 'bootcuff': ('b', ((372, 1404), (535, 1406), (536, 1446), (366, 1442)), (144, 40)), 'lace': ('f', ((490, 1464), (420, 1464), (420, 1530), (490, 1530)), (80, 80)), 'heel': ('b', ((384, 1480), (452, 1480), (452, 1545), (384, 1545)), (80, 80)), 'foot': ('f', ((426, 1540), (556, 1540), (566, 1596), (414, 1596)), (144, 64)),
    'strap': ('f', ((404, 1302), (590, 1318), (588, 1336), (404, 1322)), (144, 24)), 'cloth': ('b', ((480, 1030), (580, 1030), (580, 1150), (480, 1150)), (80, 96)), 'frill': ('b', ((500, 950), (720, 950), (720, 985), (500, 985)), (128, 24)), 'star': ('f', ((586, 738), (700, 738), (700, 846), (586, 846)), (96, 92)), 'strands': ('b', ((790, 480), (900, 480), (880, 640), (790, 640)), (112, 128)), 'tail': ('f', ((950, 670), (1040, 670), (1080, 800), (960, 780)), (96, 112)),
}
MADE = {'face': (400, 347), 'skin': (96, 64), 'boot': (160, 80)}
flat.setup(FLAT, CUT, MADE, {'hairB': (V(0, 10.5, 0), V(.95, 1.08, 1)), 'hairF': (V(0, 12.0, 0), V(.95, 1.15, 1))}, ('lace',), {'hair': 'strands'})
# the end of the hair over brow and ears: angle (0 in front, 90 her left), height
ENDS = [(-180, 11.0), (-150, 11.0), (-122, 11.0), (-100, 11.0), (-75, 10.95), (-60, 10.9), (-51, 11.25), (-44, 11.85), (-30, 12.15), (-20, 12.5), (-17, 12.95), (-14, 12.05), (-9, 12.25), (-3, 12.42), (2, 12.1), (11, 12.5), (17, 13.25), (22, 12.85), (32, 12.35), (41, 12.0), (48, 11.5), (58, 11.15), (75, 11.1), (100, 11.0), (122, 11.0), (150, 11.0), (180, 11.0)]
def ends(a): return np.interp(a, [k for k, _ in ENDS], [v for _, v in ENDS])


# ---------------------------------------------------------------- paint
def painted(path):
    from PIL import Image, ImageFilter
    pic = flat.pictures(path); im = Image.fromarray; rs = np.random.RandomState(4); cut = flat.straight(pic, CUT); blur = lambda q, r: np.array(im(np.clip(q, 0, 255).astype('uint8')).filter(ImageFilter.GaussianBlur(r))).astype(float); y, x = np.mgrid[0:1664, 0:1248]
    for k, (p, b, wh) in FLAT.items():
        a = pic[p][1].copy(); m = flat.MID[p]; mask = lambda f, n=7: im(np.where(f, 255, 0).astype('uint8')).filter(ImageFilter.MinFilter(n)); q = a.astype(int); green = (q[:, :, 1] > q[:, :, 0] + 9) & (q.sum(2) > 200)
        if k in ('capF', 'capB'):     # her right side as her left one, without the hair that lies on it
            a = spread(a, mask((~green | (y > 860)) & (q.min(2) < 225), 9), b)
            if p == 'f': w = m - b[0]; a[b[1]:b[3], b[0]:m] = a[b[1]:b[3], m:m + w][:, ::-1]
            else: w = b[2] - m; a[b[1]:b[3], m - w:m] = a[b[1]:b[3], m:b[2]][:, ::-1]
        if k in ('capF', 'torso'): w = blur(np.where((np.abs(x - 643) < 60) & (y > 742) & (y < 848), 255, 0), 5)[:, :, None] / 255; a = (a * (1 - w) + np.array((64, 58, 60)) * w).astype('uint8')     # the star is a part of its own
        if k == 'torso': a = spread(a, mask(~green, 9), b)
        if k in ('hairF', 'hairB'):     # only the hair, spread over brow, ear and neck, with equal light on both sides, so that front and back meet
            Y = (flat.FEET - y) / flat.DOT
            if p == 'f': f = (Y > ends(np.degrees(np.arcsin(np.clip((x - m) / flat.DOT / 3.0, -1, 1)))) + .1) & ~((x > 896) & (y > 436)) & (np.abs(x - m) < 300) & ~((q[:, :, 0] - q[:, :, 2] > 25) & (q[:, :, 0] > q[:, :, 1] + 6) & (Y < 13.6) & (x < 830))
            else: f = (y < 648) & ((y < 596) | (np.abs(x - 595) > (y - 590) * 1.7)) & ~((x < 340) & (y > 605))
            a = spread(a, mask(f & (q.min(2) < 238)), b); q = a[b[1]:b[3], b[0]:b[2]].astype(float); c = blur(q, 38); w = np.clip((np.abs(np.linspace(-1, 1, q.shape[1])) - .55) / .35, 0, 1)[None, :, None]; a[b[1]:b[3], b[0]:b[2]] = np.clip(q + (np.array((150, 186, 160)) - c) * w * .8, 0, 255)
        cut[k] = im(a).crop(b).resize(wh, Image.LANCZOS)
    for k in ('lace', 'heel', 'foot', 'bow', 'tie', 'knot', 'strap', 'tail'): c = np.array(cut[k]); w = c.min(2) > 218; w = np.array(im(np.where(w, 255, 0).astype('uint8')).filter(ImageFilter.MaxFilter(3))) > 128; c[w] = np.median(c[~w], 0); cut[k] = im(c)     # without the paper beside them
    cut['boot'] = Image.new('RGB', MADE['boot']); cut['boot'].paste(cut['lace'], (0, 0)); cut['boot'].paste(cut['heel'], (80, 0))     # from the lacing to the heel
    u = np.abs(np.linspace(-1, 1, 96))[None, :, None]; q = blur(rs.rand(64, 96) * 255, 6); cut['skin'] = im(np.clip(np.array([252, 226, 204]) * (1 - u ** 2) + np.array([238, 192, 168]) * u ** 2 + (q - q.mean())[:, :, None] * .5, 0, 255).astype('uint8'))
    a = np.array(paint.face(*MADE['face'], rs, **{**paint.WOMAN, 'hair': (62, 92, 82)})); n = 95; a[:n] = a[n:n + 12].mean(0)[None] * np.linspace(.96, 1, n)[:, None, None]; cut['face'] = im(a); flat.sheet(cut, OUT + '.png')


# ---------------------------------------------------------------- body: bodice, sleeves, hands, bare legs in boots
BOD = ((9.3, 1.0, 1.0), (8.9, 1.12, 1.1), (8.3, 1.85, 1.4), (7.4, 1.86, 1.5), (6.7, 1.6, 1.36))
def trunk(a, y, off=0.0): B = BOD[::-1]; ys = [r[0] for r in B]; return el(a, float(np.interp(y, ys, [r[1] for r in B])) + off, float(np.interp(y, ys, [r[2] for r in B])) + off, y, 2.2)
def body():
    H.part('Body'); bind(rig.torso); n = pick(14, 8, 4); mid = lambda m: V(0, m[1], 0); R = pick([r[0] for r in BOD], (9.3, 8.3, 6.7), (8.9, 6.7)); round_(trunk, R, 'torso', None, all_round(n), mid); grid([[trunk(a, y) for a in np.linspace(90, 270, n // 2 + 1)] for y in R], lambda u, v: cell('cloth', tri(u * 2), v), mid)
    for s in (1, -1): ranger.leg(s, False); arm(s)
    if H.L == 0: bind(rig.leg('.R')); grid([ring((-1.62, y, .02), 1.25, 1.25, 0, 360, 10) for y in (3.12, 2.84)], lambda u, v: cell('strap', .5 + .47 * math.sin(2 * math.pi * u) if not .26 < u < .74 else .78 + .19 * math.sin(2 * math.pi * u), v), lambda m: V(-1.62, m[1], 0))


def arm(s):
    K = '.L' if s > 0 else '.R'; M = lambda x, y, z: V(x * s, y, z); sh, e, wr = rig.AT['Arm' + K], rig.AT['Fore' + K], rig.AT['Hand' + K]; ua = (e - sh) / np.linalg.norm(e - sh); fa = (wr - e) / np.linalg.norm(wr - e); n = pick(9, 5, 3); side = M(1, 0, 0); bind(rig.arm(K))
    if H.L == 2: tube([sh + M(-.4, -.4, 0), e, wr], [.45, 1.0, .75], 3, 'sleeve', 1, False); bind(rig.only('Hand' + K)); tube([wr, wr + fa * 1.6], [.75, .45], 3, 'skin', 1, False); return
    r = [(sh + M(-.5, -.4, 0), .4), (sh + ua * .7, .5), (e - ua * .55, .8), (e + fa * .25, 1.06), (e + fa * .85, .96), (e + fa * 1.24, .62)] if H.L == 0 else [(sh + M(-.4, -.4, 0), .45), (e - ua * .1, 1.04), (e + fa * 1.2, .66)]
    tube([p for p, _ in r], [q for _, q in r], n, 'sleeve', 1, False, 1)
    # ribbon, frill and lace
    x = side - fa * (side @ fa); x /= np.linalg.norm(x); z = V(0, 0, 1) - fa * fa[2]; z -= x * (z @ x); z /= np.linalg.norm(z); c = e + fa * 1.2; m = pick(12, 6); bind(lambda q: rig.mix({'Fore' + K: 1.0}, {'Hand' + K: 1.0}, .5)); P = lambda t, w, k=0.0: [c + fa * (t + .05 * k * math.cos(q * 6)) + (x * math.sin(q) + z * math.cos(q)) * w * (1 + k * .06 * math.sin(q * 6)) for q in np.linspace(0, 2 * math.pi, m + 1)]; ax = lambda p: c + fa * ((p - c) @ fa)
    R = pick(((-.02, .66, 0), (.2, .64, 0), (.42, .78, 1), (.72, .95, 1)), ((0, .66, 0), (.7, .92, 0))); grid([P(*q) for q in R], lambda u, v: cell('cuff', tri(u * 4), v), ax)
    if H.L == 0:
        o = x * .8 + z * .6; bow(c + fa * .1 + o * .7, o, -fa + side * .15, 1.12, 'bow', 'tie')
    bind(rig.only('Hand' + K)); h = wr + fa * .62 + M(0, 0, .1)
    if H.L == 0: tube([wr - fa * .2, wr + fa * .1, h, h + fa * .6, h + fa * 1.02, h + fa * 1.2], [.5, .55, .72, .7, .5, .16], 7, 'skin', .85, True, 1, 0, side); tube([h + M(-.18, .2, .4), h + fa * .35 + M(-.3, 0, .72), h + fa * .75 + M(-.38, 0, .68), h + fa * .95 + M(-.4, 0, .6)], [.2, .28, .24, .06], 5, 'skin', 1, True, 1, .05)
    else: tube([wr, h + fa * .2, h + fa * 1.15], [.5, .76, .4], 5, 'skin', .85, True, 1, 0, side)


def bow(c, o, up, w, name, tie=None):
    """A tied bow: c its knot, o away from the body, w its width; seen from both sides."""
    o = o / np.linalg.norm(o); x = np.cross(up, o); x /= np.linalg.norm(x); y = np.cross(o, x); f = lambda u, v, z: c + x * (u - .5) * w + y * (.5 - v) * w * .55 + o * z; T, U = [], []
    for s in (1, -1): g = lambda u: .5 + s * (u - .5); q = [(.5, .36, 0), (.95, .02, .02), (.97, .95, .02), (.5, .64, 0)]; d = (.76, .5, .2); p = [f(g(u), v, z) for u, v, z in q] + [f(g(d[0]), d[1], d[2])]; t = [cell(name, g(u), v) for u, v, _ in q] + [cell(name, g(d[0]), d[1])]; T += [(p[i], p[(i + 1) % 4], p[4]) for i in range(4)] + [(p[0], p[1], p[2]), (p[0], p[2], p[3])]; U += [(t[i], t[(i + 1) % 4], t[4]) for i in range(4)] + [(t[0], t[1], t[2]), (t[0], t[2], t[3])]
    k = len(T) // 2; F = [i for i in range(len(T)) if i % 6 < 4]; put([T[i] for i in F], [U[i] for i in F], c - o * 2, False); put([T[i] for i in range(len(T)) if i % 6 > 3], [U[i] for i in range(len(T)) if i % 6 > 3], c + o * 2, False, .15)
    n = [f(.41, .3, .1), f(.59, .3, .1), f(.59, .7, .1), f(.41, .7, .1)]; m = f(.5, .5, .24); put([(n[i], n[(i + 1) % 4], m) for i in range(4)], [(cell(name, .44, .4), cell(name, .56, .4), cell(name, .5, .6))] * 4, c - o, False)
    if tie:
        for s in (1, -1): a = [f(.5 - .06 * s, .55, .05), f(.5 + .1 * s, .55, .05), f(.5 + .42 * s, 1.75, .1), f(.5 + .2 * s, 1.95, .1)]; t = [cell(tie, *q) for q in ((0, 0), (1, 0), (1, .9), (0, 1))]; [put([tuple(a[i] + o * z * .02 for i in j) for j in ((0, 1, 2), (0, 2, 3))], [tuple(t[i] for i in j) for j in ((0, 1, 2), (0, 2, 3))], c - o * z, False) for z in (2, -2)]


# ---------------------------------------------------------------- skirt with lace
def flare(y): return float(np.interp(y, (3.2, 4.1, 5.1, 6.1, 6.65, 6.95), (3.72, 3.46, 2.98, 2.32, 1.72, 1.66)))
def low(a): return float(np.interp(abs(a), (0, 30, 45, 60, 90, 120, 135, 150, 180), (3.26, 3.32, 3.52, 3.74, 3.92, 3.7, 3.5, 3.34, 3.26)))
def skirt():
    H.part('Skirt'); bind(lambda q: rig.torso(q) if q[1] > 5.4 else rig.skirt(q)); mid = lambda m: V(0, m[1] + .5, 0); A = all_round(pick(28, 10, 6))
    def f(a, t): y = 6.95 + (low(a) - 6.95) * t; k = 1 + (.035 * t * math.cos(math.radians(a * 7)) if H.L == 0 else 0); r = flare(y); return el(a, r * k, r * k * (.84 if t > .3 else .88), y, 2.1)
    round_(f, pick((0, .1, .32, .6, 1), (0, .3, 1), (0, 1)), 'skF', 'skB', A, mid)
    if H.L < 2: grid([[f(a, 1) * V(.985, 1, .98) + V(0, .03, 0) for a in A], [f(a, 1) * V(.8, 1, .8) + V(0, .5, 0) for a in A]], lambda u, v: cell('cloth', tri(u * 8), v), lambda m: m + V(m[0], -2, m[2]) * 3, dark=.35)


# ---------------------------------------------------------------- shoulder cape: hood, cape to the golden line, frill
HA = (0, 9, 17, 23, 32, 45, 60, 90, 110, 135, 155, 180)
ROWS = [(1.35, 1.3, [9.0, 9.02, 9.05, 9.08, 9.12, 9.2, 9.28, 9.3, 9.3, 9.3, 9.3, 9.3]), (2.15, 1.75, [8.55, 8.6, 8.7, 8.75, 8.82, 8.9, 8.98, 9.0, 9.0, 8.95, 8.9, 8.9]), (3.2, 2.2, [8.42, 8.25, 8.15, 8.1, 8.08, 8.14, 8.26, 8.52, 8.3, 8.15, 8.0, 7.9]),
        (3.78, 2.48, [8.3, 8.1, 7.72, 7.54, 7.38, 7.38, 7.54, 7.78, 7.7, 7.36, 7.0, 6.8]), (4.3, 2.92, [8.05, 7.72, 7.3, 7.02, 6.82, 6.86, 7.02, 7.4, 7.28, 6.76, 6.42, 6.24])]
def shawl(a, r): rx, rz, h = ROWS[r]; k = 1 + (.05 * math.cos(math.radians(a * 12)) if r == 4 and H.L == 0 else 0); return el(a, rx * k, rz * k, float(np.interp(abs(a), HA, h)) + (.06 * math.cos(math.radians(a * 12 + 90)) if r == 4 and H.L == 0 else 0), 2.1)
HOOD = [(1.42, 1.38, (8.95, 9.2, 9.42, 9.45, 9.4)), (2.0, 1.95, (8.78, 9.2, 9.5, 9.5, 9.35)), (2.5, 2.45, (8.5, 8.88, 9.1, 8.6, 8.35)), (2.42, 2.3, (8.42, 8.65, 8.85, 8.2, 7.78))]     # its folds: heights at 0, 45, 90, 135, 180
def cowl(a, r): rx, rz, h = HOOD[r]; return el(a, rx, rz, float(np.interp(abs(a), (0, 45, 90, 135, 180), h)), 2.1)
def mantle():
    H.part('Mantle'); bind(lambda q: (lambda t, k: {'Chest': 1 - t, 'Shoulder' + k: .5 * t, 'Arm' + k: .5 * t})(rig.ramp(abs(q[0]), 1.5, 3.8), '.L' if q[0] > 0 else '.R')); A = pick([-180, -165, -150, -135, -120, -105, -90, -75, -60, -45, -32, -20, -10, 0, 10, 20, 32, 45, 60, 75, 90, 105, 120, 135, 150, 165, 180], [-180, -135, -90, -50, -23, 0, 23, 50, 90, 135, 180], [-180, -90, -32, 0, 32, 90, 180]); away = lambda m: V(m[0] * .6, m[1] - 1.2, m[2] * .5)
    round_(shawl, pick((1, 2, 3, 4), (1, 3, 4), (1, 4)), 'capF', 'capB', A, away)
    if H.L < 2: round_(cowl, pick((0, 1, 2, 3), (1, 2)), 'capF', 'capB', all_round(pick(18, 8)), lambda m: V(m[0] * .6, m[1] - .6, m[2] * .6))


def brooch():
    H.part('Brooch'); bind(rig.only('Chest')); c = V(0, 8.36, 2.74); O = [(643, 742), (668, 780), (698, 790), (675, 815), (683, 843), (643, 830), (606, 843), (613, 815), (589, 790), (620, 780)]; O = O if H.L == 0 else O[::2]; n = len(O); f = lambda x, y, z: c + V((x - 643) * .0108, (795 - y) * .0108, z + (y - 795) * .002); w = lambda x, y: cell('star', (x - 586) / 114, (y - 738) / 108, 0); e = [f(*q, 0) for q in O]
    put([(e[i], e[(i + 1) % n], f(643, 798, .24)) for i in range(n)], [(w(*O[i]), w(*O[(i + 1) % n]), w(643, 798)) for i in range(n)], c - V(0, 0, 2), False)
    if H.L == 0: grid([e + e[:1], [p - V(0, 0, .3) for p in e + e[:1]]], lambda u, v: cell('star', .5, .3 + .1 * v), c, smooth=False, dark=.2)


# ---------------------------------------------------------------- head, hair
def head(): H.head(True)
def cap(a, r):
    """The hair on the head: r 0 the crown, 1 its ends."""
    yb = float(ends(a)); top, e = 14.95, 12.0; y = yb + (top - yb) * math.sin(math.radians(90 * (1 - r))); k = math.sqrt(max(0, 1 - ((y - e) / (top + .0001 - e)) ** 2)) if y > e else 1.0; front = math.cos(math.radians(a)) > 0; return el(a, float(np.interp(y, (11, 12), (3.15, 3.02))) * k + .001, float(np.interp(y, (11, 12), (2.3, 2.44) if front else (2.72, 2.6))) * k + .001, y, 2.0)
def long_(a, r):
    """The hair behind, gathered to both sides: r 0 at the ears, 3 its ends."""
    d = 180 - abs(a); s = 1 if a >= 0 else -1; y, rx, rz = ((11.2, 3.13, 2.7), (10.6, 3.4, 2.84), (10.0, 3.42, 2.8), (9.62, 3.12, 2.5))[r]; f = 1 + (.03 * math.cos(math.radians(d * 9)) if H.L == 0 and r in (1, 2) else 0); return el(s * (180 - d), rx * f, rz * f, y + (.62 * max(0, 1 - d / 24) if r == 3 else .2 * max(0, 1 - d / 24) if r == 2 else 0), 2.1)


def hair():
    H.part('Hair'); bind(rig.only('Head')); mid = lambda m: V(0, min(m[1], 12) - .3, 0); A = [a for a, _ in ENDS] if H.L == 0 else pick(0, [-180, -122, -75, -44, -17, -14, 2, 17, 32, 58, 122, 180], [-180, -100, -44, 2, 48, 100, 180])
    round_(cap, pick((0, .25, .5, .75, 1), (0, .5, 1), (0, .55, 1)), 'hairF', 'hairB', A, mid); round_(long_, pick((0, 1, 2, 3), (0, 2, 3), (0, 3)), None, 'hairB', list(np.linspace(98, 262, pick(17, 7, 5))), lambda m: V(0, m[1] + .2, 0)); M = V
    if H.L == 2: return
    G = np.linspace(98, 262, pick(9, 4)); grid([[long_(a if a <= 180 else a - 360, q) * V(.88, 1, .86) for a in G] for q in (0, 3)] if H.L else [[long_(a if a <= 180 else a - 360, 3) for a in G]] + [[long_(a if a <= 180 else a - 360, q) * V(.86, 1, .84) for a in G] for q in (2, 0)], lambda u, v: cell('strands', tri(u * 3), v), lambda m: V(0, m[1], 0) + V(m[0], 0, m[2]) * 3, dark=.3)
    curl, flick = paladin.curl, pirate.flick
    if H.L == 0: E = [a for a in A if abs(a) <= 100]; grid([[cap(a, 1) for a in E], [cap(a, 1) * V(.78, 1, .86) + V(0, .15, 0) for a in E]], lambda u, v: cell('strands', tri(u * 5), .5), V(0, 14, 0), dark=.25)
    # her right: a broad wave that falls on the cape, and one behind it
    bind(paladin.follow); curl(pick([M(-2.3, 11.7, 1.35), M(-2.5, 10.9, 1.35), M(-2.62, 10.2, 1.4), M(-2.35, 9.6, 1.75), M(-1.95, 9.1, 2.3), M(-1.62, 8.6, 2.7), M(-1.66, 8.25, 2.82), M(-2.0, 8.12, 2.8), M(-2.35, 8.32, 2.7)], [M(-2.35, 11.6, 1.3), M(-2.45, 10.0, 1.5), M(-1.7, 8.3, 2.75)]), pick((.8, 1.0, 1.1, 1.05, .9, .7, .5, .32, .03), (1.0, 1.1, .1)))
    curl(pick([M(-2.85, 11.6, .35), M(-3.15, 10.8, .4), M(-3.2, 10.1, .4), M(-3.0, 9.6, .55), M(-3.05, 9.25, .7), M(-3.35, 9.1, .7)], [M(-2.9, 11.5, .35), M(-3.1, 9.4, .5)]), pick((1.1, 1.35, 1.3, .8, .4, .03), (1.3, .5)))
    # her left: a lock before the ear; behind it the hair runs to the bow
    curl(pick([M(2.3, 11.8, 1.35), M(2.42, 11.0, 1.45), M(2.3, 10.3, 1.6), M(1.98, 9.75, 1.95), M(1.55, 9.45, 2.2)], [M(2.3, 11.7, 1.35), M(1.7, 9.5, 2.1)]), pick((.6, .72, .66, .42, .03), (.8, .1)))
    curl(pick([M(2.95, 11.6, -.5), M(3.25, 10.8, -.45), M(3.3, 10.2, -.35), M(3.3, 9.72, -.1)], [M(2.95, 11.4, -.5), M(3.3, 9.7, -.1)]), pick((1.0, 1.4, 1.2, .45), (1.2, .5)))
    curl(pick([M(3.3, 9.74, -.1), M(3.62, 9.42, .05), M(3.95, 8.95, .15), M(4.2, 8.45, .2), M(4.28, 8.05, .2), M(4.2, 7.7, .2)], [M(3.3, 9.74, -.1), M(3.9, 9.0, .15), M(4.25, 7.8, .2)]), pick((.34, .85, 1.15, 1.0, .55, .03), (.35, 1.1, .05)), 'tail')
    if H.L: return
    curl([M(-2.15, 12.1, 1.5), M(-2.35, 11.6, 1.6), M(-2.2, 11.15, 1.8), M(-1.85, 10.95, 2.0), M(-1.45, 10.92, 2.12)], (.8, .95, .8, .45, .03)); curl([M(-2.5, 11.0, 1.35), M(-2.45, 10.5, 1.55), M(-2.1, 10.1, 1.9), M(-1.55, 9.95, 2.2)], (.8, .9, .6, .03))     # locks on her cheek
    flick([M(3.7, 9.4, .1), M(4.15, 9.2, .1), M(4.5, 9.3, .1), M(4.6, 9.6, .1)], (.5, .42, .24, .03)); flick([M(3.9, 8.7, .15), M(4.4, 8.6, .2), M(4.72, 8.35, .2), M(4.78, 8.0, .2)], (.6, .46, .26, .03)); flick([M(3.8, 8.7, .2), M(3.75, 8.3, .25), M(4.0, 8.0, .25)], (.5, .36, .03))
    bow(V(3.36, 9.7, .22), V(.25, .1, 1), V(-.45, 1, 0), 1.35, 'knot')
    # loose strands at the sides
    for s in (1, -1): flick([V(2.95 * s, 12.3, -.2), V(3.3 * s, 11.7, -.3), V(3.6 * s, 11.2, -.3), V(3.5 * s, 10.7, -.3)], (.5, .4, .26, .03)); flick([V(3.2 * s, 11.0, -.6), V(3.65 * s, 10.5, -.6), V(3.72 * s, 10.0, -.6), V(3.4 * s, 9.6, -.6)], (.7, .5, .32, .03))
    paladin.ears((1,))


if __name__ == '__main__':
    if len(sys.argv) > 1: painted(sys.argv[1])
    H.OUT = OUT; H.save(flat.build((body, skirt, mantle, brooch, head, hair)))
