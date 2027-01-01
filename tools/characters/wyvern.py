# The Wyvern with its armoured Hobgoblin rider: one skeleton, one model, one sheet of paint. The Wyvern is made from the owner's side picture, the Hobgoblin and the spear are the game's own, seated and repainted on the same sheet.
#   python3 tools/characters/wyvern.py SIDE     writes assets/figures/beasts/wyvern.glb and wyvern_near|raid|far.webp. Without SIDE only the model.
# Units: a hundredth of the side picture (2000 wide), feet at 0, facing +z, its left is +x.
import os, sys, math, json, struct
import numpy as np
from PIL import Image
from scipy.ndimage import binary_erosion, distance_transform_edt, label
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import beast, rig, shared as K
from beast import fill, sample, turn, quat, keys, ramp, mix
V = rig.V; OUT = beast.OUT; FIG = OUT + '../'; rig.SCALE = .129
at = lambda x, y, side=0.0: V(side, (1650 - y) / 100, (1050 - x) / 100)       # a place in the side picture
LV = 0
def pick(*a): return a[LV]

# ---------------------------------------------------------------- the line from head to tail: upper edge, lower edge in the picture, half the width, height of the crest
LINE = [(300, 772, 305, 880, .6, 0), (350, 757, 345, 912, .72, 75), (440, 783, 405, 935, .76, 105), (510, 850, 440, 990, .76, 130), (565, 945, 500, 1060, .8, 75), (630, 1000, 575, 1122, .88, 45), (700, 1012, 670, 1176, .95, 50), (770, 1005, 750, 1190, 1.1, 110),
        (850, 990, 825, 1245, 1.35, 0), (940, 985, 930, 1282, 1.42, 0), (1050, 992, 1050, 1262, 1.25, 0), (1160, 1000, 1160, 1212, 1.05, 0), (1260, 1000, 1260, 1225, 1.05, 0), (1345, 1018, 1335, 1238, 1.0, 60), (1430, 1050, 1410, 1237, .88, 130), (1525, 1092, 1480, 1240, .74, 130),
        (1610, 1145, 1550, 1285, .7, 130), (1690, 1225, 1610, 1352, .68, 120), (1750, 1340, 1645, 1440, .64, 120), (1778, 1460, 1660, 1525, .6, 110), (1772, 1590, 1645, 1620, .58, 75), (1735, 1695, 1600, 1705, .54, 70), (1665, 1790, 1530, 1775, .5, 30),
        (1550, 1862, 1440, 1812, .44, 0), (1410, 1886, 1330, 1813, .4, 0), (1290, 1877, 1230, 1792, .36, 25), (1180, 1845, 1140, 1755, .33, 70), (1070, 1800, 1045, 1725, .29, 75), (960, 1757, 965, 1705, .22, 70), (870, 1740, 880, 1704, .15, 50), (780, 1768, 795, 1738, .1, 30), (692, 1840, 690, 1836, .02, 0)]
TAIL = 14       # from this ring on the tail lies straight behind the body instead of curled up
def line():
    """Rings as middle, across, up, in the picture upper and lower edge, height of the crest."""
    out = []; way = 0.0
    for i, (a, b, c, d, w, h) in enumerate(LINE):
        p, q = at(a, b), at(c, d); m = (p + q) / 2; u = (p - q) / 2
        if i >= TAIL:
            e = LINE[i - 1]; step = math.hypot((a + c - e[0] - e[2]) / 2, (b + d - e[1] - e[3]) / 2) / 100 * .68; way += step; dip = math.radians(np.interp(way, [0, 2, 5, 8, 11], [-28, -24, -8, 12, 24])); f = V(0, math.sin(dip), -math.cos(dip)); m = out[-1][0] + f * step; u = V(0, f[2] * -1, f[1]) * np.linalg.norm(u)
        out.append((m, V(w, 0, 0), u, V(a, b), V(c, d), h))
    return out
SPINE = line(); END = [SPINE[i][0] for i in (15, 20, 26)]
B = {'Hips': (None, at(1280, 1100)), 'Chest': ('Hips', at(960, 1100)), 'Neck': ('Chest', at(680, 1090)), 'Head': ('Neck', at(345, 830)), 'Jaw': ('Head', at(315, 850)), 'Tail1': ('Hips', END[0]), 'Tail2': ('Tail1', END[1]), 'Tail3': ('Tail2', END[2])}
# the wing: where each joint is in the picture, and how far out, back and up it is when spread
W = {'S': ((880, 985), (.95, 0, 0)), 'E': ((1222, 770), (2.5, 1.5, .6)), 'W': ((912, 450), (5.2, -.9, 1.0)), 'P0': ((1000, 605), (4.2, -.15, .85)), 'P1': ((1040, 740), (3.1, .25, .65)), 'P2': ((1000, 875), (1.9, .2, .35)),
     'K1': ((1228, 168), (8.1, -1.0, 1.25)), 'M1': ((1560, 108), (10.5, 0, 1.1)), 'T1': ((1825, 168), (12.0, 1.9, .7)), 'K2': ((1287, 288), (7.8, 1.1, 1.15)), 'M2': ((1572, 297), (9.3, 3.1, .85)), 'T2': ((1835, 405), (10.2, 5.3, .35)),
     'K3': ((1287, 442), (6.9, 2.1, 1.0)), 'M3': ((1535, 520), (7.5, 4.2, .6)), 'T3': ((1728, 655), (7.7, 6.4, .1)), 'K4': ((1262, 592), (5.5, 2.6, .85)), 'M4': ((1455, 693), (5.35, 4.5, .4)), 'T4': ((1588, 842), (5.1, 6.5, -.1)),
     'Q1': ((1412, 838), (3.6, 5.3, 0)), 'Q2': ((1352, 915), (2.2, 4.9, 0)), 'B1': ((1110, 992), (.9, 2.5, .05)), 'B2': ((1338, 1022), (.8, 4.9, -.2)), 'H': ((845, 395), (5.25, -1.7, 1.05)), 'C0': ((884, 312), (5.6, -2.5, .9)),
     'C1': ((1900, 232), (12.5, 2.9, .45)), 'C2': ((1900, 472), (10.35, 6.2, .1)), 'C3': ((1769, 727), (7.65, 7.2, -.1)), 'C4': ((1613, 912), (4.95, 7.25, -.3))}
def wing(k, s): o, b, h = W[k][1]; return at(880 + 100 * b, 1010 - 100 * h, s * o)
for s, k in ((1, '.L'), (-1, '.R')): B.update({'Wing1' + k: ('Chest', wing('S', s)), 'Wing2' + k: ('Wing1' + k, wing('E', s)), 'Wing3' + k: ('Wing2' + k, wing('W', s)), 'Thigh' + k: ('Hips', at(1300, 1085, s * .85)), 'Calf' + k: ('Thigh' + k, at(1270, 1305, s * .95)), 'Foot' + k: ('Calf' + k, at(1415, 1355, s * .95))})
SEAT = at(1035, 968); G = .34       # where the rider sits, and his size
B.update({'RBody': ('Chest', SEAT + V(0, .2, 0)), 'RHead': ('RBody', SEAT + V(0, 1.4, .3)), 'RArm': ('RBody', SEAT + V(-.7, 1.2, 0)), 'RFore': ('RArm', SEAT + V(-1.0, .6, -.3))})      # the last three are set when he sits down


# ---------------------------------------------------------------- the rider and his spear, from the game's own files
def load(path):
    b = open(FIG + path, 'rb').read(); n = struct.unpack('<I', b[12:16])[0]; return json.loads(b[20:20 + n]), b[28 + n:]
def part(f, i): a = f[0]['accessors'][i]; v = f[0]['bufferViews'][a['bufferView']]; return np.frombuffer(f[1][v['byteOffset']:v['byteOffset'] + v['byteLength']], {5126: np.float32, 5123: np.uint16, 5121: np.uint8}[a['componentType']]).reshape(a['count'], -1)
def mesh(f, name):
    for m in f[0].get('meshes', []):
        if m['name'] == name: p = m['primitives'][0]; a = p['attributes']; return {'p': part(f, a['POSITION']).astype(float), 'uv': part(f, a['TEXCOORD_0']).astype(float), 'j': part(f, a['JOINTS_0']), 'w': part(f, a['WEIGHTS_0']), 'idx': part(f, p['indices']).astype(int).reshape(-1, 3)}
MEN, ARMS = load('raiders/humanoid.glb'), load('shared/weapons.glb')
SIT = {'Spine': (14, 0, 0), 'Chest': (10, 0, 0), 'Head': (-20, 0, 0), 'Thigh.L': (-58, 0, 66), 'Thigh.R': (-58, 0, -66), 'Calf.L': (40, 0, -30), 'Calf.R': (40, 0, 30), 'Foot.L': (-14, 0, 0), 'Foot.R': (-14, 0, 0), 'Arm.L': (-52, 0, -6), 'Fore.L': (-30, 0, 0), 'Arm.R': (28, 0, -30), 'Fore.R': (-112, 0, 0)}
def sit():
    """Each bone of the seated rider: what it does to his places, and where its joint is now."""
    N = [n for n in MEN[0]['nodes'] if 'translation' in n]; up = {c: i for i, n in enumerate(N) for c in n.get('children', [])}; home, now = {}, {}
    for i, n in enumerate(N):
        t = V(*n['translation']); x, y, z = SIT.get(n['name'], (0, 0, 0)); r = turn((0, 1, 0), y) @ turn((1, 0, 0), x) @ turn((0, 0, 1), z); p = up.get(i)
        if p is None: home[i], now[i] = t, (r, V(0, 0, 0))
        else: home[i] = home[p] + t; now[i] = (now[p][0] @ r, now[p][1] + now[p][0] @ t)
    k = G * 15.9 / 1.6; out = {N[i]['name']: (now[i][0], home[i], SEAT + V(0, .62, 0) + now[i][1] * k) for i in home}; return out, [n['name'] for n in N], k
MAN, MEN_BONES, SIZE_ = sit(); B['RHead'] = ('RBody', MAN['Head'][2]); B['RArm'] = ('RBody', MAN['Arm.R'][2]); B['RFore'] = ('RArm', MAN['Fore.R'][2])
def mine(k): return 'RHead' if k == 'Head' else 'RArm' if k == 'Arm.R' else 'RFore' if k in ('Fore.R', 'Hand.R') else 'RBody' if k in ('Spine', 'Chest', 'Tail') or k[:3] in ('Sho', 'Arm', 'For', 'Han') else 'Chest'
rig.BONES, rig.NAMES, rig.AT = B, list(B), {k: v[1] for k, v in B.items()}; AT = rig.AT
assert len(B) <= 24, 'the picture of all movements has room for 24 bones'
RIDER = 'hobgoblin'; FEWER = {'near': 'raid', 'raid': 'far', 'far': 'far'}
LOOK = json.load(open(FIG + 'raiders/looks.json'))[RIDER]


# ---------------------------------------------------------------- shape
SIDE, CUT, DARK, RIDE, SPEAR = range(5)       # how a corner finds its paint: in the picture, the same but see-through where the paper is, the same over the far wing; on the rider's sheet; on the weapons' sheet
class Wyvern(beast.Beast):
    def tube(s, rings, n, skins, caps=(True, True), big=1.0, sq=2.0):
        """rings: middle, across, up, and the two edges in the picture; the paint goes evenly round from the upper to the lower edge, so that nothing is smeared and no line shows where both sides meet."""
        P, M, X, S_ = [], [], [], []; m = len(rings)
        for (c, x, y, hi, lo), sk in zip(rings, skins):
            for j in range(n): a = 2 * np.pi * j / n; u, v = np.sin(a), np.cos(a); f = (abs(u) ** sq + abs(v) ** sq) ** (-1 / sq); P.append(c + (x * u + y * v) * f); M.append(c); t = .07 + .86 * (a if a <= np.pi else 2 * np.pi - a) / np.pi; X.append(tuple(hi[:2] * (1 - t) + lo[:2] * t)); S_.append(sk)
        T = [t for i in range(m - 1) for j in range(n) for k in [(j + 1) % n] for t in ((i * n + j, i * n + k, (i + 1) * n + k), (i * n + j, (i + 1) * n + k, (i + 1) * n + j))]
        o = len(s.p)
        for t in T: s.raw(P, t, (M[t[0]] + M[t[1]] + M[t[2]]) / 3, o)
        for e, on, i in ((0, caps[0], 1), (m - 1, caps[1], m - 2)):
            if on:
                P.append(rings[e][0]); X.append(tuple((rings[e][3] + rings[e][4])[:2] / 2)); S_.append(skins[e])
                for j in range(n): s.raw(P, (e * n + j, e * n + (j + 1) % n, len(P) - 1), rings[i][0], o)
        s.p += P; s.b += [rig.four(k) for k in S_]; s.px += X; s.how += [SIDE] * len(P); s.k += [big] * len(P)
    def line(s, M, R, px, wide, n, skins, tip=True, big=1.0):
        """A tube along points, each with its place in the picture and half its width there."""
        M = [V(*q) for q in M]; px = [V(*q) for q in px]; rings = []
        for i, c in enumerate(M):
            d = M[min(i + 1, len(M) - 1)] - M[max(i - 1, 0)]; d /= np.linalg.norm(d); e = px[min(i + 1, len(M) - 1)] - px[max(i - 1, 0)]; e /= max(np.linalg.norm(e), 1e-6); a = np.cross(V(0, 1, 0) if abs(d[1]) < .9 else V(0, 0, 1), d); a /= np.linalg.norm(a); u = np.cross(d, a); g = V(-e[1], e[0]) * wide[i] * .8; rings.append((c, a * R[i], u * R[i], px[i] - g, px[i] + g))
        s.tube(rings, n, skins, (False, tip), big)
    def flat(s, P, T, skins, px, how, thick=.03, big=1.0):
        """A thin skin that can be seen from both sides."""
        P = [V(*q) for q in P]
        for way in (1, -1):
            for t in T:
                A, C, D = (P[i] for i in t); n = np.cross(C - A, D - A); l = np.linalg.norm(n)
                if l < 1e-6: continue
                n /= l; n = n if n[np.argmax(abs(n))] > 0 else -n; o = len(s.p); q = [P[i] + n * thick * way for i in t]; s.raw(q, (0, 1, 2), P[t[0]] - n * 9 * way, o); s.p += q; s.b += [rig.four(skins[i]) for i in t]; s.px += [tuple(px[i]) for i in t]; s.how += [how] * 3; s.k += [big] * 3
    def put(s, m, P, skins, how, N, big):
        o = len(s.p); s.t += [[o + i for i in t] for t in m['idx']]; s.p += list(P); s.b += [rig.four(k) for k in skins]; s.px += [tuple(u * N) for u in m['uv']]; s.how += [how] * len(P); s.k += [big] * len(P)


def body_skin(i):
    x = (LINE[i][0] + LINE[i][2]) / 2
    if i < TAIL - 1: return mix({'Head': 1.0}, {'Neck': 1.0}, ramp(x, 320, 470)) if x < 480 else mix({'Neck': 1.0}, {'Chest': 1.0}, ramp(x, 560, 800)) if x < 900 else mix({'Chest': 1.0}, {'Hips': 1.0}, ramp(x, 1030, 1230))
    return mix({'Hips': 1.0}, {'Tail1': 1.0}, ramp(i, 13, 17)) if i < 18 else mix({'Tail1': 1.0}, {'Tail2': 1.0}, ramp(i, 18, 22)) if i < 23 else mix({'Tail2': 1.0}, {'Tail3': 1.0}, ramp(i, 24, 28))
LEG = [(1222, 1045, 1390, 1060, .5), (1212, 1165, 1380, 1170, .5), (1214, 1262, 1332, 1255, .4), (1242, 1327, 1348, 1270, .34), (1325, 1358, 1408, 1310, .28), (1374, 1384, 1452, 1350, .27), (1378, 1415, 1437, 1412, .24), (1354, 1472, 1413, 1475, .26), (1328, 1508, 1408, 1508, .36)]
TOES = [([(1352, 1492), (1312, 1548), (1290, 1588), (1312, 1638)], (-.1, -.38, -.55, -.62)), ([(1368, 1500), (1346, 1570), (1341, 1618), (1380, 1665)], (0, 0, 0, 0)), ([(1390, 1500), (1386, 1565), (1402, 1603), (1440, 1617)], (.1, .36, .5, .6)), ([(1402, 1478), (1432, 1474), (1452, 1492), (1454, 1521)], (0, 0, 0, 0))]
FAN = [('W', 'K1', 'K2'), ('W', 'K2', 'K3'), ('W', 'K3', 'K4')] + [t for a, b in ((1, 2), (2, 3), (3, 4)) for t in ((f'K{a}', f'M{a}', f'M{b}'), (f'K{a}', f'M{b}', f'K{b}'), (f'M{a}', f'T{a}', f'T{b}'), (f'M{a}', f'T{b}', f'M{b}'))] + [('W', 'K4', 'E'), ('E', 'K4', 'Q1'), ('K4', 'M4', 'Q1'), ('M4', 'T4', 'Q1'), ('E', 'Q1', 'Q2'), ('E', 'Q2', 'B1'), ('Q2', 'B2', 'B1'), ('E', 'B1', 'S'), ('W', 'P0', 'E'), ('P0', 'P1', 'E'), ('P1', 'P2', 'E'), ('P2', 'S', 'E')]
FAR_FAN = [('W', 'M1', 'M2'), ('M1', 'T1', 'T2'), ('M1', 'T2', 'M2'), ('W', 'M2', 'M3'), ('M2', 'T2', 'T3'), ('M2', 'T3', 'M3'), ('W', 'M3', 'M4'), ('M3', 'T3', 'T4'), ('M3', 'T4', 'M4'), ('W', 'M4', 'E'), ('E', 'M4', 'Q1'), ('M4', 'T4', 'Q1'), ('E', 'Q1', 'B2'), ('E', 'B2', 'S'), ('W', 'P1', 'E'), ('P1', 'S', 'E')]
def wing_skin(k, s):
    a = lambda n: 'Wing%d' % n + s
    return {'S': {'Chest': .6, a(1): .4}, 'E': {a(1): .5, a(2): .5}, 'W': {a(2): .5, a(3): .5}, 'P0': {a(2): .8, a(1): .2}, 'P1': {a(1): .5, a(2): .5}, 'P2': {a(1): .7, 'Chest': .3}, 'K4': {a(2): .55, a(3): .45}, 'M4': {a(2): .5, a(3): .5}, 'T4': {a(2): .5, a(3): .5}, 'C4': {a(2): .5, a(3): .5},
            'Q1': {a(1): .5, a(2): .5}, 'Q2': {a(1): .5, 'Hips': .5}, 'B1': {'Chest': .5, 'Hips': .5}, 'B2': {'Hips': 1.0}}.get(k, {a(3): 1.0} if k[-1] in '12' or k in ('H', 'C0') else {a(3): .8, a(2): .2})
SKULL = [(330, 757, 330, 858, .66), (275, 749, 285, 832, .78), (215, 755, 218, 827, .66), (160, 773, 162, 827, .44), (122, 790, 120, 824, .32), (103, 808, 103, 822, .17)]
JAW = [(322, 838, 328, 915, .6), (256, 896, 268, 940, .5), (200, 932, 208, 968, .37), (146, 953, 146, 968, .2)]
def wyvern():
    o = Wyvern(); near, mid = LV == 0, LV < 2
    I = pick(range(32), (0, 2, 3, 4, 5, 7, 9, 11, 12, 14, 16, 18, 20, 22, 23, 24, 26, 27, 28, 29, 30, 31), (0, 3, 5, 9, 12, 15, 17, 19, 21, 23, 25, 27, 29, 31)); o.tube([SPINE[i][:5] for i in I], pick(12, 8, 6), [body_skin(i) for i in I], (False, False), sq=2.15)
    # the crest: a narrow roof along the back, cut out along the drawn spikes
    for part_ in ((1, 2, 3, 4, 5, 6, 7), tuple(range(13, 31))) if mid else ((1, 3, 5, 7), (13, 15, 17, 19, 21, 23, 25, 27, 30)):
        for s in (1, -1):
            P, X, T, S_ = [], [], [], []
            for i in part_:
                c, a, u, hi, lo, h = SPINE[i]; d = u / np.linalg.norm(u); e = (hi - lo) / np.linalg.norm(hi - lo); h = max(h, 8); foot = .1 if near else .07; P += [c + u * .93 + V(s * foot * min(1, a[0] * 2), 0, 0), c + u + d * h / 100 + V(s * .012, 0, 0)]; X += [tuple((hi - e * 6)[:2]), tuple((hi + e * h)[:2])]; S_ += [body_skin(i)] * 2
            for i in range(len(part_) - 1): T += [(2 * i, 2 * i + 1, 2 * i + 3), (2 * i, 2 * i + 3, 2 * i + 2)]
            b = len(o.p)
            for t in T:
                n = np.cross(P[t[1]] - P[t[0]], P[t[2]] - P[t[0]]); o.t.append([b + i for i in (t if n[0] * s > 0 else t[::-1])])
            o.p += P; o.b += [rig.four(k) for k in S_]; o.px += X; o.how += [CUT] * len(P); o.k += [1.0] * len(P)
    # head: skull, jaw, the drawn mouth between them, teeth at both sides, barbs below
    R = [(at((a + c) / 2, (b + d) / 2), V(w, 0, 0), (at(a, b) - at(c, d)) / 2, V(a, b), V(c, d)) for a, b, c, d, w in SKULL]; i = pick(range(6), (0, 1, 2, 4, 5), (0, 1, 3, 5)); o.tube([R[k] for k in i], pick(12, 8, 5), [{'Head': 1.0}] * len(i), (True, True), 1.9, 2.5)
    R = [(at((a + c) / 2, (b + d) / 2), V(w, 0, 0), (at(a, b) - at(c, d)) / 2, V(a, b), V(c, d)) for a, b, c, d, w in JAW]; i = pick(range(4), (0, 1, 3), (0, 3)); o.tube([R[k] for k in i], pick(8, 6, 4), [{'Jaw': 1.0}] * len(i), (True, True), 1.9, 2.5)
    J = lambda x, y: mix({'Head': 1.0}, {'Jaw': 1.0}, ramp(y, 835, 885)); card = lambda P, T, x, big=1.6: o.flat([at(a, b, x(a) if callable(x) else x) for a, b in P], T, [J(a, b) for a, b in P], P, CUT, .012, big)
    card([(205, 824), (325, 824), (330, 890), (290, 905), (200, 945), (105, 920), (105, 895), (190, 865)], [(0, 1, 2), (0, 2, 3), (0, 3, 7), (7, 3, 4), (7, 4, 6), (6, 4, 5)], 0)
    if mid:
        for s in (1, -1):
            wide = lambda x: s * float(np.interp(x, [103, 122, 160, 215, 285], [.14, .29, .4, .6, .7])); card([(100, 816), (160, 822), (225, 822), (225, 848), (160, 864), (100, 850)], [(0, 1, 4), (0, 4, 5), (1, 2, 3), (1, 3, 4)], wide, 1.5)
            wide = lambda x: s * float(np.interp(x, [146, 200, 256, 322], [.17, .33, .45, .54])); P = [(130, 925), (205, 885), (300, 850), (312, 868), (210, 938), (140, 962)]; o.flat([at(a, b, wide(a)) for a, b in P], [(0, 1, 4), (0, 4, 5), (1, 2, 3), (1, 3, 4)], [{'Jaw': 1.0}] * 6, P, CUT, .012, 1.5)
        P = [(160, 962), (225, 950), (225, 1030), (160, 1030)]; o.flat([at(a, b) for a, b in P], [(0, 1, 2), (0, 2, 3)], [{'Jaw': 1.0}] * 4, P, CUT, .012); P = [(225, 950), (370, 925), (370, 1020), (225, 1030)]; o.flat([at(a, b) for a, b in P], [(0, 1, 2), (0, 2, 3)], [{'Jaw': .5, 'Head': .5}] * 4, P, CUT, .012)
    for s, k in ((1, '.L'), (-1, '.R')):
        g = [mix({'Hips': 1.0}, {'Thigh' + k: 1.0}, .5), {'Thigh' + k: 1.0}, {'Thigh' + k: .85, 'Calf' + k: .15}, {'Thigh' + k: .35, 'Calf' + k: .65}, {'Calf' + k: 1.0}, {'Calf' + k: .5, 'Foot' + k: .5}] + [{'Foot' + k: 1.0}] * 3
        R = [(at((a + c) / 2, (b + d) / 2, s * x), V(w, 0, 0), (at(c, d) - at(a, b)) / 2, V(c, d), V(a, b)) for (a, b, c, d, w), x in zip(LEG, np.interp(range(9), [0, 1, 3, 8], [.72, .92, .98, .98]))]; i = pick(range(9), (0, 1, 2, 3, 5, 6, 8), (0, 2, 3, 5, 8)); o.tube([R[j] for j in i], pick(8, 6, 4), [g[j] for j in i], (False, True))
        for M, X in TOES[:pick(4, 4, 3)]:
            i = pick((0, 1, 2, 3), (0, 2, 3), (0, 3)); o.line([at(*M[j], s * (.98 + X[j])) for j in i], [(.15, .14, .11, .012)[j] for j in i], [M[j] for j in i], [(17, 16, 12, 2)[j] for j in i], pick(5, 3, 3), [{'Foot' + k: 1.0}] * len(i), False)
        # wing: skin, then the arm, and close up the fingers as rods of their own
        N = [n for n in W if not n[0] in 'CH']; f = {n: i for i, n in enumerate(N)}; o.flat([wing(n, s) for n in N], [tuple(f[q] for q in t) for t in (FAN if mid else FAR_FAN)], [wing_skin(n, k) for n in N], [W[n][0] for n in N], DARK, .03, .74)
        def rod(names, R_, wide, n): o.line([wing(q, s) for q in names], R_, [W[q][0] for q in names], wide, n, [wing_skin(q, k) for q in names], True, .9)
        mid_ = lambda a, b: tuple((V(*W[a][0]) + V(*W[b][0])) / 2); P = ['S', 'E', 'W']; pts = [wing('S', s) - V(s * .25, .1, 0), (wing('S', s) + wing('E', s)) / 2, wing('E', s), (wing('E', s) + wing('W', s)) / 2, wing('W', s)]; px = [(862, 1000), (1040, 890), W['E'][0], (1065, 615), W['W'][0]]; sk = [{'Chest': .8, 'Wing1' + k: .2}, {'Wing1' + k: 1.0}, wing_skin('E', k), {'Wing2' + k: 1.0}, wing_skin('W', k)]
        i = pick(range(5), range(5), (0, 2, 4)); o.line([pts[j] for j in i], [(.55, .33, .23, .2, .24)[j] for j in i], [px[j] for j in i], [(60, 44, 30, 26, 34)[j] for j in i], pick(7, 5, 3), [sk[j] for j in i])
        if mid: rod(['W', 'H', 'C0'], [.18, .15, .01], [26, 18, 3], pick(5, 3, 3))
        for n in '1234': rod(['W', 'K' + n, 'M' + n, 'T' + n, 'C' + n] if near else ['T' + n, 'C' + n], [.13, .11, .1, .09, .008] if near else [.1, .01], [14, 12, 11, 11, 2] if near else [11, 2], 4 if near else 3) if mid else None
    # the rider: a step lighter than the Wyvern, because he is small
    lv = FEWER[pick('near', 'raid', 'far')]
    for shape in LOOK:
        if shape == 'bracer2-sword': continue      # he has his spear
        m = mesh(MEN, shape + '_' + lv)
        if m is None or (LV == 2 and shape.split('-')[0] not in ('body', 'head', 'helmet', 'hair', 'chest')): continue
        P = np.zeros((len(m['p']), 3)); S_ = []
        for q in range(4):
            for b in np.unique(m['j'][:, q]): r, h, t = MAN[MEN_BONES[b]]; i = m['j'][:, q] == b; P[i] += (((m['p'][i] - h) * SIZE_) @ r.T + t) * m['w'][i, q][:, None]
        for j, w in zip(m['j'], m['w']):
            d = {}
            for b, v in zip(j, w): n = mine(MEN_BONES[b]); d[n] = d.get(n, 0) + float(v)
            S_.append(d)
        o.put(m, P, S_, RIDE, 1024, 1.6)
    m = mesh(ARMS, 'spear_' + pick('near', 'raid', 'far')); p = m['p']; c = p.mean(0); d = np.linalg.svd(p - c, full_matrices=False)[2][0]; t = (p - c) @ d; end = [np.linalg.norm((p - c - np.outer(t, d))[abs(t - e) < np.ptp(t) * .2], axis=1).max() for e in (t.min(), t.max())]; d = d if end[1] >= end[0] else -d; t = (p - c) @ d; t = (t - t.min()) / np.ptp(t); side = p - c - np.outer((p - c) @ d, d); u = np.linalg.svd(side - side.mean(0), full_matrices=False)[2][0]; w = np.cross(d, u)
    aim = V(.05, .2, 1); aim /= np.linalg.norm(aim); up = V(0, 1, 0) - aim * aim[1]; up /= np.linalg.norm(up); r, h, j = MAN['Hand.R']; hand = j + r @ V(0, -.085, 0) * SIZE_; x = np.cross(up, aim); long = 6.6; thick = long / np.ptp((p - c) @ d); P = hand + np.outer((t - .36) * long, aim) + np.outer(side @ u * thick, up) + np.outer(side @ w * thick, x); o.put(m, P, [{'RFore': 1.0}] * len(P), SPEAR, 1024, 1.2)
    q = o.done(); a, b, c = (q['p'][q['idx'][:, i]] for i in range(3)); return q


# ---------------------------------------------------------------- paint
def paint(m, path):
    raw = np.array(Image.open(path).convert('RGB')).astype(float); paper = raw.min(2) > 222; solid = binary_erosion(~paper, iterations=4); body = fill(raw, solid)
    lab, n = label(raw.min(2) > 205); size = np.bincount(lab.ravel()); size[0] = 0; out = lab == size.argmax(); hole = (raw.min(2) > 246)
    for lv, small in K.SIZE.items():
        rider, arms = (np.array(Image.open(FIG + f + '.webp').convert('RGB')).astype(float) for f in ('raiders/' + RIDER + '_' + FEWER[lv], 'shared/weapons_' + lv))      # each level has a layout of its own
        N = 2 * small if lv != 'near' else small; pic = np.zeros((N, N, 4)); p_ = m[lv]; P, pos, nor = K.texels(p_, N); _, _, e = K.texels({**p_, 'n': p_['px']}, N); how = np.round(e[:, 2]).astype(int); col = np.zeros((len(P), 4)); col[:, 3] = 255; x, y = e[:, 0], e[:, 1]
        k = how == SIDE; col[k, :3] = sample(body, x[k], y[k])
        for h in (CUT, DARK): k = how == h; c = sample(raw, x[k], y[k]); i, j = np.clip(y[k].round().astype(int), 0, 1999), np.clip(x[k].round().astype(int), 0, 1999); col[k, :3] = np.where((paper[i, j])[:, None], sample(body, x[k], y[k]), c); col[k, 3] = 255. * ~(out[i, j] | (hole[i, j] & (h == DARK)) | (c.min(1) > 214) * (h == CUT))
        for h, a in ((RIDE, rider), (SPEAR, arms)): k = how == h; col[k, :3] = sample(a, x[k] * a.shape[1] / 1024 - .5, y[k] * a.shape[0] / 1024 - .5)
        P = np.clip(P, 0, N - 1); got = np.zeros((N, N), bool); pic[P[:, 1], P[:, 0]] = col; got[P[:, 1], P[:, 0]] = True; i = distance_transform_edt(~got, return_distances=False, return_indices=True); pic = pic[i[0], i[1]]; pic = pic if N == small else pic.reshape(small, 2, small, 2, 4).mean((1, 3)); Image.fromarray(np.uint8(np.clip(pic, 0, 255).round()), 'RGBA').save(OUT + 'wyvern_' + lv + '.webp', quality=92, method=4, exact=True)


# ---------------------------------------------------------------- movements: degrees about x (+: what looks ahead dips, what hangs down swings back), y, z for each bone; always in the air
def clip(n, f):
    R, H = {k: [] for k in B}, []
    for i in range(n + 1):
        d, move = f(i / n); [R[k].append(quat(turn((0, 1, 0), y) @ turn((1, 0, 0), x) @ turn((0, 0, 1), z))) for k in B for x, y, z in [d.get(k, (0, 0, 0))]]; H.append((AT['Hips'] + V(0, HOVER + move[0], move[1])) * rig.SCALE)
    for k in B:
        for i in range(1, n + 1):
            if R[k][i] @ R[k][i - 1] < 0: R[k][i] = -R[k][i]
    return np.arange(n + 1) / 30, {k: np.array(v) for k, v in R.items()}, np.array(H)
HOVER = 1.9; S_ = lambda t: math.sin(2 * math.pi * t)
def flap(t, much=1.0, lift=6, lean=0):
    """One beat of the wings: the arm leads, hand and fingers follow; the body rises while they press down."""
    d = {'Hips': (lean + 2 * S_(t + .1), 0, 0), 'Chest': (-1.5 * S_(t), 0, 0), 'Neck': (3 * S_(t - .1) - lean * .5, 0, 0), 'Head': (-4 * S_(t - .1) - lean * .4, 0, 0), 'Jaw': (-10 + 5 * S_(t), 0, 0), 'Tail1': (5 * S_(t - .2) - lean * .5, 0, 0), 'Tail2': (7 * S_(t - .35), 0, 0), 'Tail3': (9 * S_(t - .5), 0, 0), 'RBody': (2 * S_(t + .3) - lean * .5, 0, 0), 'RHead': (-3 * S_(t + .2), 0, 0)}
    for s, k in ((1, '.L'), (-1, '.R')):
        d['Wing1' + k] = (4 * S_(t + .25) * much, 0, s * (lift + 27 * much * S_(t + .25))); d['Wing2' + k] = (0, 0, s * (2 + 15 * much * S_(t + .08))); d['Wing3' + k] = (-5 * S_(t) * much, 0, s * (-4 + 21 * much * S_(t - .06))); d['Thigh' + k] = (8 + lean * .8 + 3 * S_(t + .1 * s), 0, 0); d['Calf' + k] = (4 * S_(t - .2), 0, 0); d['Foot' + k] = (6 + 5 * S_(t - .3), 0, 0)
    return d, [-.45 * S_(t + .22) * much, 0]
def add(d, more):
    for k, v in more.items(): d[k] = tuple(np.add(d.get(k, (0, 0, 0)), v))
def idle(t): d, m = flap(t); add(d, {'Neck': (0, 4, 0)}); return d, m
def fly(t): return flap(t, 1.1, 5, 7)
def bite(t):
    b = lambda *q: keys(t, (0, 0), *q, (1, 0)); d, m = flap(t, 1.15, 8); add(d, {'Hips': (b((.3, -9), (.5, 11), (.65, 8)), 0, 0), 'Neck': (b((.3, -22), (.48, 24), (.64, 18)), b((.55, 0), (.64, 7), (.74, -7)), 0), 'Head': (b((.3, 14), (.48, -12), (.64, -8)), 0, 0), 'Jaw': (b((.3, 14), (.44, 16), (.53, -24), (.7, -20)), 0, 0), 'RBody': (b((.3, 8), (.5, -8)), 0, 0)}); return d, [m[0] + b((.3, .6), (.5, -.9), (.64, -.7)), b((.3, -1.2), (.5, 2.0), (.64, 1.6))]
def thrust(t):
    b = lambda *q: keys(t, (0, 0), *q, (1, 0)); d, m = flap(t, 1.1, 10); add(d, {'Hips': (b((.35, -6), (.52, 8), (.7, 6)), 0, b((.35, 4), (.52, -7), (.7, -6))), 'Neck': (b((.35, 4), (.52, 10)), b((.35, 6), (.52, 16), (.7, 12)), 0), 'RBody': (b((.35, -8), (.52, 24), (.68, 18)), b((.35, -20), (.52, 26), (.68, 20)), 0), 'RHead': (b((.52, -16), (.68, -12)), b((.35, 16), (.52, -22), (.68, -18)), 0), 'RArm': (b((.35, 30), (.52, -72), (.68, -62)), 0, 0), 'RFore': (b((.35, -22), (.52, 66), (.68, 58)), 0, 0),
        'Thigh.L': (b((.35, -16), (.52, -34), (.7, -26)), 0, 0), 'Thigh.R': (b((.35, -16), (.52, -34), (.7, -26)), 0, 0), 'Foot.L': (b((.52, -20)), 0, 0), 'Foot.R': (b((.52, -20)), 0, 0)}); return d, [m[0] + b((.35, .7), (.52, -.5)), b((.35, -.8), (.52, 1.3), (.7, 1.0))]

def hurt(t):       # thrown back in the air, wings up; the rider holds on
    b = lambda *q: keys(t, (0, 0), *q, (1, 0)); d, m = flap(t, 1.1, 10); add(d, {'Hips': (b((.25, -15), (.6, -5)), b((.25, 8)), b((.25, -9), (.6, 4))), 'Neck': (b((.25, -18), (.6, 9)), b((.25, 15), (.6, -5)), 0), 'Head': (b((.25, -12), (.6, 8)), b((.25, 16)), 0), 'Jaw': (b((.2, 18), (.6, 12)), 0, 0), 'RBody': (b((.25, -16), (.6, 10)), 0, b((.25, 8))), 'RHead': (b((.25, 12), (.6, -8)), 0, 0), 'RArm': (b((.25, -26)), 0, 0)})
    for s, k in ((1, '.L'), (-1, '.R')): add(d, {'Wing1' + k: (0, 0, s * b((.25, 24), (.6, 6))), 'Wing2' + k: (0, 0, s * b((.25, 14))), 'Thigh' + k: (b((.25, -18)), 0, 0)})
    return d, [m[0] + b((.25, .5), (.6, -.4)), b((.25, -1.6), (.6, -.8))]
def fall(t):       # the wings fail, both drop from the sky and lie with the wings spread out
    b = lambda *q: keys(t, (0, 0), *q); o = max(0, 1 - 4 * t); d = {k: tuple(np.array(v) * o) for k, v in flap(t)[0].items()}; add(d, {'Hips': (b((.18, -18), (.45, 16), (.56, -3), (1, 0)), b((.5, 10), (1, 12)), b((.2, -10), (.45, 13), (.56, 5), (1, 7))), 'Chest': (b((.18, -6), (.5, 2), (1, 2)), 0, 0), 'Neck': (b((.18, -22), (.45, -12), (.6, 17), (1, 15)), b((.5, 8), (1, 20)), 0), 'Head': (b((.18, -12), (.45, -10), (.62, 7), (1, 5)), b((.6, 6), (1, 14)), b((.62, -14), (1, -16))), 'Jaw': (-10 * (1 - o) + b((.15, 20), (.6, 8), (1, 6)), 0, 0),
        'Tail1': (b((.25, 12), (.5, -14), (.65, 4), (1, 3)), b((.6, 8), (1, 9)), 0), 'Tail2': (b((.25, 14), (.5, -16), (.68, 4), (1, 2)), b((.6, 12), (1, 14)), 0), 'Tail3': (b((.25, 14), (.55, -18), (.72, 4), (1, 2)), b((.6, 14), (1, 17)), 0),
        'RBody': (b((.18, -20), (.45, -26), (.6, 46), (.75, 38), (1, 42)), 0, b((.45, 0), (.62, -24), (1, -28))), 'RHead': (b((.2, 14), (.6, 24), (1, 28)), 0, 0), 'RArm': (b((.25, -50), (.62, 24), (1, 28)), 0, 0), 'RFore': (b((.3, 20), (.62, -10), (1, -12)), 0, 0)})
    for s, k in ((1, '.L'), (-1, '.R')): add(d, {'Wing1' + k: (0, s * b((.5, 6), (1, 8)), s * b((.12, 10), (.4, 56), (.6, -9), (.7, -3), (1, -6))), 'Wing2' + k: (0, 0, s * b((.4, 26), (.62, -2), (1, -3))), 'Wing3' + k: (0, 0, s * b((.4, 22), (.66, 0), (1, 2))), 'Thigh' + k: (b((.35, -24), (.56, 58), (1, 62)), 0, s * b((.56, 14), (1, 16))), 'Calf' + k: (b((.56, -30), (1, -34)), 0, 0), 'Foot' + k: (b((.56, 34), (1, 38)), 0, 0)})
    return d, [0, b((.2, -1.2), (.5, .2), (1, .4))]
def drop(n, f, skin):
    """From the height where it flies down to the ground: faster and faster, then it stays there."""
    down = lambda t: min(1, max(0, (t - .14) / .38)) ** 2
    def g(t): d, m = f(t); return d, [-down(t) * (HOVER + beast.lowest(d, skin)) + .5 * keys(t, (0, 0), (.14, 1), (.3, 0), (1, 0)), m[1]]
    return clip(n, g)
def call(t):       # rears up in the air, wings wide, and roars: the gale
    b = lambda *q: keys(t, (0, 0), *q, (1, 0)); w = b((.38, 0), (.46, 1), (.74, 1)); d, m = flap(2 * t, .8, 10); add(d, {'Hips': (b((.2, 8), (.42, -26), (.76, -23)), 0, 0), 'Neck': (b((.2, -14), (.42, 14), (.76, 12)), 3 * S_(8 * t) * w, 0), 'Head': (b((.2, 8), (.42, -6), (.76, -5)), 5 * S_(8 * t) * w, 0), 'Jaw': (b((.2, -6), (.42, 26), (.76, 24)), 0, 0), 'RBody': (b((.2, 4), (.42, 18), (.76, 16)), 0, 0), 'RArm': (b((.42, -96), (.76, -92)), 0, 0), 'RFore': (b((.42, 40), (.76, 38)), 0, 0)})
    for s, k in ((1, '.L'), (-1, '.R')): add(d, {'Wing1' + k: (0, 0, s * b((.2, -10), (.42, 14), (.76, 12))), 'Wing2' + k: (0, 0, s * b((.42, 12), (.76, 10))), 'Thigh' + k: (b((.42, -12), (.76, -10)), 0, 0)})
    return d, [m[0] + b((.2, -.4), (.42, .9), (.76, .8)), b((.42, -.5), (.76, -.4))]


if __name__ == '__main__':
    out, kept = {}, {}; beast.B, beast.AT = B, AT
    for LV, lv in enumerate(K.SIZE): m = K.unwrap(wyvern(), (0, 0, 1024, 1024), 'px'); kept[lv] = m; out['body-wyvern_' + lv] = {**{k: v for k, v in m.items() if k != 'px'}, 'idx': m['idx'].ravel()}
    rig.write(OUT + 'wyvern.glb', out, {'wyvern_idle': clip(32, idle), 'wyvern_walk': clip(26, fly), 'wyvern_strike_1': clip(30, bite), 'wyvern_strike_2': clip(32, thrust), 'wyvern_hurt': clip(17, hurt), 'wyvern_fall': drop(48, fall, beast.solid(kept['far'])), 'wyvern_call': clip(46, call)}); print('wyvern', '/'.join(str(len(m['idx'])) for m in kept.values()))
    if len(sys.argv) > 1: paint(kept, sys.argv[1])
