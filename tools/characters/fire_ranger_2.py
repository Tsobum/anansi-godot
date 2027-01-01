# The female fire ranger: torn cream shirt and cloth, strap across the chest, belts with four pouches, torn flaps, wide dark trousers, wrapped boots, bandaged hands with leather bracers, brown scarf, long black hair, on the skeleton of rig.py. Parts: Body, Skirt, Scarf, Belt, Head, Hair; levels near, raid, far. Her turban and the cloth over her face are pieces of their own: turban and brown_cloth in headgear.py.
#   python3 tools/characters/fire_ranger_2.py PICTURE     PICTURE: front and back drawn on template/hero_template.png; writes assets/characters/fire_ranger_2.png and fire_ranger_2.glb
#   python3 tools/characters/fire_ranger_2.py             only the model
import os, sys, math
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rig, paint, flat, plate_hero as H, pirate, pirate_2, paladin_4, forest_ranger as ranger, assassin_2, wash
from rig import V
from plate_hero import put, grid, bind, pick, cell, tube
from flat import seen, laid, el, tri, all_round
OUT = os.path.dirname(os.path.abspath(__file__)) + '/../../assets/characters/fire_ranger_2'
SCARF = (400, 680, 890, 880)
FLAT = {'torsoF': ('f', (400, 725, 890, 1130), (370, 306)), 'torsoB': ('b', (358, 725, 848, 1130), (300, 248)), 'hairF': ('f', (335, 170, 955, 735), (120, 109)), 'hairB': ('b', (293, 170, 913, 960), (300, 382)), 'scarfF': ('f', SCARF, (280, 114)), 'scarfB': ('f', SCARF, (140, 57)), 'tabF': ('f', (520, 1130, 780, 1435), (180, 211)), 'tabB': ('b', (440, 1130, 760, 1440), (180, 174))}
CUT = {
    'sleeve': ('f', ((275, 850), (395, 845), (350, 950), (235, 950)), (100, 90)), 'vambrace': ('f', ((212, 1000), (325, 1045), (290, 1140), (192, 1122)), (120, 110)), 'wrap': ('f', ((236, 968), (330, 985), (322, 1018), (238, 992)), (80, 36)), 'cuff': ('f', ((192, 1148), (275, 1156), (268, 1194), (180, 1188)), (80, 40)),
    'pants': ('f', ((420, 1350), (560, 1350), (555, 1412), (425, 1412)), (140, 66)), 'boot': ('f', ((425, 1440), (562, 1440), (558, 1505), (428, 1505)), (130, 64)), 'foot': ('f', ((430, 1515), (555, 1515), (568, 1578), (408, 1578)), (136, 66)), 'heel': ('b', ((390, 1515), (505, 1515), (530, 1578), (365, 1578)), (90, 48)),
    'strap': ('b', ((415, 1036), (790, 1036), (790, 1058), (415, 1058)), (160, 24)), 'buckle': ('f', ((617, 1039), (696, 1039), (696, 1089), (617, 1089)), (80, 50)), 'pouch': ('f', ((471, 1107), (547, 1107), (545, 1194), (474, 1194)), (84, 90)), 'flap': ('b', ((345, 1205), (425, 1205), (395, 1310), (300, 1310)), (90, 100)),
}
MADE = {'face': (400, 347), 'skin': (64, 48), 'glove': (48, 48), 'gold': (32, 16), 'cream': (120, 90), 'brown': (64, 64), 'strands': (80, 100)}
flat.setup(FLAT, CUT, MADE, {'torsoF': (V(0, 7, 0), V(.94, 1, 1)), 'torsoB': (V(0, 7, 0), V(.94, 1, 1)), 'hairB': (V(0, 9, 0), V(.86, .97, 1)), 'scarfF': (V(0, 8.4, 0), V(.74, .96, 1)), 'scarfB': (V(0, 8.4, 0), V(.74, .9, 1))}, (), {'hair': 'strands', 'steel': 'gold', 'leather': 'strap', 'bootcuff': 'boot'})

ENDS = [(-180, 11.0), (-150, 11.0), (-122, 11.0), (-100, 11.0), (-75, 10.95), (-60, 11.0), (-48, 11.3), (-38, 11.9), (-28, 12.5), (-15, 12.8), (0, 12.9), (15, 12.8), (28, 12.5), (38, 11.9), (48, 11.3), (60, 11.0), (75, 10.95), (100, 11.0), (122, 11.0), (150, 11.0), (180, 11.0)]
TURBAN = [(342, 360), (362, 265), (400, 215), (430, 145), (475, 135), (580, 75), (650, 40), (715, 33), (900, 60), (960, 85), (1000, 130), (1080, 200), (1095, 255), (1142, 320), (1152, 425), (1135, 500), (1110, 545), (1000, 602), (880, 638), (740, 646), (600, 641), (490, 603), (365, 536), (340, 480)]
TURBAN = [(round(500 + (x - 583) / 1.534), round(200 + (y - 31) / 1.534)) for x, y in TURBAN]
NAPE = [TURBAN, [(280, 160), (1000, 160), (1000, 500), (844, 535), (700, 560), (500, 560), (361, 535), (280, 500)], [(280, 500), (361, 535), (402, 640), (404, 730), (440, 795), (458, 840), (505, 825), (540, 870), (575, 865), (603, 925), (603, 970), (280, 970)], [(1000, 500), (845, 535), (806, 640), (800, 750), (762, 840), (720, 825), (695, 870), (640, 865), (603, 925), (603, 970), (1000, 970)]]
CREAM, BROWN = (222, 206, 176), (112, 90, 72)
TAB_F = ((537, 1352), (560, 1347), (583, 1343), (594, 1368), (606, 1388), (637, 1427), (674, 1388), (694, 1379), (720, 1352), (742, 1360), (765, 1365)); TAB_B = ((456, 1359), (480, 1352), (505, 1346), (544, 1395), (576, 1391), (610, 1434), (641, 1392), (672, 1374), (700, 1357), (726, 1362), (749, 1359))
mirror = lambda h, m: h + [(2 * m - x, y) for x, y in h[::-1]]
NECK = mirror([(498, 694), (540, 727), (590, 744), (645, 750)], 645); NECK = [(x, y) for x, y in NECK] + [(806, 775), (760, 815), (700, 838), (645, 844), (590, 838), (530, 815), (490, 775)]
FILL = {'torsoF': (mirror([(420, 735), (412, 850), (434, 900), (443, 981), (450, 1017), (450, 1140)], 645), CREAM), 'torsoB': (mirror([(378, 735), (384, 850), (392, 981), (405, 1017), (400, 1140)], 603), CREAM), 'scarfF': (NECK, BROWN), 'scarfB': (NECK, BROWN),
        'tabF': ([(553, 1147), (544, 1248), *TAB_F, (762, 1242), (746, 1147)], CREAM), 'tabB': ([(462, 1147), (452, 1248), *TAB_B, (752, 1242), (742, 1147)], CREAM)}


def painted(path):
    rs = np.random.RandomState(4)
    def before(pic):     # no hair on the shirt
        for s in (0, 1): wash.over(pic, 'f', [(x if s else 1290 - x, y) for x, y in ((424, 740), (500, 765), (512, 876), (470, 884), (432, 880))], CREAM, rs)
        for p in 'fb': wash.over(pic, p, [(370, 1088), (900, 1088), (900, 1150), (370, 1150)], (116, 78, 56), rs)
        wash.over(pic, 'b', [(385, 725), (825, 725), (815, 890), (740, 905), (640, 950), (606, 942), (590, 885), (470, 880), (388, 850)], CREAM, rs)
    cut = wash.patches(path, FLAT, CUT, rs, ([[(0, 0), (1248, 0), (1248, 1664), (0, 1664)]], NAPE, (64, 55, 51), (34, 28, 27)), FILL, paper=232, light=('cuff', 'wrap'), before=before)
    cut['cream'] = wash.image(wash.cloth(rs, (200, 186, 162), .45)[60:150, 30:150]); cut['brown'] = wash.even(rs, (104, 88, 80), 64, 64, 1.3); cut['glove'] = wash.even(rs, (222, 204, 176), 48, 48, 1.2); cut['skin'] = wash.skin(rs); cut['gold'] = wash.metal(rs, (176, 150, 116))
    from PIL import Image, ImageDraw
    w, h = MADE['face']; f = paint.face(w, h, rs, **{**paint.WOMAN, 'hair': (48, 38, 36)}).resize((w * 3, h * 3), Image.BICUBIC); ImageDraw.Draw(f).polygon([((u + 2.1) / 4.2 * w * 3, (12.54 - v) / 3.64 * h * 3) for u, v in ((0, 12.05), (.045, 11.75), (0, 11.4), (-.045, 11.75))], fill=(140, 92, 70)); cut['face'] = f.resize((w, h), Image.LANCZOS)     # the mark on her brow
    flat.sheet(cut, OUT + '.png')


# ---------------------------------------------------------------- body
trunk, wide, tag = ranger.trunk, assassin_2.wide, pirate_2.tag
TORN = (.1, .45, .0, .3, .55, .1, .35, 0, .25, .05, .4, .1, .5, .2, .05, .5, .1)
def body():
    H.part('Body'); bind(rig.torso); mid = lambda m: V(0, m[1], 0); A = all_round(pick(16, 8, 4)); Y = pick((8.9, 8.2, 7.4, 6.5, 5.7, 4.95), (8.9, 7.6, 6.1, 4.95), (8.7, 4.95))
    for lo, hi, name in ((-90, 90, 'torsoF'), (90, 270, 'torsoB')): U = np.linspace(lo, hi, len(A) // 2 + 1); laid([[trunk(a, y) for a in U] for y in Y], None, mid, uv=lambda q, name=name: seen(name, q))
    N_ = all_round(pick(12, 6, 4)); grid([[el(a, r, r * .94, y) for a in N_] for y, r in ((9.3, 1.18), (8.5, 1.3))], lambda u, v: cell('skin', tri(u * 3), v), mid)
    for s in (1, -1):
        K = '.L' if s > 0 else '.R'; x = 1.6 * s; ranger.leg(s, False); ranger.arm(s, True); n = pick(10, 6, 4); bind(rig.leg(K)); R = lambda y, r, z=0.0: [V(x + math.sin(q) * r, y, z + math.cos(q) * r) for q in np.linspace(0, 2 * math.pi, n + 1)]
        grid([R(*r) for r in pick(((4.5, 1.1, -.2), (3.3, 1.3), (2.5, 1.42), (1.98, 1.3), (1.84, .9)), ((4.4, 1.1, -.2), (2.5, 1.42), (1.84, .95)), ((4.3, 1.1, -.2), (2.0, 1.36)))], lambda u, v: cell('pants', tri(u * 2), .03 + .94 * v), lambda m: V(x, m[1] + .2, 0))     # wide trousers over the boots
        sh, e = rig.AT['Arm' + K], rig.AT['Fore' + K]; ua = (e - sh) / np.linalg.norm(e - sh); o = np.cross(ua, V(0, 0, 1)); o /= np.linalg.norm(o); z = np.cross(o, ua); bind(rig.arm(K)); ring = lambda t, r, j=0.0: [sh + ua * (t + j * TORN[i % 17]) + (o * math.cos(q) + z * math.sin(q)) * r for i, q in enumerate(np.linspace(0, 2 * math.pi, pick(12, 6, 4) + 1)[:-1])]; shut = lambda p: p + p[:1]; away = lambda m: sh + ua * ((m - sh) @ ua)
        if H.L == 2: continue
        bind(rig.shoulder(K, .75)); grid([shut(ring(-.72, .62)), shut(ring(-.3, .9)), shut(ring(.12, .98, .5 if H.L == 0 else .2))], lambda u, v: cell('cream', tri(u * 3), v), away)     # the torn end of the shirt
        if H.L: continue
        grid([shut(ring(.12, .98, .5)), shut(ring(-.1, .8))], lambda u, v: cell('cream', tri(u * 3), v), lambda m: m + ua * -3, dark=.3); bind(rig.arm(K))
        fa = rig.AT['Hand' + K] - e; fa /= np.linalg.norm(fa); c = e - ua * .12; grid([[c + ua * t + (o * math.cos(q) + z * math.sin(q)) * r for q in np.linspace(0, 2 * math.pi, 9)] for t, r in ((-.34, .84), (-.3, .92), (.2, .94))], lambda u, v: cell('wrap', tri(u * 2), v), lambda m: c + ua * ((m - c) @ ua))     # bandage above the bracer
        if s > 0:
            for t in (.62, .98): grid([[q + ua * k for q in shut(ring(t, .9))] for k in (-.1, .1)], lambda u, v: cell('strap', tri(u * 3), v), away)     # two straps round her left arm


# ---------------------------------------------------------------- torn cloth in front and behind, flaps, belts
def panel(name, low, top, z, bone):
    """A torn cloth that hangs from the belt; low: its lower edge in the picture."""
    m = flat.MID['f' if z > 0 else 'b']; k = pick(range(len(low)), (0, 2, 5, 8, 10), (0, 5, 10)); n = len(low) - 1; bind(rig.cloth(bone))
    def at(i, t): x0 = top[0] + (top[1] - top[0]) * i / n; x = (x0 + (low[i][0] - x0) * t - m) / flat.DOT; y1 = (flat.FEET - low[i][1]) / flat.DOT; y = 4.95 + (y1 - 4.95) * t; return V(x, y, z * (wide(0, y, .02 + .2 * t)[2] - .14 * x * x))
    R = [[at(i, t) for i in k] for t in pick((0, .35, .7, 1), (0, 1), (0, 1))]; laid(R, None, lambda q: q - V(0, 0, 2 * z), uv=lambda q: seen(name, V(q[0] * z, q[1], 0) if z < 0 else q) if z > 0 else seen(name, V(-q[0], q[1], 0)))
    if H.L == 0: B = [[p - V(0, 0, .1 * z) for p in r] for r in R]; laid(B, None, lambda q: q + V(0, 0, 2 * z), uv=lambda q: cell('cream', .5 + q[0] / 4, .5), dark=.3); g = lambda R: [r[0] for r in R] + R[-1][1:-1] + [r[-1] for r in R[::-1]]; grid([g(R), g(B)], lambda u, v: cell('cream', tri(u * 9), v), V(0, 3.9, 1.5 * z), dark=.15)
def skirt():
    H.part('Skirt'); mid = lambda m: V(0, m[1] + .3, 0); bind(rig.skirt); S = all_round(pick(14, 8, 5)); grid([[wide(a, y, -.2) for a in S] for y in (5.2, 3.6)], lambda u, v: cell('pants', tri(u * 4), .02 + .96 * v), mid)
    for s in (1, -1):
        for name, lo, off, low in (('cream', 44, .06, (3.0, 2.2, 2.5, 1.5, 1.95, 2.3, 2.75)), ('flap', 21, .2, (2.95, 2.75, 2.95, 2.8, 3.1)), ('flap', 96, .12, (2.3, 1.6, 2.4, 2.15, 2.75, 2.6, 2.95))):
            if H.L == 2 and name == 'flap' and lo == 21: continue
            hi = {44: 104, 21: 48, 96: 152}[lo]; k = list(range(len(low)))[::pick(1, 2, 3)]; n = len(low) - 1; f = lambda i, t: wide(s * (lo + (hi - lo) * i / n), 4.95 + (low[i] - 4.95) * t, off + (.16 + .1 * math.cos(i * 2.2) * (H.L == 0)) * t)
            T_ = pick((0, .5, 1), (0, 1), (0, 1)); R = [[f(i, t) for i in k] for t in T_]; uv = lambda u, v: cell(name, .03 + .94 * u, .03 + .94 * v); grid(R, uv, mid)
            if H.L == 0: B = [[p * V(.95, 1, .95) for p in r] for r in R]; grid(B, uv, lambda m: m * V(2, 1, 2), dark=.3); g = lambda R: [r[0] for r in R] + R[-1][1:-1] + [r[-1] for r in R[::-1]]; grid([g(R), g(B)], uv, V(2 * s, 4.2, 0), dark=.2)
    panel('tabF', TAB_F, (553, 746), 1, 'ClothFront'); panel('tabB', TAB_B, (462, 742), -1, 'ClothBack')
def belt():
    H.part('Belt')
    if H.L == 2: return
    bind(rig.torso); mid = lambda m: V(0, m[1], 0); A = np.linspace(-180, 180, pick(16, 8) + 1)
    for m, o, h in (((lambda a: 5.6), .08, .29), ((lambda a: 4.9 - .16 * math.sin(math.radians(a))), .17, .15), ((lambda a: 4.82 + .2 * math.sin(math.radians(a))), .13, .14))[:pick(3, 2)]: grid([[wide(a, m(a) + k * h, o) for a in A] for k in (1, -1)], lambda u, v: cell('strap', tri(u * 2), .03 + .94 * v), mid)
    if H.L == 0: tag('buckle', 2, 5.6, .42, .3, .16); tag('buckle', 15, 4.72, .28, .2, .27); grid([[wide(a, 5.31, .08) for a in A], [wide(a, 5.28, -.05) for a in A]], lambda u, v: cell('strap', tri(u * 2), .9), V(0, 9, 0), dark=.3)
    for a, y, z in ((-70, 4.55, (1.15, 1.35, .7)), (-31, 4.62, (.86, 1.0, .55)), (32, 4.5, (1.0, 1.15, .6)), (70, 4.6, (1.0, 1.2, .65))): ranger.pouch(wide(a, y, .42), V(*z))


def scarf(): paladin_4.scarf()
def head(): H.head(True)
def hair():
    cap, long_, flick = pirate.cap, pirate.long_, pirate.flick; pirate.ENDS = ENDS
    pirate.cap = lambda a, r: (lambda q: V(q[0] * .87, 12 + (q[1] - 12) * (.84 if q[1] > 12 else 1), q[2] * (.94 if q[2] > 0 else .86)))(cap(a, r))
    pirate.long_ = lambda a, r: (lambda q: V(q[0] * (.9 + .02 * r), 11.25 - (11.25 - q[1]) * 1.16, q[2] * (.9 + .03 * r)))(long_(a, r)); pirate.flick = lambda P, W: flick([p * V(.96, 1, 1) + (p - P[0]) * -.3 for p in P], [w * .72 for w in W]) if P[0][1] < 11.4 else None; pirate.hair(); pirate.cap, pirate.long_, pirate.flick = cap, long_, flick     # no curls where the turban sits


if __name__ == '__main__':
    if len(sys.argv) > 1: painted(sys.argv[1])
    H.OUT = OUT; H.save(flat.build((body, skirt, scarf, belt, head, hair)))
