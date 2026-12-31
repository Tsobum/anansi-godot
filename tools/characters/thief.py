# The thief: sleeveless vest with a unicorn on its shield and a torn skirt, open in front, over a linen shirt; laced bracers and boots, pouch, long blue hair with braids. Parts: Body, Belt, Head, Hair; levels near, raid, far.
#   python3 tools/characters/thief.py PICTURE     PICTURE: front and back drawn on template/hero_template.png; writes assets/characters/thief.png and thief.glb
#   python3 tools/characters/thief.py             only the model
# She wears the forest ranger's legs and arms and the paladin's long hair in her own paint.
import os, sys, math
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rig, paint, flat, plate_hero as H, paladin, forest_ranger as ranger
from rig import V
from plate_hero import put, grid, ring, bind, pick, cell
from flat import seen, round_, laid, el, tri, all_round
OUT = os.path.dirname(os.path.abspath(__file__)) + '/../../assets/characters/thief'
FLAT = {
    'torsoF': ('f', (415, 725, 875, 1115), (300, 254)), 'torsoB': ('b', (373, 725, 833, 1115), (300, 254)), 'skF': ('f', (265, 1075, 1025, 1475), (400, 210)), 'skB': ('b', (240, 1075, 966, 1445), (380, 194)),
    'hairF': ('f', (375, 208, 915, 700), (324, 295)), 'hairB': ('b', (360, 208, 850, 960), (300, 460)),
}
CUT = {
    'sleeve': ('f', ((338, 808), (425, 848), (362, 968), (242, 912)), (120, 96)), 'vambrace': ('f', ((212, 974), (294, 1010), (260, 1132), (186, 1114)), (96, 144)), 'wrap': ('f', ((302, 1032), (346, 1034), (304, 1122), (256, 1106)), (72, 96)), 'glove': ('f', ((192, 1152), (274, 1152), (280, 1204), (182, 1206)), (72, 48)),
    'cream': ('f', ((618, 1165), (668, 1165), (742, 1250), (545, 1250)), (128, 80)), 'pants': ('f', ((432, 1300), (566, 1300), (556, 1350), (438, 1350)), (150, 64)), 'flap': ('f', ((370, 740), (414, 730), (438, 850), (424, 834)), (40, 96)),
    'bootcuff': ('b', ((366, 1392), (542, 1392), (536, 1430), (366, 1428)), (144, 40)), 'lace': ('f', ((478, 1436), (560, 1436), (560, 1508), (478, 1508)), (80, 88)), 'heel': ('b', ((382, 1452), (462, 1452), (462, 1518), (382, 1518)), (80, 88)), 'foot': ('f', ((420, 1518), (528, 1516), (515, 1582), (394, 1582)), (144, 72)),
    'pouch': ('f', ((810, 1098), (912, 1064), (935, 1172), (833, 1198)), (96, 100)), 'leather': ('b', ((490, 1054), (580, 1057), (580, 1077), (490, 1077)), (96, 28)), 'braid': ('f', ((456, 745), (516, 745), (500, 975), (450, 975)), (64, 224)), 'strands': ('b', ((640, 640), (760, 640), (760, 760), (640, 760)), (120, 112)),
}
MADE = {'face': (400, 347), 'skin': (96, 64), 'steel': (32, 16), 'boot': (160, 88)}
flat.setup(FLAT, CUT, MADE, {'hairB': (V(0, 11.0, 0), V(.93, .97, 1)), 'hairF': (V(0, 11.8, 0), V(.92, .95, 1)), 'torsoF': (V(0, 7, 0), V(.87, 1, 1)), 'torsoB': (V(0, 7, 0), V(.87, 1, 1))}, ('lace', 'heel'), {'hair': 'strands', 'gold': 'steel'})
SKIRT = {'f': [(450, 1100), (622, 1106), (566, 1176), (500, 1240), (440, 1277), (392, 1322), (362, 1390), (349, 1450), (290, 1368), (332, 1268), (400, 1150)], 'b': [(395, 1096), (812, 1096), (876, 1200), (940, 1364), (904, 1420), (862, 1342), (648, 1362), (608, 1200), (598, 1200), (560, 1362), (344, 1338), (304, 1420), (264, 1364), (332, 1200)]}     # the blue cloth in the picture; in front its left half


# ---------------------------------------------------------------- paint
def spread(a, keep, b):
    """Within box b, every dot outside `keep` takes the colour of the kept dot next to it."""
    from PIL import Image, ImageFilter
    w, h = b[2] - b[0], b[3] - b[1]; q = Image.fromarray(a).crop(b).resize((w // 2, h // 2)); m = keep.crop(b).resize((w // 2, h // 2), 0); a = a.copy(); far = np.array(paint.bleed(q, m, 90).filter(ImageFilter.GaussianBlur(4)).resize((w, h), Image.BICUBIC)); k = np.array(keep.crop(b))[:, :, None] > 128
    a[b[1]:b[3], b[0]:b[2]] = np.where(k, a[b[1]:b[3], b[0]:b[2]], far); return a


def painted(path):
    from PIL import Image, ImageDraw, ImageFilter
    pic = flat.pictures(path); im = Image.fromarray; rs = np.random.RandomState(4); cut = flat.straight(pic, CUT); blur = lambda q, r: np.array(im(np.clip(q, 0, 255).astype('uint8')).filter(ImageFilter.GaussianBlur(r))).astype(float)
    for k, (p, b, wh) in FLAT.items():
        a = pic[p][1].copy(); m = flat.MID[p]; both = lambda x0, x1, y0, y1: a.__setitem__((slice(y0, y1), slice(x0, x1)), a[y0:y1, 2 * m - x1:2 * m - x0][:, ::-1].copy())     # as on the other side
        if k == 'torsoF':     # the braids are parts of their own: the cloth beside them goes on below
            for x in (480, 440): a[735:1000, x:x + 40] = a[735:1000, 520:560][:, ::-1] if x == 480 else a[735:1000, 520:560]
            both(735, 875, 725, 1000)
        if k == 'torsoB': n = 965 - 725; a[725:965] = a[965 + np.abs((np.arange(n) - n) % 116 - 58)]     # the hair hangs over it
        if k in ('skF', 'skB'):     # only the blue cloth, spread outwards; the pouch is a part of its own
            if p == 'b': both(280, 510, 1090, 1230)
            f = Image.new('L', (1248, 1664)); ImageDraw.Draw(f).polygon(SKIRT[p], fill=255); a = spread(a, f.filter(ImageFilter.MinFilter(13)), b)
            if p == 'f': both(645, 1025, 1075, 1475)
        if k in ('hairF', 'hairB'):     # only the hair, spread over brow and ears, with equal light on both sides, so that front and back meet
            q = a.astype(int); g = q.sum(2) > 215; g[:330] = g[425:] = True; g[:, :490] = g[:, 800:] = True; f = im(np.where((q[:, :, 2] > q[:, :, 0] + 6) & (g if p == 'f' else True), 255, 0).astype('uint8')).filter(ImageFilter.MedianFilter(9)).filter(ImageFilter.MinFilter(9)); a = spread(a, f, b)
            q = a[b[1]:b[3], b[0]:b[2]].astype(float); c = blur(q, 38); w = np.clip((np.abs(np.linspace(-1, 1, q.shape[1])) - .45) / .4, 0, 1)[None, :, None] * (np.arange(q.shape[0]) < (260 if k == 'hairF' else 560))[:, None, None]; a[b[1]:b[3], b[0]:b[2]] = np.clip(q + (np.array((74, 104, 152)) - c) * w, 0, 255)
        cut[k] = im(a).crop(b).resize(wh, Image.LANCZOS)
    cut['flap'] = cut['flap'].filter(ImageFilter.MedianFilter(13)); cut['boot'] = Image.new('RGB', MADE['boot']); cut['boot'].paste(cut['lace'], (0, 0)); cut['boot'].paste(cut['heel'], (80, 0))     # from the lacing in front to the heel
    u = np.abs(np.linspace(-1, 1, 96))[None, :, None]; q = blur(rs.rand(64, 96) * 255, 6); cut['skin'] = im(np.clip(np.array([252, 226, 204]) * (1 - u ** 2) + np.array([238, 192, 168]) * u ** 2 + (q - q.mean())[:, :, None] * .5, 0, 255).astype('uint8'))
    v = np.linspace(-1, 1, 16)[:, None, None]; cut['steel'] = im(np.clip(np.array([186, 164, 128]) - 60 * np.abs(v + .15) + 14 * rs.rand(1, 4, 1).repeat(8, 1), 0, 255).astype('uint8'))
    a = np.array(paint.face(*MADE['face'], rs, **{**paint.WOMAN, 'hair': (40, 44, 62)})); n = 95; a[:n] = a[n:n + 12].mean(0)[None] * np.linspace(.96, 1, n)[:, None, None]; cut['face'] = im(a)     # her brow is open: no shadow of a fringe
    flat.sheet(cut, OUT + '.png')


# ---------------------------------------------------------------- body: vest, skirt, shirt; legs and arms
trunk = ranger.trunk
def wide(a, y, off=0.0): t = max(5.3 - y, 0); return el(a, 2.06 + .52 * t + off, 1.6 + .4 * t + off, y, 2.15)
def edge(y): return float(np.interp(y, (1.4, 2.1, 2.78, 3.64, 4.4, 5.2), (52, 53, 51, 31, 14, 2)))     # where the skirt opens in front
def hem(c): return float(np.interp(c, (0, .1, .22, .4, 1), (1.62, 1.9, 2.25, 2.3, 2.42)))


def body():
    H.part('Body'); bind(rig.torso); n = pick(16, 8, 4); mid = lambda m: V(0, m[1], 0)
    round_(lambda a, y: trunk(a, y), pick((9.1, 8.3, 7.4, 6.3, 5.2), (9.1, 7.9, 6.3, 5.2), (8.7, 5.2)), 'torsoF', 'torsoB', all_round(n), mid)
    # the shirt below the vest
    bind(rig.skirt); y1 = lambda a: 3.36 + (.07 * math.cos(math.radians(a * 7)) if H.L == 0 else 0); S = np.linspace(0, 360, pick(16, 8, 5) + 1); s_ = lambda a, t: wide(a, 5.3 + (y1(a) - 5.3) * t, -pick(.12, .12, .34) - .16 * t)
    grid([[s_(a, t) for a in S] for t in pick((0, .55, 1), (0, 1), (0, 1))], lambda u, v: cell('cream', tri(u * 3 + .5), v), mid)
    if H.L == 0: grid([[s_(a, 1) for a in S], [s_(a, 1) * V(.9, 1, .9) + V(0, .06, 0) for a in S]], lambda u, v: cell('cream', tri(u * 6), .9), V(0, 9, 0), dark=.35)
    # the skirt of the vest: two torn halves, open in front and slit behind
    C = pick((0, .1, .22, .32, .45, .6, .75, .88, 1), (0, .22, .45, .72, 1), (0, .4, 1)); torn = (0, .1, 0, -.14, .06, -.1, .1, -.06, 0) if H.L == 0 else [0] * 9; rows = pick((0, .28, .52, .76, 1), (0, .5, 1), (0, 1))
    for s in (1, -1):
        def surf(i, t): c = C[i]; y = 5.3 + (hem(c) + torn[i] - 5.3) * t; a0, a1 = edge(y), 179.6 - 6.5 * rig.ramp(4.3 - y, 0, 1.9); return wide(s * (a0 + (a1 - a0) * c), y, .06 + (.07 * t * math.cos(i * 2.6) if H.L == 0 else 0))
        T, U, I = [], [], []
        def uv(q):     # towards the sides the paint is spread, so that it doesn't smear
            r = 2.06 + .52 * max(5.3 - q[1], 0); k = wide(edge(q[1]), q[1])[0] / r if q[2] > 0 else 0; x = min(max(abs(q[0]) / r, k), 1); g = math.asin(k); t = k + .012 + (.96 - k) * (.5 * (math.asin(x) - g) / (math.pi / 2 - g) + .5 * (x - k) / (1 - k)); return V(math.copysign(r * t, q[0]), q[1], 0)
        for r0, r1 in zip(rows, rows[1:]):
            for i in range(len(C) - 1):
                q = [surf(i, r0), surf(i + 1, r0), surf(i + 1, r1), surf(i, r1)]; w = [seen('skF' if sum(p[2] for p in q) > 0 else 'skB', uv(p)) for p in q]; T += [(q[0], q[1], q[2]), (q[0], q[2], q[3])]; U += [(w[0], w[1], w[2]), (w[0], w[2], w[3])]
        put(T, U, mid, True)
        if H.L == 0:     # its inside, and the edge between
            inn = lambda p: V(p[0] * .93, p[1] + .1, p[2] * .93) if abs(p[0]) > .5 or p[2] > 0 else p + V(0, .03, .14); put([tuple(inn(p) for p in t) for t in T], U, lambda m: m + V(m[0], 0, m[2]) * 2, True, .3)
        bind(rig.skirt); ranger.leg(s, False); ranger.arm(s, False, .1); flap(s); bind(rig.skirt)


def flap(s):
    """The stiff shoulder of the vest over the sleeve."""
    if H.L == 2: return
    K = '.L' if s > 0 else '.R'; bind(rig.shoulder(K, .35)); Q = np.linspace(-.25, math.pi + .25, pick(8, 4)); R = lambda x, r, y: [V((x + .12 * math.sin(q)) * s, y + r * math.sin(q), 1.12 * r * math.cos(q)) for q in Q]; c = V(1.5 * s, 7.7, 0)
    a, b = R(1.9, 1.02, 7.75), R(2.58, 1.18, 7.6); grid([a, b], lambda u, v: cell('flap', 1 - v, tri(u * 2)), c, smooth=False)
    if H.L == 0: grid([b, [p * V(.985, .985, .9) for p in b]], lambda u, v: cell('leather', tri(u * 4), v), V(5 * s, 7.6, 0), smooth=False, dark=.2)


# ---------------------------------------------------------------- belt, buckle, pouch
def belt():
    H.part('Belt'); bind(rig.torso)
    if H.L == 2: return
    mid = lambda m: V(0, m[1], 0); f = lambda a, y: trunk(a, y + .26 * math.sin(math.radians(a)) ** 2 + (.06 * math.cos(math.radians(a)) ** 2 if abs(a) > 90 else 0), .13); round_(f, (5.64, 5.12), 'torsoF', 'torsoB', all_round(pick(16, 8)), mid)
    if H.L == 0:
        for y in (5.64, 5.12): grid([[f(a, y) for a in all_round(16)], [f(a, y) * V(.93, 1, .92) for a in all_round(16)]], lambda u, v: cell('leather', tri(u * 6), v), V(0, 5.5, 0), dark=.2)
        c = V(-.03, 5.35, 1.84); k = [c + V(a * .5, b * .37, 0) for a, b in ((-1, 1), (1, 1), (1, -1), (-1, -1))]; put([(k[0], k[1], k[2]), (k[0], k[2], k[3])], [[seen('torsoF', k[i]) for i in t] for t in ((0, 1, 2), (0, 2, 3))], V(0, 5.35, 0), False); grid([k + k[:1], [p - V(0, 0, .2) for p in k + k[:1]]], lambda u, v: cell('steel', u, v), c - V(0, 0, .1), smooth=False)
    ranger.pouch(wide(62, 4.72, .42), V(1.12, 1.3, .7))


# ---------------------------------------------------------------- head, hair
def head(): H.head(True)
def hair():
    paladin.hair(False, braids, 101)
    if H.L == 2: return
    paladin.plait(11.0, False)
    # the braids are tied behind: their end hangs over the hair
    if H.L == 0: R = [(11.1, .26, 2.62), (10.86, .27, 2.72), (10.6, .2, 2.7), (10.1, .5, 2.72), (9.5, .56, 2.78), (8.95, .34, 2.8), (8.45, .03, 2.76)]; bind(paladin.follow); laid([[V(-w, y, -z + .2), V(-w * .4, y, -z - w * .3), V(w * .4, y, -z - w * .3), V(w, y, -z + .2)] for y, w, z in R], 'hairB', lambda m: V(m[0] * .5, m[1], 0), False)


def braids():
    curl = paladin.curl; bind(paladin.follow)
    for s in (1, -1):
        M = lambda x, y, z: V(x * s, y, z)
        # a lock before the ear, and the braid that begins under it and lies on the vest
        curl(pick([M(2.0, 11.3, 1.12), M(2.12, 10.3, 1.12), M(2.05, 9.6, 1.4), M(1.95, 8.9, 1.72), M(1.92, 8.3, 1.86), M(2.02, 7.95, 1.8)], [M(2.02, 11.3, 1.1), M(2.0, 8.7, 1.7)]), pick((.5, .6, .56, .46, .28, .03), (.72, .3)))
        k = pick(12, 3); Y = np.linspace(9.0, 6.45, k); rows = []
        for i, y in enumerate(Y):
            w = ((.2, .29)[i % 2] if y > 7.6 else .15 if y > 7.35 else .25 if y > 6.6 else .03) if H.L == 0 else (.3, .27, .04)[i]; p = M(1.72 + .03 * (9 - y), y, float(np.interp(y, (6.4, 7.4, 8.3, 9.0), (1.86, 1.98, 1.92, 1.7)))); rows.append([p - V(w, 0, .06), p + V(0, 0, w * .75), p + V(w, 0, -.06)] + ([p - V(0, 0, .16), p - V(w, 0, .06)] if H.L == 0 else []))
        grid(rows, lambda u, v: cell('braid', .04 + .92 * (tri(u * 2) if H.L == 0 and u > .5 else u * (2 if H.L == 0 else 1)), v), lambda m: V(1.75 * s, m[1], 1.75), smooth=False)
        # long waves that fall outside, behind the shoulders
        W = [([M(2.1, 10.3, -1.1), M(2.6, 9.6, -1.25), M(2.85, 9.0, -1.4), M(3.2, 8.5, -1.6), M(3.45, 8.0, -1.65), M(3.9, 7.7, -1.6), M(4.15, 8.0, -1.5)], (.7, 1.0, 1.15, 1.0, .7, .34, .03)), ([M(2.0, 9.6, -1.5), M(2.55, 8.8, -1.75), M(2.7, 8.1, -1.95), M(3.05, 7.4, -2.0), M(3.1, 6.8, -2.0), M(3.4, 6.4, -1.9)], (.8, 1.25, 1.3, 1.0, .6, .03))] if H.L == 0 else [([M(2.1, 10.2, -1.1), M(2.9, 8.8, -1.55), M(3.8, 7.5, -1.6)], (.9, 1.5, .05))]
        for P, w in W: curl(P, w)


if __name__ == '__main__':
    if len(sys.argv) > 1: painted(sys.argv[1])
    H.OUT = OUT; H.save(flat.build((body, belt, head, hair)))
