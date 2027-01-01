# The male druid: brown leather with crossed straps over a cream shirt, green scarf and torn green cloak with leaves on both shoulders, layered torn skirt, belt with two pouches, buckled bracers, boots with leafy cuffs, grey hair half tied back, full grey beard, leaves in his hair, on the skeleton of rig.py. Parts: Body, Mantle, Leaves, Skirt, Cape, Scarf, Belt, Head, Beard, Hair; levels near, raid, far.
#   python3 tools/characters/druid.py PICTURE     PICTURE: front and back drawn on template/hero_template.png; writes assets/characters/druid.png and druid.glb
#   python3 tools/characters/druid.py             only the model
# The picture from behind leaves the cloak out; here it is whole and wide. A bronze leaf hangs from his brooch.
import os, sys, math
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rig, paint, flat, plate_hero as H, paladin, pirate_2, forest_ranger as ranger, forest_ranger_3, assassin_2, fighter_2, wash
from rig import V
from plate_hero import put, grid, bind, pick, cell, tube
from flat import seen, round_, laid, el, tri, all_round
OUT = os.path.dirname(os.path.abspath(__file__)) + '/../../assets/characters/druid'
FLAT = {'torsoF': ('f', (400, 725, 890, 1130), (340, 281)), 'torsoB': ('b', (358, 725, 848, 1130), (300, 248)), 'hairF': ('f', (325, 165, 965, 735), (320, 285)), 'hairB': ('b', (283, 165, 923, 775), (320, 305)), 'mantle': ('f', (225, 740, 500, 960), (200, 160)), 'scarfF': ('f', (340, 665, 950, 870), (300, 101)), 'scarfB': ('b', (313, 690, 893, 930), (270, 112)), 'front': ('f', (365, 1080, 925, 1395), (270, 152)), 'beard': ('f', (430, 540, 860, 770), (230, 123))}
CUT = {
    'sleeve': ('f', ((262, 950), (345, 938), (374, 1015), (305, 1030)), (100, 80)), 'vambrace': ('f', ((222, 1006), (325, 1046), (300, 1130), (190, 1112)), (120, 120)), 'wrap': ('f', ((300, 1036), (345, 1054), (312, 1118), (276, 1116)), (60, 80)), 'cuff': ('f', ((200, 1132), (254, 1142), (238, 1184), (174, 1180)), (72, 50)),
    'pants': ('f', ((455, 1340), (590, 1340), (590, 1396), (455, 1396)), (110, 60)), 'bootcuff': ('f', ((512, 1420), (586, 1420), (586, 1450), (512, 1450)), (100, 44)), 'boot': ('f', ((436, 1464), (556, 1464), (556, 1522), (436, 1522)), (100, 56)), 'heel': ('b', ((425, 1530), (515, 1530), (515, 1590), (415, 1590)), (80, 48)), 'foot': ('f', ((430, 1528), (545, 1522), (560, 1576), (400, 1588)), (136, 66)),
    'strap': ('b', ((500, 1058), (700, 1058), (700, 1084), (500, 1084)), (150, 28)), 'buckle': ('f', ((600, 1052), (656, 1052), (656, 1110), (600, 1110)), (60, 60)), 'pouch': ('f', ((382, 1094), (474, 1112), (456, 1238), (368, 1222)), (80, 104)),
}
MADE = {'face': (400, 347), 'skin': (64, 48), 'glove': (48, 48), 'green': (96, 64), 'brown': (48, 48), 'leafA': (48, 64), 'leafB': (48, 64), 'leafC': (48, 64), 'gold': (32, 16), 'cape': (244, 314), 'lining': (96, 96), 'strands': (80, 100)}
flat.setup(FLAT, CUT, MADE, {'torsoF': (V(0, 7, 0), V(.95, 1, 1)), 'torsoB': (V(0, 7, 0), V(.95, 1, 1)), 'hairF': (V(0, 11.8, 0), V(.92, .96, 1)), 'hairB': (V(0, 11.8, 0), V(.92, .96, 1)), 'scarfF': (V(0, 8.4, 0), V(.94, .96, 1)), 'scarfB': (V(0, 8.6, 0), V(.9, .94, 1)), 'front': (V(0, 4, 0), V(.92, 1, 1))}, (), {'hair': 'strands', 'steel': 'gold', 'leather': 'strap'})

BACK = [(94, 10.9), (100, 10.5), (110, 9.6), (118, 9.3), (126, 8.95), (134, 9.3), (143, 8.85), (152, 9.15), (162, 8.75), (171, 9.0), (180, 8.6)]
ENDS = [(-a, y) for a, y in BACK[::-1]] + [(-80, 11.0), (-68, 10.3), (-59, 11.0), (-51, 11.6), (-37, 12.0), (-26, 12.4), (-20, 13.0), (34, 13.0), (40, 12.45), (50, 12.0), (57, 11.2), (68, 10.3), (80, 11.0)] + BACK
FACE = [(330, 655), (390, 640), (394, 500), (420, 492), (446, 504), (457, 540), (464, 590), (468, 575), (474, 525), (490, 470), (540, 432), (566, 395), (580, 347), (752, 347), (764, 385), (790, 435), (812, 460), (815, 530), (824, 590), (834, 540), (844, 504), (870, 492), (896, 500), (900, 640), (960, 655), (960, 800), (325, 800)]
NAPE = [(283, 500), (350, 494), (392, 494), (392, 590), (398, 672), (430, 690), (520, 708), (600, 738), (690, 708), (780, 690), (812, 672), (815, 590), (818, 494), (860, 494), (923, 500), (923, 800), (283, 800)]
MOUTH = [(556, 634), (575, 629), (607, 615), (648, 608), (690, 614), (722, 629), (740, 634), (745, 700), (545, 700)]
GREEN, BROWN, GREY = (122, 134, 86), (98, 78, 60), (206, 202, 197)
FILL = {'torsoF': ([(480, 800), (560, 850), (650, 862), (740, 848), (820, 815), (850, 850), (858, 900), (858, 990), (848, 1040), (446, 1040), (436, 985), (446, 910), (464, 860)], BROWN), 'torsoB': ([(402, 888), (465, 862), (540, 904), (603, 926), (680, 900), (742, 862), (812, 888), (822, 1000), (810, 1032), (396, 1032), (386, 1000)], BROWN),
        'mantle': ([(352, 752), (385, 756), (430, 778), (488, 804), (480, 848), (464, 860), (414, 888), (370, 906), (339, 904), (301, 916), (254, 932), (238, 952), (252, 880), (280, 812), (312, 780)], GREEN), 'scarfF': ([(358, 735), (380, 714), (408, 694), (440, 690), (482, 700), (540, 742), (584, 776), (640, 788), (700, 780), (760, 750), (826, 706), (850, 684), (872, 684), (900, 704), (912, 724), (900, 744), (830, 782), (760, 818), (700, 842), (650, 850), (600, 846), (545, 830), (480, 794), (420, 764)], GREEN),
        'scarfB': ([(340, 735), (354, 718), (388, 704), (430, 710), (480, 742), (540, 772), (603, 780), (680, 770), (740, 738), (800, 704), (838, 704), (868, 718), (876, 742), (850, 758), (800, 798), (740, 850), (680, 886), (603, 910), (540, 890), (465, 850), (412, 798), (372, 755)], GREEN), 'front': ([(440, 1088), (850, 1088), (900, 1250), (908, 1380), (800, 1354), (745, 1320), (698, 1346), (668, 1288), (615, 1266), (590, 1290), (545, 1300), (534, 1376), (505, 1342), (480, 1338), (455, 1328), (378, 1296), (400, 1200)], GREEN),
        'beard': ([(446, 560), (470, 566), (480, 594), (500, 624), (530, 648), (546, 650), (548, 628), (572, 618), (600, 597), (625, 590), (648, 594), (690, 592), (715, 606), (748, 628), (758, 650), (788, 632), (808, 604), (820, 566), (842, 570), (836, 620), (808, 676), (760, 716), (650, 754), (540, 716), (492, 676), (462, 636)], GREY)}
LINES = (250, 292, 345, 410, 466), (926, 912, 898, 884, 856), (354, 376, 400, 426, 456), (758, 764, 774, 788, 804)


def painted(path):
    from PIL import Image, ImageDraw
    rs = np.random.RandomState(4)
    def before(pic):
        a = pic['f'][0]; q = forest_ranger_3.tresses(rs, 260, 130, tone=(214, 210, 205), line_=(132, 126, 120)); q = q * (1 - .46 * np.clip(1 - (np.mgrid[600:730, 515:775][0] - 608 - .0022 * (np.mgrid[600:730, 515:775][1] - 648) ** 2) / 44, 0, 1))[:, :, None]; m = wash.blur(np.array(wash.within(MOUTH, a)), 2)[600:730, 515:775, None] / 255; a[600:730, 515:775] = np.clip(a[600:730, 515:775] * (1 - m) + q * m, 0, 255)     # beard all over, no mouth
        n = wash.blur(rs.rand(130, 100) * 255, 4)[:, :, None]; n = n - n.mean()
        for o, c in (([(486, 836), (500, 836), (500, 905), (486, 905)], (200, 184, 150)), ([(500, 834), (549, 834), (549, 940), (500, 940)], (216, 202, 166)), ([(549, 836), (580, 836), (580, 916), (549, 916)], BROWN)): m = wash.blur(np.array(wash.within(o, a)), 1)[825:955, 485:585, None] / 255; a[825:955, 485:585] = np.clip(a[825:955, 485:585] * (1 - m) + (np.array(c) + n) * m, 0, 255)     # the ribbons, whole behind the leaf
    cut = wash.patches(path, FLAT, CUT, rs, (FACE, NAPE, (204, 200, 195), (116, 110, 104)), FILL, light=('sleeve',), before=before)
    cut['cape'] = wash.image(wash.cloth(rs, (108, 118, 84), .4)[8:322, 8:252]); cut['lining'] = wash.image(wash.cloth(rs, (76, 92, 78))[40:136, 20:116]); cut['green'] = wash.even(rs, GREEN, 96, 64, 1.5); cut['brown'] = wash.even(rs, (88, 68, 52), 48, 48, 1.2); cut['glove'] = wash.even(rs, (92, 68, 52), 48, 48, 1.2); cut['skin'] = wash.skin(rs); cut['gold'] = wash.metal(rs, (176, 136, 92))
    for k, c in (('leafA', (150, 164, 92)), ('leafB', (196, 176, 92)), ('leafC', (204, 156, 100))): i = Image.new('RGB', (144, 192), tuple(int(v * .8) for v in c)); forest_ranger_3.leaf(ImageDraw.Draw(i), 72, 3, 134, 186, c, 0, 4); cut[k] = i.resize((48, 64), Image.LANCZOS)
    cut['face'] = paint.face(*MADE['face'], rs, **{**paint.MAN, 'hair': (126, 120, 115), 'thick': .2}); flat.sheet(cut, OUT + '.png')


# ---------------------------------------------------------------- body
trunk, wide, tag = ranger.trunk, assassin_2.wide, pirate_2.tag
def leaf(p, d, o, h, w, name='leafA', both=False, lift=.12):
    """A leaf from p along d, its face towards o: two triangles."""
    d = d / np.linalg.norm(d); o = o - d * (o @ d); o = o / np.linalg.norm(o); x = np.cross(d, o); L_ = [p, p + d * h * .45 - x * w + o * lift, p + d * h, p + d * h * .45 + x * w + o * lift]; W = [cell(name, *t) for t in ((.5, .03), (.06, .45), (.5, .97), (.94, .45))]
    for k in ((1, -1) if both else (1,)): L = [q + o * (.05 * k if both else 0) for q in L_]; put([(L[0], L[1], L[2]), (L[0], L[2], L[3])], [(W[0], W[1], W[2]), (W[0], W[2], W[3])], lambda m: m - o * k, False)


def body():
    H.part('Body'); bind(rig.torso); mid = lambda m: V(0, m[1], 0); A = all_round(pick(16, 8, 4)); Y = pick((8.9, 8.2, 7.4, 6.5, 5.7, 4.95), (8.9, 7.6, 6.1, 4.95), (8.7, 4.95))
    for lo, hi, name in ((-90, 90, 'torsoF'), (90, 270, 'torsoB')): U = np.linspace(lo, hi, len(A) // 2 + 1); laid([[trunk(a, y) for a in U] for y in Y], None, mid, uv=lambda q, name=name: seen(name, q))
    N_ = all_round(pick(12, 6, 4)); grid([[el(a, r, r * .94, y) for a in N_] for y, r in ((9.3, 1.25), (8.5, 1.35))], lambda u, v: cell('brown', tri(u * 2), v), mid)
    for s in (1, -1):
        ranger.leg(s, False); ranger.arm(s, True, .14)
        if H.L == 0:     # leaves at the top of his boots
            bind(rig.leg('.L' if s > 0 else '.R'))
            for i in range(7): q = math.radians(-120 + 40 * i); o = V(math.sin(q), 0, math.cos(q)); leaf(V(1.6 * s, 1.98, 0) + o * 1.1, V(0, -1, 0) + o * .25, o, .62, .3, ('leafA', 'leafB')[i % 2], lift=.06)
def mantle(): pirate_2.mantle(lines=LINES, torn=.13)
def leaves():
    H.part('Leaves')
    if H.L == 2: return
    for s in (1, -1):
        K = '.L' if s > 0 else '.R'; bind(lambda q: (lambda t: {'Chest': 1 - t, 'Shoulder' + K: .45 * t, 'Arm' + K: .55 * t})(rig.ramp(abs(q[0]), 1.5, 3.6)))
        for a, rx, rz, y, h, n in ((48, 2.75, 2.3, 8.85, 1.0, 'leafB'), (72, 2.75, 2.2, 9.0, 1.1, 'leafA'), (98, 2.8, 2.2, 9.0, 1.15, 'leafB'), (126, 2.75, 2.3, 8.95, 1.1, 'leafA'), (150, 2.7, 2.5, 8.85, 1.0, 'leafC'), (60, 3.4, 2.5, 8.4, .85, 'leafA'), (86, 3.55, 2.5, 8.5, .95, 'leafC'), (112, 3.5, 2.5, 8.45, .9, 'leafA'))[:pick(8, 4)]:
            p = el(s * a, rx, rz, y, 2.0) + V(0, .2, 0); r = V(p[0], 0, p[2]) / math.hypot(p[0], p[2]); leaf(p, r * .8 - V(0, .75, 0), r * .75 + V(0, .8, 0), h, h * .46, n, lift=.2)


# ---------------------------------------------------------------- layered skirt, cloak, scarf, belt
HEM = ((370, 1296), (425, 1310), (455, 1330), (480, 1340), (505, 1344), (532, 1380), (546, 1300), (590, 1290), (617, 1268), (668, 1290), (698, 1350), (716, 1338), (745, 1320), (775, 1342), (805, 1358), (840, 1338), (905, 1382))
TORN = (.1, .5, .05, .35, .6, .15, .4, 0, .3, .1, .5, .2, .1)
def skirt():
    H.part('Skirt'); mid = lambda m: V(0, m[1] + .3, 0); bind(rig.skirt); S = all_round(pick(14, 8, 5)); grid([[wide(a, y, -.16) for a in S] for y in (5.2, 3.6)], lambda u, v: cell('pants', tri(u * 4), .02 + .96 * v), mid)
    low = lambda a: (flat.FEET - float(np.interp(645 + (wide(a, 3, .2)[0] * .92) * flat.DOT, *zip(*HEM)))) / flat.DOT
    A = np.linspace(-66, 66, pick(23, 7, 4)); F = [[wide(a, 5.14 + (low(a) - 5.14) * t, .06 + .16 * t) for a in A] for t in pick((0, .5, 1), (0, 1), (0, 1))]; laid(F, None, mid, uv=lambda q: seen('front', q))
    U = np.linspace(66, 294, pick(len(TORN), 6, 4)); B = [[wide(a, 5.14 + (2.35 + (TORN[i] if H.L == 0 else .2) - 5.14) * t, .06 + .14 * t) for i, a in enumerate(U)] for t in pick((0, .5, 1), (0, 1), (0, 1))]; grid(B, lambda u, v: cell('green', tri(u * 3), v), mid)
    if H.L: return
    for R, c in ((F, 'green'), (B, 'green')): grid([[p * V(.95, 1, .95) for p in r] for r in R], lambda u, v: cell('lining', tri(u * 3), v), lambda m: m * V(2, 1, 2), dark=.2); e = [r[0] for r in R] + R[-1][1:-1] + [r[-1] for r in R[::-1]]; grid([e, [p * V(.95, 1, .95) for p in e]], lambda u, v: cell(c, tri(u * 5), v), sum(e) / len(e), dark=.15)
    for a, n in ((6, 'leafB'), (34, 'leafA')): p = wide(a, 4.72, .22); leaf(p, V(0, -1, .05), p * V(1, 0, 1), .85, .26, n)
def cape(): pirate_2.cape()
def scarf():
    H.part('Scarf'); bind(rig.only('Chest')); A = all_round(pick(18, 8, 5))
    def at(a, r): f = .5 + .5 * math.cos(math.radians(a)); b = 1 - f; return (el(a, 1.6, 1.5, 9.1 - .45 * f * f), el(a, 1.95, 1.85, 9.22 - .5 * f * f), el(a, 2.45, 2.45 - .2 * f + .15 * b, 8.75 - .55 * f * f - .15 * b * b), el(a, 2.45, 2.55 - .2 * f + .4 * b, 8.05 - .42 * f ** 3 - .7 * b ** 3))[r]
    round_(at, pick((0, 1, 2, 3), (1, 2, 3), (1, 3)), 'scarfF', 'scarfB', A, lambda m: V(m[0] * .7, m[1] * .3 + 8.5 * .7, m[2] * .7))
    if H.L < 2: leaf(V(-1.14, 7.95, 2.34), V(0, -1, 0), V(-.2, .1, 1), .95, .36, 'leafC', lift=.06)     # the pendant at his brooch
def belt():
    H.part('Belt')
    if H.L == 2: return
    bind(rig.torso); mid = lambda m: V(0, m[1], 0); A = np.linspace(-180, 180, pick(16, 8) + 1); grid([[wide(a, y, .12) for a in A] for y in (5.72, 5.16)], lambda u, v: cell('strap', tri(u * 4), .03 + .94 * v), mid)
    if H.L == 0: grid([[wide(a, 5.72, .12) for a in A], [wide(a, 5.72, -.05) for a in A]], lambda u, v: cell('strap', tri(u * 4), .05), V(0, 2, 0), dark=.1)
    tag('buckle', -4, 5.44, .36, .36, .2); ranger.pouch(wide(-58, 4.45, .45), V(1.35, 1.6, .7), rig.torso); ranger.pouch(wide(58, 4.6, .42), V(1.15, 1.3, .6), rig.torso)


# ---------------------------------------------------------------- head, beard, hair
def head(): H.head(True)
def beard():
    """A full beard from ear to ear and a moustache, over the face that all men have."""
    H.part('Beard'); bind(rig.only('Head')); r = lambda y: float(np.interp(y, (8.6, 8.95, 9.2, 9.65, 10.3, 10.8), (1.2, 1.35, 1.6, 1.95, 2.13, 2.16))); I_ = lambda a, x, y: float(np.interp(abs(a), x, y)); A = np.linspace(-74, 74, pick(20, 8, 4) + 1)
    top = lambda a: I_(a, (0, 24, 36, 50, 62, 74), (10.3, 10.15, 9.9, 10.0, 10.35, 10.75)); low = lambda a: I_(a, (0, 20, 40, 58, 74), (8.62, 8.85, 9.12, 9.5, 10.1)); zig = lambda i: (.07 if i % 2 else -.03) if H.L == 0 else 0
    R = []
    for t in pick((0, .18, .6, 1), (0, .4, 1), (0, 1)): R.append([(lambda y, o: el(a, r(y) + o, (r(y) + o) * .95 + (.18 * t * math.cos(math.radians(a)) ** 2), y, 2.35))(top(a) + (low(a) - top(a)) * t + (zig(i) if t == 1 else 0), (.02, .14, .2, .12)[min(3, int(t * 4))]) for i, a in enumerate(A)])
    uv = lambda q: seen('beard', q); laid(R, None, lambda m: V(0, 9.9, 0), uv=uv)
    if H.L == 2: return
    grid([R[-1], [el(a, .9, .9, min(low(a) + .35, 9.6), 2.2) for a in A]], lambda u, v: cell('strands', tri(u * 3), .5 + .4 * v), V(0, 10.4, 0), dark=.25); k = lambda a: abs(a) / 29; B = np.linspace(-29, 29, pick(8, 4) + 1)
    M = [[el(a, r(y) + o, (r(y) + o) * .95, y, 2.35) for a, y in ((a, (10.5 + .06 * math.sin(k(a) * 2.6) - .46 * k(a) ** 2) * (1 - t) + (10.28 - .25 * k(a)) * t) for a in B)] for t, o in ((0, .03), (.45, .3), (1, .2))]; laid(M, None, lambda m: V(0, 10.1, 0), uv=uv)
def hair():
    C = [-180, -162, -143, -126, -108, -94, -68, -59, -51, -37, -20, 7, 34, 40, 50, 57, 68, 94, 108, 126, 143, 162, 180]; fighter_2.short(ENDS, C, [-180, -136, -96, -68, -51, -20, 34, 50, 68, 96, 136, 180], (.95, .93, .97)); pirate_2.locks((((-1.75, 13.1), (-2.4, 13.05), (-2.93, 13.28), .4), ((2.0, 13.0), (2.65, 12.5), (3.1, 12.36), .44), ((-2.15, 12.1), (-2.75, 11.7), (-3.1, 11.95), .42), ((2.2, 12.1), (2.75, 11.6), (3.0, 10.9), .44), ((-2.3, 11.6), (-2.9, 11.3), (-3.3, 10.9), .44)))
    if H.L == 2: return
    paladin.ears(); follow = lambda q: (lambda t: {'Head': 1 - .7 * t, 'Chest': .7 * t})(rig.ramp(9.6 - q[1], 0, 1.2)); bind(follow)
    for s in (1, -1): paladin.curl(pick([V(2.25 * s, 11.2, -.7), V(2.45 * s, 10.4, -.75), V(2.5 * s, 9.7, -.7), V(2.75 * s, 9.2, -.65), V(3.0 * s, 9.35, -.6)], [V(2.25 * s, 11.2, -.7), V(2.5 * s, 9.9, -.7), V(2.85 * s, 9.2, -.6)]), pick((.9, 1.1, .9, .55, .03), (1, .9, .05)))
    bind(rig.only('Head')); paladin.curl(pick([V(0, 11.45, -2.6), V(0, 11.1, -3.05), V(.05, 10.4, -3.2), V(0, 9.8, -3.12), V(.1, 9.3, -3.2)], [V(0, 11.4, -2.6), V(0, 10.6, -3.15), V(0, 9.4, -3.1)]), pick((.7, 1.1, 1.3, .8, .03), (.9, 1.2, .05)))     # the tied part
    if H.L: return
    tube([V(.55 * math.cos(q), 11.35 + .22 * math.sin(q), -2.85 - .12 * math.sin(q)) for q in np.linspace(0, 2 * math.pi, 9)], [.1] * 9, 4, 'brown', 1, False)
    for x, y, z, d, h, n in ((-2.55, 12.5, .6, (-1, .25, 0), .8, 'leafA'), (-2.5, 12.45, .6, (-.3, -1, .1), .65, 'leafA'), (-2.3, 12.75, 1.0, (.1, 1, .1), .6, 'leafA'), (2.1, 13.45, .3, (.5, 1, 0), .7, 'leafA'), (2.15, 13.4, .3, (1, -.15, 0), .6, 'leafB')): leaf(V(x, y, z), V(*d), V(0, .2, 1), h, h * .3, n, True, .05)
    for a, y, d, n in ((158, 12.0, (.5, .9, 0), 'leafA'), (-160, 12.05, (-.4, .9, 0), 'leafA'), (-150, 11.85, (-1, -.2, 0), 'leafA')): leaf(el(a, 2.95, 2.78, y, 2.0), V(*d), V(0, 0, -1), .7, .22, n)


if __name__ == '__main__':
    if len(sys.argv) > 1: painted(sys.argv[1])
    H.OUT = OUT; H.save(flat.build((body, mantle, leaves, skirt, cape, scarf, belt, head, beard, hair)))
