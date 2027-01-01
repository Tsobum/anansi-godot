# The male paladin: white plate edged with gold, a golden dragon on the breast and a dragon's head on his left shoulder, fur collar, two golden discs with a chain, broad blue cloak lined with fur, tabard and coat tails, short silver hair, on the skeleton of rig.py. He carries the great sword of headgear.py. Parts: Body, Shoulders, Skirt, Cape, Collar, Belt, Head, Hair; levels near, raid, far.
#   python3 tools/characters/paladin_3.py PICTURE     PICTURE: front and back drawn on template/hero_template.png; writes assets/characters/paladin_3.png and paladin_3.glb
#   python3 tools/characters/paladin_3.py             only the model
# The cloak is wide, as from the front; the picture from behind shows it narrow.
import os, sys, math
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rig, paint, flat, plate_hero as H, paladin, paladin_2, forest_ranger as ranger, forest_ranger_3, assassin_2, fighter_2, archer, arctic_ranger, cleric_3
from rig import V
from plate_hero import put, grid, bind, pick, cell, tube
from flat import seen, round_, laid, el, tri, all_round
OUT = os.path.dirname(os.path.abspath(__file__)) + '/../../assets/characters/paladin_3'
FLAT = {'torsoF': ('f', (400, 745, 890, 1200), (330, 306)), 'hairF': ('f', (335, 180, 955, 735), (320, 286)), 'hairB': ('b', (293, 180, 913, 735), (320, 286)), 'tab': ('f', (485, 1125, 805, 1480), (190, 210)), 'padF': ('f', (235, 645, 515, 870), (160, 128)), 'padB': ('b', (193, 645, 473, 870), (160, 128)), 'dragon': ('f', (880, 625, 1070, 835), (150, 166)), 'disc': ('f', (436, 781, 524, 869), (64, 64))}
CUT = {
    'vambrace': ('f', ((240, 962), (297, 1012), (252, 1132), (186, 1132)), (96, 136)), 'cuff': ('f', ((192, 1142), (246, 1134), (232, 1182), (176, 1192)), (72, 48)), 'wrap': ('f', ((292, 1018), (362, 1046), (302, 1144), (258, 1126)), (72, 92)), 'sleeve': ('f', ((300, 956), (415, 948), (395, 1012), (296, 1000)), (104, 72)), 'lame': ('f', ((285, 848), (365, 856), (358, 893), (252, 882)), (112, 36)),
    'boot': ('b', ((410, 1482), (514, 1502), (512, 1530), (410, 1518)), (100, 48)), 'foot': ('f', ((440, 1532), (548, 1535), (555, 1596), (410, 1596)), (136, 60)), 'heel': ('b', ((430, 1535), (512, 1535), (512, 1594), (420, 1594)), (80, 48)), 'shin': ('f', ((462, 1428), (566, 1428), (548, 1530), (452, 1512)), (120, 96)), 'knee': ('f', ((442, 1312), (546, 1312), (546, 1430), (442, 1430)), (96, 92)),
    'tas': ('f', ((430, 1172), (504, 1184), (482, 1230), (392, 1222)), (110, 60)), 'tail': ('f', ((412, 1300), (462, 1302), (424, 1476), (356, 1400)), (80, 170)),
}
MADE = {'face': (400, 347), 'dark': (32, 32), 'glove': (48, 32), 'gold': (32, 16), 'steel': (32, 16), 'strap': (64, 16), 'cape': (160, 300), 'navy': (96, 120), 'fur': (210, 72), 'plate': (64, 64), 'strands': (96, 120)}
flat.setup(FLAT, CUT, MADE, {'torsoF': (V(0, 7, 0), V(.95, 1, 1)), 'hairF': (V(0, 11.8, 0), V(.92, .96, 1)), 'hairB': (V(0, 11.8, 0), V(.92, .96, 1))}, (), {'hair': 'strands', 'pants': 'dark', 'skin': 'glove', 'leather': 'strap', 'bootcuff': 'boot'})

# the end of the hair round the head: angle (0 in front, 90 his left), height; the face in the picture, where no hair is
BACK = [(94, 11.3), (100, 11.2), (110, 11.15), (124, 11.0), (136, 10.45), (148, 9.95), (180, 9.85)]
ENDS = [(-a, y) for a, y in BACK[::-1]] + [(-80, 11.0), (-64, 10.9), (-57, 10.45), (-52, 11.4), (-46, 10.95), (-41, 11.35), (-31, 12.4), (-20, 12.62), (0, 12.6), (5, 12.3), (9, 11.45), (16, 12.2), (31, 11.72), (40, 11.55), (46, 11.0), (52, 11.4), (58, 10.45), (65, 10.9), (80, 11.0)] + BACK
FACE = [(440, 660), (478, 640), (490, 590), (497, 548), (500, 470), (513, 506), (521, 450), (538, 404), (565, 404), (645, 404), (660, 420), (671, 502), (690, 450), (697, 418), (725, 452), (770, 478), (788, 486), (796, 545), (802, 600), (815, 640), (850, 660), (960, 660), (960, 800), (330, 800), (330, 660)]
NAPE = [(330, 530), (378, 520), (400, 590), (440, 620), (470, 655), (600, 660), (735, 655), (700, 620), (760, 560), (830, 530), (880, 530), (880, 800), (330, 800)]
TORSO = [(535, 760), (500, 850), (464, 880), (450, 950), (456, 1000), (466, 1036), (452, 1042), (444, 1072), (430, 1116), (424, 1200), (866, 1200), (858, 1116), (846, 1072), (838, 1042), (824, 1036), (834, 1000), (840, 950), (826, 880), (790, 850), (755, 760)]
PAD = [(412, 660), (345, 715), (314, 748), (290, 790), (262, 832), (262, 842), (355, 854), (440, 815), (470, 800), (456, 765), (428, 705)]
DRAGON = [(925, 680), (884, 632), (893, 640), (938, 672), (946, 690), (958, 680), (936, 618), (968, 652), (985, 690), (1008, 712), (1026, 745), (1050, 772), (1060, 785), (1056, 808), (1040, 824), (1014, 806), (958, 810), (924, 788), (920, 768), (896, 734)]


def painted(path):
    from PIL import Image, ImageDraw, ImageFilter
    from thief import spread
    pic = flat.pictures(path); im = Image.fromarray; rs = np.random.RandomState(4); cut = flat.straight(pic, CUT); u8 = lambda q: im(np.clip(q, 0, 255).astype('uint8')); blur = lambda q, r: np.array(u8(q).filter(ImageFilter.GaussianBlur(r))).astype(float)
    def within(o, a): f = Image.new('L', (a.shape[1], a.shape[0])); ImageDraw.Draw(f).polygon(o, fill=255); return f
    def cloth(c, k=.4): q = archer.cloth(rs, c); return np.array(c) + (q - q.mean((0, 1))) * k
    def piece(c, k, box, wh): return np.array(u8(cloth(c, k)).crop(box).resize(wh, Image.LANCZOS)).astype(float)
    for k, (p, b, wh) in FLAT.items():
        if k == 'padB': continue
        a = (pic[p][0] if k in ('disc', 'tab', 'dragon', 'padF') else pic[p][1]).copy()
        if k in ('hairF', 'hairB'): f = im(255 - np.array(within(FACE if p == 'f' else NAPE, a))); f = blur(np.array(f.filter(ImageFilter.MinFilter(7))), 2)[b[1]:b[3], b[0]:b[2], None] / 255; h = forest_ranger_3.tresses(rs, b[2] - b[0], b[3] - b[1], tone=(204, 203, 205), line_=(148, 144, 152)); a[b[1]:b[3], b[0]:b[2]] = np.clip(a[b[1]:b[3], b[0]:b[2]] * f + h * (1 - f), 0, 255)
        if k == 'padF': a = flat.plain(a, [[(296, 750), (345, 712), (420, 700), (426, 758), (388, 792), (350, 800), (286, 792)]], all_=True)     # one scroll less: it would meet its mirror image on the side
        if k in ('torsoF', 'padF', 'dragon'):
            f = within({'torsoF': TORSO, 'padF': PAD, 'dragon': DRAGON}[k], a); a = spread(a, f, b)
            q = np.array(f) < 128; q[:, :] &= k != 'torsoF' or (np.arange(q.shape[0]) < 1040)[:, None]; a[q] = a[q] * .25 + np.array((222, 220, 226)) * .75
        cut[k] = im(a).crop(b).resize(wh, Image.LANCZOS)
    cut['padB'] = cut['padF']; cut['strands'] = u8(forest_ranger_3.tresses(rs, 288, 120, tone=(232, 229, 227), line_=(182, 177, 182))[:, 96:192])
    q = Image.new('RGB', (840, 288), (226, 218, 208)); d = ImageDraw.Draw(q)     # fur: long tufts in strokes of a brush
    for y_ in range(210, -90, -34):
        for x_ in range(-30, 870, 34):
            u, v, e, l = x_ + rs.randint(-12, 13), y_ + rs.randint(-14, 15), rs.randint(-16, 17), rs.randint(-12, 9); c = tuple(int(k + l) for k in (243, 238, 229)); d.polygon([(u - 24, v), (u + 24, v), (u + 15 + e, v + 56), (u + e, v + 92), (u - 12 + e // 2, v + 54)], fill=c)
            d.line([(u - 24, v + 10), (u - 12 + e // 2, v + 54), (u + e, v + 92), (u + 15 + e, v + 56)], fill=(198, 186, 176), width=4)
    cut['fur'] = q.resize((210, 72), Image.LANCZOS)
    # half of the cloak, from its middle to its edge: blue, a golden line with scrolls in the corner; its fur is a part of its own
    w, h = MADE['cape']; q = piece((72, 100, 146), .6, (20, 8, 190, 318), (w, h)); y, x = np.mgrid[0:h, 0:w]; e = np.minimum(w - 1 - x, h - 1 - y)
    c = np.array(im(pic['b'][0]).crop((628, 1292, 714, 1402)).resize((94, 132))).astype(float); g = (c[:, :, 0] > c[:, :, 2] + 16)[:, :, None]; g = blur(g[:, :, 0] * 255, .6)[:, :, None] / 255; o = q[h - 142:h - 10, w - 104:w - 10]; q[h - 142:h - 10, w - 104:w - 10] = o * (1 - g) + np.clip(c, 0, 255) * g
    q[(e >= 2) & (e < 9)] = (206, 172, 104); q[(e >= 9) & (e < 11) | (e < 2)] = (78, 62, 58); cut['cape'] = u8(q)
    cut['navy'] = u8(piece((50, 72, 116), .7, (60, 0, 172, 200), (96, 120))); q = blur(rs.rand(64, 64) * 255, 7); q = (q - q.mean())[:, :, None]; cut['plate'] = u8(np.array((218, 215, 221)) + q * 1.2)
    q = blur(rs.rand(32, 32) * 255, 3); q = (q - q.mean())[:, :, None]; cut['dark'] = u8(np.array([72, 66, 64]) + q * .8); q = blur(rs.rand(32, 48) * 255, 5); q = (q - q.mean())[:, :, None]; cut['glove'] = u8(np.array([230, 220, 210]) + q * .6)
    v = np.linspace(-1, 1, 16)[:, None, None]; s = 14 * rs.rand(1, 4, 1).repeat(8, 1); cut['steel'] = u8(np.array([212, 209, 214]) - 48 * np.abs(v + .15) + s); cut['gold'] = u8(np.array([218, 182, 108]) - np.array([66, 68, 58]) * np.abs(v + .1) + s); q = blur(rs.rand(16, 64) * 255, 2); q = (q - q.mean())[:, :, None]; cut['strap'] = u8(np.array([128, 82, 60]) * (1.05 - .5 * np.abs(v) ** 5) + q * .6)
    cut['face'] = paint.face(*MADE['face'], rs, **{**paint.MAN, 'hair': (152, 148, 148)}); flat.sheet(cut, OUT + '.png')


# ---------------------------------------------------------------- body: breastplate, collars, legs and arms with plates
trunk, wide = ranger.trunk, assassin_2.wide
def body():
    H.part('Body'); bind(rig.torso); mid = lambda m: V(0, m[1], 0); A = all_round(pick(16, 8, 4)); Y = pick((8.9, 8.2, 7.4, 6.5, 5.7, 4.95), (8.9, 7.6, 6.1, 4.95), (8.7, 4.95))
    for lo, hi in ((-90, 90), (90, 270)): U = np.linspace(lo, hi, len(A) // 2 + 1); laid([[trunk(a, y) for a in U] for y in Y], None, mid, uv=(lambda q: seen('torsoF', q)) if lo < 0 else lambda q: cell('plate', .5 + q[0] / 6, min(max((8.9 - q[1]) / 4, .02), .98)))
    N_ = all_round(pick(12, 6, 4)); nk = lambda a, r, y: el(a, r, r * .94, y); grid([[nk(a, r, y) for a in N_] for y, r in ((9.3, 1.2), (8.5, 1.3))], lambda u, v: cell('face', .04 + .04 * tri(u * 3), .7), mid)
    if H.L < 2:
        for r, a0, top, out in ((1.4, 15, 9.0, .16), (1.68, 42, 9.3, .3))[pick(0, 1):]:     # two collars with golden edges
            B = np.linspace(a0, 360 - a0, pick(13, 7)); R = [[nk(a, r + k, y - .25 * max(0, 1 - (min(a, 360 - a) - a0) / 40)) for a in B] for y, k in ((top, out), (8.3, .1))]; grid(R, lambda u, v: cell('navy', tri(u * 2), v), mid)
            if H.L == 0: grid([[p * V(1.02, 1, 1.02) + V(0, .03, 0) for p in R[0]], [p * V(1.02, 1, 1.02) - V(0, .13, 0) for p in R[0]]], lambda u, v: cell('gold', tri(u * 5), v), mid); grid([[p * V(.91, 1, .91) for p in r_] for r_ in R], lambda u, v: cell('navy', tri(u * 2), v), lambda m: m * V(3, 1, 3), dark=.2)
    for s in (1, -1): ranger.leg(s); ranger.arm(s, True, .08); assassin_2.shin(s, 0)


# ---------------------------------------------------------------- shoulders: domes, a strip, blue cloth with fur; the dragon on his left
def shoulders():
    ranger.shoulders(((-1.85, -2.0), (7.98, 7.86, 7.86), (-2.5, 9.55)), 1)
    for s in (1, -1):
        K = '.L' if s > 0 else '.R'; M = lambda x, y, z: V(x * s, y, z); up = M(.5, 1, 0); up /= np.linalg.norm(up); x = M(1, -.5, 0); x /= np.linalg.norm(x); b = np.stack([x, up, V(0, 0, 1)], 1); c = M(2.86, 7.75, 0); bind(rig.shoulder(K, .75))
        if H.L < 2: q = c - up * .6 + x * .16; grid([H.ring(q, 1.36, 1.44, 0, 180, pick(6, 3), 2.2, b), H.ring(q - up * .6 + x * .2, 1.46, 1.54, 0, 180, pick(6, 3), 2.2, b)], lambda u, v: cell('navy', .1 + .8 * tri(u * 2), .2 + .3 * v), q - x)
        if H.L < 2: arctic_ranger.tuft(c - up * 1.3 + x * .34, -up, 1.34, .5, pick(12, 6))
        if s > 0: dragon(K)


def dragon(K):
    """Its head, drawn on both sides as in the picture."""
    bind(rig.shoulder(K)); z = .1; R = pick([(2.62, 8.98, .36, .34), (3.0, 8.95, .56, .5), (3.42, 8.78, .55, .5), (3.78, 8.68, .4, .36), (4.06, 8.44, .33, .28), (4.32, 8.28, .2, .2)], [(2.7, 8.95, .45, .42), (3.4, 8.78, .55, .48), (4.32, 8.28, .24, .22)], [(2.8, 8.9, .5, .4), (4.3, 8.3, .2, .2)]); n = pick(8, 5, 3)
    T = lambda q: V(3.3, 8.95, .25) + (q - V(3.2, 8.75, z)) * 1.14; uv = lambda q: seen('dragon', V(3.2, 8.75, z) + (q - V(3.3, 8.95, .25)) / 1.14)     # a little larger than drawn
    P = [[T(V(x, y + h * math.sin(q), z + d * math.cos(q))) for q in np.linspace(0, 2 * math.pi, n + 1)] for x, y, h, d in R]; M_ = [T(V(x, y, z)) for x, y, _, _ in R]; laid(P, None, lambda m: V(m[0], float(np.interp(m[0], [q[0] for q in M_], [q[1] for q in M_])), .25), uv=uv)
    e = P[-1]; t = T(V(4.44, 8.2, z)); put([(e[i], e[i + 1], t) for i in range(n)], [tuple(uv(q) for q in (e[i], e[i + 1], t)) for i in range(n)], t - V(1, 0, 0), False)
    if H.L == 2: return
    for s in (1, -1):     # horns, and spikes at the cheek
        for a, t, r in (((3.1, 9.3, .26), (2.5, 10.1, .5), .17), ((2.75, 8.75, .36), (2.1, 8.98, .72), .16), ((2.95, 8.5, .36), (2.45, 8.38, .66), .13))[:pick(3, 1)]:
            a, t = (T(V(q[0], q[1], z + q[2] * s)) for q in (a, t)); m = (a + t) / 2 + V(0, -.1, .06 * s); tube([a, m, t] if H.L == 0 else [a, t], [r, r * .7, .01] if H.L == 0 else [r, .01], pick(4, 3), 'plate', 1, False)
    if H.L == 0:
        for x, y in ((3.3, 9.3), (2.95, 9.45)): tube([T(V(x, y, z)), T(V(x - .3, y + .3, z))], [.13, .01], 3, 'plate', 1, False)


# ---------------------------------------------------------------- hip plates, coat tails, tabard with ribbons
def skirt():
    H.part('Skirt'); mid = lambda m: V(0, m[1] + .3, 0); bind(rig.skirt); S = all_round(pick(14, 8, 5))
    if H.L < 2: grid([[wide(a, y, -.14) for a in S] for y in (5.1, 3.5)], lambda u, v: cell('dark', tri(u * 6), tri(v * 2)), mid)
    for s in (1, -1):
        T = pick((0, .25, .5, .75, 1), (0, .5, 1), (0, 1))     # the coat tails: longest in front
        def at(c, t): y = 4.6 + (float(np.interp(c, (0, .5, 1), (1.2, 1.95, 2.1))) - 4.6) * t; a0 = float(np.interp(y, (1.2, 4.6), (47, 40))); return wide(s * (a0 + (112 - a0) * c), y, .05 + (.06 * t * math.cos(c * 12) if H.L == 0 else 0))
        R = [[at(c, t) for c in T] for t in pick((0, .5, 1), (0, 1), (0, 1))]; grid(R, lambda u, v: cell('tail', .97 - .72 * min(u * 2.8, 1), .02 + .9 * v), mid)
        if H.L == 0: grid([[p * V(.95, 1, .95) for p in r] for r in R], lambda u, v: cell('plate', u, v), lambda m: m * V(2, 1, 2), dark=.25)
        B = pick((0, .33, .67, 1), (0, .5, 1), (0, 1))
        for i, (top, low) in enumerate(pick(((5.0, 4.3), (4.45, 3.7), (3.85, 3.1)), ((5.0, 4.1), (4.2, 3.1)), ((5.0, 3.2),))):     # three plates, each under the one above
            o = .2 - .05 * i; g = lambda c, y, k: wide(s * (36 + 5 * i + 104 * c), y - .12 * math.sin(math.pi * c), o + k); rows = [[g(c, top, 0) for c in B], [g(c, low, .08) for c in B]]; grid(rows, lambda u, v: cell('tas', .97 - .94 * tri(u * 2), .03 + .94 * v), mid)
            if H.L == 0: grid([rows[1], [p * V(.94, 1, .94) + V(0, .04, 0) for p in rows[1]]], lambda u, v: cell('gold', tri(u * 4), v), V(0, 9, 0), dark=.2)
    bind(rig.cloth('ClothFront')); Z = lambda y: 1.96 + .25 * (5.0 - y); uv = lambda q: seen('tab', V(q[0] * .98, q[1], 0))
    low = lambda u: 1.34 + .7 * abs(u); U = pick((-1, -.5, 0, .5, 1), (-1, 0, 1), (-1, 0, 1)); pt = lambda u, y: V((.72 + .1 * (5 - (y or low(u))) / 3) * u, y or low(u), Z(y or low(u)) + .08 - .08 * abs(u)); R = [[pt(u, y) for u in U] for y in pick((5.02, 3.9, 2.8, 0), (5.02, 0), (5.02, 0))]; laid(R, None, lambda m: m - V(0, 0, 2), False, uv=uv)
    if H.L == 0: laid([[p - V(0, 0, .08) for p in r] for r in R], None, lambda m: m + V(0, 0, 2), uv=lambda q: cell('plate', .5 + .4 * q[0], .5), dark=.25)
    if H.L < 2:
        for s in (1, -1):     # the blue ribbons beside it
            k = [V(x * s, y, Z(y) - .06 - .25 * max(x - .9, 0)) for x, y in ((.72, 5.0), (1.42, 5.0), (1.0, 3.2), (1.5, 3.2), (1.3, 2.9))]; put([(k[0], k[1], k[3]), (k[0], k[3], k[2]), (k[2], k[3], k[4])], [tuple(uv(k[i]) for i in t) for t in ((0, 1, 3), (0, 3, 2), (2, 3, 4))], V(0, 3.8, 0), False)


# ---------------------------------------------------------------- the cloak, edged with fur
LOW = 1.45
def cape():
    H.part('Cape'); hang = rig.cloth('ClothBack'); bind(lambda q: {'Chest': 1.0} if q[1] > 7.4 else rig.torso(q) if q[1] > 5.3 else hang(q)); n = pick(12, 6, 4); U = np.linspace(-1, 1, n + 1)
    X = lambda y: float(np.interp(y, (1.0, 5.2, 8.6), (3.85, 2.95, 2.3))); Z = lambda y: -float(np.interp(y, (1.0, 5.2, 7.0, 8.6), (3.45, 2.6, 2.35, 1.95))); P = lambda u, y: V(X(y) * u, y + (.1 * math.cos(u * 9) if y < 2 and H.L < 2 else 0), Z(y) + .55 * u * u + (.13 * math.cos(u * 14) * (8.6 - y) / 7 if H.L == 0 else 0))
    Y = pick((8.6, 6.9, 5.2, 3.4, LOW), (8.6, 5.2, LOW), (8.6, LOW)); R = [[P(u, y) for u in U] for y in Y]; away = lambda m: m + V(0, 0, 2); uv = lambda u, v: cell('cape', .01 + .98 * abs(2 * u - 1), .01 + .98 * (8.6 - Y[min(round(v * (len(Y) - 1)), len(Y) - 1)]) / (8.6 - LOW)); grid(R, uv, away)
    if H.L == 0: grid([[p + V(0, 0, .2) for p in r] for r in R], lambda u, v: cell('navy', tri(u * 4), v), lambda m: m - V(0, 0, 2), dark=.1)
    if H.L == 2: return
    m_ = pick(24, 8); zig = lambda i: (.13 if i % 2 else -.05) if H.L == 0 else 0; W = np.linspace(-1, 1, m_ + 1); f = lambda u, v: cell('fur', .03 + .94 * tri(u * 3), .1 + .85 * v)     # fur along the hem
    a = [P(u, LOW) + V(0, .06, -.06) for u in W]; c = [P(u, LOW) * V(1.03, 1, 1) + V(0, -.42 + zig(i), -.06) for i, u in enumerate(W)]; k = [(p + q) / 2 + V(0, 0, -.16) for p, q in zip(a, c)]; grid([a, k, c] if H.L == 0 else [a, c], f, away)
    if H.L == 0: grid([[p + V(0, 0, .28) for p in a], c], f, lambda m: m - V(0, 0, 2), dark=.12)
    for s in (1, -1):     # and up its sides
        Y2 = np.linspace(8.3, LOW - .35, pick(13, 4)); a = [P(s * .98, max(y, LOW)) * V(1, 0, 1) + V(0, y, -.05) for y in Y2]; c = [p + V((.36 + zig(i)) * s, 0, .22) for i, p in enumerate(a)]; grid([a, c], f, away)
        if H.L == 0: grid([[p + V(0, 0, .26) for p in a], c], f, lambda m: m - V(0, 0, 2), dark=.12)


# ---------------------------------------------------------------- fur collar
def collar():
    H.part('Collar'); bind(rig.only('Chest')); k = lambda a: abs(a - 180) / 142; A = np.linspace(38, 322, pick(19, 8, 5) + 1)
    def at(a, r, i=0): q = k(a); z_ = (.1 if i % 2 else -.05) if H.L == 0 else 0; return (el(a, 1.95, 1.9, 8.95 - .45 * q * q), el(a, 2.25, 2.35, 9.6 - .55 * q * q + z_), el(a, 2.62 - .1 * q, 2.85 - .55 * q, 9.05 - .6 * q * q), el(a, 2.5 - .2 * q, 2.78 - .6 * q, 8.0 - .2 * q * q + 1.6 * z_))[r]
    R = [[at(a, r, i) for i, a in enumerate(A)] for r in pick((0, 1, 2, 3), (1, 2, 3), (1, 3))]; grid(R, lambda u, v: cell('fur', .03 + .94 * tri(u * 3), v), lambda m: V(m[0] * .75, m[1] * .3 + 8.7 * .7, m[2] * .75))


# ---------------------------------------------------------------- belt, its golden plates, buckle; the discs
def belt():
    H.part('Belt')
    if H.L == 2: return
    bind(rig.torso); mid = lambda m: V(0, m[1], 0); f = lambda a, y, o=.12: wide(a, y, o); uv = lambda q: seen('torsoF', q); A = np.linspace(-44, 44, pick(6, 3) + 1); laid([[f(a, y) for a in A] for y in (5.45, 4.95)], None, mid, uv=uv); grid([[f(a, y) for a in np.linspace(44, 316, pick(10, 5) + 1)] for y in (5.42, 4.98)], lambda u, v: cell('strap', tri(u * 4), v), mid)
    for s in (1, -1): B = np.linspace(35 * s, 74 * s, pick(4, 2) + 1); R = [[f(a, y, .24) for a in B] for y in (5.52, 4.86)]; g = lambda q: V((.98 + 1.1 * (abs(math.degrees(math.atan2(q[0], q[2]))) - 35) / 39 * .95 + .15) * -1, q[1], 0); laid(R, None, mid, uv=lambda q: seen('torsoF', g(q)))
    n = pick(12, 6)
    bind(rig.only('Chest'))
    for s in (1, -1):
        c = V(1.68 * s, 7.98, 2.08); o = V(.3 * s, .1, 1); o /= np.linalg.norm(o); g = paladin.axes(o); Q_ = np.linspace(0, 2 * math.pi, n + 1); e = [c + g @ V(.47 * math.cos(q), .47 * math.sin(q), 0) for q in Q_]; w = lambda q: cell('disc', .5 + .46 * math.cos(q), .5 - .46 * math.sin(q))
        put([(e[i], e[i + 1], c + o * .16) for i in range(n)], [(w(Q_[i]), w(Q_[i + 1]), cell('disc', .5, .5)) for i in range(n)], c - o * 3, False)
        if H.L == 0: grid([e, [p - o * .3 for p in e]], lambda u, v: cell('gold', tri(u * 4), v), c - o * .15, dark=.15)


# ---------------------------------------------------------------- head, hair
def head(): H.head(True)
def hair():
    fighter_2.short(ENDS, [-180, -148, -124, -110, -100, -94, -57, -52, -46, -31, -20, 0, 5, 9, 16, 40, 46, 52, 58, 94, 100, 110, 124, 148, 180], [-180, -136, -96, -57, -42, -25, 0, 9, 18, 46, 58, 96, 136, 180], (.95, .93, .97))
    if H.L == 2: return
    if H.L == 0:
        bind(rig.only('Head'))
        for q, m, t, w in (((-.85, 13.75), (-.72, 14.25), (-.1, 14.62), .4), ((.1, 13.85), (.62, 14.16), (1.0, 14.5), .36), ((1.0, 13.6), (1.75, 13.5), (2.35, 13.68), .42), ((-1.3, 13.4), (-2.05, 13.16), (-2.7, 13.22), .42), ((1.95, 12.9), (2.55, 12.42), (3.05, 12.4), .44), ((-2.1, 12.7), (-2.6, 12.05), (-3.05, 11.85), .44), ((2.3, 12.0), (2.66, 11.6), (3.02, 11.42), .38)):     # locks that stand off
            z = lambda p, k: V(*p, k); tube([z(q, 0), z(m, 0), z(t, -.1)], [w, w * .62, .01], 5, 'strands', .6, False, 1, 0, V(0, 0, 1))
    paladin.ears()


if __name__ == '__main__':
    if len(sys.argv) > 1: painted(sys.argv[1])
    H.OUT = OUT; H.save(flat.build((body, shoulders, skirt, cape, collar, belt, head, hair)))
