# The male cleric: white breastplate over chain mail, horned shoulder plates with ice crystals, silver stars at belt and shoulder, white tabard and coat tails, full white cloak with a blue inside, silver on arms and legs, short silver hair, on the skeleton of rig.py. Parts: Body, Shoulders, Skirt, Cape, Belt, Head, Hair; levels near, raid, far.
#   python3 tools/characters/cleric_3.py PICTURE     PICTURE: front and back drawn on template/hero_template.png; writes assets/characters/cleric_3.png and cleric_3.glb
#   python3 tools/characters/cleric_3.py             only the model
# The cloak is whole and wide; the picture from behind shows it parted in the middle. He wears the first forest ranger's legs, arms and cloak in his own paint.
import os, sys, math
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rig, paint, flat, plate_hero as H, paladin, forest_ranger as ranger, forest_ranger_3, assassin_2, fighter_2, archer, paladin_2
from rig import V
from plate_hero import put, grid, bind, pick, cell, tube
from flat import seen, round_, laid, el, tri, all_round
from paladin_2 import P, Q
OUT = os.path.dirname(os.path.abspath(__file__)) + '/../../assets/characters/cleric_3'
FLAT = {'torsoF': ('f', (400, 745, 890, 1200), (330, 306)), 'torsoB': ('b', (358, 745, 848, 1200), (330, 306)), 'hairF': ('f', (335, 180, 955, 735), (320, 286)), 'hairB': ('b', (293, 180, 913, 735), (320, 286)), 'tab': ('f', (564, 1128, 726, 1452), (110, 220)), 'padF': ('f', (255, 690, 505, 895), (160, 132)), 'padB': ('b', (213, 690, 463, 895), (160, 132)), 'badge': ('f', (746, 784, 892, 924), (100, 96)), 'clasp': ('f', (574, 1048, 716, 1182), (110, 104))}
CUT = {
    'vambrace': Q('f', (190, 222), (275, 320), (212, 510), (102, 520), (96, 136)), 'cuff': Q('f', (116, 534), (200, 522), (178, 582), (90, 598), (72, 48)), 'wrap': Q('f', (278, 325), (355, 372), (272, 522), (222, 500), (72, 92)), 'sleeve': Q('f', (262, 215), (425, 232), (385, 335), (288, 300), (96, 64)), 'lame': Q('f', (255, 72), (430, 85), (400, 122), (238, 118), (112, 36)), 'cop': Q('b', (190, 215), (310, 215), (330, 325), (205, 320), (72, 64)),
    'boot': Q('b', (456, 1012), (638, 1012), (632, 1128), (456, 1128), (120, 80)), 'foot': Q('f', (520, 1138), (672, 1150), (680, 1236), (470, 1236), (136, 60)), 'heel': Q('b', (475, 1140), (625, 1140), (630, 1236), (475, 1236), (80, 48)), 'shin': Q('f', (532, 975), (732, 975), (708, 1130), (525, 1108), (120, 96)), 'knee': Q('f', (520, 768), (706, 768), (706, 948), (520, 948), (96, 92)), 'thigh': Q('f', (545, 672), (712, 672), (712, 800), (560, 800), (110, 80)),
    'pouch': Q('f', (524, 388), (614, 400), (606, 518), (516, 520), (80, 92)), 'ice': Q('f', (600, 776), (626, 818), (592, 858), (576, 815), (32, 32)), 'mail': Q('f', (560, 230), (760, 260), (760, 420), (560, 420), (96, 80)),
}
MADE = {'face': (400, 347), 'dark': (32, 32), 'steel': (32, 16), 'strap': (64, 16), 'collar': (130, 40), 'hip': (120, 48), 'hip2': (120, 48), 'cape': (112, 304), 'tail': (90, 200), 'blue': (96, 160), 'strands': (96, 120)}
flat.setup(FLAT, CUT, MADE, {'torsoF': (V(0, 7, 0), V(.92, 1, 1)), 'torsoB': (V(0, 7, 0), V(.92, 1, 1)), 'hairF': (V(0, 11.8, 0), V(.92, .96, 1)), 'hairB': (V(0, 11.8, 0), V(.92, .96, 1))}, (), {'hair': 'strands', 'pants': 'dark', 'skin': 'dark', 'glove': 'dark', 'gold': 'steel', 'bootcuff': 'boot', 'leather': 'steel'})

# the end of the hair round the head: angle (0 in front, 90 his left), height; the face in the picture, where no hair is
BACK = [(94, 10.95), (100, 10.3), (108, 9.85), (118, 9.7), (130, 9.45), (142, 9.65), (155, 9.35), (168, 9.55), (180, 9.35)]
ENDS = [(-a, y) for a, y in BACK[::-1]] + [(-80, 11.0), (-62, 10.9), (-52, 10.35), (-44, 11.0), (-38, 11.25), (-24, 11.9), (-19, 11.0), (-11, 12.2), (3, 12.5), (13, 12.15), (24, 12.45), (34, 12.05), (40, 10.95), (46, 11.35), (53, 10.15), (62, 10.85), (80, 11.0)] + BACK
FACE = [(440, 605), (500, 592), (540, 592), (556, 690), (562, 560), (612, 534), (700, 435), (722, 575), (770, 380), (800, 330), (865, 268), (900, 300), (935, 385), (950, 350), (1010, 305), (1045, 350), (1082, 500), (1072, 590), (1110, 510), (1118, 720), (1170, 600), (1240, 580), (1400, 700), (1400, 1000), (300, 1000), (300, 700)]
NAPE = [(340, 590), (410, 592), (470, 700), (535, 800), (610, 815), (1000, 815), (1060, 760), (1110, 690), (1150, 590), (1260, 590), (1260, 1000), (340, 1000)]


def painted(path):
    from PIL import Image, ImageDraw, ImageFilter
    pic = flat.pictures(path); im = Image.fromarray; rs = np.random.RandomState(4); cut = flat.straight(pic, CUT); u8 = lambda q: im(np.clip(q, 0, 255).astype('uint8')); blur = lambda q, r: np.array(u8(q).filter(ImageFilter.GaussianBlur(r))).astype(float)
    for k, (p, b, wh) in FLAT.items():
        a = (pic[p][0] if k in ('badge', 'clasp', 'tab') else pic[p][1]).copy(); m = flat.MID[p]
        if k == 'torsoF': a[740:915, 738:900] = a[740:915, 2 * m - 899:2 * m - 737][:, ::-1]     # without the star on the cloak, which stands off
        if k == 'torsoB': a[900:1086, 350:498] = np.tile(a[900:1086, 502:552], (1, 3, 1))[:, :148]; a[900:1086, 2 * m - 497:2 * m - 349] = a[900:1086, 350:498][:, ::-1]; a[970:1086, 350:498] = np.tile(a[970:1086, 510:560], (1, 3, 1))[:, :148]     # no cloak painted on his back
        if k in ('hairF', 'hairB'): f = Image.new('L', (1248, 1664), 255); ImageDraw.Draw(f).polygon([P(*c, 180) for c in (FACE if p == 'f' else NAPE)], fill=0); f = blur(np.array(f.filter(ImageFilter.MinFilter(9))), 3)[b[1]:b[3], b[0]:b[2], None] / 255; h = forest_ranger_3.tresses(rs, b[2] - b[0], b[3] - b[1], tone=(206, 204, 204), line_=(150, 146, 152)); a[b[1]:b[3], b[0]:b[2]] = np.clip(a[b[1]:b[3], b[0]:b[2]] * f + h * (1 - f), 0, 255)     # painted hair where the picture shows skin
        cut[k] = im(a).crop(b).resize(wh, Image.LANCZOS)
    cut['strands'] = u8(forest_ranger_3.tresses(rs, 288, 120, tone=(206, 204, 202), line_=(140, 136, 142))[:, 96:192])
    for k in ('collar', 'hip', 'hip2'):     # white plates with a line along the rim and a rivet
        w, h = MADE[k]; n = blur(np.array(im((rs.rand(5, 9) * 255).astype('uint8')).resize((w, h), Image.BICUBIC)), 1)[:, :, None] / 255 - .5; y, x = np.mgrid[0:h, 0:w]; a = np.array((224, 221, 219)) * (1 + .1 * n - .1 * (y / h)[:, :, None]) + np.array((-16, -12, 2)) * np.clip(n * 3, 0, 1); e = np.minimum(w - 1 - x, np.minimum(y, h - 1 - y) if k == 'collar' else h - 1 - y)
        a[(e > 5) & (e < 8)] = (164, 154, 152); a[e < 2] = (92, 80, 76); i = u8(a); ImageDraw.Draw(i).ellipse((w - 24, h // 2 - 4, w - 16, h // 2 + 4), fill=(206, 202, 200), outline=(112, 100, 96)); cut[k] = i
    def cloth(c, k=.4): q = archer.cloth(rs, c); return np.array(c) + (q - q.mean((0, 1))) * k
    q = np.array(u8(cloth((226, 223, 218))).crop((60, 0, 172, 318)).resize((112, 304), Image.LANCZOS)).astype(float); q[286:289] *= .6; q[289:] = q[289:] * .4 + np.array((212, 206, 200)) * .6; q[301:] *= .5; cut['cape'] = u8(q)     # a border along the hem
    q = np.array(u8(cloth((226, 223, 220))).crop((30, 0, 230, 318)).resize((90, 200), Image.LANCZOS)).astype(float); e = np.minimum(np.arange(90)[None, :], 199 - np.arange(200)[:, None]); q[e < 8] = (208, 202, 198); q[(e > 7) & (e < 10)] = (128, 118, 118); q[e < 2] = (84, 72, 70); cut['tail'] = u8(q)
    cut['blue'] = u8(cloth((96, 120, 142), .5)).crop((60, 0, 172, 300)).resize((96, 160), Image.LANCZOS); q = blur(rs.rand(32, 32) * 255, 3); q = (q - q.mean())[:, :, None]; cut['dark'] = u8(np.array([70, 66, 68]) + q * .8)
    v = np.linspace(-1, 1, 16)[:, None, None]; cut['steel'] = u8(np.array([206, 202, 202]) - 54 * np.abs(v + .15) + 14 * rs.rand(1, 4, 1).repeat(8, 1)); q = blur(rs.rand(16, 64) * 255, 2); q = (q - q.mean())[:, :, None]; cut['strap'] = u8(np.array([112, 78, 64]) * (1.05 - .5 * np.abs(v) ** 5) + q * .6)
    cut['face'] = paint.face(*MADE['face'], rs, **{**paint.MAN, 'hair': (150, 144, 142)}); flat.sheet(cut, OUT + '.png')


# ---------------------------------------------------------------- body: breastplate and mail, high collar, legs and arms with plates
trunk, wide = ranger.trunk, assassin_2.wide
def spike(ring_, tip, name='steel'): c = sum(ring_) / len(ring_); n = len(ring_); put([(ring_[i], ring_[(i + 1) % n], tip) for i in range(n)], [(cell(name, .1, .2), cell(name, .9, .35), cell(name, .5, .5))] * n, c + (c - tip) * .5, False)
def body():
    H.part('Body'); bind(rig.torso); mid = lambda m: V(0, m[1], 0); A = all_round(pick(16, 8, 4)); round_(trunk, pick((8.9, 8.2, 7.4, 6.5, 5.7, 4.95), (8.9, 7.6, 6.1, 4.95), (8.7, 4.95)), 'torsoF', 'torsoB', A, mid)
    N_ = all_round(pick(12, 6, 4)); nk = lambda a, r, y: el(a, r, r * .94, y); uv = lambda u, v: cell('face', .04 + .04 * tri(u * 3), .7); grid([[nk(a, r, y) for a in N_] for y, r in ((9.3, 1.2), (8.5, 1.3))], uv, mid)
    if H.L < 2:
        B = np.linspace(18, 342, pick(13, 7)); grid([[nk(a, r, y - .3 * max(0, 1 - min(a, 360 - a) / 60)) for a in B] for y, r in ((9.15, 1.36), (8.4, 1.5))], lambda u, v: cell('dark', tri(u * 2), v), mid); C = np.linspace(36, 324, pick(13, 7)); c = lambda a, r, y: el(a, r, r * .98, y + .14 * max(0, -math.cos(math.radians(a))))     # black collar, and the high one of plate round it
        R = [[c(a, r, y) for a in C] for y, r in ((9.25, 1.78), (8.75, 1.84), (8.4, 2.15))]; grid(R, lambda u, v: cell('collar', 1 - tri(u * 2), v), mid, smooth=False)
        if H.L == 0: grid([R[0], [p * V(.93, 1, .93) for p in R[0]], [p * V(.9, 1, .9) - V(0, .6, 0) for p in R[0]]], lambda u, v: cell('collar', 1 - tri(u * 2), .1 + .7 * v), lambda m: m * V(2, 1, 2), dark=.25)
    bind(rig.skirt)
    if H.L == 2: grid([[wide(a, y, -.05) for a in N_] for y in (5.0, 3.6)], lambda u, v: cell('mail', tri(u * 4), v), mid)
    for s in (1, -1):
        K = '.L' if s > 0 else '.R'; x = 1.6 * s; n = pick(10, 6, 4); ranger.leg(s); ranger.arm(s); assassin_2.shin(s, 0)
        if H.L == 2: continue
        bind(rig.leg(K)); T = np.linspace(-80, 80, pick(5, 3)); R = [[V(x + math.sin(math.radians(q)) * r, y - k * abs(q) / 80, math.cos(math.radians(q)) * r * 1.06) for q in T] for y, r, k in ((4.25, 1.16, .55), (2.95, 1.24, 0))]; grid(R, lambda u, v: cell('thigh', .03 + .94 * (u if s < 0 else 1 - u), .03 + .94 * v), lambda m: V(x, m[1], 0), smooth=False)     # plate on the thigh
        sh, e = rig.AT['Arm' + K], rig.AT['Fore' + K]; d = np.linalg.norm(e - sh); ua = (e - sh) / d; o = np.cross(ua, V(0, 0, 1)); o /= np.linalg.norm(o); z = np.cross(o, ua); c = sh + ua * d * .55; bind(rig.arm(K))
        if H.L: continue
        fighter_2.elbow(s); bind(rig.arm(K)); arc = lambda t, r: [c + ua * t + (o * math.cos(q) + z * math.sin(q)) * r for q in np.linspace(0, 2 * math.pi, 9)]; grid([arc(-.5, .88), arc(-.12, .9)], lambda u, v: cell('dark', tri(u * 2), v), lambda m: c + ua * ((m - c) @ ua)); grid([arc(-.12, .93), arc(.14, .94)], lambda u, v: cell('strap', tri(u * 2), v), lambda m: c + ua * ((m - c) @ ua))     # black sleeve, strap
        bind(rig.leg(K)); grid([[V(x + math.sin(q) * r, y, math.cos(q) * r) for q in np.linspace(math.pi * .4, math.pi * 1.6, 7)] for y, r in ((3.15, 1.17), (2.9, 1.2))], lambda u, v: cell('strap', tri(u * 2), v), lambda m: V(x, m[1], 0))     # strap behind the thigh


# ---------------------------------------------------------------- shoulders: the ranger's domes, with horns and ice
def shoulders():
    ranger.shoulders(((-1.9, -1.95), (7.55, 7.75, 7.85), (-2.62, 8.9)), 2)
    if H.L == 2: return
    for s in (1, -1):
        K = '.L' if s > 0 else '.R'; M = lambda x, y, z: V(x * s, y, z); bind(rig.shoulder(K)); spike([M(3.25, 8.72, .5), M(3.25, 8.72, -.5), M(3.95, 8.25, -.45), M(3.95, 8.25, .45)], M(4.15, 9.2, 0)); spike([M(2.15, 8.55, .62), M(2.15, 8.55, -.62), M(2.85, 8.95, -.5), M(2.85, 8.95, .5)], M(2.2, 9.5, 0))     # horns
        if H.L: continue
        for z in (1, -1): k = [M(3.72, 8.42, .78 * z), M(4.3, 8.02, .42 * z), M(4.1, 7.72, .86 * z), M(3.72, 7.98, 1.12 * z)]; t = M(4.22, 8.15, .96 * z); put([(k[i], k[(i + 1) % 4], t) for i in range(4)], [tuple(cell('ice', *q) for q in (((.5, 0), (1, .5), (.5, 1), (0, .5))[i], ((.5, 0), (1, .5), (.5, 1), (0, .5))[(i + 1) % 4], (.5, .5))) for i in range(4)], M(3.2, 7.9, .4 * z), False)


# ---------------------------------------------------------------- mail below the belt, hip plates, coat tails, tabard
def skirt():
    H.part('Skirt'); mid = lambda m: V(0, m[1] + .3, 0); bind(rig.skirt)
    if H.L < 2:
        A = [a for a in all_round(pick(16, 8))]; M = [[wide(a, y, -.12) for a in A] for y in pick((5.1, 4.3, 3.55), (5.1, 3.55))]; grid(M, lambda u, v: cell('mail', tri(u * 8), tri(v * 1.5)), mid)
        if H.L == 0: low = [[wide(a, y, o) for a in A] for y, o in ((3.62, -.1), (3.4, -.08), (3.5, -.5))]; grid(low, lambda u, v: cell('steel', tri(u * 6), v), mid)
    for s in (1, -1):     # the tails of the coat
        T = pick((0, .2, .4, .6, .8, 1), (0, .5, 1), (0, 1)); rows = pick((0, .35, .7, 1), (0, .5, 1), (0, 1))
        def at(c, t): hem = float(np.interp(c, (0, .25, 1), (1.05, 1.45, 1.6))); y = 5.0 + (hem - 5.0) * t; a0 = float(np.interp(y, (1.0, 3.0, 5.0), (52, 46, 32))); return wide(s * (a0 + (158 - a0) * c), y, .06 + (.07 * t * math.cos(c * 15) if H.L == 0 else 0))
        R = [[at(c, t) for c in T] for t in rows]; grid(R, lambda u, v: cell('tail', .02 + .96 * u, .02 + .96 * v), mid)
        if H.L == 0: grid([[p * V(.95, 1, .95) for p in r] for r in R], lambda u, v: cell('blue', u, v), lambda m: m * V(2, 1, 2), dark=.12)
    if H.L < 2: paladin_2.hip_plate('hip2', 40, 5, 4.5, 3.45, .1, .2)
    paladin_2.hip_plate('hip', 34, 3, 5.05, pick(4.15, 4.15, 3.7), .1, .32)
    bind(rig.cloth('ClothFront')); U = pick((-1, -.5, 0, .5, 1), (-1, 0, 1), (-1, 0, 1)); Z = lambda y: 1.98 + .25 * (5.0 - y); low_ = lambda u: 1.5 + .68 * abs(u); pt = lambda u, y: V(.76 * u, y or low_(u), Z(y or low_(u)) - .1 * abs(u) + (.04 * math.cos(u * 6) if H.L == 0 else 0)); R = [[pt(u, y) for u in U] for y in pick((4.9, 4.0, 3.0, 0), (4.9, 0), (4.9, 0))]
    laid(R, None, lambda m: m - V(0, 0, 2), False, uv=lambda q: seen('tab', V(q[0] * .98, q[1], 0)))
    if H.L == 0: laid([[p - V(0, 0, .1) for p in r] for r in R], None, lambda m: m + V(0, 0, 2), uv=lambda q: cell('blue', .5 + .5 * q[0], .5), dark=.15)


def cloak():
    ranger.cape('blue', .1, 1.15, 1.25, False); bind(rig.only('Chest')); U = np.linspace(-1, 1, pick(12, 6, 3) + 1)     # and on up to the collar
    grid([[el(180 - 72 * u, 1.98, 1.84, 8.95) for u in U], [el(180 - 76 * u, 2.26, 2.24, 8.66) for u in U], [V(2.22 * u, 8.1, -2.16 + .5 * u * u + (.13 * math.cos(u * 14) * .015 if H.L == 0 else 0)) for u in U]], lambda u, v: cell('cape', .04 + .92 * tri(u * (4 if H.L < 2 else 3)), .05 - .05 * v), lambda m: m * V(.5, 1, .5) - V(0, .6, 0))


# ---------------------------------------------------------------- belt, stars, pouches
def star(name, c, tips, r, z, i_=11):
    """A raised star with its ring. c: its middle in the picture, tips: how far it reaches up, right, down, left, r: the ring, i_: how far its inner corners reach, all in dots of the picture."""
    at = lambda x, y, d: V((c[0] + x - 645) / flat.DOT, (flat.FEET - c[1] - y) / flat.DOT, z + d); w = lambda p: seen(name, p); k = [(0, -tips[0]), (tips[1], 0), (0, tips[2]), (-tips[3], 0)]; o = []
    for j, p in enumerate(k): o += [p, ((i_, -i_), (i_, i_), (-i_, i_), (-i_, -i_))[j]]
    E = [at(*p, .1 if j % 2 else .06) for j, p in enumerate(o)]; t = at(0, 0, .24); put([(E[j], E[(j + 1) % 8], t) for j in range(8)], [(w(E[j]), w(E[(j + 1) % 8]), w(t)) for j in range(8)], t - V(0, 0, 3), False)
    if r: m = 12; e = [at(r * math.cos(q), r * math.sin(q), .03) for q in np.linspace(0, 2 * math.pi, m + 1)]; put([(e[j], e[j + 1], at(0, 0, .05)) for j in range(m)], [(w(e[j]), w(e[j + 1]), w(at(0, 0, 0))) for j in range(m)], t - V(0, 0, 3), False); grid([e, [p - V(0, 0, .2) for p in e]], lambda u, v: cell('steel', tri(u * 4), v), t - V(0, 0, .2), dark=.15)


def belt():
    H.part('Belt'); bind(rig.torso); mid = lambda m: V(0, m[1], 0)
    if H.L == 2: return
    A = all_round(pick(16, 8)); f = lambda a, y: wide(a, y, .14); round_(f, (5.42, 4.72), 'torsoF', 'torsoB', A, mid)
    if H.L == 0: grid([[f(a, 5.42) for a in A], [f(a, 5.42) * V(.93, 1, .92) for a in A]], lambda u, v: cell('steel', tri(u * 6), v), V(0, 5, 0)); grid([[f(a, 4.72) for a in A], [f(a, 4.72) * V(.93, 1, .92) for a in A]], lambda u, v: cell('steel', tri(u * 6), v), V(0, 6, 0), dark=.25)
    for a in (-46, 46) + ((-72, 72) if H.L == 0 else ()): ranger.pouch(wide(a, 5.0, .42), V(.82, 1.0, .5), rig.torso)
    if H.L: return
    star('clasp', (645, 1116), (60, 62, 58, 64), 46, 1.84); bind(rig.only('Chest')); star('badge', (819, 854), (62, 64, 64, 64), 42, 2.02); star('torsoF', (645, 876), (38, 34, 62, 34), 0, 1.86)


# ---------------------------------------------------------------- head, hair
def head(): H.head(True)
def hair():
    fighter_2.short(ENDS, [-180, -142, -108, -99, -94, -52, -38, -24, -19, -11, 3, 13, 34, 40, 53, 94, 99, 108, 142, 180], [-180, -120, -96, -62, -38, -11, 3, 34, 62, 96, 120, 180], (.95, .93, 1))
    if H.L == 2: return
    if H.L == 0:     # locks that stand off
        bind(rig.only('Head'))
        for q, t, w in (((.75, 13.9, .1), (.2, 14.75, .1), .32), ((-1.55, 13.35, .1), (-2.5, 13.72, -.1), .34), ((-2.25, 12.45, .1), (-3.2, 11.95, -.1), .42), ((2.25, 12.35, .1), (3.2, 11.85, -.1), .42), ((-2.4, 11.45, 0), (-3.05, 10.8, -.2), .36), ((2.4, 11.4, 0), (2.95, 10.8, -.2), .34)):
            q, t = V(*q), V(*t); d = (t - q) / np.linalg.norm(t - q); u = np.cross(d, V(0, 0, 1)); u /= np.linalg.norm(u); spike([q + u * w, q + V(0, 0, w * 1.5), q - u * w, q - V(0, 0, w * 1.5)], t + u * 0, 'strands')
    paladin.ears()


if __name__ == '__main__':
    if len(sys.argv) > 1: painted(sys.argv[1])
    H.OUT = OUT; H.save(flat.build((body, shoulders, skirt, cloak, belt, head, hair)))
