# The female red wizard: red robe with black and golden scrolls down the front and the back, golden hem, frilled shoulder cape, rope belt with tassels, wide cuffs, black boots, long red cloak, blond hair, on the skeleton of rig.py. Her hood is headgear (red_hood in headgear.py). Parts: Body, Robe, Front, Frill, Cape, Belt, Head, Hair; levels near, raid, far.
#   python3 tools/characters/red_wizard.py PICTURE     PICTURE: front and back drawn on template/hero_template.png; writes assets/characters/red_wizard.png and red_wizard.glb
#   python3 tools/characters/red_wizard.py             only the model
# The picture from behind leaves the cloak out; here it is whole and wide.
import os, sys, math
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rig, paint, flat, plate_hero as H, paladin, pirate_2, forest_ranger as ranger, assassin_2, fighter_2, wash
from rig import V
from plate_hero import put, grid, bind, pick, cell, tube
from flat import seen, round_, laid, el, tri, all_round
OUT = os.path.dirname(os.path.abspath(__file__)) + '/../../assets/characters/red_wizard'
FLAT = {'torsoF': ('f', (400, 725, 890, 1130), (340, 281)), 'torsoB': ('b', (358, 725, 848, 1130), (300, 248)), 'hairF': ('f', (335, 170, 955, 735), (300, 273)), 'hairB': ('b', (293, 170, 913, 735), (200, 182)), 'robeF': ('f', (330, 1070, 960, 1420), (300, 167)), 'robeB': ('b', (288, 1070, 918, 1430), (300, 171)), 'front': ('f', (505, 1095, 780, 1490), (190, 273)), 'capF': ('f', (215, 680, 1075, 895), (400, 100)), 'capB': ('b', (173, 680, 1033, 895), (400, 100))}
CUT = {
    'sleeve': ('f', ((250, 860), (395, 870), (335, 1030), (215, 1005)), (110, 120)), 'cuff': ('f', ((192, 1022), (340, 1062), (322, 1142), (178, 1102)), (130, 74)), 'pants': ('f', ((430, 1420), (560, 1420), (560, 1490), (430, 1490)), (110, 60)), 'boot': ('b', ((380, 1420), (520, 1420), (520, 1500), (385, 1500)), (110, 64)), 'heel': ('b', ((385, 1520), (515, 1520), (515, 1586), (375, 1586)), (90, 46)), 'foot': ('f', ((420, 1525), (560, 1525), (565, 1584), (405, 1584)), (136, 58)),
    'rope': ('f', ((450, 1028), (620, 1052), (620, 1072), (450, 1048)), (150, 20)), 'knot': ('f', ((622, 1086), (670, 1086), (670, 1126), (622, 1126)), (48, 40)),
}
MADE = {'face': (400, 347), 'skin': (64, 48), 'red': (96, 64), 'black': (64, 64), 'gold': (32, 16), 'cape': (244, 314), 'lining': (96, 96), 'strands': (80, 100)}
flat.setup(FLAT, CUT, MADE, {'torsoF': (V(0, 7, 0), V(.93, 1, 1)), 'torsoB': (V(0, 7, 0), V(.93, 1, 1)), 'hairF': (V(0, 11.8, 0), V(.92, .96, 1)), 'hairB': (V(0, 11.8, 0), V(.92, .96, 1)), 'robeF': (V(0, 5, 0), V(.87, .98, 1)), 'robeB': (V(0, 5, 0), V(.87, .98, 1)), 'capF': (V(0, 8.4, 0), V(.95, .95, 1)), 'capB': (V(0, 8.4, 0), V(.95, .95, 1))}, (), {'hair': 'strands', 'steel': 'gold', 'bootcuff': 'boot'})

BACK = [(94, 10.7), (99, 9.9), (108, 9.5), (118, 9.7), (130, 9.3), (142, 9.5), (155, 9.15), (168, 9.4), (180, 9.1)]
ENDS = [(-a, y) for a, y in BACK[::-1]] + [(-80, 10.8), (-62, 10.9), (-52, 11.0), (-44, 11.15), (-30, 11.3), (-21, 11.5), (-13, 11.1), (-5, 11.5), (5, 11.95), (13, 12.25), (20, 12.6), (26, 12.3), (34, 11.9), (43, 11.5), (54, 11.1), (64, 10.85), (80, 10.8)] + BACK
DRAWN = [(450, 640), (455, 520), (480, 455), (520, 410), (580, 376), (645, 356), (700, 368), (760, 402), (815, 444), (845, 520), (850, 640), (828, 640), (812, 540), (806, 520), (770, 480), (740, 440), (706, 392), (690, 420), (660, 475), (614, 526), (600, 528), (640, 480), (570, 505), (500, 530), (487, 530), (482, 600), (487, 640)]     # the hair that her hood leaves to see
FACE = [(300, 150), (1000, 150), (1000, 800), (300, 800), (300, 640)] + DRAWN + DRAWN[:1] + [(300, 640)]
RED = (150, 50, 54)
mirror = lambda h, m: h + [(2 * m - x, y) for x, y in h[::-1]]
FILL = {'torsoF': (mirror([(530, 760), (440, 850), (442, 930), (450, 1000), (448, 1036)], 645), RED), 'torsoB': (mirror([(500, 760), (400, 860), (398, 940), (404, 1000), (404, 1034)], 603), RED),
        'robeF': (mirror([(520, 1100), (442, 1104), (408, 1180), (374, 1290), (362, 1352), (420, 1390), (470, 1400), (560, 1400)], 645), RED), 'robeB': (mirror([(500, 1095), (396, 1100), (360, 1190), (326, 1300), (318, 1354), (380, 1386), (430, 1402), (540, 1410)], 603), RED),
        'front': (mirror([(556, 1100), (549, 1230), (533, 1340), (520, 1416), (600, 1460), (645, 1484)], 645), (150, 118, 76)), 'capF': (mirror([(470, 715), (370, 702), (330, 722), (304, 762), (316, 786), (370, 800), (408, 828), (430, 832), (460, 848), (505, 868), (522, 850), (580, 868), (645, 878)], 645), RED), 'capB': (mirror([(430, 720), (350, 712), (300, 730), (266, 764), (276, 776), (330, 806), (376, 832), (420, 846), (470, 864), (486, 846), (540, 866), (603, 874)], 603), RED)}


def painted(path):
    rs = np.random.RandomState(4)
    def before(pic):     # the cape whole, without the locks and the collar that lie on it
        a = pic['f'][0]; n = wash.blur(rs.rand(130, 340) * 255, 7)[:, :, None]; n = (n - n.mean()) * 1.3
        for o in ([(478, 700), (812, 700), (812, 752), (740, 764), (645, 792), (550, 764), (478, 752)], [(440, 690), (530, 740), (520, 800), (496, 830), (484, 800), (470, 750)], [(850, 690), (760, 740), (772, 800), (796, 830), (806, 800), (820, 750)]): m = wash.blur(np.array(wash.within(o, a)), 2)[690:820, 475:815, None] / 255; a[690:820, 475:815] = np.clip(a[690:820, 475:815] * (1 - m) + (np.array((168, 50, 56)) + n) * m, 0, 255)
    cut = wash.patches(path, FLAT, CUT, rs, (FACE, [(250, 100), (1000, 100), (1000, 900), (250, 900)], (222, 198, 146), (156, 122, 78)), FILL, paper=225, light=('rope', 'knot'), before=before)
    cut['cape'] = wash.image(wash.cloth(rs, (138, 44, 48), .5)[8:322, 8:252]); cut['lining'] = wash.image(wash.cloth(rs, (92, 72, 84))[40:136, 20:116]); cut['red'] = wash.even(rs, (128, 38, 44), 96, 64, 1.3); cut['black'] = wash.even(rs, (68, 62, 62), 64, 64, 1.1); cut['skin'] = wash.skin(rs); cut['gold'] = wash.metal(rs, (206, 168, 104))
    cut['face'] = paint.face(*MADE['face'], rs, **{**paint.WOMAN, 'hair': (150, 112, 66)}); flat.sheet(cut, OUT + '.png')


# ---------------------------------------------------------------- body
trunk, wide, tag = ranger.trunk, assassin_2.wide, pirate_2.tag
def body():
    H.part('Body'); bind(rig.torso); mid = lambda m: V(0, m[1], 0); A = all_round(pick(16, 8, 4)); Y = pick((8.9, 8.2, 7.4, 6.5, 5.7, 4.95), (8.9, 7.6, 6.1, 4.95), (8.7, 4.95))
    for lo, hi, name in ((-90, 90, 'torsoF'), (90, 270, 'torsoB')): U = np.linspace(lo, hi, len(A) // 2 + 1); laid([[trunk(a, y) for a in U] for y in Y], None, mid, uv=lambda q, name=name: seen(name, q))
    N_ = all_round(pick(12, 6, 4)); nk = lambda a, r, y: el(a, r, r * .94, y); grid([[nk(a, r, y) for a in N_] for y, r in ((9.3, 1.18), (8.5, 1.3))], lambda u, v: cell('skin', tri(u * 3), v), mid)
    if H.L < 2:     # the black collar, open in front
        B = np.linspace(8, 352, pick(15, 7)); g = lambda a: .45 * max(0, 1 - min(a, 360 - a) / 55); R = [[nk(a, r, y - g(a) * k) for a in B] for y, r, k in ((9.28, 1.44, 1), (8.5, 1.52, .6))]; grid(R, lambda u, v: cell('black', tri(u * 3), v), mid)
        if H.L == 0: grid([[p * V(1.01, 1, 1.01) + V(0, .05, 0) for p in R[0]], [p * V(1.04, 1, 1.04) - V(0, .07, 0) for p in R[0]]], lambda u, v: cell('gold', tri(u * 5), v), mid)
    for s in (1, -1): ranger.leg(s, False); arm(s)


def arm(s):
    """A plain sleeve that widens to a broad cuff, a bare hand."""
    K = '.L' if s > 0 else '.R'; M = lambda x, y, z: V(x * s, y, z); sh, e, wr = rig.AT['Arm' + K], rig.AT['Fore' + K], rig.AT['Hand' + K]; ua = (e - sh) / np.linalg.norm(e - sh); fa = (wr - e) / np.linalg.norm(wr - e); n = pick(9, 5, 3); side = M(1, 0, 0); bind(rig.arm(K))
    if H.L == 2: tube([sh + M(-.5, -.2, 0), e, wr], [.7, .9, .95], 3, 'sleeve', 1, False); bind(rig.only('Hand' + K)); tube([wr, wr + fa * 1.6], [.75, .45], 3, 'skin', 1, False); return
    r = [(sh + M(-.6, -.1, 0), .7), (sh + ua * .5, .84), (e - ua * .3, .9), (e + fa * .3, .94), (e + fa * .75, .98)] if H.L == 0 else [(sh + M(-.5, -.1, 0), .7), (e - ua * .1, .92), (e + fa * .75, .98)]; tube([p for p, _ in r], [q for _, q in r], n, 'sleeve', 1, False, 2)
    x = side - fa * (side @ fa); x /= np.linalg.norm(x); z = V(0, 0, 1) - fa * fa[2]; z -= x * (z @ x); z /= np.linalg.norm(z); ring = lambda t, w: [e + fa * t + (x * math.sin(q) + z * math.cos(q)) * w for q in np.linspace(-math.pi * .5, math.pi * 1.5, pick(13, 7))]; ax = lambda p: e + fa * ((p - e) @ fa)
    grid([ring(.6, 1.04), ring(1.5, 1.12)], lambda u, v: cell('cuff', .03 + .94 * tri(u * 2), .03 + .94 * v), ax)
    if H.L == 0: grid([ring(.6, .9), ring(.6, 1.04)], lambda u, v: cell('gold', tri(u * 3), v), e + fa * 2); grid([ring(1.5, 1.12), ring(1.3, .6)], lambda u, v: cell('black', tri(u * 3), v), e, dark=.3)
    bind(rig.only('Hand' + K)); h = wr + fa * .62 + M(0, 0, .1)
    if H.L == 0: tube([wr - fa * .4, wr + fa * .1, h, h + fa * .6, h + fa * 1.02, h + fa * 1.2], [.5, .55, .74, .72, .5, .16], 7, 'skin', .85, True, 1, 0, side); tube([h + M(-.18, .2, .4), h + fa * .35 + M(-.3, 0, .72), h + fa * .75 + M(-.38, 0, .68), h + fa * .95 + M(-.4, 0, .6)], [.2, .28, .24, .06], 5, 'skin', 1, True, 1, .05)
    else: tube([wr, h + fa * .2, h + fa * 1.15], [.5, .76, .4], 5, 'skin', .85, True, 1, 0, side)


# ---------------------------------------------------------------- robe, its long front, frilled cape
def robe():
    H.part('Robe'); bind(rig.skirt); mid = lambda m: V(0, m[1] + .3, 0); S = all_round(pick(14, 8, 5)); grid([[wide(a, y, -.2) for a in S] for y in (5.2, 3.5)], lambda u, v: cell('pants', tri(u * 4), .02 + .96 * v), mid)
    A = all_round(pick(28, 10, 6)); low = lambda a: 2.02 + .22 * math.sin(math.radians(a)) ** 2; f = lambda a, t: wide(a, 5.14 + (low(a) - 5.14) * t, .04 + .02 * t + (.07 * t * math.cos(math.radians(a * 7)) if H.L == 0 else 0)); round_(f, pick((0, .35, .7, 1), (0, 1), (0, 1)), 'robeF', 'robeB', A, mid)
    if H.L == 0: e = [f(a, 1) for a in A]; grid([e, [p * V(.95, 1, .95) for p in e]], lambda u, v: cell('gold', tri(u * 9), v), V(0, 9, 0)); grid([[p * V(.95, 1, .95) for p in e], [f(a, .3) * V(.93, 1, .93) for a in A]], lambda u, v: cell('lining', tri(u * 4), v), lambda m: m * V(2, 1, 2), dark=.2)
def front():
    H.part('Front'); bind(rig.cloth('ClothFront')); W = pick((-1, -.5, 0, .5, 1), (-1, 0, 1), (-1, 0, 1)); half = lambda y: float(np.interp(y, (1.8, 2.6, 5.2), (1.44, 1.36, 1.08))); low = lambda w: 1.13 + .7 * abs(w)
    def at(w, t): y = 5.14 + (low(w) - 5.14) * t; x = half(y) * w; return V(x, y, wide(0, y, .17 + .05 * t)[2] - .1 * w * w)
    R = [[at(w, t) for w in W] for t in pick((0, .35, .7, 1), (0, 1), (0, 1))]; laid(R, None, lambda m: m - V(0, 0, 2), uv=lambda q: seen('front', q * V(.84, 1, 1) + V(0, .03, 0)))
    if H.L == 0: B = [[p - V(0, 0, .13) for p in r] for r in R]; laid(B, None, lambda m: m + V(0, 0, 2), uv=lambda q: cell('black', .5 + q[0] / 4, .5), dark=.2); g = lambda R: [r[0] for r in R] + R[-1][1:-1] + [r[-1] for r in R[::-1]]; grid([g(R), g(B)], lambda u, v: cell('gold', tri(u * 9), v), V(0, 3.4, 2.3))
def frill():
    H.part('Frill'); bind(lambda q: (lambda t, k: {'Chest': 1 - t, 'Shoulder' + k: .45 * t, 'Arm' + k: .55 * t})(rig.ramp(abs(q[0]), 1.6, 3.8), '.L' if q[0] > 0 else '.R')); A = all_round(pick(40, 12, 6))
    ROWS = ((1.62, 1.55, (8.5, 8.75, 9.1, 9.15, 9.15)), (2.45, 2.0, (8.3, 8.6, 9.05, 8.95, 8.85)), (3.5, 2.3, (7.9, 8.12, 8.55, 8.2, 8.0)), (4.1, 2.6, (7.45, 7.55, 7.95, 7.6, 7.42)))
    def at(a, r): rx, rz, h = ROWS[r]; b = min(abs(a), 360 - abs(a)); w = (0, 0, .25, 1)[r] * (min(1, max(0, (b - 14) / 20)) if H.L == 0 else 0) * math.cos(math.radians(a * 10)); k = 1 + .055 * w; return el(a, rx * k, rz * k, float(np.interp(b, (0, 45, 90, 135, 180), h)) + .1 * w, 2.05)
    R = pick((0, 1, 2, 3), (0, 1, 3), (1, 3)); away = lambda m: V(m[0] * .6, m[1] - 1.2, m[2] * .5); 
    def uv(a, r, n):     # from the neck to the hem as in the picture, wherever the hem hangs
        b = min(abs(a), 360 - abs(a)); b = 180 - b if b > 90 else b; x = 326 * (b / 90) ** .92; top = float(np.interp(x, (0, 150, 326), (714, 708, 742))); low = float(np.interp(x, (0, 65, 125, 185, 215, 275, 326), (868, 860, 850, 838, 824, 793, 770))); s = 1 if (a % 360) < 180 else -1; return cell(n, .5 + s * (1 if n == 'capF' else -1) * x / 860, (top + (low - top) * (.03, .35, .72, .98)[r] - 680) / 215)
    T, U = [], []
    for r0, r1 in zip(R, R[1:]):
        for a, b in zip(A, A[1:]): n = 'capF' if math.cos(math.radians((a + b) / 2)) > 0 else 'capB'; c = ((a, r0), (b, r0), (b, r1), (a, r1)); q = [at(*k) for k in c]; w = [uv(k + (.01 if k == a else -.01), r, n) for k, r in c]; T += [(q[0], q[1], q[2]), (q[0], q[2], q[3])]; U += [(w[0], w[1], w[2]), (w[0], w[2], w[3])]
    put(T, U, away)
    if H.L == 0: e = [at(a, 3) for a in A]; grid([e, [p * V(.82, 1, .84) + V(0, .25, 0) for p in e]], lambda u, v: cell('red', tri(u * 8), v), lambda m: m + V(m[0], -2, m[2]) * 3, dark=.35)
def cape(): pirate_2.cape(tuple(.1 + .09 * math.cos(i * 1.9) for i in range(19)))


def belt():
    H.part('Belt')
    if H.L == 2: return
    bind(rig.torso); A = np.linspace(-180, 180, pick(20, 8) + 1); f = lambda a: max(0, math.cos(math.radians(a)))
    for y in (lambda a: 5.66 - .1 * f(a), lambda a: 5.4 - .22 * f(a) ** 2)[:pick(2, 1)]:
        C = [(.0, .11), (.13, 0), (0, -.11)]; grid([[wide(a, y(a) + h, .09 + o) for a in A] for o, h in C], lambda u, v: cell('rope', tri(u * 6), .04 + .92 * v), lambda m: V(0, m[1], 0))
    if H.L == 0: p = wide(0, 5.12, .26); tube([p + V(-.3, 0, -.05), p + V(0, .03, .05), p + V(.3, 0, -.05)], [.1, .24, .1], 6, 'knot', 1, True, 1, 0, V(0, 1, 0))


def head(): H.head(True)
def hair():
    fighter_2.short(ENDS, [-180, -142, -108, -99, -94, -62, -44, -30, -13, 5, 20, 34, 54, 64, 94, 99, 108, 142, 180], [-180, -120, -96, -44, -13, 20, 54, 96, 120, 180], (.9, .84, .9))
    if H.L == 2: return
    bind(lambda q: (lambda t: {'Head': 1 - .8 * t, 'Chest': .8 * t})(rig.ramp(9.6 - q[1], 0, 1.2)))
    for s in (1, -1): paladin.curl(pick([V(2.0 * s, 11.5, 1.3), V(2.08 * s, 10.6, 1.35), V(1.98 * s, 9.8, 1.6), V(1.72 * s, 9.1, 2.1), V(1.5 * s, 8.5, 2.5), V(1.56 * s, 8.0, 2.75)], [V(2.0 * s, 11.5, 1.3), V(2.02 * s, 9.9, 1.6), V(1.55 * s, 8.1, 2.65)]), pick((.7, .8, .74, .66, .44, .03), (.85, .75, .05)))     # locks before the ears, over the cape
    paladin.ears()


if __name__ == '__main__':
    if len(sys.argv) > 1: painted(sys.argv[1])
    H.OUT = OUT; H.save(flat.build((body, robe, front, frill, cape, belt, head, hair)))
