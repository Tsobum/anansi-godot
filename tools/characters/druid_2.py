# The female druid: olive bodice and laced leather, cream puffed sleeves, buckled bracers, torn leafy skirt, one legging, strap round the other thigh, wide boots, green cloak with leaves on both shoulders, two belts, pouch, long dark hair with a braid behind and leaves in it, on the skeleton of rig.py. Parts: Body, Mantle, Hood, Leaves, Skirt, Cape, Belt, Head, Hair; levels near, raid, far.
#   python3 tools/characters/druid_2.py PICTURE     PICTURE: front and back drawn on template/hero_template.png; writes assets/characters/druid_2.png and druid_2.glb
#   python3 tools/characters/druid_2.py             only the model
# She wears the pirate's curls in her own paint. The picture from behind leaves the cloak out; here it is whole and wide. A bronze leaf hangs from her clasp and her ears.
import os, sys, math
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rig, paint, flat, plate_hero as H, pirate, pirate_2, druid, forest_ranger as ranger, forest_ranger_3, assassin_2, wash
from rig import V
from plate_hero import put, grid, bind, pick, cell, tube
from flat import seen, laid, el, tri, all_round
OUT = os.path.dirname(os.path.abspath(__file__)) + '/../../assets/characters/druid_2'
FLAT = {'torsoF': ('f', (400, 725, 890, 1130), (340, 281)), 'hairF': ('f', (335, 165, 955, 560), (300, 191)), 'hairB': ('b', (215, 165, 991, 965), (360, 371)), 'mantle': ('f', (215, 680, 560, 920), (210, 146)), 'hoodB': ('b', (345, 680, 861, 900), (64, 32)), 'front': ('f', (335, 1085, 955, 1360), (270, 120))}
CUT = {
    'sleeve': ('f', ((250, 915), (350, 905), (375, 1010), (285, 1022)), (100, 84)), 'vambrace': ('f', ((230, 1008), (322, 1044), (295, 1130), (200, 1116)), (120, 120)), 'wrap': ('f', ((302, 1040), (338, 1052), (306, 1122), (278, 1116)), (60, 80)), 'cuff': ('f', ((202, 1138), (254, 1148), (240, 1182), (180, 1176)), (72, 48)),
    'pants': ('f', ((720, 1322), (855, 1322), (855, 1366), (722, 1366)), (100, 40)), 'bootcuff': ('b', ((362, 1398), (542, 1398), (544, 1436), (358, 1436)), (130, 36)), 'boot': ('b', ((388, 1455), (525, 1455), (522, 1508), (388, 1508)), (110, 46)), 'heel': ('b', ((378, 1530), (515, 1530), (515, 1586), (372, 1586)), (90, 42)), 'foot': ('f', ((425, 1532), (560, 1532), (565, 1582), (408, 1584)), (136, 56)),
    'strap': ('f', ((600, 1076), (760, 1030), (760, 1052), (600, 1098)), (150, 24)), 'buckle': ('f', ((514, 1076), (572, 1076), (572, 1118), (514, 1118)), (58, 42)), 'pouch': ('f', ((846, 1052), (906, 1046), (922, 1156), (848, 1176)), (80, 104)),
}
MADE = {'face': (400, 347), 'skin': (64, 48), 'glove': (48, 48), 'green': (96, 64), 'fold': (96, 64), 'brown': (48, 48), 'leather': (64, 64), 'leafA': (48, 64), 'leafB': (48, 64), 'leafC': (48, 64), 'gold': (32, 16), 'cape': (244, 314), 'lining': (96, 96), 'strands': (112, 128)}
flat.setup(FLAT, CUT, MADE, {'torsoF': (V(0, 7, 0), V(.93, 1, 1)), 'hairB': (V(0, 11.0, 0), V(.95, .97, 1)), 'hairF': (V(0, 12.4, 0), V(.95, .96, 1)), 'front': (V(0, 4, 0), V(.95, 1, 1))}, (), {'hair': 'strands', 'steel': 'gold'})

ENDS = [(-180, 11.0), (-150, 11.0), (-122, 11.0), (-100, 11.0), (-75, 10.95), (-60, 11.0), (-50, 11.2), (-40, 11.45), (-30, 11.75), (-22, 11.95), (-16, 10.95), (-9, 11.35), (-3, 11.65), (3, 11.2), (10, 11.75), (17, 12.35), (24, 12.0), (30, 11.65), (36, 11.2), (43, 11.5), (50, 10.9), (60, 11.0), (75, 10.95), (100, 11.0), (122, 11.0), (150, 11.0), (180, 11.0)]
FACE = [(335, 660), (470, 660), (490, 640), (483, 586), (487, 524), (526, 498), (560, 474), (612, 406), (606, 480), (593, 553), (625, 520), (660, 475), (655, 524), (690, 470), (710, 436), (714, 404), (745, 461), (762, 524), (784, 492), (806, 531), (797, 598), (812, 640), (830, 660), (955, 660), (955, 800), (335, 800)]
CROWN = [(645, 212), (540, 226), (470, 264), (428, 312), (442, 400), (456, 450), (424, 520), (440, 620), (850, 620), (888, 520), (878, 440), (858, 350), (818, 282), (750, 230)]; AROUND = [(300, 100), (1000, 100), (1000, 700), (300, 700), (300, 212)] + CROWN + CROWN[:1] + [(300, 212)]
LOCKS = [(600, 206), (500, 216), (420, 262), (372, 340), (350, 430), (330, 500), (336, 600), (306, 660), (298, 760), (336, 826), (380, 846), (440, 884), (520, 922), (600, 950), (700, 920), (780, 884), (850, 842), (884, 800), (898, 700), (880, 600), (864, 500), (846, 430), (832, 335), (780, 254), (700, 212)]
NAPE = [(215, 165), (991, 165), (991, 1000), (215, 1000), (215, 500)] + LOCKS[5:] + LOCKS[:6] + [(215, 500)]
GREEN, BROWN = (118, 132, 84), (104, 70, 52)
FILL = {'torsoF': ([(560, 700), (730, 700), (780, 790), (844, 850), (850, 920), (838, 990), (840, 1040), (444, 1040), (450, 990), (440, 920), (452, 850), (510, 790)], BROWN), 'mantle': ([(402, 722), (440, 712), (500, 720), (548, 770), (560, 790), (500, 838), (440, 858), (400, 868), (350, 876), (290, 880), (250, 896), (240, 890), (262, 850), (300, 800), (340, 760)], GREEN), 'hoodB': ([(0, 0), (1, 0), (0, 1)], GREEN),
        'front': ([(430, 1092), (850, 1092), (880, 1180), (932, 1338), (900, 1308), (850, 1286), (800, 1282), (765, 1312), (720, 1290), (685, 1248), (650, 1244), (615, 1208), (590, 1218), (545, 1236), (500, 1232), (470, 1198), (440, 1230), (400, 1258), (378, 1280), (354, 1296), (390, 1190)], GREEN)}
LINES = (246, 292, 350, 420, 492), (890, 876, 872, 860, 836), (404, 424, 450, 490, 540), (724, 722, 724, 736, 776)


def painted(path):
    from PIL import Image, ImageDraw
    rs = np.random.RandomState(4)
    def before(pic):
        a = pic['f'][0]; n = wash.blur(rs.rand(220, 320) * 255, 6)[:, :, None]; n = n - n.mean()     # mantle and breast whole, without hair and star
        for o, c, k in (([(418, 680), (500, 700), (516, 760), (500, 850), (470, 850), (440, 790), (424, 730)], GREEN, 1.6), ([(604, 770), (645, 752), (686, 770), (694, 800), (684, 822), (645, 846), (606, 822), (596, 800)], (242, 204, 178), .3)): m = wash.blur(np.array(wash.within(o, a)), 3)[660:880, 400:720, None] / 255; a[660:880, 400:720] = np.clip(a[660:880, 400:720] * (1 - m) + (np.array(c) + n * k) * m, 0, 255)
    cut = wash.patches(path, FLAT, CUT, rs, ([FACE, AROUND], NAPE, (100, 80, 68), (52, 40, 34)), FILL, light=('sleeve',), white=252, before=before)
    cut['cape'] = wash.image(wash.cloth(rs, (102, 118, 78), .45)[8:322, 8:252]); cut['lining'] = wash.image(wash.cloth(rs, (70, 88, 76))[40:136, 20:116]); cut['green'] = wash.even(rs, (116, 120, 78), 96, 64, 1.7); cut['fold'] = wash.image(wash.cloth(rs, (104, 122, 76))[60:124, 30:126]); cut['brown'] = wash.even(rs, (72, 58, 48), 48, 48, 1.2); cut['leather'] = wash.even(rs, BROWN, 64, 64, 1.4); cut['glove'] = wash.even(rs, (84, 64, 52), 48, 48, 1.2); cut['skin'] = wash.skin(rs); cut['gold'] = wash.metal(rs, (176, 136, 92))
    for k, c in (('leafA', (138, 154, 86)), ('leafB', (180, 166, 86)), ('leafC', (186, 142, 92))): i = Image.new('RGB', (144, 192), tuple(int(v * .8) for v in c)); forest_ranger_3.leaf(ImageDraw.Draw(i), 72, 3, 134, 186, c, 0, 4); cut[k] = i.resize((48, 64), Image.LANCZOS)
    cut['strands'] = wash.image(forest_ranger_3.tresses(rs, 240, 128, tone=(112, 88, 72), line_=(58, 42, 34))[:, 80:192])
    cut['face'] = paint.face(*MADE['face'], rs, **{**paint.WOMAN, 'hair': (62, 48, 42)}); flat.sheet(cut, OUT + '.png')


# ---------------------------------------------------------------- body
trunk, wide, tag, leaf = ranger.trunk, assassin_2.wide, pirate_2.tag, druid.leaf
def body():
    H.part('Body'); bind(rig.torso); mid = lambda m: V(0, m[1], 0); A = all_round(pick(16, 8, 4)); Y = pick((8.9, 8.2, 7.4, 6.5, 5.7, 4.95), (8.9, 7.6, 6.1, 4.95), (8.7, 4.95))
    for lo, hi in ((-90, 90), (90, 270)): U = np.linspace(lo, hi, len(A) // 2 + 1); laid([[trunk(a, y) for a in U] for y in Y], None, mid, uv=(lambda q: seen('torsoF', q)) if lo < 0 else lambda q: cell('leather', .5 + q[0] / 6, min(max((8.9 - q[1]) / 4, .02), .98)))
    N_ = all_round(pick(12, 6, 4)); grid([[el(a, r, r * .94, y) for a in N_] for y, r in ((9.3, 1.2), (8.5, 1.34))], lambda u, v: cell('skin', tri(u * 3), v), mid)
    bind(rig.skirt); grid([[wide(a, y, -.18) for a in N_] for y in (5.2, 3.9)], lambda u, v: cell('brown', tri(u * 4), v), mid); P = H.CELL['pants']
    for s in (1, -1):     # a legging on her left leg, her right one bare with a strap
        H.CELL['pants'] = P if s > 0 else H.CELL['skin']; ranger.leg(s, False); ranger.arm(s, True, .16)
        if H.L == 2: continue
        x = 1.6 * s; bind(rig.leg('.L' if s > 0 else '.R')); n = pick(10, 6); R = lambda y, r, dx=0.0: [V(x - dx * s + math.sin(q) * r, y, math.cos(q) * r) for q in np.linspace(0, 2 * math.pi, n + 1)]; ax = lambda m: V(x, m[1], 0); grid([R(4.5, 1.14, .25), R(3.62, 1.26)], lambda u, v: cell('brown', tri(u * 3), v), ax)
        if s < 0: grid([R(3.24, 1.2), R(3.0, 1.22)], lambda u, v: cell('strap', tri(u * 2), v), ax)
        if H.L == 0:
            grid([R(3.62, 1.26), R(3.7, 1.0)], lambda u, v: cell('brown', tri(u * 3), v), V(x, 6, 0), dark=.35); grid([R(2.36, 1.02), R(2.28, 1.2), R(1.5, 1.34), R(1.62, .9)], lambda u, v: cell('bootcuff', tri(u * 2), v), ax)     # wide cuffs
            for d, n_ in ((V(.8 * s, .55, .1), 'leafA'), (V(.9 * s, -.25, .1), 'leafA')): leaf(V(x + .85 * s, 1.15, .25), d, V(0, .1, 1), .55, .17, n_, True, .04)
    H.CELL['pants'] = P
def mantle(): pirate_2.mantle(lines=LINES, torn=.13)
def hood():
    pirate_2.hood()
    if H.L == 2: return
    bind(rig.only('Chest')); c = V(0, 8.32, 2.18)     # the clasp with its leaf
    for s in (1, -1): tube([V(1.12 * s, 8.5, 1.92), V(.55 * s, 8.36, 2.12), c], [.08, .07, .06], 4, 'gold', 1, False)
    leaf(c + V(0, .3, .02), V(0, -1, .05), V(0, .1, 1), .85, .3, 'leafC', lift=.08)
def leaves(): druid.leaves()


TORN = (.1, .4, .05, .3, .5, .15, .35, 0, .3, .1, .4, .2, .1); HEM = ((350, 1300), (378, 1284), (400, 1262), (440, 1234), (470, 1202), (492, 1180), (530, 1130), (562, 1186), (590, 1222), (615, 1212), (650, 1248), (685, 1252), (720, 1295), (765, 1316), (800, 1286), (850, 1290), (900, 1312), (938, 1345))
def skirt():
    H.part('Skirt'); mid = lambda m: V(0, m[1] + .3, 0); bind(rig.skirt); low = lambda a: (flat.FEET - float(np.interp(645 + (wide(a, 3.2, .2)[0] * .95) * flat.DOT, *zip(*HEM)))) / flat.DOT
    A = np.linspace(-72, 72, pick(25, 9, 5)); F = [[wide(a, 5.14 + (low(a) - 5.14) * t, .06 + .16 * t) for a in A] for t in pick((0, .5, 1), (0, 1), (0, 1))]; laid(F, None, mid, uv=lambda q: seen('front', q))
    U = np.linspace(72, 288, pick(len(TORN), 6, 4)); B = [[wide(a, 5.14 + (2.75 + (TORN[i] if H.L == 0 else .2) - 5.14) * t, .06 + .14 * t) for i, a in enumerate(U)] for t in pick((0, .5, 1), (0, 1), (0, 1))]; grid(B, lambda u, v: cell('green', tri(u * 3), v), mid)
    if H.L: return
    for R in (F, B): grid([[p * V(.95, 1, .95) for p in r] for r in R], lambda u, v: cell('lining', tri(u * 3), v), lambda m: m * V(2, 1, 2), dark=.2); e = [r[0] for r in R] + R[-1][1:-1] + [r[-1] for r in R[::-1]]; grid([e, [p * V(.95, 1, .95) for p in e]], lambda u, v: cell('green', tri(u * 5), v), sum(e) / len(e), dark=.15)
    for a, y, h, n in ((-62, 4.9, 1.0, 'leafA'), (-50, 4.85, 1.0, 'leafB'), (-38, 4.8, .85, 'leafA'), (-76, 4.9, .9, 'leafB'), (28, 4.85, .85, 'leafB'), (-98, 4.9, .9, 'leafA')): p = wide(a, y, .26); leaf(p, V(p[0] * .12, -1, p[2] * .12), p * V(1, 0, 1), h, h * .3, n)
def cape(): pirate_2.cape()
def belt():
    H.part('Belt')
    if H.L == 2: return
    bind(rig.torso); mid = lambda m: V(0, m[1], 0); A = np.linspace(-180, 180, pick(20, 8) + 1)
    for m, o in ((lambda a: 5.62 - .12 * math.cos(math.radians(a)), .1), (lambda a: 5.3 + .28 * math.sin(math.radians(a)), .17))[:pick(2, 2)]: grid([[wide(a, m(a) + k * .15, o) for a in A] for k in (1, -1)], lambda u, v: cell('strap', tri(u * 4), .03 + .94 * v), mid)
    tag('buckle', -30, 5.17, .36, .27, .25); ranger.pouch(wide(54, 4.85, .45), V(1.25, 1.4, .68), rig.torso)


def head(): H.head(True)
def hair():
    pirate.ENDS = ENDS; pirate.hair()
    if H.L: return
    bind(rig.only('Head')); c = V(-2.55, 12.35, 1.15)     # sprig and ear-rings
    for d, h in (((-.75, .7, .1), 1.05), ((.05, 1, .1), .9), ((-1, .0, .15), 1.0), ((-.55, -.8, .2), .95)): leaf(c, V(*d), V(-.3, .1, 1), h, h * .3, 'leafA', True, .06)
    tube([c + V(.55, .35, .12), c, c + V(-.35, -.45, .1), c + V(-.75, -1.1, .05)], [.03, .07, .05, .02], 4, 'gold', 1, False); leaf(c + V(-.72, -1.0, .06), V(-.2, -1, 0), V(0, 0, 1), .45, .13, 'leafB', True, .03)
    for s in (1, -1): p = V(2.5 * s, 9.95, .1); tube([p, p - V(0, .25, 0)], [.05, .05], 4, 'gold', 1, False); leaf(p - V(0, .2, 0), V(0, -1, 0), V(0, 0, 1), .6, .18, 'leafC', True, .03)


if __name__ == '__main__':
    if len(sys.argv) > 1: painted(sys.argv[1])
    H.OUT = OUT; H.save(flat.build((body, mantle, hood, leaves, skirt, cape, belt, head, hair)))
