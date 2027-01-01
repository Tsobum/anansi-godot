# The second female red wizard: red corset with golden scrolls, short skirt with lace, a pointed panel in front, chains and tassels, leggings, golden shoes, lace at the sleeves, shoulder cape with strings of beads, hood laid back, full red cloak, straight brown hair, on the skeleton of rig.py. Parts: Body, Skirt, Front, Mantle, Hood, Cape, Jewels, Head, Hair; levels near, raid, far.
#   python3 tools/characters/red_wizard_3.py PICTURE     PICTURE: front and back drawn on template/hero_template.png; writes assets/characters/red_wizard_3.png and red_wizard_3.glb
#   python3 tools/characters/red_wizard_3.py             only the model
# The picture from behind leaves the cloak out; here it is whole and wide.
import os, sys, math
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rig, paint, flat, plate_hero as H, paladin, pirate_2, red_wizard, red_wizard_2, forest_ranger as ranger, assassin_2, fighter_2, wash
from rig import V
from plate_hero import put, grid, bind, pick, cell, tube
from flat import seen, round_, laid, el, tri, all_round
OUT = os.path.dirname(os.path.abspath(__file__)) + '/../../assets/characters/red_wizard_3'
FLAT = {'torsoF': ('f', (400, 725, 890, 1130), (370, 306)), 'torsoB': ('b', (358, 725, 848, 1130), (200, 165)), 'hairF': ('f', (335, 170, 955, 735), (300, 273)), 'hairB': ('b', (293, 170, 913, 775), (260, 254)), 'mantle': ('f', (230, 740, 560, 905), (300, 150)), 'hoodF': ('f', (340, 680, 650, 830), (190, 92)), 'hoodB': ('b', (300, 695, 610, 940), (190, 150)), 'skF': ('f', (355, 1070, 935, 1330), (360, 162)), 'skB': ('b', (313, 1070, 893, 1350), (270, 130)), 'panel': ('f', (510, 1090, 780, 1410), (190, 225)), 'brooch': ('f', (508, 783, 552, 827), (48, 48)), 'knob': ('f', (493, 1076, 537, 1120), (48, 48))}
CUT = {
    'sleeve': ('f', ((245, 920), (350, 915), (335, 1056), (214, 1040)), (110, 120)), 'cuff': ('f', ((210, 1058), (318, 1097), (312, 1152), (186, 1120)), (130, 74)), 'pants': ('f', ((738, 1390), (868, 1390), (858, 1500), (746, 1500)), (110, 96)), 'foot': ('f', ((430, 1530), (555, 1530), (572, 1584), (408, 1584)), (136, 58)), 'heel': ('b', ((385, 1530), (515, 1530), (522, 1584), (370, 1584)), (90, 46)), 'tassel': ('f', ((464, 1276), (497, 1276), (499, 1374), (459, 1374)), (36, 92)),
}
MADE = {'face': (400, 347), 'skin': (64, 48), 'red': (96, 64), 'black': (64, 64), 'gold': (32, 16), 'lace': (48, 32), 'cape': (244, 314), 'lining': (96, 96), 'strands': (80, 100)}
flat.setup(FLAT, CUT, MADE, {'torsoF': (V(0, 7, 0), V(.94, 1, 1)), 'torsoB': (V(0, 7, 0), V(.93, 1, 1)), 'hairF': (V(0, 11.8, 0), V(.9, .96, 1)), 'hairB': (V(0, 11.8, 0), V(.9, .96, 1))}, (), {'hair': 'strands', 'steel': 'gold', 'boot': 'pants', 'bootcuff': 'pants'})

BACK = [(94, 10.9), (100, 10.1), (110, 9.6), (125, 9.3), (140, 9.4), (152, 9.2), (166, 9.35), (180, 9.15)]
ENDS = [(-a, y) for a, y in BACK[::-1]] + [(-80, 10.95), (-67, 10.95), (-55, 11.15), (-43, 11.3), (-29, 11.5), (-22, 11.65), (-18, 11.15), (-6, 11.5), (5, 11.87), (15, 12.35), (23, 12.8), (31, 12.35), (39, 11.87), (49, 11.45), (57, 11.15), (67, 10.95), (80, 10.95)] + BACK
FACE = [(478, 660), (480, 528), (517, 510), (560, 492), (590, 468), (650, 404), (630, 452), (596, 517), (630, 492), (662, 455), (692, 408), (713, 364), (735, 410), (762, 457), (792, 497), (811, 528), (812, 660), (960, 660), (960, 800), (330, 800), (330, 660)]
NAPE = [(290, 690), (352, 694), (420, 722), (490, 748), (603, 757), (716, 748), (786, 722), (852, 694), (920, 690), (920, 850), (290, 850)]
RED, LACE = (160, 52, 56), (226, 204, 168); mirror = red_wizard.mirror
CAPE = (246, 300, 356, 404, 436), (882, 887, 888, 884, 876), (348, 400, 450, 490, 512), (757, 764, 778, 792, 804)
HOOD = ((392, 440, 500, 570, 642), (692, 708, 738, 772, 805)), ((350, 430, 500, 565, 642), (744, 756, 776, 796, 822)), ((350, 420, 490, 550, 603), (706, 738, 764, 776, 782)), ((308, 390, 440, 520, 603), (746, 792, 850, 908, 930))
join = red_wizard_2.join
FILL = {'torsoF': (mirror([(565, 735), (490, 850), (430, 882), (442, 950), (460, 1020), (446, 1066), (446, 1130)], 645), RED), 'torsoB': (mirror([(420, 760), (400, 960), (418, 1020), (394, 1066), (394, 1130)], 603), RED), 'mantle': ([(346, 752), (440, 766), (536, 800), (545, 828), (500, 862), (450, 888), (360, 899), (244, 890), (238, 874), (290, 800)], RED), 'hoodF': (join(HOOD[0], HOOD[1]), RED), 'hoodB': (join(HOOD[2], HOOD[3]), RED), 'panel': ([(550, 1090), (740, 1090), (760, 1200), (774, 1342), (720, 1376), (645, 1399), (570, 1376), (516, 1342), (533, 1200)], (206, 170, 112))}


def painted(path):
    from PIL import Image
    rs = np.random.RandomState(4); kept = {}
    def before(pic):
        for k in ('brooch', 'knob'): p, b, wh = FLAT[k]; kept[k] = Image.fromarray(pic['f'][0]).crop(b).resize(wh, Image.LANCZOS)
        def over_(p, o, c, r=3):
            a = pic[p][0]; x0, y0, x1, y1 = min(x for x, _ in o) - 12, min(y for _, y in o) - 12, max(x for x, _ in o) + 12, max(y for _, y in o) + 12; m = wash.blur(np.array(wash.within(o, a)), r)[y0:y1, x0:x1, None] / 255; n = wash.blur(rs.rand(y1 - y0, x1 - x0) * 255, 6)[:, :, None]; a[y0:y1, x0:x1] = np.clip(a[y0:y1, x0:x1] * (1 - m) + (np.array(c) + (n - n.mean()) * 2) * m, 0, 255)
        for s in (0, 1): over_('f', [(x if s else 1290 - x, y) for x, y in ((424, 690), (470, 690), (516, 738), (514, 850), (490, 846), (468, 770))], RED)     # no locks on hood and cape
        for x in (530, 760): over_('f', [(x - 24, 780), (x + 24, 780), (x + 24, 830), (x - 24, 830)], RED)
        for k, o in (('skF', [(452, 1066), (838, 1066), (884, 1165), (928, 1262), (928, 1298), (880, 1306), (770, 1316), (520, 1316), (410, 1306), (362, 1298), (362, 1262), (406, 1165)]), ('skB', [(394, 1066), (812, 1066), (850, 1160), (884, 1262), (884, 1298), (820, 1316), (720, 1332), (603, 1342), (486, 1332), (386, 1316), (322, 1298), (322, 1262), (356, 1160)])):     # beside the skirt its red goes on, and its lace
            p, b, _ = FLAT[k]; a = pic[p][0]; f = wash.blur(np.array(wash.within(o, a)), 1)[b[1]:b[3], b[0]:b[2], None] / 255; h, w = f.shape[:2]; y = np.arange(b[1], b[3])[:, None]; x = np.abs(np.arange(b[0], b[2])[None] - flat.MID[p]); f[:, max(0, 505 - b[0]):785 - b[0]] = 1 if k == 'skF' else f[:, max(0, 505 - b[0]):785 - b[0]]; edge = 1290 - (x / 285) ** 2 * 24; c = np.where((y < edge)[:, :, None], np.array((126, 42, 52)), np.where((y < edge + 12)[:, :, None], np.array((206, 168, 108)), np.array(LACE))); n = wash.blur(rs.rand(h, w) * 255, 6)[:, :, None]; a[b[1]:b[3], b[0]:b[2]] = np.clip(a[b[1]:b[3], b[0]:b[2]] * f + (c + (n - n.mean()) * 1.2) * (1 - f), 0, 255)
    cut = wash.patches(path, FLAT, CUT, rs, (FACE, NAPE, (166, 112, 76), (104, 64, 42)), FILL, paper=225, light=('cuff', 'tassel'), before=before, white=250); cut.update(kept)
    cut['cape'] = wash.image(wash.cloth(rs, (138, 44, 48), .5)[8:322, 8:252]); cut['lining'] = wash.image(wash.cloth(rs, (92, 62, 76))[40:136, 20:116]); cut['red'] = wash.even(rs, (128, 38, 44), 96, 64, 1.3); cut['black'] = wash.even(rs, (104, 40, 50), 64, 64, 1.1); cut['skin'] = wash.skin(rs); cut['gold'] = wash.metal(rs, (206, 168, 104)); cut['lace'] = wash.even(rs, LACE, 48, 32, .8)
    cut['face'] = paint.face(*MADE['face'], rs, **{**paint.WOMAN, 'hair': (126, 80, 54)}); flat.sheet(cut, OUT + '.png')


# ---------------------------------------------------------------- body
trunk, wide = ranger.trunk, assassin_2.wide
def body():
    H.part('Body'); bind(rig.torso); mid = lambda m: V(0, m[1], 0); A = all_round(pick(16, 8, 4)); Y = pick((8.9, 8.2, 7.4, 6.5, 5.7, 4.95), (8.9, 7.6, 6.1, 4.95), (8.7, 4.95))
    for lo, hi, name in ((-90, 90, 'torsoF'), (90, 270, 'torsoB')): U = np.linspace(lo, hi, len(A) // 2 + 1); laid([[trunk(a, y) for a in U] for y in Y], None, mid, uv=lambda q, name=name: seen(name, q))
    N_ = all_round(pick(12, 6, 4)); grid([[el(a, r, r * .94, y) for a in N_] for y, r in ((9.3, 1.18), (8.5, 1.3))], lambda u, v: cell('skin', tri(u * 3), v), mid)
    for s in (1, -1): ranger.leg(s, False, True); red_wizard.arm(s)


# ---------------------------------------------------------------- skirt with lace, its pointed panel
up = lambda y: (flat.FEET - y) / flat.DOT
def skirt():
    H.part('Skirt'); mid = lambda m: V(0, m[1] + .3, 0); bind(rig.skirt); S = all_round(pick(14, 8, 5)); grid([[wide(a, y, -.3) for a in S] for y in (5.2, 3.7)], lambda u, v: cell('pants', tri(u * 4), .02 + .96 * v), mid)
    A = all_round(pick(32, 10, 6)); low = lambda a: up(1306 + 8 * max(0, math.cos(math.radians(a))) + 32 * max(0, -math.cos(math.radians(a))))
    def f(a, t): y = 5.3 + (low(a) - 5.3) * t; w = math.cos(math.radians(a * 8)) if H.L == 0 else 0; return wide(a, y + .04 * w * (t == 1), .06 - .1 * t + .07 * t * w)
    round_(f, pick((0, .35, .7, 1), (0, 1), (0, 1)), 'skF', 'skB', A, mid)
    if H.L == 0: e = [f(a, 1) for a in A]; grid([e, [p * V(.96, 1, .96) + V(0, .03, 0) for p in e]], lambda u, v: cell('lace', tri(u * 9), v), V(0, 9, 0)); grid([[p * V(.96, 1, .96) + V(0, .03, 0) for p in e], [f(a, .3) * V(.93, 1, .93) for a in A]], lambda u, v: cell('black', tri(u * 4), v), lambda m: m * V(2, 1, 2), dark=.15)
def front():
    H.part('Front'); bind(rig.cloth('ClothFront')); W = pick((-1, -.66, -.33, 0, .33, .66, 1), (-1, 0, 1), (-1, 0, 1)); half = lambda y: float(np.interp(y, (2.0, 2.65, 4.1, 5.2), (1.32, 1.34, 1.16, .98))); low = lambda w: up(1398 - 54 * abs(w))
    def at(w, t): y = 5.14 + (low(w) - 5.14) * t; return V(half(y) * w, y, wide(0, y, .09 + .15 * t)[2] - .12 * w * w)
    R = [[at(w, t) for w in W] for t in pick((0, .35, .7, 1), (0, 1), (0, 1))]; laid(R, None, lambda m: m - V(0, 0, 2), uv=lambda q: seen('panel', q * V(.97, 1, 1) + V(0, .03, 0)))
    if H.L == 0: B = [[p - V(0, 0, .12) for p in r] for r in R]; laid(B, None, lambda m: m + V(0, 0, 2), uv=lambda q: cell('black', .5 + q[0] / 4, .5), dark=.2); g = lambda R: [r[0] for r in R] + R[-1][1:-1] + [r[-1] for r in R[::-1]]; grid([g(R), g(B)], lambda u, v: cell('gold', tri(u * 9), v), V(0, 3.9, 2.3))


# ---------------------------------------------------------------- shoulder cape, hood, cloak, jewels
ROWS = ((12, 1.5, 1.45, (8.45, 9.0, 9.3, 9.3, 9.25)), (26, 2.5, 2.1, (8.3, 8.7, 9.1, 9.0, 8.85)), (28, 3.6, 2.45, (7.95, 8.1, 8.55, 8.1, 7.8)), (29, 4.65, 2.7, (7.35, 7.2, 7.15, 6.8, 6.5)))
def mantle(): pirate_2.mantle(ROWS=ROWS, lines=CAPE, torn=0)
def hood(): red_wizard_2.hood(HOOD, False)
def cape(): pirate_2.cape(tuple(.1 + .09 * math.cos(i * 1.9) for i in range(19)))
def jewels():
    H.part('Jewels')
    if H.L == 2: return
    def knob(name, c, r, o):
        o = o / np.linalg.norm(o); x = np.cross(V(0, 1, 0), o); x /= np.linalg.norm(x); u = np.cross(o, x); n = pick(8, 5); Q = np.linspace(0, 2 * math.pi, n + 1); e = [c + (x * math.cos(q) + u * math.sin(q)) * r for q in Q]; w = [cell(name, .5 + .46 * math.cos(q), .5 - .46 * math.sin(q)) for q in Q]
        put([(e[i], e[i + 1], c + o * r * .55) for i in range(n)], [(w[i], w[i + 1], cell(name, .5, .5)) for i in range(n)], c - o * 3, True)
        if H.L == 0: grid([e, [p - o * .22 for p in e]], lambda u, v: cell('gold', tri(u * 3), v), c - o * .1, dark=.1)
    bind(rig.only('Chest'))
    for s in (1, -1): knob('brooch', V(1.2 * s, 8.2, 2.42), .25, V(.35 * s, .1, 1))
    for s in (1, -1):
        bind(rig.skirt); a = 40 * s; p = wide(a, 5.12, .14); knob('knob', p, .25, p * V(1, 0, 1))
        if H.L: continue
        q = wide(36 * s, 3.3, .16); o = q * V(1, 0, 1) / np.linalg.norm(q * V(1, 0, 1)); x = np.cross(V(0, 1, 0), o); k = [q + x * i * w + V(0, y, 0) for i, w, y in ((-1, .13, 0), (1, .13, 0), (1, .22, -1.02), (-1, .22, -1.02))]; m = sum(k) / 4     # a tassel: front, back and sides
        for d, f in ((.1, 1), (-.06, -1)): z = [j + o * d for j in k]; t = [cell('tassel', *c) for c in ((.06, .01), (.94, .01), (.94, .98), (.06, .98))]; put([(z[0], z[1], z[2]), (z[0], z[2], z[3])], [(t[0], t[1], t[2]), (t[0], t[2], t[3])], m - o * f * 3, False)
        for i, j in ((1, 2), (3, 0), (2, 3)): put([(k[i] + o * .1, k[j] + o * .1, k[j] - o * .06), (k[i] + o * .1, k[j] - o * .06, k[i] - o * .06)], [(cell('lace', 0, 0), cell('lace', 1, 0), cell('lace', 1, 1)), (cell('lace', 0, 0), cell('lace', 1, 1), cell('lace', 0, 1))], m, False, .1)


def head(): H.head(True)
def hair():
    fighter_2.short(ENDS, [-180, -140, -110, -100, -94, -67, -55, -29, -18, -6, 5, 23, 39, 57, 67, 94, 100, 110, 140, 180], [-180, -125, -96, -55, -18, 5, 23, 57, 96, 125, 180], (.95, .86, 1))
    if H.L == 2: return
    bind(lambda q: (lambda t: {'Head': 1 - .8 * t, 'Chest': .8 * t})(rig.ramp(9.6 - q[1], 0, 1.2)))
    for s in (1, -1):
        M = lambda x, y, z: V(x * s, y, z); paladin.curl(pick([M(2.14, 11.95, 1.25), M(2.16, 10.9, 1.4), M(2.06, 10.0, 1.6), M(1.9, 9.3, 2.1), M(1.66, 8.6, 2.5), M(1.56, 7.9, 2.72)], [M(2.1, 11.8, 1.35), M(2.06, 10.0, 1.6), M(1.56, 7.95, 2.65)]), pick((.3, .9, .9, .76, .5, .03), (.95, .85, .05)))     # long locks before the ears
        if H.L == 0: bind(rig.only('Head')); paladin.curl([M(2.5, 11.7, -.45), M(2.62, 10.9, -.5), M(2.78, 10.2, -.5), M(2.86, 9.6, -.4), M(2.66, 9.15, -.2)], (.5, .9, .95, .6, .03)); bind(lambda q: (lambda t: {'Head': 1 - .8 * t, 'Chest': .8 * t})(rig.ramp(9.6 - q[1], 0, 1.2)))
    paladin.ears()


if __name__ == '__main__':
    if len(sys.argv) > 1: painted(sys.argv[1])
    H.OUT = OUT; H.save(flat.build((body, skirt, front, mantle, hood, cape, jewels, head, hair)))
