# The male fire ranger: black shirt and trousers under sand-coloured cloth, chains and a medallion, three belts, vials, leather plates on his left shoulder, wrapped bracers and boots, sand-coloured scarf and torn cloak, short black hair, on the skeleton of rig.py. Parts: Body, Shoulder, Mantle, Skirt, Scarf, Cape, Belt, Head, Hair; levels near, raid, far. His face cloth and the sword on his back are pieces of their own: face_cloth and back_sword in headgear.py.
#   python3 tools/characters/fire_ranger.py PICTURE     PICTURE: front and back drawn on template/hero_template.png; writes assets/characters/fire_ranger.png and fire_ranger.glb
#   python3 tools/characters/fire_ranger.py             only the model
# The picture from behind has a narrow cloth in place of the cloak; here it is whole and wide.
import os, sys, math
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rig, paint, flat, plate_hero as H, paladin, paladin_4, pirate_2, forest_ranger as ranger, assassin_2, fighter_2, wash
from rig import V
from plate_hero import put, grid, bind, pick, cell, tube
from flat import seen, laid, el, tri, all_round
OUT = os.path.dirname(os.path.abspath(__file__)) + '/../../assets/characters/fire_ranger'
FLAT = {'torsoF': ('f', (400, 725, 890, 1130), (340, 281)), 'hairF': ('f', (335, 170, 955, 735), (320, 291)), 'hairB': ('b', (293, 170, 913, 735), (320, 291)), 'mantle': ('f', (245, 740, 500, 915), (200, 137)), 'scarfF': ('f', (385, 665, 905, 880), (280, 116)), 'scarfB': ('b', (343, 665, 863, 880), (280, 116)), 'front': ('f', (540, 1120, 756, 1445), (130, 196))}
CUT = {
    'sleeve': ('f', ((275, 935), (395, 905), (378, 985), (290, 1000)), (104, 72)), 'vambrace': ('f', ((214, 984), (335, 1038), (300, 1144), (187, 1126)), (110, 130)), 'wrap': ('f', ((300, 1020), (338, 1036), (302, 1140), (268, 1138)), (60, 90)), 'cuff': ('f', ((186, 1130), (252, 1142), (232, 1186), (170, 1190)), (72, 50)),
    'pants': ('f', ((790, 1262), (862, 1262), (862, 1370), (785, 1370)), (80, 100)), 'bootcuff': ('f', ((424, 1418), (572, 1418), (566, 1476), (430, 1476)), (130, 52)), 'boot': ('b', ((405, 1450), (512, 1450), (512, 1505), (405, 1505)), (100, 56)), 'heel': ('b', ((425, 1530), (515, 1530), (520, 1590), (415, 1590)), (80, 48)), 'foot': ('f', ((430, 1512), (545, 1505), (560, 1580), (400, 1588)), (136, 72)),
    'strap': ('b', ((585, 1066), (740, 1062), (740, 1086), (585, 1092)), (150, 28)), 'buckle': ('f', ((714, 1058), (782, 1054), (784, 1102), (716, 1108)), (66, 52)), 'disc': ('f', ((474, 1058), (548, 1058), (548, 1132), (474, 1132)), (72, 72)), 'pin': ('f', ((480, 806), (516, 806), (516, 842), (480, 842)), (44, 44)), 'lame': ('f', ((892, 786), (951, 755), (1001, 811), (926, 846)), (90, 70)),
}
MADE = {'face': (400, 347), 'black': (96, 96), 'skin': (64, 48), 'glove': (48, 48), 'gold': (32, 16), 'silver': (32, 16), 'sand': (96, 64), 'cape': (244, 314), 'lining': (96, 96), 'strands': (80, 100)}
flat.setup(FLAT, CUT, MADE, {'torsoF': (V(0, 7, 0), V(.95, 1, 1)), 'hairF': (V(0, 11.8, 0), V(.92, .96, 1)), 'hairB': (V(0, 11.8, 0), V(.92, .96, 1)), 'scarfF': (V(0, 8.4, 0), V(.94, .96, 1)), 'scarfB': (V(0, 8.6, 0), V(.9, .94, 1))}, (), {'hair': 'strands', 'steel': 'gold', 'leather': 'strap'})

BACK = [(94, 11.2), (100, 11.15), (110, 11.05), (124, 10.85), (136, 10.35), (148, 10.05), (180, 9.95)]
ENDS = [(-a, y) for a, y in BACK[::-1]] + [(-80, 11.0), (-68, 10.15), (-60, 10.7), (-50, 11.3), (-36, 11.85), (-28, 11.75), (-21, 11.3), (-16, 12.35), (8, 12.35), (11, 11.7), (15, 11.0), (24, 11.75), (29, 11.9), (38, 11.15), (44, 11.6), (54, 11.1), (60, 10.6), (68, 10.15), (80, 11.0)] + BACK
FACE = [(440, 660), (466, 645), (482, 602), (476, 530), (492, 511), (526, 474), (551, 449), (557, 480), (579, 508), (573, 461), (582, 402), (698, 400), (707, 474), (689, 542), (729, 480), (736, 452), (767, 492), (764, 530), (782, 480), (814, 530), (811, 592), (822, 640), (850, 660), (960, 660), (960, 800), (330, 800), (330, 660)]
NAPE = [(330, 540), (378, 540), (384, 590), (410, 622), (445, 636), (760, 636), (800, 622), (822, 590), (832, 540), (880, 540), (880, 800), (330, 800)]
half = [(420, 684), (374, 726), (384, 746), (470, 794), (540, 821), (603, 833)]; SAND = (206, 178, 138)
FILL = {'torsoF': ([(470, 800), (560, 852), (650, 866), (740, 848), (830, 800), (846, 860), (848, 930), (850, 1010), (843, 1030), (843, 1050), (442, 1050), (434, 1010), (430, 960), (438, 900)], (60, 56, 56)), 'mantle': ([(400, 754), (445, 777), (488, 806), (474, 842), (420, 866), (350, 874), (300, 882), (262, 902), (266, 880), (292, 838), (317, 802), (347, 768)], SAND),
        'scarfF': ([(457, 680), (480, 704), (540, 740), (651, 756), (750, 742), (806, 704), (826, 676), (870, 708), (884, 728), (864, 770), (800, 812), (745, 846), (651, 864), (560, 846), (500, 812), (440, 768), (400, 742), (412, 724)], SAND), 'scarfB': (half + [(1206 - x, y) for x, y in half[::-1]], SAND), 'front': ([(553, 1134), (551, 1326), (579, 1310), (593, 1360), (615, 1428), (668, 1368), (682, 1344), (706, 1354), (740, 1354), (743, 1134)], SAND)}
LINES = (270, 314, 370, 430, 466), (888, 874, 866, 856, 836), (394, 410, 426, 446, 464), (760, 762, 772, 786, 804)


def painted(path):
    rs = np.random.RandomState(4)
    def before(pic): a = pic['b'][0]; a[665:880, 604:864] = a[665:880, 343:603][:, ::-1]     # the sword hides his right side from behind
    cut = wash.patches(path, FLAT, CUT, rs, (FACE, NAPE, (64, 61, 62), (36, 34, 36)), FILL, before=before)
    cut['cape'] = wash.image(wash.cloth(rs, (184, 158, 124), .55)[8:322, 8:252]); cut['lining'] = wash.image(wash.cloth(rs, (140, 118, 102))[40:136, 20:116]); cut['sand'] = wash.even(rs, SAND, 96, 64, 1.6); cut['black'] = wash.image(wash.cloth(rs, (66, 62, 64))[60:156, 30:126]); cut['glove'] = wash.even(rs, (92, 66, 52), 48, 48, 1.2); cut['skin'] = wash.skin(rs); cut['gold'] = wash.metal(rs, (196, 160, 102)); cut['silver'] = wash.metal(rs, (214, 220, 226))
    cut['face'] = paint.face(*MADE['face'], rs, **{**paint.MAN, 'hair': (48, 38, 36), 'thick': .15}); flat.sheet(cut, OUT + '.png')


# ---------------------------------------------------------------- body
trunk, wide, tag = ranger.trunk, assassin_2.wide, pirate_2.tag
def body():
    H.part('Body'); bind(rig.torso); mid = lambda m: V(0, m[1], 0); A = all_round(pick(16, 8, 4)); Y = pick((8.9, 8.2, 7.4, 6.5, 5.7, 4.95), (8.9, 7.6, 6.1, 4.95), (8.7, 4.95))
    for lo, hi in ((-90, 90), (90, 270)): U = np.linspace(lo, hi, len(A) // 2 + 1); laid([[trunk(a, y) for a in U] for y in Y], None, mid, uv=(lambda q: seen('torsoF', q)) if lo < 0 else lambda q: cell('black', .5 + q[0] / 6, min(max((8.9 - q[1]) / 4, .02), .98)))
    N_ = all_round(pick(12, 6, 4)); grid([[el(a, r, r * .94, y) for a in N_] for y, r in ((9.3, 1.25), (8.5, 1.35))], lambda u, v: cell('black', tri(u * 2), v), mid)
    for s in (1, -1): ranger.leg(s, False); ranger.arm(s, True, .1)


def shoulder():
    """Three plates of leather on his left arm; the cloth that ends above them."""
    H.part('Shoulder'); s = 1; up = V(.5, 1, 0) / math.sqrt(1.25); x = V(1, -.5, 0) / math.sqrt(1.25); b = np.stack([x, up, V(0, 0, 1)], 1); c = V(2.86, 7.75, 0); bind(rig.shoulder('.L', .75))
    if H.L == 2: grid([H.ring(c + up * .9, .7, .8, 0, 180, 2, 2.2, b), H.ring(c - up * .5 + x * .2, 1.35, 1.35, 0, 180, 2, 2.2, b)], lambda u, v: cell('lame', .08 + .84 * tri(u * 2), .1 + .8 * v), c - x); return
    for k, (h, r0, r1) in enumerate(((1.0, .5, 1.2), (.42, 1.08, 1.34), (-.12, 1.16, 1.44))): R = [H.ring(c + up * h, r0, r0 * 1.06, -8, 188, pick(6, 3), 2.2, b), H.ring(c + up * (h - .68) + x * .1, r1, r1 * 1.06, -8, 188, pick(6, 3), 2.2, b)]; grid(R, lambda u, v: cell('lame', .05 + .9 * tri(u * 2), .05 + .9 * v), c + up * h - x, smooth=False)
def mantle():
    pirate_2.mantle((-1,), lines=LINES, torn=.1)
    pirate_2.mantle((1,), ((62, 1.9, 1.7, (8.8, 8.8, 8.9, 8.9, 8.9)), (60, 2.4, 2.05, (8.7, 8.75, 9.1, 8.95, 8.8)), (58, 2.85, 2.3, (8.3, 8.6, 9.08, 8.7, 8.4)), (56, 3.1, 2.45, (8.0, 8.1, 8.85, 8.3, 8.0))), LINES, 'Cloth', .16)


# ---------------------------------------------------------------- cloth in front, black coat behind, vials, chain
LOW = [(-24, 2.72), (-20, 2.95), (-16, 2.35), (-10, 1.68), (1, 2.35), (4, 2.62), (10, 2.48), (24, 2.5)]
TORN = (.1, .45, .0, .3, .55, .1, .35, 0, .25, .05, .4, .1, .5, .2, .05, .5, .1)
def skirt():
    H.part('Skirt'); mid = lambda m: V(0, m[1] + .3, 0); bind(rig.skirt)
    S = all_round(pick(14, 8, 5)); grid([[wide(a, y, -.16) for a in S] for y in (5.2, 3.6)], lambda u, v: cell('pants', tri(u * 4), .02 + .96 * v), mid)
    U = np.linspace(0, 1, pick(len(TORN), 8, 5)); a0 = lambda y: float(np.interp(y, (2.6, 5.1), (64, 28))); h = [2.95 - .35 * math.sin(math.pi * u) ** 2 - .3 * (u in (0, 1)) + (TORN[i] * .6 if H.L == 0 else 0) for i, u in enumerate(U)]
    R = [[wide(a0(5.1 + (h[i] - 5.1) * t) + (360 - 2 * a0(5.1 + (h[i] - 5.1) * t)) * u, 5.1 + (h[i] - 5.1) * t, .05 + .06 * t) for i, u in enumerate(U)] for t in pick((0, .5, 1), (0, 1), (0, 1))]; grid(R, lambda u, v: cell('black', tri(u * 3), v), mid)
    if H.L == 0: grid([[p * V(.95, 1, .95) for p in r] for r in R], lambda u, v: cell('black', tri(u * 3), v), lambda m: m * V(2, 1, 2), dark=.25); e = R[-1]; grid([e, [p * V(.95, 1, .95) for p in e]], lambda u, v: cell('black', tri(u * 3), v), V(0, 6, 0), dark=.1)
    bind(rig.cloth('ClothFront')); A = [a for a, _ in LOW] if H.L == 0 else pick(0, (-24, -10, 4, 24), (-24, -8, 24)); lo = lambda a: float(np.interp(a, *zip(*LOW))); R = [[wide(a, 5.1 + (lo(a) - 5.1) * t, .1 + .12 * t) for a in A] for t in pick((0, .5, 1), (0, 1), (0, 1))]; laid(R, None, mid, uv=lambda q: seen('front', q))
    if H.L == 0: e = [r[0] for r in R] + R[-1][1:-1] + [r[-1] for r in R[::-1]]; grid([e, [p * V(.95, 1, .94) for p in e]], lambda u, v: cell('sand', tri(u * 3), v), V(0, 3.6, 2.2), dark=.15); laid([[p * V(.95, 1, .94) for p in r] for r in R], None, lambda m: m * V(1, 1, 2), uv=lambda q: cell('sand', .5 + q[0] / 3, .5), dark=.3)
    if H.L == 0:
        for a in (36, 46, 56, 66): p = wide(a, 5.08, .3); q = wide(a, 4.3, .34); tube([p + V(0, .1, 0), p - V(0, .06, 0)], [.13, .13], 5, 'glove', 1, True); tube([p - V(0, .06, 0), q, q - V(0, .3, 0)], [.1, .1, .01], 5, 'silver', 1, False)
        p = wide(-40, 4.75, .22); tube([p, p - V(0, 1.3, 0)], [.05, .05], 4, 'gold', 1, False); tube([p - V(0, 1.3, 0), p - V(0, 1.55, 0), p - V(0, 1.9, 0)], [.01, .13, .01], 4, 'gold', .6, False)


# ---------------------------------------------------------------- scarf, cloak, belts
def scarf():
    paladin_4.scarf()
    if H.L < 2: f = lambda a, y, o: el(a, 2.35 + o, 2.35 + o, y, 2.0); [tag('pin', a, 8.05, .27, .27, .14, f) for a in (-38, 38)]
def cape(): pirate_2.cape()
def belt():
    H.part('Belt')
    if H.L == 2: return
    bind(rig.torso); mid = lambda m: V(0, m[1], 0); A = np.linspace(-180, 180, pick(16, 8) + 1); grid([[wide(a, y, .05) for a in A] for y in (5.78, 4.75)], lambda u, v: cell('sand', tri(u * 3), v), mid)
    for m, o, h in (((lambda a: 5.36 + .06 * math.sin(math.radians(a))), .13, .22), ((lambda a: 4.8 - .1 * math.sin(math.radians(a))), .19, .19), ((lambda a: 4.6 + .3 * math.sin(math.radians(a))), .15, .16))[:pick(3, 2)]:
        grid([[wide(a, m(a) + k * h, o) for a in A] for k in (1, -1)], lambda u, v: cell('strap', tri(u * 4), .03 + .94 * v), mid)
    tag('disc', -36, 5.16, .4, .4, .3)
    if H.L == 0: tag('buckle', 28, 5.38, .34, .27, .2)
    if H.L == 0:     # the pendants in his ears
        bind(rig.only('Head'))
        for s in (1, -1): p = V(2.5 * s, 9.95, .05); tube([p, p - V(0, .22, 0), p - V(0, .4, 0), p - V(0, .7, 0)], [.06, .05, .11, .01], 4, 'gold', 1, False)


def head(): H.head(True)
def hair():
    fighter_2.short(ENDS, [-180, -148, -124, -110, -94, -68, -50, -36, -21, -16, 8, 15, 29, 38, 44, 60, 68, 94, 110, 124, 148, 180], [-180, -136, -96, -68, -36, -21, -16, 8, 15, 29, 60, 68, 96, 136, 180], (.95, .93, .97))
    pirate_2.locks((((-.35, 14.0), (-.9, 14.4), (-1.44, 14.45), .34), ((.05, 13.95), (.05, 14.45), (.42, 14.8), .36), ((1.2, 13.8), (1.9, 13.95), (2.45, 14.24), .42), ((1.9, 13.2), (2.6, 13.05), (3.13, 13.3), .44), ((2.15, 12.6), (2.75, 12.3), (3.07, 11.6), .44), ((2.25, 11.7), (2.6, 11.2), (3.0, 10.85), .4), ((-1.6, 13.5), (-2.15, 13.6), (-2.6, 13.88), .4), ((-2.05, 12.9), (-2.7, 12.55), (-3.3, 12.65), .44), ((-2.2, 12.3), (-2.75, 11.95), (-3.0, 11.3), .42), ((-2.25, 11.6), (-2.6, 11.1), (-3.0, 10.85), .36)))
    if H.L < 2: paladin.ears()


if __name__ == '__main__':
    if len(sys.argv) > 1: painted(sys.argv[1])
    H.OUT = OUT; H.save(flat.build((body, shoulder, mantle, skirt, scarf, cape, belt, head, hair)))
