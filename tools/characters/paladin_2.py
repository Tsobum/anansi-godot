# The second paladin: white plate with golden scrolls and red lines, a heart of blue crystal on the breast, fur collar, engraved hip plates, white tabards before and behind, long white hair in waves. Parts: Body, Shoulders, Skirt, Collar, Belt, Head, Hair; levels near, raid, far.
#   python3 tools/characters/paladin_2.py PICTURE     PICTURE: front and back drawn on template/hero_template.png; writes assets/characters/paladin_2.png and paladin_2.glb
#   python3 tools/characters/paladin_2.py             only the model
# She wears the forest ranger's legs, arms and shoulder plates, the second assassin's shin plates and the second fighter's hair in her own paint.
import os, sys, math
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rig, paint, flat, plate_hero as H, paladin, forest_ranger as ranger, assassin_2, fighter_2
from rig import V
from plate_hero import put, grid, bind, pick, cell, tube
from flat import seen, round_, laid, el, tri, all_round
from thief import spread
OUT = os.path.dirname(os.path.abspath(__file__)) + '/../../assets/characters/paladin_2'
P = lambda x, y, top=820: (120 + x / 1.6, top + y / 1.6)     # corners measured on cuts that start at 120, 820 (or 180) and are enlarged 1.6 times
Q = lambda p, a, b, c, d, wh, top=820: (p, tuple(P(*q, top) for q in (a, b, c, d)), wh)
FLAT = {
    'torsoF': ('f', (400, 730, 890, 1185), (330, 306)), 'torsoB': ('b', (358, 730, 848, 1185), (330, 306)), 'padF': ('f', (256, 690, 486, 886), (170, 145)), 'padB': ('b', (214, 690, 444, 886), (170, 145)),
    'tabF': ('f', (560, 1150, 730, 1434), (128, 214)), 'tabB': ('b', (518, 1130, 688, 1434), (128, 229)), 'hairF': ('f', (335, 180, 955, 735), (330, 295)), 'hairB': ('b', (293, 180, 913, 735), (330, 295)),
}
CUT = {
    'lame': Q('f', (242, 58), (365, 98), (348, 140), (224, 98), (112, 36)), 'sleeve': Q('f', (222, 175), (370, 195), (355, 275), (205, 245), (120, 72)), 'vambrace': Q('f', (158, 262), (244, 322), (196, 485), (118, 485), (88, 144)), 'cuff': Q('f', (125, 440), (205, 440), (198, 492), (112, 492), (72, 48)),
    'wrap': Q('f', (265, 335), (365, 360), (298, 505), (215, 490), (72, 112)), 'glove': Q('f', (264, 396), (330, 412), (318, 440), (258, 428), (64, 40)), 'pants': Q('b', (405, 770), (560, 750), (560, 850), (412, 842), (130, 76)), 'bootcuff': Q('b', (408, 925), (662, 938), (650, 1000), (410, 1000), (144, 48)),
    'boot': Q('b', (412, 1005), (645, 1005), (642, 1232), (422, 1232), (120, 112)), 'shin': Q('f', (482, 958), (688, 952), (688, 1130), (484, 1108), (124, 116)), 'knee': Q('f', (480, 802), (680, 802), (680, 980), (480, 980), (124, 112)), 'foot': Q('f', (470, 1155), (690, 1160), (660, 1235), (446, 1235), (140, 60)),
    'hip': Q('f', (506, 402), (640, 455), (592, 558), (380, 645), (150, 140)), 'hip2': Q('f', (396, 656), (520, 612), (492, 700), (364, 780), (140, 100)), 'flap': Q('f', (540, 600), (656, 600), (660, 712), (540, 690), (72, 72)),
    'belt': Q('b', (600, 432), (955, 432), (955, 512), (600, 512), (150, 36)), 'strands': Q('b', (850, 520), (990, 520), (1010, 800), (870, 800), (112, 180), 180), 'cloth': Q('b', (790, 540), (850, 540), (850, 800), (770, 800), (48, 72)), 'under': Q('f', (680, 640), (704, 640), (704, 800), (680, 800), (32, 72)),
}
MADE = {'face': (400, 347), 'skin': (96, 64), 'gold': (32, 16), 'steel': (32, 16), 'neck': (32, 32), 'gem': (32, 32), 'fur': (210, 72)}
flat.setup(FLAT, CUT, MADE, {'torsoF': (V(0, 7, 0), V(.92, 1, 1)), 'torsoB': (V(0, 7, 0), V(.92, 1, 1)), 'hairF': (V(0, 11.8, 0), V(.92, .96, 1)), 'hairB': (V(0, 11.8, 0), V(.92, .96, 1))}, (), {'hair': 'strands'})

# the end of the hair round the head: angle (0 in front, 90 her left), height; the hair in the two pictures without brow and ear
ENDS = [(-180, 9.4), (-160, 9.32), (-140, 9.25), (-122, 8.8), (-106, 9.1), (-94, 9.6), (-86, 11.0), (-70, 11.0), (-56, 10.85), (-46, 11.0), (-37, 11.3), (-29, 11.1), (-19, 11.95), (-11, 11.1), (0, 12.05), (8, 12.2), (15, 12.6), (24, 12.0), (34, 11.7), (44, 11.4), (56, 11.1), (70, 11.05), (86, 11.05), (94, 11.0), (101, 9.7), (110, 9.0), (126, 8.8), (143, 9.25), (162, 9.42), (180, 9.4)]
LOCKS = {'f': [(380, 690), (350, 500), (430, 270), (520, 150), (640, 90), (720, 35), (850, 15), (960, 60), (1080, 100), (1190, 190), (1260, 320), (1290, 430), (1250, 520), (1170, 550), (1110, 490), (1030, 420), (945, 325), (930, 330), (870, 440), (780, 550), (850, 400), (650, 545), (715, 440), (560, 560), (535, 640), (575, 725), (480, 690)],
    'b': [(310, 560), (335, 440), (370, 270), (450, 150), (560, 90), (680, 45), (780, 15), (900, 45), (1040, 110), (1130, 210), (1190, 350), (1215, 430), (1250, 520), (1265, 640), (1230, 780), (1100, 810), (800, 815), (520, 815), (490, 740), (440, 610), (420, 560)]}


# ---------------------------------------------------------------- paint
def pelt(rs):
    """Fur, 210 x 72."""
    from PIL import Image, ImageDraw
    q = Image.new('RGB', (630, 216), (216, 210, 216)); d = ImageDraw.Draw(q)     # fur: tufts, the lower ones first, darker towards the rims
    for y_ in range(200, -30, -9):
        for x_ in range(-10, 640, 13): u, v = x_ + rs.randint(-6, 7), y_ + rs.randint(-5, 6); e = rs.randint(-9, 10); l = 252 - 50 * abs(v / 216 - .42) - rs.randint(0, 26); c = (int(l), int(l - 5), int(l)); d.polygon([(u - 9, v), (u + 9, v), (u + 5 + e, v + 24), (u + e, v + 40)], fill=c); d.line([(u - 9, v + 6), (u + e, v + 40), (u + 9, v + 6)], fill=tuple(int(k * .8) for k in c), width=2)
    return q.resize((210, 72), Image.LANCZOS)


def painted(path):
    from PIL import Image, ImageDraw, ImageFilter
    pic = flat.pictures(path); im = Image.fromarray; rs = np.random.RandomState(4); cut = flat.straight(pic, CUT); blur = lambda q, r: np.array(im(np.clip(q, 0, 255).astype('uint8')).filter(ImageFilter.GaussianBlur(r))).astype(float); y, x = np.mgrid[0:1664, 0:1248]
    for k, (p, b, wh) in FLAT.items():
        a = pic[p][1].copy(); m = flat.MID[p]
        if k in ('torsoF', 'torsoB'):     # the hip plates and the fur are parts of their own: the breastplate's sides go on down, the back up
            y0 = 1040; w = 205 if p == 'f' else 175
            for sg in (1, -1): e = m + sg * w; c = (x - e) * sg > 0; f = c & (y > y0); a[f] = a[y0 - 1 - ((y[f] - y0) % 24), (e - sg * (((x[f] - e) * sg) % 30)).astype(int)]
            if p == 'b': f = (y < 850) & (abs(x - m) < 215); a[f] = np.clip(np.array((236, 230, 222)) - 18 * (np.abs(x[f] - m) / 215)[:, None] ** 2, 0, 255)
        if k in ('hairF', 'hairB'):     # only the hair, spread over brow, ears and neck, with equal light on both sides, so that front and back meet
            h = Image.new('L', (1248, 1664)); ImageDraw.Draw(h).polygon([P(*q, 180) for q in LOCKS[p]], fill=255); a = spread(pic[p][0].copy(), h.filter(ImageFilter.MinFilter(19)), b); q = a[b[1]:b[3], b[0]:b[2]].astype(float); c = blur(q, 38); w = np.clip((np.abs(np.linspace(-1, 1, q.shape[1])) - .5) / .35, 0, 1)[None, :, None]; a[b[1]:b[3], b[0]:b[2]] = np.clip((q + (np.array((228, 223, 228)) - c) * w) * .93, 0, 255)
        cut[k] = im(a).crop(b).resize(wh, Image.LANCZOS)
    a = np.array(cut['strands']).astype(float); cut['strands'] = im(np.clip(np.array((228, 222, 222)) + (a - np.median(a, (0, 1))) * 1.2, 60, 246).astype('uint8'))
    cut['fur'] = pelt(rs)
    u = np.abs(np.linspace(-1, 1, 96))[None, :, None]; q = blur(rs.rand(64, 96) * 255, 6); cut['skin'] = im(np.clip(np.array([252, 226, 204]) * (1 - u ** 2) + np.array([238, 192, 168]) * u ** 2 + (q - q.mean())[:, :, None] * .5, 0, 255).astype('uint8'))
    v = np.linspace(-1, 1, 16)[:, None, None]; bar = lambda c: im(np.clip(np.array(c) - 60 * np.abs(v + .15) + 14 * rs.rand(1, 4, 1).repeat(8, 1), 0, 255).astype('uint8')); cut['steel'] = bar([206, 204, 206]); cut['gold'] = bar([206, 174, 116])
    n = np.zeros((32, 32, 3)) + (214, 208, 208); n[:9] = (164, 48, 48); n[9:12] = (92, 52, 40); n[12:17] = (198, 164, 100); cut['neck'] = im(np.clip(n + 8 * rs.rand(32, 32, 1), 0, 255).astype('uint8')); t = np.linspace(0, 1, 32); cut['gem'] = im(np.clip(np.array((70, 134, 200)) * (1 - t)[:, None, None] + np.array((222, 242, 255)) * t[:, None, None] + np.zeros((32, 32, 1)), 0, 255).astype('uint8'))     # from deep blue to light
    cut['face'] = paint.face(*MADE['face'], rs, **{**paint.WOMAN, 'hair': (150, 140, 138)}); flat.sheet(cut, OUT + '.png')


# ---------------------------------------------------------------- body: breastplate with its crystals; legs with winged knees, arms
trunk = ranger.trunk
def stone(shape, c, z, high, way=1, name='torsoF'):
    """A cut stone that stands out: its outline in dots from its middle c (dots in the picture)."""
    mid = flat.MID['f' if way > 0 else 'b']; p3 = lambda x, y, d: V((x - mid) / flat.DOT * way, (flat.FEET - y) / flat.DOT, (z + d) * way); k = [p3(c[0] + a, c[1] + b, 0) for a, b in shape]; i_ = [p3(c[0] + a * .5, c[1] + b * .5, high) for a, b in shape]; n = len(k); T, U = [], []; s = lambda q: seen(name, q)
    for i in range(n): j = (i + 1) % n; T += [(k[i], k[j], i_[j]), (k[i], i_[j], i_[i]), (i_[i], i_[j], p3(*c, high))]; U += [tuple(s(q) for q in t) for t in T[-3:]]
    put(T, U, p3(*c, -2), False)
HEART = [(0, -26), (20, -39), (42, -35), (51, -12), (38, 12), (0, 46), (-38, 12), (-51, -12), (-42, -35), (-20, -39)]


def wings(s, wing='steel', buckle='steel'):
    """Wings at the knee, buckles on the shin."""
    if H.L: return
    K = '.L' if s > 0 else '.R'; bind(lambda q: {'Calf' + K: .55, 'Thigh' + K: .45}); M = lambda x, y, z: V((1.6 + x) * s, y, z); k = [M(.95, 2.72, .5), M(1.32, 2.86, .2), M(1.2, 2.36, .3), M(1.3, 1.92, .2), M(.95, 2.0, .5)]
    for z in (-1, 1): put([(k[0], k[1], k[2]), (k[0], k[2], k[4]), (k[2], k[3], k[4])], [[cell(wing, .3, .2), cell(wing, .8, .4), cell(wing, .5, .5)]] * 3, M(1.1, 2.4, .3 - z), False, .1 * (z < 0))
    bind(rig.leg(K))
    for y in (1.78, 1.12): H.box(M(1.02, y, .3), V(.16, .2, .3), np.eye(3), buckle, buckle)


def body():
    H.part('Body'); bind(rig.torso); mid = lambda m: V(0, m[1], 0); A = all_round(pick(16, 8, 4)); round_(lambda a, y: trunk(a, y, .05 if y > 5.7 else 0), pick((8.8, 8.2, 7.4, 6.5, 5.7, 4.95), (8.8, 7.8, 6.3, 4.95), (8.7, 4.95)), 'torsoF', 'torsoB', A, mid)
    N_ = all_round(pick(12, 6, 4)); grid([[el(a, r, r * .94, y) for a in N_] for y, r in ((9.3, 1.24), (8.5, 1.45))], lambda u, v: cell('skin', tri(u * 3), v), mid)
    if H.L == 0: stone(HEART, (644, 945), 1.86, .2)
    if H.L == 0: stone([(0, -37), (17, 0), (0, 32), (-17, 0)], (603, 876), 1.76, .12, -1, 'torsoB')
    bind(rig.skirt); grid([[el(a, rx, rz, y, 2.3) for a in N_] for y, rx, rz in pick(((5.1, 1.98, 1.5), (4.3, 2.3, 1.5), (3.8, 2.1, 1.0), (3.62, 1.4, .4)), ((5.1, 1.98, 1.5), (4.2, 2.3, 1.45), (3.65, 1.6, .6)), ((5.0, 1.98, 1.5), (3.7, 2.0, 1.0)))], lambda u, v: cell('under', tri(u * 6), v), lambda m: V(0, m[1] + .5, 0))
    for s in (1, -1):
        ranger.leg(s); ranger.arm(s); assassin_2.shin(s, 0)
        wings(s)


# ---------------------------------------------------------------- shoulder plates with a golden rim that rises to a point
def shoulders():
    ranger.shoulders(((-1.8, -2.05), (7.8, 7.52, 7.86), (-2.87, 8.96)), 2)
    if H.L < 2: [fighter_2.collar(s, 'gold', .5) for s in (1, -1)]


# ---------------------------------------------------------------- hip plates, tabards
wide = fighter_2.wide
def hip_plate(name, a0, a1, top, low, dip, o, rise=0.0):     # its drawn half goes once to the front and once to the back
    T = pick((0, .14, .32, .5, .68, .86, 1), (0, .3, .7, 1), (0, .5, 1)); mid = lambda m: V(0, m[1] + .3, 0)
    for s in (1, -1):
        g = lambda y, d, q, off: [wide(s * (a0 - q + (180 - 2 * a0 + 2 * q) * t), y - d * math.sin(math.pi * t), off) for t in T]
        R = [g(top, -rise, 0, o), g((top + low) / 2 + .1, dip * .4 - rise * .4, a1 * .5, o + .16), g(low, dip, a1, o + .22)] if H.L == 0 else [g(top, -rise, 0, o), g(low, dip, a1, o + .22)]
        f = lambda u, v: cell(name, abs(2 * T[min(round(u * (len(T) - 1)), len(T) - 1)] - 1), v); grid(R, f, mid, smooth=False)
        if H.L == 0: grid([R[-1], [p * V(.94, 1, .94) for p in R[-1]]], lambda u, v: cell('gold', tri(u * 4), v), V(0, 9, 0), smooth=False, dark=.2); grid([R[0], [p * V(.9, 1, .9) for p in R[0]]], lambda u, v: cell('gold', tri(u * 4), v), V(0, 2, 0), smooth=False)


def skirt():
    H.part('Skirt'); mid = lambda m: V(0, m[1] + .3, 0); bind(rig.skirt)
    if H.L < 2: hip_plate('hip2', 44, 5, 4.45, 3.5, .5, .1)
    hip_plate('hip', 42, 2, 5.2, pick(4.3, 4.3, 3.8), .42, .24, .42)
    if H.L == 0:
        for a in (33, -33, 147, -147): s = 1 if abs(a) < 90 else -1; grid([[wide(a + d, y, o) for d in (-11, 11)] for y, o in ((4.6, .02), (3.62, .06))], lambda u, v, a=a: cell('flap', u if a in (-33, 147) else 1 - u, v), mid, smooth=False)
    for z, b, name in ((1, 'ClothFront', 'tabF'), (-1, 'ClothBack', 'tabB')):
        bind(rig.cloth(b)); W = pick((-1, -.58, -.56, 0, .56, .58, 1), (-1, -.57, 0, .57, 1), (-1, 0, 1)); hem = lambda u: 2.3 + (.6 * (1 - abs(u)) if abs(u) > .57 else 0) if abs(u) > .57 else 1.7 + .78 * abs(u)
        def pt(u, t): h = hem(u); y = 4.85 + (h - 4.85) * t; return V(.84 * u, y, z * (1.8 + .27 * (5.0 - y) - .12 * abs(u) + (.05 * math.cos(u * 6) * t if H.L == 0 else 0) - (.05 if abs(u) > .57 else 0)))
        R = [[pt(u, t) for u in W] for t in pick((0, .33, .66, 1), (0, 1), (0, 1))]; laid(R, None, lambda m: m - V(0, 0, 2 * z), H.L == 0, uv=lambda q: seen(name, V(q[0], q[1], 0)))
        if H.L == 0: laid([[p - V(0, 0, .1 * z) for p in r] for r in R], None, lambda m: m + V(0, 0, 2 * z), uv=lambda q: cell('cloth', .5 + .4 * q[0], .5), dark=.3)


# ---------------------------------------------------------------- fur collar, open in front; collar with a red edge; belt
def collar():
    H.part('Collar'); bind(lambda q: (lambda t, k: {'Chest': 1 - .5 * t, 'Shoulder' + k: .5 * t})(rig.ramp(abs(q[0]), 1.6, 3.0), '.L' if q[0] > 0 else '.R')); n = pick(20, 8, 4); A = np.linspace(26, 334, n + 1)
    def fur(a, r):
        d = min(a, 360 - a); y = lambda *v: float(np.interp(d, (26, 60, 100, 140, 180), v)); j = .12 * (1 if round((a - 26) / 308 * n) % 2 else -1) if H.L == 0 else 0
        if d < 27: return V(math.copysign(.95, 180 - a), 8.62 - .1 * r, 1.72 + .1 * (r == 2))     # its ends run together
        return el(a, *((1.25, 1.2), (1.95, 1.85), (2.45, 2.25), (2.2, 2.1))[r], (y(8.7, 9.0, 9.2, 9.2, 9.2), y(8.95, 9.3, 9.42, 9.4, 9.35) + j, y(8.6, 8.8, 8.85, 8.75, 8.7), y(8.12, 8.2, 8.3, 8.1, 7.95) + j)[r])
    R = [[fur(a, r) for a in A] for r in pick((0, 1, 2, 3), (1, 2, 3), (1, 3))]; m_ = lambda m: V(m[0] * .72, m[1] * .3 + 8.6 * .7, m[2] * .72); grid(R, lambda u, v: cell('fur', .1 + .8 * u, v), m_)
    if H.L == 2: return
    if H.L == 0:
        grid([[p for p in R[3]], [p * V(.84, 1, .84) for p in R[3]]], lambda u, v: cell('fur', .1 + .8 * u, .95), V(0, 12, 0), dark=.3)
    bind(rig.only('Chest')); B = np.linspace(20, 340, pick(13, 7)); grid([[el(a, r, r * .96, y - .35 * max(0, 1 - min(a, 360 - a) / 60)) for a in B] for y, r in ((9.36, 1.42), (8.5, 1.62))], lambda u, v: cell('neck', tri(u * 3), v), lambda m: V(0, m[1], 0))
    if H.L == 0: stone([(0, -26), (20, -4), (0, 24), (-20, -4)], (645, 810), 1.62, .14)


def belt():
    H.part('Belt'); bind(rig.torso); mid = lambda m: V(0, m[1], 0)
    if H.L == 2: return
    A = all_round(pick(16, 8)); y = lambda a, d: 5.0 + .12 * abs(a) / 180 + d; f = lambda a, d, o=0.0: wide(a, y(a, d), .17 + o); grid([[f(a, .3) for a in A], [f(a, -.3) for a in A]], lambda u, v: cell('belt', tri(round(u * (len(A) - 1)) * .5), v), mid)
    if H.L == 0:
        for d in (.3, -.3): grid([[f(a, d) for a in A], [f(a, d) * V(.92, 1, .9) for a in A]], lambda u, v: cell('gold', tri(u * 6), v), V(0, 5, 0), dark=.1)


# ---------------------------------------------------------------- head, hair
def head():
    H.head(True)
    if H.L == 0: bind(rig.only('Head')); c = V(2.12, 9.72, .02); tube([c + V(.02 * math.sin(q), .17 * math.cos(q), .15 * math.sin(q)) for q in np.linspace(.3, 2 * math.pi + .1, 7)], [.05] * 7, 3, 'steel', 1, False)     # her earring


def hair():
    fighter_2.short(ENDS, [-180, -140, -106, -94, -86, -56, -46, -29, -19, -11, 0, 15, 34, 56, 94, 101, 126, 180], [-180, -106, -94, -86, -46, -11, 15, 56, 96, 126, 180])
    # waves behind the shoulders, down to the hips; the tips at their sides turn up
    def follow(q): t = rig.ramp(9.6 - q[1], 0, 1.8); return {'Head': 1 - .85 * t, 'Chest': .65 * t, 'Tail': .2 * t}
    bind(follow); Y = (11.0, 10.2, 9.5, 8.8, 8.2, 7.5, 6.9, 6.3, 5.9); keep = pick((0, 2, 3, 4, 5, 6, 7, 8), (0, 3, 5, 8), (0, 5, 8)); W = pick((0, .14, .5, .86, 1), (0, .5, 1), (0, 1)); wave = lambda y: .13 * math.sin(y * 3.1) if H.L == 0 else 0
    out = lambda i: (2.5, 2.95, 2.9, 3.6, 3.35, 4.05, 3.6, 4.1, 3.1)[i]; in_ = lambda i: (1.3, 1.6, 1.75, 1.75, 1.7, 1.75, 1.85, 2.0, 2.45)[i]; up = lambda i: (0, 0, 0, .3, 0, .35, 0, .4, 0)[i]; deep = lambda i: (.75, 1.35, 1.85, 2.3, 2.45, 2.5, 2.5, 2.45, 2.4)[i]
    for s in (1, -1):
        def at_(i, w, side): x = in_(i) + (out(i) - in_(i)) * w + wave(Y[i]) * (w < 1); return V(x * s, Y[i] + up(i) * (w == 1) - (.25 * math.cos(w * 9) if i == 8 else 0), -deep(i) + .75 * w ** 2 * (i < 4) + .3 * w ** 2 - side * .3 * math.sin(math.pi * w) ** .7)
        for side in (1, -1):
            if side < 0 and H.L == 2: continue
            grid([[at_(i, w, side) for w in W] for i in keep], lambda u, v: cell('hairB', (.5 - s * (.02 + .38 * u)), .24 + .7 * v), lambda m: m + V(0, 0, 2.0 * side), True, 0 if side > 0 else .12)
    if H.L == 2: return
    bind(rig.only('Head')); mid = V(0, 11.5, 0)
    if H.L == 0:
        paladin.curl([V(.75, 13.95, 1.0), V(.1, 14.1, 1.35), V(-.6, 13.75, 1.75), V(-.85, 13.1, 2.25), V(-.5, 12.6, 2.6), V(.1, 12.35, 2.72)], (.5, .75, .7, .6, .4, .03)); paladin.curl([V(-1.9, 12.7, 1.2), V(-2.6, 11.95, 1.15), V(-3.15, 11.8, 1.0), V(-3.6, 12.2, .85)], (1.0, .9, .5, .06))     # the lock over her brow, the one that stands off
        for i in (0, 1): p, q = [V((120 + a / 1.6 - 645) / flat.DOT, (flat.FEET - 180 - b / 1.6) / flat.DOT, z) for a, b, z in ((1200 + 18 * i, 396 + 28 * i, 1.24 - .18 * i), (1135 + 24 * i, 472 + 40 * i, 1.78 - .16 * i))]; tube([p, q], [.05, .05], 3, 'steel', 1, True)     # hair pins
    paladin.curl(pick([V(-2.0, 11.6, 1.25), V(-2.2, 10.9, 1.3), V(-2.2, 10.2, 1.4), V(-2.0, 9.6, 1.65), V(-1.6, 9.3, 1.95)], [V(-2.02, 11.5, 1.25), V(-2.15, 10.2, 1.35), V(-1.7, 9.3, 1.8)]), pick((1.0, 1.2, 1.1, .7, .04), (1.1, 1.1, .05)))     # the lock before her right ear
    paladin.ears((1,))


if __name__ == '__main__':
    if len(sys.argv) > 1: painted(sys.argv[1])
    H.OUT = OUT; H.save(flat.build((body, shoulders, skirt, collar, belt, head, hair)))
