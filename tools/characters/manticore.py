# The Manticore: a lion with horns, skin wings and a scorpion's tail, from the owner's pictures (front, side and back in one; the large one for the wing).
#   python3 tools/characters/manticore.py TURNAROUND THREE_QUARTER     writes assets/figures/beasts/manticore.glb and manticore_near|raid|far.webp. Without pictures only the model.
# It moves like the other four-legged beasts (beast.py), with wings in place of smoke and a tail that stings. Units: 52 to a pixel of the turnaround (2000 wide), feet at 0, facing +z, its left is +x.
import os, sys, math
import numpy as np
from PIL import Image
from scipy.ndimage import binary_erosion, distance_transform_edt, label
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import beast, wyvern, rig, shared as K
from beast import fill, sample, keys, ramp, mix, S_
V = rig.V; OUT = beast.OUT; rig.SCALE = .129; U = 52; MID = 347       # the middle of the front picture
at = lambda x, y, side=0.0: V(side, (958 - y) / U, (960 - x) / U)       # a place in the side picture
LV = 0
def pick(*a): return a[LV]
# the wing: where each joint is in the large picture, and how far out, back and up it is from the shoulder
W = {'S': ((1078, 885), (.9, 0, 0)), 'E': ((893, 735), (2.6, 1.3, 1.6)), 'W': ((978, 425), (4.6, -.4, 3.2)), 'P0': ((993, 560), (4.0, .05, 2.8)), 'P1': ((1002, 685), (3.1, .45, 1.9)), 'P2': ((1045, 790), (1.9, .35, .9)),
     'K1': ((722, 203), (7.2, .1, 4.3)), 'M1': ((435, 122), (9.6, 1.4, 4.0)), 'T1': ((148, 170), (11.5, 3.5, 3.1)), 'K2': ((650, 350), (6.8, 2.0, 3.6)), 'M2': ((450, 388), (8.0, 3.7, 3.0)), 'T2': ((275, 494), (8.6, 5.7, 2.1)),
     'K3': ((705, 527), (5.6, 2.7, 2.9)), 'M3': ((590, 655), (5.7, 4.4, 2.1)), 'T3': ((542, 765), (5.5, 6.1, 1.3)), 'Q1': ((690, 748), (4.1, 5.5, 1.1)), 'Q2': ((775, 800), (3.1, 5.1, .7)), 'Q3': ((836, 880), (2.0, 4.8, .35)), 'B2': ((862, 985), (.95, 4.7, -.1)), 'B1': ((1000, 962), (.9, 2.2, .05)),
     'H': ((1016, 390), (4.75, -.95, 3.65)), 'C0': ((998, 288), (4.7, -1.25, 4.6)), 'C1': ((60, 225), (12.0, 4.5, 2.6)), 'C2': ((226, 568), (8.6, 6.6, 1.65)), 'C3': ((530, 836), (5.4, 6.9, .95))}
def wing(k, s): o, b, h = W[k][1]; return at(935, 585, s * o) + V(0, h, -b)
B = {'Hips': (None, at(1190, 670)), 'Spine': ('Hips', at(1065, 665)), 'Chest': ('Spine', at(935, 670)), 'Head': ('Chest', at(835, 600)), 'Jaw': ('Head', at(755, 618)), 'Tail1': ('Hips', at(1215, 622)), 'Tail2': ('Tail1', at(1325, 485)), 'Tail3': ('Tail2', at(1290, 255))}
for s, k in ((1, '.L'), (-1, '.R')):
    B.update({'Arm' + k: ('Chest', at(905, 680, s * 1.2)), 'Fore' + k: ('Arm' + k, at(922, 785, s * 1.22)), 'Paw' + k: ('Fore' + k, at(908, 905, s * 1.25)), 'Thigh' + k: ('Hips', at(1190, 680, s * 1.05)), 'Calf' + k: ('Thigh' + k, at(1185, 790, s * 1.15)), 'Foot' + k: ('Calf' + k, at(1262, 848, s * 1.2)), 'Wing1' + k: ('Chest', wing('S', s)), 'Wing2' + k: ('Wing1' + k, wing('E', s))})
rig.BONES, rig.NAMES, rig.AT = B, list(B), {k: v[1] for k, v in B.items()}; beast.B, beast.AT = B, rig.AT
beast.SOLES = [(b + k, V(s * 1.2, 0, (960 - x) / U)) for s, k in ((1, '.L'), (-1, '.R')) for b, w in (('Paw', (850, 925)), ('Foot', (1208, 1272))) for x in w]


# ---------------------------------------------------------------- shape
SIDE, CUT, FACE, MANE, WING, FRINGE = 0, 1, 11, 12, 13, 14       # how a corner finds its paint: side picture, the same cut out, front picture, both, large picture, front picture cut out
TRUNK = [(850, 572, 850, 755, 1.45), (900, 572, 900, 772, 1.72), (960, 594, 960, 786, 1.72), (1020, 598, 1020, 772, 1.6), (1090, 594, 1090, 748, 1.48), (1150, 595, 1145, 745, 1.5), (1198, 607, 1185, 755, 1.5), (1228, 632, 1212, 755, 1.3), (1240, 678, 1230, 745, .8)]
ARM = [(862, 640, 948, 640, .8), (868, 700, 950, 700, .85), (882, 765, 950, 762, .74), (891, 820, 944, 820, .6), (888, 880, 935, 880, .56), (868, 914, 931, 912, .7), (849, 934, 931, 930, .84), (846, 956, 926, 955, .8)]
HIND = [(1150, 628, 1218, 634, .5), (1129, 700, 1243, 705, .92), (1152, 765, 1248, 760, .82), (1180, 810, 1262, 805, .62), (1228, 848, 1281, 834, .46), (1239, 872, 1280, 870, .43), (1240, 900, 1280, 900, .5), (1212, 916, 1279, 914, .7), (1204, 934, 1276, 934, .76), (1204, 948, 1272, 948, .7)]
COAT = [(938, 560, 935, 670, 1.15), (905, 500, 900, 765, 1.95), (862, 468, 862, 788, 2.4), (815, 462, 815, 775, 2.42), (778, 474, 776, 735, 2.1), (752, 496, 752, 700, 1.55)]       # the mane
# the face as a relief of the front picture: for each height how far forward it lies (in the side picture) at these places across
ACROSS = (0, .33, .7, 1.05, 1.45, 1.95)
NARROW = {462: .6, 492: .82, 518: .95}       # and how much closer together they are at the top of the head
RELIEF = [(462, (772, 774, 780, 790, 806, 830)), (492, (732, 738, 752, 772, 794, 822)), (518, (706, 712, 731, 758, 785, 816)), (540, (692, 700, 728, 757, 784, 815)), (560, (677, 686, 716, 752, 783, 815)), (580, (673, 678, 698, 742, 782, 815)), (598, (681, 684, 702, 744, 782, 815))]
CHEEK = [(598, (744, 782, 815)), (640, (752, 786, 816)), (690, (765, 792, 820))]
TAIL = [(1195, 622, 21), (1222, 620, 25), (1250, 604, 24), (1270, 589, 17), (1284, 578, 24), (1300, 560, 24), (1309, 540, 17), (1316, 522, 24), (1324, 502, 24), (1327, 482, 17), (1331, 464, 25), (1334, 436, 25), (1333, 418, 17), (1334, 402, 24), (1332, 370, 24), (1330, 351, 15), (1324, 334, 24), (1314, 308, 24), (1306, 293, 15), (1300, 276, 22), (1282, 246, 22), (1271, 232, 15), (1260, 221, 22), (1232, 206, 21), (1217, 200, 15), (1200, 199, 22), (1158, 196, 20), (1136, 199, 14), (1122, 211, 24), (1110, 232, 27), (1106, 252, 15), (1098, 270, 9), (1080, 284, 6), (1045, 288, .6)]
def torso(x): return mix({'Chest': 1.0}, {'Spine': 1.0}, ramp(x, 960, 1060)) if x < 1060 else mix({'Spine': 1.0}, {'Hips': 1.0}, ramp(x, 1070, 1180))
def neck(x): return mix({'Head': 1.0}, {'Chest': 1.0}, .9 * ramp(x, 850, 940))
def ring(a, b, c, d, w, side=0.0, turn_=False): p, q = at(a, b, side), at(c, d, side); return (p + q) / 2, V(w, 0, 0), (p - q) / 2, V(a, b), V(c, d)
def wing_skin(k, s):
    a, b = 'Wing1' + s, 'Wing2' + s
    return {'S': {'Chest': .6, a: .4}, 'E': {a: .5, b: .5}, 'P1': {a: .4, b: .6}, 'P2': {a: .7, 'Chest': .3}, 'Q1': {b: .7, a: .3}, 'Q2': {a: .6, b: .4}, 'Q3': {a: .5, 'Chest': .25, 'Spine': .25}, 'B1': {'Chest': .7, 'Spine': .3}, 'B2': {'Spine': 1.0}}.get(k, {b: 1.0})
FAN = [('W', 'K1', 'K2'), ('W', 'K2', 'K3'), ('K1', 'M1', 'M2'), ('K1', 'M2', 'K2'), ('M1', 'T1', 'T2'), ('M1', 'T2', 'M2'), ('K2', 'M2', 'M3'), ('K2', 'M3', 'K3'), ('M2', 'T2', 'T3'), ('M2', 'T3', 'M3'), ('W', 'K3', 'E'), ('E', 'K3', 'Q1'), ('K3', 'M3', 'Q1'), ('M3', 'T3', 'Q1'), ('E', 'Q1', 'Q2'), ('E', 'Q2', 'Q3'), ('E', 'Q3', 'B1'), ('Q3', 'B2', 'B1'), ('E', 'B1', 'S'), ('W', 'P0', 'E'), ('P0', 'P1', 'E'), ('P1', 'P2', 'E'), ('P2', 'S', 'E')]
FAR_FAN = [('W', 'M1', 'M2'), ('M1', 'T1', 'T2'), ('M1', 'T2', 'M2'), ('W', 'M2', 'M3'), ('M2', 'T2', 'T3'), ('M2', 'T3', 'M3'), ('W', 'M3', 'E'), ('E', 'M3', 'Q1'), ('M3', 'T3', 'Q1'), ('E', 'Q1', 'Q3'), ('E', 'Q3', 'B2'), ('E', 'B2', 'S'), ('W', 'P1', 'E'), ('P1', 'S', 'E')]


def manticore():
    o = wyvern.Wyvern(); near, mid = LV == 0, LV < 2
    def tube(R, n, skins, how=SIDE, **k): a = len(o.how); o.tube(R, n, skins, **k); o.how[a:] = [how] * (len(o.how) - a)
    def line(*a, how=SIDE, **k): b = len(o.how); o.line(*a, **k); o.how[b:] = [how] * (len(o.how) - b)
    def sheet(P, T, skins, px, how, away, big=1.0):       # seen from one side only
        b = len(o.p); [o.raw(P, t, away, b) for t in T]; o.p += P; o.b += [rig.four(s) for s in skins]; o.px += [tuple(map(float, q)) for q in px]; o.how += [how] * len(P); o.k += [big] * len(P)
    I = pick(range(9), (0, 2, 3, 4, 6, 7, 8), (0, 2, 4, 6, 8)); tube([ring(*TRUNK[i]) for i in I], pick(14, 9, 6), [torso(TRUNK[i][0]) for i in I], caps=(False, True), sq=2.3)
    I = pick(range(6), (0, 1, 2, 3, 5), (0, 1, 3, 5)); tube([ring(*COAT[i]) for i in I], pick(16, 10, 7), [neck(COAT[i][0]) for i in I], MANE, big=1.25, sq=2.2)
    # face
    X = pick((0, 1, 2, 3, 4, 5), (0, 1, 2, 3, 5), (0, 2, 5)); Y = pick(range(7), (0, 2, 3, 5, 6), (0, 3, 6)); cols = [(-1, i) for i in X[:0:-1]] + [(1, i) for i in X]; n = len(cols); P, px = [], []
    for j in Y:
        y, z = RELIEF[j]
        for s, i in cols: a = s * ACROSS[i] * NARROW.get(y, 1); P.append(at(z[i], y, a)); px.append((MID + a * U, y if y < 592 else 592))
    quads = lambda m, n: [t for a in range(m - 1) for b in range(n - 1) for t in ((a * n + b, a * n + b + 1, (a + 1) * n + b + 1), (a * n + b, (a + 1) * n + b + 1, (a + 1) * n + b))]
    sheet(P, quads(len(Y), n), [{'Head': 1.0}] * len(P), px, FACE, at(1100, 560), 2.0)
    for s in (1, -1):       # cheeks beside the mouth, down to the mane
        P = [at(z, y, s * x) for y, Z in CHEEK for x, z in zip((1.05, 1.45, 1.95), Z)]; sheet(P, quads(3, 3), [{'Head': 1.0}] * 9, [(MID + s * x * U, y) for y, _ in CHEEK for x in (1.05, 1.45, 1.95)], FACE, at(1100, 640), 1.5)
    # upper lip from below, jaw with its white beard, the drawn mouth between them, four fangs
    J = [(0, 683, 650), (.34, 688, 651), (.62, 712, 648), (.85, 745, 640)]; J = J if mid else [J[0], J[2], J[3]]; c = [(-1, *q) for q in J[:0:-1]] + [(1, *q) for q in J]; m = len(c); f = [{'Jaw': 1.0}] * (3 * m); front = lambda s, x, y: (MID + s * x * U, y)
    P = [at(z + 16, y - 2, s * x * .93) for s, x, z, y in c] + [at(z + 14, 662, s * x) for s, x, z, y in c] + [at(z + 40, 682, s * x * .8) for s, x, z, y in c]; sheet(P, quads(3, m), f, [front(s, x * .95, 645) for s, x, z, y in c] + [front(s, x * .8, 660) for s, x, z, y in c] + [front(s, x * .6, 672) for s, x, z, y in c], FACE, at(800, 640), 1.9)
    Q = [(x, y) for y in (592, 622, 650) for x in (-.9, -.45, 0, .45, .9)]; P = [at(738 if abs(x) < .8 else 752, y, x) for x, y in Q]; sheet(P, quads(3, 5), [[{'Head': 1.0}, {'Head': .5, 'Jaw': .5}, {'Jaw': 1.0}][i // 5] for i in range(15)], [(MID + x * .66 * U, 597 + (y - 592) * .86) for x, y in Q], FACE, at(900, 620), 1.7)
    if mid:
        for s in (1, -1):
            P = [(700, 612), (728, 603), (756, 603), (756, 640), (738, 654), (702, 647)]; o.flat([at(x, y, s * (.5 + (x - 700) * .006)) for x, y in P], [(0, 1, 4), (0, 4, 5), (1, 2, 3), (1, 3, 4)], [{'Head': 1.0}] * 3 + [{'Jaw': 1.0}] * 3, P, CUT, .012, 1.4)
            for x, y, z, l, b in ((.47, 594, 694, .5, 'Head'), (.4, 650, 706, -.42, 'Jaw')):
                q = at(z, y, s * x); r = [q + .11 * V(np.sin(a), 0, np.cos(a)) for a in 2 * np.pi * np.arange(4) / 4]; u, v = MID + s * 20, 606 if l > 0 else 632; sheet(r + [q - V(0, l, 0)], [(i, (i + 1) % 4, 4) for i in range(4)], [{b: 1.0}] * 5, [(u - 2, v), (u, v), (u + 2, v), (u, v), (u, v + 6)], FACE, q)
            E = [(252, 500), (256, 478), (271, 473), (292, 486), (286, 510)]; P = [at(z, y, s * (MID - x) / U) for (x, y), z in zip(E, (796, 796, 790, 780, 784))]; px = [(MID + s * (MID - x), y) for x, y in E]; T = [(0, 1, 2), (0, 2, 3), (0, 3, 4)]; sheet(P, T, [{'Head': 1.0}] * 5, px, FACE, at(1000, 500), 1.6); c = at(828, 498, s * 1.5); sheet(P + [c], [(0, 1, 5), (1, 2, 5), (2, 3, 5), (3, 4, 5)], [{'Head': 1.0}] * 6, [(868 + i * 4, 530) for i in range(6)], SIDE, at(600, 500))
    for s in (1, -1):
        H = [(.78, 484, 782, .3, (778, 488), 15), (1.15, 458, 797, .3, (795, 467), 15), (1.5, 436, 815, .25, (820, 450), 12), (1.52, 412, 836, .17, (840, 430), 9), (1.4, 392, 847, .1, (850, 412), 5), (1.45, 372, 852, .01, (851, 395), 1)]; H = [H[i] for i in pick(range(6), (0, 1, 2, 3, 5), (0, 2, 5))]
        line([at(z, y, s * x) for x, y, z, *_ in H], [h[3] for h in H], [h[4] for h in H], [h[5] for h in H], pick(7, 5, 3), [{'Head': 1.0}] * len(H), big=1.3)
    # tips of fur below the mane, from the side and from the front
    P = [(738, 668), (862, 690), (862, 797), (738, 797)]; o.flat([at(x, y) for x, y in P], [(0, 1, 2), (0, 2, 3)], [neck(x) for x, _ in P], P, CUT, .02)
    for z, x in ((800, .62), (850, .62))[:pick(2, 1, 1)]: P = [(s * x, y) for y in (715, 822) for s in (-1, 1)]; q = [at(z, y - 6, a) for a, y in P]; f = [MID + a * U for a, _ in P]; o.flat(q, [(0, 1, 3), (0, 3, 2)], [neck(z)] * 4, [(u, y) for u, (_, y) in zip(f, P)], FRINGE, .02)
    # legs
    for s, k in ((1, '.L'), (-1, '.R')):
        g = [{'Chest': .6, 'Arm' + k: .4}, {'Arm' + k: 1.0}, {'Arm' + k: .6, 'Fore' + k: .4}, {'Fore' + k: 1.0}, {'Fore' + k: .85, 'Paw' + k: .15}] + [{'Paw' + k: 1.0}] * 3; h = [{'Hips': .6, 'Thigh' + k: .4}, {'Thigh' + k: 1.0}, {'Thigh' + k: .65, 'Calf' + k: .35}, {'Calf' + k: 1.0}, {'Calf' + k: .5, 'Foot' + k: .5}] + [{'Foot' + k: 1.0}] * 5
        for R, G, J, X in ((ARM, g, pick(range(8), (0, 1, 3, 4, 6, 7), (0, 2, 4, 7)), (1.05, 1.18, 1.22, 1.22, 1.24, 1.26, 1.28, 1.28)), (HIND, h, pick(range(10), (0, 1, 2, 4, 5, 7, 9), (0, 2, 4, 9)), (.85, .98, 1.08, 1.14, 1.2, 1.2, 1.2, 1.2, 1.2, 1.2))): tube([(*q[:3], q[3] + V(9 if 3 < i < 7 else 4, 0), q[4] - V(4, 0)) for i in J for q in [ring(*R[i], s * X[i])]], pick(10, 7, 4), [G[i] for i in J], caps=(False, True), sq=2.3)
        # wing
        N = [n for n in W if n[0] not in 'CH']; f = {n: i for i, n in enumerate(N)}; o.flat([wing(n, s) for n in N], [tuple(f[q] for q in t) for t in (FAN if mid else FAR_FAN)], [wing_skin(n, k) for n in N], [W[n][0] for n in N], WING, .03, .85)
        rod = lambda names, R_, wide, n: line([wing(q, s) for q in names], R_, [W[q][0] for q in names], wide, n, [wing_skin(q, k) for q in names], how=WING + 10)
        pts = [wing('S', s) - V(s * .3, .25, 0), (wing('S', s) + wing('E', s)) / 2, wing('E', s), (wing('E', s) + wing('W', s)) / 2, wing('W', s)]; px = [(1090, 905), (995, 805), (893, 728), (935, 590), (985, 425)]; sk = [{'Chest': .8, 'Wing1' + k: .2}, {'Wing1' + k: 1.0}, wing_skin('E', k), {'Wing2' + k: 1.0}, {'Wing2' + k: 1.0}]; i = pick(range(5), range(5), (0, 2, 4))
        line([pts[j] for j in i], [(.6, .36, .25, .22, .26)[j] for j in i], [px[j] for j in i], [(46, 42, 30, 26, 36)[j] for j in i], pick(7, 5, 3), [sk[j] for j in i], how=WING + 10)
        if mid: rod(['W', 'H', 'C0'], [.2, .17, .01], [26, 20, 2], pick(5, 3, 3))
        for n in '123': rod(['W', 'K' + n, 'M' + n, 'T' + n, 'C' + n] if near else ['T' + n, 'C' + n], [.14, .12, .11, .09, .008] if near else [.1, .01], [15, 13, 12, 11, 2] if near else [11, 2], 4 if near else 3) if mid else None
    # tail: each link swells between two joints
    I = pick(range(34), (0, 1, 3, 5, 6, 8, 9, 11, 12, 14, 15, 17, 18, 20, 21, 23, 24, 26, 27, 29, 30, 31, 33), (0, 2, 5, 8, 11, 14, 17, 20, 23, 26, 29, 31, 33)); R = []
    for i in I:
        a, b = TAIL[max(i - 1, 0)], TAIL[min(i + 1, 33)]; d = V(b[0] - a[0], b[1] - a[1]); d /= np.linalg.norm(d); g = V(d[1], -d[0]) * TAIL[i][2]; c = V(*TAIL[i][:2]); hi, lo = c + g, c - g; R.append((at(*c), V(TAIL[i][2] / U * 1.05, 0, 0), (at(*hi) - at(*lo)) / 2, hi, lo))
    tube(R, pick(8, 6, 4), [mix({'Hips': 1.0}, {'Tail1': 1.0}, ramp(i, 0, 3)) if i < 5 else mix({'Tail1': 1.0}, {'Tail2': 1.0}, ramp(i, 7, 12)) if i < 15 else mix({'Tail2': 1.0}, {'Tail3': 1.0}, ramp(i, 17, 23)) for i in I], caps=(False, False), sq=2.3)
    return o.done()


# ---------------------------------------------------------------- paint
def paint(m, paths):
    turn_, large = (np.array(Image.open(p).convert('RGB')).astype(float) for p in paths)
    def ready(a, n): paper = a.min(2) > 224; lab, _ = label(a.min(2) > 212); size = np.bincount(lab.ravel()); size[0] = 0; return paper, lab == size.argmax(), fill(a, binary_erosion(~paper, iterations=n))
    Y, X = np.mgrid[:1125, :2000]; tail = (X > 1250) & (X < 1330) & (Y > 495) & (Y < 592) & (turn_[..., 0] - turn_[..., 1] > 22); tail = ~binary_erosion(~tail, iterations=3); turn_ = np.where(tail[..., None], fill(turn_, ~tail), turn_)       # the wing's finger across the tail
    _, out, body = ready(turn_, 3); paper, air, skin = ready(large, 4); hole = large.min(2) > 246
    for lv, small in K.SIZE.items():
        N = 2 * small if lv != 'near' else small; pic = np.zeros((N, N, 4)); p_ = m[lv]; P, pos, nor = K.texels(p_, N); nor /= np.maximum(np.linalg.norm(nor, axis=1), 1e-6)[:, None]; _, _, e = K.texels({**p_, 'n': p_['px']}, N); how = np.round(e[:, 2]).astype(int); q = pos / rig.SCALE; col = np.zeros((len(P), 4)); col[:, 3] = 255; x, y = e[:, 0], e[:, 1]
        k = how == SIDE; col[k, :3] = sample(body, x[k], y[k]); k = how == FACE; col[k, :3] = sample(body, x[k], y[k])
        for k, mid, way, n in (((how == SIDE) & (q[:, 2] < -3) & (y > 628) & (x < 1284), 1660, -1, nor[:, 2]), ((how == SIDE) & (q[:, 2] > 0) & (y > 700) & (x < 952), MID, 1, nor[:, 2])): t = np.clip((n[k] * way - .5) / .3, 0, 1)[:, None]; col[k, :3] = col[k, :3] * (1 - t) + sample(body, mid + way * q[k, 0] * U, 958 - q[k, 1] * U) * t       # legs seen from behind and from the front
        k = how == MANE; c = sample(body, np.clip(838 + (x[k] - 752) * .5, 838, 935), y[k]); t = np.clip((nor[k, 2] - .4) / .3, 0, 1)[:, None]; col[k, :3] = c * (1 - t) + sample(body, MID + q[k, 0] * U, 958 - q[k, 1] * U) * t
        for h, a, none in ((CUT, turn_, out), (FRINGE, turn_, out), (WING, large, air | hole)): k = how == h; i, j = np.clip(y[k].round().astype(int), 0, a.shape[0] - 1), np.clip(x[k].round().astype(int), 0, 1999); c = sample(a, x[k], y[k]); light = c.min(1) > 205; col[k, :3] = np.where(light[:, None], sample(skin if h == WING else body, x[k], y[k]), c); col[k, 3] = 255. * ~(none[i, j] | light & (h != WING))
        k = how == WING + 10; col[k, :3] = sample(skin, x[k], y[k])
        P = np.clip(P, 0, N - 1); got = np.zeros((N, N), bool); pic[P[:, 1], P[:, 0]] = col; got[P[:, 1], P[:, 0]] = True; i = distance_transform_edt(~got, return_distances=False, return_indices=True); pic = pic[i[0], i[1]]; pic = pic if N == small else pic.reshape(small, 2, small, 2, 4).mean((1, 3)); Image.fromarray(np.uint8(np.clip(pic, 0, 255).round()), 'RGBA').save(OUT + 'manticore_' + lv + '.webp', quality=92, method=4, exact=True)


# ---------------------------------------------------------------- movements: those of beast.py, with these wings and this tail
def flow(t, much=1.0):
    d = {'Tail1': (3 * S_(t), 5 * S_(t), 0), 'Tail2': (4 * S_(t - .15), 6 * S_(t - .15), 0), 'Tail3': (6 * S_(t - .3), 7 * S_(t - .3), 0)}
    for s, k in ((1, '.L'), (-1, '.R')): d['Wing1' + k] = (2 * S_(t), 0, s * (2 + 5 * much ** 1.6 * S_(t))); d['Wing2' + k] = (0, s * 4 * S_(t - .15), s * (-4 + 7 * much ** 1.3 * S_(t - .18)))
    return d
beast.flow = flow
def sting(t):
    b = lambda *q: keys(t, (0, 0), *q, (1, 0)); d = flow(t, 1.8); hip = b((.32, -4), (.5, 9), (.66, 7)); leg = b((.32, -8), (.5, 12), (.66, 9))
    d.update({'Hips': (hip, 0, 0), 'Chest': (b((.32, 3), (.5, 4)), 0, 0), 'Head': (4 + b((.32, -6), (.5, 12), (.66, 9)), 0, 0), 'Jaw': (3 + b((.32, 12), (.5, 16)), 0, 0), 'Tail1': (b((.32, -16), (.5, 34), (.64, 30)), 0, 0), 'Tail2': (b((.32, -20), (.5, 42), (.64, 36)), 0, 0), 'Tail3': (b((.32, 24), (.5, -38), (.64, -30)), 0, 0)})
    for k in ('.L', '.R'): d['Arm' + k] = (leg * .8 - hip, 0, 0); d['Fore' + k] = (-b((.5, 14), (.66, 10)), 0, 0); d['Paw' + k] = (b((.5, 6), (.66, 4)), 0, 0); d['Thigh' + k] = (leg * .4 - hip, 0, 0); d['Foot' + k] = (-leg * .3, 0, 0)
    return d, (0, b((.32, -.5), (.5, .9), (.66, .7)))


if __name__ == '__main__':
    out, kept = {}, {}
    for LV, lv in enumerate(K.SIZE): m = K.unwrap(manticore(), (0, 0, 1024, 1024), 'px'); kept[lv] = m; out['body-manticore_' + lv] = {**{k: v for k, v in m.items() if k != 'px'}, 'idx': m['idx'].ravel()}
    rig.write(OUT + 'manticore.glb', out, {'manticore_idle': beast.clip(90, beast.stand), 'manticore_walk': beast.clip(50, beast.run(.42, .6, .2, .9)), 'manticore_strike_1': beast.clip(30, beast.bite), 'manticore_strike_2': beast.clip(34, sting), **beast.once('manticore', kept['far'])}); print('manticore', '/'.join(str(len(m['idx'])) for m in kept.values()))
    if len(sys.argv) > 2: paint(kept, sys.argv[1:])
