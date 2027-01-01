# The male thief: long black leather coat with gold edges and a compass star on the sleeve, two straps across the chest, belt with five pouches, straps and plates at the knees, gauntlets, laced boots, short dark brown hair, on the skeleton of rig.py. Parts: Body, Coat, Collar, Belt, Head, Hair; levels near, raid, far.
#   python3 tools/characters/thief_2.py PICTURE     PICTURE: front and back drawn on template/hero_template.png; writes assets/characters/thief_2.png and thief_2.glb
#   python3 tools/characters/thief_2.py             only the model
import os, sys, math
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rig, paint, flat, plate_hero as H, paladin, pirate_2, astrologer_2, forest_ranger as ranger, assassin_2, fighter_2, wash
from rig import V
from plate_hero import put, grid, bind, pick, cell, tube
from flat import seen, laid, el, tri, all_round
OUT = os.path.dirname(os.path.abspath(__file__)) + '/../../assets/characters/thief_2'
FLAT = {'torsoF': ('f', (400, 725, 890, 1130), (340, 281)), 'torsoB': ('b', (358, 725, 848, 1130), (340, 281)), 'hairF': ('f', (325, 165, 965, 735), (320, 285)), 'hairB': ('b', (283, 165, 923, 735), (320, 285)), 'hips': ('f', (430, 1095, 860, 1245), (230, 80)), 'coatB': ('b', (275, 1090, 931, 1405), (300, 144))}
CUT = {
    'sleeve': ('f', ((300, 850), (420, 880), (385, 960), (260, 930)), (120, 90)), 'vambrace': ('f', ((206, 980), (350, 1034), (303, 1140), (188, 1116)), (120, 130)), 'wrap': ('f', ((296, 1012), (346, 1036), (306, 1126), (268, 1124)), (60, 90)), 'cuff': ('f', ((190, 1134), (246, 1136), (236, 1176), (180, 1180)), (72, 50)),
    'pants': ('f', ((512, 1172), (600, 1172), (600, 1240), (512, 1240)), (90, 70)), 'bootcuff': ('f', ((436, 1426), (570, 1426), (570, 1464), (436, 1464)), (130, 44)), 'boot': ('b', ((394, 1466), (512, 1466), (510, 1510), (396, 1510)), (100, 44)), 'lace': ('f', ((446, 1472), (540, 1472), (530, 1534), (436, 1530)), (90, 60)), 'heel': ('b', ((425, 1530), (515, 1530), (515, 1598), (415, 1598)), (80, 50)), 'foot': ('f', ((430, 1530), (556, 1526), (560, 1588), (402, 1596)), (136, 72)), 'knee': ('f', ((452, 1318), (546, 1318), (546, 1396), (452, 1396)), (84, 70)),
    'strap': ('b', ((500, 1054), (705, 1052), (705, 1086), (500, 1090)), (150, 28)), 'buckle': ('f', ((598, 1058), (664, 1058), (664, 1118), (598, 1118)), (66, 60)), 'pouch': ('b', ((408, 1038), (492, 1036), (488, 1138), (406, 1134)), (80, 92)), 'star': ('f', ((930, 786), (1014, 786), (1014, 878), (930, 878)), (84, 90)), 'little': ('f', ((624, 752), (660, 752), (660, 792), (624, 792)), (48, 48)), 'epaulet': ('f', ((376, 728), (466, 720), (472, 740), (386, 752)), (96, 28)),
    'tail': ('f', ((886, 1142), (806, 1152), (912, 1430), (980, 1352)), (110, 200)), 'high': ('b', ((545, 654), (660, 654), (660, 738), (545, 738)), (110, 80)), 'lapel': ('f', ((472, 698), (533, 712), (552, 782), (500, 748)), (56, 80)),
}
MADE = {'face': (400, 347), 'black': (64, 64), 'violet': (64, 64), 'gold': (32, 16), 'strands': (80, 100)}
flat.setup(FLAT, CUT, MADE, {'torsoF': (V(0, 7, 0), V(.95, 1, 1)), 'torsoB': (V(0, 7, 0), V(.95, 1, 1)), 'hairF': (V(0, 11.8, 0), V(.92, .96, 1)), 'hairB': (V(0, 11.8, 0), V(.92, .96, 1)), 'coatB': (V(0, 3.5, 0), V(.92, .97, 1)), 'hips': (V(0, 4.3, 0), V(.88, 1, 1))}, (), {'hair': 'strands', 'steel': 'gold', 'leather': 'strap', 'skin': 'black', 'glove': 'black'})

BACK = [(94, 11.2), (100, 11.15), (110, 11.05), (124, 10.85), (136, 10.2), (148, 9.9), (180, 9.85)]
ENDS = [(-a, y) for a, y in BACK[::-1]] + [(-80, 11.0), (-68, 10.3), (-62, 10.7), (-57, 11.25), (-47, 11.75), (-42, 11.15), (-35, 11.65), (-22, 12.1), (-19, 11.5), (-14, 11.0), (-7, 11.65), (-3, 11.4), (8, 11.95), (15, 12.42), (41, 12.45), (46, 11.4), (51, 11.85), (57, 10.75), (62, 10.75), (68, 10.3), (80, 11.0)] + BACK
FACE = [(440, 660), (462, 640), (464, 580), (461, 549), (470, 517), (507, 461), (515, 530), (557, 455), (589, 415), (587, 492), (600, 545), (639, 467), (632, 502), (657, 486), (695, 430), (701, 394), (770, 394), (795, 455), (789, 505), (806, 455), (823, 517), (817, 580), (830, 640), (850, 660), (960, 660), (960, 800), (325, 800), (325, 660)]
NAPE = [(283, 530), (362, 540), (392, 615), (415, 640), (442, 655), (500, 648), (700, 648), (762, 655), (800, 636), (828, 588), (848, 536), (923, 530), (923, 800), (283, 800)]
DARK = (62, 62, 64)
FILL = {'torsoF': ([(470, 752), (598, 752), (598, 808), (684, 808), (684, 752), (770, 752), (846, 790), (848, 900), (844, 990), (846, 1050), (444, 1050), (444, 990), (436, 930), (440, 850), (446, 790)], DARK), 'torsoB': ([(450, 740), (756, 740), (816, 800), (820, 930), (802, 1000), (806, 1040), (398, 1040), (406, 1000), (388, 930), (390, 800)], DARK), 'hips': ([(500, 1108), (790, 1108), (800, 1160), (790, 1236), (500, 1236), (490, 1160)], DARK),
        'coatB': ([(395, 1096), (810, 1096), (870, 1230), (920, 1352), (800, 1362), (640, 1390), (603, 1210), (566, 1390), (400, 1366), (286, 1350), (340, 1210)], DARK)}


def painted(path):
    rs = np.random.RandomState(4); cut = wash.patches(path, FLAT, CUT, rs, (FACE, NAPE, (88, 78, 70), (48, 42, 38)), FILL)
    cut['black'] = wash.even(rs, (60, 60, 62), 64, 64, 1.1); cut['violet'] = wash.even(rs, (74, 76, 92), 64, 64, 1.2); cut['gold'] = wash.metal(rs, (196, 160, 104)); cut['face'] = paint.face(*MADE['face'], rs, **{**paint.MAN, 'hair': (48, 40, 36), 'thick': .14}); flat.sheet(cut, OUT + '.png')


# ---------------------------------------------------------------- body
trunk, wide, tag = ranger.trunk, assassin_2.wide, pirate_2.tag
def body():
    H.part('Body'); bind(rig.torso); mid = lambda m: V(0, m[1], 0); A = all_round(pick(16, 8, 4)); Y = pick((8.9, 8.2, 7.4, 6.5, 5.7, 4.95), (8.9, 7.6, 6.1, 4.95), (8.7, 4.95))
    for lo, hi, name in ((-90, 90, 'torsoF'), (90, 270, 'torsoB')): U = np.linspace(lo, hi, len(A) // 2 + 1); laid([[trunk(a, y) for a in U] for y in Y], None, mid, uv=lambda q, name=name: seen(name, q))
    N_ = all_round(pick(12, 6, 4)); nk = lambda a, r, y: el(a, r, r * .94, y); grid([[nk(a, r, y) for a in N_] for y, r in ((9.3, 1.2), (8.5, 1.3))], lambda u, v: cell('face', .04 + .04 * tri(u * 3), .55), mid)
    if H.L == 0: grid([[nk(a, r, y) for a in N_] for y, r in ((9.0, 1.42), (8.2, 1.5))], lambda u, v: cell('black', tri(u * 2), v), mid); tag('little', 0, 8.68, .17, .19, .06, lambda a, y, o: nk(a, 1.5 + o, y))
    bind(rig.skirt); n = pick(7, 4, 3)
    for lo, hi in ((-90, 90), (90, 270)): laid([[wide(a, y, -.14) for a in np.linspace(lo, hi, n + 1)] for y in pick((5.2, 4.4, 3.6), (5.2, 3.6), (5.2, 3.6))], None, mid, uv=(lambda q: seen('hips', q)) if lo < 0 else lambda q: cell('pants', .5 + q[0] / 6, (5.2 - q[1]) / 1.7))
    for s in (1, -1):
        K = '.L' if s > 0 else '.R'; M = lambda x, y, z: V(x * s, y, z); ranger.leg(s, True); ranger.arm(s, True, .04)
        if H.L < 2: bind(rig.leg(K)); x = 1.6 * s; q_ = np.radians(np.linspace(-58, 58, pick(5, 3))); grid([[V(x + math.sin(q) * r, y, z + math.cos(q) * r) for q in q_] for y, r, z in ((1.5, .84, .0), (.95, .83, .04), (.5, .9, .1))[:pick(3, 2)]], lambda u, v: cell('lace', u if s < 0 else 1 - u, v), lambda m: V(x, m[1], 0))
        if H.L == 0:     # the strap round the thigh, the flap on the shoulder
            bind(rig.leg(K)); x = 1.6 * s; grid([[V(x + math.sin(q) * r, y, -.02 + math.cos(q) * r) for q in np.linspace(0, 2 * math.pi, 9)] for y, r in ((3.42, 1.15), (3.12, 1.18))], lambda u, v: cell('strap', tri(u * 4), v), lambda m: V(x, m[1], 0)); bind(rig.shoulder(K, .4))
            grid([[M(2.05, 9.08, z), M(2.5, 9.06, z), M(3.02, 8.85, z)] for z in (-.42, .42)], lambda u, v: cell('black', u, v), V(2.3 * s, 7, 0)); grid([[M(2.05, 9.08, .42), M(2.5, 9.06, .42), M(3.02, 8.85, .42), M(3.02, 8.85, -.42)], [M(2.05, 8.8, .46), M(2.5, 8.76, .46), M(3.0, 8.6, .46), M(3.0, 8.6, -.46)]], lambda u, v: cell('gold', u, v), V(2 * s, 8.7, 0), dark=.15)
    if H.L < 2:     # the star on his left sleeve
        bind(rig.arm('.L')); a, e = rig.AT['Arm.L'], rig.AT['Fore.L']; d = (e - a) / np.linalg.norm(e - a); o = V(.72, .44, .54); o -= d * (o @ d); o /= np.linalg.norm(o); x = np.cross(o, d); x *= np.sign(x[0] - x[2]); c = a + d * .95 + o * .86; n = pick(10, 6); q = [2 * math.pi * i / n for i in range(n + 1)]; P = lambda t: c + x * math.cos(t) * .42 - d * math.sin(t) * .46; W = lambda t: cell('star', .5 + .47 * math.cos(t), .5 - .47 * math.sin(t))
        put([(P(i), P(j), c + o * .06) for i, j in zip(q, q[1:])], [(W(i), W(j), cell('star', .5, .5)) for i, j in zip(q, q[1:])], a, False)


# ---------------------------------------------------------------- the long coat, split behind
def coat():
    H.part('Coat'); mid = lambda m: V(0, m[1] + .3, 0); bind(rig.skirt)
    for s in (1, -1):
        C = pick((0, .18, .36, .55, .78, 1), (0, .36, 1), (0, .36, 1)); low = lambda c: float(np.interp(c, (0, .36, .7, 1), (1.62, 2.38, 2.2, 2.05)))
        def at(c, t): y = 5.02 + (low(c) - 5.02) * t; a0 = float(np.interp(y, (1.6, 5.0), (50, 36))); a1 = 180 - float(np.interp(y, (2.05, 4.05), (6.5, 0))); return wide(s * (a0 + (a1 - a0) * c), y, .08 + .05 * t + (.07 * t * math.cos(c * 15) if H.L == 0 else 0))
        T = pick((0, .33, .67, 1), (0, .5, 1), (0, 1)); j = C.index(.36); fr, bk = [[at(c, t) for c in C[:j + 1]] for t in T], [[at(c, t) for c in C[j:]] for t in T]
        grid(fr, lambda u, v: cell('tail', .97 - .94 * u, .02 + .95 * v), mid); laid(bk, None, mid, uv=lambda q: seen('coatB', q))
        if H.L < 2: R = [a + b[1:] for a, b in zip(fr, bk)]; grid([[p * V(.95, 1, .95) for p in r] for r in R], lambda u, v: cell('violet', tri(u * 2), v), lambda m: m * V(2, 1, 2), dark=.15)
        if H.L == 0: e = [r[0] for r in R] + R[-1][1:] + [r[-1] for r in R[-2::-1]]; c = sum(e) / len(e); grid([e, [p * V(.95, 1, .95) for p in e]], lambda u, v: cell('gold', tri(u * 5), v), c)


def collar(): astrologer_2.collar()
def belt():
    H.part('Belt')
    if H.L == 2: return
    bind(rig.torso); mid = lambda m: V(0, m[1], 0); A = np.linspace(-180, 180, pick(16, 8) + 1); grid([[wide(a, y, .12) for a in A] for y in (5.64, 5.1)], lambda u, v: cell('strap', tri(u * 4), .03 + .94 * v), mid)
    if H.L == 0: grid([[wide(a, 5.64, .12) for a in A], [wide(a, 5.64, -.05) for a in A]], lambda u, v: cell('strap', tri(u * 4), .05), V(0, 2, 0), dark=.1)
    tag('buckle', -2, 5.36, .35, .33, .19)
    for a in pick((52, 80, -52, -80, 152), (56, -56)): ranger.pouch(wide(a, 5.2, .42), V(.84, 1.08, .58), rig.torso)


def head(): H.head(True)
def hair():
    fighter_2.short(ENDS, [-180, -148, -124, -110, -94, -68, -57, -47, -42, -22, -14, 8, 15, 41, 46, 57, 68, 94, 110, 124, 148, 180], [-180, -136, -96, -68, -47, -22, -14, 15, 41, 57, 68, 96, 136, 180], (.95, .93, .97))
    pirate_2.locks((((-.7, 13.95), (-1.45, 14.3), (-2.1, 14.7), .44), ((1.0, 13.9), (1.2, 14.45), (.92, 14.85), .36), ((1.2, 13.8), (1.8, 14.15), (2.29, 14.1), .36), ((-1.75, 13.3), (-2.6, 13.1), (-3.4, 13.28), .48), ((-2.15, 12.5), (-2.8, 12.15), (-3.15, 11.4), .46), ((-2.25, 11.7), (-2.6, 11.15), (-3.05, 10.85), .38), ((2.0, 13.1), (2.65, 12.6), (3.34, 12.42), .46), ((2.2, 12.3), (2.8, 12.05), (3.07, 11.4), .42), ((2.25, 11.7), (2.6, 11.25), (3.02, 11.0), .38)))
    if H.L < 2: paladin.ears()


if __name__ == '__main__':
    if len(sys.argv) > 1: painted(sys.argv[1])
    H.OUT = OUT; H.save(flat.build((body, coat, collar, belt, head, hair)))
