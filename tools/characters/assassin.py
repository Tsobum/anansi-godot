# The assassin: black wrapped coat with a lotus, broad sash with cord and tassels, laced plates on shoulders and hips, open coat skirts, short fair hair. Parts: Body, Shoulders, Skirt, Sash, Head, Hair; levels near, raid, far.
#   python3 tools/characters/assassin.py PICTURE     PICTURE: front and back drawn on template/hero_template.png; writes assets/characters/assassin.png and assassin.glb
#   python3 tools/characters/assassin.py             only the model
# She wears the forest ranger's legs and arms and the paladin's ears in her own paint. Plates, coat skirts and the front cloth are drawn once and used on every side.
import os, sys, math
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rig, paint, flat, plate_hero as H, paladin, forest_ranger as ranger
from rig import V
from plate_hero import put, grid, bind, pick, cell, tube
from flat import seen, round_, laid, el, tri, all_round
from thief import spread
OUT = os.path.dirname(os.path.abspath(__file__)) + '/../../assets/characters/assassin'
FLAT = {
    'torsoF': ('f', (415, 725, 875, 1140), (300, 270)), 'torsoB': ('b', (373, 690, 833, 1140), (300, 294)), 'coat': ('f', (300, 1115, 560, 1480), (180, 252)), 'sode': ('f', (225, 715, 515, 945), (220, 174)),
    'hairF': ('f', (345, 195, 945, 700), (330, 278)), 'hairB': ('b', (303, 195, 903, 735), (330, 297)),
}
CUT = {
    'sleeve': ('f', ((285, 922), (382, 955), (345, 1036), (238, 966)), (112, 88)), 'vambrace': ('f', ((214, 992), (288, 1018), (252, 1144), (186, 1138)), (100, 152)), 'wrap': ('f', ((300, 1052), (350, 1052), (300, 1138), (264, 1130)), (72, 96)), 'cuff': ('f', ((190, 1152), (250, 1156), (224, 1206), (172, 1200)), (72, 64)), 'glove': ('f', ((252, 1168), (284, 1168), (274, 1200), (244, 1203)), (56, 48)),
    'pants': ('f', ((495, 1290), (540, 1290), (535, 1396), (458, 1396)), (112, 112)), 'bootcuff': ('f', ((458, 1372), (534, 1372), (532, 1420), (452, 1418)), (96, 48)), 'lace': ('f', ((506, 1444), (566, 1444), (560, 1520), (506, 1520)), (80, 96)), 'heel': ('b', ((408, 1444), (466, 1444), (466, 1520), (408, 1520)), (80, 96)), 'foot': ('f', ((446, 1530), (560, 1528), (556, 1572), (416, 1576)), (144, 64)),
    'plates': ('f', ((436, 1140), (520, 1152), (489, 1287), (364, 1256)), (150, 170)), 'tab': ('f', ((564, 1132), (724, 1132), (748, 1452), (541, 1452)), (170, 262)), 'cord': ('b', ((640, 1072), (780, 1060), (780, 1076), (640, 1090)), (112, 16)), 'tuft': ('f', ((752, 1236), (790, 1236), (796, 1312), (758, 1312)), (40, 72)), 'strands': ('b', ((560, 420), (680, 420), (680, 540), (560, 540)), (120, 112)),
}
MADE = {'face': (400, 347), 'skin': (96, 64), 'gold': (32, 16), 'boot': (160, 96)}
flat.setup(FLAT, CUT, MADE, {'hairB': (V(0, 11.8, 0), V(.96, .96, 1)), 'hairF': (V(0, 11.8, 0), V(.98, .95, 1)), 'torsoF': (V(0, 7, 0), V(.87, 1, 1)), 'torsoB': (V(0, 7, 0), V(.87, 1, 1))}, ('lace', 'heel'), {'hair': 'strands'})

# the end of the hair round the head: angle (0 in front, 90 her left), height
ENDS = [(-180, 9.3), (-168, 9.55), (-156, 9.25), (-144, 9.5), (-132, 9.3), (-120, 9.65), (-108, 10.3), (-96, 11.0), (-76, 10.95), (-58, 10.7), (-45, 9.95), (-39, 11.05), (-34, 11.4), (-23, 11.2), (-17, 11.6), (-11, 11.3), (-7, 11.65), (0, 11.2), (5, 11.75), (10, 11.5), (19, 12.5), (28, 11.9), (37, 11.25), (41, 11.1), (45, 9.95), (58, 10.7), (76, 10.95), (96, 11.0), (108, 10.3), (120, 9.65), (132, 9.3), (144, 9.5), (156, 9.25), (168, 9.55), (180, 9.3)]
def ends(a): return float(np.interp(a, [k for k, _ in ENDS], [v for _, v in ENDS]))


# ---------------------------------------------------------------- paint
def painted(path):
    from PIL import Image, ImageDraw, ImageFilter
    pic = flat.pictures(path); im = Image.fromarray; rs = np.random.RandomState(4); cut = flat.straight(pic, CUT); blur = lambda q, r: np.array(im(np.clip(q, 0, 255).astype('uint8')).filter(ImageFilter.GaussianBlur(r))).astype(float)
    for k, (p, b, wh) in FLAT.items():
        a = pic[p][1].copy(); m = flat.MID[p]
        if k == 'torsoF': a[1090:1140, 690:850] = a[1090:1140, 2 * m - 850:2 * m - 690][:, ::-1].copy()     # cords and plates are parts of their own
        if k == 'coat':     # only the cloth with its golden edge: the plates over it are a part of their own
            f = Image.new('L', (1248, 1664)); ImageDraw.Draw(f).polygon([(540, 1140), (487, 1285), (429, 1464), (334, 1393), (376, 1284), (468, 1304), (524, 1140)], fill=255); a = spread(a, f.filter(ImageFilter.MinFilter(3)), b); w = a[1312:1360, 376:432].copy(); w = np.concatenate([w, w[:, ::-1]], 1); w = np.concatenate([w, w[::-1]]); y, x = np.mgrid[1115:1300, 300:560]; o = x < np.interp(y, (1140, 1304), (525, 469)); a[1115:1300, 300:560][o] = w[y % 96, x % 112][o]     # plain cloth under the plates
        if k == 'sode': a = spread(a, im(np.where(pic[p][0].min(2) < 215, 255, 0).astype('uint8')).filter(ImageFilter.MedianFilter(9)).filter(ImageFilter.MinFilter(7)), b)
        if k in ('hairF', 'hairB'):     # only the hair, spread over brow, ears and neck, with equal light on both sides, so that front and back meet
            y, x = np.mgrid[0:1664, 0:1248]; X, Y = (x - m) / flat.DOT, (flat.FEET - y) / flat.DOT; g = np.degrees(np.arcsin(np.clip(X / 2.62, -1, 1))); e = np.interp(g if p == 'f' else 180 - np.abs(g), [q for q, _ in ENDS], [v for _, v in ENDS]); q = a.astype(int)
            f = (Y > e + .04) & ((q[:, :, 0] - q[:, :, 2] > 62) | (Y > e + 1.2)) & ((q.sum(2) > 360) | (Y > e + .5)); f = im(np.where(f, 255, 0).astype('uint8')).filter(ImageFilter.MedianFilter(9)).filter(ImageFilter.MinFilter(11)); a = spread(a, f, b); q = a.astype(int); w = blur(np.where((Y < e + 1.2) & (np.array(f) < 128) & ((q[:, :, 0] - q[:, :, 2] < 66) | (q.sum(2) < 380)), 255, 0), 3)[:, :, None] / 255; a = (a * (1 - w) + np.array((212, 174, 114)) * w).astype('uint8')     # no skin or ink where the hair ends
            q = a[b[1]:b[3], b[0]:b[2]].astype(float); c = blur(q, 38); w = np.clip((np.abs(np.linspace(-1, 1, q.shape[1])) - .5) / .35, 0, 1)[None, :, None]; a[b[1]:b[3], b[0]:b[2]] = np.clip(q + (np.array((218, 184, 126)) - c) * w, 0, 255)
        cut[k] = im(a).crop(b).resize(wh, Image.LANCZOS)
    a = np.array(cut['tab']); n = a.shape[1] // 2; a[:, -n:] = a[:, :n][:, ::-1]; cut['tab'] = im(a)     # a tassel hangs over its other half
    cut['boot'] = Image.new('RGB', MADE['boot']); cut['boot'].paste(cut['lace'], (0, 0)); cut['boot'].paste(cut['heel'], (80, 0))     # from the shin to the heel
    u = np.abs(np.linspace(-1, 1, 96))[None, :, None]; q = blur(rs.rand(64, 96) * 255, 6); cut['skin'] = im(np.clip(np.array([252, 226, 204]) * (1 - u ** 2) + np.array([238, 192, 168]) * u ** 2 + (q - q.mean())[:, :, None] * .5, 0, 255).astype('uint8'))
    v = np.linspace(-1, 1, 16)[:, None, None]; cut['gold'] = im(np.clip(np.array([176, 140, 92]) - 60 * np.abs(v + .15) + 14 * rs.rand(1, 4, 1).repeat(8, 1), 0, 255).astype('uint8'))
    cut['face'] = paint.face(*MADE['face'], rs, **{**paint.WOMAN, 'hair': (134, 96, 52)}); flat.sheet(cut, OUT + '.png')


# ---------------------------------------------------------------- body: coat, trousers; legs and arms
trunk = ranger.trunk
def body():
    H.part('Body'); bind(rig.torso); mid = lambda m: V(0, m[1], 0)
    round_(lambda a, y: trunk(a, y), pick((9.15, 8.3, 7.4, 6.3, 5.0), (9.15, 7.9, 6.3, 5.0), (8.8, 5.0)), 'torsoF', 'torsoB', all_round(pick(16, 8, 4)), mid)
    if H.L < 2: bind(rig.skirt); grid([[el(a, r, r * .8, y) for a in np.linspace(0, 360, pick(12, 6) + 1)] for y, r in ((5.1, 2.0), (3.7, 2.15))], lambda u, v: cell('pants', tri(u * 6), v), mid, dark=.15)
    for s in (1, -1): ranger.leg(s, False); ranger.arm(s, H.L < 2, .04)


# ---------------------------------------------------------------- shoulder plates: four rows, laced together, that follow the upper arm
def shoulders():
    H.part('Shoulders'); T = (0, .36, .7, 1)
    for s in (1, -1):
        K = '.L' if s > 0 else '.R'; bind(lambda q: (lambda t: {'Chest': .5 * (1 - t), 'Shoulder' + K: .5 - .3 * t, 'Arm' + K: .8 * t})(rig.ramp(abs(q[0]), 1.4, 3.1)))
        def at_(t): x, y = np.interp(t, T, (1.55, 2.45, 3.02, 3.4)), np.interp(t, T, (8.02, 7.95, 7.5, 6.92)); g = math.radians(np.interp(t, T, (2, 18, 42, 60))); return V(x, y, 0), V(math.sin(g), math.cos(g), 0)
        def point(t, q, k): c, up = at_(t); return (c + up * 1.03 * k * math.cos(q) + V(0, 0, 1.4 * k * (abs(math.sin(q)) ** .8) * (1 if q > 0 else -1))) * V(s, 1, 1)
        def uv(t, q): c, up = at_(min(max(t, .02), .98)); p = c + up * (.96 - .93 * abs(q) / (math.pi / 2)); return seen('sode', V(-p[0], p[1], 0))
        Q = np.linspace(-math.pi / 2, math.pi / 2, pick(8, 4, 2) + 1); rows = pick([(0, .27), (.27, .52), (.52, .76), (.76, 1)], [(0, .5), (.5, 1)], [(0, 1)])
        for t0, t1 in rows:
            A, B = [point(t0, q, 1.0) for q in Q], [point(t1, q, 1.09) for q in Q]; mid = V(2.6 * s, 7.4, 0); P, U = [], []
            for i in range(len(Q) - 1): w = [uv(t0, Q[i]), uv(t0, Q[i + 1]), uv(t1, Q[i + 1]), uv(t1, Q[i])]; P += [(A[i], A[i + 1], B[i + 1]), (A[i], B[i + 1], B[i])]; U += [(w[0], w[1], w[2]), (w[0], w[2], w[3])]
            put(P, U, lambda m: at_(rig.ramp(abs(m[0]), 1.5, 3.9))[0] * V(s, 1, 1) if H.L < 2 else mid, H.L > 0)
            if H.L == 0: c1 = at_(t1)[0] * V(s, 1, 1); grid([B, [c1 + (p - c1) * .9 for p in B]], lambda u, v: cell('gold', tri(u * 4), .3 + .4 * v), c1 - V(3 * s, -2, 0), smooth=False, dark=.1)     # its edge
        if H.L == 0: c0 = at_(0)[0] * V(s, 1, 1); A = [point(0, q, 1.0) for q in Q]; grid([A, [c0 + (p - c0) * .87 for p in A]], lambda u, v: cell('gold', tri(u * 4), .3 + .4 * v), V(6 * s, 8, 0), smooth=False)


# ---------------------------------------------------------------- coat skirts, hip plates, front and back cloth
def wide(a, y, off=0.0): t = max(5.3 - y, 0); return el(a, 2.06 + .42 * t + off, 1.6 + .37 * t + off, y, 2.1)
def edge(y): return float(np.interp(y, (1.3, 3.15, 4.8), (39, 38, 33)))
def skirt():
    H.part('Skirt'); mid = lambda m: V(0, m[1] + .3, 0); C = pick((-1, -.72, -.36, 0, .36, .72, 1), (-1, -.4, .4, 1), (-1, 0, 1)); W = pick((5.0, 3.9, 2.9, 0), (5.0, 3.4, 0), (5.0, 0)); hem = lambda c: 2.08 - .72 * max(abs(c) - .15, 0) / .85
    for s in (1, -1):
        bind(rig.skirt)
        def surf(c, y): y = y or hem(c); return wide(s * (90 + c * (90 - edge(y))), y, .05 + (.06 * math.cos(c * 8) * (5 - y) / 3 if H.L == 0 else 0))
        def uv(p):     # towards the sides the paint is spread, so that it doesn't smear
            r = 2.06 + .42 * max(5.3 - p[1], 0); k = wide(edge(p[1]), p[1])[0] / r; x = min(max(abs(p[0]) / r, k), 1); g = math.asin(k); t = k + .01 + (.93 - k) * (.6 * (math.asin(x) - g) / (math.pi / 2 - g) + .4 * (x - k) / (1 - k)); return seen('coat', V(-r * t, p[1], 0))
        rows = [[surf(c, y) for c in C] for y in W]; laid(rows, None, mid, uv=uv)
        if H.L == 0: laid([[p * V(.93, 1, .93) + V(0, .06, 0) for p in r] for r in rows[1:]], None, lambda m: m + V(m[0], 0, m[2]) * 2, uv=uv, dark=.3)     # its inside
        if H.L == 2: continue
        # three laced plates in front and behind, one over the other
        for d in (1, -1):
            A = np.linspace(36, 82, pick(4, 3)); Y = pick(((4.86, 4.4), (4.4, 3.86), (3.86, 3.3)), ((4.86, 3.3),))
            for y0, y1 in Y:
                g = lambda y, o: [wide(s * (a if d > 0 else 180 - a), y + .3 * (a - 36) / 46 * (4.86 - y) / 1.56, o) for a in A]; f = lambda u, y: cell('plates', 1 - u, (4.86 - y) / 1.56)
                grid([g(y0, .13), g(y1, .3 if H.L == 0 else .26)], lambda u, v: f(u, y0 + (y1 - y0) * v), mid, smooth=False)
                if H.L == 0: grid([g(y1, .3), g(y1, .14)], lambda u, v: cell('gold', tri(u * 3), v), lambda m: m + V(0, 1, 0), smooth=False, dark=.2)
    for z, b in ((1, 'ClothFront'), (-1, 'ClothBack')):     # the cloth with the lotus
        bind(rig.cloth(b)); X = lambda y: .84 + .072 * (4.9 - y); Z = lambda y: 1.78 + .24 * (4.9 - y); n = pick(8, 4, 2)
        rows = [[V(X(y) * u, y - (.27 * (1 - abs(u) ** 1.6) if y < 2 else 0), z * (Z(y) + .1 * (1 - u * u) + (.05 * math.cos(u * 7) * (5 - y) / 4 if H.L == 0 else 0))) for u in np.linspace(-1, 1, n + 1)] for y in pick((4.88, 3.7, 2.6, 1.76), (4.88, 1.76), (4.88, 1.76))]
        laid(rows, None, lambda m: m - V(0, 0, 2 * z), H.L < 2, uv=lambda p: cell('tab', .5 + .5 * p[0] / X(p[1]) * z, (4.8 - p[1]) / 3.36))
        if H.L == 0: laid([[p - V(0, 0, .22 * z) for p in r] for r in rows], None, lambda m: m + V(0, 0, 2 * z), uv=lambda p: cell('pants', .5 + .5 * p[0] / X(p[1]), (4.8 - p[1]) / 3.36), dark=.25)


# ---------------------------------------------------------------- sash, golden disc, cords with tassels
def sash():
    H.part('Sash'); bind(rig.torso); mid = lambda m: V(0, m[1], 0); f = lambda a, y: trunk(a, y, .1 + .1 * math.cos((y - 5.48) * 2.1)); Y = pick((6.12, 5.75, 5.2, 4.84), (6.12, 4.84), (6.12, 4.84)); A = all_round(pick(16, 8, 4)); round_(f, Y, 'torsoF', 'torsoB', A, mid)
    if H.L == 2: return
    if H.L == 0:
        for y in (6.12, 4.84): grid([[f(a, y) for a in A], [f(a, y) * V(.93, 1, .91) for a in A]], lambda u, v: cell('cord', tri(u * 6), v), V(0, 5.5, 0), dark=.2)
    n = pick(12, 6); c = V(-.02, 5.42, 1.86); k = [c + V(.54 * math.cos(q), .54 * math.sin(q), 0) for q in np.arange(n) * 2 * math.pi / n]; put([(k[i], k[(i + 1) % n], c + V(0, 0, .1)) for i in range(n)], [(seen('torsoF', k[i]), seen('torsoF', k[(i + 1) % n]), seen('torsoF', c)) for i in range(n)], c - V(0, 0, 2), True)
    if H.L: return
    grid([k + k[:1], [p - V(0, 0, .22) for p in k + k[:1]]], lambda u, v: cell('gold', tri(u * 6), v), c - V(0, 0, .1))
    for z, b, P in ((1, 'ClothFront', ((.86, .68, 4.0), (1.0, 1.3, 3.55))), (-1, 'ClothBack', ((-.1, -.42, 4.15), (.1, .42, 4.1)))):
        for x0, x1, y in P:
            bind(rig.cloth(b)); Z = lambda q, v: z * (2.04 + .24 * (4.9 - min(v, 4.9)) - .12 * abs(q) + (.12 if z > 0 else .1)); L_ = [V(x0, 5.45, z * 1.86), V((x0 * 2 + x1) / 3, 4.85, Z(x0, 4.85)), V(x1, y, Z(x1, y))]
            tube(L_, [.075] * 3, 4, 'cord', 1, False); t = L_[-1]; tube([t + V(0, .12, 0), t - V(0, .02, 0), t - V(0, .16, -.01 * z), t - V(0, .75, -.1 * z)], [.08, .15, .1, .2], 5, 'tuft', .8, True)


# ---------------------------------------------------------------- head, hair
def head(): H.head(True); paladin.ears()


def cap(a, r):
    """Short hair: r 0 the crown, 1 its ends."""
    yb = ends(a); top, e = 14.46, 11.9; y = yb + (top - yb) * math.sin(math.radians(90 * (1 - r))); k = math.sqrt(max(0, 1 - ((y - e) / (top + .0001 - e)) ** 2)) if y > e else 1.0; Y = (9.2, 10, 11, 11.9); front = math.cos(math.radians(a)) > 0
    return el(a, float(np.interp(y, Y, (1.98, 2.32, 2.6, 2.72))) * k + .001, float(np.interp(y, Y, (1.9, 2.14, 2.34, 2.5) if front else (2.02, 2.3, 2.5, 2.52))) * k + .001, y, 2.1)


def hair():
    H.part('Hair'); bind(rig.only('Head')); mid = lambda m: V(0, min(m[1], 12) - .3, 0)
    A = pick([a for a, _ in ENDS], [-180, -132, -96, -76, -45, -34, -11, 0, 19, 37, 45, 76, 96, 132, 180], [-180, -110, -45, -30, 19, 45, 110, 180]); R = pick((0, .25, .5, .75, 1), (0, .5, 1), (0, .55, 1)); T, U = [], []
    def uv(a, q, name): b = math.radians(min(abs(a), 180 - abs(a))); x = math.sin(b); x_ = x if x < .72 else .72 + .28 * (.6 * (b - .804) / .767 + .4 * (x - .72) / .28); return seen(name, V(q[0] * x_ / max(x, .01), q[1], 0))     # the drawn hair lies straight on in front, and is spread at the sides
    for a, b in zip(A, A[1:]):
        for r0, r1 in zip(R, R[1:]): c = [(a, r0), (b, r0), (b, r1), (a, r1)]; q = [cap(*k) for k in c]; w = [uv(k[0], p, 'hairF' if abs(a + b) < 180 else 'hairB') for k, p in zip(c, q)]; T += [(q[0], q[1], q[2]), (q[0], q[2], q[3])]; U += [(w[0], w[1], w[2]), (w[0], w[2], w[3])]
    put(T, U, mid)
    if H.L == 2: return
    # its underside
    grid([[cap(a, 1) for a in A], [cap(a, 1) * V(.88, 1, .87) + V(0, .25, 0) for a in A]], lambda u, v: cell('strands', tri(u * 9), .5 + .3 * v), V(0, 16, 0), dark=.28)
    lock = lambda a, y, r, tip, w, bend=V(0, 0, 0): H.lockk(el(a, r, r * .94, y), tip, w, V(0, min(y, 11.4), 0), bend, 0, True)
    for s in (1, -1):     # tufts that stand away at the sides, and the hair at the neck, seen below the ears
        lock(84 * s, 12.3, 2.35, V(2.98 * s, 10.5, .2), .9, V(.1 * s, 0, 0))
        if H.L == 0: lock(106 * s, 12.0, 2.3, V(2.8 * s, 10.35, -.8), .9, V(.1 * s, 0, 0)); lock(116 * s, 10.7, 2.1, V(2.1 * s, 9.25, -.85), .85); lock(102 * s, 10.3, 1.9, V(1.7 * s, 9.1, -.25), .7)
    lock(-80, 13.3, 1.9, V(-3.3, 12.55, .3), .8, V(0, .1, 0))


if __name__ == '__main__':
    if len(sys.argv) > 1: painted(sys.argv[1])
    H.OUT = OUT; H.save(flat.build((body, shoulders, skirt, sash, head, hair)))
