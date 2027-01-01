# The body that humanoid raiders share and its add-on pieces, painted from the owner's pictures (front and back in one picture, always in the same pose). One sheet of paint per raider, as shared.py makes for the heroes.
# The skeleton has the same bones as that of the heroes (rig.py), set for a broader body, so that all movements fit.
#   python3 tools/characters/raider.py ogre BARE_PICTURE ARMOUR_PICTURE     python3 tools/characters/raider.py orc|hobgoblin|frost_giant|storm_giant PICTURE
# The first picture of the ogre also showed where loincloth and bracers are; that is kept in raider_masks.png for all others.
import sys, os, json
import numpy as np
from PIL import Image
from scipy.ndimage import binary_erosion, binary_opening, binary_closing, binary_dilation, label, distance_transform_edt, gaussian_filter, binary_fill_holes
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rig, shared as K
V = rig.V; OUT = os.path.dirname(os.path.abspath(__file__)) + '/../../assets/figures/raiders/'
PX, FRONT, BACK, FLOOR = 69.3, 517, 1482, 1280       # pixels to a unit, the middle of both figures and the floor in a picture 2000 wide
for k, v in {'Arm': (3.05, 8.9, 0), 'Fore': (4.0, 7.2, -.1), 'Hand': (4.75, 5.1, .1), 'Thigh': (1.75, 4.4, 0), 'Calf': (1.85, 2.45, 0), 'Foot': (1.85, .8, 0)}.items():
    for s, e in ((1, '.L'), (-1, '.R')): rig.AT[k + e] = V(v[0] * s, *v[1:])
SLOT = {'body': (0, 0, 640, 640), 'head': (640, 0, 384, 384), 'helmet': (640, 384, 384, 320), 'cloth': (0, 640, 352, 384), 'bracer': (352, 640, 288, 384), 'shoulder': (640, 704, 224, 192), 'feet': (864, 704, 160, 192), 'bracer2': (640, 896, 192, 128), 'collar': (832, 896, 192, 128)}; SLOT['cape'] = SLOT['bracer2']
OWN = {'helmet-storm': (640, 384, 384, 224), 'collar-beard': (640, 608, 208, 224), 'cape-mane': (848, 608, 176, 224), 'shoulder-pelt': (640, 832, 224, 192), 'feet-gilded': (864, 832, 160, 192)}       # the storm giant needs more room for beard and hair
BASE = ['body-humanoid', 'chest-humanoid', 'head-humanoid', 'cloth-humanoid', 'bracer-humanoid']
LOOKS = {'ogre': BASE + ['bracer2-heavy', 'shoulder-plate'], 'orc': BASE + ['helmet-spiked', 'shoulder-spiked', 'collar-studded', 'feet-boots'],
         'hobgoblin': BASE + ['helmet-visor', 'shoulder-layered', 'collar-studded', 'feet-greaves', 'bracer2-sword'],
         'frost_giant': BASE + ['helmet-horned', 'shoulder-guard', 'collar-fur', 'feet-shin', 'cape-torn'],
         'storm_giant': BASE[:4] + ['bracer-plain', 'helmet-storm', 'shoulder-pelt', 'collar-beard', 'feet-gilded', 'cape-mane']}       # a boss. his collar piece is hair; the sword takes the place of a second bracer on the sheet
# What can be swapped (game/wardrobe.gd): every piece with whose sheet paints it and which set it belongs to. A bare chest goes only with its own skin.
WARDROBE = {'skins': ['ogre', 'orc', 'hobgoblin'], 'pieces': {
    'chest': [['chest-humanoid', 'ogre', 'bone', 'ogre'], ['chest-humanoid', 'orc', 'leather'], ['chest-humanoid', 'hobgoblin', 'iron']],
    'cloth': [['cloth-humanoid', 'ogre', 'bone'], ['cloth-humanoid', 'orc', 'leather'], ['cloth-humanoid', 'hobgoblin', 'iron']],
    'bracer': [['bracer-humanoid', 'ogre', 'bone'], ['bracer-humanoid', 'orc', 'leather'], ['bracer-humanoid', 'hobgoblin', 'iron']],
    'heavy_bracer': [['bracer2-heavy', 'ogre', 'bone']],
    'helmet': [['helmet-spiked', 'orc', 'leather'], ['helmet-visor', 'hobgoblin', 'iron']],
    'shoulder': [['shoulder-plate', 'ogre', 'bone'], ['shoulder-spiked', 'orc', 'leather'], ['shoulder-layered', 'hobgoblin', 'iron']],
    'collar': [['collar-studded', 'orc', 'leather']], 'hair': [['collar-studded', 'hobgoblin', 'iron']],
    'feet': [['feet-boots', 'orc', 'leather'], ['feet-greaves', 'hobgoblin', 'iron']], 'hand': [['bracer2-sword', 'hobgoblin', 'iron']]}}
for who in ('frost_giant', 'storm_giant'):       # a boss keeps his gear to himself
    for w in ['chest-humanoid', 'cloth-humanoid'] + LOOKS[who][4:]: WARDROBE['pieces'].setdefault(w.split('-')[0], []).append([w, who, who.split('_')[0], who])
LV = 0; MASKS = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'raider_masks.png')
def pick(*a): return a[LV]


class Piece:
    def __init__(s, side=0, wide=1): s.side, s.wide = side, wide; s.p, s.b, s.px, s.t, s.k, s.big = [], [], [], [], [], 1      # big: how much room on the sheet
    def add(s, pts, tris, skin, px=None):
        o = len(s.p); s.p += [V(*q) for q in pts]; s.k += [s.big] * len(pts); s.b += [rig.four(skin(V(*q))) for q in pts]; s.px += px if px else [(s.side * np.sign(q[0]), s.wide, 0) for q in pts]; s.t += [[a + o for a in t] for t in tris]
    def loft(s, rings, n, skin, top=True, low=True, limb=False, peak=0):
        """rings: middle, across (vector), forward (vector), how far it reaches forward and back, from the top down."""
        P = []
        for c, x, z, f, b in rings:
            for j in range(n):
                a = 2 * np.pi * (j + .5) / n; co = np.cos(a); P.append(V(*c) + V(*x) * np.sin(a) + V(*z) * co * (f if co > 0 else b))
        m = len(rings); T = [t for i in range(m - 1) for j in range(n) for a, b, c, d in [(i * n + j, i * n + (j + 1) % n, (i + 1) * n + (j + 1) % n, (i + 1) * n + j)] for t in ((a, c, b), (a, d, c))]
        if top: P.append(sum(P[:n]) / n); T += [(len(P) - 1, j, (j + 1) % n) for j in range(n)]
        if low: P.append(sum(P[(m - 1) * n:m * n]) / n); T += [(len(P) - 1, (m - 1) * n + (j + 1) % n, (m - 1) * n + j) for j in range(n)]
        if top: P[m * n] = P[m * n] + V(0, peak, 0)
        C = [V(*rings[i][0]) for i in range(m) for _ in range(n)] + ([V(*rings[0][0])] if top else []) + ([V(*rings[-1][0])] if low else [])
        s.add(P, T, skin, [(c[0], 1, 0) for c in C] if limb else None)
    def spike(s, foot, tip, r, skin, px):
        """px: the drawn spike that lends its paint: tip and both corners of its foot."""
        foot, tip = V(*foot), V(*tip); d = tip - foot; d /= np.linalg.norm(d); u = np.cross(d, V(0, .3, 1)); u /= np.linalg.norm(u); w = np.cross(d, u); n = pick(5, 3, 3); P, T, X = [], [], []
        for j in range(n):
            a, b = [foot + r * (u * np.cos(q) + w * np.sin(q)) for q in (2 * np.pi * j / n, 2 * np.pi * (j + 1) / n)]; k = len(P); P += [a, b, tip]; T.append((k, k + 1, k + 2)); X += [(*px[1], 1), (*px[2], 1), (*px[0], 1)]
        s.add(P, T, lambda q: skin(foot), X)
    def done(s, smooth=True):
        p = np.array(s.p) * rig.SCALE; t = np.array(s.t); fn = np.cross(p[t[:, 1]] - p[t[:, 0]], p[t[:, 2]] - p[t[:, 0]]); key = np.unique(np.round(p, 4), axis=0, return_inverse=True)[1].ravel(); n = np.zeros((key.max() + 1, 3))
        for i in range(3): np.add.at(n, key[t[:, i]], fn)
        n = n[key]; n /= np.maximum(np.linalg.norm(n, axis=1), 1e-9)[:, None]; return {'p': p, 'n': n, 'way': n, 'shade': np.ones(len(p)), 'b': np.array(s.b, float), 'idx': t, 'px': np.array(s.px, float), 'k': np.array(s.k, float)}


def horn(o, s, H, z, f, n):
    """A bent horn: across, height and thickness, from the root to the tip; z: how far forward it is at the root and at the tip."""
    M = [V(x * s, y, z[0] + (z[1] - z[0]) * i / (len(H) - 1)) for i, (x, y, _) in enumerate(H)]; rings = []
    for i, (_, _, q) in enumerate(H): d = M[min(i + 1, len(M) - 1)] - M[max(i - 1, 0)]; d /= np.linalg.norm(d); u = np.cross(V(0, 0, 1), d); u /= np.linalg.norm(u); rings.append((M[i], u * q, V(0, 0, 1) * q, 1, 1))
    o.loft(rings, n, f, False, False, True)


def storm_helmet():
    """A dome with a crown of four prongs cut out of a sheet, and two horns on each side from one root."""
    o = Piece(1.35, .35); f = rig.only('Head'); R = [(15.85, .55), (15.45, 1.5), (14.7, 2.2), (13.7, 2.56), (12.7, 2.66), (11.6, 2.6), (10.7, 2.5)]; z = V(0, 0, 1)
    o.loft([((0, y, .05), V(r, 0, 0), z, r * .98, r * .97) for y, r in [R[i] for i in pick(range(7), (0, 1, 2, 4, 6), (1, 3, 6))]], pick(16, 10, 6), f, True, False, False, .12)
    o.big = .62
    for s in (1, -1):
        A = [(2.3, 14.0, .86), (3.1, 14.15, .84), (3.85, 14.6, .74), (4.05, 15.3, .6), (3.8, 15.95, .52), (3.55, 16.55, .4), (3.25, 17.2, .24), (3.15, 17.85, .03)]; B = [(3.3, 14.35, .5), (4.05, 14.85, .5), (4.55, 15.55, .32), (4.84, 16.65, .03)]
        horn(o, s, [A[i] for i in pick(range(8), (0, 2, 3, 5, 7), (0, 3, 7))], (0, -.35), f, pick(8, 5, 3)); horn(o, s, [B[i] for i in pick(range(4), (0, 1, 3), (0, 3))], (.35, .55), f, pick(7, 4, 3))
    o.big = .8
    if LV < 2:
        U = np.linspace(-1, 1, pick(13, 9, 0)); P, X = [], []
        for y in (16.5, 15.2, 14.0):
            for u in U: x = 2.42 * u; P.append((x, y, .1 + 2.62 * max(1 - (x / 2.95) ** 2, 0) ** .5 * (1 if y > 14.1 else .93))); X.append((FRONT + x * PX, FLOOR - y * PX, 1))
        n = len(U); o.add(P, [t for i in range(2) for j in range(n - 1) for a in [i * n + j] for t in ((a, a + n + 1, a + 1), (a, a + n, a + n + 1))], f, X)
    return o.done()


def pelt():
    """Fur over both shoulders with a torn edge, and bands of plate under it on his left arm."""
    o = Piece(3.3, .6)
    for s in (1, -1):
        f = rig.shoulder('.L' if s > 0 else '.R', .7); c = V(3.1 * s, 9.15, 0); ax = V(.42 * s, .9, 0); ax /= np.linalg.norm(ax); u = V(ax[1], -ax[0], 0); z = V(0, 0, 1)
        o.loft([(c + ax * 1.95 * np.cos(np.radians(g)), u * r, z * r, 1, 1) for g, r in [(g, 1.95 * np.sin(np.radians(min(g, 90))) + max(g - 90, 0) * .009) for g in (pick((18, 42, 66, 97), (28, 97), (35, 97)) if s > 0 else pick((18, 42, 66, 90, 118), (28, 70, 115), (35, 112)))]], pick(14, 9, 6), f, True, False)
    A, B = V(3.35, 9.2, 0), V(4.12, 7.55, 0); d = (B - A) / np.linalg.norm(B - A); x = V(-d[1], d[0], 0); f = rig.arm('.L')
    o.loft([(A + (B - A) * t, x * q, V(0, 0, 1) * q, 1, 1) for t, q in pick(((0, 1.34), (.44, 1.32), (.46, 1.2), (.72, 1.2), (.74, 1.08), (1, 1.1)), ((0, 1.34), (.5, 1.25), (1, 1.1)), ((0, 1.3), (1, 1.1)))], pick(12, 8, 5), f, False, False, True)
    return o.done()


def sheet(Y, wide, far, edge, pic, f, n, bend, front):
    """A curved sheet with a cut edge, taken straight from the picture: height, half its width, how far out in the middle and at the edges, (row, half width) in the picture."""
    o = Piece(); rows = [Y[i] for i in pick(range(len(Y)), range(0, len(Y), 2), (0, len(Y) // 2, len(Y) - 1))]; U = np.linspace(-1, 1, pick(*n)); q = lambda v, y: np.interp(-y, [-a for a in Y], v); P, X = [], []
    for y in rows:
        for u in U: z = q(far, y) - (q(far, y) - q(edge, y)) * abs(u) ** bend; P.append((q(wide, y) * u * front, y, z * front)); X.append(((FRONT if front > 0 else BACK) + q(pic[1], y) * u, q(pic[0], y), 1))
    m = len(U); o.add(P, [t for i in range(len(rows) - 1) for j in range(m - 1) for a in [i * m + j] for t in ((a, a + m + 1, a + 1), (a, a + m, a + m + 1))], f, X); return o.done()


def beard():
    Y = [11.25, 10.3, 9.2, 7.9, 6.3, 4.8, 3.3]; W = [2.3, 3.0, 3.2, 3.15, 2.75, 2.1, 1.1]
    return sheet(Y, W, [2.55, 2.5, 2.5, 2.6, 2.75, 2.85, 2.95], [1.1, 1.3, 1.75, 1.9, 1.95, 2.3, 2.7], ([FLOOR - y * PX for y in Y], [w * PX for w in W]), lambda q: rig.mix({'Head': 1.0}, rig.mix({'Chest': 1.0}, {'ClothFront': 1.0}, .75 * rig.ramp(6.6 - q[1], 0, 3)), rig.ramp(10.3 - q[1], 0, 1.6)), (11, 7, 5), 2.2, 1)


def mane():
    """The hair down his back. From the front it is seen down to his knees, so it hangs that low: the drawn hair is stretched to it."""
    Y = [12.0, 10.8, 9.6, 8.2, 6.4, 4.4, 2.0]
    return sheet(Y, [2.35, 2.95, 3.6, 4.0, 4.1, 3.9, 3.3], [2.45, 2.62, 2.6, 2.5, 2.65, 2.85, 3.1], [1.2, 1.9, 2.05, 1.95, 1.7, 1.6, 2.0], ([440, 492, 545, 612, 700, 800, 920], [150, 168, 218, 226, 210, 190, 150]), lambda q: rig.mix({'Head': 1.0}, rig.mix({'Chest': 1.0}, {'ClothBack': 1.0}, .8 * rig.ramp(7.6 - q[1], 0, 3.5)), rig.ramp(11.2 - q[1], 0, 2)), (11, 7, 5), 2.5, -1)


def body():
    o = Piece(1.9, .3); X, Z = V(1, 0, 0), V(0, 0, 1)
    R = [(9.95, 1.35, 1.0, 1.0), (9.45, 2.15, 1.2, 1.25), (8.75, 2.65, 1.55, 1.5), (7.7, 2.68, 1.8, 1.55), (6.8, 2.64, 2.0, 1.5), (5.9, 2.68, 2.1, 1.5), (4.9, 2.65, 1.9, 1.55), (4.0, 2.3, 1.5, 1.4)]
    o.loft([((0, y, 0), X * rx, Z, f, b) for y, rx, f, b in [R[i] for i in pick(range(8), (0, 2, 3, 5, 6, 7), (0, 2, 5, 7))]], pick(16, 10, 6), rig.torso, False)
    for s, k in ((1, '.L'), (-1, '.R')):
        fold = rig.arm(k); hand = lambda q, k=k, fold=fold: rig.mix(fold(q), {'Hand' + k: 1.0}, rig.ramp(5.5 - q[1], 0, .7)); A = [((1.9, 9.0), .8, .8), ((2.75, 9.05), 1.0, 1.05), ((3.35, 8.45), 1.02, 1.05), ((3.68, 7.85), .9, .98), ((4.05, 7.15), .82, .86), ((4.5, 6.2), .8, .82), ((4.72, 5.35), .66, .62), ((4.76, 4.9), .76, .6), ((4.74, 4.3), .82, .62), ((4.68, 3.75), .55, .42)]
        C = [A[i] for i in pick(range(10), (0, 1, 2, 4, 6, 8, 9), (1, 4, 6, 9))]; M = [V(c[0] * s, c[1], .05) for c, _, _ in C]; rings = []
        for i, (c, r, z) in enumerate(C):
            d = M[min(i + 1, len(M) - 1)] - M[max(i - 1, 0)]; d /= np.linalg.norm(d); rings.append((M[i], V(-d[1], d[0], 0) * r, Z * z, 1, 1))
        o.loft(rings, pick(10, 7, 4), hand, True, True, True)
        R = [(4.6, 1.5, 1.2, 1.3, 1.3), (3.3, 1.85, .98, 1.05, 1.0), (2.5, 1.84, .92, 1.02, .85), (1.7, 1.83, .95, .9, 1.0), (1.05, 1.86, .84, .85, .85), (.62, 1.95, .98, 1.35, .95), (.3, 2.03, 1.1, 1.95, 1.0), (.02, 2.05, 1.12, 2.0, 1.0)]
        o.loft([((cx * s, y, 0), X * r, Z, f, b) for y, cx, r, f, b in [R[i] for i in pick(range(8), (0, 1, 2, 3, 4, 6, 7), (0, 3, 5, 7))]], pick(10, 7, 4), rig.leg(k), False, True, True)
    return o.done()


def head():
    o = Piece(0, .8); R = [(15.72, .75), (15.25, 1.55), (14.5, 2.1), (13.5, 2.4), (12.4, 2.42), (11.4, 2.32), (10.7, 2.1), (10.2, 1.7), (9.85, 1.05)]; f = rig.only('Head')
    o.loft([((0, y, .05), V(r, 0, 0), V(0, 0, 1), r * .97, r * .95) for y, r in [R[i] for i in pick(range(9), (0, 2, 4, 5, 7, 8), (1, 3, 6, 8))]], pick(16, 10, 6), f, True, True, False, pick(.12, .12, .15))
    for s in (1, -1):       # ears
        P = [(2.25 * s, 12.75, .15), (3.22 * s, 13.1, -.35), (2.95 * s, 12.1, -.2), (2.2 * s, 11.35, .1)]; Q = [(x, y, z - (.28 if i in (0, 3) else .1)) for i, (x, y, z) in enumerate(P)]; T = [(0, 3, 2), (0, 2, 1)]; T = T if s > 0 else [t[::-1] for t in T]
        o.add(P, T, f); o.add(Q, [t[::-1] for t in T], f)
        if LV == 0: o.add([P[0], P[1], Q[0], Q[1], P[2], Q[2], P[3], Q[3]], [t if s > 0 else t[::-1] for t in ((0, 1, 3), (0, 3, 2), (1, 4, 5), (1, 5, 3), (4, 6, 7), (4, 7, 5))], f)
    return o.done()


def cloth():
    o = Piece(2.1, .4); R = [(6.15, 2.98, 2.3, 1.8), (5.5, 2.92, 2.3, 1.78), (4.6, 2.96, 2.25, 1.85), (3.6, 3.12, 2.35, 2.05), (2.5, 3.1, 2.3, 2.1), (1.35, 3.0, 2.2, 2.1)]
    o.loft([((0, y, 0), V(rx, 0, 0), V(0, 0, 1), f, b) for y, rx, f, b in [R[i] for i in pick(range(6), (0, 2, 3, 5), (0, 3, 5))]], pick(16, 12, 6), lambda q: rig.skirt(q) if abs(q[0]) > .9 or q[1] > 4.4 else rig.mix(rig.skirt(q), {'ClothFront' if q[2] > 0 else 'ClothBack': 1.0}, .6), False, False); return o.done()


def bracer(s, heavy=False, plain=False):
    o = Piece(); k = '.L' if s > 0 else '.R'; f = rig.only('Fore' + k); a, b = V(4.0 * s, 7.45, .0), V(4.82 * s, 4.75, .05); d = (b - a) / np.linalg.norm(b - a); x = V(-d[1], d[0], 0)
    o.loft([(a + (b - a) * t, x * r, V(0, 0, 1) * r, 1, 1) for t, r in pick(((0, 1.16), (.2, 1.0), (.75, .9), (1, 1.05)), ((0, 1.14), (.5, .93), (1, 1.03)), ((0, 1.1), (1, 1.0)))], pick(12, 8, 5), f, False, False, True)
    if LV < 2 and not plain:
        L = [((.33, 1), .55), ((.6, 1), .55)] + ([((.18, .45), .6), ((.45, .1), .5)] if heavy else [])
        for (t, side), h in L: c = a + (b - a) * t; w = x * np.sign(x[0]) * s * side + V(0, 0, 1) * (1 - side * side) ** .5; w = w / np.linalg.norm(w); o.spike(c + w * .8, c + w * (1.0 + h) + V(0, .05, 0), .26, f, ((165, 795), (152, 835), (180, 838)))
    return o.done()


def plate():
    """The shoulder plate on his right: a dome that leans outward, with fur round its edge."""
    o = Piece(3.3, .8); f = rig.shoulder('.R', .75); c = V(-3.1, 8.95, 0); ax = V(-.66, .75, 0); u = V(ax[1], -ax[0], 0); z = V(0, 0, 1)
    o.loft([(c + ax * 1.62 * np.cos(np.radians(g)), u * r, z * r, 1, 1) for g, r in [(g, (1.62 + (.22 if g > 92 else 0)) * np.sin(np.radians(g))) for g in pick((20, 45, 70, 92, 112), (30, 70, 110), (35, 108))]], pick(14, 9, 6), f, True, False)
    if LV < 2:
        D = [(-.25, .93, .25, 1.0), (-.93, .36, .1, .75), (-.72, .68, -.35, .75), (.02, .6, .8, .85), (-.6, .15, .78, .7), (-.1, .6, -.8, .85), (-.65, .15, -.75, .7)]
        for x, y, w, h in D[:pick(7, 5, 0)]: d = V(x, y, w) / np.linalg.norm((x, y, w)); o.spike(c + d * 1.5, c + d * (1.62 + h), .33, f, ((247, 510), (243, 560), (278, 562)))
    return o.done()


def helmet(visor=False, horns=False):
    o = Piece(1.35, .35); f = rig.only('Head'); R = [(15.82, .55), (15.4, 1.5), (14.6, 2.2), (13.6, 2.53), (12.6, 2.62), (11.4, 2.55), (10.6, 2.45), (9.9, 2.3)]; z = V(0, 0, 1)
    o.loft([((0, y, .05), V(r, 0, 0), z, r * .98, r * .97) for y, r in [R[i] for i in pick(range(8), (0, 1, 2, 4, 7), (1, 3, 7))]], pick(16, 10, 6), f, True, False, False, .15)
    L = [(0, pick(15.9, 15.9, 15.55), 0, .85)] + [(s * 1.75, 15.05, 0, .75) for s in (1, -1)] + [(s * 2.5, 14.0, 0, .6) for s in (1, -1)] + [(x, y, q, h) for q in (1, -1) for x, y, h in ((0, 15.0, .6), (-1.5, 14.2, .55), (1.5, 14.2, .55), (0, 13.75, .5))]
    if visor: L = [(0, pick(15.9, 15.9, 15.55), 0, .95)] + [(s * 2.42, 13.4, 0, .65) for s in (1, -1)] + [(s * 1.8, 14.95, 0, .85) for s in (1, -1)] + [(0, 15.05, q, .6) for q in (1, -1)] + [(s * 1.05, 15.45, -1, .45) for s in (1, -1)]
    if horns:
        L = []
        if LV < 2: o.spike((0, 15.75, .05), (0, 16.4, .15), .45, f, ((517, 155), (498, 196), (536, 196)))
        W = V(0, 0, 1)
        for s in (1, -1):
            H = [(2.05, 14.5, .74), (2.9, 14.72, .66), (3.5, 15.15, .6), (3.38, 15.75, .48), (2.85, 16.3, .36), (2.45, 16.8, .22), (2.66, 17.38, .03)]; H = [H[i] for i in pick(range(7), (0, 2, 3, 5, 6), (0, 2, 6))]; M = [V(x * s, y, .05) for x, y, _ in H]; rings = []
            for i, (_, _, q) in enumerate(H): d = M[min(i + 1, len(M) - 1)] - M[max(i - 1, 0)]; d /= np.linalg.norm(d); rings.append((M[i], V(-d[1], d[0], 0) * q, W * q, 1, 1))
            o.loft(rings, pick(8, 5, 3), f, False, False, True)
    for x, y, q, h in L[:pick(13, 12 if not visor else 7, 3)]:
        rad = np.interp(y, [a for a, _ in R[::-1]], [b for _, b in R[::-1]]); foot = V(x, y, .05 + q * max(rad * rad - x * x, 0) ** .5); d = foot - V(0, 12.9, .05); d /= np.linalg.norm(d); o.spike(foot - d * .12, foot + d * h, .26, f, ((517, 130), (503, 180), (531, 180)))
    return o.done()


def spiked(s, layered=False, plain=False):
    """A shoulder guard of leather: a dome that leans outward, three spikes along its ridge, a disc with a spike in front (only on his left) and behind."""
    o = Piece(3.3, .6); f = rig.shoulder('.L' if s > 0 else '.R', .75); c = V(3.05 * s, 8.75, 0); ax = V(.5 * s, .866, 0); z = V(0, 0, 1); u = V(ax[1], -ax[0], 0)
    o.loft([(c + ax * 1.66 * np.cos(np.radians(g)), u * r, z * r, 1, 1) for g, r in [(g, (1.66 + (.2 if g > 92 else 0)) * np.sin(np.radians(g))) for g in pick((20, 45, 70, 92, 112), (30, 70, 110), (35, 108))]], pick(14, 9, 6), f, True, False)
    D = [(.08, 1, 0, 1.0, .27), (.72, .8, 0, .9, .27), (1, .28, 0, .75, .25), (-.28, .3, -.9, .55, .28), (-.28, .3, .9, .55, .28)][:pick(5 if s > 0 else 4, 4, 1)]
    if layered: D = [(.08, 1, 0, .95, .3), (.72, .8, 0, .7, .24)][:pick(2, 2, 1)]
    for x, y, w, h, r in [] if plain else D: d = V(x * s, y, w) / np.linalg.norm((x, y, w)); o.spike(c + d * 1.55, c + d * (1.66 + h), r, f, ((280, 493), (280, 566), (312, 566)))
    return o.done()


def collar(fur=False):
    o = Piece(1.5, .3); R = [(11.65, 3.9, 1.6, 1.5), (10.5, 3.85, 1.9, 1.8), (9.4, 3.1, 2.1, 2.0), (8.15, 2.4, 2.12, 2.0)] if fur else [(10.35, 1.75, 1.35, 1.75), (9.6, 2.1, 1.62, 1.8), (8.9, 2.3, 1.8, 1.8), (8.2, 2.3, 1.98, 1.82)]
    o.loft([((0, y, 0), V(rx, 0, 0), V(0, 0, 1), f, b) for y, rx, f, b in [R[i] for i in pick(range(4), (0, 1, 3), (0, 3))]], pick(14, 10, 6), rig.only('Chest'), False, False); return o.done()


def boots(s, greaves=False, shin=False):
    o = Piece(); f = rig.leg('.L' if s > 0 else '.R'); R = [(3.15 if shin else 2.9, 1.9, 1.1, 1.25, 1.08), (2.2, 1.9, 1.12, 1.28, 1.1), (1.55, 1.9, 1.05, 1.12, 1.1), (1.05, 1.95, 1.1, 1.3, 1.08), (.7, 2.0, 1.22, 1.8, 1.18), (.35, 2.06, 1.28, 2.15, 1.22), (0, 2.07, 1.3, 2.2, 1.22)]
    o.loft([((cx * s, y, 0), V(r, 0, 0), V(0, 0, 1), fr, b) for y, cx, r, fr, b in [R[i] for i in pick(range(7), (0, 2, 4, 6), (0, 4, 6))]], pick(12, 8, 5), f, False, False, True)
    if shin: return o.done()
    if greaves and LV == 0: o.spike((2.85 * s, 2.45, 0), (3.3 * s, 2.95, 0), .2, f, ((517, 130), (503, 180), (531, 180)))
    if LV == 0 and not greaves:
        for x in (-.45, .45): o.spike((2.05 * s + x, .7, 1.5), (2.05 * s + x * 1.2, 1.25, 1.75), .15, f, ((517, 130), (503, 180), (531, 180)))
    return o.done()


def cape():
    """One half of a wide, torn cloak (the other half is its mirror): down the sheet from the middle to the edge, along it from the neck to the hem. The picture shows only a strip of it, which is spread over the whole half."""
    o = Piece(); Y = [9.75, 8.2, 6.4, 4.6, 2.8, .75]; rows = [Y[i] for i in pick(range(6), (0, 1, 3, 5), (0, 2, 5))]; U = np.linspace(0, 1, pick(6, 4, 3)); f = lambda q: rig.mix({'Chest': 1.0}, {'ClothBack': 1.0}, .8 * rig.ramp(7.6 - q[1], 0, 3.5)); P, X = [], []
    for y in rows:
        w, d = np.interp(y, [.75, 4.6, 9.75], [4.5, 3.95, 2.6]), np.interp(y, [.75, 4.6, 9.75], [3.35, 2.75, 1.95]); v = (9.75 - y) / 9
        for i, u in enumerate(U):
            z = d - (d - .7) * u ** 2.3 + (.16 * np.cos(u * 11) * v if LV < 2 else 0); py = 700 + v * (378 + 105 * u ** .7); edge = np.interp(py, [700, 800, 880, 1000, 1090, 1170], [1292, 1274, 1268, 1258, 1220, 1198]); P.append((w * np.sin(u * 1.35) / np.sin(1.35), y, -z)); X.append((1374 + (edge - 1374) * u, py, 1))
    n = len(U); o.add(P, [t for i in range(len(rows) - 1) for j in range(n - 1) for a in [i * n + j] for t in ((a, a + 1, a + n + 1), (a, a + n + 1, a + n))], f, X); m = o.done(); x, y, w, h = SLOT['cape']
    return {**m, 'uv': np.array([(x + 3 + (9.75 - yy) / 9 * (w - 6), y + 3 + u * (h - 6)) for yy in rows for u in U]) / 1024}


def sword():
    """In his right hand, held as the heroes hold theirs. Every corner takes its paint from its own place in the picture."""
    from scipy.spatial import ConvexHull
    o = Piece(); f = rig.only('Hand.R'); d = V(0, 0, 1); fa = rig.AT['Hand.R'] - rig.AT['Fore.R']; x = fa - d * (fa @ d); x /= np.linalg.norm(x); z = np.cross(x, d); c = V(-4.74, 4.35, .1); foot = np.array([62., 932]); al = np.array([673., 278]) / 728; ac = np.array([-al[1], al[0]])
    def part(P):       # along the sword, across it, its thickness; where in the picture (None: the same place)
        p = np.array([c + d * (t - 125) / PX + x * w / PX + z * h for t, w, h, _ in P]); hull = ConvexHull(p); T = [list(t) if np.cross(p[t[1]] - p[t[0]], p[t[2]] - p[t[0]]) @ e[:3] > 0 else [t[0], t[2], t[1]] for t, e in zip(hull.simplices, hull.equations)]
        o.add(p, T, f, [(*(foot + al * t + ac * w * .85 if q is None else q), 1) for t, w, _, q in P])
    edge = pick(((208, 21, .12), (450, 27, .11), (620, 20, .09)), ((208, 21, .12), (600, 23, .1)), ((208, 24, .12),))
    part([(t, w * k, 0, None) for t, w, _ in edge for k in (1, -1)] + [(t, 0, h * k, None) for t, _, h in edge for k in (1, -1)] + [(728, 0, 0, None)])
    if LV < 2:
        part([(t, w, h, (246 + al[0] * (t - 197) * .6 + ac[0] * w * .85, 996 + al[1] * (t - 197) * .6 + ac[1] * w * .85)) for t in (184, 210) for w in (-88, 88) for h in (-.2, .2)])
        part([(t, w, h, (1365 - 52 * t / 190 + w * .6, 800 + 95 * t / 190)) for t in (22, 186) for w in (-11, 11) for h in (-.16, .16)])
        part([(t, w, h, (1366 + w * .5, 785 + (t - 14) * .4)) for t, w, h in ((-4, 0, 0), (14, 19, 0), (14, -19, 0), (14, 0, .27), (14, 0, -.27), (32, 0, 0))])
    return o.done()


def skin_of(a, where):
    """The colour of his skin, from the places given."""
    return np.median(a[where], axis=0)


def area(shape, *polygons):
    from PIL import ImageDraw
    im = Image.new('L', shape[::-1]); d = ImageDraw.Draw(im)
    for q in polygons: d.polygon(q, fill=1)
    return np.asarray(im) > 0


def both(q, middle): return q, [(2 * middle - x, y) for x, y in q]


def orc(path):
    """What belongs to which piece in the picture of the orc (corners read from the picture); loincloth and bracers are where the ogre has them."""
    a, none, _ = pictures(path); k = a.shape[:2]; m = np.asarray(Image.open(MASKS).convert('RGB').resize(k[::-1])) > 127; skirt, cuff = m[..., 0], m[..., 1]; y, x = np.mgrid[:k[0], :k[1]]; off = abs(x - np.where(x < 1000, FRONT, BACK))
    face = area(k, [(381, 404), (440, 420), (517, 444), (592, 420), (652, 404), (652, 462), (624, 497), (624, 625), (406, 625), (406, 497), (381, 462)], [(1340, 620), (1352, 545), (1380, 516), (1482, 497), (1584, 516), (1612, 545), (1624, 620)]); ear = (y > 365) & (y < 500) & (off > 176) & (off < 230)
    guard = area(k, *both([(165, 722), (185, 640), (235, 585), (300, 553), (362, 548), (396, 590), (396, 680), (345, 714), (290, 702), (235, 716)], FRONT), *both([(1135, 714), (1160, 620), (1250, 562), (1330, 545), (1372, 580), (1388, 650), (1325, 714)], BACK))
    gorget = area(k, [(366, 560), (668, 560), (642, 640), (517, 703), (392, 640)], [(1352, 540), (1365, 505), (1600, 505), (1612, 540), (1592, 628), (1482, 688), (1372, 628)]); boot = area(k, *both([(308, 1128), (330, 1097), (366, 1082), (410, 1097), (418, 1128), (478, 1142), (478, 1300), (265, 1300), (308, 1170)], FRONT), *both([(1245, 1300), (1245, 1132), (1425, 1132), (1425, 1300)], BACK))
    ok = lambda g, n=5: binary_erosion(g & ~none, iterations=n); soft = lambda g: gaussian_filter(g.astype(float), 1.5); steel = (y < 600) & ~face & ~ear & ~guard & ~gorget
    flesh = a[..., 0] - a[..., 2] > 45; flat = {'body': (fill(a, ok(((y > 612) | ((x > 1000) & (y > 560))) & ~binary_dilation(skirt | cuff, iterations=8) & ~guard & ~boot, 6)), None, 1 - gaussian_filter((guard | gorget | boot | skirt | cuff | (y < 610)).astype(float), 3)), 'head': (fill(a, ok((face & ~((x > 1000) & (y > 535)) & ~((x < 1000) & (y > 585))) | (ear & binary_opening(flesh, iterations=3)), 4)), None, gaussian_filter((binary_erosion(face & (x < 1000), iterations=9) | ear).astype(float), 3)), 'skin': skin_of(a, flesh & ~none & (off > 205) & (y > 725) & (y < 1030) & ~cuff)}
    for n, g in (('cloth', skirt), ('bracer', cuff), ('shoulder', guard), ('collar', gorget), ('feet', boot)): flat[n] = fill(a, ok(g)), soft(g)
    flat['helmet'] = fill(a, ok(steel & (off < 178))), soft(~face); flat['spike'] = flat['spike2'] = fill(a, ok(y > 0, 3)), None; return flat


def hobgoblin(path):
    """As orc. His sword hides parts of him in both views: those come from his other side. The mark on his chest is painted over with plain steel."""
    im = Image.open(path).convert('RGB'); im = im.resize((2000, round(im.height * 2000 / im.width)), 3); own = np.asarray(im).astype(float); k = own.shape[:2]; y, x = np.mgrid[:k[0], :k[1]]; mid = np.where(x < 1000, FRONT, BACK)
    blade = binary_dilation(area(k, [(50, 895), (150, 930), (165, 945), (150, 975), (55, 972)], [(268, 905), (302, 925), (225, 1088), (190, 1072)], [(235, 965), (330, 1000), (420, 1045), (590, 1110), (740, 1208), (735, 1216), (560, 1180), (400, 1112), (225, 1045)], [(1340, 765), (1395, 768), (1400, 800), (1345, 900), (1405, 870), (1408, 890), (1330, 950), (1310, 995), (1228, 1135), (1163, 1204), (1165, 1140), (1262, 935), (1258, 872), (1300, 890)]), iterations=6)
    a = own.copy(); m = np.clip(2 * mid - x, 0, 1999); free = blade & ~blade[y, m]; a[free] = own[y, m][free]; a = np.where((blade & ~free)[..., None], fill(a, ~blade | free), a)
    hand = binary_dilation((own.min(2) > 165) & (x > 462) & (x < 562) & (y > 668) & (y < 772), iterations=6); w = gaussian_filter(hand.astype(float), 2)[..., None]; a = a * (1 - w) + np.roll(a, -92, 1) * w
    a, none, _ = pictures(Image.fromarray(np.uint8(a.clip(0, 255)))); m = np.asarray(Image.open(MASKS).convert('RGB').resize(k[::-1])) > 127; cuff = m[..., 1]; off = abs(x - mid)
    face = area(k, [(424, 628), (422, 505), (432, 482), (470, 469), (500, 453), (534, 453), (566, 469), (602, 482), (612, 505), (610, 628)], [(1310, 640), (1316, 526), (1400, 504), (1482, 498), (1564, 504), (1650, 526), (1654, 640)]); ear = (y > 365) & (y < 500) & (off > 176) & (off < 230)
    guard = area(k, *both([(166, 736), (176, 690), (188, 622), (228, 572), (290, 545), (340, 530), (372, 590), (400, 656), (345, 670), (325, 702), (255, 726), (225, 738)], FRONT), *both([(1126, 736), (1138, 690), (1156, 620), (1195, 572), (1255, 545), (1310, 530), (1345, 600), (1352, 664), (1290, 704), (1190, 736)], BACK))
    hair = area(k, *both([(345, 540), (402, 540), (415, 590), (408, 640), (396, 688), (384, 640), (362, 600)], FRONT), [(1340, 500), (1365, 588), (1385, 572), (1397, 618), (1415, 588), (1435, 642), (1450, 602), (1475, 648), (1490, 602), (1510, 638), (1530, 592), (1550, 622), (1570, 578), (1600, 592), (1626, 500)])
    boot = area(k, *both([(300, 1092), (330, 1100), (362, 1070), (400, 1088), (420, 1113), (464, 1128), (470, 1300), (265, 1300), (318, 1180)], FRONT), *both([(1256, 1092), (1290, 1130), (1422, 1136), (1432, 1300), (1240, 1300), (1296, 1180)], BACK))
    skirt = area(k, [(330, 872), (420, 900), (517, 908), (614, 900), (704, 872), (712, 940), (748, 1058), (650, 1066), (606, 1070), (592, 1110), (560, 1095), (540, 1130), (517, 1180), (494, 1130), (474, 1095), (442, 1110), (428, 1070), (384, 1066), (286, 1058), (322, 940)], [(1290, 848), (1674, 848), (1680, 935), (1712, 1060), (1610, 1070), (1590, 1090), (1560, 1085), (1530, 1130), (1510, 1115), (1484, 1180), (1455, 1115), (1434, 1130), (1404, 1085), (1374, 1090), (1354, 1070), (1252, 1060), (1284, 935)])
    ok = lambda g, n=5: binary_erosion(g & ~none, iterations=n); soft = lambda g: gaussian_filter(g.astype(float), 1.5); flesh = a[..., 0] - a[..., 2] > 40
    flat = {'body': (fill(a, ok((y > 625) & ~((off < 48) & (y < 676)) & ~((x > 1000) & (off < 205) & (((y > 774) & (y < 1090)) | (y < 662))) & ~binary_dilation(skirt | cuff, iterations=8) & ~guard & ~hair & ~boot, 6)), None, 1 - gaussian_filter((guard | boot | skirt | cuff | (y < 625)).astype(float), 3)), 'head': (fill(a, ok((face & (x < 1000) & (y < 612)) | (hair & (x > 1000) & (y < 590)) | (ear & binary_opening(flesh, iterations=3)), 4)), None, gaussian_filter((binary_erosion(face, iterations=4) | ear).astype(float), 3)), 'skin': skin_of(a, flesh & ~none & (off > 205) & (y > 725) & (y < 1030) & ~cuff)}
    for n, g in (('cloth', skirt), ('bracer', cuff), ('shoulder', guard), ('collar', hair), ('feet', boot)): flat[n] = fill(a, ok(g & ((n != 'cloth') | (y < 1085) | (flesh & (a.max(2) < 175))))), soft(g)
    flat['helmet'] = fill(a, ok((y < 606) & ~face & ~guard & ~hair & (off < 172))), soft(~face); flat['bracer2'] = fill(own, binary_dilation(blade)), None; flat['spike'] = flat['spike2'] = fill(own, binary_erosion(own.min(2) < 238, iterations=3)), None; return flat


def frost_giant(path):
    """As orc. His cloak hides the left of his back: that comes from the right. The fur of his collar, drawn only from in front, goes round to the back."""
    own, none, _ = pictures(path); k = own.shape[:2]; y, x = np.mgrid[:k[0], :k[1]]; off = abs(x - np.where(x < 1000, FRONT, BACK)); a = own.copy(); q = (x > 1000) & (x < 1390) & (y > 690); m = np.clip(2 * BACK - x, 0, 1999); a[q] = own[y, m][q]; gone = np.where(q, none[y, m], none); cuff = (np.asarray(Image.open(MASKS).convert('RGB').resize(k[::-1])) > 127)[..., 1]
    face = area(k, [(385, 440), (400, 405), (450, 398), (497, 420), (517, 478), (537, 420), (584, 398), (634, 405), (650, 440), (640, 480), (612, 490), (605, 640), (428, 640), (422, 490), (395, 480)], [(1345, 620), (1352, 502), (1482, 488), (1612, 502), (1619, 620)]); ear = (y > 365) & (y < 492) & (off > 172) & (off < 230)
    guard = area(k, *both([(186, 610), (235, 560), (262, 548), (300, 568), (350, 612), (370, 640), (342, 690), (310, 687), (260, 692), (210, 717), (176, 708), (193, 650)], FRONT), *both([(1150, 612), (1200, 560), (1262, 530), (1275, 503), (1305, 520), (1337, 630), (1300, 687), (1275, 682), (1240, 692), (1185, 717), (1143, 705), (1153, 655)], BACK))
    fur = area(k, *both([(236, 550), (262, 484), (340, 474), (358, 498), (364, 545), (428, 608), (400, 622), (350, 612), (300, 570), (262, 552)], FRONT)); disc = (off - 127) ** 2 + (y - 652) ** 2 < 31 ** 2; scarf = area(k, [(398, 596), (440, 606), (517, 615), (594, 606), (636, 596), (650, 640), (610, 690), (570, 705), (517, 712), (465, 705), (425, 690), (385, 640)], [(1330, 540), (1400, 545), (1482, 560), (1564, 545), (1634, 540), (1620, 610), (1580, 640), (1500, 672), (1440, 665), (1390, 640), (1335, 625)]); gorget = scarf | fur | (disc & (x < 1000))
    boot = area(k, *both([(326, 1130), (326, 1090), (365, 1060), (400, 1072), (425, 1100), (472, 1138), (464, 1168), (444, 1218), (390, 1212), (345, 1226), (316, 1216), (335, 1160)], FRONT), *both([(1304, 1138), (1330, 1120), (1420, 1122), (1442, 1150), (1426, 1224), (1298, 1236), (1312, 1190)], BACK)); cloak = area(k, *both([(282, 785), (328, 800), (322, 860), (298, 1000), (318, 1100), (306, 1140), (262, 1215), (210, 1150), (240, 950)], FRONT))
    skirt = area(k, [(308, 900), (314, 846), (420, 878), (517, 893), (615, 878), (720, 846), (724, 890), (704, 930), (740, 1035), (696, 1068), (640, 1062), (610, 1082), (590, 1050), (576, 1132), (545, 1112), (517, 1184), (485, 1132), (456, 1112), (445, 1045), (410, 1022), (345, 1068), (298, 1068), (296, 1030), (326, 930)], *both([(1478, 842), (1692, 856), (1684, 895), (1676, 930), (1700, 1030), (1692, 1072), (1590, 1046), (1560, 1062), (1535, 1112), (1478, 1184)], BACK))
    ok = lambda g, n=5: binary_erosion(g & ~gone, iterations=n); soft = lambda g: gaussian_filter(g.astype(float), 1.5); blue = a[..., 2] - a[..., 0] > 40
    flat = {'body': (fill(a, ok(scarf | ((y > 690) & ~binary_dilation(skirt | cuff | cloak | boot, iterations=8) & ~guard & ~gorget), 6)), None, 1 - gaussian_filter((guard | binary_dilation(boot, iterations=9) | skirt | cuff | (y < 690)).astype(float), 3)), 'head': (fill(a, ok((face & (y < (np.where(x < 1000, 606, 545)))) | (ear & binary_opening(blue, iterations=3)), 4)), None, gaussian_filter((binary_erosion(face & (x < 1000), iterations=6) | ear).astype(float), 3)), 'skin': skin_of(a, area(k, *both([(225, 705), (325, 700), (325, 770), (225, 770)], FRONT)) & blue)}
    for n, g in (('cloth', skirt), ('bracer', cuff), ('shoulder', guard), ('feet', boot)): flat[n] = fill(a, ok(g)), soft(g & ~gone)
    c, g = fill(own, binary_erosion((scarf | (disc & (x < 1000))) & ~none, iterations=3) | binary_erosion(fur & ~none, iterations=2)), gorget & ~none; over = (x - BACK + FRONT >= 0) & (x > 1000); o = np.clip(x - BACK + FRONT, 0, 1999); z = over & (fur & ~none)[y, o] & ~scarf; c[z] = c[y, o][z]; g = g | z; flat['collar'] = c, soft(g)
    flat['helmet'] = fill(a, ok((y < 606) & ~face & ~guard & ~gorget & ~ear & ((off < 172) | (y < 345)))), soft(~face); strip = area(k, [(1255, 690), (1392, 690), (1392, 1068), (1316, 1078), (1300, 1160), (1262, 1300), (1180, 1300), (1180, 1080)]); w = gaussian_filter(area(k, [(1332, 955), (1400, 955), (1400, 1028), (1332, 1028)]).astype(float), 5)[..., None]; own = own * (1 - w) + np.roll(own, 95, 0) * w; flat['cape'] = fill(own, binary_erosion(strip & ~none, iterations=3)), soft(strip & ~none & ((y < 1085) | (own[..., 2] - own[..., 0] < 38)))
    flat['spike'] = flat['spike2'] = fill(own, binary_erosion(~none, iterations=3)), None; return flat


def storm_giant(path):
    """As orc. Beard and hair hide most of his chest and back, in the picture as in the game: what is under them is plain leather."""
    a, none, _ = pictures(path); k = a.shape[:2]; y, x = np.mgrid[:k[0], :k[1]]; cuff = (np.asarray(Image.open(MASKS).convert('RGB').resize(k[::-1])) > 127)[..., 1]; own = a.copy(); off = abs(x - np.where(x < 1000, FRONT, BACK)); front = x < 1000
    lip = [(446, 566), (453, 556), (452, 535), (460, 520), (472, 522), (482, 540), (517, 532), (552, 540), (562, 522), (574, 520), (582, 535), (581, 556), (588, 566), (587, 578), (566, 592), (540, 578), (517, 570), (494, 578), (468, 592), (447, 578)]
    face = area(k, [(384, 400), (398, 372), (440, 380), (497, 402), (517, 423), (537, 402), (594, 380), (636, 372), (650, 400), (650, 430), (641, 452), (645, 500), (632, 510), (610, 536), (600, 520), (560, 508), (517, 518), (474, 508), (434, 520), (424, 536), (402, 510), (389, 500), (393, 452), (384, 430)], lip); gold = area(k, [(350, 216), (385, 160), (412, 152), (455, 140), (500, 138), (534, 138), (580, 140), (622, 152), (650, 160), (690, 216), (684, 366), (682, 488), (653, 535), (648, 530), (641, 452), (650, 430), (650, 400), (636, 372), (594, 380), (537, 402), (517, 423), (497, 402), (440, 380), (398, 372), (384, 400), (384, 430), (393, 452), (386, 530), (381, 535), (350, 488), (350, 366)], [(1310, 130), (1655, 130), (1655, 482), (1645, 488), (1560, 442), (1482, 433), (1404, 442), (1318, 490), (1308, 482)], *both([(355, 245), (355, 368), (290, 350), (205, 295), (175, 200), (178, 120), (200, 140), (300, 36), (306, 60), (275, 190), (300, 230)], FRONT), *both([(1325, 245), (1325, 365), (1270, 350), (1185, 285), (1138, 180), (1145, 125), (1170, 180), (1262, 36), (1270, 60), (1245, 190), (1270, 235)], BACK)); ear = ~none & ~gold & (y > 362) & (y < 478) & (off > 158) & (off < 232)
    hair = area(k, [(388, 528), (402, 512), (424, 536), (440, 518), (474, 508), (517, 518), (560, 508), (594, 518), (610, 536), (632, 512), (646, 528), (653, 537), (682, 492), (708, 528), (734, 575), (706, 590), (722, 620), (716, 655), (738, 690), (700, 695), (724, 745), (706, 765), (720, 812), (690, 815), (678, 870), (650, 860), (622, 945), (600, 930), (585, 980), (560, 960), (556, 1005), (512, 1042), (497, 980), (468, 990), (450, 940), (408, 935), (400, 880), (350, 875), (366, 820), (306, 808), (326, 770), (303, 715), (316, 690), (280, 680), (316, 640), (316, 600), (290, 572), (322, 560), (318, 530), (352, 492), (381, 537)]) & ~area(k, lip); mane = area(k, [(1330, 462), (1400, 442), (1482, 435), (1564, 442), (1630, 464), (1650, 500), (1684, 512), (1688, 560), (1720, 602), (1690, 620), (1690, 680), (1676, 728), (1640, 740), (1638, 805), (1604, 842), (1560, 872), (1526, 892), (1482, 900), (1452, 918), (1430, 860), (1402, 875), (1366, 830), (1346, 808), (1290, 745), (1306, 690), (1255, 672), (1280, 640), (1278, 600), (1240, 575), (1290, 550), (1278, 510)])
    pelts = area(k, *both([(168, 600), (190, 560), (212, 532), (262, 502), (300, 488), (350, 498), (322, 528), (318, 560), (296, 574), (314, 600), (314, 660), (262, 656), (205, 690), (188, 655), (172, 662)], FRONT), *both([(1670, 496), (1700, 492), (1755, 508), (1800, 540), (1830, 612), (1828, 665), (1806, 696), (1755, 655), (1702, 680), (1690, 620), (1720, 602), (1688, 560)], BACK)); band = area(k, [(706, 620), (760, 632), (848, 632), (850, 665), (846, 700), (852, 722), (838, 744), (770, 738), (732, 690), (704, 672)], [(1290, 630), (1180, 625), (1155, 655), (1152, 690), (1145, 725), (1232, 742), (1260, 712), (1290, 690)])
    boot = area(k, *both([(365, 1070), (424, 1104), (424, 1140), (464, 1142), (458, 1290), (285, 1290), (290, 1250), (340, 1200), (322, 1140), (328, 1100)], FRONT), *both([(1297, 1122), (1430, 1132), (1430, 1180), (1420, 1290), (1255, 1290), (1260, 1245), (1300, 1215), (1285, 1120), (1285, 1095)], BACK))
    skirt = area(k, [(315, 850), (350, 850), (400, 890), (517, 900), (634, 890), (684, 850), (722, 850), (712, 920), (745, 1030), (732, 1076), (690, 1040), (640, 1068), (612, 1100), (588, 1138), (552, 1155), (517, 1174), (482, 1155), (446, 1138), (424, 1100), (394, 1068), (344, 1040), (304, 1076), (290, 1030), (322, 920)], [(1280, 850), (1684, 850), (1690, 890), (1672, 920), (1705, 1030), (1695, 1078), (1635, 1070), (1560, 1080), (1530, 1150), (1500, 1120), (1488, 1184), (1455, 1120), (1440, 1138), (1420, 1090), (1375, 1092), (1265, 1070), (1258, 1030), (1295, 920)])
    grey = (abs(a[..., 0] - a[..., 2]) < 32) & (a.mean(2) < 190); ok = lambda g, n=5: binary_erosion(g & ~none, iterations=n); soft = lambda g: gaussian_filter((g & ~none).astype(float), 1.5); bare = ~binary_dilation(skirt | cuff | boot | hair | mane | pelts | band, iterations=8)
    coat = own.copy(); torso = (off < 185) & (y > 590) & (y < 905); leather = own[715:800, 1630:1660].reshape(-1, 3); leather = np.median(leather, 0); light = gaussian_filter(np.random.default_rng(7).normal(size=k), (22, 9)); coat[torso] = leather * (.92 + 1.6 * light[torso])[:, None]; sash = torso & (y > 812) & (y < 862); coat[sash] = np.array([128, 40, 38]) * (.95 + 1.6 * light[sash])[:, None]; strap = torso & (y > 785) & (y < 812); coat[strap] = np.array([72, 52, 46]) * (.95 + 1.6 * light[strap])[:, None]
    arms = (off > 185) & grey & bare & (y > 660) & (y < 1060); legs = grey & bare & (y > 1000) & (y < 1135) & (off > 40) & (off < 205)
    flat = {'body': (fill(coat, ok(torso | arms | legs, 4)), None, gaussian_filter((binary_erosion(torso | arms | legs, iterations=3)).astype(float), 3)), 'head': (fill(a, ok(face | ear, 4)), None, gaussian_filter((binary_erosion(face, iterations=3) | ear).astype(float), 3)), 'skin': np.array([78., 79, 90])}
    for n, g, more in (('cloth', skirt, skirt & hair), ('bracer', cuff, cuff), ('feet', boot, y > 1142)): flat[n] = fill(a, ok(g & ~binary_dilation(hair | mane, iterations=9))), np.maximum(soft(g), more)
    flat['shoulder'] = fill(a, ok(pelts | band, 3)), np.maximum(soft(pelts | band), (y < 625) | ((y > 650) & (y < 741) & (((x > 700) & front) | ((x > 1000) & (x < 1300))))); flat['helmet'] = fill(a, ok(gold, 4)), soft(~(face | (front & (y > 372) & ~gold & (off < 170)) | (~front & (y > 434) & ~gold & (off < 180))) | none) + none * 1.
    prong = area(k, [(350, 228), (366, 196), (414, 152), (396, 178), (398, 196), (413, 202), (409, 240), (416, 300), (440, 305), (455, 245), (440, 228), (456, 205), (462, 180), (457, 162), (475, 143), (500, 140), (482, 158), (480, 180), (491, 200), (473, 215), (474, 245), (517, 278), (560, 245), (561, 215), (543, 200), (554, 180), (552, 158), (534, 140), (559, 143), (577, 162), (572, 180), (578, 205), (594, 228), (579, 245), (594, 305), (618, 300), (625, 240), (621, 202), (636, 196), (638, 178), (620, 152), (668, 196), (684, 228), (660, 214), (648, 240), (640, 330), (394, 330), (386, 240), (374, 214)])
    solid = binary_fill_holes(~none); whole = lambda g: gaussian_filter((g & solid).astype(float), 1.5)       # the lightest hair is as white as the paper
    flat['cut'] = {'helmet': (fill(own, ok(prong, 3)), soft(prong)), 'collar': (fill(own, binary_erosion(hair, iterations=5)), whole(hair)), 'cape': (fill(own, binary_erosion(mane, iterations=5)), whole(mane))}; flat['collar'] = flat['cape'] = flat['cut']['cape']; flat['spike'] = flat['spike2'] = own, None
    def rich(c): g = (c @ (.3, .59, .11))[..., None]; return np.where((c[..., :1] - c[..., 2:] > 35) & (c[..., 1:2] - c[..., 2:] > 18), np.clip(g + (c - g) * 1.4, 0, 255) * (1.06, 1.03, 1), c)       # the light over the town dulls gold
    for d, names in ((flat, ('helmet', 'feet', 'shoulder', 'bracer', 'cloth')), (flat['cut'], ('helmet',))):
        for n in names: d[n] = (rich(d[n][0]), *d[n][1:])
    return flat


def pictures(path):
    """Front and back of one picture, and where there is skin, gear or nothing."""
    im = (path if isinstance(path, Image.Image) else Image.open(path)).convert('RGB'); im = im.resize((2000, round(im.height * 2000 / im.width)), 3); a = np.asarray(im).astype(float); light = a.min(2) > 238; lab, _ = label(light); edge = np.unique(np.r_[lab[0], lab[-1], lab[:, 0], lab[:, -1]]); none = np.isin(lab, edge[edge > 0])
    for c, n in zip(*np.unique(lab, return_counts=True)):
        if c and n > 250: none |= (lab == c) & (a.min(2) > 248)
    soft = gaussian_filter(a, (2.5, 2.5, 0)); skin = (soft[..., 2] - soft[..., 0] > 9) & (soft.mean(2) > 112) & ~none; return a, none, skin


def fill(a, good):
    """Everything that is not good takes the nearest good paint."""
    i = distance_transform_edt(~good, return_distances=False, return_indices=True); return a[i[0], i[1]]


def spot(a, xy):
    from scipy.ndimage import map_coordinates
    return np.stack([map_coordinates(a[..., c], [xy[:, 1], xy[:, 0]], order=1, mode='nearest') for c in range(a.shape[2])], 1)


def layers(bare, armour):
    a, none, skin = pictures(bare); b, none2, skin2 = pictures(armour); y, x = np.mgrid[:a.shape[0], :a.shape[1]]; side = np.minimum(abs(x - FRONT), abs(x - BACK)); arm = (side > 205) & (y > 752) & (y < 950); loin = (side < 232) & (y > 838) & (y < 1195) & ((y < 1070) | (side < 60))
    def gear(where, none, skin):
        g = where & ~none & ~skin; lab, _ = label(binary_opening(g, iterations=4)); n = np.bincount(lab.ravel()); n[0] = 0; g = binary_closing(np.isin(lab, np.flatnonzero(n > 2500)), iterations=5); return binary_dilation(g, iterations=3) & where & ~none
    blue = lambda q: gaussian_filter(q[..., 2] - q[..., 0], 2) > 4
    new = (abs(gaussian_filter(a, (2, 2, 0)) - gaussian_filter(b, (2, 2, 0))).max(2) > 14) & (y > 495) & (y < 712) & ((x < 398) | (x > 1602)); new = binary_closing(new, iterations=12); lab, _ = label(binary_opening(new, iterations=5)); n = np.bincount(lab.ravel()); n[0] = 0; new = np.isin(lab, np.flatnonzero(n > 3000)) & ~none2
    skirt, cuff, cuff2, dome = gear(loin, none, skin), gear(arm, none, skin | blue(a)), gear(arm, none2, skin2 | blue(b)), new
    Image.fromarray(np.uint8(np.dstack([skirt, cuff, cuff * 0]) * 255)).save(MASKS, optimize=True)
    good = binary_erosion(~none, iterations=7) & ~binary_dilation(skirt | cuff, iterations=7) & ~(loin & ~binary_erosion(skin & loin, iterations=6)) & ~(arm & ~binary_erosion(skin & arm, iterations=6))
    flat = {'body': (fill(a, good), None), 'head': (fill(a, binary_erosion(~none, iterations=6) & (y < 612)), None)}
    for n, pic, g in (('cloth', a, skirt), ('bracer', a, cuff), ('bracer2', b, cuff2), ('shoulder', b, dome)): flat[n] = (fill(pic, binary_erosion(g, iterations=3)), gaussian_filter(g.astype(float), 1.5))
    flat['spike'] = fill(a, binary_erosion(~none, iterations=3)), None; flat['spike2'] = fill(b, binary_erosion(~none2, iterations=3)), None; return flat


def paint(name, pieces, flat):
    for lv, small in K.SIZE.items():
        N = small if lv == 'near' else small * 2; pic, got = np.zeros((N, N, 4)), np.zeros((N, N), bool)
        for w in LOOKS[name]:
            s = w.split('-')[0]; m = pieces[w, lv]; P, pos, nor = K.texels(m, N); _, px, _ = K.texels({**m, 'p': m['px']}, N); pos = pos / rig.SCALE; own = px[:, 2] > .99; flatn = np.hypot(nor[:, 0], nor[:, 2]); turn = np.clip((.66 - abs(nor[:, 2]) / np.maximum(flatn, 1e-6)) / .3, 0, 1)[:, None]; turn[abs(pos[:, 0]) > 2.5] *= s != 'head'; turn *= w != 'collar-fur'; t = np.clip(nor[:, 2] / np.maximum(np.linalg.norm(nor, axis=1), 1e-6) / .24 + .5, 0, 1)[:, None]
            f, b = np.stack([FRONT + pos[:, 0] * PX, FLOOR - pos[:, 1] * PX], 1), np.stack([BACK - pos[:, 0] * PX, FLOOR - pos[:, 1] * PX], 1); g = np.stack([BACK - (px[:, 0] + np.sign(pos[:, 0]) * pos[:, 2] * px[:, 1]) * PX, b[:, 1]], 1); three = lambda q: (spot(q, f) * t + spot(q, b) * (1 - t)) * (1 - turn) + spot(q, g) * turn; c, mask = flat['body' if s == 'chest' else s][:2]; col = three(c)
            if 'skin' in flat and s in ('body', 'head'):       # where gear hides him in the picture: the bare skin of the ogre in his colour
                if s == 'body': bare = np.asarray(Image.open(OUT + 'ogre_' + lv + '.webp').convert('RGB').resize((N, N), 1)).astype(float)
                at = np.clip(P, 0, N - 1); b0 = bare[at[:, 1], at[:, 0]]; lum = b0 @ (.3, .59, .11); lum /= np.median(lum); k = three(flat[s][2][..., None]); col = col * k + np.clip(flat['skin'] * lum[:, None], 0, 255) * (1 - k)
            al = np.full((len(P), 1), 255.)
            if mask is not None: al = 255 * (three(mask[..., None]) > .45)
            if own.any() and s in flat.get('cut', ()): q = flat['cut'][s]; col[own] = spot(q[0], px[own, :2]); al[own] = 255 * (spot(q[1][..., None], px[own, :2]) > .45)
            elif s == 'cape': col, al = spot(c, px[:, :2]), 255. * (spot(mask[..., None], px[:, :2]) > .45)
            elif own.any(): col[own] = spot(flat['spike2' if s in ('shoulder', 'helmet', 'feet') else 'spike'][0], px[own, :2]); al[own] = 255
            P = np.clip(P, 0, N - 1); pic[P[:, 1], P[:, 0]] = np.hstack([col, al]); got[P[:, 1], P[:, 0]] = True
        i = distance_transform_edt(~got, return_distances=False, return_indices=True); pic = pic[i[0], i[1]]; pic = pic if N == small else pic.reshape(small, 2, small, 2, 4).mean((1, 3)); Image.fromarray(np.uint8(np.clip(pic, 0, 255).round()), 'RGBA').save(OUT + name + '_' + lv + '.webp', quality=92, method=4, exact=True)


if __name__ == '__main__':
    os.makedirs(OUT, exist_ok=True); name = sys.argv[1]; pieces, twice = {}, {}
    two = lambda make: (lambda a, b: {k: np.concatenate([a[k], b[k] + (len(a['p']) if k == 'idx' else 0)]) for k in a})(make(1), make(-1))
    for LV, lv in enumerate(K.SIZE):
        for w, m in {'body-humanoid': body(), 'head-humanoid': head(), 'cloth-humanoid': cloth(), 'bracer-humanoid': two(bracer), 'bracer-plain': two(lambda s: bracer(s, plain=True)), 'bracer2-heavy': bracer(-1, True), 'shoulder-plate': plate(), 'shoulder-spiked': two(spiked), 'helmet-spiked': helmet(), 'collar-studded': collar(), 'feet-boots': two(boots), 'helmet-visor': helmet(True), 'shoulder-layered': two(lambda s: spiked(s, True)), 'feet-greaves': two(lambda s: boots(s, True)), 'bracer2-sword': sword(), 'helmet-horned': helmet(horns=True), 'shoulder-guard': two(lambda s: spiked(s, plain=True)), 'collar-fur': collar(True), 'feet-shin': two(lambda s: boots(s, shin=True)), 'cape-torn': cape(), 'helmet-storm': storm_helmet(), 'shoulder-pelt': pelt(), 'collar-beard': beard(), 'feet-gilded': two(lambda s: boots(s, shin=True)), 'cape-mane': mane()}.items():
            pieces[w, lv] = m if 'uv' in m else K.unwrap(m, OWN.get(w, SLOT[w.split('-')[0]]), keep='px')
        u = pieces['body-humanoid', lv]; chest = (u['px'][u['idx'], 1] < .5).all(1)       # the chest comes off the body: same corners, same place on the sheet
        for w, t in (('chest-humanoid', chest), ('body-humanoid', ~chest)): v, i = np.unique(u['idx'][t], return_inverse=True); pieces[w, lv] = {**{k: q[v] for k, q in u.items() if k != 'idx'}, 'idx': i.reshape(-1, 3)}
    for k, m in pieces.items():       # the crown and the long hair are seen from both sides: the same paint again, facing the other way
        if k[0] in ('helmet-storm', 'cape-mane'):
            t = m['idx'][(m['px'][m['idx'], 2] > .99).all(1)]; v, i = np.unique(t, return_inverse=True); back = {q: m[q][v] for q in m if q != 'idx'}; back['n'] = -back['n']; w = np.cross(back['n'], (0, 1., 0)); back['way'] = w / np.maximum(np.linalg.norm(w, axis=1), 1e-6)[:, None]; back['p'] = back['p'] + back['n'] * .02
            pieces[k] = {**{q: np.concatenate([m[q], back[q]]) for q in back}, 'idx': np.concatenate([m['idx'], i.reshape(-1, 3)[:, ::-1] + len(m['p'])])}; twice[k] = m
    half = {k: v for k, v in pieces.items() if k[0] == 'cape-torn'}
    for k, m in half.items(): f = np.array([-1, 1, 1]); pieces[k] = {**{q: np.concatenate([v, v * f if q in ('p', 'n', 'way') else v]) for q, v in m.items() if q != 'idx'}, 'idx': np.concatenate([m['idx'], m['idx'][:, ::-1] + len(m['p'])])}
    rig.write(OUT + 'humanoid.glb', {w + '_' + lv: {**m, 'idx': m['idx'].ravel()} for (w, lv), m in pieces.items()}); json.dump(LOOKS, open(OUT + 'looks.json', 'w'), indent=1); json.dump(WARDROBE, open(OUT + 'wardrobe.json', 'w'), indent=1)
    for n, L in LOOKS.items(): print(n, '/'.join(str(sum(len(pieces[w, lv]['idx']) for w in L)) for lv in K.SIZE))
    paint(name, {**pieces, **half, **twice}, {'orc': orc, 'hobgoblin': hobgoblin, 'frost_giant': frost_giant, 'storm_giant': storm_giant}.get(name, layers)(*sys.argv[2:]))
