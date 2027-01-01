# The body that humanoid raiders share and its add-on pieces, painted from the owner's pictures (front and back in one picture, always in the same pose). One sheet of paint per raider, as shared.py makes for the heroes.
# The skeleton has the same bones as that of the heroes (rig.py), set for a broader body, so that all movements fit.
#   python3 tools/characters/raider.py ogre BARE_PICTURE ARMOUR_PICTURE     python3 tools/characters/raider.py orc|hobgoblin|goblin|zombie|skeleton|troll|fire_giant|stone_giant|half_giant|death_knight|death_knight_2|lich|lich_2|minotaur|skadi|medusa|frost_giant|storm_giant PICTURE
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
OWN = {'helmet-snakes': (0, 640, 640, 384), 'collar-snakes': (640, 384, 384, 320), 'belly-coil': (640, 704, 384, 192), 'helmet-hair3': (640, 384, 384, 224), 'bracer2-axe': (640, 608, 384, 96), 'belly-disc': (832, 896, 192, 128), 'helmet-horns': (640, 384, 384, 200), 'collar-mane': (640, 584, 384, 120), 'helmet-nemes': (640, 384, 384, 224), 'beard-nemes': (640, 608, 192, 96), 'feet-greave': (832, 608, 192, 96), 'bracer2-orb': (864, 704, 160, 192), 'collar-mantle2': (640, 896, 384, 128), 'bracer2-staff': (864, 704, 160, 192), 'collar-mantle': (640, 896, 384, 128), 'helmet-hair': (640, 384, 384, 224), 'helmet-hair2': (640, 384, 384, 224), 'bracer2-slab': (640, 608, 384, 96), 'beard-rock': (640, 704, 224, 192), 'collar-fire': (864, 704, 160, 320), 'helmet-storm': (640, 384, 384, 224), 'collar-beard': (640, 608, 208, 224), 'cape-mane': (848, 608, 176, 224), 'shoulder-pelt': (640, 832, 224, 192), 'feet-gilded': (864, 832, 160, 192)}       # the storm giant needs more room for beard and hair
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
         'death_knight': BASE + ['helmet-hair', 'shoulder-skull', 'belly-crest', 'feet-cop'],       # her helmet piece is hair
         'death_knight_2': BASE + ['helmet-hair2', 'shoulder-guard', 'collar-skulls', 'cape-dread', 'bracer2-slab', 'feet-cop'],       # a boss
         'medusa': ['body-snake', 'head-humanoid', 'helmet-snakes', 'collar-snakes', 'belly-coil'],       # a boss. no legs: the body ends in a snake's
         'skadi': BASE + ['helmet-hair3', 'shoulder-wolf', 'belly-disc', 'cape-white', 'bracer2-axe', 'feet-shin'],       # a boss
         'minotaur': ['body-humanoid', 'chest-humanoid', 'head-bull', 'cloth-humanoid', 'bracer-humanoid', 'helmet-horns', 'shoulder-pauldron', 'collar-mane', 'belly-tasset', 'feet-cop'],       # a boss
         'lich_2': ['body-bones', 'chest-bones', 'head-skull', 'cloth-robe', 'bracer-humanoid', 'helmet-nemes', 'beard-nemes', 'shoulder-thorns', 'collar-mantle2', 'feet-greave', 'bracer2-orb'],
         'lich': ['body-bones', 'chest-bones', 'head-skull', 'cloth-robe', 'bracer-humanoid', 'helmet-crown', 'shoulder-thorns', 'collar-mantle', 'bracer2-staff'],       # a boss with the skeleton's body
         'frost_giant': BASE + ['helmet-horned', 'shoulder-guard', 'collar-fur', 'feet-shin', 'cape-torn'],
         'storm_giant': BASE[:4] + ['bracer-plain', 'helmet-storm', 'shoulder-pelt', 'collar-beard', 'feet-gilded', 'cape-mane']}       # a boss. his collar piece is hair; the sword takes the place of a second bracer on the sheet
# What can be swapped (game/wardrobe.gd): every piece with whose sheet paints it and which set it belongs to. A bare chest goes only with its own skin.
WARDROBE = {'skins': ['ogre', 'orc', 'hobgoblin', 'goblin', 'zombie', 'skeleton', 'troll', 'fire_giant', 'stone_giant', 'half_giant'], 'shapes': {'medusa': ['body-snake', 'head-humanoid'], 'minotaur': ['body-humanoid', 'head-bull'], 'half_giant': ['body-humanoid', 'head-plain'], 'stone_giant': ['body-humanoid', 'head-round'], **{k: ['body-bones', 'head-skull'] for k in ('skeleton', 'lich', 'lich_2')}}, 'pieces': {
    'chest': [['chest-humanoid', 'ogre', 'bone', 'ogre'], ['chest-humanoid', 'orc', 'leather'], ['chest-humanoid', 'hobgoblin', 'iron'], ['chest-humanoid', 'goblin', 'rust', 'goblin'], ['chest-humanoid', 'zombie', 'grave', 'zombie'], ['chest-bones', 'skeleton', 'grave', 'skeleton'], ['chest-humanoid', 'troll', 'bone', 'troll'], ['chest-humanoid', 'fire_giant', 'ember', 'fire_giant'], ['chest-humanoid', 'stone_giant', 'stone', 'stone_giant'], ['chest-humanoid', 'half_giant', 'arena', 'half_giant']],
    'cloth': [['cloth-humanoid', 'ogre', 'bone'], ['cloth-humanoid', 'orc', 'leather'], ['cloth-humanoid', 'hobgoblin', 'iron'], ['cloth-humanoid', 'goblin', 'rust'], ['cloth-humanoid', 'zombie', 'grave'], ['cloth-humanoid', 'skeleton', 'grave'], ['cloth-humanoid', 'troll', 'bone'], ['cloth-humanoid', 'fire_giant', 'ember', 'fire_giant'], ['cloth-humanoid', 'stone_giant', 'stone'], ['cloth-humanoid', 'half_giant', 'arena']],
    'bracer': [['bracer-humanoid', 'ogre', 'bone'], ['bracer-humanoid', 'orc', 'leather'], ['bracer-humanoid', 'hobgoblin', 'iron'], ['bracer-humanoid', 'goblin', 'rust'], ['bracer-humanoid', 'zombie', 'grave'], ['bracer-humanoid', 'skeleton', 'grave'], ['bracer-humanoid', 'troll', 'bone'], ['bracer-humanoid', 'fire_giant', 'ember'], ['bracer-plain', 'stone_giant', 'stone'], ['bracer-humanoid', 'half_giant', 'arena']],
    'heavy_bracer': [['bracer2-heavy', 'ogre', 'bone']],
    'helmet': [['helmet-spiked', 'orc', 'leather'], ['helmet-visor', 'hobgoblin', 'iron'], ['helmet-flames', 'fire_giant', 'ember', 'fire_giant'], ['helmet-rock', 'stone_giant', 'stone', 'stone_giant'], ['helmet-arena', 'half_giant', 'arena'], ['helmet-arena', 'half_giant', 'arena', 'half_giant']], 'beard': [['beard-rock', 'stone_giant', 'stone', 'stone_giant']], 'belly': [['belly-plate', 'fire_giant', 'ember'], ['belly-badge', 'half_giant', 'arena']],
    'shoulder': [['shoulder-plate', 'ogre', 'bone'], ['shoulder-spiked', 'orc', 'leather'], ['shoulder-layered', 'hobgoblin', 'iron'], ['shoulder-scrap', 'goblin', 'rust'], ['shoulder-iron', 'fire_giant', 'ember']],
    'collar': [['collar-studded', 'orc', 'leather'], ['collar-skulls', 'goblin', 'rust'], ['collar-skulls', 'zombie', 'grave'], ['collar-skulls', 'skeleton', 'grave'], ['collar-thorns', 'troll', 'bone'], ['collar-fire', 'fire_giant', 'ember', 'fire_giant'], ['collar-skulls', 'stone_giant', 'stone'], ['collar-medal', 'half_giant', 'arena']], 'hair': [['collar-studded', 'hobgoblin', 'iron']],
    'feet': [['feet-boots', 'orc', 'leather'], ['feet-greaves', 'hobgoblin', 'iron'], ['feet-shin', 'goblin', 'rust'], ['feet-shin', 'stone_giant', 'stone'], ['feet-knee', 'half_giant', 'arena']], 'hand': [['bracer2-sword', 'hobgoblin', 'iron'], ['bracer2-slung', 'goblin', 'rust']]}}
for who in ('frost_giant', 'storm_giant', 'death_knight', 'death_knight_2', 'lich', 'lich_2', 'minotaur', 'skadi', 'medusa'):       # a boss keeps his gear to himself
    for w in LOOKS[who][2:] if who == 'medusa' else (['chest-humanoid', 'cloth-humanoid'] + LOOKS[who][4:]) if who not in ('lich', 'lich_2') else ['chest-bones'] + LOOKS[who][3:]: WARDROBE['pieces'].setdefault(w.split('-')[0], []).append([w, who, who.split('_')[0], who])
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


def side_hair(o, s, px, rows, out, low=0):
    """Hair at one side, bent round the head: from the front picture, past the ear, its loose tips lie on the hair of the back. No edge stands off, so there is no join to see. low: the head counts as no narrower than this."""
    def place(x, y):
        r = max(low, np.interp(-y, [-15.72, -15.25, -14.5, -13.5, -12.4, -11.4, -10.7, -8], [.75, 1.55, 2.1, 2.4, 2.42, 2.4, 2.45, 2.75])) + .14; x = min(x, .78 * r + 1.25 * r); t = np.arcsin(x / r) if x < .78 * r else np.arcsin(.78) + (x - .78 * r) / r; return V(s * r * np.sin(t), y, .05 + r * np.cos(t) * .97), x
    Q = [(*place(x, y), y) for y in rows for x in out]; n = len(out); T = [t for i in range(len(rows) - 1) for j in range(n - 1) for a in [i * n + j] for t in ((a, a + n + 1, a + 1), (a, a + n, a + n + 1))]
    o.add([q for q, _, _ in Q], T if s > 0 else [t[::-1] for t in T], lambda q: rig.mix({'Head': 1.0}, {'Chest': 1.0}, .8 * rig.ramp(10.6 - q[1], 0, 1.6)), [px(s * x, y) for _, x, y in Q]); return lambda x, y: place(x, y)[0]


def flames():
    """Hair of fire: flames at both sides, a knot on top, and all that falls down the back. The hair close to the head is paint."""
    o = Piece(); f = rig.only('Head'); at = lambda x, y: (FRONT + x * PX, FLOOR - y * PX, 1)
    for s in (1, -1) if LV < 2 else (): side_hair(o, s, at, pick((16.3 if s < 0 else 15.75, 15, 13.8, 12.6, 11.4), (16 if s < 0 else 15.75, 13.8, 11.4)), pick((1.2, 1.6, 2, 2.6, 3.3), (1.2, 2, 3.3)), 1.9)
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


def long_hair(pic=([212, 290, 385, 470, 530, 600], [100, 150, 160, 165, 170, 178])):
    """Long loose hair: a sheet down the back, a lock over the chest at both sides, and cards for what flies loose. The hair close to the head is paint."""
    o = Piece(); f = rig.only('Head'); low = lambda q: rig.mix({'Head': 1.0}, {'Chest': 1.0}, rig.ramp(10.8 - q[1], 0, 1.6)); px = lambda x, y: (FRONT + x * PX, FLOOR - y * PX, 1)
    def grid(X, Y, Z, skin):       # across from his right to his left, from the top down
        n = len(X); o.add([(x, y, z) for y, row in zip(Y, Z) for x, z in zip(X, row)], [t for i in range(len(Y) - 1) for j in range(n - 1) for a in [i * n + j] for t in ((a, a + n + 1, a + 1), (a, a + n, a + n + 1))], skin, [px(x, y) for y in Y for x in X])
    for s in (1, -1):
        k = [1.45, 2.0, 2.5]; Z = [[1.95, 1.45, .4], [2.14, 1.72, .9], [2.1, 1.75, 1.0], [2.12, 1.95, 1.4], [2.1, 2.0, 1.7]]; R = pick(range(5), (0, 1, 3, 4), (0, 1, 4)); 
        if LV < 2:
            at = side_hair(o, s, px, pick((15.6, 14.8, 13.7, 12.4, 11.2), (15.5, 13.6, 11.2)), pick((1.0, 1.45, 2.0, 2.5, 3.1, 3.75), (1.0, 2.0, 2.6, 3.75))); R = R[1:]; n = len(k); top = [at(x, 11.2) for x in k]; rest = [V(s * x, (12.0, 11.2, 10.3, 9.2, 7.9)[i], Z[i][j]) for i in R if i > 1 for j, x in enumerate(k)]; Yk = [11.2] + [(12.0, 11.2, 10.3, 9.2, 7.9)[i] for i in R if i > 1]
            T = [t for i in range(len(Yk) - 1) for j in range(n - 1) for a in [i * n + j] for t in ((a, a + n + 1, a + 1), (a, a + n, a + n + 1))]; o.add(top + rest, T if s > 0 else [t[::-1] for t in T], low, [px(s * x, y) for y in Yk for x in k])
        else: grid([s * x for x in k][::s], [(12.0, 11.2, 10.3, 9.2, 7.9)[i] for i in R], [Z[i][::s] for i in R], low); continue
        side_hair(o, s, px, pick((11.2, 10.2, 9.2, 8.1), (11.2, 8.1)), pick((2.5, 3.2, 4.1, 5.3), (2.5, 3.8, 5.3)))
    if LV < 2: grid([-1.0, 1.9], [16.25, 15.1], [[.2, .2], [1.2, .9]], f)
    Y = [15.3, 14.2, 12.8, 11.4, 10.2, 8.7]; W = [1.4, 2.05, 2.35, 2.5, 2.7, 2.75]
    m = sheet(Y, W, [1.55, 2.25, 2.55, 2.6, 2.5, 2.35], [.3, .2, .1, .1, .5, 1.1], pic, low, (11, 7, 4), 4, -1); p = o.done()
    return {k: np.concatenate([p[k], m[k] + (len(p['p']) if k == 'idx' else 0)]) for k in p}


def skull_guard(s):
    """A steel skull over each shoulder, a blade that stands up beside the neck, and a small round plate in front."""
    o = Piece(2.9, .25); f = rig.shoulder('.L' if s > 0 else '.R', .75); c = V(3.05 * s, 8.95, 0); ax = V(.42 * s, .907, 0); z = V(0, 0, 1); u = V(ax[1], -ax[0], 0)
    o.loft([(c + ax * 1.7 * np.cos(np.radians(g)), u * r, z * r, 1, 1) for g, r in [(g, (1.7 + (.25 if g > 100 else 0)) * np.sin(np.radians(g))) for g in pick((20, 45, 70, 95, 120), (30, 75, 120), (35, 118))]], pick(14, 9, 6), f, True, False)
    q = lambda a, b: (a if s < 0 else 2 * FRONT - a, b, 1)
    if LV < 2:
        B = [(1.95, 8.6), (1.95, 9.75), (2.3, 10.75), (2.75, 9.9), (2.6, 8.6)]; X = [q(366, 640), q(366, 600), q(352, 545), q(340, 590), q(345, 640)]; T = [(0, 1, 2), (0, 2, 3), (0, 3, 4)]
        for d in (.95, -.95):
            P = [(x * s, y, (d + (.35 if j == 3 else 0) * np.sign(d)) * (.25 if j == 2 else 1)) for j, (x, y) in enumerate(B)]; o.add(P, [t[::1 if (s < 0) == (d > 0) else -1] for t in T], f, X)
    n = pick(8, 5, 0)
    if n: R = [(365 + 27 * np.sin(a), 668 - 27 * np.cos(a)) for a in 2 * np.pi * np.arange(n) / n]; at = lambda a, b, d: (-(a - FRONT) / PX * s, (FLOOR - b) / PX, d); o.add([at(a, b, 1.75) for a, b in R] + [at(365, 668, 2.12)], [((j + 1) % n, j, n) if s < 0 else (j, (j + 1) % n, n) for j in range(n)], f, [q(a, b) for a, b in R] + [q(365, 668)])
    return o.done()


def tube(o, M, R, n, f, up, px):
    """A tube along points, painted by px(point, its middle, how far along); its rings stand across the line and along up."""
    M = [V(*m) for m in M]; rings, far = [], [0.]
    for i, (m, q) in enumerate(zip(M, R)): d = M[min(i + 1, len(M) - 1)] - M[max(i - 1, 0)]; u = np.cross(up, d); u /= np.linalg.norm(u); rings.append((m, u * q, up * q, 1, 1)); far.append(far[-1] + np.linalg.norm(M[min(i + 1, len(M) - 1)] - m))
    b = len(o.p); o.loft(rings, n, f); o.px[b:] = [px(q, M[j], far[j]) for q, j in zip(o.p[b:], [i for i in range(len(M)) for _ in range(n)] + [0, len(M) - 1])]


def snakes():
    """The snakes on her head: tubes along the drawn ones (middle and half width in the picture, root to snout), leaning forward and back by turns."""
    o = Piece(); f = rig.only('Head'); S = [([(470, 240, 17), (405, 226, 18), (386, 190, 17), (420, 152, 17), (435, 118, 18), (402, 94, 20), (376, 105, 27), (343, 98, 8)], .5, 1.3), ([(375, 275, 17), (317, 285, 18), (299, 250, 17), (312, 212, 17), (285, 186, 17), (246, 192, 21), (215, 190, 8)], .2, -.5), ([(315, 410, 16), (257, 412, 18), (243, 375, 17), (258, 335, 17), (228, 310, 17), (186, 325, 25), (152, 318, 8)], .5, 1.3), ([(335, 440, 14), (280, 466, 16), (235, 463, 16), (192, 478, 24), (153, 474, 8)], -.2, -.9),
        ([(618, 240, 18), (640, 190, 19), (606, 145, 18), (580, 100, 18), (598, 66, 19), (632, 74, 25), (659, 62, 8)], .2, -.4), ([(600, 268, 17), (680, 262, 18), (717, 215, 17), (692, 165, 17), (722, 136, 17), (757, 147, 23), (791, 138, 7)], .6, 1.5), ([(690, 332, 17), (750, 360, 18), (789, 335, 17), (776, 290, 17), (784, 245, 18), (828, 240, 24), (872, 230, 8)], .4, -.3), ([(705, 450, 14), (768, 449, 15), (806, 415, 15), (848, 412, 25), (887, 398, 7)], .1, 1.0),
        ([(530, 205, 14), (487, 185, 13), (492, 142, 13), (541, 144, 6)], -.8, -1.9), ([(335, 480, 18), (240, 545, 18), (150, 595, 17), (125, 640, 15), (148, 690, 10), (114, 716, 3)], -1.0, -1.9), ([(705, 490, 18), (780, 520, 17), (816, 575, 15), (826, 625, 11), (856, 622, 4)], -1.0, -1.8)]
    for L, a, b in S if LV < 2 else S[:3] + S[4:8]:
        I = range(len(L)) if LV == 0 else sorted({0, *range(1, len(L) - 1, 2), len(L) - 1}) if LV == 1 else (0, len(L) // 2, len(L) - 1); m = len(L) - 1
        tube(o, [((L[i][0] - FRONT) / PX, (FLOOR - L[i][1]) / PX, a + (b - a) * (i / m) ** 1.3) for i in I], [L[i][2] / PX * (.95 if LV < 2 else 1.3) for i in I], pick(6, 4, 3), f, V(0, 0, 1), lambda q, c, t: (FRONT + (c[0] + (q[0] - c[0]) * .82) * PX, FLOOR - (c[1] + (q[1] - c[1]) * .82) * PX, 1))
    return o.done()


def snake_hair():
    """The snakes that hang down her back, cut out of a sheet, and a thin plait at both sides of her face."""
    low = lambda q: rig.mix({'Head': 1.0}, {'Chest': 1.0}, rig.ramp(10.8 - q[1], 0, 1.6)); o = Piece(); Y = [15.75, 14.3, 12.6, 11.0, 9.4, 7.9, 6.5]; W = [1.5, 2.5, 2.72, 2.75, 2.9, 2.7, 2.1]; m = sheet(Y, W, [1.5, 2.4, 2.65, 2.65, 2.5, 2.35, 2.2], [.3, .1, 0, .1, .4, 1.0, 1.4], ([FLOOR - y * PX for y in Y], [w * PX for w in W]), low, (11, 7, 5), 3.5, -1)
    for s in (1, -1): P = [(x * s, y, z) for y, z in ((11.6, 1.4), (10.1, 1.5), (8.2, 1.62)) for x in (2.32, 1.72)]; o.add(P, [t if s > 0 else t[::-1] for i in (0, 2) for t in ((i, i + 1, i + 3), (i, i + 3, i + 2))], low, [(FRONT + x * PX, FLOOR - y * PX, 1) for x, y, _ in P])
    p = o.done(); return {k: np.concatenate([p[k], m[k] + (len(p['p']) if k == 'idx' else 0)]) for k in p}


def coil():
    """Her tail: once round the body, its end curled behind her."""
    o = Piece(); f = rig.only('Hips'); up = V(0, 1, 0); tri = lambda t: 820 + 55 * (1 - 4 * abs((t / 4.2) % 1 - .5)); px = lambda q, c, t: (tri(t), 1168 - 72 * np.clip((q[1] - c[1]) / 1.4, -1, 1), 1)
    A = [(.6, 1.0, 1.2, 1.1), (2.6, 1.2, 1.5, 1.3), (4.0, 1.42, .2, 1.45), (3.9, 1.45, -1.8, 1.45), (2.2, 1.45, -3.1, 1.4), (-.2, 1.4, -3.4, 1.35), (-2.6, 1.4, -2.9, 1.38), (-4.1, 1.42, -1.3, 1.42), (-3.6, 1.25, .6, 1.3), (-1.0, .8, .75, .8)]; A = [A[i] for i in pick(range(10), (0, 2, 3, 5, 7, 9), (0, 2, 5, 7, 9))]; tube(o, [q[:3] for q in A], [q[3] for q in A], pick(10, 7, 5), f, up, px)
    B = [(1.4, 1.5, -3.9, 1.0), (-.6, 1.45, -4.6, 1.0), (-2.3, 1.0, -5.0, .8), (-3.2, .6, -5.3, .55), (-2.9, .35, -5.9, .33), (-1.7, .1, -6.1, .05)]; B = [B[i] for i in pick(range(6), (0, 1, 3, 5), (0, 2, 5))]; tube(o, [q[:3] for q in B], [q[3] for q in B], pick(8, 5, 3), f, up, px); return o.done()


def wolf():
    """Fur on both shoulders: a plate of bone with thorns on the right one, a wolf's head on the left one."""
    o = Piece(); X, Y, Z = V(1, 0, 0), V(0, 1, 0), V(0, 0, 1); dome = lambda s, G, q, top: ([(V(3.05 * s, 8.95, 0) + V(.45 * s, .893, 0) * q * np.cos(np.radians(g)), V(.893, -.45 * s, 0) * q * np.sin(np.radians(g)), Z * q * np.sin(np.radians(g)), 1, 1) for g in G], pick(12, 8, 5), rig.shoulder('.L' if s > 0 else '.R', .75), top, False)
    fur = lambda b: [(1226 + 24 * (abs(q[0]) - 3.05) + 10 * q[2], np.interp(q[1], (7.6, 10.7), (672, 565)), 1) for q in o.p[b:]]
    for s in (1, -1): b = len(o.p); o.loft(*dome(s, pick((20, 50, 80, 105, 130), (30, 80, 128), (35, 125)) if s > 0 else pick((80, 100, 120), (80, 120), (80, 118)), 1.8 if s > 0 else 1.72, s > 0)); o.px[b:] = fur(b)
    b = len(o.p); o.loft(*dome(-1, pick((20, 45, 70, 98), (30, 65, 98), (35, 98)), 1.95, True)); o.px[b:] = [(283 + (FRONT + q[0] * PX - 299) * .46 - (FLOOR - q[1] * PX - 640) * .33, 585 + (FLOOR - q[1] * PX - 640) * .5, 1) for q in o.p[b:]]
    for x, y, z, h in [(-.1, 1, .1, .7), (-.6, .8, .3, .75), (-1, .35, .1, .7), (-.4, .6, .8, .6), (-.8, .3, .75, .6), (-.5, .7, -.7, .7)][:pick(6, 3, 0)]: d = V(x, y, z) / np.linalg.norm((x, y, z)); c = V(-3.05, 8.95, 0); o.spike(c + d * 1.75, c + d * (1.9 + h), .26, rig.shoulder('.R', .75), ((284, 492), (276, 516), (298, 512)))
    f = rig.shoulder('.L', .75); at = lambda x, y, z: ((x - FRONT) / PX, (FLOOR - y) / PX, z); R = [(712, 606, 78, -.1, 1.15), (752, 594, 90, .1, 1.35), (795, 594, 84, .4, 1.15), (828, 615, 62, .75, .85), (860, 642, 21, 1.05, .36), (884, 646, 13, 1.25, .24)]; b = len(o.p)
    o.loft([(at(x, y, z), Y * h / PX, Z, d, d) for x, y, h, z, d in [R[i] for i in pick(range(6), (0, 1, 3, 5), (0, 2, 5))]], pick(12, 8, 5), f); o.px[b:] = [(FRONT + q[0] * PX, 600 + (FLOOR - q[1] * PX - 600) * .9, 1) for q in o.p[b:]]
    for A in (((690, 560, .5), (707, 472, .35), (748, 528, .75)), ((772, 512, .0), (808, 466, .1), (822, 535, .5))) if LV < 2 else (): P = [at(*a) for a in A]; U = [(a * .94 + 712 * .06 if a < 760 else a * .94 + 803 * .06, c * .94 + 520 * .06, 1) for a, c, _ in A]; o.add(P, [(0, 2, 1)], f, U); o.add([(x, y, z - .25) for x, y, z in P], [(0, 1, 2)], f, U)
    return o.done()


def axe():
    """Her great axe. The picture shows it on her back: here she holds it, like slab()."""
    o = Piece(); f = rig.only('Hand.R'); d = V(0, 0, 1); fa = rig.AT['Hand.R'] - rig.AT['Fore.R']; x = fa - d * (fa @ d); x /= np.linalg.norm(x); z = np.cross(x, d); c = V(-4.74, 4.35, .1); al, ac, foot = np.array([.599, -.801]), np.array([.801, .599]), np.array([1212., 1075]); at = lambda a, b, h: c + d * (a - 230) * .013 + x * b * .013 + z * h; px = lambda a, b: (*(foot + al * a + ac * b), 1)
    n = pick(6, 4, 3); R = pick((6, 30, 200, 480, 690, 715), (6, 480, 715), (6, 715)); P, X = [], []
    for a in R:
        for j in range(n): t = 2 * np.pi * j / n; P.append(at(a, 18 * np.sin(t), .2 * np.cos(t))); X.append(px(a, 13 * np.sin(t)))
    T = [t for i in range(len(R) - 1) for j in range(n) for a, b, e, g in [(i * n + j, i * n + (j + 1) % n, (i + 1) * n + (j + 1) % n, (i + 1) * n + j)] for t in ((a, b, e), (a, e, g))] + [(0, j + 1, j) for j in range(1, n - 1)] + [(len(P) - n, len(P) - n + j, len(P) - n + j + 1) for j in range(1, n - 1)]; m = np.array(P).mean(0); q = [V(*v) for v in P]
    side = lambda t: np.cross(q[t[1]] - q[t[0]], q[t[2]] - q[t[0]]) @ ((q[t[0]] + q[t[1]] + q[t[2]]) / 3 - (c + d * ((q[t[0]] + q[t[1]] + q[t[2]]) / 3 - c)[2])); body_ = [t if side(t) > 0 else t[::-1] for t in T[:-2 * (n - 2)]]; o.add(P, body_ + T[-2 * (n - 2):], f, X)
    B = [(-95, .02), (-30, .2), (40, .2), (215, .02)]; A = pick((495, 600, 700, 815), (495, 815), (495, 815))
    for g in (1, -1):
        P = [at(a, b, h * g) for a in A for b, h in B]; X = [px(a, b) for a in A for b, _ in B]; T = [t for i in range(len(A) - 1) for j in range(3) for e in [i * 4 + j] for t in ((e, e + 1, e + 5), (e, e + 5, e + 4))]; q = P; t = T[2]; o.add(P, T if (np.cross(q[t[1]] - q[t[0]], q[t[2]] - q[t[0]]) @ z) * g > 0 else [t[::-1] for t in T], f, X)
    return o.done()


def bull():
    """A bull's head: low and narrow, with a muzzle that stands out."""
    o = Piece(0, .8); f = rig.only('Head'); X, Y, Z = V(1, 0, 0), V(0, 1, 0), V(0, 0, 1); R = [(14.75, .8), (14.35, 1.5), (13.5, 1.9), (12.5, 1.96), (11.4, 2.0), (10.5, 1.85), (9.8, 1.2)]
    o.loft([((0, y, .05), X * r, Z, r * 1.02, r * 1.05) for y, r in [R[i] for i in pick(range(7), (0, 2, 4, 6), (0, 2, 4, 6))]], pick(16, 10, 6), f, True, True, False, .12); b = len(o.p)
    o.loft([((0, y, z), X * w, Y, h, d) for z, y, w, h, d in pick(((1.5, 10.9, 1.25, 1.25, 1.2), (2.35, 10.6, 1.08, .92, 1.05), (2.95, 10.45, 1.03, .85, .98), (3.2, 10.42, .85, .68, .8)), ((1.5, 10.9, 1.25, 1.25, 1.2), (2.9, 10.5, 1.05, .88, 1.0), (3.2, 10.42, .85, .68, .8)), ((1.5, 10.9, 1.25, 1.2, 1.2), (3.1, 10.45, 1.0, .8, .95)))], pick(12, 8, 5), f, False, True)
    o.px[b:] = [(FRONT + q[0] * PX * .93, FLOOR - (10.5 + (q[1] - 10.5) * .94) * PX, 1) for q in o.p[b:]]; return o.done()


def bull_horns():
    """Two great horns, the ears under them and a tuft of hair on top."""
    o = Piece(0, .8); f = rig.only('Head'); H = [(1.5, 13.5, .6), (2.5, 13.35, .64), (3.3, 13.4, .64), (3.85, 13.85, .56), (3.95, 14.5, .4), (3.65, 15.1, .2), (3.2, 15.42, .02)]
    for s in (1, -1):
        horn(o, s, [H[i] for i in pick(range(7), (0, 2, 3, 4, 6), (0, 3, 6))], (.1, .7), f, pick(9, 6, 4))
        P = [(1.75 * s, 12.5, .2), (2.7 * s, 12.72, .1), (3.55 * s, 12.15, -.15), (2.7 * s, 11.72, .1), (1.8 * s, 11.85, .2)]; T = [(0, j + 1, j) if s > 0 else (0, j, j + 1) for j in (1, 2, 3)]; o.add(P, T, f); o.add([(x, y, z - .3 * (abs(x) < 3.5)) for x, y, z in P], [t[::-1] for t in T], f)
    for x, y, z, a, b, c, q in [(.3, 14.5, .6, .7, 15.15, 1.0, .5), (-.35, 14.5, .6, -.75, 15.15, .9, .5), (.9, 14.2, .5, 1.5, 14.75, .7, .45), (-.9, 14.2, .5, -1.5, 14.75, .7, .45), (.1, 14.3, 1.1, .15, 14.2, 2.15, .5), (.4, 14.5, -.5, .6, 15.0, -1.0, .5), (-.4, 14.5, -.5, -.6, 15.0, -1.0, .5)][:pick(7, 4, 0)]: o.spike((x, y, z), (a, b, c), q, f, ((517, 300), (455, 335), (575, 335)))
    return o.done()


def bull_mane():
    """The mane under his chin and down his neck, both cut out of a sheet."""
    f = lambda q: rig.mix({'Chest': 1.0}, {'Head': 1.0}, rig.ramp(q[1] - 9.6, 0, 1.6)); part = lambda Y, W, far, edge, g: sheet(Y, W, far, edge, ([FLOOR - y * PX for y in Y], [w * PX for w in W]), f, (11, 7, 5), 2.3, g)
    a = part([12.1, 11.2, 10.3, 9.3, 8.1], [2.1, 2.5, 2.75, 2.7, 1.6], [2.15, 2.2, 2.25, 2.2, 1.95], [.1, .1, .2, .5, 1.3], 1); b = part([12.1, 11.2, 10.3, 9.5, 8.7], [2.05, 2.4, 2.7, 2.7, 1.6], [2.2, 2.3, 2.3, 2.15, 2.0], [0, .1, .3, .7, 1.4], -1)
    return {k: np.concatenate([a[k], b[k] + (len(a['p']) if k == 'idx' else 0)]) for k in a}


def pauldron():
    """One great plate over his left shoulder, with a second one under it."""
    o = Piece(3.3, .6); z = V(0, 0, 1); c = V(3.1, 9.05, 0); ax = V(.5, .866, 0); u = V(ax[1], -ax[0], 0)
    o.loft([(c + ax * 1.85 * np.cos(np.radians(g)), u * r, z * r, 1, 1) for g, r in [(g, (1.85 + (.14 if g > 92 else 0)) * np.sin(np.radians(min(g, 96)))) for g in pick((20, 45, 70, 92, 106), (30, 70, 106), (35, 104))]], pick(14, 9, 6), rig.shoulder('.L', .75), True, False)
    at = lambda q: (FRONT + q[0] * PX, FLOOR - q[1] * PX); o.px = [(738 + (at(q)[0] - 735) * .5 + (at(q)[1] - 640) * .35, 624 + (at(q)[1] - 640) * .58, 1) for q in o.p]; b = len(o.p)       # front and back are painted alike, a little inside the drawn edge
    A, B = V(3.5, 8.9, 0), V(4.0, 7.75, 0); d = (B - A) / np.linalg.norm(B - A); x = V(-d[1], d[0], 0); o.loft([(A + (B - A) * t, x * q, z * q, 1, 1) for t, q in ((0, 1.3), (1, 1.42))], pick(12, 8, 5), rig.arm('.L'), False, False, True); n = (len(o.p) - b) // 2; o.px[b:] = [(810 + 26 * np.sin(6.283 * j / n), (688, 716)[i] + 5 * np.sin(6.283 * j / n), 1) for i in (0, 1) for j in range(n)]
    if LV < 2: o.spike((2.35, 10.3, .2), (2.3, 11.1, .2), .42, rig.shoulder('.L', .75), ((708, 528), (690, 585), (735, 575)))
    return o.done()


def tasset(s):
    """Plates over the hip, flaring out."""
    o = Piece(); n = pick(8, 5, 3); G = np.radians(np.linspace(38, 146, n)); R = pick(((6.1, 3.02), (4.75, 3.3), (4.7, 3.2), (3.9, 3.38), (3.85, 3.26), (3.0, 3.45)), ((6.1, 3.02), (4.6, 3.28), (3.0, 3.45)), ((6.1, 3.02), (3.0, 3.45)))
    P = [(w * np.sin(g) * s, y - .25 * abs(np.cos(g)) * (y < 6), w * .84 * np.cos(g)) for y, w in R for g in G]; o.add(P, [t if s > 0 else t[::-1] for i in range(len(R) - 1) for j in range(n - 1) for a in [i * n + j] for t in ((a, a + n + 1, a + 1), (a, a + n, a + n + 1))], rig.skirt); return o.done()


def nemes():
    """A striped headcloth with a tall ring, two horns and a low band behind. The ring leans from the brow to the top of the head, where cap and bare skull meet."""
    f = rig.only('Head'); o = Piece(); at = lambda x, y, z, s=1: ((x - FRONT) / PX * s, (FLOOR - y) / PX, z)
    def patch(A, T, s=1, g=1):
        P = [at(*a, s) for a in A]; o.add(P, [t if (np.cross(V(*P[t[1]]) - V(*P[t[0]]), V(*P[t[2]]) - V(*P[t[0]]))[2] > 0) == (g > 0) else t[::-1] for t in T], f, [(FRONT + q[0] * PX, a[1], 1) for q, a in zip(P, A)])
    lean = lambda y: np.interp(y, (40, 375), (.35, 2.95)); patch([(x, y, lean(y)) for y in (40, 375) for x in (360, 674)], [(0, 1, 2), (1, 2, 3)])
    Y = [14.0, 13.3, 12.45]; n = pick(11, 7, 5); U = np.linspace(-1, 1, n); P, X = [], []
    for y, w in zip(Y, (2.45, 2.5, 2.5)):
        for u in U: a = u * 1.35; P.append((w * np.sin(a), y, .05 + w * 1.04 * np.cos(a))); X.append((FRONT + 165 * u, FLOOR - y * PX, 1))
    o.add(P, [t for i in range(2) for j in range(n - 1) for a in [i * n + j] for t in ((a, a + n + 1, a + 1), (a, a + n, a + n + 1))], f, X)
    for s in (1, -1):
        patch([(340, 190, .1), (308, 190, .1), (308, 290, .5), (362, 290, 1.1), (318, 385, .9), (372, 385, 1.9)], [(0, 1, 2), (0, 2, 3), (2, 3, 4), (3, 4, 5)], s)
        R = [(300, 2.3, 2.55, -1.2), (400, 2.42, 2.65, -1.35), (470, 2.5, 2.8, -1.45), (540, 2.2, 2.95, -1.3)]; P, X = [], []       # the side of the cloth, from his cheek round to behind the ear
        for i, (v, a, b, z) in enumerate(R):
            for x, d, h in ((a * .84, 1.45, (383, 372, 357, 398)[i]), (b, .2, (368, 356, 338, 350)[i]), (a * .93, z, (358, 348, 326, 322)[i])): P.append((x * s, (FLOOR - v) / PX, d)); X.append((h, v, 1))
        T = [t for i in range(3) for j in range(2) for a in [i * 3 + j] for t in ((a, a + 1, a + 4), (a, a + 4, a + 3))]; o.add(P, [t if s < 0 else t[::-1] for t in T][::1], f, X)
    Y = [15.6, 14.6, 13.8, 13.1]; b = sheet(Y, [2.83] * 4, [2.65] * 4, [0] * 4, ([FLOOR - y * PX for y in Y], [180] * 4), lambda q: f(q), (11, 7, 5), 2.4, -1, .65); a = o.done()
    return {k: np.concatenate([a[k], b[k] + (len(a['p']) if k == 'idx' else 0)]) for k in a}


def lappets():
    """The two ends of the headcloth on his chest and the plaited beard on his chin."""
    o = Piece(); at = lambda x, y, z, s=1: ((x - FRONT) / PX * s, (FLOOR - y) / PX, z); f = lambda q: rig.mix(rig.only('Chest')(q), {'Head': 1.0}, rig.ramp(q[1] - 9.3, 0, 1.2))
    for s in (1, -1):
        A = [(330, 535, .6), (405, 535, 1.5), (375, 610, 1.9), (440, 610, 2.0), (392, 745, 2.1), (442, 745, 2.15)]; P = [at(*a, s) for a in A]
        o.add(P, [t if np.cross(V(*P[t[1]]) - V(*P[t[0]]), V(*P[t[2]]) - V(*P[t[0]]))[2] > 0 else t[::-1] for t in ((0, 1, 2), (1, 2, 3), (2, 3, 4), (3, 4, 5))], f, [(a[0], a[1], 1) for a in A])
    R = [(602, .44, 1.75), (700, .33, 2.2), (736, .3, 2.3)]; n = pick(5, 4, 3); P, X = [], []
    for v, w, z in R:
        for u in np.linspace(-1, 1, n): P.append((w * np.sin(u * 1.57), (FLOOR - v) / PX, z + w * np.cos(u * 1.57))); X.append((517 + w * PX * u * .9, v, 1))
    o.add(P, [t for i in range(2) for j in range(n - 1) for a in [i * n + j] for t in ((a, a + n + 1, a + 1), (a, a + n, a + n + 1))], rig.only('Head'), X); return o.done()


def greave(s):
    """A plate round the shin with a small skull on the knee."""
    o = Piece(); n = pick(10, 7, 4); k = '.L' if s > 0 else '.R'; R = [(1066, .3, .9), (1092, .62, .84), (1150, .66, .72), (1205, .74, .74), (1222, .72, .74)]; R = [R[i] for i in pick(range(5), (0, 1, 3, 4), (0, 1, 4))]; P, X = [], []
    for v, w, d in R:
        for j in range(n):
            a = 2 * np.pi * j / n; b = np.cos(a) >= -.01; y = v if b else max(v, 1118); P.append((1.84 * s + w * np.sin(a), (FLOOR - y) / PX, .05 + d * np.cos(a))); X.append((389 - w * PX * np.sin(a) * .9 * s, v if b else max(v, 1118), 1) if b else (BACK - 117 + w * PX * np.sin(a) * .8 * s, max(v, 1118), 1))
    o.add(P, [t for i in range(len(R) - 1) for j in range(n) for a, b, c, d in [(i * n + j, i * n + (j + 1) % n, (i + 1) * n + (j + 1) % n, (i + 1) * n + j)] for t in ((a, c, b), (a, d, c))], rig.leg(k), X); return o.done()


def crown():
    """A crown cut out of two sheets: the tall spikes in front, the low band behind."""
    f = rig.only('Head'); Y = [17.55, 16.4, 15.2, 14.1, 12.55]; a = sheet(Y, [2.85] * 5, [2.75, 2.7, 2.65, 2.65, 2.65], [0] * 5, ([FLOOR - y * PX for y in Y], [197] * 5), lambda q: f(q), (13, 9, 5), 2.4, 1, .65)
    Y = [15.6, 14.6, 13.8, 13.1]; b = sheet(Y, [2.83] * 4, [2.65] * 4, [0] * 4, ([FLOOR - y * PX for y in Y], [180] * 4), lambda q: f(q), (11, 7, 5), 2.4, -1, .65)
    return {k: np.concatenate([a[k], b[k] + (len(a['p']) if k == 'idx' else 0)]) for k in a}


def thorns(s):
    """A plate over each shoulder with four long thorns, a gem in front and a short wide sleeve."""
    o = Piece(3.3, .5); k = '.L' if s > 0 else '.R'; f = rig.shoulder(k, .75); c = V(3.0 * s, 9.05, 0); ax = V(.45 * s, .893, 0); z = V(0, 0, 1); u = V(ax[1], -ax[0], 0); q = lambda a, b: (a if s < 0 else 2 * FRONT - a, b, 1); at = lambda a, b, d: ((a - FRONT) / PX * -s, (FLOOR - b) / PX, d)
    o.loft([(c + ax * 1.6 * np.cos(np.radians(g)), u * r, z * r, 1, 1) for g, r in [(g, (1.6 + (.2 if g > 92 else 0)) * np.sin(np.radians(g))) for g in pick((20, 45, 70, 92, 112), (30, 70, 110), (35, 108))]], pick(12, 8, 5), f, True, False)
    for root, tip, r, x in [((292, 545), (275, 410), .36, ((275, 420), (282, 528), (308, 520))), ((245, 575), (205, 474), .34, ((207, 486), (240, 560), (260, 548))), ((240, 610), (168, 572), .32, ((180, 578), (225, 608), (236, 588))), ((258, 655), (198, 655), .3, ((208, 655), (255, 662), (260, 642)))]:
        for d in pick((.5, -.5), (0,), (0,)): o.spike(at(*root, d * .8), at(*tip, d * 1.3), r, f, tuple(q(*e)[:2] for e in x))
    if LV < 2: E = [(362, 616), (394, 655), (362, 696), (330, 655)]; o.add([at(*e, 1.55) for e in E] + [at(362, 655, 2.05)], [(j, (j + 1) % 4, 4) if s > 0 else ((j + 1) % 4, j, 4) for j in range(4)][::1], f, [q(*e) for e in E] + [q(362, 655)])
    R = pick(((8.9, 3.25, .8, 700), (7.9, 3.65, .95, 735), (6.75, 4.05, 1.2, 800)), ((8.9, 3.25, .8, 700), (6.75, 4.05, 1.2, 800)), ((8.9, 3.25, .8, 700), (6.75, 4.05, 1.2, 800))); n = pick(9, 6, 4); P, X = [], []
    for y, x, r, v in R:
        for j in range(n): a = 2 * np.pi * j / n; P.append((x * s + r * np.sin(a) * .93, y + r * .37 * np.sin(a) * s, r * np.cos(a))); X.append(q(283 - 34 * np.sin(a), v + 12 * (j % 2)))
    o.add(P, [t for i in range(len(R) - 1) for j in range(n) for e, g, h, m in [(i * n + j, i * n + (j + 1) % n, (i + 1) * n + (j + 1) % n, (i + 1) * n + j)] for t in ((e, h, g), (e, m, h))], rig.arm(k), X); return o.done()


def mantle(points=True):
    """A high collar with a torn mantle under it, the collar's points at both sides of his face, and two long bands in front."""
    f = lambda q: rig.mix({'Chest': 1.0}, {'ClothBack' if q[2] < 0 else 'Hips': 1.0}, .8 * rig.ramp(6.6 - q[1], 0, 2.5)); o = Piece()
    for s in (1, -1):
        for A in [[(1.45, 10.0, 1.95), (1.75, 11.2, 1.75), (2.2, 9.6, 1.2), (2.85, 12.35, .7)]][:points] + [[(1.9, 8.75, 1.75), (1.75, 6.2, 2.05), (2.75, 8.75, 1.55), (2.95, 6.2, 2.0), (2.5, 3.9, 2.5), (4.0, 3.9, 2.3)]]:
            T = [(0, 2, 1), (1, 2, 3)] if len(A) == 4 else [(0, 1, 2), (2, 1, 3), (1, 4, 3), (3, 4, 5)]; P = [(x * s, y, z) for x, y, z in A]; T = [t if np.cross(V(*P[t[1]]) - V(*P[t[0]]), V(*P[t[2]]) - V(*P[t[0]]))[2] > 0 else t[::-1] for t in T]; o.add(P, T, f, [(FRONT + x * PX, FLOOR - y * PX, 1) for x, y, _ in P])
    Y = [12.3, 11.4, 10.4, 9.2, 8.0, 7.2, 5.6, 3.9]; m = sheet(Y, [2.75, 2.45, 2.35, 2.6, 2.9, 3.1, 3.6, 3.9], [3.0, 2.8, 2.4, 2.1, 2.0, 2.0, 2.1, 2.3], [.3, .3, .4, .7, 1.0, 1.3, 1.5, 1.7], ([430, 490, 560, 640, 725, 780, 890, 1015], [180, 168, 150, 155, 170, 195, 245, 262]), f, (11, 7, 5), 3, -1); p = o.done()
    return {k: np.concatenate([p[k], m[k] + (len(p['p']) if k == 'idx' else 0)]) for k in p}


def staff(orb=False):
    """His staff, upright in the right hand, as tall as in the picture. The horned skull on top is the drawn one, domed, on both sides."""
    o = Piece(); f = rig.only('Hand.R'); c = V(-4.74, 0, .55); mid = lambda v: np.interp(v, (200, 470, 640, 760, 900, 1120, 1275), (958, 925, 903, 882, 862, 832, 805)); R = [(460, .24), (560, .24), (720, .2), (900, .2), (1060, .19), (1185, .19), (1215, .28), (1272, .02)]; R = [R[i] for i in pick(range(8), (0, 2, 4, 6, 7), (0, 7))]; n = pick(6, 4, 3); P, X = [], []
    for v, q in R:
        for j in range(n): a = 2 * np.pi * j / n; P.append(c + V(q * np.sin(a), (FLOOR - v) / PX, q * np.cos(a))); X.append((mid(v) + q * 40 * np.sin(a), v, 1))
    o.add(P, [t for i in range(len(R) - 1) for j in range(n) for a, b, d, e in [(i * n + j, i * n + (j + 1) % n, (i + 1) * n + (j + 1) % n, (i + 1) * n + j)] for t in ((a, d, b), (a, e, d))], f, X); m = pick(7, 5, 3); V_ = pick((125, 210, 300, 390, 475), (125, 300, 475), (125, 475))
    if orb: mid = lambda v: np.interp(v, (200, 470, 640, 760, 900, 1120, 1275), (965, 928, 907, 886, 867, 833, 805))
    w, top = (2.0, 965) if orb else (1.68, 953); X = [(mid(b) + a - np.interp(b, (200, 470, 640, 760, 900, 1120, 1275), (958, 925, 903, 882, 862, 832, 805)), b, 1) for a, b, _ in X] if orb else X; o.px[-len(X):] = X
    for g in (1, -1):
        P, X = [], []
        for v in V_:
            for u in np.linspace(-1, 1, m): P.append(c + V(u * w, (FLOOR - v) / PX, g * (.02 + .75 * max(1 - (u / .72) ** 2, 0) ** .5 * np.interp(v, (200, 260, 400, 470), (0, 1, 1, .2))))); X.append((top + u * w * PX, v, 1))
        o.add(P, [t[::g] for i in range(len(V_) - 1) for j in range(m - 1) for a in [i * m + j] for t in ((a, a + m + 1, a + 1), (a, a + m, a + m + 1))], f, X)
    return o.done()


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


def buckle(E=((517, 830), (594, 850), (598, 965), (517, 1003), (440, 965), (444, 850)), m=(517, 915)):
    o = Piece(); at = lambda a, b, z: ((a - FRONT) / PX, (FLOOR - b) / PX, z); n = len(E)
    P = [at(*e, 2.42) for e in E] + [at(m[0] + (a - m[0]) * .8, m[1] + (b - m[1]) * .8, 2.72) for a, b in E] + [at(*m, 2.95)]; X = [(*e, 1) for e in E] + [(m[0] + (a - m[0]) * .8, m[1] + (b - m[1]) * .8, 1) for a, b in E] + [(*m, 1)]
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


def sheet(Y, wide, far, edge, pic, f, n, bend, front, arc=0):
    """A curved sheet with a cut edge, taken straight from the picture: height, half its width, how far out in the middle and at the edges, (row, half width) in the picture. arc: how much of the picture goes round the bend, so that the sides do not smear."""
    o = Piece(); rows = [Y[i] for i in pick(range(len(Y)), range(0, len(Y), 2), (0, len(Y) // 2, len(Y) - 1))]; U = np.linspace(-1, 1, pick(*n)); q = lambda v, y: np.interp(-y, [-a for a in Y], v); P, X = [], []
    for y in rows:
        for w in U: u = np.sin(w * np.pi / 2) if arc else w; c = arc * w + (1 - arc) * u; z = q(far, y) - (q(far, y) - q(edge, y)) * abs(u) ** bend; P.append((q(wide, y) * u * front, y, z * front)); X.append(((FRONT if front > 0 else BACK) + q(pic[1], y) * c, q(pic[0], y), 1))
    m = len(U); o.add(P, [t for i in range(len(rows) - 1) for j in range(m - 1) for a in [i * m + j] for t in ((a, a + m + 1, a + 1), (a, a + m, a + m + 1))], f, X); return o.done()


def beard():
    Y = [11.25, 10.3, 9.2, 7.9, 6.3, 4.8, 3.3]; W = [2.3, 3.0, 3.2, 3.15, 2.75, 2.1, 1.1]
    return sheet(Y, W, [2.55, 2.5, 2.5, 2.6, 2.75, 2.85, 2.95], [1.1, 1.3, 1.75, 1.9, 1.95, 2.3, 2.7], ([FLOOR - y * PX for y in Y], [w * PX for w in W]), lambda q: rig.mix({'Head': 1.0}, rig.mix({'Chest': 1.0}, {'ClothFront': 1.0}, .75 * rig.ramp(6.6 - q[1], 0, 3)), rig.ramp(10.3 - q[1], 0, 1.6)), (11, 7, 5), 2.2, 1)


def mane():
    """The hair down his back. From the front it is seen down to his knees, so it hangs that low: the drawn hair is stretched to it."""
    Y = [12.0, 10.8, 9.6, 8.2, 6.4, 4.4, 2.0]
    return sheet(Y, [2.35, 2.95, 3.6, 4.0, 4.1, 3.9, 3.3], [2.45, 2.62, 2.6, 2.5, 2.65, 2.85, 3.1], [1.2, 1.9, 2.05, 1.95, 1.7, 1.6, 2.0], ([440, 492, 545, 612, 700, 800, 920], [150, 168, 218, 226, 210, 190, 150]), lambda q: rig.mix({'Head': 1.0}, rig.mix({'Chest': 1.0}, {'ClothBack': 1.0}, .8 * rig.ramp(7.6 - q[1], 0, 3.5)), rig.ramp(11.2 - q[1], 0, 2)), (11, 7, 5), 2.5, -1)


def body(snake=False):
    o = Piece(1.9, .3); X, Z = V(1, 0, 0), V(0, 0, 1)
    R = [(9.95, 1.35, 1.0, 1.0), (9.45, 2.15, 1.2, 1.25), (8.75, 2.65, 1.55, 1.5), (7.7, 2.68, 1.8, 1.55), (6.8, 2.64, 2.0, 1.5), (5.9, 2.68, 2.1, 1.5), (4.9, 2.65, 1.9, 1.55), (4.0, 2.3, 1.5, 1.4)]; I = pick(range(8), (0, 2, 3, 5, 6, 7), (0, 2, 5, 7))
    if snake: R = [(9.95, 1.35, 1.0, 1.0), (9.45, 2.1, 1.2, 1.25), (8.75, 2.62, 1.5, 1.45), (7.9, 2.7, 1.95, 1.5), (6.8, 2.38, 1.75, 1.45), (5.9, 2.5, 1.75, 1.5), (4.6, 2.92, 1.95, 1.7), (3.2, 2.9, 2.05, 1.7), (1.8, 2.65, 2.15, 1.6), (.6, 2.5, 2.2, 1.5), (0, 2.1, 1.9, 1.3)]; I = pick(range(11), (0, 2, 3, 4, 6, 8, 10), (0, 3, 4, 6, 10))
    o.loft([((0, y, 0), X * rx, Z, f, b) for y, rx, f, b in [R[i] for i in I]], pick(16, 10, 6), rig.torso, False)
    for s, k in ((1, '.L'), (-1, '.R')):
        fold = rig.arm(k); hand = lambda q, k=k, fold=fold: rig.mix(fold(q), {'Hand' + k: 1.0}, rig.ramp(5.5 - q[1], 0, .7)); A = [((1.9, 9.0), .8, .8), ((2.75, 9.05), 1.0, 1.05), ((3.35, 8.45), 1.02, 1.05), ((3.68, 7.85), .9, .98), ((4.05, 7.15), .82, .86), ((4.5, 6.2), .8, .82), ((4.72, 5.35), .66, .62), ((4.76, 4.9), .76, .6), ((4.74, 4.3), .82, .62), ((4.68, 3.75), .55, .42)]
        C = [A[i] for i in pick(range(10), (0, 1, 2, 4, 6, 8, 9), (1, 4, 6, 9))]; M = [V(c[0] * s, c[1], .05) for c, _, _ in C]; rings = []
        for i, (c, r, z) in enumerate(C):
            d = M[min(i + 1, len(M) - 1)] - M[max(i - 1, 0)]; d /= np.linalg.norm(d); rings.append((M[i], V(-d[1], d[0], 0) * r, Z * z, 1, 1))
        o.loft(rings, pick(10, 7, 4), hand, True, True, True)
        if snake: continue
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


def cloth(robe=False):
    o = Piece(2.1, .4); R = [(6.15, 2.98, 2.3, 1.8), (5.5, 2.92, 2.3, 1.78), (4.6, 2.96, 2.25, 1.85), (3.6, 3.12, 2.35, 2.05), (2.5, 3.1, 2.3, 2.1), (1.35, 3.0, 2.2, 2.1)]
    if robe: R = [(6.1, 2.45, 1.9, 1.6), (5.2, 2.75, 2.1, 1.75), (4.2, 3.1, 2.3, 2.0), (3.1, 3.6, 2.5, 2.25), (1.9, 4.15, 2.75, 2.5), (.35, 4.5, 2.9, 2.7)]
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
        for y, h in ((2.35, .75), (1.6, .55))[:0 if knee == 2 else pick(2, 1, 0)]: o.spike((2.85 * s, y, 0), ((2.95 + h * .5) * s, y + h * .8, 0), .22, f, ((400, 250), (385, 300), (430, 300)))
        return o.done()
    if greaves and LV == 0: o.spike((2.85 * s, 2.45, 0), (3.3 * s, 2.95, 0), .2, f, ((517, 130), (503, 180), (531, 180)))
    if LV == 0 and not greaves:
        for x in (-.45, .45): o.spike((2.05 * s + x, .7, 1.5), (2.05 * s + x * 1.2, 1.25, 1.75), .15, f, ((517, 130), (503, 180), (531, 180)))
    return o.done()


def cape(dread=False, white=False):
    """One half of a wide, torn cloak (the other half is its mirror): down the sheet from the middle to the edge, along it from the neck to the hem. The picture shows only a strip of it, which is spread over the whole half."""
    o = Piece(); Y = [9.75, 8.2, 6.4, 4.6, 2.8, .75]; rows = [Y[i] for i in pick(range(6), (0, 1, 3, 5), (0, 2, 5))]; U = np.linspace(0, 1, pick(6, 4, 3)); f = lambda q: rig.mix({'Chest': 1.0}, {'ClothBack': 1.0}, .8 * rig.ramp(7.6 - q[1], 0, 3.5)); P, X = [], []
    for y in rows:
        w, d = np.interp(y, [.75, 4.6, 9.75], [4.5, 3.95, 2.6]), np.interp(y, [.75, 4.6, 9.75], [3.35, 2.75, 1.95]); v = (9.75 - y) / 9
        for i, u in enumerate(U):
            z = d - (d - .7) * u ** 2.3 + (.16 * np.cos(u * 11) * v if LV < 2 else 0); py = 700 + v * (378 + 105 * u ** .7); mid = 1374; edge = np.interp(py, [700, 800, 880, 1000, 1090, 1170], [1292, 1274, 1268, 1258, 1220, 1198]); P.append((w * np.sin(u * 1.35) / np.sin(1.35), y, -z))
            if dread: py = 728 + v * (372 + 85 * u); mid = np.interp(py, [728, 900, 1150], [1482, 1440, 1335]); edge = np.interp(py, [728, 800, 850, 900, 950, 1000, 1050, 1100, 1180], [1322, 1296, 1278, 1246, 1232, 1200, 1160, 1120, 1078])
            if white: mid, edge = 1490, 1645; c = mid + (edge - mid) * u; py = 748 + v * (np.interp(c, [1490, 1534, 1566, 1598, 1607, 1666], [972, 922, 900, 868, 840, 775]) - 738)       # white fur, longer than the picture's: its hem is the drawn one
            X.append((mid + (edge - mid) * u, py, 1))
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


def slab():
    """The Death Knight's broad sword, held like sword(). The picture shows its blade shortened: here it has its full length."""
    from scipy.spatial import ConvexHull
    o = Piece(); f = rig.only('Hand.R'); d = V(0, 0, 1); fa = rig.AT['Hand.R'] - rig.AT['Fore.R']; x = fa - d * (fa @ d); x /= np.linalg.norm(x); z = np.cross(x, d); c = V(-4.74, 4.35, .1); al = np.array([-.412, .911]); ac = np.array([.911, .412])
    def part(P):       # along the sword and across it from the middle of the hand, its thickness; the same two in the picture, from the guard
        p = np.array([c + d * t + x * w + z * h for t, w, h, *_ in P]); hull = ConvexHull(p); T = [list(t) if np.cross(p[t[1]] - p[t[0]], p[t[2]] - p[t[0]]) @ e[:3] > 0 else [t[0], t[2], t[1]] for t, e in zip(hull.simplices, hull.equations)]
        o.add(p, T, f, [(*(np.array([197., 1024]) + al * a + ac * b), 1) for *_, a, b in P])
    part([(t, w, h, a, b) for t, k in ((1.0, 1), (6.9, .96)) for w, h, a0, a1, b in ((-.68, 0, 32, 250, -46), (-.3, .13, 32, 255, -20), (-.3, -.13, 32, 255, -20), (.3, .13, 32, 240, 18), (.3, -.13, 32, 240, 18), (.68, 0, 32, 225, 44)) for a in [a0 if t < 2 else a1]] + [(7.6, -.66, 0, 272, -44)])
    if LV < 2:
        part([(t, w, h, a, b) for t, a in ((.72, -12), (1.08, 14)) for w, b in ((-1.0, -52), (1.0, 52)) for h in (-.2, .2)])
        part([(t, w, h, a, w * 50) for t, a in ((-1.35, -150), (.75, -95)) for w in (-.15, .15) for h in (-.15, .15)])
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


def death_knight(path):
    """As stone_giant: everything is dark steel, so every piece is outlined by hand. Where gear hides her she is dark as well: under the plates is mail."""
    a, none, _ = pictures(path); k = a.shape[:2]; y, x = np.mgrid[:k[0], :k[1]]; front = x < 1000; off = abs(x - np.where(front, FRONT, BACK))
    face = area(k, [(345, 330), (370, 260), (420, 205), (480, 184), (560, 184), (620, 200), (665, 250), (692, 320), (704, 385), (684, 410), (682, 490), (640, 545), (590, 592), (517, 612), (440, 592), (392, 545), (352, 490), (352, 410), (330, 385)], [(1330, 260), (1400, 205), (1482, 185), (1570, 195), (1640, 260), (1668, 340), (1650, 400), (1648, 490), (1640, 560), (1560, 590), (1470, 580), (1380, 560), (1318, 490), (1316, 410), (1300, 340)])
    ear = area(k, [(290, 368), (356, 412), (356, 492), (345, 486), (308, 440)], [(746, 368), (678, 412), (676, 492), (690, 484), (724, 438)], [(1255, 370), (1316, 408), (1318, 490), (1302, 480), (1272, 430)], [(1708, 370), (1654, 405), (1652, 468), (1664, 462), (1694, 424)])
    hair = area(k, [(353, 440), (392, 440), (395, 480), (415, 545), (430, 590), (420, 620), (430, 655), (428, 726), (412, 724), (396, 695), (392, 662), (375, 635), (365, 605), (358, 545)], [(682, 440), (642, 440), (642, 480), (625, 540), (602, 590), (617, 630), (607, 660), (615, 690), (632, 725), (642, 690), (642, 660), (650, 635), (660, 605), (676, 545)],
        [(311, 442), (298, 410), (245, 490), (187, 497), (180, 610), (162, 690), (205, 702), (232, 650), (257, 605), (280, 590), (335, 562), (348, 545), (348, 494), (330, 470)], [(682, 500), (715, 450), (725, 430), (750, 480), (795, 505), (790, 518), (757, 510), (770, 555), (760, 570), (730, 560), (697, 537), (682, 545)],
        [(395, 195), (338, 200), (340, 225), (385, 235), (355, 290), (262, 318), (275, 335), (330, 335), (325, 375), (350, 405), (420, 300), (440, 200)], [(600, 195), (650, 218), (694, 290), (712, 385), (680, 405), (640, 300)], [(440, 190), (515, 158), (560, 172), (580, 195), (640, 190), (660, 300), (440, 300)],
        [(1310, 200), (1482, 158), (1560, 180), (1660, 200), (1660, 225), (1640, 240), (1730, 320), (1680, 335), (1660, 400), (1652, 470), (1690, 540), (1640, 585), (1560, 604), (1470, 590), (1400, 578), (1340, 562), (1312, 540), (1318, 490), (1314, 405), (1290, 330)])
    guard = area(k, [(350, 535), (368, 600), (375, 640), (394, 668), (375, 700), (340, 700), (325, 748), (212, 738), (212, 695), (232, 675), (240, 605), (285, 568), (325, 558)], [(697, 535), (678, 600), (660, 640), (640, 668), (660, 700), (695, 705), (720, 748), (828, 738), (836, 690), (812, 668), (800, 600), (760, 568), (715, 562)], *both([(1312, 535), (1345, 580), (1356, 640), (1335, 690), (1300, 742), (1190, 735), (1168, 690), (1185, 660), (1188, 600), (1215, 572), (1288, 560)], BACK))
    cuff = area(k, *both([(160, 788), (245, 800), (285, 832), (250, 905), (215, 920), (134, 914), (145, 840)], FRONT), *both([(1130, 760), (1160, 800), (1264, 835), (1232, 932), (1190, 936), (1095, 930), (1106, 880), (1108, 812)], BACK)); boot = area(k, *both([(330, 1060), (430, 1085), (466, 1100), (470, 1300), (265, 1300), (318, 1180)], FRONT), *both([(1284, 1100), (1430, 1120), (1432, 1300), (1240, 1300), (1290, 1180)], BACK))
    skirt = area(k, [(345, 880), (420, 905), (517, 902), (610, 905), (690, 880), (712, 940), (738, 1040), (742, 1105), (705, 1075), (660, 1045), (615, 1005), (600, 1010), (597, 1095), (565, 1120), (545, 1145), (513, 1198), (490, 1150), (470, 1130), (440, 1090), (430, 1005), (390, 1045), (330, 1085), (297, 1102), (290, 1040), (318, 940)], [(1283, 858), (1400, 866), (1482, 862), (1570, 866), (1682, 858), (1680, 915), (1714, 1040), (1698, 1092), (1640, 1050), (1600, 1062), (1570, 1095), (1540, 1120), (1510, 1135), (1482, 1195), (1455, 1135), (1425, 1115), (1390, 1085), (1350, 1062), (1320, 1052), (1266, 1092), (1252, 1040), (1290, 915)])
    ok = lambda g, n=4: binary_erosion(g & ~none, iterations=n); soft = lambda g: gaussian_filter(g.astype(float), 1.2); wide = lambda g, n: soft(binary_dilation(g, iterations=n)); hide = binary_dilation(skirt | cuff | boot | guard, iterations=5) | (front & (y < 612)) | (~front & (y < 592))
    flat = {'body': (fill(a, ok(~hide)), None, 1 - gaussian_filter(hide.astype(float), 3)), 'head': (fill(a, ok(face & ~binary_dilation(ear, iterations=2), 5) | ok(ear, 3)), None, np.ones(k)), 'skin': np.array((64., 65., 76.)), 'cloth': (fill(a, ok(skirt)), soft(skirt)), 'bracer': (fill(a, ok(cuff, 6)), wide(cuff, 8)), 'shoulder': (fill(a, ok(guard, 8)), np.ones(k)), 'feet': (fill(a, ok(boot)), soft(y > 1124))}
    flat['cut'] = {'helmet': (fill(a, ok(hair, 2) & (a.max(2) < 190)), soft(hair & ~none))}; flat['helmet'] = flat['belly'] = flat['spike'] = flat['spike2'] = fill(a, binary_erosion(~none, iterations=4)), None; return flat


def death_knight_2(path):
    """As death_knight. The sword hides parts of him in front: those come from his other side. His hair is found by its light colour; at the back, skirt and body come from the front or lie under the cloak."""
    own, none, _ = pictures(path); k = own.shape[:2]; y, x = np.mgrid[:k[0], :k[1]]; front = x < 1000; lab, _ = label(own.min(2) > 238); e = np.unique(np.r_[lab[0], lab[-1], lab[:, 0], lab[:, -1]]); none = np.isin(lab, e[e > 0]); n = np.bincount(lab.ravel()); n[0] = 0; none |= np.isin(lab, np.flatnonzero(n > 120)) & (y > 735); steel = fill(own, binary_erosion(~none, iterations=3))
    a = own.copy(); blade = binary_dilation(area(k, [(140, 985), (165, 975), (200, 995), (235, 940), (262, 868), (292, 870), (290, 900), (262, 985), (250, 1000), (258, 1070), (140, 1300), (10, 1300)]), iterations=4); m = np.clip(2 * FRONT - x, 0, 1999); a[blade] = own[y, m][blade]; gone = np.where(blade, none[y, m], none)
    light = binary_closing((a.min(2) > 120) & (a.max(2) - a.min(2) < 46), iterations=3)
    face = area(k, [(345, 330), (370, 260), (420, 205), (480, 186), (560, 190), (620, 205), (665, 250), (692, 320), (704, 385), (684, 410), (684, 490), (652, 545), (610, 592), (517, 614), (425, 592), (385, 545), (352, 490), (352, 410), (330, 385)], [(1320, 270), (1390, 205), (1482, 185), (1570, 195), (1630, 260), (1655, 340), (1640, 400), (1640, 490), (1640, 640), (1330, 640), (1318, 490), (1318, 410), (1305, 340)])
    ear = area(k, [(292, 368), (356, 412), (352, 492), (340, 486), (308, 440)], [(742, 368), (680, 412), (680, 492), (692, 484), (724, 438)], [(1256, 370), (1318, 406), (1310, 470), (1290, 466), (1268, 430)], [(1706, 370), (1644, 405), (1642, 480), (1660, 476), (1694, 430)])
    hair = (area(k, [(350, 430), (400, 430), (398, 545), (410, 600), (400, 612), (404, 668), (385, 664), (350, 540)], [(690, 430), (636, 430), (640, 560), (632, 600), (640, 640), (642, 680), (660, 660), (690, 560)], [(305, 440), (200, 480), (130, 620), (160, 710), (230, 650), (235, 600), (300, 555), (348, 540), (345, 495)], [(690, 485), (735, 430), (780, 470), (860, 560), (850, 605), (800, 592), (760, 555), (690, 535)], [(430, 190), (335, 215), (345, 245), (385, 245), (355, 290), (285, 320), (300, 335), (335, 332), (325, 375), (350, 405), (430, 300)], [(600, 195), (650, 218), (690, 290), (735, 322), (700, 335), (712, 385), (690, 405), (630, 300)], [(440, 195), (480, 160), (560, 172), (620, 185), (660, 300), (440, 300)]) & (light | (y < 420)) & ~none) | (area(k, [(1310, 200), (1482, 160), (1560, 180), (1660, 230), (1640, 245), (1695, 330), (1665, 335), (1655, 395), (1642, 480), (1680, 480), (1700, 530), (1660, 545), (1645, 620), (1600, 690), (1482, 720), (1400, 690), (1330, 660), (1300, 590), (1270, 560), (1290, 490), (1318, 470), (1312, 405), (1300, 335), (1265, 325), (1300, 290)]) & (light | (y < 480)) & ~none & ~ear)
    lab, _ = label(hair); n = np.bincount(lab.ravel()); n[0] = 0; hair = np.isin(lab, np.flatnonzero(n > 150))
    paper = lambda c: binary_dilation((c.min(2) > 205) & (c.max(2) - c.min(2) < 16) & ~binary_dilation(hair | (face & (y < 620)), iterations=6) & ~((off_(x) < 135) & front & (y < 712)), iterations=2); gone = gone | paper(a)
    guard = area(k, [(345, 538), (365, 600), (395, 655), (385, 692), (300, 702), (180, 742), (205, 655), (225, 600), (280, 562)], [(692, 538), (750, 552), (805, 592), (828, 602), (850, 695), (775, 697), (705, 692), (668, 655), (665, 610)], *both([(1290, 530), (1338, 620), (1310, 692), (1175, 714), (1164, 690), (1182, 602), (1262, 562)], BACK))
    cuff = area(k, *both([(168, 738), (205, 768), (238, 815), (284, 835), (262, 905), (240, 925), (135, 922), (142, 850), (138, 790), (155, 795)], FRONT), *both([(1130, 750), (1165, 825), (1260, 830), (1240, 930), (1150, 928), (1096, 915), (1114, 850), (1118, 790)], BACK)); boot = area(k, *both([(330, 1068), (380, 1062), (430, 1095), (468, 1100), (470, 1300), (265, 1300), (318, 1180)], FRONT), *both([(1300, 1135), (1426, 1130), (1432, 1300), (1240, 1300), (1290, 1180)], BACK))
    skirt = area(k, [(345, 856), (420, 895), (517, 902), (615, 895), (695, 856), (705, 930), (742, 1062), (680, 1040), (625, 985), (602, 985), (596, 1090), (560, 1120), (540, 1150), (515, 1215), (495, 1150), (470, 1120), (442, 1080), (432, 985), (410, 985), (370, 1025), (296, 1032), (325, 930)]); turn = lambda g: np.where(front if g.ndim == 2 else front[..., None], g, np.roll(g, BACK - FRONT, 1))
    cloak = area(k, [(1320, 690), (1294, 800), (1276, 850), (1240, 905), (1228, 950), (1190, 1000), (1100, 1040), (1050, 1200), (1180, 1240), (1300, 1120), (1440, 1120), (1482, 1210), (1560, 1180), (1620, 900), (1650, 690)]) & ~gone & ~hair
    ok = lambda g, n=4: binary_erosion(g & ~gone, iterations=n); soft = lambda g: gaussian_filter(g.astype(float), 1.2); wide = lambda g, n: soft(binary_dilation(g, iterations=n)); hide = binary_dilation(skirt | cuff | boot | guard, iterations=5) | (front & (y < 614)) | (~front & ((y < 600) | (off_(x) < 200)))
    flat = {'body': (fill(a, ok(~hide & ~binary_dilation(hair & front, iterations=5))), None, 1 - gaussian_filter(hide.astype(float), 3)), 'head': (fill(a, ok(face & ~binary_dilation(ear, iterations=2), 5) | ok(ear, 3)), None, np.ones(k)), 'skin': np.array((62., 63., 74.)), 'cloth': (turn(fill(a, ok(skirt))), turn(soft(skirt))), 'bracer': (fill(a, ok(cuff, 6)), wide(cuff, 8)), 'shoulder': (fill(a, ok(guard & ~hair, 7)), np.ones(k)), 'feet': (fill(a, ok(boot)), soft(y > 1124)), 'cape': (fill(a, ok(cloak)), soft(cloak))}
    flat['cut'] = {'helmet': (fill(a, ok(hair, 1)), soft(hair))}; flat['helmet'] = flat['collar'] = flat['bracer2'] = flat['spike'] = flat['spike2'] = steel, None; return flat


def off_(x): return abs(x - np.where(x < 1000, FRONT, BACK))


def lich(path, two=False):
    """As skeleton. His left arm holds the staff in front of him, so that side is the mirror of the other; the bones under the sleeves come from the back view. two: the other lich, in the same clothes with a headcloth, greaves and an orb on his staff."""
    own, none, _ = pictures(path); k = own.shape[:2]; y, x = np.mgrid[:k[0], :k[1]]; front = x < 1000; off = off_(x); paper = (own.min(2) > 232) & (own.max(2) - own.min(2) < 10); none = none | paper
    a, gone = own.copy(), none.copy(); m = np.clip(2 * FRONT - x, 0, 1999); side = front & (x > 700) & (y > 620); a[side] = own[y, m][side]; gone[side] = none[y, m][side]; arm = front & (off > 172) & (y > 690) & (y < 800); b = np.clip(BACK + FRONT - x, 0, 1999); bare = a.copy(); bare[arm] = own[y, b][arm]; clear = np.where(arm, none[y, b], gone)
    tops = area(k, [(335, 290), (323, 245), (343, 170), (362, 136), (360, 200), (368, 240), (382, 288), (397, 290), (394, 235), (400, 180), (423, 133), (418, 200), (430, 245), (455, 278), (462, 285), (469, 220), (485, 265), (505, 240), (497, 185), (483, 155), (500, 120), (517, 64), (535, 120), (551, 155), (536, 185), (530, 240), (548, 265), (564, 220), (574, 285), (582, 278), (605, 245), (617, 200), (610, 133), (635, 180), (642, 235), (636, 290), (655, 288), (668, 240), (676, 200), (672, 136), (692, 170), (712, 245), (700, 290), (692, 372), (640, 345), (580, 345), (555, 365), (517, 407), (478, 365), (455, 345), (395, 345), (345, 372)],
        [(1305, 290), (1345, 288), (1372, 275), (1382, 230), (1400, 275), (1440, 282), (1468, 265), (1484, 203), (1500, 265), (1530, 282), (1565, 275), (1586, 228), (1598, 275), (1625, 288), (1665, 290), (1657, 368), (1630, 340), (1600, 352), (1590, 340), (1505, 325), (1484, 367), (1462, 325), (1385, 340), (1370, 352), (1340, 340), (1310, 370)])
    face = area(k, [(350, 375), (395, 350), (455, 350), (478, 370), (517, 410), (555, 370), (580, 350), (640, 350), (690, 375), (680, 470), (655, 490), (635, 560), (560, 617), (470, 617), (405, 560), (380, 490), (352, 470)], [(430, 222), (480, 186), (492, 200), (497, 240), (485, 262), (470, 215), (458, 272), (434, 244)], [(600, 222), (550, 186), (540, 200), (533, 240), (548, 262), (564, 215), (576, 272), (600, 244)], [(1330, 255), (1400, 195), (1482, 178), (1570, 195), (1634, 255), (1645, 290), (1655, 365), (1640, 450), (1600, 465), (1484, 440), (1370, 465), (1325, 450), (1310, 365), (1318, 290)])
    cuff = area(k, *both([(130, 793), (150, 815), (178, 758), (215, 790), (262, 832), (236, 908), (200, 916), (140, 913), (130, 862)], FRONT), *both([(1140, 762), (1165, 800), (1246, 820), (1230, 872), (1195, 926), (1108, 920), (1098, 862), (1106, 803)], BACK)); guard = area(k, *both([(240, 555), (330, 520), (378, 560), (385, 640), (340, 686), (300, 662), (200, 652), (225, 600)], FRONT), *both([(1215, 560), (1300, 510), (1350, 570), (1366, 650), (1325, 692), (1275, 657), (1170, 657), (1200, 600)], BACK))
    skirt = area(k, *both([(518, 878), (440, 903), (358, 862), (350, 915), (335, 960), (298, 1035), (255, 1095), (203, 1174), (262, 1142), (210, 1238), (300, 1170), (288, 1204), (345, 1165), (352, 1120), (350, 1075), (385, 1045), (425, 1060), (440, 1100), (438, 1160), (470, 1175), (470, 1218), (495, 1190), (518, 1254)], FRONT), *both([(1483, 862), (1325, 855), (1316, 915), (1280, 975), (1253, 1045), (1230, 1100), (1173, 1164), (1230, 1140), (1183, 1234), (1290, 1170), (1285, 1218), (1345, 1150), (1350, 1090), (1368, 1060), (1385, 1110), (1400, 1180), (1440, 1170), (1483, 1260)], BACK))
    bands = area(k, *both([(320, 428), (345, 465), (374, 465), (380, 520), (402, 580), (432, 612), (415, 628), (370, 560), (335, 492)], FRONT), *both([(343, 690), (387, 690), (380, 800), (352, 880), (326, 945), (302, 1002), (258, 968), (252, 900), (290, 880), (325, 820)], FRONT),
        [(1311, 460), (1330, 480), (1378, 453), (1395, 470), (1440, 462), (1484, 430), (1530, 462), (1575, 470), (1590, 453), (1640, 480), (1665, 460), (1652, 500), (1625, 560), (1640, 640), (1640, 745), (1612, 800), (1600, 770), (1562, 808), (1530, 722), (1484, 705), (1440, 716), (1402, 808), (1365, 770), (1350, 800), (1325, 745), (1325, 640), (1340, 560), (1314, 500)], *both([(1318, 690), (1348, 690), (1338, 790), (1312, 862), (1292, 900), (1272, 988), (1225, 962), (1255, 880), (1290, 780)], BACK))
    if two:
        ring = (x - 517) ** 2 + (y - 248) ** 2; hole = (ring < 107 ** 2) & ~area(k, [(475, 222), (460, 262), (462, 300), (430, 330), (430, 380), (604, 380), (604, 330), (572, 300), (574, 262), (559, 222), (562, 270), (552, 302), (537, 310), (517, 270), (497, 310), (482, 302), (472, 270)], [(517, 40), (552, 127), (517, 194), (482, 127)])
        horns = both([(340, 196), (318, 255), (314, 300), (326, 345), (352, 380), (374, 384), (366, 336), (344, 300), (336, 250)], FRONT); back = (y > 200) & ~front & (y < 372) & tops; cap = area(k, [(425, 195), (480, 180), (517, 196), (552, 180), (610, 195), (622, 300), (413, 300)]) & hole
        side = area(k, [(352, 285), (385, 300), (395, 360), (372, 385), (362, 470), (404, 512), (404, 545), (310, 545), (316, 515), (350, 385)]); tops = ((ring < 153 ** 2) & front & ~hole & (y < 413) & ~area(k, [(380, 384), (420, 368), (480, 372), (517, 413), (554, 372), (614, 368), (654, 384), (654, 420), (380, 420)])) | area(k, [(517, 40), (552, 127), (517, 194), (482, 127)], *horns, [(355, 325), (679, 325), (668, 384), (614, 366), (554, 370), (517, 413), (480, 370), (420, 366), (366, 384)]) & ~hole | back | side
        glow = front & (own[..., 2] > 120) & (own[..., 2] - own[..., 1] > 30) & side; gone = gone | binary_dilation(glow | (front & (x < 322) & (y < 570) & (own[..., 2] - own[..., 1] > 18)), iterations=3); face = area(k, [(372, 390), (420, 370), (480, 376), (517, 416), (554, 376), (614, 370), (662, 390), (668, 470), (630, 515), (625, 565), (560, 612), (474, 612), (410, 565), (404, 515), (366, 470)]) | (face & ~front) | cap
        lap = area(k, [(330, 530), (404, 530), (405, 572), (441, 605), (441, 744), (394, 736), (395, 640), (375, 590)], [(484, 606), (500, 600), (535, 600), (551, 606), (541, 700), (539, 737), (496, 737), (494, 700)]); shin = area(k, *both([(388, 1060), (360, 1092), (348, 1120), (355, 1210), (432, 1222), (432, 1120), (418, 1090)], FRONT), *both([(1330, 1115), (1400, 1115), (1402, 1232), (1318, 1232)], BACK)); skirt = (skirt & ~shin) | area(k, [(465, 950), (570, 950), (572, 1215), (545, 1225), (517, 1254), (490, 1225), (462, 1215)]); bands &= ~(front & (y < 620))
    ok = lambda g, n=4: binary_erosion(g & ~gone, iterations=n); soft = lambda g: gaussian_filter((g & ~gone).astype(float), 1.2); hide = binary_dilation(skirt | cuff | guard | bands, iterations=5); legs = (y > 1060) & (off > 82) & (off < 250) & ((y > 1185) | (off < 172)); hands = (y > 915) & (off > 275) & (off < 395) & (y < 1045); ribs = (off < 135) & (y > 632) & (y < 870) & (front | (y > 735)); seen = ((legs & ~skirt) | (hands & ~hide) | ribs | (arm & (off > 200)) | (~front & (y > 710) & (y < 790) & (off > 245) & (off < 320))) & ~clear
    sleeve = front & (y > 690) & (y < 990) & (off > 200) & (off < 275); light = (own.min(2) > 232); a[light & ~none] = np.minimum(a[light & ~none], (246, 238, 224))
    flat = {'body': (fill(bare, binary_erosion(seen, iterations=2)), 1 - gaussian_filter((gone & ~front & (off < 170) & (y > 770) & (y < 868)).astype(float), .8)), 'head': (fill(a, ok(face & ~tops & ((y > 300) | (a.mean(2) > 150) | (two & front)), 5) & ((y > 300) | ~binary_dilation(tops, iterations=9))), None), 'cloth': (fill(a, ok(skirt)), soft(skirt)), 'bracer': (fill(a, ok(cuff)), gaussian_filter(binary_dilation(cuff, iterations=8).astype(float), 1.2)), 'shoulder': (fill(a, ok(guard, 6)), None)}
    rod = area(k, [(800, 115), (1085, 115), (1075, 300), (1035, 470), (985, 470), (960, 520), (935, 640), (915, 715), (935, 720), (935, 800), (900, 810), (880, 960), (850, 1150), (838, 1210), (800, 1290), (780, 1210), (820, 1100), (850, 900), (870, 640), (895, 540), (880, 470), (838, 440), (838, 375), (875, 370), (870, 320), (838, 290)]) & ~none & ~((own[..., 2] > 170) & (own[..., 2] - own[..., 1] > 45) & ((x < 868) | (x > 1015)))
    if two: orb = (x - 964) ** 2 + (y - 250) ** 2; rod = area(k, [(822, 302), (862, 358), (905, 368), (1020, 368), (1030, 352), (1082, 342), (1062, 398), (1015, 425), (990, 440), (968, 465), (950, 490), (952, 530), (930, 640), (935, 800), (900, 810), (870, 960), (850, 1150), (838, 1210), (805, 1290), (782, 1210), (815, 1120), (850, 900), (880, 640), (900, 530), (905, 445), (880, 432), (872, 405), (842, 375)]) & ~none | (orb < 73 ** 2) | ((orb < 135 ** 2) & ((own.max(2) < 120) | (own[..., 0] - own[..., 2] > 12)))
    lab, _ = label(rod); n = np.bincount(lab.ravel()); n[0] = 0; rod = binary_dilation(n[lab] > 500, iterations=2) if two else lab == n.argmax()
    flat['cut'] = {'helmet': (fill(own, ok(tops, 2)), soft(tops)), 'collar': (fill(a, ok(bands, 2)), soft(bands)), 'bracer2': (fill(own, binary_erosion(rod, iterations=2)), gaussian_filter(rod.astype(float), 1.2))}
    flat['helmet'] = flat['collar'] = flat['bracer2'] = flat['beard'] = flat['feet'] = flat['spike'] = flat['spike2'] = fill(a, ok(~gone, 3)), None
    if two: flat['cut']['helmet'] = fill(a, ok(tops, 2)), gaussian_filter((tops & ~none).astype(float), 1.2); flat['cut']['beard'] = fill(a, ok(lap, 2)), soft(lap); flat['cut']['feet'] = fill(a, ok(shin, 3)), gaussian_filter((shin | (y > 1095) & (y < 1215)).astype(float), 1.2)
    return flat


def medusa(path):
    """Scales all over, so nothing is hidden by gear. Under the snakes, and all down her back, are plain scales, laid side by side from one clean patch."""
    a, none, _ = pictures(path); own = a.copy(); k = a.shape[:2]; y, x = np.mgrid[:k[0], :k[1]]; front = x < 1000; off = off_(x); green = (a[..., 1] - a[..., 0] > 10) & (a[..., 1] - a[..., 2] > 6); gold = a[..., 0] - a[..., 2] > 92
    plait = area(k, *both([(366, 484), (386, 484), (393, 600), (386, 704), (362, 690), (364, 600)], FRONT)); ear = area(k, *both([(284, 364), (345, 393), (384, 440), (382, 490), (330, 465), (300, 420)], FRONT), *both([(1255, 372), (1284, 392), (1274, 418)], BACK))
    arms = front & (y > 540) & (off > 168) & (y < 1050) & binary_closing(gold, iterations=2) | (~front & gold & (y > 560) & (off > 180) & (y < 1050)); trunk = front & (off < 205) & (y > 585); spine = area(k, [(1380, 600), (1580, 600), (1660, 655), (1692, 700), (1668, 760), (1648, 810), (1694, 950), (1690, 1300), (1275, 1300), (1270, 950), (1318, 810), (1297, 760), (1275, 700), (1305, 655)])
    bit = own[745:850, 1340:1450]; bit = np.clip(bit / gaussian_filter(bit, (9, 9, 0)), .5, 1.35); i = abs((y - 745) % 210 - 104.5) - .5; j = abs((x - 1340) % 220 - 109.5) - .5; a[spine] = (np.array([58., 112, 80]) * (1.12 - .5 * np.clip(off / 210, 0, 1)[..., None] ** 2) * bit[np.clip(i.astype(int), 0, 104), np.clip(j.astype(int), 0, 109)])[spine]
    lock = ~front & ~none & ~green & ~(gold & (y > 540)) & (y > 180) & (y < 835) & (off < 265) & ((own.mean(2) > 78) | (y < 560)); lab, _ = label(binary_opening(lock, iterations=2)); n = np.bincount(lab.ravel()); n[0] = 0; lock = binary_dilation(n[lab] > 900, iterations=3) & ~none
    ok = lambda g, n=4: binary_erosion(g & ~none, iterations=n); head = ((front & (off < 178) & (y > 186) & (y < 582) & ((y < 470) | (off < 124))) | (~front & (off < 185) & (y > 190) & (y < 560))) & ~binary_dilation(ear | plait, iterations=3)
    flat = {'body': (fill(a, ok(arms | trunk, 5) | binary_erosion(spine, iterations=5)), None), 'head': (fill(a, ok(head) | ok(ear, 3)), None)}
    wild = front & ~none & (y < 725) & ((off > 150) | (y < 300)) & ~binary_dilation(ear, iterations=3) & ~area(k, *both([(205, 740), (238, 620), (268, 560), (340, 542), (400, 542), (400, 740)], FRONT)); flat['cut'] = {'helmet': (fill(own, ok(wild, 2)), gaussian_filter((binary_dilation(wild, iterations=4)).astype(float), 1)), 'collar': (fill(own, ok(lock | plait, 2)), gaussian_filter((lock | plait).astype(float), 1.2))}
    flat['helmet'] = flat['collar'] = flat['belly'] = flat['spike'] = flat['spike2'] = fill(own, binary_erosion(~none, iterations=3)), None; return flat


def skadi(path):
    """As death_knight_2. The axe on her back hides one half of hair, fur and skirt: that half is the mirror of the other. The cloak seen behind her in front is a piece, not paint."""
    own, none, _ = pictures(path); k = own.shape[:2]; y, x = np.mgrid[:k[0], :k[1]]; front = x < 1000; off = off_(x); m = np.clip(2 * BACK - x, 0, 1999)
    blade = area(k, [(1587, 433), (1622, 481), (1636, 467), (1677, 494), (1669, 508), (1718, 537), (1805, 520), (1798, 586), (1757, 659), (1713, 703), (1623, 745), (1640, 698), (1666, 648), (1655, 595), (1631, 563), (1622, 577), (1579, 551), (1573, 532), (1526, 526), (1538, 476)]); pole = area(k, [(1600, 548), (1630, 568), (1257, 1085), (1235, 1096), (1180, 1052), (1188, 1035)]); hidden = binary_dilation(blade | pole, iterations=5)
    a, gone = own.copy(), none | hidden; low = ~front & (x < BACK) & (y > 690) & (off < 232); high = ~front & (x > BACK) & (y > 420) & (y <= 690)
    for g in (low, high): a[g] = own[y, m][g]; gone[g] = (none | hidden)[y, m][g]
    light = binary_closing((a.min(2) > 120) & (a.max(2) - a.min(2) < 40), iterations=3); blue = binary_opening((a[..., 2] - a[..., 0] > 14) & (a.mean(2) > 70), iterations=2)
    face = area(k, [(338, 330), (365, 255), (420, 195), (480, 176), (560, 182), (620, 205), (665, 265), (690, 330), (690, 400), (668, 430), (650, 500), (620, 545), (565, 576), (517, 582), (470, 576), (415, 545), (386, 500), (362, 430), (340, 390)], [(1322, 300), (1350, 240), (1400, 190), (1482, 178), (1565, 190), (1615, 240), (1644, 300), (1652, 390), (1650, 640), (1314, 640), (1312, 390)])
    ear = area(k, [(284, 362), (352, 400), (360, 450), (345, 472), (308, 440)], [(747, 362), (690, 398), (672, 440), (676, 474), (722, 440)], [(1252, 362), (1318, 395), (1304, 465), (1275, 430)], [(1713, 362), (1648, 395), (1660, 465), (1690, 430)])
    hair = (area(k, [(360, 462), (396, 470), (404, 600), (398, 655), (396, 722), (384, 752), (358, 750), (352, 690), (366, 650), (356, 560)], [(634, 470), (680, 462), (684, 560), (668, 640), (684, 700), (664, 748), (640, 702), (640, 640), (630, 560)], [(300, 412), (150, 478), (105, 528), (98, 720), (160, 758), (190, 692), (160, 682), (184, 610), (212, 545), (242, 518), (280, 484), (335, 490), (330, 470)], [(338, 380), (336, 300), (345, 250), (390, 198), (450, 166), (520, 163), (590, 178), (640, 213), (688, 285), (697, 360), (692, 425), (640, 300), (560, 275), (500, 285), (440, 300), (370, 425)]) & light)
    hair = (hair | area(k, *both([(1482, 172), (1400, 182), (1342, 240), (1312, 320), (1318, 400), (1308, 470), (1284, 530), (1292, 560), (1312, 530), (1318, 600), (1330, 640), (1345, 660), (1366, 690), (1385, 730), (1402, 738), (1400, 690), (1440, 740), (1482, 760)], BACK))) & ~gone & ~ear
    cuff = area(k, *both([(146, 752), (190, 778), (298, 828), (262, 880), (248, 930), (130, 940), (116, 905), (132, 850), (135, 800)], FRONT), *both([(1130, 752), (1160, 782), (1268, 828), (1240, 880), (1212, 930), (1098, 932), (1100, 860), (1104, 810)], BACK)); boot = area(k, *both([(308, 1108), (420, 1112), (474, 1126), (470, 1172), (452, 1180), (455, 1292), (288, 1292), (296, 1235), (335, 1200), (330, 1165)], FRONT), *both([(1282, 1110), (1440, 1120), (1424, 1170), (1418, 1292), (1256, 1292), (1264, 1235), (1305, 1190), (1278, 1150)], BACK))
    skirt = area(k, [(318, 840), (440, 876), (517, 862), (600, 876), (716, 840), (710, 915), (738, 990), (736, 1066), (690, 1085), (660, 1055), (604, 1065), (592, 1085), (562, 1100), (545, 1130), (511, 1182), (490, 1130), (455, 1078), (440, 1086), (385, 1040), (350, 1015), (303, 1075), (300, 1005), (318, 930)], [(1278, 856), (1482, 866), (1690, 856), (1682, 920), (1698, 1000), (1696, 1078), (1640, 1040), (1600, 1068), (1532, 1095), (1488, 1180), (1432, 1095), (1365, 1068), (1325, 1040), (1268, 1078), (1268, 1000), (1284, 920)])
    plates = area(k, *both([(350, 480), (230, 520), (160, 680), (190, 712), (340, 660), (352, 560)], FRONT)) | (front & (x > 680) & (y > 460) & (y < 745) & (y < 690 + (x - 690) * .3) & ~blue) | (~front & (y < 730) & ~blue); cloak = front & (off > 187) & (y > 690) & ~blue & ~cuff & ~((y > 690) & (y < 790) & (a[..., 0] - a[..., 2] > 22))
    ok = lambda g, n=4: binary_erosion(g & ~gone, iterations=n); soft = lambda g: gaussian_filter((g & ~gone).astype(float), 1.2); hide = binary_dilation(skirt | cuff | boot | plates | cloak, iterations=4) | (hair & front & (y > 585)) | (front & (y < 588)) | (~front & ((off < 190) | (y < 600)))
    fur = area(k, [(1482, 700), (1690, 700), (1666, 773), (1607, 834), (1598, 866), (1566, 898), (1534, 921), (1490, 977), (1482, 970)]) & ~gone; flat = {'body': (fill(a, ok(~hide)), None, 1 - gaussian_filter(hide.astype(float), 3)), 'head': (fill(a, ok(face & ~binary_dilation(ear, iterations=2), 5) | ok(ear, 3)), None, np.ones(k)), 'skin': np.asarray(skin_of(a, ok(blue & front & (off > 190) & (y > 740) & (y < 1040))), float), 'cloth': (fill(a, ok(skirt)), soft(skirt)), 'bracer': (fill(a, ok(cuff, 6)), gaussian_filter(binary_dilation(cuff, iterations=8).astype(float), 1.2)), 'feet': (fill(a, ok(boot)), gaussian_filter((boot | (y > 1124)).astype(float), 1.2)), 'cape': (fill(a, ok(fur & ~binary_dilation((y < 830) & ((a[..., 2] - a[..., 0] > 3) | (a.mean(2) < 165)), iterations=3), 3)), soft(fur))}
    weapon = area(k, [(1600, 548), (1645, 575), (1262, 1085), (1238, 1098), (1176, 1052), (1186, 1030)]) & binary_dilation(pole, iterations=1) | blade; flat['cut'] = {'helmet': (fill(a, ok(hair, 1)), soft(hair)), 'bracer2': (fill(own, binary_erosion(weapon, iterations=2)), gaussian_filter(weapon.astype(float), 1.2))}
    flat['helmet'] = flat['shoulder'] = flat['belly'] = flat['bracer2'] = flat['spike'] = flat['spike2'] = fill(own, binary_erosion(~none, iterations=3) & ~(front & (x > 824) & (x < 856) & (y > 556) & (y < 600))), None; return flat       # without the wolf's far eye, which would smear


def minotaur(path):
    """As death_knight, with fur for skin. The paper of this picture is grey and rough, so it is whitened first."""
    im = np.asarray(Image.open(path).convert('RGB')).astype(float); im = np.clip(im / np.median(im[:60].reshape(-1, 3), 0) * 255 * 1.035, 0, 255); a, none, _ = pictures(Image.fromarray(im.astype(np.uint8))); k = a.shape[:2]; y, x = np.mgrid[:k[0], :k[1]]; front = x < 1000; off = off_(x); none = none | ((a.min(2) > 236) & (a.max(2) - a.min(2) < 10) & ((y > 640) | (off > 190)))
    face = area(k, [(400, 300), (450, 278), (517, 272), (585, 278), (635, 300), (648, 380), (650, 470), (635, 560), (590, 615), (555, 636), (480, 636), (445, 615), (400, 560), (385, 470), (388, 380)], [(1370, 300), (1420, 282), (1482, 275), (1545, 282), (1600, 300), (1615, 380), (1625, 470), (1630, 540), (1560, 580), (1400, 580), (1340, 540), (1345, 470), (1355, 380)])
    horns = area(k, *both([(405, 303), (340, 302), (290, 328), (262, 322), (262, 275), (300, 212), (270, 215), (225, 262), (203, 325), (215, 372), (262, 400), (300, 400), (390, 385)], FRONT), *both([(1372, 303), (1310, 302), (1262, 328), (1230, 322), (1228, 280), (1268, 212), (1235, 215), (1190, 265), (1172, 325), (1185, 372), (1230, 400), (1270, 398), (1350, 385)], BACK)); ears = area(k, *both([(392, 405), (330, 395), (268, 440), (330, 474), (385, 455)], FRONT), *both([(1345, 400), (1290, 400), (1235, 440), (1292, 474), (1340, 460)], BACK)); tuft = area(k, [(400, 300), (440, 285), (517, 280), (590, 285), (632, 300), (620, 330), (420, 330)], [(1380, 300), (1482, 280), (1590, 300), (1580, 340), (1390, 340)])
    beard = area(k, [(388, 440), (382, 480), (350, 535), (318, 568), (370, 580), (395, 625), (440, 648), (485, 670), (517, 704), (545, 670), (590, 650), (640, 612), (655, 588), (690, 545), (660, 490), (645, 440), (632, 500), (612, 560), (590, 590), (555, 622), (480, 622), (446, 590), (420, 560), (402, 500)]); back = area(k, [(1345, 440), (1335, 480), (1325, 520), (1305, 555), (1340, 572), (1385, 578), (1420, 600), (1455, 622), (1474, 652), (1500, 625), (1545, 605), (1570, 575), (1640, 562), (1672, 565), (1650, 530), (1632, 480), (1628, 440)])
    guard = area(k, [(712, 522), (655, 606), (692, 682), (722, 690), (770, 700), (785, 728), (846, 726), (840, 680), (820, 600), (775, 555)], [(1287, 522), (1342, 608), (1306, 678), (1225, 700), (1215, 732), (1152, 722), (1160, 670), (1182, 600), (1230, 556)])
    cuff = area(k, *both([(163, 732), (210, 766), (295, 828), (260, 870), (245, 925), (180, 925), (124, 955), (128, 890), (142, 830)], FRONT), *both([(1128, 738), (1162, 785), (1265, 825), (1240, 875), (1215, 935), (1160, 930), (1092, 950), (1096, 890), (1110, 800)], BACK)); boot = area(k, *both([(362, 1056), (420, 1108), (462, 1130), (450, 1215), (445, 1285), (300, 1285), (325, 1215), (335, 1160), (320, 1110)], FRONT), *both([(1296, 1085), (1310, 1125), (1428, 1130), (1420, 1225), (1410, 1285), (1268, 1285), (1295, 1215), (1300, 1160)], BACK))
    hips = area(k, *both([(345, 850), (404, 890), (370, 960), (370, 1000), (350, 1060), (284, 1070), (286, 1010), (292, 965), (325, 895)], FRONT), *both([(1290, 925), (1362, 925), (1345, 985), (1320, 1030), (1255, 1075), (1250, 1030), (1270, 960)], BACK))
    skirt = area(k, [(330, 850), (440, 880), (517, 845), (595, 880), (700, 850), (720, 905), (745, 1060), (690, 1060), (625, 1040), (612, 1075), (590, 1080), (575, 1120), (560, 1135), (530, 1150), (513, 1186), (495, 1150), (465, 1135), (452, 1080), (430, 1078), (415, 1040), (350, 1060), (290, 1060), (315, 905)], [(1280, 852), (1485, 855), (1690, 852), (1680, 920), (1708, 1050), (1680, 1080), (1640, 1040), (1600, 1062), (1575, 1078), (1545, 1085), (1530, 1135), (1484, 1182), (1440, 1135), (1425, 1080), (1390, 1075), (1355, 1050), (1320, 1045), (1275, 1080), (1260, 1050), (1290, 920)])
    ok = lambda g, n=4: binary_erosion(g & ~none, iterations=n); soft = lambda g: gaussian_filter((g & ~none).astype(float), 1.2); hide = binary_dilation(skirt | hips | cuff | boot | guard | beard | back, iterations=5) | (front & (y < 575)) | (~front & (y < 560))
    fur = skin_of(a, ok(~hide & (off > 205) & (y > 760) & (y < 1000))); head = face & ~binary_dilation(horns | ears, iterations=6)
    flat = {'body': (fill(a, ok(~hide)), None, 1 - gaussian_filter(hide.astype(float), 3)), 'head': (fill(a, ok(head)), None, np.ones(k)), 'skin': np.asarray(fur, float), 'cloth': (fill(a, ok(skirt)), soft(skirt)), 'bracer': (fill(a, ok(cuff, 6)), gaussian_filter(binary_dilation(cuff, iterations=8).astype(float), 1.2)), 'shoulder': (fill(a, ok(guard, 5)), None), 'feet': (fill(a, ok(boot)), soft(boot | (y > 1124))), 'helmet': (fill(a, ok(horns | ears | tuft, 3)), None), 'belly': (fill(a, ok(hips)), gaussian_filter((hips | (off > 200)).astype(float), 1.2))}
    flat['cut'] = {'collar': (fill(a, ok(beard | back)), soft(beard | back))}; flat['collar'] = flat['spike'] = flat['spike2'] = fill(a, binary_erosion(~none, iterations=3)), None; return flat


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
            if own.any() and s in flat.get('cut', ()):
                q = flat['cut'][s]
                if w[7:11] == 'hair' or w == 'helmet-flames':       # at the head the drawn contour of the hair goes: bent round, it would be a dark line
                    k = q[1] > .45; e = binary_erosion(k, iterations=9); e[520:] = k[520:]; q = fill(q[0], binary_erosion(e, iterations=3)), gaussian_filter(e.astype(float), 1.2)
                col[own] = spot(q[0], px[own, :2]); al[own] = 255 * (spot(q[1][..., None], px[own, :2]) > .45)
            elif s == 'cape': col, al = spot(c, px[:, :2]), 255. * (spot(mask[..., None], px[:, :2]) > .45)
            elif own.any(): col[own] = spot(flat['spike2' if s in ('shoulder', 'helmet', 'feet') else 'spike'][0], px[own, :2]); al[own] = 255
            P = np.clip(P, 0, N - 1); pic[P[:, 1], P[:, 0]] = np.hstack([col, al]); got[P[:, 1], P[:, 0]] = True
        i = distance_transform_edt(~got, return_distances=False, return_indices=True); pic = pic[i[0], i[1]]; pic = pic if N == small else pic.reshape(small, 2, small, 2, 4).mean((1, 3)); Image.fromarray(np.uint8(np.clip(pic, 0, 255).round()), 'RGBA').save(OUT + name + '_' + lv + '.webp', quality=92, method=4, exact=True)


if __name__ == '__main__':
    os.makedirs(OUT, exist_ok=True); name = sys.argv[1]; pieces, twice = {}, {}
    two = lambda make: (lambda a, b: {k: np.concatenate([a[k], b[k] + (len(a['p']) if k == 'idx' else 0)]) for k in a})(make(1), make(-1))
    for LV, lv in enumerate(K.SIZE):
        for w, m in {'body-humanoid': body(), 'body-bones': bones(), 'head-skull': skull(), 'head-humanoid': head(), 'cloth-humanoid': cloth(), 'bracer-humanoid': two(bracer), 'bracer-plain': two(lambda s: bracer(s, plain=True)), 'bracer2-heavy': bracer(-1, True), 'shoulder-plate': plate(), 'shoulder-spiked': two(spiked), 'helmet-spiked': helmet(), 'collar-studded': collar(), 'feet-boots': two(boots), 'helmet-visor': helmet(True), 'shoulder-layered': two(lambda s: spiked(s, True)), 'feet-greaves': two(lambda s: boots(s, True)), 'bracer2-sword': sword(), 'helmet-horned': helmet(horns=True), 'shoulder-guard': two(lambda s: spiked(s, plain=True)), 'collar-fur': collar(True), 'feet-shin': two(lambda s: boots(s, shin=True)), 'cape-torn': cape(), 'cape-dread': cape(True), 'cape-white': cape(white=True), 'helmet-hair3': long_hair(([205, 290, 385, 470, 570, 755], [110, 160, 165, 170, 180, 165])), 'shoulder-wolf': wolf(), 'belly-disc': badge(516, 915, 51, 2.35, 2.72, 'Hips'), 'bracer2-axe': axe(), 'helmet-hair2': long_hair(([205, 290, 385, 470, 570, 715], [100, 150, 165, 172, 172, 165])), 'bracer2-slab': slab(), 'helmet-storm': storm_helmet(), 'shoulder-pelt': pelt(), 'collar-beard': beard(), 'feet-gilded': two(lambda s: boots(s, shin=True)), 'cape-mane': mane(), 'shoulder-scrap': scrap(), 'collar-skulls': skulls(), 'collar-thorns': skulls(True), 'helmet-flames': flames(), 'collar-fire': fire_beard(), 'belly-plate': belly(), 'head-round': head(True), 'head-plain': head(ears=False), 'helmet-rock': rock_hair(), 'beard-rock': rock_beard(), 'belly-buckle': buckle(), 'helmet-arena': arena_helmet(), 'collar-medal': badge(515, 705, 57, 1.5, 2.0, 'Chest'), 'belly-badge': badge(517, 905, 69, 2.35, 2.72, 'Hips'), 'feet-knee': two(lambda s: boots(s, knee=True)), 'helmet-hair': long_hair(), 'cloth-robe': cloth(True), 'helmet-crown': crown(), 'shoulder-thorns': two(thorns), 'collar-mantle': mantle(), 'body-snake': body(True), 'helmet-snakes': snakes(), 'collar-snakes': snake_hair(), 'belly-coil': coil(), 'head-bull': bull(), 'helmet-horns': bull_horns(), 'collar-mane': bull_mane(), 'shoulder-pauldron': pauldron(), 'belly-tasset': two(tasset), 'collar-mantle2': mantle(False), 'helmet-nemes': nemes(), 'beard-nemes': lappets(), 'feet-greave': two(greave), 'bracer2-orb': staff(True), 'bracer2-staff': staff(), 'shoulder-skull': two(skull_guard), 'belly-crest': buckle([(517, 903), (560, 922), (556, 985), (515, 1028), (474, 985), (470, 922)], (516, 962)), 'feet-cop': two(lambda s: boots(s, knee=2)), 'shoulder-iron': scrap(True), 'bracer2-slung': slung(), 'helmet-locks': locks()}.items():
            pieces[w, lv] = m if 'uv' in m else K.unwrap(m, OWN.get(w, SLOT[w.split('-')[0]]), keep='px')
        for kind in ('humanoid', 'bones'):
          u = pieces['body-' + kind, lv]; chest = (u['px'][u['idx'], 1] < .5).all(1)       # the chest comes off the body: same corners, same place on the sheet
          for w, t in (('chest-' + kind, chest), ('body-' + kind, ~chest)): v, i = np.unique(u['idx'][t], return_inverse=True); pieces[w, lv] = {**{k: q[v] for k, q in u.items() if k != 'idx'}, 'idx': i.reshape(-1, 3)}
    for k, m in pieces.items():       # the crown, the long hair and the ribs are seen from both sides: the same paint again, facing the other way
        if k[0] in ('helmet-storm', 'cape-mane', 'helmet-locks', 'helmet-crown', 'collar-mantle', 'helmet-nemes', 'collar-snakes', 'collar-mane', 'belly-tasset', 'collar-mantle2', 'collar-fire', 'beard-rock', 'chest-bones'):
            t = m['idx'][(m['px'][m['idx'], 2] > .99).all(1) | (k[0] == 'chest-bones')]; v, i = np.unique(t, return_inverse=True); back = {q: m[q][v] for q in m if q != 'idx'}; back['n'] = -back['n']; w = np.cross(back['n'], (0, 1., 0)); back['way'] = w / np.maximum(np.linalg.norm(w, axis=1), 1e-6)[:, None]; back['p'] = back['p'] + back['n'] * .02
            pieces[k] = {**{q: np.concatenate([m[q], back[q]]) for q in back}, 'idx': np.concatenate([m['idx'], i.reshape(-1, 3)[:, ::-1] + len(m['p'])])}; twice[k] = m
    half = {k: v for k, v in pieces.items() if k[0] in ('cape-torn', 'cape-dread', 'cape-white')}
    for k, m in half.items(): f = np.array([-1, 1, 1]); pieces[k] = {**{q: np.concatenate([v, v * f if q in ('p', 'n', 'way') else v]) for q, v in m.items() if q != 'idx'}, 'idx': np.concatenate([m['idx'], m['idx'][:, ::-1] + len(m['p'])])}
    rig.write(OUT + 'humanoid.glb', {w + '_' + lv: {**m, 'idx': m['idx'].ravel()} for (w, lv), m in pieces.items()}); json.dump(LOOKS, open(OUT + 'looks.json', 'w'), indent=1); json.dump(WARDROBE, open(OUT + 'wardrobe.json', 'w'), indent=1)
    for n, L in LOOKS.items(): print(n, '/'.join(str(sum(len(pieces[w, lv]['idx']) for w in L)) for lv in K.SIZE))
    paint(name, {**pieces, **half, **twice}, {'orc': orc, 'hobgoblin': hobgoblin, 'frost_giant': frost_giant, 'storm_giant': storm_giant, 'goblin': goblin, 'zombie': zombie, 'skeleton': skeleton, 'troll': troll, 'fire_giant': fire_giant, 'stone_giant': stone_giant, 'half_giant': half_giant, 'death_knight': death_knight, 'death_knight_2': death_knight_2, 'minotaur': minotaur, 'skadi': skadi, 'medusa': medusa, 'lich': lich, 'lich_2': lambda p: lich(p, True)}.get(name, layers)(*sys.argv[2:])); import heal; heal.heal('raiders', [name])
