# The body that humanoid raiders share, built from two pictures (front and back, once without and once with armour), and its add-on pieces: loincloth with belt, bracers, spiked shoulder plate. One sheet of paint per raider, as shared.py makes for the heroes.
# The skeleton has the same bones as that of the heroes (rig.py), set for a broader body, so that all movements fit.
#   python3 tools/characters/raider.py NAME BARE_PICTURE ARMOUR_PICTURE
import sys, os, json
import numpy as np
from PIL import Image
from scipy.ndimage import binary_erosion, binary_opening, binary_closing, binary_dilation, label, distance_transform_edt, gaussian_filter
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rig, shared as K
V = rig.V; OUT = K.SRC + 'raiders/'
PX, FRONT, BACK, FLOOR = 69.3, 517, 1482, 1280       # pixels to a unit, the middle of both figures and the floor in a picture 2000 wide
for k, v in {'Arm': (3.05, 8.9, 0), 'Fore': (4.0, 7.2, -.1), 'Hand': (4.75, 5.1, .1), 'Thigh': (1.75, 4.4, 0), 'Calf': (1.85, 2.45, 0), 'Foot': (1.85, .8, 0)}.items():
    for s, e in ((1, '.L'), (-1, '.R')): rig.AT[k + e] = V(v[0] * s, *v[1:])
SLOT = {'body': (0, 0, 704, 704), 'head': (704, 0, 320, 448), 'cloth': (0, 704, 448, 320), 'bracer': (448, 704, 288, 320), 'plate': (736, 704, 288, 320), 'bracer2': (704, 448, 320, 256)}
LV = 0
def pick(*a): return a[LV]


class Piece:
    def __init__(s, side=0, wide=1): s.side, s.wide = side, wide; s.p, s.b, s.px, s.t = [], [], [], []
    def add(s, pts, tris, skin, px=None):
        o = len(s.p); s.p += [V(*q) for q in pts]; s.b += [rig.four(skin(V(*q))) for q in pts]; s.px += px if px else [(s.side * np.sign(q[0]), s.wide, 0) for q in pts]; s.t += [[a + o for a in t] for t in tris]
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
        n = n[key]; n /= np.maximum(np.linalg.norm(n, axis=1), 1e-9)[:, None]; return {'p': p, 'n': n, 'way': n, 'shade': np.ones(len(p)), 'b': np.array(s.b, float), 'idx': t, 'px': np.array(s.px, float)}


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


def bracer(s, heavy=False):
    o = Piece(); k = '.L' if s > 0 else '.R'; f = rig.only('Fore' + k); a, b = V(4.0 * s, 7.45, .0), V(4.82 * s, 4.75, .05); d = (b - a) / np.linalg.norm(b - a); x = V(-d[1], d[0], 0)
    o.loft([(a + (b - a) * t, x * r, V(0, 0, 1) * r, 1, 1) for t, r in pick(((0, 1.16), (.2, 1.0), (.75, .9), (1, 1.05)), ((0, 1.14), (.5, .93), (1, 1.03)), ((0, 1.1), (1, 1.0)))], pick(12, 8, 5), f, False, False, True)
    if LV < 2:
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


def pictures(path):
    """Front and back of one picture, and where there is skin, gear or nothing."""
    im = Image.open(path).convert('RGB'); im = im.resize((2000, round(im.height * 2000 / im.width)), 3); a = np.asarray(im).astype(float); light = a.min(2) > 238; lab, _ = label(light); edge = np.unique(np.r_[lab[0], lab[-1], lab[:, 0], lab[:, -1]]); none = np.isin(lab, edge[edge > 0])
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
    good = binary_erosion(~none, iterations=7) & ~binary_dilation(skirt | cuff, iterations=7) & ~(loin & ~binary_erosion(skin & loin, iterations=6)) & ~(arm & ~binary_erosion(skin & arm, iterations=6))
    flat = {'body': (fill(a, good), None), 'head': (fill(a, binary_erosion(~none, iterations=6) & (y < 612)), None)}
    for n, pic, g in (('cloth', a, skirt), ('bracer', a, cuff), ('bracer2', b, cuff2), ('plate', b, dome)): flat[n] = (fill(pic, binary_erosion(g, iterations=3)), gaussian_filter(g.astype(float), 1.5))
    flat['spike'] = fill(a, binary_erosion(~none, iterations=3)), None; flat['spike2'] = fill(b, binary_erosion(~none2, iterations=3)), None; return flat


def paint(name, pieces, flat):
    for lv, small in K.SIZE.items():
        N = small if lv == 'near' else small * 2; pic, got = np.zeros((N, N, 4)), np.zeros((N, N), bool)
        for s in SLOT:
            m = pieces[s, lv]; P, pos, nor = K.texels(m, N); _, px, _ = K.texels({**m, 'p': m['px']}, N); pos = pos / rig.SCALE; own = px[:, 2] > .99; flatn = np.hypot(nor[:, 0], nor[:, 2]); turn = np.clip((.66 - abs(nor[:, 2]) / np.maximum(flatn, 1e-6)) / .3, 0, 1)[:, None]; turn[abs(pos[:, 0]) > 2.5] *= s != 'head'; t = np.clip(nor[:, 2] / np.maximum(np.linalg.norm(nor, axis=1), 1e-6) / .24 + .5, 0, 1)[:, None]
            f, b = np.stack([FRONT + pos[:, 0] * PX, FLOOR - pos[:, 1] * PX], 1), np.stack([BACK - pos[:, 0] * PX, FLOOR - pos[:, 1] * PX], 1); g = np.stack([BACK - (px[:, 0] + np.sign(pos[:, 0]) * pos[:, 2] * px[:, 1]) * PX, b[:, 1]], 1); three = lambda q: (spot(q, f) * t + spot(q, b) * (1 - t)) * (1 - turn) + spot(q, g) * turn; c, mask = flat[s]; col = three(c); al = np.full((len(P), 1), 255.)
            if mask is not None: al = 255 * (three(mask[..., None]) > .45)
            if own.any(): col[own] = spot(flat['spike2' if s == 'plate' else 'spike'][0], px[own, :2]); al[own] = 255
            P = np.clip(P, 0, N - 1); pic[P[:, 1], P[:, 0]] = np.hstack([col, al]); got[P[:, 1], P[:, 0]] = True
        i = distance_transform_edt(~got, return_distances=False, return_indices=True); pic = pic[i[0], i[1]]; pic = pic if N == small else pic.reshape(small, 2, small, 2, 4).mean((1, 3)); Image.fromarray(np.uint8(np.clip(pic, 0, 255).round()), 'RGBA').save(OUT + name + '_' + lv + '.webp', quality=92, method=4, exact=True)


if __name__ == '__main__':
    os.makedirs(OUT, exist_ok=True); name, bare, armour = sys.argv[1:4]; pieces = {}
    for LV, lv in enumerate(K.SIZE):
        two = lambda a, b: {k: np.concatenate([a[k], b[k] + (len(a['p']) if k == 'idx' else 0)]) for k in a}
        for s, m in {'body': body(), 'head': head(), 'cloth': cloth(), 'bracer': two(bracer(1), bracer(-1)), 'bracer2': bracer(-1, True), 'plate': plate()}.items():
            r = K.unwrap(m, SLOT[s], keep='px'); pieces[s, lv] = r
    rig.write(OUT + 'humanoid.glb', {s + '-humanoid_' + lv: {**m, 'idx': m['idx'].ravel()} for (s, lv), m in pieces.items()})
    for s in SLOT: print(s, '/'.join(str(len(pieces[s, lv]['idx'])) for lv in K.SIZE))
    paint(name, pieces, layers(bare, armour))
