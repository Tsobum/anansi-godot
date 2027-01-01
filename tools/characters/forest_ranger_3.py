# The third forest ranger: laced leather bodice with crossed straps over green, shoulder cape of leaves, torn cloak, short trousers with side flaps, strap round the thigh, turned-down boots, fair hair with a braid, on the skeleton of rig.py. Her hood with the sprig and the quiver are models of their own (headgear.py). Parts: Body, Skirt, Cape, Leaves, Belt, Head, Hair; levels near, raid, far.
#   python3 tools/characters/forest_ranger_3.py PICTURE     PICTURE: front and back drawn on template/hero_template.png; writes assets/characters/forest_ranger_3.png and forest_ranger_3.glb
#   python3 tools/characters/forest_ranger_3.py             only the model
# She wears the first forest ranger's legs, arms and cloak and the second fighter's hair in her own paint. The leaves, the cloak and the hair under the hood are painted here: the picture shows only parts of them.
import os, sys, math
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rig, paint, flat, plate_hero as H, paladin, forest_ranger as ranger, assassin_2, fighter_2, archer, paladin_2, arctic_ranger
from rig import V
from plate_hero import put, grid, bind, pick, cell, tube
from flat import seen, round_, laid, el, tri, all_round
from paladin_2 import P, Q, stone
OUT = os.path.dirname(os.path.abspath(__file__)) + '/../../assets/characters/forest_ranger_3'
FLAT = {'torsoF': ('f', (400, 735, 890, 1180), (330, 300)), 'torsoB': ('b', (358, 735, 848, 1180), (330, 300)), 'hairF': ('f', (335, 180, 955, 735), (320, 286)), 'hairB': ('b', (293, 180, 913, 735), (320, 286))}
CUT = {
    'vambrace': Q('f', (192, 235), (282, 322), (222, 498), (110, 488), (96, 136)), 'cuff': Q('f', (122, 522), (205, 527), (178, 566), (92, 586), (72, 48)), 'wrap': Q('f', (290, 335), (338, 372), (282, 476), (240, 455), (72, 92)), 'glove': Q('f', (212, 522), (276, 556), (272, 600), (205, 592), (64, 48)),
    'bootcuff': Q('b', (395, 890), (682, 905), (684, 990), (388, 975), (140, 48)), 'boot': Q('b', (420, 1022), (658, 1022), (632, 1192), (410, 1192), (120, 92)), 'laces': Q('f', (540, 958), (637, 958), (626, 1132), (530, 1132), (64, 100)), 'foot': Q('f', (482, 1152), (664, 1160), (672, 1234), (462, 1236), (136, 60)),
    'shorts': Q('b', (600, 560), (760, 560), (735, 705), (590, 690), (88, 88)), 'flap': Q('f', (556, 540), (657, 540), (608, 674), (530, 655), (88, 100)), 'pouch': Q('f', (462, 385), (562, 412), (530, 575), (412, 545), (92, 100)), 'leather': Q('f', (915, 386), (1040, 366), (1040, 398), (915, 420), (110, 24)), 'collar': Q('f', (726, 808), (812, 852), (832, 900), (722, 850), (64, 36), 180),
    'braid': ('f', ((462, 712), (528, 712), (534, 926), (492, 926)), (48, 150)),
}
MADE = {'face': (400, 347), 'skin': (96, 64), 'gold': (32, 16), 'leaves': (250, 120), 'leaf': (48, 72), 'cape': (112, 304), 'strands': (96, 120)}
flat.setup(FLAT, CUT, MADE, {'torsoF': (V(0, 7, 0), V(.92, 1, 1)), 'torsoB': (V(0, 7, 0), V(.92, 1, 1)), 'hairF': (V(0, 11.8, 0), V(.92, .96, 1)), 'hairB': (V(0, 11.8, 0), V(.92, .96, 1))}, (), {'hair': 'strands', 'pants': 'skin', 'sleeve': 'skin', 'fur': 'bootcuff', 'steel': 'gold'})

# the end of the hair round the head: angle (0 in front, 90 her left), height; the fringe in the picture
BACK = [(94, 10.9), (99, 9.9), (108, 9.5), (118, 9.7), (130, 9.3), (142, 9.5), (155, 9.15), (168, 9.4), (180, 9.1)]
ENDS = [(-a, y) for a, y in BACK[::-1]] + [(-80, 11.05), (-62, 11.1), (-50, 11.3), (-38, 11.6), (-27, 11.7), (-18, 12.05), (-12, 11.3), (-4, 11.6), (3, 11.5), (11, 12.1), (20, 12.75), (30, 12.1), (40, 11.5), (50, 11.2), (64, 11.0), (80, 11.0)] + BACK
FRINGE = [(545, 470), (575, 405), (640, 330), (720, 280), (800, 262), (880, 262), (985, 290), (1060, 340), (1120, 400), (1150, 440), (1140, 590), (1085, 590), (1095, 520), (1078, 440), (1045, 490), (1030, 440), (1000, 380), (955, 292), (942, 300), (930, 370), (860, 490), (850, 460), (770, 520), (775, 440), (765, 370), (680, 460), (640, 480), (600, 466)]


# ---------------------------------------------------------------- paint
def tresses(rs, w, h, top=.02, tone=(206, 158, 96), line_=(128, 84, 46)):
    """Hair that falls from the crown, w x h, with a band of light."""
    from PIL import Image, ImageDraw, ImageFilter
    q = Image.new('RGB', (w * 2, h * 2), tuple(int(c * .9) for c in tone)); d = ImageDraw.Draw(q); t = np.linspace(0, 1, 14); line = lambda e, b: [(w + (e - .5) * 2.5 * w * math.sin(min(k * 1.35, 1) * math.pi / 2) + b * math.sin(k * 5), (top + k * 1.02) * h * 2) for k in t]
    for e in rs.permutation(np.linspace(0, 1, 150)): k = rs.uniform(-1, 1); d.line(line(e, rs.uniform(-5, 5)), fill=tuple(int(c * (1 + .13 * k)) for c in tone), width=int(rs.randint(9, 20)), joint='curve')
    for e in np.linspace(.04, .96, 17): d.line(line(e + rs.uniform(-.02, .02), rs.uniform(-8, 8))[int(rs.randint(1, 5)):int(rs.randint(8, 14))], fill=line_, width=3, joint='curve')
    a = np.array(q.filter(ImageFilter.GaussianBlur(.8)).resize((w, h), Image.LANCZOS)).astype(float); y = np.linspace(0, 1, h)[:, None]; z = .33 + .05 * np.sign(np.sin(np.linspace(0, 1, w)[None] * 46 + 2 * np.sin(np.linspace(0, 9, w))[None])); return np.clip(a * (1.02 - .2 * np.clip(y - .6, 0, 1))[:, :, None] + 34 * np.exp(-((y - z) / .07) ** 2)[:, :, None], 0, 255)


def leaf(d, x, y, w, h, c, lean=0.0, k=1):
    """A leaf that hangs down from x, y."""
    o = [(0, 0), (-.42, .2), (-.5, .48), (-.28, .78), (0, 1), (.28, .78), (.5, .48), (.42, .2)]; p = [(x + a * w + lean * b, y + b * h) for a, b in o]; dark = tuple(int(v * .42) for v in c); d.polygon(p, fill=c); d.polygon([p[i] for i in (0, 4, 5, 6, 7)], fill=tuple(int(v * .86) for v in c)); d.line(p + p[:1], fill=dark, width=2 * k); d.line([p[0], p[4]], fill=dark, width=k)
    for b in (.3, .5, .7): [d.line([(x + lean * b, y + b * h), (x + s * .36 * w * (1.15 - b * .6) + lean * (b - .1), y + (b - .14) * h)], fill=tuple(int(v * .62) for v in c), width=k) for s in (1, -1)]


def painted(path):
    from PIL import Image, ImageDraw, ImageFilter
    pic = flat.pictures(path); im = Image.fromarray; rs = np.random.RandomState(4); cut = flat.straight(pic, CUT); blur = lambda q, r: np.array(im(np.clip(q, 0, 255).astype('uint8')).filter(ImageFilter.GaussianBlur(r))).astype(float)
    def area(s): h = Image.new('L', (1248, 1664)); ImageDraw.Draw(h).polygon(s, fill=255); return h
    for k, (p, b, wh) in FLAT.items():
        a = pic[p][1].copy(); m = flat.MID[p]
        if k == 'torsoF': a[815:940, 484:552] = a[815:940, 2 * m - 551:2 * m - 483][:, ::-1]     # without the end of the braid
        if k == 'torsoB':     # without the quiver: the left half counts for both, belts and strap go on to the middle
            a[1005:1180, 500:604] = a[1005:1180, 484:498].mean(1)[:, None]; i = im(a); d = ImageDraw.Draw(i); d.polygon([(604, 800), (604, 1006), (500, 1006), (524, 985), (592, 890), (560, 800)], fill=(116, 78, 56))
            for w, c in ((34, (62, 40, 34)), (27, (138, 94, 66))): d.line([(500, 950), (604, 908)], fill=c, width=w)
            a = np.array(i); a[:, 603:] = np.pad(a[:, :603][:, ::-1], ((0, 0), (0, 42), (0, 0)), 'edge')[:, :645]
        if k in ('hairF', 'hairB'):     # the drawn fringe on painted hair, with equal light at the sides, so that front and back meet
            h = tresses(rs, b[2] - b[0], b[3] - b[1])
            if p == 'f': f = blur(np.array(area([P(*c, 180) for c in FRINGE]).filter(ImageFilter.MinFilter(9))), 4)[b[1]:b[3], b[0]:b[2], None] / 255; h = h * (1 - f) + pic[p][0][b[1]:b[3], b[0]:b[2]] * f
            a[b[1]:b[3], b[0]:b[2]] = np.clip(h, 0, 255)
        cut[k] = im(a).crop(b).resize(wh, Image.LANCZOS)
    cut['strands'] = im(tresses(rs, 288, 120)[:, 96:192].astype('uint8'))
    # the cape of leaves: green cloth at the neck, then rows of leaves, the lower ones first
    w, h = MADE['leaves']; q = Image.new('RGB', (w * 3, h * 3), (80, 98, 68)); d = ImageDraw.Draw(q); tone = lambda t: tuple(int(v) for v in np.array((146, 156, 86)) * (1 - t) + np.array((98, 120, 82)) * t + rs.randint(-12, 13))
    for r in (3, 2, 1, 0):
        for i in range(-1, 14): leaf(d, (i + .5 * (r % 2)) * w * 3 / 12, (.2 + .2 * r) * h * 3 + rs.randint(-7, 8), 84, 128, tone(r / 3), rs.randint(-10, 11), 2)
    for i in range(30): x = rs.randint(0, w * 3); d.line([(x, 0), (x + rs.randint(-20, 21), h * 3 * .17)], fill=(48, 74, 44) if i % 2 else (96, 128, 74), width=7)
    cut['leaves'] = q.resize((w, h), Image.LANCZOS); q = Image.new('RGB', (144, 216), (124, 140, 80)); leaf(ImageDraw.Draw(q), 72, 0, 142, 214, (150, 162, 90), 0, 4); cut['leaf'] = q.resize(MADE['leaf'], Image.LANCZOS)
    cut['cape'] = im(np.clip(archer.cloth(rs, (104, 114, 82)), 0, 255).astype('uint8')).crop((60, 0, 172, 318)).resize((112, 304), Image.LANCZOS)
    u = np.abs(np.linspace(-1, 1, 96))[None, :, None]; q = blur(rs.rand(64, 96) * 255, 6); cut['skin'] = im(np.clip(np.array([252, 226, 204]) * (1 - u ** 2) + np.array([242, 200, 176]) * u ** 2 + (q - q.mean())[:, :, None] * .5, 0, 255).astype('uint8'))
    w, h = 88, 100; n = blur(np.array(im((rs.rand(9, 8) * 255).astype('uint8')).resize((w, h), Image.BICUBIC)), 1)[:, :, None] / 255 - .5; a = np.array((112, 136, 86)) * (1 + .22 * n); x, y = np.arange(w)[None, :, None], np.arange(h)[:, None, None]; e = np.minimum(w - 1 - x, h - 1 - y)     # the flap, whole: a pouch hides most of it in the picture
    a = np.where(e < 10, np.array((206, 168, 96)) * (1 + .2 * n), a); a = np.where((e > 9) & (e < 12) | (e < 2), a * .42, a); i = im(np.clip(a, 0, 255).astype('uint8')); d = ImageDraw.Draw(i); d.polygon([(77, 88), (77, 70), (72, 75), (68, 70), (66, 79), (58, 81), (63, 88)], fill=(206, 168, 96), outline=(74, 60, 40)); cut['flap'] = i
    v = np.linspace(-1, 1, 16)[:, None, None]; cut['gold'] = im(np.clip(np.array([204, 164, 88]) - 60 * np.abs(v + .15) + 14 * rs.rand(1, 4, 1).repeat(8, 1), 0, 255).astype('uint8'))
    cut['face'] = paint.face(*MADE['face'], rs, **{**paint.WOMAN, 'hair': (158, 112, 62)}); flat.sheet(cut, OUT + '.png')


# ---------------------------------------------------------------- body: bodice with its points, collar; short trousers, legs, arms
trunk, wide = ranger.trunk, assassin_2.wide
HEM = ((0, 9, 20, 34, 60, 90, 130, 180), (5.0, 4.75, 4.36, 4.55, 4.72, 4.75, 4.6, 4.48))
def body():
    H.part('Body'); bind(rig.torso); mid = lambda m: V(0, m[1], 0); A = all_round(pick(16, 8, 4)); round_(trunk, pick((8.8, 8.2, 7.4, 6.5, 5.7, 4.95), (8.8, 7.6, 6.1, 4.95), (8.7, 4.95)), 'torsoF', 'torsoB', A, mid)
    N_ = all_round(pick(12, 6, 4)); grid([[el(a, r, r * .94, y) for a in N_] for y, r in ((9.3, 1.24), (8.5, 1.45))], lambda u, v: cell('skin', tri(u * 3), v), mid)
    if H.L < 2: B = np.linspace(18, 342, pick(13, 7)); grid([[el(a, r, r * .96, y - .3 * max(0, 1 - min(a, 360 - a) / 60)) for a in B] for y, r in ((9.34, 1.42), (8.5, 1.64))], lambda u, v: cell('collar', 1 - tri(u * 2), v), mid)
    bind(rig.skirt)     # the trousers: hips, then a wide end round each thigh
    grid([[el(a, rx, rz, y, 2.3) for a in N_] for y, rx, rz in pick(((5.1, 2.0, 1.54), (4.3, 2.4, 1.64), (3.75, 2.2, 1.2), (3.6, 1.4, .4)), ((5.1, 2.0, 1.54), (4.2, 2.4, 1.6), (3.65, 1.6, .6)), ((5.0, 2.0, 1.54), (3.7, 2.1, 1.1)))], lambda u, v: cell('shorts', tri(u * 4), v), lambda m: V(0, m[1] + .5, 0))
    for s in (1, -1):
        K = '.L' if s > 0 else '.R'; x = 1.6 * s; n = pick(10, 6, 4); ranger.leg(s, False); ranger.arm(s); bind(rig.leg(K)); R = lambda y, r, dx=0.0: [V(x - dx * s + math.sin(q) * r, y, math.cos(q) * r) for q in np.linspace(0, 2 * math.pi, n + 1)]; grid([R(4.5, 1.16, .25), R(3.34, 1.28)], lambda u, v: cell('shorts', tri(u * 3), .3 + .7 * v), lambda m: V(x, m[1], 0))
        if H.L: continue
        grid([R(3.34, 1.28), R(3.5, 1.02)], lambda u, v: cell('shorts', tri(u * 3), .95), V(x, 5, 0), dark=.35); laid([[V(x + math.sin(q) * r, y, z + math.cos(q) * r) for q in (-.5, 0, .5)] for y, r, z in ((1.72, .9, .02), (1.0, .86, .06), (.62, .9, .1))], None, V(x, 1.1, 0), uv=lambda q: cell('laces', .5 + (q[0] - x) / .94, (1.74 - q[1]) / 1.16))
        grid([R(2.34, 1.02), R(2.28, 1.14), [p + V(0, .1 * math.cos(i * 2.1), 0) for i, p in enumerate(R(1.5, 1.26))], R(1.62, .9)], lambda u, v: cell('bootcuff', tri(u * 2), v), lambda m: V(x, m[1], 0))     # turned down
        e, wr = rig.AT['Fore' + K], rig.AT['Hand' + K]; fa = (wr - e) / np.linalg.norm(wr - e); bind(rig.arm(K)); arctic_ranger.tuft(e + fa * .12, -fa, .88, .4, 10)     # leaves at the bracer
        sh = rig.AT['Arm' + K]; ua = (e - sh) / np.linalg.norm(e - sh); o = np.cross(ua, V(0, 0, 1)); o /= np.linalg.norm(o); z = np.cross(o, ua); c = sh + ua * (np.linalg.norm(e - sh) * .62); grid([[c + ua * t + (o * math.cos(q) + z * math.sin(q)) * .86 for q in np.linspace(0, 2 * math.pi, 9)] for t in (-.2, .1)], lambda u, v: cell('leather', tri(u * 3), v), lambda m: c + ua * ((m - c) @ ua))     # the hem of the sleeve
        if s > 0: bind(rig.leg(K)); grid([R(3.08, 1.24), R(2.78, 1.27)], lambda u, v: cell('leather', tri(u * 4), v), lambda m: V(x, m[1], 0)); ranger.pouch(V(2.86, 2.86, .1), V(.5, .8, .3), rig.leg(K))     # the strap round her left thigh


# ---------------------------------------------------------------- skirts of the bodice, flaps with golden edges
def skirt():
    H.part('Skirt'); mid = lambda m: V(0, m[1] + .3, 0); bind(rig.skirt)
    paladin_2.hip_plate('flap', 33, 2, 5.0, 3.72, .04, .2)
    if H.L == 2: return
    A = pick([-180, -155, -130, -105, -80, -57, -34, -20, -9, 0, 9, 20, 34, 57, 80, 105, 130, 155, 180], [-180, -130, -80, -34, -20, 0, 20, 34, 80, 130, 180], None); low = lambda a: float(np.interp(abs(a), *HEM)); f = lambda a, t: wide(a, 5.2 + (low(a) - 5.2) * t, .05 + .24 * t); round_(f, (0, 1), 'torsoF', 'torsoB', A, mid)
    if H.L == 0: grid([[f(a, 1) + V(0, .09, 0) + el(a, .03, .03, 0) for a in A], [f(a, 1) - V(0, .03, 0) + el(a, .04, .04, 0) for a in A]], lambda u, v: cell('gold', tri(u * 6), v), mid); grid([[f(a, 1) for a in A], [f(a, 1) * V(.93, 1, .92) for a in A]], lambda u, v: cell('leather', tri(u * 6), v), V(0, 9, 0), dark=.3)


# ---------------------------------------------------------------- cape of leaves over the shoulders, clasp
ROWS = ((24, 1.5, 1.42, (8.8, 9.1, 9.35, 9.35, 9.3)), (24, 2.5, 1.95, (8.4, 8.9, 9.25, 9.2, 9.1)), (25, 3.6, 2.3, (8.1, 8.3, 8.55, 8.35, 8.15)), (26, 4.35, 2.6, (7.9, 7.75, 7.55, 7.3, 7.1)))
def leaves():
    H.part('Leaves'); n = pick(9, 5, 3); rows = pick((0, 1, 2, 3), (0, 1, 2, 3), (1, 2, 3))
    for s in (1, -1):
        K = '.L' if s > 0 else '.R'; bind(lambda q: (lambda t: {'Chest': 1 - t, 'Shoulder' + K: .5 * t, 'Arm' + K: .5 * t})(rig.ramp(abs(q[0]), 1.6, 3.9)))
        def at_(c, r):
            i = min(int(r), 2); g, rx, rz, *y = [x + (z - x) * (r - i) for x, z in zip((*ROWS[i][:3], *ROWS[i][3]), (*ROWS[i + 1][:3], *ROWS[i + 1][3]))]; a = g + (180 - g) * c; return el(s * a, rx, rz, float(np.interp(a, (0, 45, 90, 135, 180), y)), 2.0)
        C = np.linspace(0, 1, n + 1); zig = lambda i, r: V(0, (.14 if i % 2 else -.1) if r == 3 and H.L < 2 else 0, 0); M = [[at_(c, r) + zig(i, r) for i, c in enumerate(C)] for r in rows]; grid(M, lambda u, v: cell('leaves', .02 + .96 * u, v), lambda m: V(m[0] * .6, m[1] - 1, m[2] * .4), smooth=H.L == 0)
        if H.L: continue
        grid([M[-1], [q * V(.9, 1, .88) + V(0, .14, 0) for q in M[-1]]], lambda u, v: cell('cape', tri(u * 3), .5), V(2 * s, 12, 0), dark=.35)
        for r, k in ((2.95, 10), (2.2, 9), (1.45, 7)):     # leaves that stand off, two triangles each
            T, U = [], []
            for i in range(k):
                c = (i + .5 + .25 * (-1) ** int(r * 2)) / (k + .4); p, q = at_(c, r - .5), at_(c, r); d = q - p; d /= np.linalg.norm(d); o = V(q[0] * .6, .9, q[2]); o -= d * (o @ d); o /= np.linalg.norm(o); x = np.cross(d, o); L_ = [q - d * .5 + o * .05, q - x * .29 + o * .03 - d * .05, q + d * .36 + o * .2, q + x * .29 + o * .03 - d * .05]; w = [cell('leaf', *t) for t in ((.5, .03), (.05, .46), (.5, .96), (.95, .46))]; T += [(L_[0], L_[1], L_[2]), (L_[0], L_[2], L_[3])]; U += [(w[0], w[1], w[2]), (w[0], w[2], w[3])]
            put(T, U, lambda m: V(m[0] * .6, m[1] - 1, m[2] * .4), False)
    if H.L: return
    bind(rig.only('Chest'))
    for x in (590, 703): stone([(0, -19), (22, 0), (0, 19), (-22, 0)], (x, 784), 1.98, .12)
    tube([V(.0 + .46 * math.sin(q), 8.43 + .17 * math.cos(q), 2.04) for q in np.linspace(0, 2 * math.pi, 9)], [.05] * 9, 3, 'gold', 1, False)


def belt():
    H.part('Belt'); bind(rig.torso); mid = lambda m: V(0, m[1], 0)
    if H.L == 2: return
    A = all_round(pick(16, 8)); f = lambda a, y: wide(a, y, .1); round_(f, (5.86, 4.98), 'torsoF', 'torsoB', A, mid)
    if H.L == 0: grid([[f(a, 5.86) for a in A], [f(a, 5.86) * V(.93, 1, .92) for a in A]], lambda u, v: cell('leather', tri(u * 6), v), V(0, 5.4, 0), dark=.2)
    for a in (-63, 63): ranger.pouch(wide(a, 4.72, .5), V(1.0, 1.2, .6))


# ---------------------------------------------------------------- head, hair
def head(): H.head(True)
def hair():
    fighter_2.short(ENDS, [-180, -142, -108, -99, -94, -50, -38, -18, -12, 3, 20, 40, 50, 94, 99, 108, 142, 180], [-180, -120, -96, -38, -12, 20, 40, 96, 120, 180], (.9, .84, .94))
    if H.L == 2: return
    def follow(q): t = rig.ramp(9.6 - q[1], 0, 1.2); return {'Head': 1 - .8 * t, 'Chest': .8 * t}
    bind(follow); paladin.curl(pick([V(-2.0, 11.6, 1.3), V(-2.08, 10.8, 1.3), V(-2.0, 10.0, 1.4), V(-1.85, 9.3, 1.75), V(-1.66, 8.8, 2.15)], [V(-2.0, 11.5, 1.3), V(-2.0, 10.0, 1.4), V(-1.66, 8.8, 2.15)]), pick((.8, .95, .9, .75, .55), (.9, .9, .6)))     # at her right a lock that turns into a braid, at her left a loose one
    k = pick(10, 4); Y = np.linspace(9.0, 6.85, k); w = lambda i, y: ((.66, .48)[i % 2] if y > 7.95 else .28 if y > 7.6 else .46 if y > 7.2 else .04) if H.L == 0 else (.6, .5, .4, .05)[i]; paladin.curl([V(-1.66 + .1 * (9 - y), y, float(np.interp(y, (6.8, 7.6, 8.4, 9.0), (2.06, 2.36, 2.46, 2.2)))) for y in Y], [w(i, y) for i, y in enumerate(Y)], 'braid')
    paladin.curl(pick([V(2.0, 11.6, 1.3), V(2.1, 10.8, 1.3), V(2.02, 10.0, 1.45), V(1.85, 9.3, 1.85), V(1.62, 8.75, 2.2)], [V(2.0, 11.5, 1.3), V(2.04, 10.0, 1.45), V(1.62, 8.75, 2.2)]), pick((.8, .9, .75, .5, .03), (.9, .7, .05)))
    paladin.ears()


if __name__ == '__main__':
    if len(sys.argv) > 1: painted(sys.argv[1])
    H.OUT = OUT; H.save(flat.build((body, skirt, ranger.cape, leaves, belt, head, hair)))
