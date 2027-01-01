# The second fighter: plate over black cloth, breastplate with golden crosses, spiked shoulder plates, elbow, knee and shin plates, long torn cream coat skirts at the sides, golden chain, pouches, short fair hair. Parts: Body, Shoulders, Skirt, Belt, Head, Hair; levels near, raid, far.
#   python3 tools/characters/fighter_2.py PICTURE     PICTURE: front and back drawn on template/hero_template.png; writes assets/characters/fighter_2.png and fighter_2.glb
#   python3 tools/characters/fighter_2.py             only the model
# She wears the forest ranger's legs, arms, shoulder plates and pouches, the second assassin's shin plates and the paladin's ears in her own paint.
import os, sys, math
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rig, paint, flat, plate_hero as H, paladin, forest_ranger as ranger, assassin_2
from rig import V
from plate_hero import put, grid, bind, pick, cell, tube
from flat import seen, round_, laid, el, tri, all_round
from thief import spread
OUT = os.path.dirname(os.path.abspath(__file__)) + '/../../assets/characters/fighter_2'
FLAT = {
    'torsoF': ('f', (405, 740, 885, 1130), (320, 260)), 'torsoB': ('b', (363, 740, 843, 1130), (320, 260)), 'padF': ('f', (262, 696, 492, 880), (170, 136)), 'padB': ('b', (220, 696, 450, 880), (170, 136)), 'hairF': ('f', (335, 205, 955, 735), (330, 282)), 'hairB': ('b', (293, 205, 913, 745), (330, 287)),
}
CUT = {
    'lame': ('f', ((294, 853), (376, 875), (366, 898), (286, 882)), (104, 36)), 'sleeve': ('f', ((288, 930), (392, 948), (372, 998), (306, 978)), (104, 72)), 'vambrace': ('f', ((216, 1003), (290, 1022), (250, 1132), (184, 1128)), (96, 144)), 'cuff': ('f', ((190, 1142), (236, 1149), (222, 1192), (169, 1187)), (72, 64)), 'cop': ('b', ((186, 926), (262, 930), (294, 990), (172, 996)), (112, 64)),
    'wrap': ('f', ((307, 1028), (340, 1050), (300, 1142), (262, 1120)), (72, 96)), 'glove': ('f', ((178, 1196), (236, 1196), (236, 1225), (175, 1225)), (64, 40)), 'pants': ('b', ((462, 1192), (590, 1200), (585, 1236), (458, 1240)), (140, 56)), 'bootcuff': ('b', ((412, 1412), (534, 1412), (522, 1478), (416, 1478)), (128, 56)),
    'boot': ('b', ((414, 1480), (516, 1480), (510, 1582), (416, 1582)), (120, 100)), 'shin': ('f', ((440, 1428), (556, 1418), (558, 1526), (436, 1510)), (120, 120)), 'knee': ('f', ((437, 1308), (547, 1308), (540, 1406), (428, 1406)), (116, 104)), 'foot': ('f', ((452, 1545), (522, 1537), (506, 1582), (410, 1586)), (128, 64)),
    'pouch': ('f', ((807, 1054), (868, 1058), (872, 1140), (813, 1137)), (80, 108)), 'leather': ('b', ((510, 1073), (620, 1073), (620, 1096), (510, 1096)), (96, 24)), 'sling': ('b', ((532, 1126), (704, 1078), (709, 1102), (534, 1150)), (150, 28)), 'thigh': ('f', ((532, 1268), (608, 1264), (608, 1286), (532, 1291)), (72, 28)),
    'coat': ('b', ((740, 1116), (798, 1116), (918, 1366), (818, 1432)), (120, 240)), 'mark': ('b', ((338, 1346), (384, 1346), (384, 1420), (338, 1420)), (40, 64)), 'cross': ('f', ((597, 1125), (693, 1125), (693, 1209), (597, 1209)), (76, 68)), 'cloth': ('f', ((562, 736), (726, 736), (722, 766), (566, 766)), (112, 32)), 'strands': ('b', ((560, 420), (680, 420), (680, 540), (560, 540)), (112, 104)),
}
MADE = {'face': (400, 347), 'skin': (96, 64), 'steel': (32, 16), 'gold': (32, 16), 'chain': (64, 12)}
flat.setup(FLAT, CUT, MADE, {'torsoF': (V(0, 7, 0), V(.92, 1, 1)), 'torsoB': (V(0, 7, 0), V(.92, 1, 1)), 'hairF': (V(0, 11.8, 0), V(.92, .96, 1)), 'hairB': (V(0, 11.8, 0), V(.92, .96, 1))}, (), {'hair': 'strands'})

# the end of the hair round the head: angle (0 in front, 90 her left), height
BACK = [(94, 11.0), (99, 9.75), (106, 9.45), (114, 9.6), (124, 9.15), (134, 9.35), (145, 8.95), (156, 9.2), (168, 8.85), (180, 8.75)]
FRONT = [(-80, 11.1), (-62, 10.9), (-50, 10.95), (-39, 10.9), (-29, 11.55), (-17, 12.35), (-13, 11.7), (-9, 11.15), (-4, 11.35), (0, 11.15), (7, 11.15), (10, 11.7), (13, 12.35), (20, 11.95), (30, 11.5), (40, 11.15), (50, 10.9), (62, 10.9), (80, 11.1)]
LOCKS = [(62, 540), (100, 330), (150, 180), (250, 72), (410, 34), (560, 72), (660, 170), (715, 330), (752, 540), (700, 575), (692, 420), (662, 395), (655, 500), (590, 610), (602, 500), (602, 380), (588, 368), (480, 262), (470, 245), (447, 378), (415, 378), (360, 380), (324, 240), (310, 262), (232, 400), (210, 380), (212, 500), (235, 610), (160, 510), (150, 400), (122, 420), (125, 580)]     # her hair in the front picture, without brow and ears
ENDS = [(-a, y) for a, y in BACK[::-1]] + FRONT + BACK
def ends(a, E=ENDS): return float(np.interp(a, [k for k, _ in E], [v for _, v in E]))


# ---------------------------------------------------------------- paint
def painted(path):
    from PIL import Image, ImageDraw, ImageFilter
    pic = flat.pictures(path); im = Image.fromarray; rs = np.random.RandomState(4); cut = flat.straight(pic, CUT); blur = lambda q, r: np.array(im(np.clip(q, 0, 255).astype('uint8')).filter(ImageFilter.GaussianBlur(r))).astype(float); y, x = np.mgrid[0:1664, 0:1248]
    for k, (p, b, wh) in FLAT.items():
        a = pic[p][1].copy(); m = flat.MID[p]; both = lambda x0, x1, y0, y1: a.__setitem__((slice(y0, y1), slice(x0, x1)), a[y0:y1, 2 * m - x1:2 * m - x0][:, ::-1].copy())     # as on the other side
        if k == 'torsoF': a[1030:1130, 405:452] = a[1030:1130, 452:499][:, ::-1]; both(790, 885, 1030, 1130)     # the pouches are parts of their own
        if k == 'torsoB': both(363, 520, 1030, 1130)
        if k in ('hairF', 'hairB'):     # only the hair, spread over brow, ears and neck, with equal light on both sides, so that front and back meet
            q = a.astype(int); f = (pic[p][0].min(2) < 246) & (y < 716) & (q.sum(2) > 330) & (q[:, :, 0] - q[:, :, 2] > 6)
            if p == 'f': h = Image.new('L', (1248, 1664)); ImageDraw.Draw(h).polygon([(300 + u / 1.1765, 200 + v / 1.1786) for u, v in LOCKS], fill=255); f = np.array(h) > 0
            a = spread(a, im(np.where(f, 255, 0).astype('uint8')).filter(ImageFilter.MedianFilter(7)).filter(ImageFilter.MinFilter(7)), b); q = a[b[1]:b[3], b[0]:b[2]].astype(float); c = blur(q, 38); w = np.clip((np.abs(np.linspace(-1, 1, q.shape[1])) - .5) / .35, 0, 1)[None, :, None]; a[b[1]:b[3], b[0]:b[2]] = np.clip((q + (np.array((222, 200, 160)) - c) * w) * .94, 0, 255)
        cut[k] = im(a).crop(b).resize(wh, Image.LANCZOS)
    u = np.abs(np.linspace(-1, 1, 96))[None, :, None]; q = blur(rs.rand(64, 96) * 255, 6); cut['skin'] = im(np.clip(np.array([252, 226, 204]) * (1 - u ** 2) + np.array([238, 192, 168]) * u ** 2 + (q - q.mean())[:, :, None] * .5, 0, 255).astype('uint8'))
    v = np.linspace(-1, 1, 16)[:, None, None]; bar = lambda c: im(np.clip(np.array(c) - 60 * np.abs(v + .15) + 14 * rs.rand(1, 4, 1).repeat(8, 1), 0, 255).astype('uint8')); cut['steel'] = bar([190, 192, 196]); cut['gold'] = bar([196, 160, 100])
    t = (np.arange(64) % 16)[None, :, None]; cut['chain'] = im(np.where((t < 3) | ((t > 6) & (t < 12) & (np.abs(np.arange(12) - 5.5) < 1.6)[:, None, None]), (74, 50, 32), (198, 158, 92)).astype('uint8'))     # links
    cut['face'] = paint.face(*MADE['face'], rs, **{**paint.WOMAN, 'hair': (142, 112, 72)}); flat.sheet(cut, OUT + '.png')


# ---------------------------------------------------------------- body: breastplate, black cloth; legs and arms with elbow plates
trunk = ranger.trunk
def body():
    H.part('Body'); bind(rig.torso); mid = lambda m: V(0, m[1], 0); A = all_round(pick(16, 8, 4)); low = lambda a: 6.12 - .66 * max(0, 1 - abs(a) / 62) ** 1.2
    if H.L == 2: round_(lambda a, y: trunk(a, y, .05), (8.7, 4.9), 'torsoF', 'torsoB', A, mid)
    else:
        plate = lambda a, y: trunk(a, y or low(a), .1 + (.06 if not y else 0)); round_(plate, pick((8.8, 8.3, 7.4, 6.6, 0), (8.8, 7.9, 0)), 'torsoF', 'torsoB', A, mid)
        round_(lambda a, y: trunk(a, y, -.06), (6.4, 4.95), 'torsoF', 'torsoB', A, mid)
        if H.L == 0: grid([[plate(a, 0) for a in A], [trunk(a, low(a), -.06) for a in A]], lambda u, v: cell('steel', tri(u * 6), v), V(0, 9, 0), dark=.25)
    N_ = all_round(pick(12, 6, 4)); grid([[el(a, r, r * .94, y) for a in N_] for y, r in pick(((9.25, 1.36), (8.95, 1.5), (8.45, 1.62)), ((9.25, 1.4), (8.45, 1.6)), ((9.2, 1.4), (8.5, 1.6)))], lambda u, v: cell('cloth', tri(u * 3), v), mid)
    bind(rig.skirt); grid([[el(a, rx, rz, y, 2.3) for a in N_] for y, rx, rz in pick(((5.1, 1.98, 1.5), (4.3, 2.3, 1.5), (3.8, 2.1, 1.0), (3.62, 1.4, .4)), ((5.1, 1.98, 1.5), (4.2, 2.3, 1.45), (3.65, 1.6, .6)), ((5.0, 1.98, 1.5), (3.7, 2.0, 1.0)))], lambda u, v: cell('pants', tri(u * 4), v), lambda m: V(0, m[1] + .5, 0))
    for s in (1, -1): ranger.leg(s); ranger.arm(s); assassin_2.shin(s, 1.07); elbow(s)


def elbow(s):
    if H.L == 2: return
    K = '.L' if s > 0 else '.R'; e, wr, sh = rig.AT['Fore' + K], rig.AT['Hand' + K], rig.AT['Arm' + K]; fa = wr - sh; fa /= np.linalg.norm(fa); x = V(s, 0, 0) - fa * fa[0] * s; x /= np.linalg.norm(x); z = V(0, 0, 1) - fa * fa[2]; z -= x * (z @ x); z /= np.linalg.norm(z); bind(lambda q: {'Fore' + K: .5, 'Arm' + K: .5}); m = pick(6, 3)
    P = lambda q, t, w, tip: e + fa * (t - tip * math.sin(math.radians(max(min(q, 180), 0))) ** 3) + (x * math.sin(math.radians(q)) + z * math.cos(math.radians(q))) * (w + .3 * tip * math.sin(math.radians(max(min(q, 180), 0))) ** 3)
    R = [[P(q, *r) for q in np.linspace(-14, 194, m + 1)] for r in pick(((-.72, .98, .28), (-.42, 1.2, .16), (-.12, 1.1, 0)), ((-.72, 1.02, .2), (-.12, 1.14, 0)))]; grid(R, lambda u, v: cell('cop', .5 + .47 * (2 * u - 1), v), lambda p: e + fa * ((p - e) @ fa), smooth=False)
    if H.L == 0: grid([R[0], [e + fa * ((p - e) @ fa) + (p - e - fa * ((p - e) @ fa)) * .84 for p in R[0]]], lambda u, v: cell('steel', tri(u * 3), v), e + fa * 2, smooth=False, dark=.1)


# ---------------------------------------------------------------- shoulder plates with a spike and a raised rim
def shoulders():
    ranger.shoulders(((-1.95, -1.78), (7.84, 7.62, 7.92), (-2.6, 8.92)), 2)
    if H.L == 2: return
    for s in (1, -1):
        M = lambda x, y, z: V(x * s, y, z); K = '.L' if s > 0 else '.R'; bind(rig.shoulder(K)); a, d = M(3.42, 8.42, .1), M(.62, .62, .06); n = pick(6, 3); tube([a, a + d], [.27, .01], n, 'steel', 1, False)
        collar(s)


def collar(s, name='lame', high=.36):
    M = lambda x, y, z: V(x * s, y, z); K = '.L' if s > 0 else '.R'
    bind(rig.shoulder(K, .3)); T = np.linspace(-.05, math.pi + .05, pick(8, 4)); lo = [M(1.98 + .2 * math.sin(t), 7.8 + 1.08 * math.sin(t), 1.46 * math.cos(t)) for t in T]; hi = [p + M(-.12, high * math.sin(max(t, 0)) ** .7 + .02 if t < math.pi else .02, .05 * math.cos(t)) for p, t in zip(lo, T)]; grid([hi, lo], lambda u, v: cell(name, tri(u * 2), 1 - v), M(4, 8, 0), smooth=False); grid([hi, lo], lambda u, v: cell(name, tri(u * 2), 1 - v), M(0, 8, 0), smooth=False, dark=.15)


# ---------------------------------------------------------------- coat skirts at the sides
def wide(a, y, off=0.0): t = max(5.3 - y, 0); return el(a, 2.06 + .5 * t + off, 1.6 + .44 * t + off, y, 2.1)
def skirt():
    H.part('Skirt'); mid = lambda m: V(0, m[1] + .3, 0); bind(rig.skirt)
    C = pick((0, .1, .2, .3, .42, .54, .66, .76, .88, 1), (0, .22, .5, .78, 1), (0, .5, 1)); hem = pick((1.12, 1.5, 1.42, 1.86, 1.8, 2.08, 1.7, 1.86, 1.42, 1.25), (1.15, 1.55, 1.9, 1.6, 1.25), (1.2, 1.9, 1.3)); rows = pick((0, .16, .45, .75, 1), (0, .5, 1), (0, 1))
    for s in (1, -1):
        def surf(c, t, h, o=0.0): y = 5.85 + (h - 5.85) * t; a0 = float(np.interp(y, (1.1, 3.6, 5.0), (43, 49, 44))); return wide(s * (a0 + (150 - a0) * c), y, .1 + o + (.09 * t * math.cos(c * 23) if H.L == 0 else 0))
        P = [[surf(c, t, h) for c, h in zip(C, hem)] for t in rows]; near_ = lambda q, L_: L_[min(round(q * (len(L_) - 1)), len(L_) - 1)]; f = lambda u, v: cell('coat', .97 * (1 - abs(2 * near_(u, C) - 1)) + .015, near_(v, rows))
        grid(P, f, mid)
        if H.L < 2: grid([[p * V(.94, 1, .94) + V(0, .04, 0) for p in r] for r in P[1:]], f, lambda m: m + V(m[0], 0, m[2]) * 2, dark=.26)     # their inside
        if H.L == 0:
            for j in (0, -1): grid([[r[j] for r in P], [r[j] * V(.955, 1, .955) for r in P]], lambda u, v: cell('gold', tri(u * 3), v), P[2][4], smooth=False, dark=.1)
            if s > 0:     # a dark cross near both ends
                for c in (.13, .87): grid([[surf(c + d, t, 1.4, .05) for d in (-.05, .05)] for t in (.72, .92)], lambda u, v: cell('mark', u, v), mid, smooth=False)


# ---------------------------------------------------------------- belts, chain with a golden cross, pouches
def belt():
    H.part('Belt'); bind(rig.torso); mid = lambda m: V(0, m[1], 0)
    if H.L == 2: return
    f = lambda a, y: wide(a, y, .24 if abs(a) > 38 else .15 - .2 * (5.42 - y)); A = all_round(pick(16, 8)); round_(f, (5.42, 4.93), 'torsoF', 'torsoB', A, mid)
    bind(rig.skirt); g = lambda a, d: wide(a, 4.74 - .4 * math.sin(math.radians(a)) + d, .3 if abs(a) > 40 else -.02); R = [[g(a, .15) for a in A], [g(a, -.15) for a in A]]; grid(R, lambda u, v: cell('sling', tri(u * 6), v), mid)
    if H.L == 0:
        bind(rig.torso)
        for y in (5.42, 4.93): grid([[f(a, y) for a in A], [f(a, y) * V(.93, 1, .92) for a in A]], lambda u, v: cell('leather', tri(u * 6), v), V(0, 5.18, 0), dark=.2)
        c = V(-.03, 5.17, 1.88); k = [c + V(a * .41, b * .27, 0) for a, b in ((-1, 1), (1, 1), (1, -1), (-1, -1))]; put([(k[0], k[1], k[2]), (k[0], k[2], k[3])], [[seen('torsoF', k[i]) for i in t] for t in ((0, 1, 2), (0, 2, 3))], V(0, 5.17, 0), False); grid([k + k[:1], [p - V(0, 0, .2) for p in k + k[:1]]], lambda u, v: cell('gold', u, v), c - V(0, 0, .1), smooth=False)
        # the cross on its chain
        bind(rig.cloth('ClothFront')); O = [(.42, .04), (.58, .04), (.57, .4), (.94, .36), (.94, .55), (.57, .52), (.56, .95), (.44, .95), (.43, .52), (.06, .55), (.06, .36), (.43, .4)]; pt = lambda u, v, z=0.0: V((597 + 96 * u - 645) / flat.DOT, (flat.FEET - 1125 - 84 * v) / flat.DOT, 2.3 + z); k = [pt(*o) for o in O]; T = H.ears(O); put([tuple(k[i] for i in t) for t in T], [tuple(cell('cross', *O[i]) for i in t) for t in T], V(0, 4.5, 0), False); grid([k + k[:1], [p - V(0, 0, .12) for p in k + k[:1]]], lambda u, v: cell('gold', tri(u * 5), v), pt(.5, .45, -.06), smooth=False)
        bind(rig.skirt)
        for s in (1, -1): tube([wide(s * a, y, o) for a, y, o in ((11, 4.5, .32), (24, 4.4, .24), (42, 4.28, .2), (62, 4.24, .26), (86, 4.36, .22))], [.07] * 5, 4, 'chain', 1, False, 4)
    for a, y, o in ((58, 4.95, .42), (84, 4.95, .34), (76, 4.12, .46), (-82, 4.95, .4))[:pick(4, 4)]: ranger.pouch(wide(a, y, o), V(.8, .98, .56))


# ---------------------------------------------------------------- head, hair
def head(): H.head(True)


def cap(a, r, E=ENDS):
    """Short hair that widens over the ears: r 0 the crown, 1 its ends."""
    yb = ends(a, E); top, e = 14.32, 11.9; y = yb + (top - yb) * math.sin(math.radians(90 * (1 - r))); k = math.sqrt(max(0, 1 - ((y - e) / (top + .0001 - e)) ** 2)) if y > e else 1.0; Y = (8.7, 9.4, 10.3, 11.1, 11.9); front = math.cos(math.radians(a)) > 0
    return el(a, float(np.interp(y, Y, (2.5, 2.9, 3.02, 2.84, 2.68))) * k + .001, float(np.interp(y, Y, (1.9, 2.1, 2.2, 2.34, 2.48) if front else (2.45, 2.72, 2.76, 2.66, 2.52))) * k + .001, y, 2.1)


def short(E, raid, far, slim=(1, 1, 1)):
    """E: where it ends all round; raid, far: the angles kept at those levels; slim: narrower, flatter behind and lower, for under a hood."""
    def cap(a, r): q = globals()['cap'](a, r, E); return V(q[0] * slim[0], 12 + (q[1] - 12) * (slim[2] if q[1] > 12 else 1), q[2] * (slim[1] if q[2] < 0 else 1))
    H.part('Hair'); bind(rig.only('Head')); mid = lambda m: V(0, min(m[1], 12) - .3, 0)
    A = pick([a for a, _ in E], raid, far); R = pick((0, .22, .45, .7, 1), (0, .5, 1), (0, .55, 1)); T, U = [], []
    def uv(a, q, name): b = math.radians(min(abs(a), 180 - abs(a))); x = math.sin(b); x_ = x if x < .72 else .72 + .28 * (.6 * (b - .804) / .767 + .4 * (x - .72) / .28); return seen(name, V(q[0] * x_ / max(x, .01), q[1], 0))     # the drawn hair lies straight on in front, and is spread at the sides
    for a, b in zip(A, A[1:]):
        for r0, r1 in zip(R, R[1:]): c = [(a, r0), (b, r0), (b, r1), (a, r1)]; q = [cap(*k) for k in c]; w = [uv(k[0], p, 'hairF' if abs(a + b) < 180 else 'hairB') for k, p in zip(c, q)]; T += [(q[0], q[1], q[2]), (q[0], q[2], q[3])]; U += [(w[0], w[1], w[2]), (w[0], w[2], w[3])]
    put(T, U, mid)
    if H.L == 2: return
    for B in ([a for a in A if a <= -94], [a for a in A if a >= 94]): grid([[cap(a, r) * V(.94, 1, .94) for a in B] for r in pick((.45, .7, 1), (.5, 1))], lambda u, v: cell('strands', tri(u * 4), v), lambda m: m * V(2, 1, 2), dark=.22)     # its inside
    if H.L == 0:
        for B in ([a for a in A if -94 <= a <= -39], [a for a in A if 39 <= a <= 94]): grid([[cap(a, 1) for a in B], [cap(a, 1) * V(.88, 1, .87) + V(0, .15, 0) for a in B]], lambda u, v: cell('strands', tri(u * 4), .5 + .3 * v), V(0, 16, 0), dark=.2)


def hair():
    short(ENDS, [-180, -145, -114, -99, -94, -39, -17, -9, 7, 13, 40, 94, 99, 114, 145, 180], [-180, -120, -96, -39, -17, 13, 40, 96, 120, 180])
    if H.L == 2: return
    for s in (1, -1):     # a lock before each ear
        M = lambda x, y, z: V(x * s, y, z); paladin.curl(pick([M(2.0, 11.5, 1.3), M(2.12, 10.8, 1.25), M(2.1, 10.1, 1.35), M(1.98, 9.5, 1.5), M(1.72, 8.95, 1.62)], [M(2.02, 11.5, 1.25), M(2.08, 10.2, 1.3), M(1.72, 9.0, 1.6)]), pick((.8, .95, .92, .66, .03), (.95, .95, .05)))
    paladin.ears()


if __name__ == '__main__':
    if len(sys.argv) > 1: painted(sys.argv[1])
    H.OUT = OUT; H.save(flat.build((body, shoulders, skirt, belt, head, hair)))
