# The body that humanoid raiders share and its add-on pieces, painted from the owner's pictures (front and back in one picture, always in the same pose). One sheet of paint per raider, as shared.py makes for the heroes.
# The skeleton has the same bones as that of the heroes (rig.py), set for a broader body, so that all movements fit.
#   python3 tools/characters/raider.py ogre BARE_PICTURE ARMOUR_PICTURE     python3 tools/characters/raider.py orc|hobgoblin|goblin|zombie|skeleton|troll|fire_giant|stone_giant|half_giant|frost_giant|storm_giant PICTURE
# The first picture of the ogre also showed where loincloth and bracers are; that is kept in raider_masks.png for all others.
import sys, os, json
import numpy as np
from PIL import Image, ImageDraw
from scipy.ndimage import binary_erosion, binary_opening, binary_closing, binary_dilation, label, distance_transform_edt, gaussian_filter, binary_fill_holes
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rig, shared as K
V = rig.V; OUT = os.path.dirname(os.path.abspath(__file__)) + '/../../assets/figures/raiders/'
PX, FRONT, BACK, FLOOR = 69.3, 517, 1482, 1280       # pixels to a unit, the middle of both figures and the floor in a picture 2000 wide
for k, v in {'Arm': (3.05, 8.9, 0), 'Fore': (4.0, 7.2, -.1), 'Hand': (4.75, 5.1, .1), 'Thigh': (1.75, 4.4, 0), 'Calf': (1.85, 2.45, 0), 'Foot': (1.85, .8, 0)}.items():
    for s, e in ((1, '.L'), (-1, '.R')): rig.AT[k + e] = V(v[0] * s, *v[1:])
SLOT = {'body': (0, 0, 640, 640), 'head': (640, 0, 384, 384), 'helmet': (640, 384, 384, 320), 'cloth': (0, 640, 352, 384), 'bracer': (352, 640, 288, 384), 'shoulder': (640, 704, 224, 192), 'feet': (864, 704, 160, 192), 'bracer2': (640, 896, 192, 128), 'collar': (832, 896, 192, 128)}; SLOT['cape'] = SLOT['belly'] = SLOT['bracer2']; SLOT['beard'] = SLOT['shoulder']
OWN = {'beard-rock': (640, 704, 224, 192), 'collar-fire': (864, 704, 160, 320), 'helmet-storm': (640, 384, 384, 224), 'collar-beard': (640, 608, 208, 224), 'cape-mane': (848, 608, 176, 224), 'shoulder-pelt': (640, 832, 224, 192), 'feet-gilded': (864, 832, 160, 192)}       # the storm giant needs more room for beard and hair
BASE = ['body-humanoid', 'chest-humanoid', 'head-humanoid', 'cloth-humanoid', 'bracer-humanoid']
LOOKS = {'ogre': BASE + ['bracer2-heavy', 'shoulder-plate'], 'orc': BASE + ['helmet-spiked', 'shoulder-spiked', 'collar-studded', 'feet-boots'],
         'hobgoblin': BASE + ['helmet-visor', 'shoulder-layered', 'collar-studded', 'feet-greaves', 'bracer2-sword'],
         'goblin': BASE + ['shoulder-scrap', 'collar-skulls', 'feet-shin', 'bracer2-slung'],
         'zombie': BASE + ['helmet-locks', 'collar-skulls'],
         'skeleton': ['body-bones', 'chest-bones', 'head-skull', 'cloth-humanoid', 'bracer-humanoid', 'collar-skulls'],       # his own thin body on the same joints, so that he moves like the others and wears what they wear
         'troll': BASE + ['collar-thorns'],
         'fire_giant': BASE + ['helmet-flames', 'shoulder-iron', 'collar-fire', 'belly-plate'],       # his helmet piece is hair, his collar piece the beard
         'stone_giant': ['body-humanoid', 'chest-humanoid', 'head-round', 'cloth-humanoid', 'bracer-plain', 'helmet-rock', 'beard-rock', 'collar-skulls', 'belly-buckle', 'feet-shin'],       # round ears; hair and beard of rock
         'half_giant': ['body-humanoid', 'chest-humanoid', 'head-plain', 'cloth-humanoid', 'bracer-humanoid', 'helmet-arena', 'collar-medal', 'belly-badge', 'feet-knee'],       # no ears: he never takes the helmet off
         'frost_giant': BASE + ['helmet-horned', 'shoulder-guard', 'collar-fur', 'feet-shin', 'cape-torn'],
         'storm_giant': BASE[:4] + ['bracer-plain', 'helmet-storm', 'shoulder-pelt', 'collar-beard', 'feet-gilded', 'cape-mane']}       # a boss. his collar piece is hair; the sword takes the place of a second bracer on the sheet
# What can be swapped (game/wardrobe.gd): every piece with whose sheet paints it and which set it belongs to. A bare chest goes only with its own skin.
WARDROBE = {'skins': ['ogre', 'orc', 'hobgoblin', 'goblin', 'zombie', 'skeleton', 'troll', 'fire_giant', 'stone_giant', 'half_giant'], 'shapes': {'half_giant': ['body-humanoid', 'head-plain'], 'stone_giant': ['body-humanoid', 'head-round'], 'skeleton': ['body-bones', 'head-skull']}, 'pieces': {
    'chest': [['chest-humanoid', 'ogre', 'bone', 'ogre'], ['chest-humanoid', 'orc', 'leather'], ['chest-humanoid', 'hobgoblin', 'iron'], ['chest-humanoid', 'goblin', 'rust', 'goblin'], ['chest-humanoid', 'zombie', 'grave', 'zombie'], ['chest-bones', 'skeleton', 'grave', 'skeleton'], ['chest-humanoid', 'troll', 'bone', 'troll'], ['chest-humanoid', 'fire_giant', 'ember', 'fire_giant'], ['chest-humanoid', 'stone_giant', 'stone', 'stone_giant'], ['chest-humanoid', 'half_giant', 'arena', 'half_giant']],
    'cloth': [['cloth-humanoid', 'ogre', 'bone'], ['cloth-humanoid', 'orc', 'leather'], ['cloth-humanoid', 'hobgoblin', 'iron'], ['cloth-humanoid', 'goblin', 'rust'], ['cloth-humanoid', 'zombie', 'grave'], ['cloth-humanoid', 'skeleton', 'grave'], ['cloth-humanoid', 'troll', 'bone'], ['cloth-humanoid', 'fire_giant', 'ember', 'fire_giant'], ['cloth-humanoid', 'stone_giant', 'stone'], ['cloth-humanoid', 'half_giant', 'arena']],
    'bracer': [['bracer-humanoid', 'ogre', 'bone'], ['bracer-humanoid', 'orc', 'leather'], ['bracer-humanoid', 'hobgoblin', 'iron'], ['bracer-humanoid', 'goblin', 'rust'], ['bracer-humanoid', 'zombie', 'grave'], ['bracer-humanoid', 'skeleton', 'grave'], ['bracer-humanoid', 'troll', 'bone'], ['bracer-humanoid', 'fire_giant', 'ember'], ['bracer-plain', 'stone_giant', 'stone'], ['bracer-humanoid', 'half_giant', 'arena']],
    'heavy_bracer': [['bracer2-heavy', 'ogre', 'bone']],
    'helmet': [['helmet-spiked', 'orc', 'leather'], ['helmet-visor', 'hobgoblin', 'iron'], ['helmet-flames', 'fire_giant', 'ember', 'fire_giant'], ['helmet-rock', 'stone_giant', 'stone', 'stone_giant'], ['helmet-arena', 'half_giant', 'arena'], ['helmet-arena', 'half_giant', 'arena', 'half_giant']], 'beard': [['beard-rock', 'stone_giant', 'stone', 'stone_giant']], 'belly': [['belly-plate', 'fire_giant', 'ember'], ['belly-badge', 'half_giant', 'arena']],
    'shoulder': [['shoulder-plate', 'ogre', 'bone'], ['shoulder-spiked', 'orc', 'leather'], ['shoulder-layered', 'hobgoblin', 'iron'], ['shoulder-scrap', 'goblin', 'rust'], ['shoulder-iron', 'fire_giant', 'ember']],
    'collar': [['collar-studded', 'orc', 'leather'], ['collar-skulls', 'goblin', 'rust'], ['collar-skulls', 'zombie', 'grave'], ['collar-skulls', 'skeleton', 'grave'], ['collar-thorns', 'troll', 'bone'], ['collar-fire', 'fire_giant', 'ember', 'fire_giant'], ['collar-skulls', 'stone_giant', 'stone'], ['collar-medal', 'half_giant', 'arena']], 'hair': [['collar-studded', 'hobgoblin', 'iron']],
    'feet': [['feet-boots', 'orc', 'leather'], ['feet-greaves', 'hobgoblin', 'iron'], ['feet-shin', 'goblin', 'rust'], ['feet-shin', 'stone_giant', 'stone'], ['feet-knee', 'half_giant', 'arena']], 'hand': [['bracer2-sword', 'hobgoblin', 'iron'], ['bracer2-slung', 'goblin', 'rust']]}}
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


def scrap(one=False):
    """Rusty plates on both shoulders over torn hide; spikes only on his right. one: only the plate on his right."""
    o = Piece(3.3, .6)
    for s in (-1,) if one else (1, -1):
        f = rig.shoulder('.L' if s > 0 else '.R', .75); c = V(3.05 * s, 8.8, 0); ax = V(.5 * s, .866, 0); z = V(0, 0, 1); u = V(ax[1], -ax[0], 0)
        o.loft([(c + ax * 1.68 * np.cos(np.radians(g)), u * r, z * r, 1, 1) for g, r in [(g, 1.68 * np.sin(np.radians(min(g, 90))) + max(g - 90, 0) * .008) for g in pick((20, 45, 70, 92, 124), (30, 72, 120), (35, 115))]], pick(14, 9, 6), f, True, False)
        for x, y, w, h, q in [(.12, 1, .1, 1.0, .3), (.8, .72, 0, .7, .25), (.35, .5, .8, .55, .28), (.45, .6, -.7, .8, .28)][:pick(4, 3, 1) if s < 0 else 0]: d = V(x * s, y, w) / np.linalg.norm((x, y, w)); o.spike(c + d * 1.55, c + d * (1.68 + h), q, f, ((250, 522), (262, 560), (284, 552)) if one else ((284, 526), (289, 572), (314, 562)))
    return o.done()


def flames():
    """Hair of fire: flames at both sides, a knot on top, and all that falls down the back. The hair close to the head is paint."""
    o = Piece(); f = rig.only('Head'); at = lambda x, y: (FRONT + x * PX, FLOOR - y * PX, 1)
    card = lambda Q, X: o.add(Q, [(0, 2, 1), (1, 2, 3)], f, [at(*q) for q in X])       # corners: upper and lower on one side, upper and lower on the other
    for s in (1, -1): h = 16.3 if s < 0 else 15.75; card([(1.2 * s, h, 1.1), (1.2 * s, 11.4, 1.1), (3.3 * s, h, -.7), (3.3 * s, 11.4, -.7)][::1 if s < 0 else -1], [(1.2 * s, h), (1.2 * s, 11.4), (3.3 * s, h), (3.3 * s, 11.4)][::1 if s < 0 else -1])
    o.loft([((0, y, -.1), V(w, 0, 0), V(0, 0, 1), w * .9, w * .9) for y, w in pick(((15.5, .5), (15.75, .62), (16.15, 1.05), (16.65, 1.0), (17.1, .55)), ((15.5, .6), (16.3, 1.05), (17.1, .5)), ((15.5, .6), (16.4, 1.05)))][::-1], pick(9, 6, 4), f, True, False, False, pick(.5, .5, .9))
    for a, b, c, x, y, z, q in [(.1, 16.7, 0, .25, 1.5, .1, .42), (.7, 16.3, .1, 1.1, .95, .1, .36), (-.7, 16.3, .15, -.95, 1.0, .1, .36), (.25, 16.3, .7, .35, .85, .85, .32), (-.3, 16.3, -.7, -.4, .9, -.95, .36), (.6, 15.95, -.5, .85, .55, -.7, .3), (-.65, 15.95, -.5, -.9, .5, -.6, .3)][:pick(7, 3, 0)]:
        u = V(1, 0, 0) if abs(z) > abs(x) else V(0, 0, 1); M = [V(a, b, c), V(a + x * .7, b + y * .3, c + z * .7), V(a + x, b + y, c + z)]; d = np.cross(u, M[2] - M[0]); d /= np.linalg.norm(d)       # a tongue of fire: out first, then up
        P = [M[0] + q * (v * np.cos(t) + w * np.sin(t)) for v, w in [(u, d)] for t in np.arange(4) * np.pi / 2] + [M[1] + .62 * q * (u * np.cos(t) + d * np.sin(t)) for t in np.arange(4) * np.pi / 2] + [M[2]]
        T = [t for j in range(4) for k in [(j + 1) % 4] for t in ((j, k, k + 4), (j, k + 4, j + 4), (j + 4, k + 4, 8))]; g = np.cross(P[T[0][1]] - P[T[0][0]], P[T[0][2]] - P[T[0][0]]) @ (P[0] + P[1] - 2 * M[0]); o.add(P, T if g > 0 else [t[::-1] for t in T], f)
    Y = [15.3, 14.2, 12.8, 11.4, 10.2, 9.1]; W = [1.4, 1.98, 2.27, 2.2, 2.2, 1.55]
    m = sheet(Y, W, [1.55, 2.25, 2.55, 2.5, 2.35, 2.15], [.3, .2, .1, .1, .4, 1.2], ([FLOOR - y * PX for y in Y], [110, 170, 146, 146, 165, 78]), lambda q: rig.mix({'Head': 1.0}, {'Chest': 1.0}, .7 * rig.ramp(10.4 - q[1], 0, 1.3)), (9, 6, 4), 4, -1); p = o.done()
    return {k: np.concatenate([p[k], m[k] + (len(p['p']) if k == 'idx' else 0)]) for k in p}


def fire_beard():
    Y = [11.65, 10.9, 10.1, 9.2, 8.3, 7.35]; W = [2.8, 2.85, 2.8, 2.5, 1.75, .6]
    return sheet(Y, W, [2.4, 2.44, 2.38, 2.35, 2.45, 2.65], [.6, .7, .9, 1.3, 1.8, 2.5], ([FLOOR - y * PX for y in Y], [w * PX for w in W]), lambda q: rig.mix({'Head': 1.0}, {'Chest': 1.0}, rig.ramp(10.0 - q[1], 0, 1.8)), (11, 7, 5), 2.3, 1)


def belly():
    """The round iron plate strapped over his belly."""
    o = Piece(); n = pick(16, 10, 6); q = 2 * np.pi * np.arange(n) / n; P, X = [], []
    for k, out in pick(((1, .08), (.93, .3), (.6, .68)), ((1, .1), (.65, .62)), ((1, .2),)):
        for a in q: x, y = 2.27 * k * np.sin(a), 5.97 + 1.9 * k * np.cos(a); P.append((x, y, 2.42 * (1 - (x / 3.2) ** 2) ** .5 + out)); X.append((FRONT + x * PX, FLOOR - y * PX, 1))
    m = len(P) // n; T = [t for i in range(m - 1) for j in range(n) for a, b in [(i * n + j, i * n + (j + 1) % n)] for t in ((a, a + n, b), (b, a + n, b + n))]; P.append((0, 5.97, 2.42 + .85)); X.append((FRONT, FLOOR - 5.97 * PX, 1)); T += [((m - 1) * n + j, len(P) - 1, (m - 1) * n + (j + 1) % n) for j in range(n)]
    o.add(P, T, rig.torso, X); return o.done()


def arena_helmet():
    """A closed helmet with a hole for the eyes: a ridge over the top, a pointed mask, a spike at each side."""
    o = Piece(1.35, .35); f = rig.only('Head'); z = V(0, 0, 1); R = [(15.82, .55, 1), (15.4, 1.5, 1), (14.6, 2.2, 1), (13.6, 2.53, 1), (12.6, 2.6, 1), (11.4, 2.58, 1.02), (10.5, 2.5, 1.12), (9.9, 2.35, 1.1), (9.25, 2.1, 1)]
    o.loft([((0, y, .05), V(r, 0, 0), z, r * .98, r * .97 * b) for y, r, b in [R[i] for i in pick(range(9), (0, 1, 2, 4, 6, 8), (1, 3, 8))]], pick(16, 10, 6), f, True, False, False, .15)
    for s in (1, -1): o.spike((2.3 * s, 13.9, .05), (3.85 * s, 13.9, .05), .76, f, ((258, 317), (346, 276), (346, 364)))
    if LV == 2: return o.done()
    out = lambda x, y: .05 + .98 * max(np.interp(y, [a for a, *_ in R[::-1]], [b for _, b, _ in R[::-1]]) ** 2 - x * x, 0) ** .5
    def plates(rows, side):       # rows from the top down, each from his right to his left: (across, row of the picture, how far it stands out)
        P, X, n = [], [], len(rows[0])
        for row in rows:
            for x, v, h in row: y = (FLOOR - v) / PX; P.append((x, y, side * (out(x, y) + h))); X.append((FRONT + x * PX if side > 0 else BACK - x * PX, v, 1))
        o.add(P, [t[::side] for i in range(len(rows) - 1) for j in range(n - 1) for a in [i * n + j] for t in ((a, a + n + 1, a + 1), (a, a + n, a + n + 1))], f, X)
    edge = lambda v, w, h=.38: [(-w, v, -.06), (0, v - 6, h), (w, v, -.06)]
    plates([edge(158, .1, -.5)] + [edge(v, w) for v, w in pick(((184, .64), (235, .66), (290, .64), (345, .6)), ((184, .64), (290, .64)))] + [edge(432, .04, .2)], 1); plates([edge(158, .1, -.5)] + [edge(v, w) for v, w in pick(((184, .64), (235, .62), (290, .58), (345, .5)), ((184, .64), (290, .58)))] + [edge(388, .04, .1)], -1)
    wing = lambda a, b, c, k=1: [(-1.95 * k, a, -.05), (-1.05 * k, b, .14), (0, c, .5), (1.05 * k, b, .14), (1.95 * k, a, -.05)]; plates(pick([wing(496, 500, 474), wing(545, 552, 556), wing(584, 610, 634, .84)], [wing(496, 500, 474), wing(584, 610, 634, .84)]), 1)
    return o.done()


def badge(px, py, r, low, high, bone):
    """A round plate that stands out from his front."""
    o = Piece(); n = pick(12, 8, 5); P, X = [], []
    for k, z in ((1, low), (.72, high)):
        for a in 2 * np.pi * np.arange(n) / n: x, y = px + r * k * np.sin(a), py - r * k * np.cos(a); P.append(((x - FRONT) / PX, (FLOOR - y) / PX, z)); X.append((x, y, 1))
    P.append(((px - FRONT) / PX, (FLOOR - py) / PX, high + .12)); X.append((px, py, 1)); o.add(P, [t for j in range(n) for k in [(j + 1) % n] for t in ((j, j + n, k), (k, j + n, k + n), (j + n, 2 * n, k + n))], rig.only(bone), X); return o.done()


def rock_hair():
    """His hair, hewn from stone: a knot on top in a leather band, and a tail down his back. Front and back half each take their paint from the picture: (middle, half width, row)."""
    o = Piece(); f = lambda q: rig.mix({'Head': 1.0}, {'Chest': 1.0}, .7 * rig.ramp(10.6 - q[1], 0, 1.5) * (q[2] < -1.8))
    def shell(R, n, both=True):       # R: middle, across, deep, paint before, paint behind
        for side in (1, -1) if both else (-1,):
            U = np.linspace(-np.pi / 2, np.pi / 2, n); P, X = [], []
            for (x, y, z), rx, rz, before, behind in R:
                m, w, row = before if side > 0 else behind
                for u in U: P.append((x + np.sin(u) * rx * side, y, z + np.cos(u) * rz * side)); X.append((m + np.sin(u) * w, row, 1))
            o.add(P, [t for i in range(len(R) - 1) for j in range(n - 1) for a in [i * n + j] for t in ((a, a + n, a + n + 1), (a, a + n + 1, a + 1))], f, X)
    shell(pick([((0, 17.5, -1.0), .01, .01, (516, 12, 92), (1482, 12, 136)), ((0, 17.1, -1.05), .95, .9, (510, 42, 108), (1482, 44, 156)), ((0, 16.5, -1.15), 1.2, 1.15, (512, 82, 136), (1482, 82, 195)), ((0, 16.0, -1.0), .84, .85, (516, 54, 156), (1482, 48, 252)), ((0, 15.45, -.9), .84, .85, (516, 56, 182), (1482, 48, 314))],
        [((0, 17.5, -1.0), .01, .01, (516, 12, 92), (1482, 12, 136)), ((0, 16.5, -1.15), 1.2, 1.15, (512, 82, 136), (1482, 82, 195)), ((0, 15.45, -.9), .84, .85, (516, 56, 182), (1482, 48, 314))], [((0, 17.5, -1.0), .01, .01, (516, 12, 92), (1482, 12, 136)), ((0, 15.5, -.9), 1.1, 1.0, (512, 60, 140), (1482, 60, 210))]), pick(6, 4, 3))
    T = [((0, 15.75, -1.55), .55, .4, (1482, 36, 326)), ((.05, 15.1, -2.35), .75, .5, (1482, 46, 350)), ((0, 13.6, -2.7), 1.0, .5, (1480, 76, 420)), ((-.05, 11.6, -2.72), 1.0, .5, (1484, 74, 505)), ((.05, 10.0, -2.35), .68, .42, (1484, 44, 580)), ((.1, 8.9, -2.0), .1, .12, (1473, 6, 650))]; T = [T[i] for i in pick(range(6), (0, 2, 3, 5), (0, 2, 5))]
    shell([(c, rx, rz, b, b) for c, rx, rz, b in T], pick(5, 4, 3))
    for A in [[((-.7, 16.6, -1.2), .5, (420, 130)), ((-1.95, 15.3, -1.3), .42, (392, 215)), ((-2.75, 14.1, -1.1), .3, (345, 300)), ((-3.1, 13.05, -1.0), .03, (303, 370))], [((-1.5, 13.4, -2.3), .4, (340, 440)), ((-2.6, 11.9, -1.7), .36, (318, 490)), ((-3.3, 10.45, -1.4), .03, (283, 553))]] if LV == 0 else ():       # two locks that stick out on his right
        shell([((x, y, z), w, w * .7, (a, min(w * 40, 16), b), (a, min(w * 40, 16), b)) for (x, y, z), w, (a, b) in A], 3)
    return o.done()


def rock_beard():
    Y = [11.75, 11.0, 10.2, 9.5, 8.85]; W = [2.5, 2.52, 2.3, 1.62, .4]
    return sheet(Y, W, [2.42, 2.48, 2.45, 2.45, 2.5], [.7, .8, 1.0, 1.7, 2.35], ([FLOOR - y * PX for y in Y], [w * PX for w in W]), lambda q: rig.mix({'Head': 1.0}, {'Chest': 1.0}, .6 * rig.ramp(9.8 - q[1], 0, 1.4)), (9, 7, 5), 2.3, 1)


def buckle():
    o = Piece(); E = [(517, 830), (594, 850), (598, 965), (517, 1003), (440, 965), (444, 850)]; at = lambda a, b, z: ((a - FRONT) / PX, (FLOOR - b) / PX, z); n = len(E)
    P = [at(*e, 2.42) for e in E] + [at(517 + (a - 517) * .8, 915 + (b - 915) * .8, 2.72) for a, b in E] + [at(517, 915, 2.95)]; X = [(*e, 1) for e in E] + [(517 + (a - 517) * .8, 915 + (b - 915) * .8, 1) for a, b in E] + [(517, 915, 1)]
    o.add(P, [t for j in range(n) for k in [(j + 1) % n] for t in ((j, j + n, k), (k, j + n, k + n), (j + n, 2 * n, k + n))], rig.only('Hips'), X); return o.done()


def skulls(thorns=False):
    """Five small skulls on a string, each a low cone that stands out from his chest. thorns: with iron spikes on the straps over his shoulders."""
    o = Piece(); f = rig.only('Chest')
    for px, py, r, fr in ((430, 630, 24, 1.1), (471, 667, 26, 1.42), (527, 676, 28, 1.62), (581, 655, 26, 1.42), (620, 620, 23, 1.05)):
        n = pick(7, 5, 3); at = lambda a, b, z: (V((a - FRONT) / PX, (FLOOR - b) / PX, z)); R = [(px + r * np.sin(q), py - r * 1.15 * np.cos(q)) for q in 2 * np.pi * np.arange(n) / n]
        o.add([at(a, b, fr - .05) for a, b in R] + [at(px, py - 3, fr + .42)], [(n, (j + 1) % n, j) for j in range(n)], f, [(a, b, 1) for a, b in R] + [(px, py - 3, 1)])
    for s in (1, -1) if thorns else ():
        for foot, tip in [((2.2, 9.45, .75), (2.6, 10.2, .95)), ((2.0, 9.15, 1.2), (2.35, 9.65, 1.75)), ((1.65, 8.95, 1.45), (1.95, 9.3, 2.1)), ((2.15, 9.45, -.7), (2.5, 10.15, -.95))][:pick(4, 4, 1)]: o.spike((foot[0] * s, *foot[1:]), (tip[0] * s, *tip[1:]), .17, f, ((118, 816), (150, 806), (152, 832)))
    return o.done()


def locks():
    """Thin, stringy hair at both sides of his head. Its strands are drawn by strands(): one half of that picture for each side."""
    o = Piece(); f = rig.only('Head')
    for s in (1, -1):
        A = np.radians(pick((58, 80, 103, 126), (58, 90, 126), (62, 120))); R = pick(((14.9, 1.96), (13.6, 2.46), (12.2, 2.52), (10.6, 2.5), (9.5, 2.62), (8.5, 2.8)), ((14.9, 1.98), (13.2, 2.5), (10.6, 2.55), (8.5, 2.8)), ((14.7, 2.1), (11.5, 2.6), (8.5, 2.8))); m = len(A)
        P = [(np.sin(t) * r * s, y, .05 + np.cos(t) * r) for y, r in R for t in A]; X = [(200 + s * (20 + 170 * (t - A[0]) / (A[-1] - A[0])), 400 * (R[0][0] - y) / (R[0][0] - R[-1][0]), 1) for y, _ in R for t in A]; T = [t for i in range(len(R) - 1) for j in range(m - 1) for a in [i * m + j] for t in ((a, a + m, a + m + 1), (a, a + m + 1, a + 1))]
        o.add(P, T if s > 0 else [t[::-1] for t in T], f, X)
    return o.done()


def strands():
    rng = np.random.default_rng(5); pic, cut = Image.new('RGB', (1600, 1600), (58, 64, 62)), Image.new('L', (1600, 1600)); d, e = ImageDraw.Draw(pic), ImageDraw.Draw(cut)
    for n in range(44):
        x, top, low, w, turn, tone = rng.uniform(20, 1580), rng.uniform(0, 160) if n % 3 else rng.uniform(250, 700), rng.uniform(850, 1590), rng.uniform(26, 58), rng.uniform(0, 6), rng.uniform(.7, 1.45)
        L = [(top + (low - top) * t, x + np.sin(t * 8 + turn) * 60 * t, w * min(1, .25 + t * 4) * (1 - t ** 2.2) / 2 + 2) for t in np.linspace(0, 1, 260)]
        for g, q, k in ((d, 1, (46, 50, 50)), (d, .6, tuple(int(v * tone) for v in (96, 104, 101))), (e, 1, 255)):
            for y, c, r in L: g.ellipse((c - r * q, y - r * q, c + r * q, y + r * q), fill=k)
    return np.asarray(pic.resize((400, 400), 1)).astype(float), np.asarray(cut.resize((400, 400), 1)) / 255.


def slung():
    """The sword across his back and the bag at his hip, placed as in the front picture; the hidden part of the blade is painted like the part that shows."""
    from scipy.spatial import ConvexHull
    o = Piece()
    def part(P, f, z):       # where in the picture, how far before or behind z, and where the paint comes from (None: the same place)
        p = np.array([((a - FRONT) / PX, (FLOOR - b) / PX, z + h) for a, b, h, _ in P]); hull = ConvexHull(p); T = [list(t) if np.cross(p[t[1]] - p[t[0]], p[t[2]] - p[t[0]]) @ e[:3] > 0 else [t[0], t[2], t[1]] for t, e in zip(hull.simplices, hull.equations)]; o.add(p, T, f, [(*(q or (a, b)), 1) for a, b, _, q in P])
    f = rig.only('Chest'); A, B = np.array([744., 550]), np.array([250., 1058]); d = (B - A) / np.linalg.norm(B - A); c = np.array([-d[1], d[0]]); L = np.linalg.norm(B - A); E = []
    for t, w in pick(((0, 27), (.8, 27)), ((0, 27), (.8, 27)), ((0, 30), (.75, 30))):
        q = np.array([318., 938]) + (np.array([280., 1018]) - (318, 938)) * t / .8; E += [(*(A + d * L * t + c * w * k), 0, tuple(q + c * 17 * k)) for k in (1, -1)] + [(*(A + d * L * t), h, tuple(q)) for h in (.13, -.13)]
    part(E + [(*B, 0, None)], f, -2.0)
    if LV < 2:
        part([(a, b, h, None) for a, b in ((690, 506), (680, 520), (796, 590), (806, 576)) for h in (.16, -.16)], f, -2.0)
        part([(a, b, h, None) for a, b in ((806, 412), (830, 424), (762, 548), (738, 532)) for h in (.17, -.17)], f, -2.0)
        part([(a, b, 0, None) for a, b in ((795, 400), (812, 396), (842, 420), (834, 432), (795, 415))] + [(817, 414, h, None) for h in (.3, -.3)], f, -2.0)
        part([(a, b, h, None) for a, b in ((712, 930), (738, 932), (756, 1000), (745, 1030), (722, 1026), (706, 985)) for h in (.55, -.55)], rig.only('Hips'), .1)
    return o.done()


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


def bones():
    """The skeleton: a hollow rib cage (it comes off like a chest), spine, hips, collar bones, arms and legs."""
    o = Piece(1.9, .3); X, Z = V(1, 0, 0), V(0, 0, 1)
    R = [(10.0, 1.3, .9, .9), (9.6, 2.05, 1.15, 1.2), (8.9, 2.42, 1.5, 1.4), (8.0, 2.5, 1.75, 1.5), (7.1, 2.5, 1.8, 1.5), (6.2, 2.4, 1.7, 1.4)]
    o.loft([((0, y, 0), X * rx, Z, f, b) for y, rx, f, b in [R[i] for i in pick(range(6), (0, 1, 3, 5), (0, 2, 5))]], pick(14, 10, 6), rig.only('Chest'), False, False)
    tube = lambda Q, n, f, top=True, low=True: o.loft([((x, y, z), X * r, Z * r * d, 1, 1) for x, y, z, r, d in Q], n, f, top, low, True)
    tube([(0, 11.2, -.75, .42, .9), (0, 8, -.85, .42, .9), (0, 5.4, -.45, .46, .9)], pick(7, 5, 3), lambda q: rig.mix(rig.torso(q), {'Head': 1.0}, rig.ramp(q[1] - 10.3, 0, .8)))
    o.loft([((0, y, 0), X * rx, Z, f, b) for y, rx, f, b in pick(((5.95, 1.5, .7, 1.0), (5.5, 2.25, 1.2, 1.2), (4.2, 1.9, 1.1, 1.1)), ((5.9, 1.6, .7, 1.0), (4.2, 2.1, 1.1, 1.1)), ((5.8, 1.8, .9, 1.0), (4.2, 2.1, 1.1, 1.1)))], pick(10, 7, 4), rig.only('Hips'), True, True, True)
    for s, k in ((1, '.L'), (-1, '.R')):
        fold = rig.arm(k); hand = lambda q, k=k, fold=fold: rig.mix(fold(q), {'Hand' + k: 1.0}, rig.ramp(5.5 - q[1], 0, .7))
        def limb(A, n, f):
            M = [V(c[0] * s, c[1], c[2]) for c, _, _ in A]; rings = []
            for i, (c, r, z) in enumerate(A): d = M[min(i + 1, len(M) - 1)] - M[max(i - 1, 0)]; d /= np.linalg.norm(d); rings.append((M[i], V(-d[1], d[0], 0) * r, Z * z, 1, 1))
            o.loft(rings, n, f, True, True, True)
        if LV < 2:
            b = len(o.p); limb([((.4, 9.55, .8), .2, .2), ((1.75, 9.9, .8), .17, .17), ((2.6, 9.85, .45), .22, .22), ((3.0, 9.72, .15), .3, .28)], pick(6, 4, 3), rig.only('Chest')); o.px[b:] = [(np.interp(abs(q[0]), (1.7, 3.1), (352, 306)), 601 - 9 * np.sign(round(q[1] - np.interp(abs(q[0]), (.4, 1.75, 2.6, 3), (9.55, 9.9, 9.85, 9.72)), 2)), 1) for q in o.p[b:]]       # all of it painted like the end that the picture shows
        A = [((2.98, 9.55, 0), .34, .36), ((3.13, 9.25, 0), .52, .5), ((3.42, 8.5, 0), .3, .3), ((3.8, 7.85, 0), .3, .3), ((4.05, 7.5, 0), .5, .44), ((4.14, 7.1, 0), .4, .38), ((4.35, 6.5, 0), .28, .28), ((4.7, 5.3, 0), .4, .3), ((4.77, 4.75, 0), .76, .42), ((4.8, 4.1, 0), .78, .38), ((4.7, 3.45, 0), .5, .2)]
        limb([A[i] for i in pick(range(11), (0, 1, 2, 4, 6, 8, 9, 10), (1, 4, 7, 9))], pick(8, 6, 4), hand)
        R = [(4.5, 1.55, .4, .4, .4), (3.2, 1.8, .44, .44, .44), (2.75, 1.8, .6, .6, .55), (2.25, 1.82, .62, .62, .55), (1.85, 1.86, .58, .42, .42), (1.25, 1.84, .58, .4, .4), (.9, 1.76, .56, .6, .6), (.55, 1.95, .86, 1.45, .8), (.25, 2.12, 1.06, 2.0, .9), (.02, 2.12, 1.06, 2.05, .9)]
        o.loft([((cx * s, y, 0), X * r, Z, f, b) for y, cx, r, f, b in [R[i] for i in pick(range(10), (0, 2, 3, 5, 6, 8, 9), (0, 3, 6, 9))]], pick(9, 7, 4), rig.leg(k), False, True, True)
    return o.done()


def skull():
    o = Piece(0, .8); R = [(15.72, .75, .97, .95), (15.25, 1.5, .97, .95), (14.5, 2.08, .97, .95), (13.5, 2.38, .97, .95), (12.4, 2.4, .97, .95), (11.55, 2.2, 1.0, .92), (10.95, 1.72, 1.22, .55), (10.2, 1.5, 1.3, .2), (9.68, .85, 1.7, -.1)]
    o.loft([((0, y, .05), V(r, 0, 0), V(0, 0, 1), r * f, r * b) for y, r, f, b in [R[i] for i in pick(range(9), (0, 2, 4, 5, 6, 8), (1, 3, 5, 8))]], pick(16, 10, 6), rig.only('Head'), True, True, False, pick(.12, .12, .15)); return o.done()


def head(round_=False, ears=True):
    o = Piece(0, .8); R = [(15.72, .75), (15.25, 1.55), (14.5, 2.1), (13.5, 2.4), (12.4, 2.42), (11.4, 2.32), (10.7, 2.1), (10.2, 1.7), (9.85, 1.05)]; f = rig.only('Head')
    o.loft([((0, y, .05), V(r, 0, 0), V(0, 0, 1), r * .97, r * .95) for y, r in [R[i] for i in pick(range(9), (0, 2, 4, 5, 7, 8), (1, 3, 6, 8))]], pick(16, 10, 6), f, True, True, False, pick(.12, .12, .15))
    for s in (1, -1) if round_ else ():
        P = [(2.15 * s, 12.55, .15), (2.68 * s, 12.9, 0), (3.0 * s, 12.45, -.15), (2.88 * s, 11.85, -.12), (2.45 * s, 11.4, 0), (2.15 * s, 11.45, .1)]; T = [(0, j + 1, j) for j in range(1, 5)]; T = T if s > 0 else [t[::-1] for t in T]
        o.add(P, T, f); o.add([(x, y, z - .3) for x, y, z in P], [t[::-1] for t in T], f)
        if LV == 0: o.add([P[j] for j in range(5)] + [(P[j][0], P[j][1], P[j][2] - .3) for j in range(5)], [t if s < 0 else t[::-1] for j in range(4) for t in ((j, j + 5, j + 6), (j, j + 6, j + 1))], f)
    for s in (1, -1) if ears and not round_ else ():       # ears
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


def boots(s, greaves=False, shin=False, knee=False):
    o = Piece(); f = rig.leg('.L' if s > 0 else '.R'); R = [(3.15 if shin else 2.9, 1.9, 1.1, 1.25, 1.08), (2.2, 1.9, 1.12, 1.28, 1.1), (1.55, 1.9, 1.05, 1.12, 1.1), (1.05, 1.95, 1.1, 1.3, 1.08), (.7, 2.0, 1.22, 1.8, 1.18), (.35, 2.06, 1.28, 2.15, 1.22), (0, 2.07, 1.3, 2.2, 1.22)]
    o.loft([((cx * s, y, 0), V(r, 0, 0), V(0, 0, 1), fr, b) for y, cx, r, fr, b in [R[i] for i in pick(range(7), (0, 2, 4, 6), (0, 4, 6))]], pick(12, 8, 5), f, False, False, True)
    if shin: return o.done()
    if knee:       # a pointed plate over the knee, two bent spikes at the outside
        E = [(372, 1064), (416, 1104), (424, 1134), (376, 1164), (326, 1132), (328, 1102)]; at = lambda a, b, z: (-(a - FRONT) / PX * s, (FLOOR - b) / PX, z); q = lambda a, b: (a if s < 0 else 2 * FRONT - a, b, 1); n = 6
        o.add([at(*e, 1.3 if j % 3 == 0 else .95) for j, e in enumerate(E)] + [at(373, 1112, 1.75)], [(j, n, (j + 1) % n) if s < 0 else ((j + 1) % n, n, j) for j in range(n)], f, [q(*e) for e in E] + [q(373, 1112)])
        for y, h in ((2.35, .75), (1.6, .55))[:pick(2, 1, 0)]: o.spike((2.85 * s, y, 0), ((2.95 + h * .5) * s, y + h * .8, 0), .22, f, ((400, 250), (385, 300), (430, 300)))
        return o.done()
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


def goblin(path):
    """As orc. His head is bare; straps, scars and string are paint on his body."""
    a, none, _ = pictures(path); k = a.shape[:2]; y, x = np.mgrid[:k[0], :k[1]]; off = abs(x - np.where(x < 1000, FRONT, BACK)); front = x < 1000; cuff = (np.asarray(Image.open(MASKS).convert('RGB').resize(k[::-1])) > 127)[..., 1]; green = (a[..., 1] > a[..., 0] + 4) & (a[..., 1] - a[..., 2] > 45)
    face = area(k, [(340, 150), (694, 150), (690, 470), (672, 500), (660, 545), (620, 582), (560, 604), (474, 604), (414, 582), (376, 545), (362, 500), (344, 470)], [(1300, 150), (1664, 150), (1660, 470), (1640, 490), (1622, 540), (1590, 556), (1374, 556), (1342, 540), (1324, 490), (1304, 470)]); ear = (y > 362) & (y < 496) & (off > 158) & (off < 232) & ~(front & (x > 742))
    guard = area(k, [(190, 714), (200, 660), (213, 630), (235, 592), (230, 562), (262, 575), (282, 512), (320, 545), (345, 528), (372, 560), (380, 632), (362, 655), (354, 690), (318, 742), (300, 716), (250, 732), (240, 705)], [(692, 528), (738, 545), (794, 602), (824, 652), (834, 695), (844, 724), (785, 748), (752, 712), (742, 760), (690, 760), (660, 722), (630, 692), (652, 662), (646, 640), (672, 560)], [(1305, 528), (1332, 560), (1348, 642), (1285, 688), (1256, 702), (1232, 748), (1205, 730), (1158, 724), (1170, 680), (1182, 640), (1206, 605), (1255, 560)], [(1655, 528), (1692, 546), (1710, 532), (1724, 568), (1772, 556), (1754, 608), (1790, 630), (1784, 655), (1806, 680), (1810, 714), (1755, 728), (1745, 742), (1712, 708), (1700, 692), (1622, 632), (1638, 580)])
    wrap = (y > 1146) & (y < 1216); low = (y >= 1216) & ~green & (a.max(2) > 75) & ~none; boot = (wrap | ((y > 1128) & (y < 1150) & ~green) | binary_closing(binary_opening(low & (y < 1246), iterations=4), iterations=3)) & (y > 1128) & (off > 46) & (off < 225); rag = area(k, [(682, 690), (745, 690), (745, 850), (694, 850)])
    skirt = area(k, [(310, 850), (345, 850), (372, 880), (420, 892), (517, 905), (634, 884), (690, 850), (722, 860), (708, 905), (714, 950), (704, 975), (735, 1060), (720, 1078), (690, 1030), (650, 1040), (612, 1085), (598, 1112), (556, 1130), (512, 1184), (468, 1138), (446, 1086), (400, 1060), (384, 1030), (344, 1050), (318, 1078), (300, 1045), (316, 975), (302, 958), (328, 905)], [(1280, 845), (1684, 845), (1690, 890), (1672, 920), (1702, 1050), (1695, 1078), (1612, 1085), (1540, 1090), (1530, 1140), (1505, 1115), (1488, 1184), (1455, 1130), (1440, 1138), (1420, 1092), (1375, 1098), (1265, 1078), (1262, 1030), (1295, 920)])
    ok = lambda g, n=5: binary_erosion(g & ~none, iterations=n); soft = lambda g: gaussian_filter((g & ~none).astype(float), 1.5); hide = guard | boot | skirt | cuff | rag
    flat = {'body': (fill(a, ok(((front & (y > 622)) | (~front & (y > 560)) | (y > 1128)) & ~binary_dilation(hide, iterations=6), 4)), None, 1 - gaussian_filter((binary_dilation(hide, iterations=4) | (front & (y < 618)) | (~front & (y < 556))).astype(float), 3)), 'head': (fill(a, ok(face | ear, 4)), None, np.ones(k)), 'skin': skin_of(a, green & ~none & (off > 205) & (y > 725) & (y < 1030) & ~cuff)}
    for n, g, more in (('cloth', skirt, False), ('bracer', cuff, False), ('feet', boot, wrap), ('shoulder', guard, y < 655)): flat[n] = fill(a, ok(g, 4)), np.maximum(soft(g), more)
    flat['collar'] = flat['bracer2'] = flat['spike'] = flat['spike2'] = fill(a, binary_erosion(~none, iterations=3)), None; return flat


def zombie(path, chin=None, more=None):
    """As goblin. Wounds, straps and the hair on his scalp are paint; the hanging locks are a piece of their own.
    chin: how low the drawn chin is, if lower than the head's; then the lower half of the face is pressed together a little. more: what else covers body and skirt, as in area()."""
    a, none, _ = pictures(path); k = a.shape[:2]; y, x = np.mgrid[:k[0], :k[1]]; off = abs(x - np.where(x < 1000, FRONT, BACK)); front = x < 1000; cuff = (np.asarray(Image.open(MASKS).convert('RGB').resize(k[::-1])) > 127)[..., 1]
    face = area(k, [(354, 340), (372, 290), (400, 235), (440, 195), (517, 180), (585, 195), (630, 235), (660, 285), (676, 340), (676, 480), (662, 540), (630, 585), (575, chin or 614), (460, chin or 614), (405, 585), (378, 540), (362, 480)], [(1318, 310), (1360, 235), (1415, 195), (1482, 180), (1550, 195), (1605, 235), (1645, 310), (1645, 480), (1630, 545), (1585, 556), (1380, 556), (1335, 545), (1320, 480)]); ear = (y > 366) & (y < 496) & (off > 158) & (off < 232) & ~(front & (x > 742))
    skirt = area(k, [(330, 850), (420, 880), (517, 905), (620, 895), (718, 850), (715, 905), (708, 960), (722, 1000), (735, 1060), (730, 1115), (700, 1075), (660, 1050), (610, 1070), (588, 1110), (560, 1130), (512, 1182), (485, 1150), (455, 1110), (450, 1080), (420, 1070), (370, 1030), (330, 1040), (312, 1075), (305, 1105), (300, 1060), (312, 990), (300, 960), (330, 930), (305, 890)], [(1280, 836), (1380, 846), (1480, 850), (1580, 846), (1685, 836), (1690, 880), (1670, 925), (1700, 950), (1690, 1000), (1702, 1060), (1700, 1115), (1650, 1085), (1600, 1060), (1560, 1065), (1540, 1100), (1515, 1130), (1488, 1180), (1440, 1130), (1425, 1085), (1370, 1065), (1330, 1060), (1285, 1080), (1268, 1110), (1265, 1060), (1275, 1000), (1265, 950), (1295, 920), (1278, 880)])
    ok = lambda g, n=5: binary_erosion(g & ~none, iterations=n); more = area(k, *more) if more else skirt & False; hide = skirt | cuff | more
    flat = {'body': (fill(a, ok(((front & (y > 622)) | (~front & (y > 560))) & ~binary_dilation(hide, iterations=6), 4)), None, 1 - gaussian_filter((binary_dilation(hide, iterations=4) | (front & (y < 618)) | (~front & (y < 556))).astype(float), 3)), 'head': (fill(a, ok(face | ear, 4)), None, np.ones(k)), 'skin': skin_of(a, ~none & (off > 205) & (y > 660) & (y < 750) & (off < 290))}
    for n, g in (('cloth', skirt), ('bracer', cuff)): flat[n] = fill(a, ok(g & ~binary_dilation(more, iterations=6), 4)), gaussian_filter((g & ~none).astype(float), 1.5)
    if chin: h = flat['head'][0].copy(); Y = np.arange(380, 640); h[380:640, 340:694] = spot(h, np.stack(np.broadcast_arrays(np.arange(340, 694)[None], (380 + (Y - 380) * (chin - 380) / 220)[:, None]), -1).reshape(-1, 2)).reshape(260, 354, 3); flat['head'] = h, *flat['head'][1:]
    flat['helmet'] = fill(a, face), None; flat['cut'] = {'helmet': strands()}; flat['collar'] = flat['spike'] = fill(a, binary_erosion(~none, iterations=3)), None; return flat


def troll(path):
    return zombie(path, 634)


def fire_giant(path):
    a, none, _ = pictures(path); k = a.shape[:2]; y, x = np.mgrid[:k[0], :k[1]]; front = x < 1000
    beard = [(352, 478), (372, 490), (386, 522), (420, 524), (475, 518), (517, 530), (560, 518), (615, 524), (650, 522), (664, 490), (684, 478), (725, 490), (725, 560), (706, 625), (672, 655), (640, 692), (604, 712), (560, 742), (517, 772), (492, 742), (455, 718), (425, 690), (385, 668), (345, 640), (322, 590), (322, 500)]; plate = [(372, 790), (420, 755), (470, 740), (517, 736), (570, 740), (620, 756), (664, 790), (674, 860), (668, 945), (620, 980), (517, 998), (420, 980), (370, 940), (360, 865)]
    down = [(1270, 180), (1700, 180), (1700, 360), (1642, 410), (1636, 490), (1690, 490), (1690, 540), (1650, 585), (1600, 612), (1545, 618), (1500, 640), (1470, 655), (1435, 640), (1390, 625), (1350, 590), (1300, 590), (1270, 530), (1275, 490), (1328, 490), (1322, 410), (1270, 360)]
    flat = zombie(path, None, [beard, plate, down, [(430, 700), (600, 700), (600, 770), (430, 770)], [(185, 690), (190, 560), (240, 510), (335, 520), (352, 660), (330, 675), (262, 726)], [(1620, 645), (1650, 520), (1750, 510), (1812, 580), (1822, 700), (1745, 722)]]); warm = gaussian_filter(a[..., 1] - a[..., 2], 2) > 11; dark = a.max(2) < 120
    def whole(g): g = binary_fill_holes(binary_closing(g, iterations=4)) & ~none; lab, _ = label(g); n = np.bincount(lab.ravel()); n[0] = 0; return np.isin(lab, np.flatnonzero(n > 1200))
    hair = whole((area(k, [(285, 155), (440, 155), (440, 235), (352, 330), (352, 400), (328, 388), (285, 360)], [(656, 155), (745, 155), (745, 360), (706, 388), (684, 400), (684, 330), (594, 240), (640, 222)], [(395, 40), (665, 40), (665, 215), (395, 215)], [(1340, 40), (1600, 40), (1600, 190), (1340, 190)]) & ~none) | (area(k, down) & (warm | (y < 555)) & ~none)); fuzz = whole(binary_opening(area(k, beard) & ~none & (warm | (y < 570) | (y < 606) & (abs(x - FRONT) < 90)), iterations=2)); soft = lambda g: gaussian_filter(g.astype(float), 1)
    guard = area(k, [(186, 650), (196, 628), (215, 598), (250, 566), (300, 540), (328, 530), (348, 600), (352, 655), (262, 722), (186, 698)], [(1628, 642), (1648, 575), (1662, 528), (1695, 540), (1750, 566), (1785, 600), (1808, 645), (1814, 700), (1742, 716), (1722, 678)])
    flat['helmet'] = fill(a, binary_erosion(hair, iterations=5)), None; flat['cut'] = {'helmet': (fill(a, binary_erosion(hair, iterations=1)), soft(hair & ~(front & (y < 222) & (x > 434) & (x < 656)))), 'collar': (fill(a, binary_erosion(fuzz, iterations=1)), soft(fuzz))}; flat['shoulder'] = fill(a, binary_erosion(guard & ~none, iterations=4)), np.maximum(soft(guard), y < 655); flat['belly'] = flat['spike2'] = flat['spike']; return flat


def stone_giant(path):
    """As goblin. Skin and steel are both grey here, so every piece of gear is outlined by hand."""
    a, none, _ = pictures(path); k = a.shape[:2]; y, x = np.mgrid[:k[0], :k[1]]; off = abs(x - np.where(x < 1000, FRONT, BACK)); front = x < 1000
    face = area(k, [(352, 340), (365, 275), (415, 215), (425, 192), (610, 192), (620, 215), (668, 275), (682, 340), (682, 480), (670, 560), (600, 620), (430, 620), (368, 560), (352, 480)], [(1315, 340), (1345, 255), (1400, 205), (1560, 205), (1620, 255), (1648, 340), (1645, 480), (1622, 545), (1345, 545), (1318, 480)]); ear = area(k, *both([(312, 400), (338, 388), (356, 400), (356, 490), (340, 486), (314, 440)], FRONT), *both([(1280, 400), (1300, 388), (1316, 400), (1318, 490), (1302, 486), (1282, 440)], BACK))
    tail = [(1375, 150), (1482, 100), (1590, 150), (1575, 250), (1560, 350), (1590, 530), (1550, 560), (1530, 610), (1470, 668), (1440, 600), (1405, 545), (1385, 420), (1420, 320), (1385, 240)]
    beard = area(k, [(345, 468), (380, 495), (402, 525), (430, 545), (452, 520), (485, 510), (517, 520), (556, 512), (588, 525), (608, 545), (635, 520), (660, 495), (688, 468), (694, 525), (688, 560), (650, 602), (600, 640), (540, 668), (517, 668), (488, 656), (440, 625), (392, 602), (358, 572), (342, 520)])
    cuff = area(k, *both([(158, 748), (208, 765), (240, 792), (286, 818), (278, 862), (248, 908), (205, 914), (126, 896), (138, 800)], FRONT), *both([(1124, 750), (1150, 752), (1166, 820), (1257, 828), (1228, 926), (1160, 922), (1096, 914)], BACK)); boot = area(k, *both([(324, 1112), (380, 1128), (470, 1126), (464, 1180), (446, 1230), (386, 1222), (328, 1216), (322, 1170)], FRONT), *both([(1291, 1116), (1432, 1120), (1430, 1180), (1420, 1234), (1298, 1226), (1296, 1170)], BACK))
    skirt = area(k, [(328, 846), (440, 850), (450, 834), (517, 829), (588, 836), (598, 852), (702, 844), (712, 940), (720, 965), (738, 1040), (735, 1066), (700, 1082), (650, 1082), (600, 1092), (517, 1122), (440, 1097), (380, 1082), (330, 1078), (298, 1062), (298, 1035), (318, 960), (328, 930)], [(1298, 838), (1482, 832), (1676, 838), (1674, 930), (1704, 1030), (1700, 1070), (1600, 1088), (1482, 1112), (1370, 1088), (1266, 1070), (1262, 1030), (1290, 930)])
    ok = lambda g, n=4: binary_erosion(g & ~none, iterations=n); hide = binary_dilation(skirt | cuff | boot | beard | area(k, tail), iterations=4); soft = lambda g: gaussian_filter((g & ~none).astype(float), 1.5); paint_ = fill(a, binary_erosion(~none, iterations=3))
    rock = np.pad(a[218:376, 440:600], ((0, 158), (0, 160), (0, 0)), 'symmetric'); rock = np.tile(rock, (k[0] // 316 + 1, k[1] // 320 + 1, 1))[:k[0], :k[1]] * .9; seen = gaussian_filter((ok(ear, 3) | (ok(face, 11) & ~binary_dilation(area(k, tail), iterations=12))).astype(float), 5)[..., None]; seen = np.maximum(seen, gaussian_filter(ok(ear, 3).astype(float), 1)[..., None])       # the sides and what the tail hides: more of the same rock
    gems = paint_.copy()
    for (sx, sy), (tx, ty) in zip(((423, 640), (468, 671), (527, 685), (586, 662), (626, 628)), ((430, 630), (471, 667), (527, 676), (581, 655), (620, 620))): gems[ty - 30:ty + 30, tx - 21:tx + 21] = paint_[sy - 30:sy + 30, sx - 21:sx + 21]       # the skulls hang where the goblin's do
    flat = {'body': (fill(a, ok(((front & (y > 622)) | (~front & (y > 560))) & ~hide)), None, 1 - gaussian_filter((hide | (front & (y < 618)) | (~front & (y < 556))).astype(float), 3)), 'head': (paint_ * seen + rock * (1 - seen), None, np.ones(k)), 'skin': skin_of(a, ~none & (off > 205) & (y > 660) & (y < 740) & (off < 290)), 'cut': {'beard': (fill(a, ok(beard, 2)), soft(beard))}}
    for n, g in (('cloth', skirt), ('bracer', cuff), ('feet', boot), ('beard', beard)): flat[n] = fill(a, ok(g)), soft(g)
    flat['feet'] = flat['feet'][0], gaussian_filter(((y > 1114) & (y < 1222)).astype(float), 1.5); flat['bracer'] = flat['bracer'][0], gaussian_filter(binary_dilation(cuff, iterations=12).astype(float), 1.5)
    flat['helmet'] = flat['belly'] = flat['spike2'] = paint_, None; flat['collar'] = flat['spike'] = gems, None; return flat


def half_giant(path):
    """As stone_giant. Of his face the picture shows only what the helmet leaves free: the rest is his plain skin, without a mouth."""
    a, none, _ = pictures(path); k = a.shape[:2]; y, x = np.mgrid[:k[0], :k[1]]; off = abs(x - np.where(x < 1000, FRONT, BACK)); front = x < 1000
    eyes = area(k, [(387, 393), (440, 390), (478, 402), (500, 427), (517, 440), (534, 427), (556, 402), (600, 390), (649, 393), (648, 440), (640, 482), (600, 500), (560, 488), (517, 470), (475, 488), (432, 500), (392, 482)])
    helm = area(k, [(470, 175), (517, 148), (565, 175), (640, 215), (672, 265), (690, 300), (690, 385), (682, 440), (682, 530), (655, 588), (600, 612), (517, 640), (434, 612), (378, 588), (350, 530), (350, 440), (345, 385), (343, 300), (360, 265), (395, 215)], [(1325, 280), (1350, 220), (1436, 175), (1482, 148), (1530, 175), (1610, 220), (1640, 280), (1648, 400), (1652, 548), (1625, 545), (1590, 518), (1482, 503), (1374, 518), (1340, 545), (1312, 535), (1316, 400)])
    cuff = area(k, *both([(160, 735), (185, 752), (224, 795), (286, 825), (272, 870), (246, 915), (192, 908), (140, 945), (126, 936), (122, 900), (106, 890), (116, 860), (100, 850), (112, 805), (145, 790)], FRONT), *both([(1130, 740), (1145, 752), (1170, 820), (1256, 830), (1240, 880), (1225, 925), (1165, 920), (1172, 945), (1098, 930), (1094, 900), (1078, 880), (1072, 840), (1085, 800), (1118, 790)], BACK))
    boot = area(k, *both([(303, 1092), (330, 1096), (372, 1060), (416, 1098), (426, 1130), (466, 1128), (470, 1300), (265, 1300), (318, 1180)], FRONT), *both([(1268, 1092), (1300, 1120), (1430, 1130), (1432, 1300), (1240, 1300), (1290, 1180)], BACK))
    skirt = area(k, [(340, 850), (440, 862), (450, 840), (517, 832), (584, 840), (594, 862), (690, 850), (698, 920), (710, 930), (738, 1062), (712, 1070), (680, 1040), (642, 1066), (600, 1045), (590, 1095), (565, 1120), (540, 1150), (512, 1178), (490, 1150), (470, 1125), (440, 1095), (430, 1045), (392, 1066), (352, 1040), (322, 1070), (296, 1062), (325, 930), (335, 920)], [(1295, 845), (1673, 845), (1672, 925), (1685, 930), (1706, 1065), (1680, 1072), (1650, 1040), (1605, 1068), (1570, 1050), (1558, 1100), (1530, 1115), (1482, 1172), (1435, 1115), (1405, 1095), (1395, 1050), (1362, 1068), (1320, 1040), (1290, 1072), (1262, 1062), (1283, 930), (1295, 920)])
    ok = lambda g, n=4: binary_erosion(g & ~none, iterations=n); hide = binary_dilation(helm | skirt | cuff | boot, iterations=5) | (front & (y < 592)) | (~front & (y < 552)); soft = lambda g: gaussian_filter(g.astype(float), 1.5); wide = lambda g, n: soft(binary_dilation(g, iterations=n)); steel = fill(a, binary_erosion(~none, iterations=4))
    skin = skin_of(a, ~none & (off > 205) & (y > 640) & (y < 740) & (off < 290)); seen = gaussian_filter(ok(eyes, 7).astype(float), 3)[..., None]; plain = skin * (1.04 - .16 * np.clip((y - 250) / 350, 0, 1) - .14 * np.clip((off - 110) / 80, 0, 1))[..., None]
    flat = {'body': (fill(a, ok(~hide)), None, 1 - gaussian_filter(hide.astype(float), 3)), 'head': (a * seen + np.clip(plain, 0, 255) * (1 - seen), None, np.ones(k)), 'skin': skin, 'cloth': (fill(a, ok(skirt)), soft(skirt)), 'bracer': (fill(a, ok(cuff, 7)), wide(cuff, 10)), 'feet': (fill(a, ok(boot)), soft(y > 1124)), 'helmet': (fill(a, ok(helm & ~binary_dilation(eyes, iterations=3), 9)), soft(binary_dilation(helm, iterations=14) & ~eyes))}
    flat['collar'] = flat['belly'] = flat['spike'] = flat['spike2'] = steel, None; return flat


def skeleton(path):
    """As zombie, with nothing added under his gear: bones are painted on from the nearest bone. Where the picture shows paper between the ribs, one looks through."""
    a, none, _ = pictures(path); k = a.shape[:2]; y, x = np.mgrid[:k[0], :k[1]]; off = abs(x - np.where(x < 1000, FRONT, BACK)); front = x < 1000; cuff = (np.asarray(Image.open(MASKS).convert('RGB').resize(k[::-1])) > 127)[..., 1]; paper = a.min(2) > 236; paper = paper & ((a.max(2) - a.min(2)) < 9)
    face = area(k, [(347, 340), (372, 255), (420, 205), (517, 178), (610, 205), (662, 255), (688, 340), (672, 480), (636, 530), (620, 575), (560, 615), (470, 615), (415, 575), (400, 530), (362, 480)], [(1310, 340), (1335, 255), (1390, 205), (1482, 178), (1575, 205), (1628, 255), (1654, 340), (1625, 480), (1560, 502), (1400, 502), (1340, 480)])
    skirt = area(k, [(330, 850), (380, 858), (430, 895), (480, 905), (560, 905), (605, 895), (650, 858), (718, 850), (715, 905), (708, 960), (730, 1000), (735, 1060), (730, 1115), (700, 1075), (660, 1050), (610, 1070), (588, 1110), (560, 1130), (512, 1182), (485, 1150), (455, 1110), (450, 1080), (420, 1070), (370, 1030), (330, 1060), (312, 1075), (305, 1105), (300, 1040), (312, 990), (300, 960), (330, 930), (305, 890)], [(1280, 846), (1380, 850), (1480, 852), (1580, 850), (1685, 846), (1690, 880), (1670, 925), (1700, 950), (1690, 1000), (1702, 1060), (1700, 1115), (1650, 1085), (1600, 1060), (1560, 1085), (1540, 1110), (1515, 1135), (1488, 1180), (1440, 1135), (1425, 1085), (1370, 1065), (1330, 1060), (1285, 1080), (1268, 1110), (1265, 1060), (1275, 1000), (1265, 950), (1295, 920), (1278, 880)])
    gone = none | paper; ok = lambda g, n: binary_erosion(g & ~gone, iterations=n); hide = binary_dilation(skirt | cuff, iterations=8); seen = ((front & (y > 618)) | (~front & (y > 505) & (off < 42)) | (~front & (y > 575))) & ~hide
    through = gone & (((off < 182) & (y > 640) & (y < 850)) | ((y > 950) & (y < 1050) & (off > 285)) | ((y > 1118) & (y < 1212) & (off > 95) & (off < 160)))
    flat = {'body': (fill(a, ok(seen, 2)), 1 - gaussian_filter(through.astype(float), .8)), 'head': (fill(a, ok(face, 5)), None)}
    for n, g in (('cloth', skirt), ('bracer', cuff)): flat[n] = fill(a, ok(g, 4)), gaussian_filter((g & ~none).astype(float), 1.5)
    flat['collar'] = flat['spike'] = flat['spike2'] = fill(a, binary_erosion(~none, iterations=3)), None; return flat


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
        for w, m in {'body-humanoid': body(), 'body-bones': bones(), 'head-skull': skull(), 'head-humanoid': head(), 'cloth-humanoid': cloth(), 'bracer-humanoid': two(bracer), 'bracer-plain': two(lambda s: bracer(s, plain=True)), 'bracer2-heavy': bracer(-1, True), 'shoulder-plate': plate(), 'shoulder-spiked': two(spiked), 'helmet-spiked': helmet(), 'collar-studded': collar(), 'feet-boots': two(boots), 'helmet-visor': helmet(True), 'shoulder-layered': two(lambda s: spiked(s, True)), 'feet-greaves': two(lambda s: boots(s, True)), 'bracer2-sword': sword(), 'helmet-horned': helmet(horns=True), 'shoulder-guard': two(lambda s: spiked(s, plain=True)), 'collar-fur': collar(True), 'feet-shin': two(lambda s: boots(s, shin=True)), 'cape-torn': cape(), 'helmet-storm': storm_helmet(), 'shoulder-pelt': pelt(), 'collar-beard': beard(), 'feet-gilded': two(lambda s: boots(s, shin=True)), 'cape-mane': mane(), 'shoulder-scrap': scrap(), 'collar-skulls': skulls(), 'collar-thorns': skulls(True), 'helmet-flames': flames(), 'collar-fire': fire_beard(), 'belly-plate': belly(), 'head-round': head(True), 'head-plain': head(ears=False), 'helmet-rock': rock_hair(), 'beard-rock': rock_beard(), 'belly-buckle': buckle(), 'helmet-arena': arena_helmet(), 'collar-medal': badge(515, 705, 57, 1.5, 2.0, 'Chest'), 'belly-badge': badge(517, 905, 69, 2.35, 2.72, 'Hips'), 'feet-knee': two(lambda s: boots(s, knee=True)), 'shoulder-iron': scrap(True), 'bracer2-slung': slung(), 'helmet-locks': locks()}.items():
            pieces[w, lv] = m if 'uv' in m else K.unwrap(m, OWN.get(w, SLOT[w.split('-')[0]]), keep='px')
        for kind in ('humanoid', 'bones'):
          u = pieces['body-' + kind, lv]; chest = (u['px'][u['idx'], 1] < .5).all(1)       # the chest comes off the body: same corners, same place on the sheet
          for w, t in (('chest-' + kind, chest), ('body-' + kind, ~chest)): v, i = np.unique(u['idx'][t], return_inverse=True); pieces[w, lv] = {**{k: q[v] for k, q in u.items() if k != 'idx'}, 'idx': i.reshape(-1, 3)}
    for k, m in pieces.items():       # the crown, the long hair and the ribs are seen from both sides: the same paint again, facing the other way
        if k[0] in ('helmet-storm', 'cape-mane', 'helmet-locks', 'helmet-flames', 'collar-fire', 'beard-rock', 'chest-bones'):
            t = m['idx'][(m['px'][m['idx'], 2] > .99).all(1) | (k[0] == 'chest-bones')]; v, i = np.unique(t, return_inverse=True); back = {q: m[q][v] for q in m if q != 'idx'}; back['n'] = -back['n']; w = np.cross(back['n'], (0, 1., 0)); back['way'] = w / np.maximum(np.linalg.norm(w, axis=1), 1e-6)[:, None]; back['p'] = back['p'] + back['n'] * .02
            pieces[k] = {**{q: np.concatenate([m[q], back[q]]) for q in back}, 'idx': np.concatenate([m['idx'], i.reshape(-1, 3)[:, ::-1] + len(m['p'])])}; twice[k] = m
    half = {k: v for k, v in pieces.items() if k[0] == 'cape-torn'}
    for k, m in half.items(): f = np.array([-1, 1, 1]); pieces[k] = {**{q: np.concatenate([v, v * f if q in ('p', 'n', 'way') else v]) for q, v in m.items() if q != 'idx'}, 'idx': np.concatenate([m['idx'], m['idx'][:, ::-1] + len(m['p'])])}
    rig.write(OUT + 'humanoid.glb', {w + '_' + lv: {**m, 'idx': m['idx'].ravel()} for (w, lv), m in pieces.items()}); json.dump(LOOKS, open(OUT + 'looks.json', 'w'), indent=1); json.dump(WARDROBE, open(OUT + 'wardrobe.json', 'w'), indent=1)
    for n, L in LOOKS.items(): print(n, '/'.join(str(sum(len(pieces[w, lv]['idx']) for w in L)) for lv in K.SIZE))
    paint(name, {**pieces, **half, **twice}, {'orc': orc, 'hobgoblin': hobgoblin, 'frost_giant': frost_giant, 'storm_giant': storm_giant, 'goblin': goblin, 'zombie': zombie, 'skeleton': skeleton, 'troll': troll, 'fire_giant': fire_giant, 'stone_giant': stone_giant, 'half_giant': half_giant}.get(name, layers)(*sys.argv[2:]))
