# The male red wizard: bald, with pale blue signs on his head, short red cape with a border of triangles and hanging crystals, hood laid back, long red coat with patterned edges, wide sleeves with golden cuffs, sash with a chain of beads, strap with a book at his hip, brown boots, on the skeleton of rig.py. Parts: Body, Coat, Mantle, Hood, Belt, Book, Head; levels near, raid, far.
#   python3 tools/characters/red_wizard_2.py PICTURE     PICTURE: front and back drawn on template/hero_template.png; writes assets/characters/red_wizard_2.png and red_wizard_2.glb
#   python3 tools/characters/red_wizard_2.py             only the model
# He has the face of all men; only the crown of his head is his own.
import os, sys, math
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rig, paint, flat, plate_hero as H, paladin, pirate_2, druid, red_wizard, forest_ranger as ranger, assassin_2, cleric_3, wash
from rig import V
from plate_hero import put, grid, bind, pick, cell, tube
from flat import seen, round_, laid, el, tri, all_round
OUT = os.path.dirname(os.path.abspath(__file__)) + '/../../assets/characters/red_wizard_2'
FLAT = {'torsoF': ('f', (400, 725, 890, 1130), (320, 264)), 'torsoB': ('b', (358, 725, 848, 1130), (260, 215)), 'mantle': ('f', (265, 730, 630, 950), (330, 199)), 'hoodF': ('f', (360, 640, 636, 816), (190, 121)), 'hoodB': ('b', (335, 650, 611, 904), (190, 175)), 'coatF': ('f', (728, 1095, 978, 1490), (190, 300)), 'coatB': ('b', (270, 1095, 610, 1460), (210, 225)), 'tunic': ('f', (555, 1090, 745, 1262), (130, 118)), 'brooch': ('f', (575, 760, 715, 896), (100, 97))}
CUT = {
    'sleeve': ('f', ((285, 880), (420, 905), (345, 1060), (215, 1010)), (110, 120)), 'cuff': ('f', ((180, 1044), (345, 1092), (338, 1142), (166, 1074)), (130, 50)), 'pants': ('f', ((505, 1250), (600, 1250), (590, 1370), (500, 1370)), (96, 90)), 'bootcuff': ('f', ((515, 1396), (592, 1400), (590, 1440), (520, 1444)), (100, 48)), 'boot': ('b', ((400, 1455), (520, 1455), (515, 1510), (400, 1510)), (110, 50)), 'heel': ('b', ((400, 1530), (515, 1530), (515, 1586), (385, 1586)), (90, 42)), 'foot': ('f', ((430, 1530), (560, 1530), (562, 1584), (408, 1584)), (136, 56)),
    'strap': ('f', ((606, 956), (506, 1052), (532, 1080), (632, 984)), (140, 38)), 'clasp': ('f', ((725, 811), (613, 925), (667, 979), (779, 865)), (150, 72)), 'sash': ('f', ((600, 1050), (845, 1046), (850, 1096), (600, 1102)), (160, 32)), 'cover': ('f', ((372, 1058), (430, 1098), (398, 1250), (337, 1208)), (84, 116)), 'pages': ('f', ((436, 1098), (494, 1108), (450, 1256), (405, 1244)), (56, 116)),
}
MADE = {'headF': (376, 440), 'headB': (282, 330), 'skin': (64, 48), 'red': (96, 64), 'black': (64, 64), 'lining': (64, 64), 'gold': (32, 16), 'leather': (48, 48), 'drop': (32, 48), 'gem': (32, 48)}
flat.setup(FLAT, CUT, MADE, {'torsoF': (V(0, 7, 0), V(.93, 1, 1)), 'torsoB': (V(0, 7, 0), V(.93, 1, 1))}, (), {'face': 'skin', 'steel': 'gold', 'hair': 'leather'})
RED = (160, 52, 56); mirror = lambda h, m: h + [(2 * m - x, y) for x, y in h[::-1]]
# lines in the picture, from the side of the body to its middle
CAPE = (282, 335, 430, 500, 557), (822, 846, 900, 922, 936), (368, 400, 450, 540, 612), (752, 756, 766, 794, 812)
RIM, FOLD = ((412, 450, 500, 560, 624), (656, 688, 720, 754, 800)), ((374, 430, 500, 560, 624), (734, 733, 752, 782, 808)); RIMB, FOLDB = ((392, 440, 490, 540, 603), (670, 682, 704, 720, 728)), ((350, 405, 470, 530, 603), (732, 752, 820, 872, 893))
HEMF, HEMB = ((0, .3, .65, 1), (1480, 1456, 1436, 1400)), ((0, .3, .7, .999, 1), (1400, 1428, 1446, 1450, 1326))     # of the coat: from its edge to the side, from the side to the slit behind
join = lambda a, b: list(zip(*a)) + list(zip(*b))[::-1]
FILL = {'torsoF': (mirror([(520, 750), (450, 850), (440, 930), (424, 1000), (436, 1046), (436, 1096)], 645), RED), 'torsoB': (mirror([(480, 750), (400, 850), (392, 940), (384, 1000), (396, 1040), (396, 1096)], 603), RED), 'mantle': ([(330, 772), (380, 750), (450, 762), (540, 790), (612, 808), (598, 850), (560, 938), (500, 924), (430, 901), (335, 847), (282, 824), (282, 804)], RED), 'hoodF': (join(RIM, FOLD), RED), 'hoodB': (join(RIMB, FOLDB), RED),
        'coatF': ([(736, 1100), (852, 1100), (910, 1230), (966, 1396), (922, 1437), (870, 1457), (824, 1479)], RED), 'coatB': ([(396, 1104), (603, 1108), (603, 1322), (577, 1448), (480, 1440), (380, 1420), (282, 1398), (340, 1230)], RED), 'tunic': ([(566, 1098), (732, 1098), (730, 1240), (645, 1248), (572, 1240)], RED)}


def crown(pic, rs):
    """His head from the front and the back: the shared face, skin above it, and his blue signs."""
    w, h = 450, 526; f = np.array(paint.face(402, 348, rs, **{**paint.MAN, 'hair': (112, 100, 96), 'bald': True})).astype(float); n = wash.blur(rs.rand(h, w) * 255, 12)[:, :, None]; base = np.array((248, 217, 188)) + (n - n.mean()) * .35; out = {}
    for k, p in (('headF', 'f'), ('headB', 'b')):
        a = base.copy(); m = np.zeros((h, w, 1))
        if p == 'f': m[178:526, 24:426] = 1; m = wash.blur(m[:, :, 0] * 255, 9)[:, :, None] / 255 * m; z = a.copy(); z[178:526, 24:426] = f; z[:178] = a[:178]; a = a * (1 - m) + z * m
        x = flat.MID[p] - 225; s = pic[p][0][214:740, x:x + w].astype(float); b = np.clip((s[:, :, 2] - s[:, :, 0] - 4) / 26, 0, 1); b[:, np.abs(np.arange(w) - 225) > 196] = 0; b[:4] = 0; b = wash.blur(b * 255, .7)[:, :, None] / 255; g = wash.blur(b[:, :, 0] * 255, 9)[:, :, None] / 255     # a soft glow round them
        a = a * (1 - .4 * g) + np.array((196, 232, 250)) * .4 * g; a = a * (1 - b) + np.clip(s * np.array((.86, 1, 1.04)), 0, 255) * b; out[k] = wash.image(a).resize(MADE[k])
    return out


def painted(path):
    from PIL import Image, ImageDraw
    rs = np.random.RandomState(4); heads = crown(flat.pictures(path), rs)
    kept = {}
    def before(pic):     # the coat without the beads, its upper edge from the other side; no brooch and no crystals on the cloth below them
        p, b, wh = FLAT['brooch']; kept['brooch'] = Image.fromarray(pic['f'][0]).crop(b).resize(wh, Image.LANCZOS)
        def over_(p, o):
            a = pic[p][0]; x0, y0, x1, y1 = min(x for x, _ in o) - 12, min(y for _, y in o) - 12, max(x for x, _ in o) + 12, max(y for _, y in o) + 12; m = wash.blur(np.array(wash.within(o, a)), 3)[y0:y1, x0:x1, None] / 255; n = wash.blur(rs.rand(y1 - y0, x1 - x0) * 255, 6)[:, :, None]; a[y0:y1, x0:x1] = np.clip(a[y0:y1, x0:x1] * (1 - m) + (np.array((158, 47, 52)) + (n - n.mean()) * 2.2) * m, 0, 255)
        over_('f', [(645, 764), (706, 815), (706, 832), (662, 892), (628, 892), (582, 832), (582, 815)])
        for p, x, y in (('f', 498, 918), ('f', 433, 896), ('f', 800, 914), ('f', 874, 884), ('b', 458, 914), ('b', 752, 914), ('b', 365, 880), ('b', 846, 880)): over_(p, [(x - 14, y), (x + 14, y), (x + 14, y + 74), (x - 14, y + 74)])
        a = pic['f'][0]; n = wash.blur(rs.rand(140, 110) * 255, 7)[:, :, None]; n = (n - n.mean()) * 2.4; m = wash.blur(np.array(wash.within([(782, 1096), (880, 1096), (888, 1214), (806, 1214)], a)), 7)[1095:1235, 780:890, None] / 255
        a[1095:1222, 690:789] = a[1095:1222, 502:601][:, ::-1]; a[1095:1235, 780:890] = np.clip(a[1095:1235, 780:890] * (1 - m) + (np.array((166, 46, 52)) + n) * m, 0, 255)
    cut = wash.patches(path, FLAT, CUT, rs, (None, None, (110, 78, 58), (60, 42, 36)), FILL, paper=225, light=('pages',), before=before, white=250); cut.pop('strands'); cut.update(heads); cut.update(kept)
    cut['red'] = wash.even(rs, (134, 42, 48), 96, 64, 1.3); cut['black'] = wash.even(rs, (88, 66, 72), 64, 64, 1.1); cut['lining'] = wash.even(rs, (96, 74, 84), 64, 64, 1.3); cut['leather'] = wash.even(rs, (92, 62, 48), 48, 48, 1.3); cut['skin'] = wash.skin(rs); cut['gold'] = wash.metal(rs, (206, 168, 104))
    for k, top in (('drop', 16), ('gem', 6)): i = Image.new('RGB', (32, 48), (178, 138, 88)); d = ImageDraw.Draw(i); d.rectangle((0, top, 16, 48), fill=(214, 236, 226) if k == 'drop' else (150, 206, 184)); d.rectangle((16, top, 32, 48), fill=(168, 204, 194) if k == 'drop' else (98, 162, 142)); d.line((0, top, 32, top), fill=(84, 62, 56), width=2); cut[k] = i
    flat.sheet(cut, OUT + '.png')


# ---------------------------------------------------------------- body
trunk, wide, leaf = ranger.trunk, assassin_2.wide, druid.leaf
spot = lambda name, px, py: seen(name, V((px - flat.MID[FLAT[name][0]]) / flat.DOT * (1 if FLAT[name][0] == 'f' else -1), (flat.FEET - py) / flat.DOT, 0))
def body():
    H.part('Body'); bind(rig.torso); mid = lambda m: V(0, m[1], 0); A = all_round(pick(16, 8, 4)); Y = pick((8.9, 8.2, 7.4, 6.5, 5.7, 4.95), (8.9, 7.6, 6.1, 4.95), (8.7, 4.95))
    for lo, hi, name in ((-90, 90, 'torsoF'), (90, 270, 'torsoB')): U = np.linspace(lo, hi, len(A) // 2 + 1); laid([[trunk(a, y) for a in U] for y in Y], None, mid, uv=lambda q, name=name: seen(name, q))
    N_ = all_round(pick(12, 6, 4)); nk = lambda a, r, y: el(a, r, r * .94, y); grid([[nk(a, r, y) for a in N_] for y, r in ((9.3, 1.18), (8.5, 1.3))], lambda u, v: cell('skin', tri(u * 3), v), mid)
    if H.L < 2:     # his collar, open in front
        B = np.linspace(8, 352, pick(15, 7)); g = lambda a: .5 * max(0, 1 - min(a, 360 - a) / 50); R = [[nk(a, r, y - g(a) * k) for a in B] for y, r, k in ((9.28, 1.44, 1), (8.4, 1.6, .5))]; grid(R, lambda u, v: cell('red', tri(u * 3), v), mid)
        if H.L == 0: grid([[p * V(1.01, 1, 1.01) + V(0, .05, 0) for p in R[0]], [p * V(1.04, 1, 1.04) - V(0, .09, 0) for p in R[0]]], lambda u, v: cell('gold', tri(u * 5), v), mid)
    for s in (1, -1): ranger.leg(s, False); red_wizard.arm(s)


# ---------------------------------------------------------------- the coat, open in front, slit behind; the tunic below it
def coat():
    H.part('Coat'); mid = lambda m: V(0, m[1] + .3, 0); bind(rig.skirt); S = all_round(pick(14, 8, 5)); grid([[wide(a, y, -.18) for a in S] for y in (5.2, 3.6)], lambda u, v: cell('pants', tri(u * 4), .02 + .96 * v), mid)
    A = np.linspace(-30, 30, pick(5, 3, 2)); R = [[wide(a, y, .02 + o) for a in A] for y, o in ((5.14, 0), (3.66, .1))]; laid(R, None, mid, uv=lambda q: seen('tunic', q * V(.9, 1, 1)))
    if H.L == 0: grid([[r[0] for r in R] + R[1][1:] + [R[0][-1]], [p - V(0, 0, .2) for p in [r[0] for r in R] + R[1][1:] + [R[0][-1]]]], lambda u, v: cell('red', tri(u * 4), v), V(0, 4.6, 2), dark=.1)
    up = lambda y: (flat.FEET - y) / flat.DOT; edge = lambda v: 24 + 10 * v
    for s in (1, -1):
        def front(t, v): y = 5.14 + (up(np.interp(t, *HEMF)) - 5.14) * v; return wide(s * (edge(v) + (90 - edge(v)) * t), y, .08 + .12 * v)
        def back(t, v): y = 5.14 + (up(np.interp(t, *HEMB)) - 5.14) * v; return wide(s * (90 + 90 * min(t, 1) - (4 * v if t == .999 else 0)), y, .08 + .12 * v)
        fuv = lambda t, v: spot('coatF', (739 + 88 * v) * (1 - t) + (850 + 114 * v) * t, 1102 + (np.interp(t, *HEMF) - 3 - 1102) * v)
        def buv(t, v): x = (398 - 116 * v) * (1 - t) + 602 * t; return spot('coatB', 577 if t == .999 and v > .9 else x, 1107 + (np.interp(t, *HEMB) - 3 - 1107) * v)
        rows = pick((0, .4, .75, 1), (0, 1), (0, 1))
        for f, uv, T_ in ((front, fuv, pick((0, .25, .5, .75, 1), (0, .5, 1), (0, 1))), (back, buv, pick((0, .25, .5, .75, .999, 1), (0, .5, .999), (0, .999)))):
            P = [[f(t, v) for t in T_] for v in rows]; W = [[uv(t, v) for t in T_] for v in rows]; T, U = [], []
            for i in range(len(rows) - 1):
                for j in range(len(T_) - 1): q, w = [[Z[i][j], Z[i][j + 1], Z[i + 1][j + 1], Z[i + 1][j]] for Z in (P, W)]; T += [(q[0], q[1], q[2]), (q[0], q[2], q[3])]; U += [(w[0], w[1], w[2]), (w[0], w[2], w[3])]
            put(T, U, mid)
            if H.L == 2: continue
            I = [[p * V(.95, 1, .95) for p in r] for r in P]; grid(I, lambda u, v: cell('lining', tri(u * 2), v), lambda m: m * V(2, 1, 2), dark=.15)
            if H.L == 0: e, i = [([r[0] for r in Z[:-1]] if f is front else []) + Z[-1] for Z in (P, I)]; grid([e, i], lambda u, v: cell('gold', tri(u * 6), v), V(1.9 * s, 4, 0), dark=.1)


# ---------------------------------------------------------------- the short cape with its border and crystals, the hood laid back
ROWS = ((20, 1.5, 1.45, (9.0, 9.15, 9.3, 9.3, 9.25)), (14, 2.5, 2.1, (8.6, 8.85, 9.1, 9.0, 8.85)), (10, 3.6, 2.45, (7.95, 8.1, 8.6, 8.1, 7.9)), (12, 4.55, 2.68, (6.9, 7.0, 7.3, 6.95, 6.85)))
def mantle():
    pirate_2.mantle(ROWS=ROWS, lines=CAPE, torn=0)
    if H.L: return
    g, rx, rz, y = ROWS[3]
    for s in (1, -1):
        K = '.L' if s > 0 else '.R'; bind(lambda q: (lambda t: {'Chest': 1 - t, 'Shoulder' + K: .45 * t, 'Arm' + K: .55 * t})(rig.ramp(abs(q[0]), 1.5, 3.6)))
        for a in (22, 42, 66, 92, 118, 142, 164): p = el(s * a, rx + .03, rz + .03, float(np.interp(a, (0, 45, 90, 135, 180), y)) + .04, 2.0); leaf(p, V(0, -1, 0), p * V(1, 0, 1), .58, .11, 'drop', True, .05)
def hood(lines=(RIM, FOLD, RIMB, FOLDB), brooch=True):
    RIM, FOLD, RIMB, FOLDB = lines; H.part('Hood'); bind(rig.only('Chest')); mid = lambda m: V(m[0] * .75, m[1] - .5, m[2] * .75); I_ = lambda a, *v: float(np.interp(a, (14, 60, 90, 135, 180), v))
    def at(a, r):     # its edges meet below the brooch
        b = min(a, 360 - a); c = b - (0, 2, 7, 12.5)[r] * max(0, 60 - b) / 46; return el(c if a < 180 else -c, (1.75, 2.42, 2.85, 2.8)[r], (1.75, 2.35, 2.75, 2.85)[r] - (.05 if b < 60 else 0), (I_(b, 8.3, 9.2, 9.35, 9.05, 8.85), I_(b, 8.45, 9.35, 9.6, 9.4, 9.2), I_(b, 8.15, 8.8, 9.15, 8.7, 8.4), I_(b, 7.95, 8.4, 8.75, 7.95, 7.2))[r], 2.0)
    def uv(a, r):
        b = min(a, 360 - a); i = range(5); t = (0, .02, .5, .97)[r]; f = b <= 90; k = 4 * (90 - b) / 76 if f else 4 * (b - 90) / 90; (ax, ay), (bx, by) = (RIM, FOLD) if f else (RIMB, FOLDB); return ('hoodF' if f else 'hoodB'), float(np.interp(k, i, ax)) * (1 - t) + float(np.interp(k, i, bx)) * t, float(np.interp(k, i, ay)) * (1 - t) + float(np.interp(k, i, by)) * t
    T, U = [], []
    for lo, hi, n in ((14, 90, pick(5, 2, 1)), (90, 180, pick(5, 2, 1)), (180, 270, pick(5, 2, 1)), (270, 346, pick(5, 2, 1))):
        for a, b in zip(np.linspace(lo, hi, n + 1), np.linspace(lo, hi, n + 1)[1:]):
            R = pick((1, 2, 3), (1, 3), (1, 3))
            for r0, r1 in zip(R, R[1:]):
                name = 'hoodF' if lo < 90 or lo == 270 else 'hoodB'; c = ((a, r0), (b, r0), (b, r1), (a, r1)); q = [at(*k) for k in c]; w = [spot(name, *uv(min(k, 360 - k) + (.01 if name == 'hoodB' else -.01), r)[1:]) for k, r in c]; T += [(q[0], q[1], q[2]), (q[0], q[2], q[3])]; U += [(w[0], w[1], w[2]), (w[0], w[2], w[3])]
        if H.L < 2: L = np.linspace(lo, hi, n + 1); grid([[at(a, r) for a in L] for r in (0, 1)], lambda u, v: cell('black', tri(u * 2), v), lambda m: m * V(2.5, 1, 2.5) - V(0, 1, 0), dark=.15)
    put(T, U, mid)
    if H.L < 2 and brooch: cleric_3.star('brooch', (645, 822), (54, 62, 66, 62), 0, 2.9, 20); bind(rig.only('Chest'))


# ---------------------------------------------------------------- sash, chain of beads, strap, book
def over(x, y, s, off):
    """Where the strap runs: over the cape, then over the coat. s: 1 in front, -1 behind."""
    a, b = [float(np.interp(-y, (-8.9, -8.4, -7.95, -6.9), [r[k] for r in ROWS])) for k in (1, 2)]; m = b * math.sqrt(max(0, 1 - (x / a) ** 2)); lo, hi = 0.0, 89.0
    for _ in range(18): c = (lo + hi) / 2; lo, hi = (c, hi) if trunk(c, y)[0] < abs(x) else (lo, c)
    t = abs(trunk(lo if s > 0 else 180 - lo, y)[2]); k = min(max((y - 6.2) / .7, 0), 1); return V(x, y, s * (t + (max(m, t) - t) * k + off))
def belt():
    H.part('Belt')
    if H.L == 2: return
    bind(rig.torso); mid = lambda m: V(0, m[1], 0); A = np.linspace(-180, 180, pick(20, 8) + 1); grid([[wide(a, y, o) for a in A] for y, o in pick(((5.72, .06), (5.42, .15), (5.08, .12)), ((5.7, .1), (5.08, .12)))], lambda u, v: cell('sash', tri(u * 4), .03 + .94 * v), mid)
    L = lambda px, py: ((px - 645) / flat.DOT, (flat.FEET - py) / flat.DOT); G = lambda y: rig.torso(V(0, y, 0))
    for s, a, b in ((1, L(806, 778), L(452, 1122)), (-1, (1.3, 8.5), (-1.9, 5.25))):     # the strap, in front and behind
        d = V(b[0] - a[0], b[1] - a[1], 0); d /= np.linalg.norm(d); n = V(d[1], -d[0], 0) * (1 if s > 0 else 1); w = .25; T = np.linspace(0, 1, pick(10, 4)); pt = lambda t, k, o: over(a[0] + (b[0] - a[0]) * t + n[0] * k, a[1] + (b[1] - a[1]) * t + n[1] * k, s, o); grid([[pt(t, k, .1) for t in T] for k in (w, -w)], lambda u, v: cell('strap', tri(u * 3), .03 + .94 * v), lambda m: m - V(0, 0, 3 * s))
        if s > 0: C = np.linspace(.15, .5, pick(4, 2)); grid([[pt(t, k, .17) for t in C] for k in (.4, -.4)], lambda u, v: cell('clasp', .02 + .96 * u, .03 + .94 * v), lambda m: m - V(0, 0, 3))
    if H.L: return
    for P, drops in (((((555, 1078), (605, 1140), (645, 1170), (705, 1194), (760, 1190), (806, 1164), (866, 1112))), (2, 3, 4, 5)), (((560, 1078), (640, 1118), (718, 1138), (770, 1142), (868, 1124)), ())):
        Q = []
        for px, py in P: x, y = L(px, py); a = math.degrees(math.asin(min(max(x / 2.45, -1), 1))); Q.append(wide(a, y, .3))
        tube(Q, [.045] * len(Q), 3, 'gold', 1, False)
        for i in range(1, len(Q) - 1): q = Q[i]; o = q * V(1, 0, 1) / np.linalg.norm(q * V(1, 0, 1)); leaf(q + V(0, .11, 0) + o * .05, V(0, -1, 0), o, .22, .11, 'drop', False, .05)
        for i in drops: q = Q[i]; leaf(q, V(0, -1, 0), q * V(1, 0, 1), .62, .11, 'drop', False, .05)
def book():
    H.part('Book')
    if H.L == 2: return
    a = math.radians(-64); o = V(math.sin(a), 0, math.cos(a)); f = V(math.cos(a), 0, -math.sin(a)); u = V(0, 1, 0); t = math.radians(9); f, u = f * math.cos(t) - u * math.sin(t), u * math.cos(t) + f * math.sin(t); c = wide(-64, 4.45, .46); g = rig.skirt(c); bind(lambda _: g); k = lambda x, y, z: c + f * x * .62 + u * y * .8 + o * z * .33
    def face(q, name, flip=False): r = ((0, 0), (1, 0), (1, 1), (0, 1)); put([(q[0], q[1], q[2]), (q[0], q[2], q[3])], [[cell(name, *r[i]) for i in j] for j in ((0, 1, 2), (0, 2, 3))], c, False)
    face([k(-1, 1, 1), k(1, 1, 1), k(1, -1, 1), k(-1, -1, 1)], 'cover'); face([k(1, 1, 1), k(1, 1, -1), k(1, -1, -1), k(1, -1, 1)], 'pages'); face([k(-1, 1, -1), k(-1, 1, 1), k(-1, -1, 1), k(-1, -1, -1)], 'leather'); face([k(-1, 1, -1), k(1, 1, -1), k(1, 1, 1), k(-1, 1, 1)], 'leather'); face([k(-1, -1, 1), k(1, -1, 1), k(1, -1, -1), k(-1, -1, -1)], 'leather')
    if H.L == 0: leaf(k(0, -1, .3), V(0, -1, 0), o, .8, .2, 'gem', True, .07)


# ---------------------------------------------------------------- head: the shared face, his own crown
def flatten(p):     # above the face the signs are spread round the sides
    r = max(math.hypot(p[0], p[2] / .94), .01); return p[0] + .5 * rig.ramp(p[1], 11.4, 12.4) * (r * math.asin(min(1, abs(p[0]) / r)) / 1.571 * (1 if p[0] > 0 else -1) - p[0])
def head():
    H.part('Head'); bind(rig.only('Head')); n = pick(16, 8, 4)
    R = pick([(14.02, .03), (13.94, .8), (13.66, 1.42), (13.15, 1.88), (12.4, 2.14), (11.6, 2.17), (11.0, 2.1), (10.3, 2.06), (9.65, 1.86), (9.2, 1.42), (8.98, .85)], [(14.02, .03), (13.6, 1.5), (12.5, 2.14), (10.3, 2.1), (9.05, 1.2)], [(14.0, .03), (13.1, 1.9), (9.1, 1.7)]); rows = [H.ring((0, y, 0), r, r * .94, -180, 180, n, 2.35) for y, r in R]; T, U = [], []
    for A, B in zip(rows, rows[1:]):
        for j in range(n):
            q = [A[j], A[j + 1], B[j + 1], B[j]]; f = abs(-180 + 360 * (j + .5) / n) < 90; w = [cell('headF' if f else 'headB', .5 + (1 if f else -1) * flatten(p) / 4.7, (14.4 - p[1] - .3 * rig.ramp(p[1], 11.6, 14.0)) / 5.5) for p in q]; T += [(q[0], q[1], q[2]), (q[0], q[2], q[3])]; U += [(w[0], w[1], w[2]), (w[0], w[2], w[3])]
    put(T, U, lambda m: V(0, min(max(m[1], 10.2), 12.3), 0)); H.fan(rows[-1][:-1], 'skin', V(0, 12, 0), .2)
    if H.L < 2: paladin.ears()


if __name__ == '__main__':
    if len(sys.argv) > 1: painted(sys.argv[1])
    H.OUT = OUT; H.save(flat.build((body, coat, mantle, hood, belt, book, head)))
