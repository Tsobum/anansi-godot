# The cloth cleric: robe, short hooded cape, bun, circlet, book, pouch and potion, on the skeleton of rig.py. Parts: Body, Cape, Belt, Head, Hair, Circlet; levels near, raid, far.
#   python3 tools/characters/cleric.py PICTURE     PICTURE: front (left) and back (right) drawn on template/hero_template.png; writes assets/characters/cleric.png and cleric.glb
#   python3 tools/characters/cleric.py             only the model
# The picture stands straight on, so most paint is laid on from the front and from the back. Units as in plate_hero.py.
import os, sys, math
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rig, paint, plate_hero as H
from rig import V
from plate_hero import put, grid, ring, tube, fan, box, plate, bind, axes, pick
OUT = os.path.dirname(os.path.abspath(__file__)) + '/../../assets/characters/cleric'
N = 1024; DOT, FEET, MID = 95.68, 1591, {'f': 645, 'b': 603}     # dots to a unit, the ground, the middle of each half of the picture (1248 x 1664)
# seen straight on: picture, box in the picture, size in the sheet
FLAT = {
    'capeF': ('f', (235, 670, 1055, 1000), (480, 194)), 'capeB': ('b', (193, 670, 1013, 1000), (480, 194)), 'shirt': ('f', (425, 725, 865, 1060), (224, 170)), 'backT': ('b', (375, 985, 831, 1045), (160, 32)),
    'hairB': ('b', (353, 235, 853, 700), (320, 298)), 'bun': ('b', (465, 80, 740, 262), (192, 127)), 'potion': ('f', (706, 1118, 794, 1244), (64, 92)), 'stole': ('f', (438, 795, 528, 1090), (72, 236)),
}
# cut out and straightened: picture, corners top left, top right, bottom right, bottom left, size
CUT = {
    'hair': ('b', ((430, 335), (775, 335), (775, 424), (430, 424)), (192, 64)), 'comb': ('f', ((548, 158), (747, 158), (747, 236), (548, 236)), (128, 50)), 'bunband': ('b', ((520, 268), (690, 268), (684, 298), (526, 298)), (128, 28)),
    'gem': ('f', ((597, 352), (687, 352), (687, 458), (597, 458)), (64, 76)),
    'sleeve': ('f', ((262, 905), (372, 958), (330, 1142), (172, 1096)), (160, 176)), 'hand': ('f', ((196, 1190), (221, 1190), (221, 1250), (200, 1250)), (48, 48)),
    'belt': ('b', ((388, 1050), (720, 1052), (720, 1094), (388, 1090)), (256, 32)), 'buckle': ('f', ((592, 1054), (693, 1054), (693, 1116), (592, 1116)), (80, 48)), 'clasp': ('f', ((570, 820), (714, 820), (714, 866), (570, 866)), (112, 36)),
    'book': ('f', ((380, 1088), (498, 1128), (460, 1258), (349, 1216)), (112, 120)), 'pages': ('f', ((502, 1132), (522, 1138), (486, 1252), (466, 1256)), (24, 96)), 'pouch': ('f', ((812, 1076), (922, 1076), (940, 1226), (822, 1232)), (96, 104)), 'leather': ('b', ((325, 1185), (425, 1190), (425, 1235), (325, 1225)), (64, 32)),
    'panel': ('f', ((588, 1180), (698, 1180), (716, 1430), (572, 1430)), (112, 192)), 'under': ('b', ((420, 1366), (770, 1368), (770, 1428), (420, 1420)), (256, 46)), 'boot': ('f', ((432, 1502), (540, 1502), (532, 1578), (420, 1578)), (128, 80)), 'bootcuff': ('f', ((420, 1442), (588, 1442), (580, 1476), (425, 1476)), (128, 28)), 'toe': ('f', ((410, 1548), (520, 1548), (512, 1590), (402, 1588)), (96, 40)),
    'skirtall': ('b', ((450, 1165), (724, 1165), (728, 1359), (445, 1353)), (256, 192)), 'flaplow': ('f', ((346, 1264), (560, 1294), (546, 1370), (340, 1313)), (144, 50)),
}
MADE = {'face': (400, 347), 'skirt': (256, 192), 'flap': (144, 192), 'silver': (32, 16)}


def places():
    """Every patch gets its place in the sheet, the tall ones first."""
    size = {**{k: v[2] for k, v in FLAT.items()}, **{k: v[2] for k, v in CUT.items() if k not in ('skirtall', 'flaplow')}, **MADE}; out, free = {}, [(0, 0, N, N)]
    for k, (w, h) in sorted(size.items(), key=lambda q: (-q[1][1], -q[1][0])):
        f = min((r for r in free if r[2] >= w and r[3] >= h), key=lambda r: (r[3] - h, r[2] - w)); free.remove(f); x, y, fw, fh = f; out[k] = (x, y, w, h)
        free += [(x + w, y, fw - w, h), (x, y + h, fw, fh - h)]
    return out


CELL = places(); H.CELL = {**CELL, 'pants': CELL['hand'], 'steel': CELL['silver']}; cell = H.cell


# ---------------------------------------------------------------- paint
def painted(path):
    from PIL import Image, ImageDraw, ImageFilter
    both = Image.open(path).convert('RGB').resize((2496, 1664), Image.LANCZOS); pic = {}
    for n, x in (('f', 0), ('b', 1248)):     # the white round the figure and its outer ink line are filled with the paint beside them
        c = both.crop((x, 0, x + 1248, 1664)); a = np.array(c); white = Image.fromarray(np.where(a.min(2) > 226, 255, 0).astype('uint8'))
        for q, jump in (('', 1), ('h', 11)):     # in the hair the loose strands go too
            m = white.filter(ImageFilter.MaxFilter(jump)) if jump > 1 else white.copy(); ImageDraw.floodfill(m, (4, 4), 128); fig = np.where(np.array(m) == 128, 0, 255).astype('uint8'); y = 700 if q else 1664
            pic[n + q] = a[:y], np.array(paint.bleed(c.crop((0, 0, 1248, y)), Image.fromarray(fig[:y]).filter(ImageFilter.MinFilter(15)), 60 if q else 40))
    sheet = Image.new('RGB', (N, N), (120, 110, 100)); rs = np.random.RandomState(4); im = Image.fromarray; cut = {}
    def without(a, box_, top, bot):
        """The hair without the circlet: every column is drawn together over the gap."""
        x0, y0, x1, y1 = box_; o = np.zeros((y1 - y0, x1 - x0, 3)); ys = np.arange(y0, y1)
        for x in range(x0, x1):
            t, b = np.interp(x, *zip(*top)), np.interp(x, *zip(*bot)); m = (t + b) / 2; o[:, x - x0] = a[np.where(ys < m, y0 + (ys - y0) * (t - y0) / (m - y0), b + (ys - m) * (y1 - b) / (y1 - m)).astype(int), x]
        return im(o.astype('uint8'))
    # the cape without the stole, which is a part of its own: the blue beside it, moved along the hem
    c = pic['f'][1]; o = c.copy(); hem = lambda x: np.interp(645 - abs(x - 645), (240, 290, 340, 430, 530, 580), (860, 900, 932, 965, 980, 985))
    for x in range(434, 536):
        for t, src in ((x, 868 - x - 2), (1290 - x, 1290 - (868 - x - 2))): dy = int(hem(src) - hem(t)); y = np.arange(778, 1000); o[y, t] = c[np.maximum(y + dy, 760), src]
    cape_ = o
    for k, (p, b, wh) in FLAT.items():
        raw, a = pic[p + ('h' if k in ('hairB', 'bun') else '')]
        if k == 'capeF': a = cape_
        if k == 'hairB': a = a.copy(); a[235:352, 480:730] = a[np.linspace(322, 352, 117).astype(int), 480:730]
        if k == 'hairB': c = without(a, b, [(353, 384), (430, 418), (540, 438), (605, 432), (665, 438), (780, 418), (853, 384)], [(353, 482), (430, 506), (540, 520), (605, 538), (665, 520), (780, 506), (853, 482)])
        else: c = im(a if k != 'potion' else raw).crop(b)
        if k == 'capeF': c = c.transpose(Image.FLIP_LEFT_RIGHT)     # so that its light meets that of the back at the sides
        cut[k] = c.resize(wh, Image.LANCZOS)
    for k, (p, (a, b, c, d), (w, h)) in CUT.items(): cut[k] = im(pic[p][0]).transform((w * 2, h * 2), Image.QUAD, [*a, *d, *c, *b], Image.BICUBIC).resize((w, h), Image.LANCZOS)
    a = np.array(cut['skirtall']).astype(float); y = np.arange(192); cut['skirt'] = im(a[np.where(y < 132, y * 97 / 132, 97 + (y - 132) * 94 / 60).astype(int)].astype('uint8'))
    # the front flap: its lower part from the picture, above it the blue of the back, with the trim drawn on upwards
    f = np.zeros((192, 144, 3)); f[:] = np.array(cut['skirt'].crop((30, 0, 174, 192))); low = np.array(cut['flaplow']).astype(float); t = 104; f[:142, t:] = low[2:6, t:].mean(0)[None] * (1 + .05 * np.sin(np.arange(142) / 17))[:, None, None]; w = np.clip(np.arange(50) / 14, 0, 1)[:, None, None]; f[142:] = f[142:] * (1 - w) + low * w; f[142:, t:] = low[:, t:]; cut['flap'] = im(np.clip(f, 0, 255).astype('uint8'))
    a = np.array(cut['sleeve']).astype(float); l = a.mean(2, keepdims=True); cut['sleeve'] = im(np.clip(a * (1 - .09 * np.clip((l - 150) / 90, 0, 1)), 0, 255).astype('uint8'))
    a = np.array(cut['hair']).astype(float); cut['hair'] = im(np.clip(18 + a * .52, 0, 255).astype('uint8'))
    v = np.linspace(-1, 1, 16)[:, None, None]; a = np.array([196, 194, 190]) - 46 * np.abs(v + .1) + 10 * rs.rand(1, 4, 1).repeat(8, 1); cut['silver'] = im(np.clip(a, 0, 255).astype('uint8'))
    cut['face'] = paint.face(*MADE['face'], rs, **paint.WOMAN)
    for k, (x, y, w, h) in CELL.items(): sheet.paste(cut[k], (x, y))
    sheet.save(OUT + '.png')


INNER = {'bun': (V(0, 14.85, 0), V(.8, .72, 1)), 'hairB': (V(0, 11.6, 0), V(.9, .93, 1))}
def seen(name, q):
    """Where a point lies on a patch seen straight on."""
    if name in INNER: c, k = INNER[name]; q = c + (np.asarray(q) - c) * k     # keeps off the rim of the hair
    p, (x0, y0, x1, y1), _ = FLAT[name]; return cell(name, (MID[p] + q[0] * DOT * (1 if p == 'f' else -1) - x0) / (x1 - x0), (FEET - q[1] * DOT - y0) / (y1 - y0))


def round_(surf, rows, front, back, angles, away, start=0.0, dark=0.0):
    """A shell seen from the front and the back: surf(a, row) gives its points; angle 0 is the front, 90 his left. Towards the sides the paint is spread, so that it doesn't smear."""
    def spread(a, r):
        s = 1 if a >= 0 else -1; a = abs(a); b = min(a, 180 - a); a0 = min(start(r) if callable(start) else start, 89) if a < 90 else 0; b = max(b, a0); k = math.sin(math.radians(a0)); x = k + (1 - k) * (.5 * (b - a0) / (90 - a0) + .5 * (math.sin(math.radians(b)) - k) / (1 - k)); b = math.degrees(math.asin(min(x, 1))); return s * (b if a < 90 else 180 - b)
    T, U = [], []
    for i in range(len(rows) - 1):
        for a, b in zip(angles, angles[1:]):
            n = front if abs(a + b) / 2 < 90 or abs(a + b) / 2 > 270 else back
            if n is None: continue
            c = [(k if k <= 180 else k - 360, rows[z]) for k, z in ((a, i), (b, i), (b, i + 1), (a, i + 1))]; q = [surf(*k) for k in c]; uv = [seen(n, surf(spread(*k), k[1])) for k in c]; T += [(q[0], q[1], q[2]), (q[0], q[2], q[3])]; U += [(uv[0], uv[1], uv[2]), (uv[0], uv[2], uv[3])]
    put(T, U, away, True, dark)


def el(a, rx, rz, y, sq=2.0): return ring((0, y, 0), rx, rz, a, a, 1, sq)[0]
KN = (0, 30, 60, 90, 120, 150, 180)
def at(a, *v): return float(np.interp(abs(a), KN, v))
def tri(x): return abs((x + 1) % 2 - 1)
def all_round(n): return list(np.linspace(-180, 180, n + 1))


# ---------------------------------------------------------------- body: shirt, robe, sleeves, hands, boots
TOP, BLUE, WHITE = (5.45, 2.1, 1.6), (2.42, 3.2, 2.62), (1.68, 3.1, 2.5)
def robe(a, y, off=0.0):
    """The robe between belt and hem, with folds that open downwards."""
    t = (TOP[0] - y) / (TOP[0] - BLUE[0]); w = min(t, 1.1); f = 1 + (.035 * w * math.cos(math.radians(a * 9)) if H.L == 0 else 0); g = w ** .85
    return el(a, (TOP[1] + (BLUE[1] - TOP[1]) * g + off) * f, (TOP[2] + (BLUE[2] - TOP[2]) * g + off) * f, y)


def body():
    H.part('Body'); bind(rig.torso); n = pick(12, 6, 4)
    R = [(9.15, 1.15, 1.1), (8.4, 1.95, 1.45), (7.2, 2.1, 1.55), (5.3, 2.05, 1.55)] if H.L < 2 else [(8.4, 1.9, 1.4), (5.3, 2.05, 1.55)]
    round_(lambda a, r: el(a, r[1], r[2], r[0], 2.2), R, 'shirt', 'backT', all_round(n), lambda m: V(0, m[1], 0))
    # robe: white in front, blue flaps, blue behind; the white hem below
    bind(rig.skirt); mid = lambda m: V(0, m[1] + .5, 0); k = pick((0, .33, .7, 1), (0, 1), (0, 1)); open_ = lambda t: 17 + 2.5 * t
    grid([[robe(a * (22 + 3 * t), 5.4 - 3.7 * t, -.1) for a in np.linspace(-1, 1, pick(5, 3, 2))] for t in k], lambda u, v: cell('panel', u, v), mid)
    for s in (1, -1):
        grid([[robe(s * (open_(t) + (62 - open_(t)) * j), 5.45 - (3.03 - .1 * j) * t) for j in np.linspace(0, 1, pick(5, 2, 2))] for t in k], lambda u, v: cell('flap', 1 - u, v), mid)
        grid([[robe(s * (62 + 118 * j), 5.45 - 2.93 * t) for j in np.linspace(0, 1, pick(8, 3, 2))] for t in k], lambda u, v: cell('skirt', tri(.15 + u * 1.85), v), mid)
        if H.L < 2: grid([[robe(s * (24 + 156 * j), y, -.12) for j in np.linspace(0, 1, pick(9, 4))] for y in (2.75, 1.7)], lambda u, v: cell('under', tri(u * 2), v * 1.3 - .3), mid)
    for s in (1, -1): leg(s); arm(s)


def leg(s):
    K = '.L' if s > 0 else '.R'; x = 1.62 * s; n = pick(8, 4, 3); bind(rig.leg(K)); P = lambda y, r, z=0.0: ring((x, y, z), r, r, 0, 360, n, 2, None, False); mid = lambda m: V(x, m[1], 0); m2 = lambda name: lambda u, v: cell(name, tri(u * 2), v)
    if H.L == 2: grid([P(2.6, .85), P(.05, .95, .2)], m2('boot'), mid, True); return
    grid([P(4.4, .9), P(1.5, .84)], m2('leather'), mid, True, dark=.25); grid([P(1.62, .97), P(1.12, .99)], m2('bootcuff'), mid, True)
    if H.L == 0: grid([P(1.12, .99), P(1.14, .84)], m2('leather'), V(x, 2, 0), True, dark=.4)
    grid([P(1.25, .84), P(.8, .88, .04), P(.3, .86)] if H.L == 0 else [P(1.25, .85), P(.3, .88)], m2('boot'), mid, True)
    bind(rig.only('Foot' + K)); B = [(-.98, .5, .55), (-.6, .84, .92), (.35, .92, .95), (1.1, .96, .72), (1.55, .74, .46), (1.72, .4, .26)] if H.L == 0 else [(-.9, .7, .8), (.4, .92, .9), (1.6, .66, .38)]; k = pick(6, 3)
    rows = [[V(x + w * math.cos(math.pi * j / k), .02 + h * math.sin(math.pi * j / k) ** .75, z) for j in range(k + 1)] for z, w, h in B]; grid(rows, lambda u, v: cell('toe', u, .15 + .8 * v), lambda q: V(x, .1, min(max(q[2], -.6), 1.0)))
    for e, w in ((rows[-1], 0), (rows[0], 1)): put([(e[j], e[j + 1], e[0]) for j in range(1, k)], [(cell('toe', .5, .8),) * 3] * (k - 1), V(x, .1, w), False, .2)


def arm(s):
    K = '.L' if s > 0 else '.R'; M = lambda x, y, z: V(x * s, y, z); sh, e, wr = rig.AT['Arm' + K], rig.AT['Fore' + K], rig.AT['Hand' + K]; ua = (e - sh) / np.linalg.norm(e - sh); fa = (wr - e) / np.linalg.norm(wr - e); bind(rig.arm(K)); n = pick(8, 4, 3)
    if H.L == 2: tube([sh + ua * .4, wr], [.85, .95], 3, 'sleeve', 1, False); bind(rig.only('Hand' + K)); tube([wr, wr + fa * 1.7], [.6, .5], 3, 'hand', 1, False); return
    rows = [(sh + ua * .15, .5), (sh + ua * .75, .78), (e - ua * .3, .84), (e + fa * .4, .84), (wr - fa * .1, .97)] if H.L == 0 else [(sh + ua * .3, .6), (e, .84), (wr - fa * .1, .97)]
    tube([p for p, _ in rows], [r for _, r in rows], n, 'sleeve', 1, False)
    if H.L == 0: tube([wr - fa * .1, wr - fa * .45], [.97, .6], n, 'leather', 1, False, 1, .55)
    bind(rig.only('Hand' + K)); h = wr + fa * .62 + M(0, 0, .1); side = M(1, 0, 0)
    if H.L == 0:
        tube([wr - fa * .5, wr + fa * .1, h, h + fa * .6, h + fa * 1.02, h + fa * 1.2], [.46, .55, .72, .7, .5, .16], 6, 'hand', .85, True, 1, 0, side); tube([h + M(-.18, .2, .4), h + fa * .35 + M(-.3, 0, .72), h + fa * .75 + M(-.38, 0, .68), h + fa * .95 + M(-.4, 0, .6)], [.2, .28, .24, .06], 5, 'hand', 1, True)
    else: tube([wr, h + fa * .2, h + fa * 1.15], [.5, .76, .4], 5, 'hand', .85, True, 1, 0, side)


# ---------------------------------------------------------------- cape
def drape(q):
    """The cape hangs from the chest; over the arms it goes with them a little."""
    t = rig.ramp(abs(q[0]), 1.3, 3.5); k = '.L' if q[0] > 0 else '.R'; return {'Chest': 1 - .9 * t, 'Shoulder' + k: .2 * t, 'Arm' + k: .7 * t}


def hood(a, r):
    b = math.cos(math.radians(a)) < 0
    if r == 0: return el(a, 1.45, 1.3 if b else 1.2, at(a, 8.0, 8.45, 8.9, 9.05, 8.95, 8.75, 8.6))
    if r == 1: return el(a, 1.95, 1.65 if b else 1.6, at(a, 8.12, 8.72, 9.2, 9.42, 9.35, 9.12, 9.0))
    if r == 2: return el(a, 2.75, 2.2 if b else 1.92, at(a, 8.05, 8.55, 9.0, 9.25, 9.0, 8.45, 8.25))
    if r == 3: return el(a, 3.1, 2.62 if b else 2.05, at(a, 7.92, 8.25, 8.6, 8.85, 8.3, 7.5, 7.2))
    return el(a, 2.75, 2.25 if b else 1.8, at(a, 7.95, 8.2, 8.55, 8.75, 8.25, 7.5, 7.2))
def gap(r): return 3 + 7 * r     # the cape opens in front
def cape(a, r):
    """r 0 under the hood, 1 the hem"""
    b = math.cos(math.radians(a)) < 0; y0 = at(a, 8.0, 8.35, 8.75, 8.95, 8.75, 8.2, 8.0); y1 = at(a, 6.4, 6.55, 7.18, 7.66, 7.18, 6.52, 6.36); g = r ** .55; f = 1 + (.02 * r * math.cos(math.radians(a * 7)) if H.L == 0 else 0)
    return el(a, (2.35 + 1.98 * g) * f, ((2.0 if b else 1.75) + (.62 if b else .55) * g) * f, y0 + (y1 - y0) * r)


def mantle():
    H.part('Cape'); bind(drape); n = pick(20, 8, 5); inner = lambda m: V(m[0] * .45, m[1] - .8, m[2] * .3)
    core = lambda m: V(m[0], 0, m[2]) / max(np.hypot(m[0], m[2]), .01) * 1.9 + V(0, m[1] - .35 if m[1] < 8.6 else 8.5, 0)
    round_(hood, pick((0, 1, 2, 3), (1, 3), (1, 3)), 'capeF', 'capeB', all_round(n), core)
    if H.L == 0: round_(hood, (3, 4), 'capeF', 'capeB', all_round(n), lambda m: m + V(0, 1, 0), 0, .45)
    rows = pick((0, .35, .7, 1), (0, 1), (0, 1)); T = np.linspace(0, 1, pick(12, 6, 4))
    for s in (1, -1):     # the edge of the cape runs outwards on its way down, so each side is laid out by itself
        for front in (1, 0):
            surf = lambda t, r: cape(s * ((gap(r) + (90 - gap(r)) * t) if front else 90 + 90 * t), r)
            def uv(t, r):
                a0 = gap(r) if front else 0; b = a0 + (90 - a0) * (t if front else 1 - t); k = math.sin(math.radians(a0)); x = k + (1 - k) * (.5 * (b - a0) / (90 - a0) + .5 * (math.sin(math.radians(b)) - k) / (1 - k)); b = math.degrees(math.asin(min(x, 1))); return seen('capeF' if front else 'capeB', cape(s * (b if front else 180 - b), r))
            P, U = [], []
            for r0, r1 in zip(rows, rows[1:]):
                for a, b in zip(T, T[1:]): c = [(a, r0), (b, r0), (b, r1), (a, r1)]; q = [surf(*k) for k in c]; w = [uv(*k) for k in c]; P += [(q[0], q[1], q[2]), (q[0], q[2], q[3])]; U += [(w[0], w[1], w[2]), (w[0], w[2], w[3])]
            put(P, U, inner)
    if H.L == 2: return
    # the stole: two bands over the cape, down to the belt
    bind(rig.torso); ys = pick((8.5, 7.4, 6.35, 5.85, 5.62), (8.5, 6.35, 5.62))
    for s in (1, -1):
        def on(x, y, up=0.0): z = lambda *v: float(np.interp(y, (5.3, 5.85, 6.35, 7.3, 8.4), v)); return V(x * s, y, z(2.2, 2.24, 2.5, 2.4, 2.2) * math.sqrt(1 - (x / z(3.3, 3.4, 4.4, 4.0, 3.4)) ** 2) + up)
        t = lambda q: seen('stole', V(-abs(q[0]), q[1], 0)); a, b = 1.27, 2.1; T, U = [], []
        for y, z in zip(ys, ys[1:]): q = [on(a, y), on(b, y), on(b, z), on(a, z)]; T += [(q[0], q[1], q[2]), (q[0], q[2], q[3])]; U += [[t(q[i]) for i in k] for k in ((0, 1, 2), (0, 2, 3))]
        q = [on(a, ys[-1]), on(b, ys[-1]), on((a + b) / 2, 5.28)]; T.append(q); U.append([t(k) for k in q]); put(T, U, lambda m: m - V(0, 0, 1), False)
        if H.L == 0:     # its sides
            for e in (a, b): grid([[on(e, y), on(e, y, -.14)] for y in ys], lambda u, v: cell('stole', .2, .5), V((a + b) / 2 * s, 7, 1.8), smooth=False, dark=.35)
    # the clasp
    bind(rig.only('Chest')); c = V(0, 8.02, 2.2); o = [(0, .5), (.16, .06), (.3, .3), (.5, .04), (.7, .3), (.84, .06), (1, .5), (.84, .94), (.7, .7), (.5, .96), (.3, .7), (.16, .94)]
    if H.L: o = o[::3]
    p = [c + V((u - .5) * 1.5, (.5 - v) * .48, -.12 * abs(u - .5) * 2) for u, v in o]; put([(p[i], p[(i + 1) % len(p)], c + V(0, 0, .2)) for i in range(len(p))], [(cell('clasp', *o[i]), cell('clasp', *o[(i + 1) % len(o)]), cell('clasp', .5, .5)) for i in range(len(p))], c - V(0, 0, 1), False)


# ---------------------------------------------------------------- belt, book, pouch, potion
def belt():
    H.part('Belt'); bind(rig.torso); n = pick(16, 8, 4)
    grid([ring((0, y, 0), a, b, -180, 180, n) for y, a, b in ((5.78, 2.24, 1.74), (5.1, 2.32, 1.82))], lambda u, v: cell('belt', tri(u * 4), v), lambda m: V(0, m[1], 0))
    if H.L == 0: grid([ring((0, 5.78, 0), 2.24, 1.74, -180, 180, n), ring((0, 5.78, 0), 1.95, 1.45, -180, 180, n)], lambda u, v: cell('leather', tri(u * 6), v), V(0, 5, 0), dark=.2)
    if H.L == 2: return
    box(V(0, 5.44, 1.84), V(1.05, .68, .16), np.eye(3), 'buckle', 'leather')
    def hang(q): w = rig.skirt(q); return lambda _: w
    def thing(a, y, out, size, name, side, tilt):
        p = robe(a, y, out); o = p - V(0, y, 0); o[2] *= 2.4; b = axes(o + V(0, .28 * np.linalg.norm(o), 0) * tilt[0]); r = math.radians(tilt[1]); b = b @ np.array([[math.cos(r), -math.sin(r), 0], [math.sin(r), math.cos(r), 0], [0, 0, 1.0]]); bind(hang(p)); box(p, size, b, name, side); q = [p + b @ (V(x, y, -1) * size / 2) for x, y in ((1, 1), (-1, 1), (-1, -1), (1, -1))]; put([(q[0], q[1], q[2]), (q[0], q[2], q[3])], [(cell(side, 0, 0), cell(side, 1, 0), cell(side, 1, 1)), (cell(side, 0, 0), cell(side, 1, 1), cell(side, 0, 1))], p, False, .1); return p, b
    p, b = thing(-62, 4.35, .32, V(1.42, 1.62, .5), 'book', 'leather', (-.6, -9))
    if H.L == 0:     # the pages between the covers
        for sx, w in ((1, 'pages'),): c = p + b @ V(.72 * sx, 0, 0); q = [c + b @ V(.01, y * .74, z * .17) for y, z in ((1, 1), (1, -1), (-1, -1), (-1, 1))]; put([(q[0], q[1], q[2]), (q[0], q[2], q[3])], [(cell(w, 0, 0), cell(w, 1, 0), cell(w, 1, 1)), (cell(w, 0, 0), cell(w, 1, 1), cell(w, 0, 1))], p, False)
        x = robe(-50, 5.3, .16); tube([x, p + b @ V(.2, .85, .1)], [.16, .16], 4, 'leather', .4, False)
    p, b = thing(66, 4.4, .34, V(1.42, 1.3, .72), 'pouch', 'leather', (-.6, 5))
    if H.L: return
    grid([[p + b @ V(x * .73, y, z) for x in (-1, 1)] for y, z in ((.67, -.3), (.74, .1), (.6, .42), (.1, .46))], lambda u, v: cell('pouch', u, v * .5), p, smooth=False); x = robe(52, 5.3, .16); tube([x, p + b @ V(-.45, .7, .1)], [.15, .15], 4, 'leather', .4, False)
    # the potion hangs from the belt
    c = robe(27, 4.12, .42); c[0] = 1.09; bind(hang(c)); r = .43; E = (-90, -50, -15, 20, 55); rows = [[c + V(r * math.cos(math.radians(e)) * math.sin(q), r * math.sin(math.radians(e)), r * math.cos(math.radians(e)) * math.cos(q)) for q in np.radians(np.arange(8) * 45)] for e in E]
    rows += [[c + V(w * math.sin(q), y, w * math.cos(q)) for q in np.radians(np.arange(8) * 45)] for w, y in ((.14, .44), (.14, .62), (.17, .63), (.17, .82), (.01, .83))]
    T, U = [], []
    for A, B in zip(rows, rows[1:]):
        for j in range(8): q = [A[j], A[(j + 1) % 8], B[(j + 1) % 8], B[j]]; w = [seen('potion', V(1.09 - 1.09 + .985 + (k[0] - c[0]) * .93 + .09, k[1] - c[1] + 4.12, 0)) for k in q]; T += [(q[0], q[1], q[2]), (q[0], q[2], q[3])]; U += [(w[0], w[1], w[2]), (w[0], w[2], w[3])]
    put(T, U, lambda m: V(c[0], min(m[1], c[1] + .7), c[2])); tube([c + V(0, .7, 0), robe(27, 5.4, .2)], [.05, .05], 3, 'leather', 1, False)


# ---------------------------------------------------------------- head, hair, circlet
def head():
    H.head()     # the shared head and face
    if H.L < 2:
        for s in (1, -1):
            c = V(1.98 * s, 10.5, -.05); d = V(.66 * s, 0, -.42); n = pick(8, 5); e = [c + d * (.35 + .65 * math.cos(q)) + V(0, .52 * math.sin(q), 0) for q in np.linspace(-math.pi / 2 - .3, math.pi / 2 + .3, n)]; m = c + d * .45 + V(.02 * s, 0, .1)
            put([(e[i], e[i + 1], m) for i in range(n - 1)], [(cell('hand', .1, .2), cell('hand', .3, .2), cell('hand', .5, .9))] * (n - 1), m - V(.5 * s, 0, 2), True, .06); put([(e[i], e[i + 1], c + d * .3 + V(0, 0, -.3)) for i in range(n - 1)], [(cell('hand', .1, .2), cell('hand', .3, .2), cell('hand', .5, .5))] * (n - 1), c + V(0, 0, 2), True, .14)


def brim(a): return at(a, 12.3, 12.28, 12.2, 12.1, 11.9, 11.65, 11.55)     # the height of the circlet
def cap(a, r):
    """r 0 the crown, 1 the circlet, 2 the neck"""
    yb = brim(a); t = math.radians(90 * (1 - r)) if r <= 1 else 0
    if r <= 1: return el(a, 2.52 * math.cos(t) + .001, 2.42 * math.cos(t) + .001, yb + (14.22 - yb) * math.sin(t))
    k = r - 1; low = at(a, 11, 11, 11, 10.2, 9.7, 9.5, 9.45) + (.12 * math.cos(math.radians(a * 11)) if H.L == 0 else 0); w = float(np.interp(k, (0, .35, .7, 1), (2.52, 2.5, 2.3, 1.95))); return el(a, w, w * .97, yb + (low - yb) * k)


def lock(*p): bind(rig.only('Head')); H.lockk(*p)
def hair():
    H.part('Hair'); bind(rig.only('Head')); n = pick(18, 8, 6); mid = lambda m: V(0, min(m[1], 12.0) - .2, 0)
    round_(cap, pick((0, .3, .55, .8, 1), (0, .5, 1), (0, .55, 1)), 'hairB', 'hairB', all_round(n), mid)
    side = list(np.linspace(82, 278, pick(11, 5, 4))); round_(lambda a, r: cap(a if a <= 180 else a - 360, r), pick((1, 1.35, 1.7, 2), (1, 2), (1, 2)), 'hairB', 'hairB', side, mid)
    F = lambda a, y, r=2.4: el(a, r, r * .96, y); m = V(0, 11, 0); soft = V(0, 0, .05)
    # fringe: from the circlet to the brows, long locks before the ears, flicks at the sides
    if H.L < 2:
        for a, y, b, t, w in ([(-4, 12.35, 9, 10.85, 1.0), (-14, 12.35, -8, 11.2, .8), (12, 12.35, 20, 11.45, .7), (-34, 12.35, -36, 11.35, 1.05), (34, 12.35, 38, 11.35, 1.05), (-52, 12.3, -55, 10.7, 1.15), (52, 12.3, 55, 10.7, 1.15)] if H.L == 0 else [(0, 12.35, 5, 10.9, 1.5), (-42, 12.35, -48, 10.9, 1.8), (42, 12.35, 48, 10.9, 1.8)]): lock(F(a, y), F(b, t, 2.36), w, m, soft)
        for s in (1, -1):
            for a, y, b, t, w in ([(64, 12.2, 57, 8.75, .95), (78, 12.1, 74, 9.6, 1.0)] if H.L == 0 else [(68, 12.2, 62, 8.9, 1.3)]): lock(F(a * s, y, 2.45), F(b * s, t, 2.42), w, m, V(.14 * s, 0, 0), 0, True)
            if H.L == 0: lock(F(76 * s, 12.0, 2.4), V(3.15 * s, 11.2, .75), .8, V(0, 11.6, 0), V(.1 * s, -.2, 0), 0, True)
    # the bun
    bind(rig.only('Head')); E = pick((-60, -30, 0, 30, 60, 90), (-50, 5, 90), (-65, 5, 90)); f = lambda a, e: el(a, 1.36 * math.cos(math.radians(e)) * (1 + (.05 * math.cos(math.radians(a * 6)) if H.L == 0 else 0)) + .001, 1.3 * math.cos(math.radians(e)) + .001, 15.0 + (.95 if e > 0 else .85) * math.sin(math.radians(e)))
    ang = all_round(pick(14, 7, 4)); T, U = [], []
    for a, b in zip(E, E[1:]):
        for i in range(len(ang) - 1): c = [(ang[i], b), (ang[i + 1], b), (ang[i + 1], a), (ang[i], a)]; q = [f(*k) for k in c]; w = [seen('bun', k * V(1, 1, 1)) for k in q]; T += [(q[0], q[1], q[2]), (q[0], q[2], q[3])]; U += [(w[0], w[1], w[2]), (w[0], w[2], w[3])]
    put(T, U, V(0, 15, 0))
    if H.L == 0:
        for s in (1, -1): lock(V(.8 * s, 14.4, .1), V(1.75 * s, 14.55, .15), .5, V(0, 15.2, 0), V(0, -.2, 0), 0, True)


def circlet():
    H.part('Circlet'); bind(rig.only('Head')); out = lambda a, y, d=0.0: el(a, 2.62 + d, 2.53 + d, y)
    if H.L == 2: return
    # the comb and the band round the bun
    grid([ring((0, y, 0), r, r, -180, 180, pick(12, 6)) for y, r in ((14.45, 1.08), (13.88, 1.28))], lambda u, v: cell('bunband', tri(u * 4), v), V(0, 14, 0))
    o = [(0, 1), (.03, .72), (.13, .42), (.24, .36), (.36, .22), (.5, .02), (.64, .22), (.76, .36), (.87, .42), (.97, .72), (1, 1)] if H.L == 0 else [(0, 1), (.13, .42), (.5, .02), (.87, .42), (1, 1)]
    plate('comb', [(u * 100, v * 100) for u, v in o], lambda u, v: V(math.sin((u - .5) * 1.75) * 1.4, 14.98 - .86 * v, math.cos((u - .5) * 1.75) * 1.4 - .06), V(0, 0, .1), None)
    if H.L == 1:
        grid([[out(a, brim(a if a <= 180 else a - 360) + d, .04) for a in np.linspace(0, 360, 13)] for d in (.17, -.17)], lambda u, v: cell('silver', tri(u * 8), v), lambda m: V(0, m[1], 0), smooth=False)
    else:     # two silver strands that wind round each other
        k = 36
        for sg in (1, -1):
            rows = []
            for i in range(k):
                a = 360 * i / k; w = math.radians(a * 5) + math.pi / 2; b = a if a <= 180 else a - 360; p = out(a, brim(b) + .2 * sg * math.cos(w), .05 + .05 * sg * math.sin(w)); o_ = p - V(0, p[1], 0); o_ /= np.linalg.norm(o_); rows.append([p + V(0, .12, 0), p + o_ * .1, p - V(0, .12, 0)])
            rows.append(rows[0]); grid(rows, lambda u, v: cell('silver', tri(v * 20), .08 + .84 * u), lambda m: m - V(m[0], 0, m[2]) * .1, smooth=False)
    for a, y, w, h, name in ((0, 12.38, .42, .52, 'gem'), (180, 11.55, .38, .4, 'gem')):
        c = out(a, y, .1); z = V(0, 0, 1 if a == 0 else -1); q = [c + V(0, h, 0), c + V(w, 0, 0), c - V(0, h * 1.05, 0), c - V(w, 0, 0)]; t = [(.5, .06), (.95, .42), (.5, .97), (.05, .42)]; tip = c + z * .16
        put([(q[i], q[(i + 1) % 4], tip) for i in range(4)], [(cell(name, *t[i]), cell(name, *t[(i + 1) % 4]), cell(name, .5, .42)) for i in range(4)], c - z, False)


def build():
    out = {}
    for H.L, nm in enumerate(('near', 'raid', 'far')):
        H.parts = {}
        for f in (body, mantle, belt, head, hair, circlet): f()
        for p, m in H.parts.items():
            if m['p']: out[p + '_' + nm] = m
        print('STAT', nm, {p: len(m['p']) // 3 for p, m in H.parts.items()}, 'all', sum(len(m['p']) for m in H.parts.values()) // 3)
    return out


if __name__ == '__main__':
    if len(sys.argv) > 1: painted(sys.argv[1])
    H.OUT = OUT; H.save(build())
