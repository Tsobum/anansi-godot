# The Giant Scorpion, from the owner's picture with front, side and back. The Fire Ranger's familiar is the same one dyed red (bodies.gd).
#   python3 tools/characters/scorpion.py TURNAROUND     writes assets/figures/beasts/scorpion.glb and scorpion_near|raid|far.webp. Without a picture only the model.
# Eight legs that turn at the body, two claws with a finger that snaps, a tail of four joints. Units: 57 to a pixel of the turnaround (2000 wide), feet at 0, facing +z, its left is +x.
import os, sys, math
import numpy as np
from PIL import Image
from scipy.ndimage import binary_erosion, distance_transform_edt, label
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import beast, wyvern, rig, shared as K
from beast import fill, sample, keys, ramp, mix, S_
V = rig.V; OUT = beast.OUT; rig.SCALE = .129; U = 57; MID, FLOOR, ZERO = 341, 935, 1060       # the middle of the front picture; the ground and the middle of the body in the side picture
at = lambda x, y, side=0.0: V(side / U, (FLOOR - y) / U, (ZERO - x) / U)       # a place in the side picture, side in pixels
LV = 0
def pick(*a): return a[LV]
# the body: upper and lower edge in the side picture, half its width, and the height of the same place in the front picture
TRUNK = [((889, 722), (893, 748), 24, 757), ((912, 696), (914, 764), 50, 745), ((950, 684), (952, 776), 66, 725), ((1000, 680), (1000, 782), 74, 704), ((1042, 679), (1046, 788), 76, 686), ((1076, 668), (1086, 794), 80, 668), ((1113, 651), (1132, 797), 83, 648),
         ((1150, 632), (1188, 775), 84, 622), ((1186, 598), (1240, 733), 80, 592), ((1224, 560), (1286, 688), 69, 560), ((1248, 534), (1311, 612), 53, 530), ((1268, 524), (1314, 548), 37, 508)]
FRONT = [(505, 44), (530, 54), (560, 66), (600, 77), (650, 80), (690, 73), (725, 72), (745, 58), (757, 34)]       # half the width of the front picture at these heights
# the tail: middle and half its width, each link between two narrow joints
TAIL = [(1291, 536, 24), (1293, 526, 29), (1297, 505, 32), (1300, 482, 29), (1301, 468, 20), (1302, 459, 27), (1303, 434, 30), (1302, 408, 27), (1301, 396, 19), (1298, 385, 28), (1290, 357, 33), (1277, 329, 28), (1271, 318, 18), (1266, 309, 27), (1249, 284, 32), (1229, 264, 27), (1221, 258, 17),
        (1211, 257, 24), (1167, 253, 29), (1122, 244, 23), (1105, 244, 14), (1097, 258, 22), (1085, 285, 28), (1086, 310, 19), (1092, 326, 9), (1082, 345, 5), (1057, 357, .6)]
# the claw as seen from the side: upper and lower edge, half its thickness; and its lower finger
PALM = [((897, 832), (892, 866), 20), ((880, 786), (880, 884), 33), ((842, 772), (838, 893), 41), ((800, 780), (796, 884), 36), ((767, 796), (770, 858), 25), ((735, 814), (735, 850), 17), ((700, 823), (700, 841), 10), ((667, 826), (667, 829), .8)]
FINGER = [((812, 866), (806, 888), 13), ((780, 864), (780, 897), 16), ((738, 873), (738, 904), 12), ((702, 880), (702, 897), 8), ((668, 880), (668, 884), .8)]
aside = lambda x: float(np.interp(x, [667, 800, 900], [118, 182, 206]))
ARM = [((958, 758), 48, (290, 790), 24), ((948, 750), 92, (250, 774), 29), ((936, 748), 132, (212, 764), 27), ((930, 752), 152, (188, 757), 19), ((922, 760), 172, (160, 756), 27), ((908, 790), 200, (122, 768), 29), ((900, 822), 207, (103, 790), 22), ((892, 846), 206, (96, 800), 20)]       # side picture, how far aside, its place in the front picture, half its width
# legs, from the front: where they leave the body, which way (degrees from straight ahead), how long
LEGS = [(962, 42, .86), (1002, 76, .96), (1046, 106, 1.06), (1092, 138, 1.2)]
SHAPE = [(0, 772, 20, (1150, 770), 19), (62, 722, 18, (1192, 742), 18), (104, 706, 17, (1226, 738), 17), (122, 716, 13, (1241, 752), 14), (160, 786, 14, (1279, 797), 15), (178, 838, 10, (1293, 850), 11), (192, 905, 8, (1302, 882), 9), (222, 933, 2, (1344, 893), 6)]       # how far out, height, half its width; the same in the side picture
def leg(i, s, j): x, a, l = LEGS[i]; a = math.radians(a); d, y = SHAPE[j][:2]; d = 58 + d * l; return at(x - (d - 58) * math.cos(a), y, s * (58 + (d - 58) * math.sin(a)))
B = {'Hips': (None, at(1060, 740)), 'Rear': ('Hips', at(1120, 730)), 'Tail1': ('Rear', at(1290, 532)), 'Tail2': ('Tail1', at(1302, 396)), 'Tail3': ('Tail2', at(1221, 258)), 'Tail4': ('Tail3', at(1105, 244))}
for s, k in ((1, '.L'), (-1, '.R')):
    B.update({'Claw' + k: ('Hips', at(955, 757, s * 56)), 'Hand' + k: ('Claw' + k, at(900, 830, s * 206)), 'Finger' + k: ('Hand' + k, at(800, 870, s * 182))})
    for i in range(4): B['Leg%d' % i + k] = ('Hips', leg(i, s, 0))
rig.BONES, rig.NAMES, rig.AT = B, list(B), {k: v[1] for k, v in B.items()}; beast.B, beast.AT = B, rig.AT; beast.LIGHT += ('Leg', 'Claw', 'Hand', 'Finger')
beast.SOLES = [('Leg%d' % i + k, leg(i, s, 7)) for i in range(4) for s, k in ((1, '.L'), (-1, '.R'))]


# ---------------------------------------------------------------- shape
PLAIN, BACK = 0, 1       # how a corner finds its paint: as given, or the body: side picture with the front one on top
def scorpion():
    o = wyvern.Wyvern()
    def tube(R, n, skins, how=PLAIN, **k): a = len(o.how); o.tube(R, n, skins, **k); o.how[a:] = [how] * (len(o.how) - a)
    def rod(M, R, px, wide, n, skins, side, tip=True, big=1.0):       # like line(), but always the same side up, so that no link is twisted
        c, px = [V(*q) for q in M], [V(*q) for q in px]; rings = []
        for i in range(len(c)):
            a, b = max(i - 1, 0), min(i + 1, len(c) - 1); d = c[b] - c[a]; d /= np.linalg.norm(d); e = px[b] - px[a]; e /= max(np.linalg.norm(e), 1e-6); x = side - d * (side @ d); x /= np.linalg.norm(x); g = V(-e[1], e[0]) * wide[i]; rings.append((c[i], x * R[i], np.cross(d, x) * R[i], px[i] + g, px[i] - g))
        o.tube(rings, n, skins, (False, tip), big)
    ring = lambda a, b, w, side=0.0: ((at(*a, side) + at(*b, side)) / 2, V(w / U, 0, 0), (at(*a) - at(*b)) / 2, V(*a), V(*b))
    I = pick(range(12), (0, 1, 3, 4, 6, 8, 9, 11), (0, 1, 4, 7, 9, 11)); tube([ring(*TRUNK[i][:3]) for i in I], pick(14, 9, 6), [mix({'Hips': 1.0}, {'Rear': 1.0}, ramp(i, 4.5, 8)) for i in I], BACK, caps=(True, False), big=1.15, sq=2.35)
    def tail_skin(i): return mix({'Rear': 1.0}, {'Tail1': 1.0}, ramp(i, 0, 2)) if i < 6 else mix({'Tail1': 1.0}, {'Tail2': 1.0}, ramp(i, 7, 9)) if i < 13 else mix({'Tail2': 1.0}, {'Tail3': 1.0}, ramp(i, 15, 17)) if i < 19 else mix({'Tail3': 1.0}, {'Tail4': 1.0}, ramp(i, 19, 21))
    I = pick(range(27), (0, 1, 3, 4, 5, 7, 8, 9, 11, 12, 13, 15, 16, 17, 19, 20, 22, 23, 26), (0, 2, 4, 6, 8, 10, 12, 14, 16, 18, 20, 22, 26)); rod([at(*TAIL[i][:2]) for i in I], [TAIL[i][2] / U for i in I], [TAIL[i][:2] for i in I], [TAIL[i][2] * .93 for i in I], pick(8, 6, 4), [tail_skin(i) for i in I], V(1, 0, 0), big=1.1)
    for s, k in ((1, '.L'), (-1, '.R')):
        I = pick(range(8), (0, 2, 3, 5, 7), (0, 3, 5, 7)); o.line([at(*ARM[i][0], s * ARM[i][1]) for i in I], [ARM[i][3] / U for i in I], [ARM[i][2] for i in I], [ARM[i][3] * .9 for i in I], pick(8, 6, 4), [mix({'Claw' + k: 1.0}, {'Hand' + k: 1.0}, ramp(i, 5, 7)) for i in I], tip=False)
        I = pick(range(8), (0, 1, 2, 4, 6, 7), (0, 2, 4, 7)); tube([ring(*PALM[i], s * aside(PALM[i][0][0])) for i in I], pick(10, 7, 5), [{'Hand' + k: 1.0}] * len(I), big=1.25)
        I = pick(range(5), (0, 1, 2, 4), (0, 2, 4)); tube([ring(*FINGER[i], s * aside(FINGER[i][0][0])) for i in I], pick(7, 5, 3), [{'Finger' + k: 1.0}] * len(I), caps=(False, True), big=1.2)
        if LV < 2: o.line([at(x, y, s * w) for x, y, w in ((918, 722, 22), (884, 738, 20), (874, 766, 13), (882, 788, 6))], [26 / U, 23 / U, 14 / U, 1 / U], [(326, 752), (328, 768), (332, 788), (336, 808)], [12, 12, 8, 3], pick(6, 4), [{'Hips': 1.0}] * 4)       # the jaws
        for i in range(4):
            J = pick(range(8), (0, 2, 4, 6, 7), (0, 2, 4, 7)); w = math.radians(LEGS[i][1]); rod([leg(i, s, j) for j in J], [SHAPE[j][2] / U for j in J], [SHAPE[j][3] for j in J], [SHAPE[j][4] * .9 for j in J], pick(6, 4, 3), [mix({'Hips': 1.0}, {'Leg%d' % i + k: 1.0}, .4 + .6 * ramp(j, 0, 1)) for j in J], V(math.cos(w), 0, -s * math.sin(w)))
    return o.done()


# ---------------------------------------------------------------- paint
def paint(m, path):
    a = Image.open(path).convert('RGB'); a = np.array(a.resize((2000, round(a.height * 2000 / a.width)), Image.LANCZOS)).astype(float); lab, _ = label(a.min(2) < 232); size = np.bincount(lab.ravel()); size[0] = 0; on = np.isin(lab, np.argsort(size)[-3:]); body = fill(a, binary_erosion(on, iterations=3))
    C = np.array([((p[0] + q[0]) / 2, (p[1] + q[1]) / 2) for p, q, _, _ in TRUNK]); W = np.array([t[2] for t in TRUNK]); F = np.array([t[3] for t in TRUNK], float); UP = np.array([(p[0] - q[0], p[1] - q[1]) for p, q, _, _ in TRUNK], float); UP /= np.linalg.norm(UP, axis=1)[:, None]
    for lv, small in K.SIZE.items():
        N = 2 * small if lv != 'near' else small; pic = np.zeros((N, N, 4)); p_ = m[lv]; P, pos, nor = K.texels(p_, N); nor /= np.maximum(np.linalg.norm(nor, axis=1), 1e-6)[:, None]; _, _, e = K.texels({**p_, 'n': p_['px']}, N); how = np.round(e[:, 2]).astype(int); q = pos / rig.SCALE
        col = np.zeros((len(P), 4)); col[:, 3] = 255; col[:, :3] = sample(body, e[:, 0], e[:, 1])
        k = how == BACK; sx, sy = ZERO - q[k, 2] * U, FLOOR - q[k, 1] * U; g = np.stack([sx, sy], 1); best, t_ = np.full(len(g), 1e9), np.zeros(len(g))       # where along the body
        for i in range(len(C) - 1): d = C[i + 1] - C[i]; t = np.clip((g - C[i]) @ d / (d @ d), 0, 1); far = np.linalg.norm(g - C[i] - t[:, None] * d, axis=1); w = far < best; best[w] = far[w]; t_[w] = i + t[w]
        I = np.arange(len(C)); fy = np.interp(t_, I, F); half = np.interp(fy, *zip(*FRONT)); u = q[k, 0] * U / np.interp(t_, I, W); up = -nor[k, 2] * np.interp(t_, I, UP[:, 0]) - nor[k, 1] * np.interp(t_, I, UP[:, 1])
        top = np.clip((up - .3) / .4, 0, 1)[:, None]; low = np.clip(-up * 2 - .6, 0, .45)[:, None]; col[k, :3] = (sample(body, e[k, 0], e[k, 1]) * (1 - top) + sample(body, MID + np.clip(u, -1, 1) * half * .95, fy) * top) * (1 - low)
        rear = (np.clip((-nor[k, 2] - .25) / .4, 0, 1) * np.clip((.35 - up) / .3, 0, 1) * np.clip((t_ - 5.5) / 1.5, 0, 1))[:, None]; col[k, :3] = col[k, :3] * (1 - rear) + sample(body, 1665 - q[k, 0] * U * .97, np.clip(sy, 556, 806)) * rear       # from behind: the back picture
        P = np.clip(P, 0, N - 1); got = np.zeros((N, N), bool); pic[P[:, 1], P[:, 0]] = col; got[P[:, 1], P[:, 0]] = True; i = distance_transform_edt(~got, return_distances=False, return_indices=True); pic = pic[i[0], i[1]]; pic = pic if N == small else pic.reshape(small, 2, small, 2, 4).mean((1, 3)); Image.fromarray(np.uint8(np.clip(pic, 0, 255).round()), 'RGBA').save(OUT + 'scorpion_' + lv + '.webp', quality=92, method=4, exact=True)


# ---------------------------------------------------------------- movements
def turned(w):
    """A turn about any axis (degrees), as pose() puts it together: y, x, z."""
    n = np.linalg.norm(w)
    if n < 1e-6: return 0, 0, 0
    u, t = w / n, math.radians(n); X = np.array([[0, -u[2], u[1]], [u[2], 0, -u[0]], [-u[1], u[0], 0]]); R = np.eye(3) + math.sin(t) * X + (1 - math.cos(t)) * X @ X
    return math.degrees(math.asin(np.clip(-R[1, 2], -1, 1))), math.degrees(math.atan2(R[0, 2], R[2, 2])), math.degrees(math.atan2(R[1, 0], R[1, 1]))
def step(i, s, lift, ahead=0.0): a = math.radians(LEGS[i][1]); return turned(np.cross(V(s * math.sin(a), 0, math.cos(a)), V(0, 1, 0)) * lift + V(0, -s * ahead, 0))       # lift: the foot goes up, ahead: and forward
def flow(t, much=1.0):
    d = {'Rear': (1.5 * much * S_(t), 2 * much * S_(t + .1), 0), 'Tail1': (3 * much * S_(t - .1), 4 * much * S_(t), 0), 'Tail2': (4 * much * S_(t - .22), 3 * much * S_(t - .1), 0), 'Tail3': (5 * much * S_(t - .34), 0, 0), 'Tail4': (7 * much * S_(t - .46), 0, 0)}
    for s, k in ((1, '.L'), (-1, '.R')): u = S_(t + (.3 if s < 0 else 0)); d['Claw' + k] = (-2.5 * much * u, s * 3 * much * u, 0); d['Hand' + k] = (2 * much * u, 0, 0); d['Finger' + k] = (5 + 6 * u, 0, 0)
    return d
def snap(d, k, s, up, out, hand, open_): d['Claw' + k] = (-up, s * out, 0); d['Hand' + k] = (hand, 0, 0); d['Finger' + k] = (open_, 0, 0)
def stand(t): return {**flow(t), 'Hips': (.8 * S_(t), 0, 0)}, (.05 * S_(t), 0)
def walk(t):
    d = {**flow(t, 1.5), 'Hips': (1.2 * S_(2 * t), 2 * S_(t), 1.5 * S_(t + .1))}
    for i in range(4):
        for s, k in ((1, '.L'), (-1, '.R')): u = (t + .5 * ((i + (s < 0)) % 2) + .06 * i) % 1; g = 17 - 34 * u / .6 if u < .6 else -17 + 34 * beast.ease((u - .6) / .4); d['Leg%d' % i + k] = step(i, s, 20 * math.sin(math.pi * (u - .6) / .4) if u > .6 else 0, g)
    return d, (0, 0)
def brace(d, hip, fwd):       # the feet stay where they are while the body leans
    for i in range(4):
        for s, k in ((1, '.L'), (-1, '.R')): d['Leg%d' % i + k] = step(i, s, 0, -fwd * 10)
def sting(t):       # leans back, then the tail whips over the head
    b = lambda *q: keys(t, (0, 0), *q, (1, 0)); d = flow(t, .6); f = b((.34, -.7), (.5, .9), (.64, .8)); d.update({'Hips': (b((.34, -7), (.5, 8), (.64, 7)), 0, 0), 'Rear': (b((.34, -12), (.5, 22), (.64, 20)), 0, 0), 'Tail1': (b((.34, -22), (.5, 52), (.64, 47)), 0, 0), 'Tail2': (b((.34, -10), (.5, 12), (.64, 9)), 0, 0), 'Tail3': (b((.34, 22), (.5, -20), (.64, -17)), 0, 0), 'Tail4': (b((.34, 20), (.5, -42), (.64, -36)), 0, 0)})
    brace(d, 0, f)
    for s, k in ((1, '.L'), (-1, '.R')): snap(d, k, s, b((.34, 16), (.5, 4)), b((.34, 16), (.5, 24)), b((.34, -6)), 5 + b((.34, 20), (.5, 8)))
    return d, (0, f)
def pinch(t):       # both claws wide open, then together
    b = lambda *q: keys(t, (0, 0), *q, (1, 0)); d = flow(t, .8); f = b((.32, -.6), (.5, 1.3), (.66, 1.0)); d.update({'Hips': (b((.32, -5), (.5, 3)), 0, 0), 'Rear': (b((.32, 7), (.5, -5)), 0, 0), 'Tail1': (b((.32, 8), (.5, -12)), 0, 0)}); brace(d, 0, f)
    for s, k in ((1, '.L'), (-1, '.R')): snap(d, k, s, b((.32, 22), (.5, 6), (.66, 5)), b((.32, 30), (.5, -17), (.66, -14)), b((.32, -12), (.5, 2)), 5 + b((.32, 27), (.46, 24), (.55, -7), (.7, -6)))
    return d, (0, f)
def hurt(t):
    b = lambda *q: keys(t, (0, 0), *q, (1, 0)); d = flow(t, 1.2); f = b((.25, -1.2), (.6, -.6)); d.update({'Hips': (b((.25, -9), (.6, 3)), b((.25, 9)), b((.25, -5))), 'Rear': (b((.25, -8)), b((.25, 10), (.6, -4)), 0), 'Tail1': (b((.25, -24), (.6, 8)), b((.25, 14)), 0), 'Tail2': (b((.25, -14), (.6, 8)), 0, 0), 'Tail3': (b((.3, -22), (.65, 10)), 0, 0), 'Tail4': (b((.3, -26), (.65, 12)), 0, 0)}); brace(d, 0, f)
    for s, k in ((1, '.L'), (-1, '.R')): snap(d, k, s, b((.25, 24), (.6, 6)), b((.25, 14)), b((.25, -16)), 5 + b((.25, 22)))
    return d, (0, f)
def fall(t):       # the legs give way, it drops on its belly, claws open and the tail falls to one side
    b = lambda *q: keys(t, (0, 0), *q); d = flow(t, max(0, 1 - 2 * t)); d.update({'Hips': (b((.2, -7), (.5, 2), (1, 2)), b((.5, 8), (1, 9)), b((.25, 7), (.5, -5), (.65, -2), (1, -3))), 'Rear': (b((.25, -6), (.7, -12), (.8, -9), (1, -10)), b((.7, -8), (1, -9)), b((.7, 14), (1, 15))), 'Tail1': (b((.25, -16), (.75, -24), (1, -25)), b((.75, -12), (1, -12)), b((.25, -8), (.75, 62), (.85, 56), (1, 59))), 'Tail2': (b((.25, -12), (.78, -16), (1, -16)), 0, b((.8, 12), (1, 12))), 'Tail3': (b((.3, 12), (.8, -18), (1, -18)), 0, b((.8, 8), (1, 8))), 'Tail4': (b((.3, 16), (.85, -20), (1, -20)), 0, 0)})
    for s, k in ((1, '.L'), (-1, '.R')):
        snap(d, k, s, b((.22, 20), (.55, 27), (.68, 24), (1, 25)), b((.55, 16), (1, 17)), b((.22, -14), (.6, 20), (1, 21)), 5 + b((.22, 20), (.7, 16), (1, 16)))
        for i in range(4): u = 1 + .25 * ((i * 3 + (s < 0)) % 3); d['Leg%d' % i + k] = step(i, s, b((.2, 6), (.5, 30 * u), (.64, 26 * u), (1, 28 * u)), b((.5, (i - 1.5) * -9), (1, (i - 1.5) * -9)))
    return d, (0, b((.25, -.5), (1, -.5)))
def call(t):       # claws high and wide, the tail trembles
    b = lambda *q: keys(t, (0, 0), *q, (1, 0)); w = b((.35, 0), (.45, 1), (.75, 1)); d = flow(t, .8); d.update({'Hips': (b((.4, -12), (.76, -11)), 0, 0), 'Rear': (b((.4, 10), (.76, 9)), 0, 0), 'Tail1': (b((.4, -10), (.76, -9)), 4 * S_(8 * t) * w, 0), 'Tail3': (6 * S_(8 * t) * w, 0, 0), 'Tail4': (9 * S_(8 * t - .2) * w, 0, 0)}); brace(d, 0, 0)
    for s, k in ((1, '.L'), (-1, '.R')): snap(d, k, s, b((.4, 34), (.76, 32)), b((.4, 26), (.76, 25)), b((.4, -22), (.76, -20)), 14 + 11 * S_(4 * t) * w)
    return d, (0, 0)


if __name__ == '__main__':
    out, kept = {}, {}
    for LV, lv in enumerate(K.SIZE): m = K.unwrap(scorpion(), (0, 0, 1024, 1024), 'px'); kept[lv] = m; out['body-scorpion_' + lv] = {**{k: v for k, v in m.items() if k != 'px'}, 'idx': m['idx'].ravel()}
    rig.write(OUT + 'scorpion.glb', out, {'scorpion_idle': beast.clip(90, stand), 'scorpion_walk': beast.clip(30, walk), 'scorpion_strike_1': beast.clip(30, sting), 'scorpion_strike_2': beast.clip(30, pinch), **beast.once('scorpion', kept['far'], hurt, fall, call)}); print('scorpion', len(B), 'bones', '/'.join(str(len(m['idx'])) for m in kept.values()))
    if len(sys.argv) > 1: paint(kept, sys.argv[1])
