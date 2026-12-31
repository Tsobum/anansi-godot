# The astrologer: the light cloth body with bare arms, wide trousers and sandals, sash, front and back cloth, jewels, long dark hair, on the skeleton of rig.py. Her veil is headgear (headgear.py). Parts: Body, Skirt, Head, Hair, Jewels; levels near, raid, far.
#   python3 tools/characters/astrologer.py PICTURE     PICTURE: front and back drawn on template/hero_template.png; writes assets/characters/astrologer.png (after the paladin's, whose hair she wears in her own colour) and astrologer.glb
#   python3 tools/characters/astrologer.py             only the model
import os, sys, math
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rig, paint, paladin, flat, plate_hero as H
from rig import V
from plate_hero import put, grid, tube, bind, pick, cell
from flat import seen, round_, laid, el, at, tri, all_round
OUT = os.path.dirname(os.path.abspath(__file__)) + '/../../assets/characters/astrologer'
FLAT = {
    'torso': ('f', (425, 735, 865, 1060), (300, 222)), 'hipF': ('f', (360, 1030, 930, 1275), (400, 172)), 'hipB': ('b', (318, 1030, 888, 1275), (400, 172)),
    'tabF': ('f', (546, 1130, 744, 1452), (150, 244)), 'tabB': ('b', (503, 1130, 701, 1426), (150, 224)), 'end': ('f', (762, 1130, 864, 1362), (88, 200)),
}
CUT = {
    'cloth': ('f', ((455, 925), (585, 925), (585, 1030), (455, 1030)), (128, 104)), 'puff': ('f', ((445, 1240), (545, 1215), (545, 1452), (425, 1440)), (112, 208)), 'wrap': ('f', ((430, 1460), (567, 1460), (565, 1532), (430, 1532)), (128, 68)),
    'foot': ('f', ((420, 1512), (555, 1512), (574, 1578), (400, 1578)), (144, 64)), 'heel': ('b', ((385, 1530), (520, 1530), (530, 1574), (365, 1574)), (112, 40)), 'tail': ('f', ((372, 1268), (440, 1248), (371, 1462), (318, 1402)), (72, 176)),
    'band': ('f', ((315, 844), (422, 894), (390, 951), (296, 884)), (112, 64)), 'stone': ('f', ((258, 808), (308, 808), (312, 882), (260, 882)), (52, 72)), 'cuff': ('f', ((212, 1018), (337, 1062), (306, 1144), (197, 1118)), (120, 96)),
    'gem': ('f', ((624, 418), (664, 418), (664, 474), (624, 474)), (56, 76)), 'ear': ('f', ((840, 622), (880, 622), (880, 738), (840, 738)), (44, 120)),
}
MADE = {'face': (400, 347), 'skin': (96, 64), 'hairF': (324, 295), 'hairB': (300, 448), 'strands': (120, 112), 'beads': (64, 16), 'sole': (32, 16)}
flat.setup(FLAT, CUT, MADE, {}, (), {'pants': 'skin', 'hair': 'strands'})
FLAT.update({k: paladin.FLAT[k] for k in ('hairF', 'hairB')}); flat.INNER.update({'hairB': (V(0, 11.0, 0), V(.93, .97, 1)), 'hairF': (V(0, 11.8, 0), V(.92, .95, 1))})
OLD = flat.places({**{k: v[2] for k, v in paladin.FLAT.items()}, **{k: v[2] for k, v in paladin.CUT.items()}, **paladin.MADE})     # where the paladin's sheet has its patches


# ---------------------------------------------------------------- paint
def painted(path):
    from PIL import Image, ImageDraw, ImageFilter
    pic = flat.pictures(path); im = Image.fromarray; rs = np.random.RandomState(4); cut = flat.straight(pic, CUT); blur = lambda h, w, r: (lambda q: (q - q.mean())[:, :, None])(np.array(im((rs.rand(h, w) * 255).astype('uint8')).filter(ImageFilter.GaussianBlur(r))).astype(float))
    for k in ('torso', 'hipF', 'hipB', 'tabF', 'tabB', 'end'):
        p, b, wh = FLAT[k]; a = pic[p][1].copy()
        if k == 'torso':     # the locks that lie over it are parts of their own: the purple below them goes on up, with the gold edge of the armhole
            for x0, x1, sg in ((425, 506, 1), (784, 866, -1)):
                h = 190; m = a[925:940, x0:x1].astype(float).mean(0)[None] * np.linspace(1.12, 1, h)[:, None, None] + blur(h, x1 - x0, 7) * 1.1; e = (x1 - np.arange(x0, x1) if sg > 0 else np.arange(x0, x1) - x0 + 1); w = np.clip(e / 14, 0, 1)[None, :, None] * np.clip((h - np.arange(h)) / 16, 0, 1)[:, None, None]; a[740:740 + h, x0:x1] = np.clip(a[740:740 + h, x0:x1] * (1 - w) + m * w, 0, 255)
        if k in ('hipF', 'hipB'):     # beside her hips are her hands: the cloth goes on there mirrored
            for y in range(b[1], b[3]): w = int(np.interp(y, (1030, 1110, 1150, 1190, 1240, 1275), (188, 196, 208, 240, 262, 258))); x = np.arange(b[0], b[2]) - flat.MID[p]; r = np.abs(x); a[y, b[0]:b[2]] = pic[p][0][y, flat.MID[p] + np.sign(x) * np.where(r > w, np.maximum(2 * w - r, 0), r)]
        cut[k] = im(a).crop(b).resize(wh, Image.LANCZOS)
    # the hair: the paladin's strands in her dark brown, without braid and clasp
    old = Image.open(os.path.dirname(OUT) + '/paladin.png').convert('RGB'); take = lambda k: np.array(old.crop((OLD[k][0], OLD[k][1], OLD[k][0] + OLD[k][2], OLD[k][1] + OLD[k][3])).convert('L')).astype(float); dark = np.array([(30, 22, 19), (52, 39, 33), (74, 57, 48), (98, 79, 67), (142, 124, 110)], float)
    hb = take('hairB'); h, w = hb.shape; o = hb.copy()
    for x in range(w):
        X = abs(x / w * 490 + 360 - 603) / 95.68; t = min(X / 2.4, 1); y = 11.35 + .85 * (1 - t * .9) ** 1.0 - .2 * (1 - t); up, lo = ((1591 - (y + d) * 95.68 - 208) * h / 732 for d in (.42, -.42 - .75 * max(0, 1 - X / .9))); m = (up + lo) / 2; ys = np.arange(h); o[:, x] = hb[np.clip(np.where(ys < m, ys * up / m, lo + (ys - m) * (h - lo) / (h - m)), 0, h - 1).astype(int), x]
    q = np.percentile(take('strands'), (3, 25, 50, 75, 98)); lift = np.array([-34, -14, 0, 9, 18])
    for k, l in (('hairF', take('hairF')), ('hairB', o), ('strands', take('strands'))): cut[k] = im(np.clip(np.stack([np.interp(l, q + (0 if k == 'strands' else lift), dark[:, i]) for i in range(3)], 2), 0, 255).astype('uint8'))
    u = np.abs(np.linspace(-1, 1, 96))[None, :, None]; cut['skin'] = im(np.clip(np.array([252, 224, 199]) * (1 - u ** 2) + np.array([236, 188, 160]) * u ** 2 + blur(64, 96, 6) * .5, 0, 255).astype('uint8'))
    a = np.array(paint.face(*MADE['face'], rs, **paint.WOMAN)); n = 95; a[:n] = a[n:n + 12].mean(0)[None] * np.linspace(.96, 1, n)[:, None, None]; cut['face'] = im(a)
    b = Image.new('RGB', (256, 64), (84, 54, 32)); d = ImageDraw.Draw(b)
    for i in range(4): d.ellipse((i * 64 + 3, 5, i * 64 + 61, 59), fill=(206, 160, 84)); d.ellipse((i * 64 + 12, 9, i * 64 + 44, 38), fill=(246, 216, 146))
    cut['beads'] = b.resize((64, 16), Image.LANCZOS); cut['sole'] = im(np.clip(np.array([126, 86, 58]) + blur(16, 32, 3) * .7, 0, 255).astype('uint8')); flat.sheet(cut, OUT + '.png')


# ---------------------------------------------------------------- body: top, bare arms, trousers, sandals
def body():
    H.part('Body'); bind(rig.torso); n = pick(16, 8, 4); mid = lambda m: V(0, m[1], 0)
    R = pick([(9.1, 1.12, 1.1), (8.6, 1.24, 1.2), (8.32, 1.8, 1.45), (7.4, 2.12, 1.72), (6.6, 2.12, 1.7), (5.6, 1.98, 1.54)], [(9.1, 1.12, 1.1), (8.35, 1.75, 1.4), (6.8, 2.14, 1.72), (5.6, 1.98, 1.54)], [(8.6, 1.6, 1.4), (5.3, 2.0, 1.55)])
    f = lambda a, r: el(a, r[1], r[2], r[0], 2.2); round_(f, R, 'torso', None, all_round(n), mid); grid([[f(a, r) for a in np.linspace(90, 270, n // 2 + 1)] for r in R], lambda u, v: cell('cloth', tri(u * 2), v), mid)
    for s in (1, -1): leg(s); arm(s)


def leg(s):
    K = '.L' if s > 0 else '.R'; x = 1.6 * s; bind(rig.leg(K)); n = pick(10, 6, 3); mid = lambda m: V(x, m[1], 0)
    P = lambda y, r, dx=0.0, z=0.0, f=0.0: [V(x + dx * s + math.sin(q) * r * (1 + f * math.cos(q * 5)), y, z + math.cos(q) * r * (1 + f * math.cos(q * 5))) for q in np.linspace(0, 2 * math.pi, n + 1)]
    R = pick([(4.7, 1.0, -.35), (3.5, 1.16, -.05), (2.4, 1.24, .02), (1.85, 1.2, .02, .02, .03), (1.5, .98, .02, .02, .05), (1.4, .72)], [(4.6, 1.0, -.3), (2.4, 1.24), (1.42, .8)], [(4.4, 1.05, -.2), (1.4, 1.1)])
    grid([P(*r) for r in R], lambda u, v: cell('puff', .04 + .92 * tri(u * (4 if H.L < 2 else 2)), v), mid)
    skin = lambda name, y0, y1: lambda q: cell(name, .5 + .47 * (q[0] - x) / .95 * (1.2 if name == 'wrap' else 1.25), (y0 - q[1]) / (y0 - y1))
    if H.L == 2: grid([P(1.45, .75), P(.02, .95, 0, .35)], lambda u, v: cell('wrap', tri(u * 2), v), mid); return
    laid([P(*r) for r in pick([(1.46, .74), (1.05, .7, 0, .02), (.6, .78, 0, .06)], [(1.45, .74), (.5, .8, 0, .06)])], None, mid, uv=skin('wrap', 1.44, .62))
    # the foot in its sandal: from above and in front the picture's front, behind its back
    bind(rig.only('Foot' + K)); B = [(-.95, .45, .6), (-.6, .8, .84), (.3, .84, .86), (.95, .9, .62), (1.4, .82, .42), (1.6, .5, .28)] if H.L == 0 else [(-.9, .6, .8), (.3, .86, .86), (1.55, .7, .36)]; k = pick(6, 3); rows = [[V(x + a * math.cos(math.pi * j / k), .16 + h * math.sin(math.pi * j / k) ** .7, z) for j in range(k + 1)] for z, a, h in B]; low = lambda q: V(x, .1, min(max(q[2], -.6), 1.0))
    front = lambda q: cell('foot', .5 + .5 * (q[0] - x) / .92, .62 * max(q[2] - .2, 0) / 1.2 if q[2] < 1.35 else .62 + .34 * (1 - min((q[1] - .16) / .42, 1)))
    c = 2 if H.L == 0 else 1; laid(rows[c:], None, low, uv=front); laid(rows[:c + 1], None, low, uv=skin('heel', .98, .16))
    e = rows[-1]; put([(e[j], e[j + 1], e[0]) for j in range(1, k)], [tuple(front(q) for q in (e[j], e[j + 1], e[0])) for j in range(1, k)], V(x, .1, 0), False)
    e = rows[0]; put([(e[j], e[j + 1], e[0]) for j in range(1, k)], [(cell('heel', .4, .3), cell('heel', .6, .3), cell('heel', .5, .9))] * (k - 1), V(x, .1, 1), False)
    m = pick(12, 6); o = [V(x + .95 * math.sin(q) * (1 if math.cos(q) > 0 else .9), 0, .33 + 1.38 * math.cos(q)) for q in np.linspace(0, 2 * math.pi, m + 1)]; grid([[p * V(1, 0, 1) + V(0, y, 0) for p in o] for y in (.2, .01)], lambda u, v: cell('sole', tri(u * 6), v), V(x, .1, .3)); put([(o[i] + V(0, .2, 0), o[i + 1] + V(0, .2, 0), V(x, .2, .33)) for i in range(m)], [(cell('sole', .1, .3), cell('sole', .6, .3), cell('sole', .4, .8))] * m, V(x, 0, .33), False)


def arm(s):
    K = '.L' if s > 0 else '.R'; M = lambda x, y, z: V(x * s, y, z); sh, e, wr = rig.AT['Arm' + K], rig.AT['Fore' + K], rig.AT['Hand' + K]; ua = (e - sh) / np.linalg.norm(e - sh); fa = (wr - e) / np.linalg.norm(wr - e); bind(rig.arm(K)); n = pick(9, 5, 3); side = M(1, 0, 0)
    if H.L == 2: tube([sh + M(-.9, -.2, 0), sh + ua * .3, wr], [.1, .85, .7], 3, 'skin', 1, False); bind(rig.only('Hand' + K)); tube([wr, wr + fa * 1.6], [.7, .45], 3, 'skin', 1, False); return
    r = [(sh + M(-.95, -.3, 0), .05), (sh + M(-.7, -.05, 0), .52), (sh + M(-.15, -.08, 0), .78), (sh + ua * .75, .8), (e - ua * .3, .74), (e + fa * .4, .7), (wr, .58)] if H.L == 0 else [(sh + M(-.95, -.3, 0), .1), (sh + ua * .6, .8), (e, .74), (wr, .6)]
    tube([p for p, _ in r], [q for _, q in r], n, 'skin', 1, False)
    # gold band and bracelet: the drawn side lies in front, and again behind
    def cuff(c, d, prof, name):
        x = np.cross(V(0, 0, 1), d); x /= np.linalg.norm(x); x *= s * (1 if x[0] * s > 0 else -1) * s; z = np.cross(x, d); z /= np.linalg.norm(z); z *= 1 if z[2] > 0 else -1; m = pick(12, 8)
        grid([[c + d * t + (x * math.sin(q) + z * math.cos(q)) * w for q in np.linspace(0, 2 * math.pi, m + 1)] for t, w in prof], lambda u, v: cell(name, .03 + .94 * tri(2 * u + 1.5), v), lambda p: c + d * ((p - c) @ d)); return x
    x = cuff(sh + ua * 1.28, ua, pick([(-.34, .8), (-.33, .88), (0, .85), (.33, .86), (.34, .76)], [(-.33, .88), (.33, .86)]), 'band')
    cuff(wr - fa * .42, fa, pick([(-.56, .7), (-.55, .8), (-.2, .74), (.2, .76), (.52, .84), (.54, .62)], [(-.55, .8), (.52, .84)]), 'cuff')
    # the stone on the band
    o = x * (1 if x[0] * s > 0 else -1) * .93 + V(0, .1, .36); o /= np.linalg.norm(o); c = sh + ua * 1.22 + o * .84; t = np.cross(V(0, 1, 0), o); t /= np.linalg.norm(t); y = np.cross(o, t); k = pick(8, 4); ring_ = [c + t * .33 * math.cos(q) + y * .44 * math.sin(q) for q in np.arange(k) * 2 * math.pi / k]; uv = [cell('stone', .52 + .4 * math.cos(q), .5 - .42 * math.sin(q)) for q in np.arange(k) * 2 * math.pi / k]; put([(ring_[i], ring_[(i + 1) % k], c + o * .2) for i in range(k)], [(uv[i], uv[(i + 1) % k], cell('stone', .45, .5)) for i in range(k)], c - o, True)
    if H.L == 0: grid([ring_ + ring_[:1], [p - o * .18 for p in ring_ + ring_[:1]]], lambda u, v: cell('band', .2 + .1 * v, .5), c - o, smooth=False, dark=.2)
    bind(rig.only('Hand' + K)); h = wr + fa * .62 + M(0, 0, .1)
    if H.L == 0: tube([wr - fa * .2, wr + fa * .1, h, h + fa * .6, h + fa * 1.02, h + fa * 1.2], [.5, .55, .72, .7, .5, .16], 7, 'skin', .85, True, 1, 0, side); tube([h + M(-.18, .2, .4), h + fa * .35 + M(-.3, 0, .72), h + fa * .75 + M(-.38, 0, .68), h + fa * .95 + M(-.4, 0, .6)], [.2, .28, .24, .06], 5, 'skin', 1, True, 1, .05)
    else: tube([wr, h + fa * .2, h + fa * 1.15], [.5, .76, .4], 5, 'skin', .85, True, 1, 0, side)


# ---------------------------------------------------------------- sash with belt, swags, coat tails, front and back cloth
def hip(a, y, off=0.0): t = max(5.9 - y, 0); return el(a, 2.02 + .36 * t + off, 1.6 + .34 * t + off, y, 2.2)
def low(a): a = min(abs(a), 180 - abs(a)); return float(np.interp(a, (0, 20, 42, 66, 90), (4.5, 4.45, 3.85, 3.5, 3.42)))     # where the swag ends


def skirt():
    H.part('Skirt'); bind(rig.skirt); n = pick(20, 8, 6); mid = lambda m: V(0, m[1] + .3, 0)
    f = lambda a, r: hip(a, r if r > 4.7 else 4.75 + (low(a) - 4.75) * (1 - r), .03 if r in (0, 1) else (.05 if r == .5 else 0)); round_(f, pick((5.85, 5.3, 1, .5, 0), (5.85, 1, 0), (5.85, 0)), 'hipF', 'hipB', all_round(n), mid)
    if H.L == 0:     # the hem has a thickness; the belt lies on top, with the great stone in front and behind
        A = all_round(n); grid([[f(a, 0) for a in A], [f(a, 0) * V(.9, 1, .9) + V(0, .06, 0) for a in A]], lambda u, v: cell('cloth', tri(u * 6), .9), V(0, 9, 0), dark=.3)
        bind(rig.torso); g = lambda a, r: hip(a, r - .1 * math.cos(math.radians(a)) ** 2 * (1 if abs(a) < 90 else .6), .1); round_(g, (5.62, 5.08), 'hipF', 'hipB', all_round(n), mid)
        for z, name in ((1, 'hipF'), (-1, 'hipB')): c = V(0, 5.17, 1.96 * z); k = [c + V(.36 * math.cos(q), .44 * math.sin(q), 0) for q in np.arange(10) * math.pi / 5]; put([(k[i], k[(i + 1) % 10], c + V(0, 0, .2 * z)) for i in range(10)], [(seen(name, k[i]), seen(name, k[(i + 1) % 10]), seen(name, c)) for i in range(10)], c - V(0, 0, 2 * z), True)
    for z, name, b, end in ((1, 'tabF', 'ClothFront', 1.52), (-1, 'tabB', 'ClothBack', 1.76)):
        bind(rig.cloth(b)); X = lambda y: .8 + .062 * (4.9 - y); Z = lambda y: 2.02 + .16 * (4.9 - y)
        rows = [[V(X(y) * u, y - (.2 * (1 - u * u) if y < 2.2 else 0), z * (Z(y) + .1 * (1 - u * u) + (.05 * math.cos(u * 7) * (5 - y) / 4 if H.L == 0 else 0))) for u in np.linspace(-1, 1, pick(7, 3, 2))] for y in pick((4.88, 3.7, 2.5, end + .18), (4.88, end + .18), (4.88, end + .18))]; laid(rows, name, lambda m: m - V(0, 0, 2 * z), H.L < 2)
    if H.L == 2: return
    bind(rig.skirt)
    for s in (1, -1):     # coat tails at the sides, gold edge before and behind
        A = np.linspace(64, 116, pick(5, 3)); y1 = lambda a: 1.32 + .6 * (1 - abs(a - 90) / 26); T = lambda a, t: el(s * a, 2.62 + .82 * t, 2.15 + .55 * t, 3.75 + (y1(a) - 3.75) * t, 2.2)
        rows = [[T(a, t) for a in A] for t in pick((0, .5, 1), (0, 1))]; grid(rows, lambda u, v: cell('tail', .98 - .96 * tri(u * 2), v), mid)
    rows = [[V(x + .1 * t, 4.75 + (y - .28 * k - 4.75) * t, 2.22 + .22 * t - .28 * k - .02 * t + (.07 * (k * 3 % 2 > .5) if H.L == 0 else 0)) for k, x, y in ((0, 1.26, 2.86), (.5, 1.72, 2.76), (1, 2.12, 2.75))] for t in pick((0, .5, 1), (0, 1))]; laid(rows, 'end', lambda m: m - V(0, 0, 2), False)     # the end of the sash, on her left


# ---------------------------------------------------------------- head, hair, jewels
def head(): H.head(True)
def hair(): paladin.hair(False)


def brow(x, y, off):
    """A point on the forehead or on the hair over it."""
    a = math.degrees(math.atan2(x, 1.9)); yb = float(np.interp(abs(a), *paladin.HL)); r = float(np.interp(y, (11.2, 12.4, 13.15), (2.08, 1.93, 1.5)))
    if y < yb: return V(x, y, r * .94 * (1 - min(abs(x) / r, .98) ** 2.35) ** (1 / 2.35) + off)
    k = math.sqrt(max(0, 1 - ((y - 11.9) / 2.4) ** 2)) if y > 11.9 else 1.0; return V(x, y, 2.42 * k * math.sqrt(max(0, 1 - (x / (2.5 * k)) ** 2)) + off)


def jewels():
    H.part('Jewels'); bind(rig.only('Head'))
    if H.L == 2: return
    def stone(c, w, h, d=.14): k = pick(8, 4); q = [c + V(w * math.cos(t), h * math.sin(t), 0) for t in np.arange(k) * 2 * math.pi / k]; put([(q[i], q[(i + 1) % k], c + V(0, 0, d)) for i in range(k)], [(cell('gem', .5 + .5 * math.cos(2 * math.pi * i / k), .5 - .5 * math.sin(2 * math.pi * i / k)), cell('gem', .5 + .5 * math.cos(2 * math.pi * (i + 1) / k), .5 - .5 * math.sin(2 * math.pi * (i + 1) / k)), cell('gem', .5, .5)) for i in range(k)], c - V(0, 0, 1), True)
    stone(brow(0, 11.95, .08), .23, .32)
    if H.L: return
    stone(brow(0, 11.42, .08), .09, .17, .08)
    def chain(P):
        P = [np.asarray(p, float) for p in P]; rows = []; w = .062
        for i, p in enumerate(P): d = P[min(i + 1, len(P) - 1)] - P[max(i - 1, 0)]; o = V(p[0] * .6, 0, 1); t = np.cross(d, o); t /= np.linalg.norm(t); rows.append([p + t * w, p + o / np.linalg.norm(o) * .05, p - t * w])
        for a, b in zip(rows, rows[1:]): grid([a, b], lambda u, v: cell('beads', v, .02 + .96 * u, .5), lambda m: m - V(m[0] * .3, 0, 1), smooth=False)
    chain([brow(0, y, .07) for y in (12.2, 12.7, 13.2, 13.7)])
    for s in (1, -1):
        chain([brow(x * s, y, .07) for x, y in ((.2, 11.93), (.6, 11.97), (1.0, 12.1), (1.4, 12.32), (1.85, 12.02), (2.2, 11.7))])
        # earring: a drop with a stone, seen from both sides
        o = [(.5, 0), (.62, .22), (.98, .42), (.86, .66), (.94, .84), (.5, 1), (.06, .84), (.14, .66), (.02, .42), (.38, .22)]; c = V(2.42 * s, 9.98, .12)
        for z in (1, -1): p = [c + V((u - .5) * .42, -v * 1.08, .05 * z) for u, v in o]; m = c + V(0, -.48, .13 * z); put([(p[i], p[(i + 1) % 10], m) for i in range(10)], [(cell('ear', *o[i]), cell('ear', *o[(i + 1) % 10]), cell('ear', .5, .44)) for i in range(10)], c - V(0, .5, z), False)


if __name__ == '__main__':
    if len(sys.argv) > 1: painted(sys.argv[1])
    H.OUT = OUT; H.save(flat.build((body, skirt, head, hair, jewels)))
