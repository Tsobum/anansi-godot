# The second male paladin: golden plate over black, griffins on both shoulders, white scarf, two discs with green stones, crossed belts with a large buckle, tabard, hip plates and coat tails, full white cloak with a golden edge, black hair, moustache, small beard, blue paint on his face, on the skeleton of rig.py. Parts: Body, Shoulders, Skirt, Cape, Scarf, Belt, Head, Beard, Hair; levels near, raid, far.
#   python3 tools/characters/paladin_4.py PICTURE     PICTURE: front and back drawn on template/hero_template.png; writes assets/characters/paladin_4.png and paladin_4.glb
#   python3 tools/characters/paladin_4.py             only the model
# The cloak is whole and wide; the picture from behind shows it as a narrow cloth. He has the face of all men; moustache, beard and paint lie over it.
import os, sys, math
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rig, paint, flat, plate_hero as H, paladin, forest_ranger as ranger, forest_ranger_3, assassin_2, fighter_2, archer
from rig import V
from plate_hero import put, grid, bind, pick, cell, tube
from flat import seen, round_, laid, el, tri, all_round
OUT = os.path.dirname(os.path.abspath(__file__)) + '/../../assets/characters/paladin_4'
FLAT = {'torsoF': ('f', (400, 780, 890, 1130), (330, 236)), 'belt': ('f', (400, 1050, 890, 1225), (330, 118)), 'hairF': ('f', (335, 180, 955, 735), (320, 286)), 'hairB': ('b', (293, 180, 913, 735), (320, 286)), 'tab': ('f', (555, 1165, 735, 1500), (130, 242)), 'padF': ('f', (300, 670, 480, 930), (110, 160)), 'padB': ('b', (258, 670, 438, 930), (110, 160)),
    'griffin': ('f', (880, 690, 1065, 830), (160, 121)), 'disc': ('f', (417, 794, 513, 890), (72, 72)), 'scarfF': ('f', (475, 700, 815, 880), (200, 106)), 'scarfB': ('b', (433, 700, 773, 880), (200, 106)), 'beard': ('f', (540, 695, 750, 775), (110, 42))}
CUT = {
    'vambrace': ('f', ((192, 985), (300, 978), (262, 1140), (168, 1168)), (96, 136)), 'cuff': ('f', ((178, 1170), (232, 1156), (222, 1208), (170, 1214)), (72, 48)), 'wrap': ('f', ((302, 1072), (362, 1088), (302, 1152), (256, 1132)), (72, 80)), 'sleeve': ('f', ((310, 962), (415, 955), (395, 1020), (300, 1000)), (104, 72)), 'lame': ('f', ((258, 893), (352, 926), (352, 966), (238, 934)), (112, 44)), 'finger': ('f', ((180, 1214), (220, 1214), (224, 1284), (192, 1256)), (48, 64)),
    'boot': ('b', ((410, 1450), (534, 1450), (528, 1500), (410, 1500)), (100, 48)), 'foot': ('f', ((440, 1540), (556, 1545), (562, 1602), (392, 1602)), (136, 60)), 'heel': ('b', ((432, 1532), (512, 1532), (516, 1602), (420, 1602)), (80, 48)), 'shin': ('f', ((458, 1456), (572, 1452), (560, 1540), (440, 1522)), (120, 92)), 'knee': ('f', ((436, 1318), (560, 1318), (560, 1458), (436, 1458)), (100, 106)), 'pants': ('f', ((467, 1286), (545, 1279), (551, 1318), (457, 1322)), (80, 92)),
    'tas': ('f', ((397, 1191), (497, 1186), (457, 1287), (364, 1318)), (120, 110)), 'tail': ('f', ((375, 1323), (441, 1300), (401, 1499), (344, 1438)), (90, 160)),
}
MADE = {'face': (400, 347), 'dark': (48, 48), 'gold': (32, 16), 'steel': (32, 16), 'strap': (64, 16), 'cape': (150, 280), 'white': (64, 64), 'plate': (48, 48), 'strands': (80, 100)}
flat.setup(FLAT, CUT, MADE, {'torsoF': (V(0, 7, 0), V(.95, 1, 1)), 'belt': (V(0, 5, 0), V(.97, 1, 1)), 'hairF': (V(0, 11.8, 0), V(.92, .96, 1)), 'hairB': (V(0, 11.8, 0), V(.92, .96, 1)), 'scarfF': (V(0, 8.4, 0), V(.72, .95, 1)), 'scarfB': (V(0, 8.4, 0), V(.72, .95, 1))}, (), {'hair': 'strands', 'skin': 'finger', 'glove': 'dark', 'leather': 'strap', 'bootcuff': 'boot'})

# the end of the hair round the head: angle (0 in front, 90 his left), height; the face in the picture, where no hair is
BACK = [(94, 11.25), (100, 11.2), (110, 11.1), (124, 10.9), (136, 10.2), (148, 9.7), (180, 9.55)]
ENDS = [(-a, y) for a, y in BACK[::-1]] + [(-80, 11.0), (-68, 10.55), (-62, 11.0), (-56, 11.9), (-50, 12.15), (-44, 11.65), (-38, 12.15), (-30, 12.5), (0, 12.48), (26, 12.5), (33, 12.15), (39, 11.6), (45, 12.15), (54, 11.95), (62, 11.1), (68, 10.55), (80, 11.0)] + BACK
FACE = [(440, 660), (464, 640), (470, 590), (462, 530), (474, 458), (492, 424), (503, 455), (511, 476), (512, 432), (530, 412), (580, 410), (632, 416), (690, 410), (742, 405), (756, 428), (764, 478), (774, 420), (790, 420), (812, 460), (828, 530), (822, 590), (826, 640), (850, 660), (960, 660), (960, 800), (330, 800), (330, 660)]
NAPE = [(330, 540), (385, 540), (424, 610), (452, 652), (492, 686), (600, 694), (712, 686), (752, 652), (786, 610), (825, 540), (880, 540), (880, 800), (330, 800)]
TORSO = [(540, 790), (505, 860), (462, 900), (446, 960), (458, 1022), (474, 1038), (460, 1054), (446, 1066), (438, 1130), (852, 1130), (844, 1066), (830, 1054), (816, 1038), (832, 1022), (844, 960), (828, 900), (785, 860), (750, 790)]
BELT = [(452, 1060), (446, 1084), (432, 1120), (440, 1146), (416, 1150), (408, 1188), (560, 1172), (600, 1190), (645, 1222), (690, 1190), (730, 1172), (882, 1188), (874, 1150), (850, 1146), (858, 1120), (844, 1084), (838, 1060)]
GRIFFIN = [(888, 752), (905, 718), (945, 704), (968, 716), (990, 722), (1020, 758), (1044, 768), (1058, 792), (1052, 812), (1036, 800), (1010, 800), (975, 800), (940, 806), (905, 800)]
SCARF = [(498, 715), (488, 760), (490, 800), (520, 840), (580, 866), (645, 874), (720, 862), (775, 838), (800, 800), (806, 750), (790, 714), (745, 730), (735, 752), (700, 775), (645, 792), (600, 780), (555, 752), (545, 728)]
SCARFB = [(448, 720), (432, 745), (434, 795), (520, 824), (600, 842), (690, 824), (768, 795), (768, 745), (752, 720), (700, 718), (600, 704), (500, 718)]


def painted(path):
    from PIL import Image, ImageDraw, ImageFilter
    from thief import spread
    pic = flat.pictures(path); im = Image.fromarray; rs = np.random.RandomState(4); cut = flat.straight(pic, CUT); u8 = lambda q: im(np.clip(q, 0, 255).astype('uint8')); blur = lambda q, r: np.array(u8(q).filter(ImageFilter.GaussianBlur(r))).astype(float)
    def within(o, a): f = Image.new('L', (a.shape[1], a.shape[0])); ImageDraw.Draw(f).polygon(o, fill=255); return f
    def cloth(c, k=.4): q = archer.cloth(rs, c); return np.array(c) + (q - q.mean((0, 1))) * k
    def even(c, n, k): q = blur(rs.rand(n, n) * 255, 5); return u8(np.array(c) + (q - q.mean())[:, :, None] * k)
    s = pic['f'][0].astype(float); dark = im((s.max(2) < 135).astype('uint8') * 255)
    for k, (p, b, wh) in FLAT.items():
        if k == 'padB': continue
        a = (pic[p][1] if k in ('hairF', 'hairB', 'torsoF') else pic[p][0]).copy()
        if k in ('hairF', 'hairB'): f = im(255 - np.array(within(FACE if p == 'f' else NAPE, a))); f = blur(np.array(f.filter(ImageFilter.MinFilter(7))), 2)[b[1]:b[3], b[0]:b[2], None] / 255; h = forest_ranger_3.tresses(rs, b[2] - b[0], b[3] - b[1], tone=(66, 64, 68), line_=(38, 36, 40)); a[b[1]:b[3], b[0]:b[2]] = np.clip(a[b[1]:b[3], b[0]:b[2]] * f + h * (1 - f), 0, 255)
        o = {'torsoF': TORSO, 'belt': BELT, 'griffin': GRIFFIN, 'scarfF': SCARF, 'scarfB': SCARFB}.get(k)
        if k == 'beard': o = True; f = im(np.minimum(np.array(dark.filter(ImageFilter.MaxFilter(3)).filter(ImageFilter.MinFilter(3))), np.array(within([(560, 700), (610, 720), (622, 698), (668, 698), (680, 720), (728, 700), (728, 735), (645, 768), (562, 735)], a))))
        elif o: f = within(o, a)
        if o:
            a = spread(a, f, b); q = np.array(f) < 128
            if k in ('torsoF', 'griffin'): a[q] = a[q] * .3 + np.array((176, 140, 88)) * .7
            if k in ('scarfF', 'scarfB'): a[q] = a[q] * .15 + np.array((222, 214, 204)) * .85
        cut[k] = im(a).crop(b).resize(wh, Image.LANCZOS)
    cut['padB'] = cut['padF']; cut['strands'] = u8(forest_ranger_3.tresses(rs, 240, 100, tone=(84, 82, 86), line_=(44, 42, 46))[:, 80:160])
    # half of the cloak, from its middle to its edge: white with a warm wash and a golden edge
    w, h = MADE['cape']; c = np.array(u8(cloth((234, 229, 218), .24)).crop((20, 8, 180, 318)).resize((w, h), Image.LANCZOS)).astype(float); y, x = np.mgrid[0:h, 0:w]; n = np.array(im((rs.rand(6, 4) * 255).astype('uint8')).resize((w, h), Image.BICUBIC)).astype(float) / 255; m = np.clip((n - .5) * 2.4, 0, 1)[:, :, None] * np.clip(y / h * 1.5 - .3, 0, 1)[:, :, None] * .55; c = c * (1 - m) + np.array((232, 208, 158)) * m
    e = np.minimum(w - 1 - x, h - 1 - y); c[(e >= 2) & (e < 10)] = (200, 164, 102); c[(e >= 5) & (e < 7)] = (222, 192, 132); c[(e >= 10) & (e < 12) | (e < 2)] = (92, 68, 50); cut['cape'] = u8(c)
    cut['white'] = even((226, 220, 212), 64, .9); cut['plate'] = even((178, 142, 90), 48, 1.3); cut['dark'] = even((54, 53, 58), 48, .9)
    v = np.linspace(-1, 1, 16)[:, None, None]; g = 16 * rs.rand(1, 4, 1).repeat(8, 1); cut['gold'] = u8(np.array([206, 168, 102]) - np.array([74, 72, 56]) * np.abs(v + .1) + g); cut['steel'] = cut['gold']; q = blur(rs.rand(16, 64) * 255, 2); q = (q - q.mean())[:, :, None]; cut['strap'] = u8(np.array([116, 70, 52]) * (1.05 - .5 * np.abs(v) ** 5) + q * .6)
    # the shared face; over it his blue paint, moustache and the root of the beard, where they are in the picture
    w, h = MADE['face']; f = np.array(paint.face(w, h, rs, **{**paint.MAN, 'hair': (40, 36, 38), 'thick': .17})).astype(float); b = [int(round(q)) for q in (645 - 2.1 * flat.DOT, flat.FEET - 12.54 * flat.DOT, 645 + 2.1 * flat.DOT, flat.FEET - 8.9 * flat.DOT)]
    d = Image.new('L', (w * 3, h * 3)); q = ImageDraw.Draw(d)     # the paint: three marks over each eye, drawn clean; not over the brows
    for o in ([(557, 448), (551, 480), (550, 506), (526, 504), (534, 478)], [(534, 518), (546, 536), (532, 543), (517, 556), (522, 534)], [(520, 594), (545, 606), (536, 626), (534, 652), (520, 628)], [(720, 458), (742, 482), (750, 504), (733, 506), (727, 484)], [(742, 526), (760, 522), (772, 557), (754, 543)], [(764, 598), (775, 592), (788, 622), (788, 654), (777, 622)]): q.polygon([((x - b[0]) / (b[2] - b[0]) * w * 3, (y - b[1]) / (b[3] - b[1]) * h * 3) for x, y in o], fill=235)
    m = np.array(d.resize((w, h), Image.LANCZOS)).astype(float)[:, :, None] / 255 * (f.min(2, keepdims=True) > 80); f = f * (1 - m) + np.array((116, 126, 164)) * m
    hair = np.minimum(np.array(dark), np.maximum(np.array(within([(530, 648), (560, 660), (600, 634), (645, 645), (690, 634), (730, 660), (752, 648), (742, 672), (700, 680), (645, 666), (590, 680), (545, 672)], s)), np.array(within([(560, 700), (610, 720), (622, 698), (668, 698), (680, 720), (728, 700), (728, 760), (562, 760)], s))))
    for m in (hair,):
        c = im(spread(pic['f'][0].copy(), im(m).filter(ImageFilter.MinFilter(3)), b)).crop(b).resize((w, h), Image.LANCZOS); m = np.array(im(m).crop(b).resize((w, h), Image.LANCZOS).filter(ImageFilter.GaussianBlur(.5))).astype(float)[:, :, None] / 255; f = f * (1 - m) + np.array(c).astype(float) * m
    cut['face'] = u8(f); flat.sheet(cut, OUT + '.png')


# ---------------------------------------------------------------- body: breastplate, collar, legs and arms with plates
trunk, wide = ranger.trunk, assassin_2.wide
def body():
    H.part('Body'); bind(rig.torso); mid = lambda m: V(0, m[1], 0); A = all_round(pick(16, 8, 4)); Y = pick((8.9, 8.2, 7.4, 6.5, 5.7, 4.95), (8.9, 7.6, 6.1, 4.95), (8.7, 4.95))
    for lo, hi in ((-90, 90), (90, 270)): U = np.linspace(lo, hi, len(A) // 2 + 1); laid([[trunk(a, y) for a in U] for y in Y], None, mid, uv=(lambda q: seen('torsoF', q)) if lo < 0 else lambda q: cell('plate' if q[1] > 5.9 else 'dark', .5 + q[0] / 6, min(max((8.9 - q[1]) / 4, .02), .98)))
    N_ = all_round(pick(12, 6, 4)); nk = lambda a, r, y: el(a, r, r * .94, y); grid([[nk(a, r, y) for a in N_] for y, r in ((9.3, 1.2), (8.5, 1.3))], lambda u, v: cell('face', .04 + .04 * tri(u * 3), .55), mid)
    if H.L == 0:     # a black collar with a golden edge
        B = np.linspace(15, 345, 13); R = [[nk(a, 1.4 + k, y - .25 * max(0, 1 - (min(a, 360 - a) - 15) / 40)) for a in B] for y, k in ((9.05, .16), (8.3, .1))]; grid(R, lambda u, v: cell('dark', tri(u * 2), v), mid)
        grid([[p * V(1.02, 1, 1.02) + V(0, .03, 0) for p in R[0]], [p * V(1.02, 1, 1.02) - V(0, .13, 0) for p in R[0]]], lambda u, v: cell('gold', tri(u * 5), v), mid); grid([[p * V(.91, 1, .91) for p in r_] for r_ in R], lambda u, v: cell('dark', tri(u * 2), v), lambda m: m * V(3, 1, 3), dark=.2)
    for s in (1, -1): ranger.leg(s); ranger.arm(s, True, .04); assassin_2.shin(s, 0)


# ---------------------------------------------------------------- shoulders: domes, a strip, and a griffin's head with a crest on each
def shoulders():
    ranger.shoulders(((-2.45, -1.17), (7.52, 7.24, 7.14), (-2.55, 9.3)), 1)
    for s in (1, -1): griffin(s)


def griffin(s):
    K = '.L' if s > 0 else '.R'; bind(rig.shoulder(K)); c, c0 = V(3.3, 8.78, .2), V(3.3, 8.66, 0); T = lambda q: (c + (q - c0) * 1.2) * V(s, 1, 1); uv = lambda q: seen('griffin', c0 + (q * V(s, 1, 1) - c) / 1.2); n = pick(8, 5, 3)
    R = pick([(2.62, 8.72, .36, .36), (3.0, 8.74, .5, .5), (3.45, 8.68, .48, .48), (3.8, 8.56, .36, .34), (4.08, 8.42, .24, .2)], [(2.65, 8.72, .42, .42), (3.4, 8.68, .5, .48), (4.05, 8.42, .25, .2)], [(2.8, 8.7, .48, .4), (4.05, 8.42, .22, .2)])
    P = [[T(V(x, y + h * math.sin(q), d * math.cos(q))) for q in np.linspace(0, 2 * math.pi, n + 1)] for x, y, h, d in R]; M_ = [T(V(x, y, 0)) for x, y, _, _ in R]; laid(P, None, lambda m: V(m[0], float(np.interp(abs(m[0]), [abs(q[0]) for q in M_], [q[1] for q in M_])), .2), uv=uv)
    e = P[-1]; t = T(V(4.3, 8.14, 0)); put([(e[i], e[i + 1], t) for i in range(n)], [tuple(uv(q) for q in (e[i], e[i + 1], t)) for i in range(n)], t - V(s, -.4, 0), False)     # the beak
    if H.L == 2: return
    for o in (1, -1):     # feathers: two wings of three
        for a, t, r in (((3.2, 9.05, .26), (3.12, 10.12, .5), .2), ((3.0, 9.0, .32), (2.8, 9.86, .62), .18), ((2.8, 8.9, .36), (2.55, 9.62, .7), .16))[:pick(3, 1)]: a, t = (T(V(q[0], q[1], q[2] * o)) for q in (a, t)); m = (a + t) / 2 + V(.16 * s, -.05, .1 * o); tube([a, m, t] if H.L == 0 else [a, t], [r * 1.15, r * .72, .01] if H.L == 0 else [r, .01], pick(4, 3), 'gold', .6, False, 1, 0, V(0, 0, 1))
    if H.L == 0:
        for x, y in ((3.75, 8.92), (3.5, 9.1)): tube([T(V(x, y, 0)), T(V(x - .3, y + .26, 0))], [.14, .01], 3, 'gold', 1, False)


# ---------------------------------------------------------------- hip plates, coat tails, tabard
def skirt():
    H.part('Skirt'); mid = lambda m: V(0, m[1] + .3, 0); bind(rig.skirt); S = all_round(pick(14, 8, 5))
    if H.L < 2: grid([[wide(a, y, -.14) for a in S] for y in (5.1, 3.5)], lambda u, v: cell('dark', tri(u * 6), tri(v * 2)), mid)
    for s in (1, -1):
        T = pick((0, .25, .5, .75, 1), (0, .5, 1), (0, 1))     # the coat tails: longest in front
        def at(c, t): y = 4.4 + (float(np.interp(c, (0, .5, 1), (1.0, 1.65, 1.8))) - 4.4) * t; a0 = float(np.interp(y, (1.0, 4.4), (50, 44))); return wide(s * (a0 + (116 - a0) * c), y, .05 + (.06 * t * math.cos(c * 12) if H.L == 0 else 0))
        R = [[at(c, t) for c in T] for t in pick((0, .5, 1), (0, 1), (0, 1))]; grid(R, lambda u, v: cell('tail', .97 - .8 * min(u * 1.8, 1), .02 + .94 * v), mid)
        if H.L == 0: grid([[p * V(.95, 1, .95) for p in r] for r in R], lambda u, v: cell('white', u, v), lambda m: m * V(2, 1, 2), dark=.25)
        B = pick((0, .33, .67, 1), (0, .5, 1), (0, 1)); g = lambda c, y, k: wide(s * (37 + 108 * c), y, k); rows = [[g(c, 4.5, .12) for c in B], [g(c, 3.0 + .3 * (1 - c) ** 2, .3) for c in B]]; grid(rows, lambda u, v: cell('tas', .97 - .94 * tri(u * 2), .03 + .94 * v), mid)     # one plate on each hip
        if H.L == 0: grid([rows[1], [p * V(.94, 1, .94) + V(0, .04, 0) for p in rows[1]]], lambda u, v: cell('gold', tri(u * 4), v), V(0, 9, 0), dark=.2)
    bind(rig.cloth('ClothFront')); Z = lambda y: 1.96 + .25 * (5.0 - y); uv = lambda q: seen('tab', V(q[0] * .98, q[1], 0))
    low = lambda u: 1.04 + .6 * abs(u); U = pick((-1, -.5, 0, .5, 1), (-1, 0, 1), (-1, 0, 1)); pt = lambda u, y: V((.8 + .08 * (5 - (y or low(u))) / 3) * u, y or low(u), Z(y or low(u)) + .08 - .08 * abs(u)); R = [[pt(u, y) for u in U] for y in pick((4.45, 3.5, 2.5, 0), (4.45, 0), (4.45, 0))]; laid(R, None, lambda m: m - V(0, 0, 2), False, uv=uv)
    if H.L == 0: laid([[p - V(0, 0, .08) for p in r] for r in R], None, lambda m: m + V(0, 0, 2), uv=lambda q: cell('white', .5 + .4 * q[0], .5), dark=.25)


# ---------------------------------------------------------------- the cloak
LOW = 1.15
def cape():
    H.part('Cape'); hang = rig.cloth('ClothBack'); bind(lambda q: {'Chest': 1.0} if q[1] > 7.4 else rig.torso(q) if q[1] > 5.3 else hang(q)); n = pick(14, 6, 4); U = np.linspace(-1, 1, n + 1)
    X = lambda y: float(np.interp(y, (1.0, 5.2, 8.7), (4.05, 3.05, 2.2))); Z = lambda y: -float(np.interp(y, (1.0, 5.2, 7.0, 8.7), (3.5, 2.6, 2.35, 1.9))); P = lambda u, y: V(X(y) * u, y + (.12 * math.cos(u * 9) if y < 2 and H.L < 2 else 0), Z(y) + .6 * u * u + (.15 * math.cos(u * 14) * (8.7 - y) / 7 if H.L == 0 else 0))
    Y = pick((8.7, 6.9, 5.2, 3.3, LOW), (8.7, 5.2, LOW), (8.7, LOW)); R = [[P(u, y) for u in U] for y in Y]; at = lambda v: .01 + .98 * (8.7 - Y[min(round(v * (len(Y) - 1)), len(Y) - 1)]) / (8.7 - LOW); grid(R, lambda u, v: cell('cape', .01 + .98 * abs(2 * u - 1), at(v)), lambda m: m + V(0, 0, 2))
    if H.L == 0: grid([[p + V(0, 0, .2) for p in r] for r in R], lambda u, v: cell('cape', .01 + .98 * abs(2 * u - 1), at(v)), lambda m: m - V(0, 0, 2), dark=.16)


# ---------------------------------------------------------------- scarf, wound round the neck
def scarf():
    H.part('Scarf'); bind(rig.only('Chest')); A = all_round(pick(18, 8, 5))
    def at(a, r): f = .5 + .5 * math.cos(math.radians(a)); return (el(a, 1.55, 1.5, 9.1 - .45 * f * f), el(a, 1.85, 1.8, 9.22 - .5 * f * f), el(a, 2.35, 2.45 - .25 * f, 8.75 - .55 * f * f), el(a, 2.35, 2.55 - .25 * f, 8.05 - .42 * f ** 3))[r]
    round_(at, pick((0, 1, 2, 3), (1, 2, 3), (1, 3)), 'scarfF', 'scarfB', A, lambda m: V(m[0] * .7, m[1] * .3 + 8.5 * .7, m[2] * .7))


# ---------------------------------------------------------------- belts, buckle, the discs
def belt():
    H.part('Belt'); bind(rig.torso); mid = lambda m: V(0, m[1], 0); uv = lambda q: seen('belt', q)
    if H.L == 2: return
    f = lambda a, y: wide(a, y, .14 + .06 * (5.4 - y)); A = np.linspace(-66, 66, pick(10, 4) + 1); laid([[f(a, y + .05 * (abs(a) / 66 if y > 5 else 0)) for a in A] for y in pick((5.42, 4.9, 4.28), (5.42, 4.28))], None, mid, uv=uv)
    for y in (5.16, 4.52): grid([[f(a, y + k) for a in np.linspace(66, 294, pick(8, 3) + 1)] for k in (.2, -.2)], lambda u, v: cell('strap', tri(u * 3), v), mid)
    o = [(645, 1084), (698, 1092), (722, 1135), (692, 1184), (645, 1216), (598, 1184), (568, 1135), (592, 1092)]; k = [V((x - 645) / flat.DOT, (flat.FEET - y) / flat.DOT, 2.2 - .1 * abs(x - 645) / 77) for x, y in o]; c = V(0, 4.75, 2.46); n = len(k); put([(k[i], k[(i + 1) % n], c) for i in range(n)], [(uv(k[i]), uv(k[(i + 1) % n]), uv(c)) for i in range(n)], V(0, 4.75, 0), False)
    if H.L == 0: grid([k + k[:1], [p * V(.9, 1, .88) for p in k + k[:1]]], lambda u, v: cell('gold', tri(u * 4), v), V(0, 4.75, 2), dark=.2)
    bind(rig.only('Chest')); n = pick(12, 6)
    for s in (1, -1):
        c = V(1.82 * s, 7.86, 2.12); o = V(.3 * s, .1, 1); o /= np.linalg.norm(o); g = paladin.axes(o); Q_ = np.linspace(0, 2 * math.pi, n + 1); e = [c + g @ V(.48 * math.cos(q), .48 * math.sin(q), 0) for q in Q_]; w = lambda q: cell('disc', .5 + .44 * math.cos(q), .5 - .44 * math.sin(q))
        put([(e[i], e[i + 1], c + o * .2) for i in range(n)], [(w(Q_[i]), w(Q_[i + 1]), cell('disc', .5, .5)) for i in range(n)], c - o * 3, False)
        if H.L == 0: grid([e, [p - o * .3 for p in e]], lambda u, v: cell('gold', tri(u * 4), v), c - o * .15, dark=.15)


# ---------------------------------------------------------------- head, beard, hair
def head(): H.head(True)
def beard():
    """The tuft at the chin; its root and the moustache are painted on the face."""
    H.part('Beard'); bind(rig.only('Head'))
    if H.L == 2: return
    A = np.linspace(-34, 34, pick(8, 2) + 1); k = lambda a: abs(a) / 34; zig = lambda i: (.05 if i % 2 else -.03) if H.L == 0 else 0
    R = [[el(a, 1.5, 1.7, 9.3, 2.3) for a in A], [el(a, 1.42, 1.66, 9.02 + .14 * k(a), 2.3) for a in A], [el(a, 1.1, 1.42, 8.62 + .42 * k(a) + zig(i), 2.2) for i, a in enumerate(A)]]
    laid(R if H.L == 0 else [R[0], R[2]], None, lambda m: V(0, 9.6, 0), uv=lambda q: seen('beard', q))
    if H.L == 0: grid([R[2], [el(a, .9, .9, 9.0, 2.2) for a in A]], lambda u, v: cell('strands', tri(u * 2), .5 + .4 * v), V(0, 10, 0), dark=.25)


def hair():
    fighter_2.short(ENDS, [-180, -148, -124, -110, -100, -94, -68, -62, -56, -44, -30, 0, 26, 39, 54, 62, 68, 94, 100, 110, 124, 148, 180], [-180, -136, -96, -68, -56, -44, -32, 0, 28, 39, 54, 68, 96, 136, 180], (.95, .93, .97))
    if H.L == 2: return
    if H.L == 0:
        bind(rig.only('Head'))
        for q, m, t, w in (((-1.25, 13.55), (-1.22, 14.1), (-.88, 14.5), .4), ((-.45, 13.8), (.05, 14.2), (.36, 14.62), .4), ((1.2, 13.5), (1.85, 13.42), (2.4, 13.68), .42), ((-1.95, 12.9), (-2.5, 12.3), (-3.0, 12.2), .44), ((2.0, 12.9), (2.5, 12.3), (3.0, 12.2), .44)):     # locks that stand off
            z = lambda p, k: V(*p, k); tube([z(q, 0), z(m, 0), z(t, -.1)], [w, w * .62, .01], 5, 'strands', .6, False, 1, 0, V(0, 0, 1))
    paladin.ears()


if __name__ == '__main__':
    if len(sys.argv) > 1: painted(sys.argv[1])
    H.OUT = OUT; H.save(flat.build((body, shoulders, skirt, cape, scarf, belt, head, beard, hair)))
