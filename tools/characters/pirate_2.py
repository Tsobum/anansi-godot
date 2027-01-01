# The male pirate: open linen shirt with rolled sleeves, strap across the chest, two belts and a pouch, leather gauntlets, wide boots, brown hooded cloak with a torn hem, short brown hair, on the skeleton of rig.py. Parts: Body, Mantle, Hood, Cape, Belt, Head, Hair; levels near, raid, far. His sheathed sword is a piece of its own: hip_sword in headgear.py.
#   python3 tools/characters/pirate_2.py PICTURE     PICTURE: front and back drawn on template/hero_template.png; writes assets/characters/pirate_2.png and pirate_2.glb
#   python3 tools/characters/pirate_2.py             only the model
# The picture from behind leaves the cloak out; here it is whole and wide, as in the picture from the front.
import os, sys, math
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rig, paint, flat, plate_hero as H, paladin, forest_ranger as ranger, forest_ranger_3, assassin_2, fighter_2, archer
from rig import V
from plate_hero import put, grid, bind, pick, cell, tube
from flat import seen, laid, el, tri, all_round
OUT = os.path.dirname(os.path.abspath(__file__)) + '/../../assets/characters/pirate_2'
FLAT = {'torsoF': ('f', (400, 725, 890, 1130), (340, 281)), 'hairF': ('f', (335, 170, 955, 735), (320, 291)), 'hairB': ('b', (293, 170, 913, 735), (320, 291)), 'mantle': ('f', (225, 740, 500, 910), (210, 130)), 'hoodB': ('b', (345, 680, 861, 900), (300, 128))}
CUT = {
    'sleeve': ('f', ((262, 880), (400, 868), (388, 950), (270, 930)), (120, 84)), 'roll': ('f', ((222, 922), (375, 985), (352, 1022), (210, 975)), (120, 44)), 'glovecuff': ('f', ((196, 1046), (328, 1072), (288, 1134), (202, 1112)), (120, 64)), 'fold': ('f', ((402, 684), (556, 768), (545, 800), (372, 742)), (120, 52)),
    'boot': ('b', ((405, 1448), (520, 1448), (512, 1525), (412, 1525)), (100, 68)), 'heel': ('b', ((420, 1525), (512, 1525), (515, 1598), (415, 1598)), (80, 48)), 'bootcuff': ('b', ((384, 1390), (546, 1390), (548, 1432), (376, 1432)), (140, 44)), 'foot': ('f', ((430, 1510), (540, 1508), (548, 1586), (402, 1590)), (136, 72)), 'pants': ('f', ((460, 1235), (580, 1235), (560, 1345), (462, 1345)), (100, 92)),
    'strap': ('b', ((500, 1064), (685, 1068), (685, 1098), (500, 1094)), (150, 28)), 'buckle': ('f', ((598, 1050), (694, 1058), (694, 1122), (598, 1114)), (90, 60)), 'concho': ('f', ((694, 1112), (760, 1122), (756, 1186), (690, 1176)), (64, 60)), 'small': ('f', ((492, 1146), (546, 1134), (554, 1192), (500, 1208)), (52, 64)), 'ringed': ('f', ((748, 1186), (800, 1186), (800, 1260), (748, 1260)), (52, 74)), 'pouch': ('b', ((348, 1094), (436, 1098), (426, 1222), (328, 1218)), (88, 110)), 'shield': ('f', ((466, 782), (546, 782), (546, 852), (466, 852)), (80, 70)), 'star': ('f', ((752, 784), (794, 784), (794, 822), (752, 822)), (44, 40)),
}
MADE = {'face': (400, 347), 'linen': (64, 64), 'skin': (64, 48), 'steel': (32, 16), 'cape': (244, 314), 'lining': (96, 96), 'strands': (80, 100), 'leather': (64, 48)}
flat.setup(FLAT, CUT, MADE, {'torsoF': (V(0, 7, 0), V(.95, 1, 1)), 'hairF': (V(0, 11.8, 0), V(.92, .96, 1)), 'hairB': (V(0, 11.8, 0), V(.92, .96, 1)), 'hoodB': (V(0, 8.4, 0), V(.84, .97, 1))}, (), {'hair': 'strands', 'glove': 'leather', 'gold': 'steel'})

BACK = [(94, 11.2), (100, 11.15), (110, 11.05), (124, 10.85), (136, 10.15), (148, 9.7), (180, 9.45)]
ENDS = [(-a, y) for a, y in BACK[::-1]] + [(-80, 11.0), (-68, 10.4), (-62, 10.75), (-57, 11.4), (-53, 11.15), (-42, 11.75), (-32, 11.4), (-22, 11.85), (-10, 11.4), (4, 11.9), (16, 12.4), (40, 12.42), (45, 11.45), (50, 11.9), (57, 10.95), (62, 10.9), (68, 10.4), (80, 11.0)] + BACK
FACE = [(440, 660), (462, 640), (462, 600), (470, 540), (486, 525), (500, 505), (520, 488), (546, 502), (575, 472), (600, 480), (617, 500), (640, 470), (668, 445), (700, 400), (775, 396), (790, 440), (793, 494), (803, 462), (815, 520), (820, 555), (830, 600), (832, 645), (850, 660), (960, 660), (960, 800), (330, 800), (330, 660)]
NAPE = [(330, 540), (368, 545), (400, 600), (408, 630), (430, 650), (448, 672), (500, 688), (700, 688), (748, 672), (775, 648), (797, 628), (805, 590), (835, 545), (880, 540), (880, 800), (330, 800)]
TORSO = [(575, 750), (735, 750), (775, 792), (842, 850), (850, 900), (845, 980), (850, 1030), (846, 1048), (700, 1046), (640, 1056), (442, 1050), (438, 1030), (442, 970), (436, 900), (442, 850), (460, 790), (500, 775)]
SWORD = [(430, 1070), (474, 1002), (480, 958), (506, 950), (538, 968), (532, 1012), (504, 1072)]
MANTLE = [(388, 754), (440, 757), (470, 778), (456, 800), (460, 834), (440, 843), (380, 850), (300, 864), (240, 900), (236, 890), (264, 862), (273, 828), (303, 802), (332, 773)]
HOOD = [(452, 692), (420, 690), (402, 712), (375, 714), (358, 735), (400, 745), (445, 785), (490, 840), (545, 875), (603, 893), (660, 875), (716, 840), (762, 785), (806, 745), (848, 735), (832, 714), (805, 710), (790, 690), (755, 694), (700, 722), (603, 740), (506, 722)]
HX, HY, NX, NY = (252, 304, 360, 420, 456), (886, 858, 851, 845, 834), (386, 402, 420, 440, 458), (757, 756, 758, 764, 776)     # the hem of the cloak over his shoulder in the picture, from outside to the middle, and where it begins at the neck


def wool(rs, c, deep=.7):
    """The cloth of archer.py without its blue shade. deep: how dark its folds are."""
    l = archer.cloth(rs, c)[:, :, :2].sum(2) / (c[0] + c[1]); l = 1 + (l - l.mean()) * deep; return np.array(c) * l[:, :, None] + np.array((10, 2, -8)) * (l[:, :, None] - 1) * 2


def painted(path):
    from PIL import Image, ImageDraw, ImageFilter
    from thief import spread
    pic = flat.pictures(path); im = Image.fromarray; rs = np.random.RandomState(4); cut = flat.straight(pic, CUT); u8 = lambda q: im(np.clip(q, 0, 255).astype('uint8')); blur = lambda q, r: np.array(u8(q).filter(ImageFilter.GaussianBlur(r))).astype(float)
    def within(o, a): f = Image.new('L', (a.shape[1], a.shape[0])); ImageDraw.Draw(f).polygon(o, fill=255); return f
    def even(c, w, h, k): q = blur(rs.rand(h, w) * 255, 5); return u8(np.array(c) + (q - q.mean())[:, :, None] * k)
    for k, (p, b, wh) in FLAT.items():
        a = (pic[p][1] if k in ('hairF', 'hairB') else pic[p][0]).copy(); o = {'torsoF': TORSO, 'mantle': MANTLE, 'hoodB': HOOD}.get(k)
        if k in ('hairF', 'hairB'): f = im(255 - np.array(within(FACE if p == 'f' else NAPE, a))); f = blur(np.array(f.filter(ImageFilter.MinFilter(7))), 2)[b[1]:b[3], b[0]:b[2], None] / 255; h = forest_ranger_3.tresses(rs, b[2] - b[0], b[3] - b[1], tone=(132, 94, 66), line_=(84, 54, 38)); a[b[1]:b[3], b[0]:b[2]] = np.clip(a[b[1]:b[3], b[0]:b[2]] * f + h * (1 - f), 0, 255)
        if o:
            if k != 'torsoF': g = np.array(within(o, a)) < 128; n = blur(rs.rand(*g.shape) * 255, 6)[:, :, None] / 127 - 1; a[g] = np.clip(np.array((96, 80, 64)) * (1 + 1.2 * n), 0, 255).astype('uint8')[g]; cut[k] = im(a).crop(b).resize(wh, Image.LANCZOS); continue
            f = np.array(within(o, a)); f = f if k != 'torsoF' else np.where(np.maximum.reduce([np.array(within(q, a)) for q in (SWORD, [(464, 778), (540, 778), (552, 800), (548, 858), (464, 858)], [(744, 778), (800, 778), (800, 830), (744, 830)])]) > 128, 0, f).astype('uint8'); a = spread(a, im(f), b)
        cut[k] = im(a).crop(b).resize(wh, Image.LANCZOS)
    for k in ('sleeve', 'roll', 'glovecuff', 'boot', 'heel', 'bootcuff', 'foot', 'pouch'): c = np.array(cut[k]); f = np.array(im(np.where(c.min(2) > (205 if k not in ('sleeve', 'roll') else 244), 255, 0).astype('uint8')).filter(ImageFilter.MaxFilter(5))) > 128; c[f] = np.median(c[~f], 0); cut[k] = im(c)     # without the paper beside them
    cut['strands'] = u8(forest_ranger_3.tresses(rs, 240, 100, tone=(136, 96, 66), line_=(84, 54, 38))[:, 80:160])
    cut['cape'] = u8(wool(rs, (122, 102, 82))[8:322, 8:252]); cut['lining'] = u8(wool(rs, (84, 74, 76))[40:136, 20:116]); cut['linen'] = even((236, 226, 206), 64, 64, 1.1); cut['leather'] = even((136, 84, 56), 64, 48, 1.4)
    u = np.abs(np.linspace(-1, 1, 64))[None, :, None]; q = blur(rs.rand(48, 64) * 255, 5); cut['skin'] = u8(np.array([250, 220, 190]) * (1 - u ** 2) + np.array([226, 168, 134]) * u ** 2 + (q - q.mean())[:, :, None] * .5)
    v = np.linspace(-1, 1, 16)[:, None, None]; cut['steel'] = u8(np.array([212, 176, 104]) - np.array([74, 72, 56]) * np.abs(v + .1) + 16 * rs.rand(1, 4, 1).repeat(8, 1))
    cut['face'] = paint.face(*MADE['face'], rs, **{**paint.MAN, 'hair': (76, 50, 36), 'thick': .15}); flat.sheet(cut, OUT + '.png')


# ---------------------------------------------------------------- body: shirt, trousers, rolled sleeves, gauntlets
trunk, wide = ranger.trunk, assassin_2.wide
def arm(s):
    K = '.L' if s > 0 else '.R'; M = lambda x, y, z: V(x * s, y, z); sh, e, wr = rig.AT['Arm' + K], rig.AT['Fore' + K], rig.AT['Hand' + K]; ua = (e - sh) / np.linalg.norm(e - sh); fa = (wr - e) / np.linalg.norm(wr - e); n = pick(9, 5, 3); side = M(1, 0, 0); bind(rig.arm(K))
    if H.L == 2: tube([sh + M(-.5, -.2, 0), e, wr], [.75, .95, .7], 3, 'linen', 1, False); bind(rig.only('Hand' + K)); tube([wr, wr + fa * 1.6], [.85, .5], 3, 'leather', 1, False); return
    r = [(sh + M(-.6, -.1, 0), .74), (sh + ua * .6, .88), (e - ua * .35, 1.02)] if H.L == 0 else [(sh + M(-.5, -.1, 0), .74), (e - ua * .35, 1.0)]
    tube([p for p, _ in r], [q for _, q in r], n, 'sleeve', 1, False, 2); tube([e - ua * .5, e - ua * .2, e + fa * .25, e + fa * .3], [1.0, 1.14, 1.06, .7], n, 'roll', 1, False, 2) if H.L == 0 else tube([e - ua * .4, e + fa * .28], [1.1, 1.04], n, 'roll', 1, False, 2)
    tube([e + fa * .2, e + fa * 1.1], [.68, .66], n, 'skin', 1, False, 2)
    if H.L == 0: tube([e + fa * .9, e + fa * .82, e + fa * 1.5, wr + fa * .1], [.7, 1.0, .86, .68], n, 'glovecuff', 1, False, 2)
    else: tube([e + fa * .82, wr + fa * .1], [.98, .7], n, 'glovecuff', 1, False, 2)
    bind(rig.only('Hand' + K)); h = wr + fa * .62 + M(0, 0, .1)
    if H.L == 0: tube([wr - fa * .1, wr + fa * .15, h, h + fa * .42, h + fa * .75, h + fa * 1.05, h + fa * 1.2], [.62, .66, .78, .78, .68, .5, .16], 7, 'leather', .85, True, 1, 0, side); tube([h + M(-.18, .2, .4), h + fa * .3 + M(-.3, 0, .72), h + fa * .75 + M(-.38, 0, .68), h + fa * .95 + M(-.4, 0, .6)], [.24, .3, .26, .06], 5, 'leather', 1, True)
    else: tube([wr, h + fa * .45, h + fa * 1.15], [.62, .78, .4], 5, 'leather', .85, True, 1, 0, side)


def body():
    H.part('Body'); bind(rig.torso); mid = lambda m: V(0, m[1], 0); A = all_round(pick(16, 8, 4)); Y = pick((8.9, 8.2, 7.4, 6.5, 5.7, 4.95), (8.9, 7.6, 6.1, 4.95), (8.7, 4.95))
    for lo, hi in ((-90, 90), (90, 270)): U = np.linspace(lo, hi, len(A) // 2 + 1); laid([[trunk(a, y) for a in U] for y in Y], None, mid, uv=(lambda q: seen('torsoF', q)) if lo < 0 else lambda q: cell('linen', .5 + q[0] / 6, min(max((8.9 - q[1]) / 4, .02), .98)))
    N_ = all_round(pick(12, 6, 4)); nk = lambda a, r, y: el(a, r, r * .94, y); grid([[nk(a, r, y) for a in N_] for y, r in ((9.3, 1.2), (8.5, 1.3))], lambda u, v: cell('face', .04 + .04 * tri(u * 3), .55), mid)
    if H.L == 0:     # the open collar of his shirt
        B = np.linspace(26, 334, 11); k = lambda a: max(0, 1 - (min(a, 360 - a) - 26) / 50); R = [[nk(a, 1.55 + .2 * k(a), 9.2 - .25 * k(a)) for a in B], [nk(a, 1.62 + .25 * k(a), 8.3 - .1 * k(a)) for a in B]]; grid(R, lambda u, v: cell('linen', tri(u * 2), v), mid); grid([[p * V(.92, 1, .92) for p in r] for r in R], lambda u, v: cell('linen', tri(u * 2), v), lambda m: m * V(3, 1, 3), dark=.12)
    bind(rig.skirt); S = all_round(pick(14, 8, 5)); grid([[wide(a, y, -.1 - .12 * (5.2 - y)) for a in S] for y in pick((5.2, 4.3, 3.55), (5.2, 3.55), (5.2, 3.6))], lambda u, v: cell('pants', tri(u * 4), .02 + .96 * v), mid)
    for s in (1, -1): ranger.leg(s, False); arm(s)


# ---------------------------------------------------------------- the cloak: over the shoulders, hood, back
ROWS = ((33, 1.5, 1.45, (9.1, 9.15, 9.3, 9.3, 9.25)), (29, 2.5, 2.1, (8.75, 8.9, 9.1, 9.02, 8.9)), (28, 3.6, 2.45, (8.3, 8.45, 8.8, 8.45, 8.3)), (30, 4.8, 2.6, (7.9, 7.6, 7.15, 7.55, 7.9)))     # where it opens, how wide, how deep, its height at 0, 45, 90, 135 and 180 degrees
def mantle(sides=(1, -1), ROWS=ROWS, lines=(HX, HY, NX, NY), name='Mantle', torn=.06):
    HX, HY, NX, NY = lines; H.part(name); n = pick(9, 5, 3)
    for s in sides:
        K = '.L' if s > 0 else '.R'; bind(lambda q: (lambda t: {'Chest': 1 - t, 'Shoulder' + K: .45 * t, 'Arm' + K: .55 * t})(rig.ramp(abs(q[0]), 1.5, 3.6)))
        def at_(c, r): g, rx, rz, y = ROWS[r]; a = g + (180 - g) * c; return el(s * a, rx, rz, float(np.interp(a, (0, 45, 90, 135, 180), y)) + (torn * math.cos(c * 24) if H.L == 0 and r == 3 else 0), 2.0)
        def uv(c, r): g = ROWS[r][0]; a = g + (180 - g) * c; k = 4 * ((90 - a) / (90 - g) if a < 90 else (a - 90) / 90); t = (.02, .3, .64, .97)[r]; i = range(5); px, py = [float(np.interp(k, i, n_)) * (1 - t) + float(np.interp(k, i, h_)) * t for n_, h_ in ((NX, HX), (NY, HY))]; return seen('mantle', V((px - 645) / flat.DOT, (flat.FEET - py) / flat.DOT, 0))
        Q = pick((0, 1, 2, 3), (0, 2, 3), (1, 3)); P = [[at_(c, r) for c in np.linspace(0, 1, n + 1)] for r in Q]; W = [[uv(c, r) for c in np.linspace(0, 1, n + 1)] for r in Q]; T, S = [], []
        for A, B, C, D in zip(P, P[1:], W, W[1:]):
            for k in range(n): T += [(A[k], A[k + 1], B[k + 1]), (A[k], B[k + 1], B[k])]; S += [(C[k], C[k + 1], D[k + 1]), (C[k], D[k + 1], D[k])]
        put(T, S, lambda m: V(m[0] * .6, m[1] - 1, m[2] * .4))
        if H.L == 0: e = [r[0] for r in P] + P[-1][1:]; grid([e, [q * V(.9, 1, .9) + V(0, .12, 0) for q in e]], lambda u, v: cell('lining', tri(u * 3), v), V(2 * s, 12, 0), dark=.2)


def hood():
    H.part('Hood'); bind(rig.only('Chest')); mid = lambda m: V(m[0] * .75, m[1] - .5, m[2] * .75); I_ = lambda a, *v: float(np.interp(a, (24, 60, 90, 135, 180), v))
    def at(a, r): b = min(a, 360 - a); return el(a, (1.75, 2.45, 2.85, 2.75)[r], (1.75, 2.35, 2.75, 2.8)[r] - (.1 if b < 60 else 0), (I_(b, 8.55, 9.2, 9.35, 9.1, 8.95), I_(b, 8.72, 9.35, 9.6, 9.5, 9.4), I_(b, 8.35, 8.85, 9.15, 8.75, 8.45), I_(b, 8.05, 8.5, 8.85, 8.0, 7.3))[r], 2.0)
    for lo, hi, n in ((24, 90, pick(4, 2, 1)), (90, 270, pick(10, 4, 2)), (270, 336, pick(4, 2, 1))):
        U = np.linspace(lo, hi, n + 1); R = [[at(a, r) for a in U] for r in pick((1, 2, 3), (1, 3), (1, 3))]
        if lo == 90: laid(R, None, mid, uv=lambda q: seen('hoodB', q))
        else: grid(R, lambda u, v, lo=lo: cell('fold', u if lo > 180 else 1 - u, v), mid)
        if H.L < 2: grid([[at(a, r) for a in U] for r in (0, 1)], lambda u, v: cell('lining', tri(u * 2), v), lambda m: m * V(2.5, 1, 2.5) - V(0, 1, 0), dark=.25)


def low(u): return 1.5 - .45 * abs(u) ** 3
def cape(torn=(0, .5, .1, .62, .2, .05, .45, .0, .55, .3, .1, .6, 0, .35, .08, .5, .2, .55, 0)):
    """torn: how far each point of the hem is torn up, from his right to his left."""
    H.part('Cape'); hang = rig.cloth('ClothBack'); bind(lambda q: {'Chest': 1.0} if q[1] > 7.4 else rig.torso(q) if q[1] > 5.3 else hang(q)); U = np.linspace(-1, 1, pick(len(torn), 7, 4))
    X = lambda y: float(np.interp(y, (1.0, 5.2, 8.7), (4.05, 3.15, 2.3))); Z = lambda y: -float(np.interp(y, (1.0, 5.2, 7.0, 8.7), (3.5, 2.6, 2.3, 1.85))); P = lambda u, y: V(X(y) * u, y, Z(y) + .6 * u * u + (.16 * math.cos(u * 14) * (8.7 - y) / 7 if H.L == 0 else 0))
    h = [low(u) + (torn[i] if H.L == 0 else .2) for i, u in enumerate(U)]; Y = pick((8.7, 6.9, 5.2, 3.3, 0), (8.7, 5.2, 0), (8.7, 0)); R = [[P(u, y or h[i]) for i, u in enumerate(U)] for y in Y]; uv = lambda q: cell('cape', .5 - .49 * q[0] / X(q[1]), .01 + .98 * min((8.7 - q[1]) / 7.4, 1)); laid(R, None, lambda m: m + V(0, 0, 2), uv=uv)
    if H.L == 0: laid([[p + V(0, 0, .17) for p in r] for r in R], None, lambda m: m - V(0, 0, 2), uv=lambda q: cell('lining', .5 - .49 * q[0] / X(q[1]), .01 + .98 * min((8.7 - q[1]) / 7.8, 1)))
    elif H.L == 1: laid([[p + V(0, 0, .15) for p in r] for r in R], None, lambda m: m - V(0, 0, 2), uv=lambda q: cell('lining', .5 - .49 * q[0] / X(q[1]), .5))


# ---------------------------------------------------------------- belts, buckles, pouch, brooches
def tag(name, a, y, w, h, off, f=wide, turn=0.0):
    """A flat piece on a belt: at angle a and height y."""
    c = f(a, y, off); n = V(math.sin(math.radians(a)), 0, math.cos(math.radians(a))); x = V(n[2], 0, -n[0]); t = math.radians(turn); x, u = x * math.cos(t) + V(0, 1, 0) * math.sin(t), V(0, 1, 0) * math.cos(t) - x * math.sin(t); k = [c - x * w + u * h, c + x * w + u * h, c + x * w - u * h, c - x * w - u * h]
    put([(k[0], k[1], k[2]), (k[0], k[2], k[3])], [[cell(name, *q) for q in t_] for t_ in (((0, 0), (1, 0), (1, 1)), ((0, 0), (1, 1), (0, 1)))], c - n, False)


def belt():
    H.part('Belt')
    if H.L == 2: return
    bind(rig.torso); mid = lambda m: V(0, m[1], 0); A = np.linspace(-180, 180, pick(16, 8) + 1); tilt = lambda a: 4.84 - .36 * math.sin(math.radians(a)); skin = lambda u, v: cell('strap', tri(u * 4), .03 + .94 * v)
    for m, o, h in (((lambda a: 5.34), .1, .27), (tilt, .17, .23)):
        grid([[wide(a, m(a) + k * h, o) for a in A] for k in (1, -1)], skin, mid)
        if H.L == 0: grid([[wide(a, m(a) + h, o) for a in A], [wide(a, m(a) + h, -.05) for a in A]], lambda u, v: cell('strap', tri(u * 4), .05), V(0, 2, 0), dark=.1)
    bind(rig.skirt); ranger.pouch(wide(64, 4.5, .42), V(.98, 1.35, .68)); tag('buckle', 2, 5.32, .5, .33, .16)
    if H.L == 0:
        tag('concho', 26, tilt(26), .34, .33, .24, turn=-10); tag('ringed', 42, 3.95, .27, .42, .06); B = np.linspace(-84, -10, 6); g = lambda a: float(np.interp(a, (-84, -10), (3.95, 4.72))); grid([[wide(a, g(a) + k, .14) for a in B] for k in (.2, -.2)], lambda u, v: cell('strap', u, .03 + .94 * v), mid); tag('small', -40, g(-40), .3, .36, .2, turn=8)
    bind(rig.only('Chest')); f = lambda a, y, o: el(a, 2.45 + o, 2.35 + o, y, 2.0); tag('shield', -31, 8.1, .44, .4, .38, f)
    if H.L == 0: tag('star', 32, 8.2, .27, .24, .38, f)


# ---------------------------------------------------------------- head, hair
def head(): H.head(True)
def locks(L):
    """Locks that stand off, swept along the head: where each starts, its middle, its tip, how thick."""
    if H.L: return
    bind(rig.only('Head'))
    for q, m, t, w in L: z = lambda p, k: V(*p, k); tube([z(q, 0), z(m, 0), z(t, -.1)], [w, w * .62, .01], 5, 'strands', .6, False, 1, 0, V(0, 0, 1))


def hair():
    fighter_2.short(ENDS, [-180, -148, -124, -110, -94, -68, -57, -42, -32, -10, 16, 40, 45, 57, 68, 94, 110, 124, 148, 180], [-180, -136, -96, -68, -42, -10, 16, 40, 57, 68, 96, 136, 180], (.95, .93, .97))
    locks((((-.5, 13.9), (-.95, 14.3), (-1.3, 14.72), .4), ((1.05, 13.85), (1.15, 14.4), (.75, 14.8), .36), ((1.2, 13.85), (1.85, 14.06), (2.37, 13.78), .36), ((-1.75, 13.3), (-2.4, 13.4), (-2.85, 13.75), .42), ((-2.1, 12.7), (-2.75, 12.3), (-3.3, 12.25), .44), ((-2.2, 12.0), (-2.65, 11.5), (-3.1, 11.15), .42), ((2.0, 13.1), (2.65, 12.65), (3.2, 12.68), .44), ((2.2, 12.3), (2.7, 11.75), (3.15, 11.48), .42), ((2.25, 11.6), (2.55, 11.2), (2.85, 10.85), .36)))
    if H.L < 2: paladin.ears()


if __name__ == '__main__':
    if len(sys.argv) > 1: painted(sys.argv[1])
    H.OUT = OUT; H.save(flat.build((body, mantle, hood, cape, belt, head, hair)))
