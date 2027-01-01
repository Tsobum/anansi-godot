# Kosmik the Mind Horror: a great squid that stands on its arms, from the owner's picture with front, side and back.
#   python3 tools/characters/kosmik.py TURNAROUND     writes assets/figures/beasts/kosmik.glb and kosmik_near|raid|far.webp. Without a picture only the model.
# Eight arms round a body (four stand, two curl, two are raised), six feelers round the beak. Units: 74 to a pixel of the turnaround (2000 wide), feet at 0, facing +z, its left is +x.
import os, sys, math
import numpy as np
from PIL import Image
from scipy.ndimage import binary_erosion, distance_transform_edt, label
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import beast, wyvern, rig, shared as K
from beast import fill, sample, keys, ramp, mix, S_
V = rig.V; OUT = beast.OUT; rig.SCALE = .129; U = 74; MID, BACK = 380, 1622       # the middle of the front and of the back picture
at = lambda x, y, side=0.0: V(side / U, (998 - y) / U, (985 - x) / U)       # a place in the side picture, side in pixels
LV = 0
def pick(*a): return a[LV]
# arms: the two edges (skin, suckers) as drawn in the front picture, from the body to the tip
STAND = [((318, 560), (372, 560)), ((296, 605), (352, 605)), ((275, 650), (347, 650)), ((267, 700), (334, 700)), ((270, 750), (332, 750)), ((284, 800), (350, 800)), ((309, 850), (366, 845)), ((325, 900), (371, 895)), ((322, 938), (364, 945)), ((302, 966), (338, 982)), ((284, 970), (284, 999)), ((268, 958), (252, 984)), ((265, 938), (244, 950)), ((270, 923), (256, 914)), ((281, 919), (279, 906)), ((289, 929), (298, 918)), ((291, 938), (294, 938))]
CURL = [((262, 545), (320, 590)), ((235, 560), (290, 625)), ((180, 610), (243, 645)), ((130, 650), (190, 685)), ((105, 700), (157, 712)), ((101, 750), (152, 752)), ((118, 800), (155, 795)), ((150, 833), (178, 813)), ((193, 843), (200, 822)), ((228, 827), (217, 806)), ((239, 796), (224, 790)), ((228, 769), (215, 777)), ((210, 762), (207, 772)), ((197, 774), (201, 777))]
RAISE = [((280, 500), (290, 590)), ((250, 507), (255, 592)), ((222, 534), (212, 603)), ((195, 540), (172, 592)), ((172, 522), (135, 568)), ((163, 495), (116, 535)), ((171, 468), (114, 498)), ((189, 436), (135, 458)), ((200, 405), (168, 425)), ((201, 377), (178, 393)), ((192, 354), (174, 371)), ((170, 341), (162, 357)), ((143, 339), (146, 357)), ((118, 352), (128, 364)), ((109, 376), (119, 375)), ((116, 398), (125, 387)), ((135, 405), (135, 395)), ((143, 395), (141, 393))]
ARMS = {'A': (STAND, 33, 52, (560, 830)), 'B': (CURL, 78, -6, (590, 740)), 'C': (STAND, 146, 56, (560, 830)), 'D': (RAISE, 112, -14, None)}       # profile, degrees from straight ahead, how much further out than drawn
def out(k, s, p, more=0.0): a = math.radians(ARMS[k][1]); r = MID - p[0] + ARMS[k][2] * min(max((p[1] - 560) / 140, 0), 1) * (k in 'AC') + (ARMS[k][2] if k in 'BD' else 0); return V(s * r * math.sin(a) / U, (998 - p[1]) / U, r * math.cos(a) / U)
mid = lambda k, i: (V(*ARMS[k][0][i][0]) + V(*ARMS[k][0][i][1])) / 2
FEWER = {'A': ([0, 2, 4, 6, 7, 8, 9, 10, 11, 12, 14], [0, 3, 5, 7, 9, 11, 13]), 'B': ([0, 2, 3, 5, 7, 8, 9, 10, 11, 12], [0, 3, 5, 7, 9, 11]), 'D': ([0, 2, 4, 5, 7, 9, 11, 12, 13, 14, 16], [0, 3, 5, 8, 11, 13, 15])}; FEWER['C'] = FEWER['A']
JOINTS = {'A': (1, 5), 'B': (1, 5), 'C': (1, 5), 'D': (2, 6, 10)}
B = {'Hips': (None, at(985, 560)), 'Head': ('Hips', at(975, 425)), 'Mantle': ('Head', at(1020, 300))}
for s, k in ((1, '.L'), (-1, '.R')):
    B['Feel' + k] = ('Head', at(878, 425, s * 48))
    for a, J in JOINTS.items():
        for n, i in enumerate(J): B[a + str(n + 1) + k] = (a + str(n) + k if n else 'Hips', out(a, s, mid(a, i)))
rig.BONES, rig.NAMES, rig.AT = B, list(B), {k: v[1] for k, v in B.items()}; beast.B, beast.AT = B, rig.AT; beast.LIGHT += ('A', 'B', 'C', 'D')
beast.SOLES = [(a + '2' + k, out(a, s, p)) for a in 'AC' for s, k in ((1, '.L'), (-1, '.R')) for p in ((284, 998), (340, 984), (250, 984))]


# ---------------------------------------------------------------- shape
SIDE, FACE, REAR, HEAD, PLAIN = 0, 1, 2, 3, 4       # how a corner finds its paint: as given (any view), front picture, back picture evenly round, side picture with the front one in the middle
SKULL = [(833, 345, 392, 20), (848, 314, 412, 34), (876, 268, 420, 46), (912, 228, 424, 68), (948, 198, 422, 92), (988, 172, 418, 108), (1032, 155, 410, 124), (1080, 148, 406, 132), (1128, 157, 398, 128), (1165, 178, 368, 106), (1193, 196, 322, 72), (1216, 214, 254, 24)]
BODY = [(972, 385, 50), (980, 420, 58), (985, 455, 72), (985, 495, 90), (985, 535, 104), (985, 575, 112), (985, 612, 112), (985, 640, 96), (985, 628, 50)]
WIDE = [(385, 66), (420, 64), (455, 74), (495, 96), (535, 108), (575, 112), (612, 108), (640, 90)]       # half the body's width in the back picture
FEEL = [([(352, 396), (351, 430), (345, 462), (347, 500), (358, 535), (366, 562), (360, 582), (345, 586), (333, 575), (336, 566)], [884, 872, 864, 856, 848, 838, 828, 820, 816, 817], [13, 14, 14, 13, 11, 9, 7, 5, 4, 1]),
        ([(334, 384), (328, 414), (316, 448), (288, 478), (273, 508), (281, 538), (289, 562), (282, 580), (270, 578), (266, 568)], [900, 888, 876, 866, 860, 852, 846, 840, 836, 836], [13, 14, 14, 13, 11, 9, 7, 5, 4, 1]),
        ([(322, 388), (312, 415), (300, 442), (276, 455), (252, 446), (236, 436), (228, 447), (236, 464)], [914, 905, 896, 884, 874, 864, 860, 860], [11, 12, 12, 10, 8, 6, 4, 1])]


def kosmik():
    o = wyvern.Wyvern(); near, far = LV == 0, LV == 2
    def tube(R, n, skins, how=SIDE, **k): a = len(o.how); o.tube(R, n, skins, **k); o.how[a:] = [how] * (len(o.how) - a)
    I = pick(range(12), (0, 2, 3, 5, 7, 9, 10, 11), (0, 3, 6, 9, 11)); tube([(at(x, (a + b) / 2), V(w / U, 0, 0), V(0, (b - a) / 2 / U, 0), V(x, a), V(x, b)) for x, a, b, w in [SKULL[i] for i in I]], pick(16, 10, 7), [mix({'Head': 1.0}, {'Mantle': 1.0}, ramp(SKULL[i][0], 950, 1090)) for i in I], HEAD, big=1.35, sq=2.15)
    I = pick(range(9), (0, 2, 3, 5, 7, 8), (0, 3, 6, 8)); n = pick(16, 10, 7); a0 = len(o.how)
    tube([(at(x, y), V(r / U, 0, 0), V(0, 0, r / U), V(0, y if i < 8 else 625), V(0, y if i < 8 else 625)) for i, (x, y, r) in ((i, BODY[i]) for i in I)], n, [mix({'Head': 1.0}, {'Hips': 1.0}, ramp(BODY[i][1], 385, 500)) for i in I], REAR, caps=(False, True), big=1.1)
    # beak and its two fangs
    R = [(832, 886, 360, 20), (826, 892, 390, 29), (830, 888, 420, 27), (840, 872, 444, 15), (850, 858, 456, 2)]; R = [R[i] for i in pick(range(5), (0, 1, 2, 4), (0, 1, 4))]
    tube([(at((a + b) / 2, y), V(w / U, 0, 0), V(0, 0, (b - a) / 2 / U), V(a, y), V(b, y)) for a, b, y, w in R], pick(10, 7, 5), [{'Head': 1.0}] * len(R), FACE, caps=(True, False), big=1.6)
    for s in (1, -1):
        k = '.L' if s > 0 else '.R'; f = {'Head': .5, 'Feel' + k: .5}; J = pick((0, 1, 2, 3), (0, 1, 3), (0, 3)); T = [(23, 400, 838, 10, (MID + s * 22, 405)), (23, 425, 828, 9, (MID + s * 21, 428)), (18, 448, 828, 6, (MID + s * 16, 448)), (11, 470, 836, .4, (MID + s * 12, 464))]
        o.line([at(x, y, s * w) for w, y, x, *_ in [T[j] for j in J]], [T[j][3] / U for j in J], [T[j][4] for j in J], [min(T[j][3], 6) for j in J], pick(6, 4, 3), [{'Head': 1.0}] * len(J), big=1.6)
        for m, (M, Z, W) in enumerate(FEEL[:pick(3, 3, 2)]):
            J = range(len(M)) if near else [0, 2, 4, len(M) - 3, len(M) - 1] if not far else [0, 3, len(M) - 1]; feeler(o, s, M, Z, W, list(J), [mix({'Head': 1.0}, {'Feel' + k: 1.0}, ramp(j, 1, 4)) for j in J])
        for a, (E, turn_, _, _) in ARMS.items():
            J = pick(list(range(len(E))), *FEWER[a]); t = math.radians(turn_); side = V(math.cos(t), 0, -s * math.sin(t)); q = JOINTS[a]; R, SK = [], []
            for j in J:
                h, l = (V(*e) for e in E[j]); A, C = out(a, s, h), out(a, s, l); R.append(((A + C) / 2, side * np.linalg.norm(h - l) / 2 / U * 1.02, (A - C) / 2, h, l))
                b = [x + k for x in [a + str(n + 1) for n in range(len(q))]]; w = mix({'Hips': 1.0}, {b[0]: 1.0}, ramp(j, 0, 2)) if j <= q[0] + 1 else {b[0]: 1.0}
                for n in range(1, len(q)): w = mix(w, {b[n]: 1.0}, ramp(j, q[n] - 2, q[n] + 2)) if j > q[n] - 2 else w
                SK.append(w)
            tube(R, pick(8, 6, 4), SK, caps=(False, True))
        # thorns on the sides of the head
        if not far:
            for x, y, w, l in ((1000, 232, 104, 24), (1060, 215, 122, 26), (1115, 232, 122, 24), (958, 268, 88, 20))[:pick(4, 2)]: thorn(o, at(x, y, s * w), V(s * .75, .5, -.45), l, (x, y))
    for x, y, l in ((858, 300, 15), (884, 262, 20), (916, 226, 26), (958, 194, 28), (1010, 166, 26), (1068, 152, 22), (1122, 158, 24), (1164, 180, 20))[::pick(1, 2, 3)]: thorn(o, at(x, y + 5), V(0, .95, -.35), l, (x + 4, y + 10))
    return o.done()
def feeler(o, s, M, Z, W, J, skins):
    """A thin arm beside the beak, painted as it lies in the front picture."""
    c = [at(Z[j], M[j][1], s * (MID - M[j][0])) for j in J]; R = []
    for i, j in enumerate(J):
        d = c[min(i + 1, len(J) - 1)] - c[max(i - 1, 0)]; d /= np.linalg.norm(d); a = np.cross(V(0, 0, s), d); a /= np.linalg.norm(a); p = V(M[j][0], M[j][1]); w = V(-s * a[0], -a[1], 0)[:2] * W[j] * .8; R.append((c[i], np.cross(d, a) * W[j] / U, a * W[j] / U, np.r_[p[:2] + w, 0], np.r_[p[:2] - w, 0]))
    o.tube(R, pick(6, 4, 3), skins, (False, True), 1.2)
def thorn(o, c, d, l, px):
    """A small three-sided spike."""
    d = d / np.linalg.norm(d); a = np.cross(d, V(0, 0, 1)); a /= np.linalg.norm(a); b = np.cross(d, a); r = l * .5 / U; P = [c + (a * math.cos(t) + b * math.sin(t) * 1.3) * r - d * .06 for t in (0, 2.09, 4.19)] + [c + d * l * 1.15 / U]; n = len(o.p); [o.raw(P, t, c, n) for t in ((0, 1, 3), (1, 2, 3), (2, 0, 3))]
    o.p += P; o.b += [rig.four({'Head': 1 - ramp(px[0], 950, 1090), 'Mantle': ramp(px[0], 950, 1090)})] * 4; o.px += [(px[0] - 6, px[1] + 6), (px[0] + 6, px[1] + 8), (px[0], px[1] + 10), (px[0] + 2, px[1])]; o.how += [PLAIN] * 4; o.k += [1.0] * 4


# ---------------------------------------------------------------- paint
def paint(m, path):
    a = np.array(Image.open(path).convert('RGB')).astype(float); lab, _ = label(a.min(2) < 236); size = np.bincount(lab.ravel()); size[0] = 0; on = np.isin(lab, np.argsort(size)[-3:]); body = fill(a, binary_erosion(on, iterations=3))
    for lv, small in K.SIZE.items():
        N = 2 * small if lv != 'near' else small; pic = np.zeros((N, N, 4)); p_ = m[lv]; P, pos, nor = K.texels(p_, N); nor /= np.maximum(np.linalg.norm(nor, axis=1), 1e-6)[:, None]; _, _, e = K.texels({**p_, 'n': p_['px']}, N); how = np.round(e[:, 2]).astype(int); q = pos / rig.SCALE; col = np.zeros((len(P), 4)); col[:, 3] = 255; x, y = e[:, 0], e[:, 1]
        fx, fy, sx = MID + q[:, 0] * U, 998 - q[:, 1] * U, 985 - q[:, 2] * U
        k = (how == SIDE) | (how == PLAIN); col[k, :3] = sample(body, x[k], y[k])
        k = how == HEAD; off = abs(q[k, 0]) * U; t = np.maximum(np.clip((34 - off) / 14, 0, 1) * np.clip((nor[k, 2] + .12) / .2, 0, 1), np.clip((nor[k, 2] - .25) / .15, 0, 1) * np.clip((92 - off) / 10, 0, 1)) * np.clip((1075 - sx[k]) / 60, 0, 1); flat = np.clip(abs(nor[k, 0]) * 1.5 - .3, 0, 1)
        c = sample(body, x[k] * (1 - flat) + sx[k] * flat, y[k] * (1 - flat) + fy[k] * flat); b = np.clip((-nor[k, 2] - .45) / .25, 0, 1)[:, None]; t = t[:, None]; c = c * (1 - b) + sample(body, BACK - q[k, 0] * U * .97, np.clip(fy[k], 152, 415)) * b; col[k, :3] = c * (1 - t) + sample(body, fx[k], fy[k]) * t
        k = how == FACE; t = np.clip((nor[k, 2] - .3) / .3, 0, 1)[:, None]; col[k, :3] = sample(body, np.clip(sx[k], 838, 1e4), fy[k]) * (1 - t) + sample(body, fx[k], fy[k]) * t
        k = how == REAR; r = np.hypot(q[k, 0], q[k, 2]); turn_ = np.arctan2(abs(q[k, 0]), -q[k, 2]) / (np.pi / 2); turn_ = np.where(turn_ > 1, 2 - turn_, turn_); w = np.interp(y[k], *zip(*WIDE)) * .93; col[k, :3] = sample(body, BACK + np.sign(q[k, 0]) * turn_ * w, np.minimum(y[k], 638)); low = np.clip(-nor[k, 1] * 2 - .9, 0, .55)[:, None]; col[k, :3] *= 1 - low
        P = np.clip(P, 0, N - 1); got = np.zeros((N, N), bool); pic[P[:, 1], P[:, 0]] = col; got[P[:, 1], P[:, 0]] = True; i = distance_transform_edt(~got, return_distances=False, return_indices=True); pic = pic[i[0], i[1]]; pic = pic if N == small else pic.reshape(small, 2, small, 2, 4).mean((1, 3)); Image.fromarray(np.uint8(np.clip(pic, 0, 255).round()), 'RGBA').save(OUT + 'kosmik_' + lv + '.webp', quality=92, method=4, exact=True)


# ---------------------------------------------------------------- movements
def bend(k, s, lift, yaw=0.0, swing=0.0):
    """Turns for an arm's joint: lift brings what hangs down outward and up, yaw goes round the body (+: to the front), swing moves it along the way it walks."""
    a = math.radians(ARMS[k][1]); w = V(-math.cos(a) * lift + swing, -s * yaw, s * math.sin(a) * lift); n = np.linalg.norm(w)
    if n < 1e-6: return 0, 0, 0
    u, t = w / n, math.radians(n); X = np.array([[0, -u[2], u[1]], [u[2], 0, -u[0]], [-u[1], u[0], 0]]); R = np.eye(3) + math.sin(t) * X + (1 - math.cos(t)) * X @ X
    return math.degrees(math.asin(np.clip(-R[1, 2], -1, 1))), math.degrees(math.atan2(R[0, 2], R[2, 2])), math.degrees(math.atan2(R[1, 0], R[1, 1]))       # as pose() puts them together: y, x, z
def flow(t, much=1.0):
    d = {'Mantle': (2.2 * much * S_(t), 0, 0)}
    for s, k in ((1, '.L'), (-1, '.R')):
        o = .5 if s < 0 else 0; d['Feel' + k] = (5 * much * S_(t + o + .1), 4 * s * S_(t + .3), 0)
        d['B1' + k] = bend('B', s, 5 * much * S_(t + o + .2), 4 * S_(t + o)); d['B2' + k] = bend('B', s, 8 * much * S_(t + o))
        d['D1' + k] = bend('D', s, 4 * much * S_(t + o), 7 * much * S_(t + .2 + o)); d['D2' + k] = bend('D', s, 9 * much * S_(t + o - .15), 5 * S_(t + o)); d['D3' + k] = bend('D', s, 13 * much * S_(t + o - .3))
        for a, p in (('A', 0), ('C', .35)): u = S_(t + p + o); d[a + '1' + k] = bend(a, s, 2 * u); d[a + '2' + k] = bend(a, s, -2 * u)
    return d
def stand(t): return {**flow(t), 'Head': (1.5 + 2.5 * S_(t + .1), 3 * S_(t), 0)}, (.12 * S_(t), 0)
def walk(t):
    d = {**flow(t, 1.4), 'Hips': (3 + 1.5 * S_(2 * t), 2.5 * S_(t), 2.5 * S_(t + .1)), 'Head': (3 * S_(2 * t + .2), -2.5 * S_(t), 0)}
    for a, p in (('A', 0), ('C', .5)):
        for s, k in ((1, '.L'), (-1, '.R')):
            u = (t + p + (.5 if s < 0 else 0)) % 1; g = -17 + 34 * u / .6 if u < .6 else 17 - 34 * beast.ease((u - .6) / .4); up = math.sin(math.pi * (u - .6) / .4) if u > .6 else 0; d[a + '1' + k] = bend(a, s, 15 * up, 0, g); d[a + '2' + k] = bend(a, s, 24 * up, 0, -g * .8)
    return d, (0, 0)
def slam(t):       # both raised arms whip over and down in front
    b = lambda *q: keys(t, (0, 0), *q, (1, 0)); d = flow(t, 1.3); d.update({'Hips': (b((.3, -7), (.5, 11), (.66, 8)), 0, 0), 'Head': (b((.3, -9), (.5, 9), (.66, 6)), 0, 0), 'Mantle': (b((.3, -5), (.55, 9)), 0, 0)})
    for s, k in ((1, '.L'), (-1, '.R')):
        d['D1' + k] = bend('D', s, b((.3, 22), (.5, -6), (.66, -8)), b((.3, -14), (.5, 66), (.66, 62))); d['D2' + k] = bend('D', s, b((.3, 20), (.5, -62), (.66, -66))); d['D3' + k] = bend('D', s, b((.3, 24), (.48, -20), (.56, -62), (.68, -50))); d['Feel' + k] = (b((.3, -24), (.5, 14)), s * b((.3, 10)), 0)
    return d, (0, b((.3, -.4), (.5, .7), (.66, .55)))
def lash(t):       # rears up, feelers wide, and strikes with beak and one front arm
    b = lambda *q: keys(t, (0, 0), *q, (1, 0)); d = flow(t, 1.3); d.update({'Hips': (b((.34, -11), (.52, 9), (.68, 6)), b((.34, 10), (.52, -12), (.68, -8)), 0), 'Head': (b((.34, -16), (.52, 20), (.68, 14)), b((.34, -8), (.52, 10)), 0), 'Mantle': (b((.34, 8), (.52, -7)), 0, 0)})
    for s, k in ((1, '.L'), (-1, '.R')): d['Feel' + k] = (b((.34, -40), (.52, -12), (.66, 12)), s * b((.34, 24), (.52, 10)), 0)
    d['A1.R'] = bend('A', -1, b((.34, 46), (.5, 62), (.62, 12))); d['A2.R'] = bend('A', -1, b((.34, -30), (.5, 44), (.62, 10))); return d, (0, b((.34, -.6), (.52, .9), (.68, .7)))

def hurt(t):       # the soft body gives way and springs back, all arms fly out
    b = lambda *q: keys(t, (0, 0), *q, (1, 0)); d = flow(t, 1.5); d.update({'Hips': (b((.25, -14), (.6, 5)), b((.25, 9)), b((.25, -6))), 'Head': (b((.25, -12), (.6, 8)), b((.25, -12)), b((.25, 9), (.6, -4))), 'Mantle': (b((.25, -16), (.6, 10)), 0, b((.3, 9)))})
    for s, k in ((1, '.L'), (-1, '.R')):
        for a, u in (('A', 14), ('B', 26), ('C', 12), ('D', 24)): d[a + '1' + k] = bend(a, s, b((.25, u), (.6, u * .3))); d[a + '2' + k] = bend(a, s, b((.25, u * (-.8 if a in 'AC' else 1.2))))
        d['Feel' + k] = (b((.25, -26), (.6, 12)), 0, 0)
    return d, (0, b((.25, -1.2), (.6, -.6)))
def fall(t):       # one last rise, then the arms slide apart and he sinks down between them
    b = lambda *q: keys(t, (0, 0), *q); o = max(0, 1 - 1.6 * t); d = flow(t, o); d.update({'Hips': (b((.25, -10), (.6, 20), (.75, 13), (1, 16)), b((.6, 10), (1, 12)), b((.25, 4), (.65, -20), (1, -23))), 'Head': (b((.25, -14), (.65, 36), (.78, 27), (1, 32)), 0, b((.65, -16), (1, -19))), 'Mantle': (b((.25, -10), (.68, 34), (.8, 24), (1, 30)), 0, b((.68, -12), (1, -14)))})
    for s, k in ((1, '.L'), (-1, '.R')):
        for a, up, tip in (('A', 88, -8), ('C', 84, -10), ('B', 66, -14), ('D', 34, -46)): d[a + '1' + k] = bend(a, s, b((.25, 8 if a in 'AC' else 24), (.62, up), (1, up))); d[a + '2' + k] = bend(a, s, b((.25, 16), (.66, tip), (1, tip)))
        d['D3' + k] = bend('D', s, b((.25, 20), (.7, -24), (1, -24))); d['Feel' + k] = (b((.25, -24), (.7, 34), (1, 34)), 0, 0)
    return d, (b((.25, .5), (.5, 0), (1, 0)), 0)
def call(t):       # rises with all free arms spread and trembling: his copies come
    b = lambda *q: keys(t, (0, 0), *q, (1, 0)); d = flow(t, 1.6); w = b((.35, 0), (.45, 1), (.75, 1)); d.update({'Hips': (b((.18, 8), (.42, -8), (.76, -7)), 5 * S_(4 * t) * w, 0), 'Head': (b((.18, 12), (.42, -13), (.76, -11)), 0, 3 * S_(6 * t) * w), 'Mantle': (b((.18, 10), (.42, -9), (.76, -8)) + 3 * S_(8 * t) * w, 0, 0)})
    for s, k in ((1, '.L'), (-1, '.R')):
        for a, u in (('B', 52), ('D', 26)): d[a + '1' + k] = bend(a, s, b((.18, -8), (.42, u), (.76, u)) + 5 * S_(6 * t + (.5 if s < 0 else 0)) * w, b((.42, 10), (.76, 10))); d[a + '2' + k] = bend(a, s, b((.18, -16), (.42, 24), (.76, 24)) + 8 * S_(6 * t - .2) * w)
        d['D3' + k] = bend('D', s, b((.18, -14), (.42, 22), (.76, 22)) + 10 * S_(6 * t - .4) * w); d['Feel' + k] = (b((.42, -30), (.76, -28)), s * b((.42, 16), (.76, 16)), 0)
        for a in 'AC': d[a + '1' + k] = bend(a, s, b((.18, 8), (.42, -5), (.76, -5))); d[a + '2' + k] = bend(a, s, b((.18, -8), (.42, 5), (.76, 5)))
    return d, (0, 0)


if __name__ == '__main__':
    out_, kept = {}, {}
    for LV, lv in enumerate(K.SIZE): m = K.unwrap(kosmik(), (0, 0, 1024, 1024), 'px'); kept[lv] = m; out_['body-kosmik_' + lv] = {**{k: v for k, v in m.items() if k != 'px'}, 'idx': m['idx'].ravel()}
    rig.write(OUT + 'kosmik.glb', out_, {'kosmik_idle': beast.clip(90, stand), 'kosmik_walk': beast.clip(40, walk), 'kosmik_strike_1': beast.clip(32, slam), 'kosmik_strike_2': beast.clip(34, lash, ('A2.R',)), **beast.once('kosmik', kept['far'], hurt, fall, call)}); print('kosmik', len(B), 'bones', '/'.join(str(len(m['idx'])) for m in kept.values()))
    if len(sys.argv) > 1: paint(kept, sys.argv[1])
