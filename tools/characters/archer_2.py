# The second archer: green plate with golden edges over mail, long green cloak that lies over her shoulders, with its hood down, golden clasps, breast ornament and lily, pouch and lantern at the belt, short dark hair with two long locks. Her small quiver is a model of its own (headgear.py). Parts: Body, Shoulders, Skirt, Cape, Mantle, Belt, Head, Hair; levels near, raid, far.
#   python3 tools/characters/archer_2.py PICTURE     PICTURE: front and back drawn on template/hero_template.png; writes assets/characters/archer_2.png and archer_2.glb
#   python3 tools/characters/archer_2.py             only the model
# She wears the forest ranger's legs and arms, the archer's cloak, the second fighter's hair and elbow plates and the second paladin's hip plates in her own paint. The picture doesn't show the cloak from behind: its paint is made here, with the lily of the drawn hood.
import os, sys, math
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rig, paint, flat, plate_hero as H, paladin, forest_ranger as ranger, assassin_2, fighter_2, archer, paladin_2
from rig import V
from plate_hero import put, grid, bind, pick, cell, tube
from flat import seen, round_, laid, el, tri, all_round
from paladin_2 import P, Q, stone
from thief import spread
OUT = os.path.dirname(os.path.abspath(__file__)) + '/../../assets/characters/archer_2'
FLAT = {
    'torsoF': ('f', (405, 740, 885, 1130), (320, 260)), 'torsoB': ('b', (363, 740, 843, 1130), (200, 162)), 'hoodB': ('b', (350, 680, 856, 936), (300, 152)), 'tab': ('f', (540, 1125, 750, 1422), (160, 226)),
    'hairF': ('f', (335, 180, 955, 735), (300, 268)), 'hairB': ('b', (293, 180, 913, 735), (300, 268)),
}
CUT = {
    'lame': Q('b', (215, 22), (340, 62), (318, 98), (188, 66), (104, 36)), 'sleeve': Q('f', (285, 145), (440, 192), (425, 250), (270, 205), (112, 64)), 'vambrace': Q('f', (160, 255), (272, 312), (205, 492), (118, 485), (88, 144)), 'cuff': Q('f', (105, 505), (195, 505), (165, 592), (88, 578), (72, 64)), 'cop': Q('f', (176, 192), (238, 196), (232, 226), (168, 222), (88, 56)),
    'wrap': Q('b', (190, 300), (300, 325), (225, 520), (140, 495), (72, 120)), 'glove': Q('f', (215, 535), (272, 560), (266, 610), (200, 600), (64, 48)), 'pants': Q('b', (405, 785), (600, 805), (600, 850), (412, 840), (130, 48)), 'bootcuff': Q('b', (428, 880), (662, 880), (658, 1000), (436, 1000), (136, 64)),
    'boot': Q('b', (444, 1060), (628, 1060), (624, 1240), (456, 1240), (112, 104)), 'shin': Q('f', (502, 958), (685, 952), (674, 1122), (516, 1098), (116, 108)), 'knee': Q('f', (486, 804), (682, 804), (682, 988), (486, 988), (120, 112)), 'foot': Q('f', (480, 1142), (665, 1172), (654, 1226), (446, 1238), (136, 64)),
    'hip': Q('f', (1194, 412), (1068, 462), (1118, 592), (1264, 656), (128, 120)), 'hip2': Q('f', (1266, 668), (1152, 626), (1190, 700), (1280, 748), (112, 72)), 'mail': Q('f', (1030, 600), (1110, 600), (1110, 740), (1030, 740), (56, 96)), 'pouch': Q('f', (446, 442), (588, 474), (546, 682), (406, 656), (96, 124)),
    'leather': Q('f', (540, 395), (740, 428), (740, 452), (540, 420), (112, 24)), 'sling': Q('f', (880, 494), (1066, 528), (1066, 556), (872, 522), (128, 24)), 'lamp': Q('f', (656, 556), (714, 556), (714, 720), (656, 720), (48, 104)), 'strands': Q('b', (700, 470), (860, 470), (860, 680), (700, 680), (104, 128), 180),
}
MADE = {'face': (400, 347), 'skin': (96, 64), 'steel': (32, 16), 'gold': (32, 16), 'silver': (32, 16), 'cape': (260, 330), 'mantle': (260, 120)}     # steel: here the golden rims
flat.setup(FLAT, CUT, MADE, {'torsoF': (V(0, 7, 0), V(.92, 1, 1)), 'torsoB': (V(0, 7, 0), V(.92, 1, 1)), 'hairF': (V(0, 11.8, 0), V(.92, .96, 1)), 'hairB': (V(0, 11.8, 0), V(.92, .96, 1))}, (), {'hair': 'strands'})

# the end of the hair round the head: angle (0 in front, 90 her left), height; the hair in the two pictures without brow and ears
BACK = [(94, 11.0), (99, 10.3), (106, 10.1), (115, 10.4), (124, 9.85), (134, 10.1), (145, 9.65), (156, 9.9), (168, 9.5), (180, 9.25)]
ENDS = [(-a, y) for a, y in BACK[::-1]] + [(-80, 11.1), (-62, 10.9), (-50, 10.95), (-42, 11.15), (-36, 11.8), (-29, 11.45), (-20, 12.2), (-12, 11.35), (-5, 11.3), (1, 11.5), (7, 11.9), (17, 12.8), (26, 12.1), (34, 11.7), (42, 11.35), (52, 10.95), (64, 10.9), (80, 11.1)] + BACK
LOCKS = {'f': [(385, 600), (415, 430), (450, 290), (530, 150), (640, 60), (760, 10), (870, 2), (960, 35), (1060, 50), (1170, 160), (1240, 290), (1280, 400), (1320, 560), (1240, 620), (1225, 540), (1180, 512), (1165, 560), (1120, 600), (1105, 470), (1060, 430), (975, 310), (960, 280), (945, 330), (845, 480), (770, 510), (755, 475), (750, 400), (690, 400), (645, 475), (640, 410), (570, 480), (570, 590), (540, 590), (525, 540), (490, 515), (460, 560), (450, 640)],
    'b': [(330, 560), (340, 430), (380, 270), (450, 150), (560, 50), (650, 45), (780, 5), (920, 30), (1040, 110), (1130, 210), (1190, 380), (1215, 560), (1140, 570), (1085, 670), (1000, 720), (770, 820), (560, 740), (450, 680), (380, 660)]}


# ---------------------------------------------------------------- paint
def painted(path):
    from PIL import Image, ImageDraw, ImageFilter
    pic = flat.pictures(path); im = Image.fromarray; rs = np.random.RandomState(4); cut = flat.straight(pic, CUT); blur = lambda q, r: np.array(im(np.clip(q, 0, 255).astype('uint8')).filter(ImageFilter.GaussianBlur(r))).astype(float)
    def area(points): h = Image.new('L', (1248, 1664)); ImageDraw.Draw(h).polygon(points, fill=255); return np.array(h) > 0
    for k, (p, b, wh) in FLAT.items():
        a = pic[p][1].copy(); m = flat.MID[p]; both = lambda x0, x1, y0, y1: a.__setitem__((slice(y0, y1), slice(x0, x1)), a[y0:y1, 2 * m - x1:2 * m - x0][:, ::-1].copy())     # as on the other side
        if k == 'torsoF':     # pouch, quiver and hip plate are parts of their own; the cloak's edges too
            a[1030:1130, 405:455] = a[1030:1130, 455:505][:, ::-1]; both(785, 885, 1030, 1130); a = flat.plain(a, [[P(996, 428), P(1046, 428), P(1046, 484), P(996, 484)]])     # without the sign on the belt's end
        if k == 'tab': both(540, 645, 1125, 1422)     # the lantern hangs over this half
        if k == 'hoodB': q = a.astype(int); f = (q[:, :, 1] > q[:, :, 2] + 12) & (q.sum(2) > 130) & area([(x / 1.6 + 120, y / 1.6 + 180) for x, y in ((380, 880), (460, 805), (610, 850), (770, 885), (930, 850), (1080, 805), (1170, 880), (1080, 1000), (960, 1130), (870, 1190), (780, 1215), (690, 1190), (590, 1130), (470, 1000))]); a = spread(a, im(np.where(f, 255, 0).astype('uint8')).filter(ImageFilter.MinFilter(5)), b)
        if k in ('hairF', 'hairB'):     # only the hair, spread over brow, ears and neck, with equal light on both sides, so that front and back meet
            q = pic[p][1].astype(int); h = im(np.where(area([P(*q_, 180) for q_ in LOCKS[p]]) & (q[:, :, 2] >= q[:, :, 0] - 6) & (q.sum(2) < 600), 255, 0).astype('uint8')); a = spread(pic[p][0].copy(), h.filter(ImageFilter.MedianFilter(5)).filter(ImageFilter.MinFilter(7)), b); q = a[b[1]:b[3], b[0]:b[2]].astype(float); c = blur(q, 38); w = np.clip((np.abs(np.linspace(-1, 1, q.shape[1])) - .5) / .35, 0, 1)[None, :, None]; a[b[1]:b[3], b[0]:b[2]] = np.clip(q + (np.array((70, 70, 86)) - c) * w, 0, 255)
        cut[k] = im(a).crop(b).resize(wh, Image.LANCZOS)
    # the cloak: cloth, golden lines along its edges, the lily of the hood
    a = np.clip(archer.cloth(rs, (100, 122, 82)), 0, 255); w, h = MADE['cape']; gold = np.array((206, 184, 112)); g = Image.new('L', (w * 4, h * 4)); d = ImageDraw.Draw(g); e = 15 * 4
    for o in (0, 11 * 4): d.line([(e + o, 60), (e + o, h * 4 - e - o), (w * 4 - e - o, h * 4 - e - o), (w * 4 - e - o, 60)], fill=230 if o else 255, width=6)
    wave = lambda n, f: [f(t, 5.5 * 4 + 4.2 * 4 * math.sin(t * n * math.pi)) for t in np.linspace(0, 1, n * 8)]
    for l in (wave(26, lambda t, q: (e + q, 60 + (h * 4 - e - 60) * t)), wave(26, lambda t, q: (w * 4 - e - q, 60 + (h * 4 - e - 60) * t)), wave(22, lambda t, q: (e + (w * 4 - 2 * e) * t, h * 4 - e - q))): d.line(l, fill=225, width=5, joint='curve')
    x0, y0, x1, y1 = (*map(int, P(682, 358)), *map(int, P(866, 630))); q = pic['b'][0][y0:y1, x0:x1].astype(float); q = np.clip((q[:, :, 0] - q[:, :, 1] + 18) / 26, 0, 1); q[int(len(q) * .6):, np.abs(np.arange(q.shape[1]) - q.shape[1] / 2) > 27] = 0; q[int(len(q) * .9):, np.abs(np.arange(q.shape[1]) - q.shape[1] / 2) > 12] = 0; q = im((q * 255).astype('uint8')).filter(ImageFilter.MedianFilter(3)).resize((88 * 4, 128 * 4), Image.BICUBIC); g.paste(q, (w * 2 - 44 * 4, 138 * 4)); g = np.array(g.resize((w, h), Image.LANCZOS)).astype(float)[:, :, None] / 255
    sewn = lambda a, g: im(np.clip(a * (1 - .88 * g) + gold * np.clip(a.mean(2, keepdims=True) / 95, .7, 1.15) * .88 * g, 0, 255).astype('uint8')); cut['cape'] = sewn(a, g)
    # over the shoulders: the same cloth, lighter on top, with the line and the waves above its hem
    w, h = MADE['mantle']; a = np.clip(archer.cloth(np.random.RandomState(9), (104, 126, 84))[60:60 + h], 0, 255) * np.linspace(1.12, .92, h)[:, None, None]; a[-3:] *= .55; g = Image.new('L', (w * 4, h * 4)); d = ImageDraw.Draw(g); y = (h - 9) * 4; d.line([(0, y), (w * 4, y)], fill=255, width=7); d.line([(x, y - 30 + 18 * math.sin(x / 21)) for x in range(0, w * 4, 5)], fill=230, width=6, joint='curve'); d.line([(0, y - 60), (w * 4, y - 60)], fill=170, width=5); cut['mantle'] = sewn(a, np.array(g.resize((w, h), Image.LANCZOS)).astype(float)[:, :, None] / 255)
    u = np.abs(np.linspace(-1, 1, 96))[None, :, None]; q = blur(rs.rand(64, 96) * 255, 6); cut['skin'] = im(np.clip(np.array([252, 226, 204]) * (1 - u ** 2) + np.array([238, 192, 168]) * u ** 2 + (q - q.mean())[:, :, None] * .5, 0, 255).astype('uint8'))
    v = np.linspace(-1, 1, 16)[:, None, None]; bar = lambda c: im(np.clip(np.array(c) - 60 * np.abs(v + .15) + 14 * rs.rand(1, 4, 1).repeat(8, 1), 0, 255).astype('uint8')); cut['steel'] = cut['gold'] = bar([200, 168, 104]); cut['silver'] = bar([214, 216, 222])
    cut['face'] = paint.face(*MADE['face'], rs, **{**paint.WOMAN, 'hair': (58, 56, 70)}); flat.sheet(cut, OUT + '.png')


# ---------------------------------------------------------------- body: breastplate with its ornament over a tunic, mail collar; legs and arms
trunk = ranger.trunk
STAR = [(x / 1.6, y / 1.6) for x, y in ((0, -98), (24, -46), (86, -36), (56, 0), (66, 48), (28, 54), (0, 106), (-28, 54), (-66, 48), (-56, 0), (-86, -36), (-24, -46))]
def body():
    H.part('Body'); bind(rig.torso); mid = lambda m: V(0, m[1], 0); A = all_round(pick(16, 8, 4)); low = lambda a: 6.34 - .58 * max(0, 1 - abs(a) / 62) ** 1.2
    if H.L == 2: round_(lambda a, y: trunk(a, y, .05), (8.7, 4.9), 'torsoF', 'torsoB', A, mid)
    else:
        plate = lambda a, y: trunk(a, y or low(a), .1 + (.06 if not y else 0)); round_(plate, pick((8.8, 8.3, 7.4, 6.7, 0), (8.8, 7.9, 0)), 'torsoF', 'torsoB', A, mid); round_(lambda a, y: trunk(a, y, -.04), (6.5, 4.95), 'torsoF', 'torsoB', A, mid)
        if H.L == 0: grid([[plate(a, 0) for a in A], [trunk(a, low(a), -.04) for a in A]], lambda u, v: cell('steel', tri(u * 6), v), V(0, 9, 0), dark=.25); stone(STAR, P(838, 162), 1.98, .14)
    N_ = all_round(pick(12, 6, 4)); grid([[el(a, r, r * .94, y) for a in N_] for y, r in ((9.3, 1.24), (8.5, 1.45))], lambda u, v: cell('skin', tri(u * 3), v), mid)
    if H.L < 2: B = np.linspace(20, 340, pick(13, 7)); grid([[el(a, r, r * .96, y - .3 * max(0, 1 - min(a, 360 - a) / 60)) for a in B] for y, r in ((9.34, 1.42), (8.5, 1.64))], lambda u, v: cell('mail', tri(round(u * (len(B) - 1)) * 1.0), .62 * v), mid)
    for s in (1, -1): ranger.leg(s); ranger.arm(s); assassin_2.shin(s, 0); paladin_2.wings(s, 'lame', 'leather'); fighter_2.elbow(s)


def shoulders():
    if H.L < 2: ranger.shoulders(lames=2, plate=False)     # the cloak covers the plates above them


# ---------------------------------------------------------------- mail, hip plates, tabards
wide = assassin_2.wide
def skirt():
    H.part('Skirt'); mid = lambda m: V(0, m[1] + .3, 0); bind(rig.skirt); S = all_round(pick(16, 8, 5)); low = 3.1
    grid([[wide(a, y, -.1 - .08 * (5.2 - y)) for a in S] for y in pick((5.1, 4.1, low), (5.1, low), (5.1, low))], lambda u, v: cell('mail', tri(round(u * (len(S) - 1)) * 1.0), tri(v * 2)), mid)
    if H.L == 0: grid([[wide(a, low, -.26) for a in S], [wide(a, low, -.26) * V(.86, 1, .86) for a in S]], lambda u, v: cell('mail', tri(round(u * (len(S) - 1)) * 1.0), 1), V(0, 9, 0), dark=.45)
    if H.L < 2: paladin_2.hip_plate('hip2', 58, 4, 4.3, 3.5, .32, .1)
    paladin_2.hip_plate('hip', 54, 2, 5.15, pick(4.2, 4.2, 3.7), .4, .22, .2)
    for z, b in ((1, 'ClothFront'), (-1, 'ClothBack')):
        bind(rig.cloth(b)); U = pick((-1, -.5, 0, .5, 1), (-1, 0, 1), (-1, 0, 1)); Z = lambda y: 1.84 + .27 * (5.0 - y); low_ = lambda u: 1.84 + 1.0 * abs(u); pt = lambda u, y: V(1.03 * u, y or low_(u), z * (Z(y or low_(u)) - .12 * abs(u) + (.05 * math.cos(u * 6) * (5 - (y or 2.4)) / 3 if H.L == 0 else 0))); R = [[pt(u, y) for u in U] for y in pick((4.95, 4.1, 3.2, 0), (4.95, 0), (4.95, 0))]
        laid(R, None, lambda m: m - V(0, 0, 2 * z), H.L == 0, uv=lambda q: seen('tab', V(q[0] * z, q[1], 0)))
        if H.L == 0: laid([[p - V(0, 0, .1 * z) for p in r] for r in R], None, lambda m: m + V(0, 0, 2 * z), uv=lambda q: cell('sleeve', .5 + .4 * q[0], .5), dark=.35)


# ---------------------------------------------------------------- cloak: behind, over the shoulders, its hood down; clasps
ROWS = ((26, 1.5, 1.42, (8.85, 9.1, 9.35, 9.35, 9.3)), (26, 2.45, 1.95, (8.5, 9.0, 9.38, 9.3, 9.2)), (26, 3.75, 2.25, (8.2, 8.45, 8.72, 8.5, 8.3)), (25, 4.5, 2.5, (7.98, 7.75, 7.28, 7.1, 7.0)))     # the front's angle, its half width and depth, its height in front, at 45, 90, 135, behind
def mantle():
    H.part('Mantle'); n = pick(10, 5, 3); rs_ = pick((0, 1, 2, 3), (0, 1, 2, 3), (1, 2, 3))
    for s in (1, -1):
        K = '.L' if s > 0 else '.R'; bind(lambda q: (lambda t: {'Chest': 1 - t, 'Shoulder' + K: .5 * t, 'Arm' + K: .5 * t})(rig.ramp(abs(q[0]), 1.6, 3.9)))
        def at_(c, r): g, rx, rz, y = ROWS[r]; a = g + (180 - g) * c; return el(s * a, rx, rz, float(np.interp(a, (0, 45, 90, 135, 180), y)) + (.06 * math.cos(c * 24) if H.L == 0 and r == 3 else 0), 2.0)
        def uv(c, r): return cell('mantle', c, (.02, .3, .62, .99)[r])
        C = np.linspace(0, 1, n + 1); M = [[at_(c, r) for c in C] for r in rs_]; W = [[uv(c, r) for c in C] for r in rs_]; T, S = [], []
        for A, B, E, D in zip(M, M[1:], W, W[1:]):
            for k in range(n): T += [(A[k], A[k + 1], B[k + 1]), (A[k], B[k + 1], B[k])]; S += [(E[k], E[k + 1], D[k + 1]), (E[k], D[k + 1], D[k])]
        put(T, S, lambda m: V(m[0] * .6, m[1] - 1, m[2] * .4))
        if H.L == 0: grid([M[-1], [q * V(.9, 1, .88) + V(0, .14, 0) for q in M[-1]]], lambda u, v: cell('hoodB', .35 + .3 * tri(u * 3), .8), V(2 * s, 12, 0), dark=.35); rim = [r[0] for r in M]; grid([rim, [q * V(1, 1, .9) - V(0, .05, .05) for q in rim]], lambda u, v: cell('hoodB', .5, .7), V(3 * s, 8.5, 2), dark=.2)
    bind(rig.only('Chest')); n = pick(12, 6, 3); A = np.linspace(72, 288, n + 1)     # the hood
    def hood(a, r): d = min(a, 360 - a); y = lambda *v: float(np.interp(d, (72, 100, 130, 155, 180), v)); return el(a, *((1.5, 1.45), (2.3, 2.05), (2.72, 2.72), (2.2, 2.75))[r], (y(9.1, 9.15, 9.0, 8.9, 8.85), y(9.45, 9.55, 9.4, 9.2, 9.1), y(8.95, 8.9, 8.5, 8.2, 8.05), y(8.6, 8.4, 7.75, 7.2, 6.95))[r])
    laid([[hood(a, r) for a in A] for r in pick((0, 1, 2, 3), (1, 2, 3), (1, 3))], None, lambda m: V(m[0] * .7, 8.3, m[2] * .6), uv=lambda q: seen('hoodB', V(q[0] * .9, q[1], 0)))
    if H.L: return
    stone([(0, -37), (37, 0), (0, 37), (-37, 0)], P(985, 984, 180), 1.92, .14); stone([(16 * math.sin(i * math.pi / 3), -16 * math.cos(i * math.pi / 3)) for i in range(6)], P(690, 970, 180), 1.94, .16)


# ---------------------------------------------------------------- belts, pouch, lantern
def belt():
    H.part('Belt'); bind(rig.torso); mid = lambda m: V(0, m[1], 0)
    if H.L == 2: return
    f = lambda a, y: wide(a, y, .17); A = all_round(pick(16, 8)); round_(f, (5.74, 4.98), 'torsoF', 'torsoF', A, mid)
    bind(rig.skirt); g = lambda a, d: wide(a, 4.9 - .24 * abs(math.sin(math.radians(a))) + d, .16); R = [[g(a, .13) for a in A], [g(a, -.13) for a in A]]; grid(R, lambda u, v: cell('sling', tri(u * 6), v), mid)
    if H.L == 0:
        bind(rig.torso)
        for y in (5.74, 4.98): grid([[f(a, y) for a in A], [f(a, y) * V(.92, 1, .9) for a in A]], lambda u, v: cell('leather', tri(u * 6), v), V(0, 5.36, 0), dark=.2)
        c = V(-.08, 5.27, 1.96); k = [c + V(a * .4, b * .36, 0) for a, b in ((-1, 1), (1, 1), (1, -1), (-1, -1))]; put([(k[0], k[1], k[2]), (k[0], k[2], k[3])], [[seen('torsoF', k[i]) for i in t] for t in ((0, 1, 2), (0, 2, 3))], V(0, 5.27, 0), False); grid([k + k[:1], [p - V(0, 0, .2) for p in k + k[:1]]], lambda u, v: cell('steel', u, v), c - V(0, 0, .1), smooth=False)
        bind(rig.skirt); q = wide(-29, 4.0, .3); tube([q + V(0, d, 0) for d in (.5, .28, .2, -.3, -.56)], [.05, .12, .24, .22, .02], 6, 'lamp', 1, False)     # the lantern
    ranger.pouch(wide(-57, 4.5, .5), V(1.1, 1.36, .6))


# ---------------------------------------------------------------- head, hair
def head():
    H.head(True)
    if H.L == 0:
        bind(rig.only('Head'))
        for s in (1, -1): tube([V(2.16 * s, y, .05) for y in (10.35, 10.0, 9.72, 9.6)], [.03, .04, .1, .01], 4, 'silver', 1, False)     # earrings


def hair():
    fighter_2.short(ENDS, [-180, -145, -115, -99, -94, -42, -20, -12, 1, 17, 42, 94, 99, 115, 145, 180], [-180, -120, -96, -42, -12, 17, 42, 96, 120, 180])
    if H.L == 2: return
    def follow(q): t = rig.ramp(9.6 - q[1], 0, 1.2); return {'Head': 1 - .7 * t, 'Chest': .7 * t}
    for s in (1, -1):     # a long lock before each ear, over the cloak; strands that stand off
        M = lambda x, y, z: V(x * s, y, z); bind(follow); paladin.curl(pick([M(2.0, 11.6, 1.3), M(2.1, 10.9, 1.3), M(2.02, 10.1, 1.45), M(1.85, 9.3, 1.8), M(1.72, 8.7, 2.1), M(1.6, 8.05, 2.3)], [M(2.02, 11.5, 1.25), M(2.0, 10.0, 1.45), M(1.6, 8.1, 2.3)]), pick((.8, .95, .8, .55, .4, .03), (.95, .8, .05)))
        if H.L == 0: bind(rig.only('Head')); y = 0 if s < 0 else -1.0; paladin.curl([M(2.1, 13.05 + y * .9, .3), M(2.65, 12.6 + y, .3), M(3.05, 12.55 + y, .25), M(3.45, 12.8 + y * .95, .2)], (.9, .7, .35, .04))
    paladin.ears()


if __name__ == '__main__':
    if len(sys.argv) > 1: painted(sys.argv[1])
    H.OUT = OUT; H.save(flat.build((body, shoulders, skirt, archer.cape, mantle, belt, head, hair)))
