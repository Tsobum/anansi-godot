# The arctic ranger: torn grey tunic with crossed straps, fur on shoulders, cuffs and boots, blue scarf and shoulder plates, broad belt with a silver disc, pouches, ice crystal, blue paint on her cheeks, long white hair with braids, on the skeleton of rig.py. She carries the quiver of headgear.py. Parts: Body, Shoulders, Skirt, Scarf, Belt, Head, Hair; levels near, raid, far.
#   python3 tools/characters/arctic_ranger.py PICTURE     PICTURE: front and back drawn on template/hero_template.png; writes assets/characters/arctic_ranger.png and arctic_ranger.glb
#   python3 tools/characters/arctic_ranger.py             only the model
# She wears the forest ranger's legs and arms and the second fighter's hair in her own paint; the fur is the second paladin's.
import os, sys, math
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rig, paint, flat, plate_hero as H, paladin, forest_ranger as ranger, assassin_2, fighter_2, paladin_2
from rig import V
from plate_hero import put, grid, ring, bind, pick, cell, tube
from flat import seen, round_, laid, el, tri, all_round
from paladin_2 import P, Q, stone
from thief import spread
OUT = os.path.dirname(os.path.abspath(__file__)) + '/../../assets/characters/arctic_ranger'
FLAT = {
    'torsoF': ('f', (400, 770, 890, 1140), (320, 242)), 'torsoB': ('b', (358, 770, 848, 1140), (320, 242)), 'tunF': ('f', (355, 1130, 935, 1430), (310, 160)), 'tunB': ('b', (313, 1130, 893, 1430), (310, 160)), 'scarf': ('f', (495, 692, 795, 850), (200, 105)),
    'hairF': ('f', (335, 180, 955, 735), (320, 286)), 'hairB': ('b', (293, 180, 913, 880), (330, 372)),
}
CUT = {
    'plate': Q('f', (270, 10), (430, 20), (345, 105), (205, 88), (120, 72)), 'sleeve': Q('f', (255, 170), (400, 212), (390, 262), (290, 232), (112, 64)), 'vambrace': Q('f', (140, 322), (265, 332), (222, 490), (108, 480), (96, 120)), 'cuff': Q('f', (98, 530), (176, 530), (164, 612), (80, 605), (64, 64)),
    'wrap': Q('f', (250, 375), (335, 405), (300, 490), (225, 465), (72, 80)), 'glove': Q('f', (190, 565), (280, 565), (275, 608), (190, 622), (64, 40)), 'pants': Q('b', (400, 850), (680, 850), (680, 918), (395, 908), (130, 44)), 'boot': Q('b', (415, 1020), (660, 1020), (650, 1190), (395, 1190), (128, 96)), 'foot': Q('f', (480, 1118), (700, 1125), (710, 1225), (450, 1225), (136, 64)), 'laces': Q('f', (535, 965), (630, 965), (650, 1112), (520, 1112), (72, 96)),
    'pouch': Q('f', (448, 455), (548, 480), (498, 668), (385, 650), (88, 112)), 'leather': Q('b', (420, 549), (600, 526), (600, 562), (420, 588), (128, 24)), 'ice': Q('f', (1060, 610), (1125, 610), (1125, 762), (1060, 762), (40, 88)), 'knife': Q('f', (585, 495), (655, 495), (612, 712), (572, 712), (32, 96)),
    'braid': ('f', ((428, 655), (494, 655), (504, 1000), (450, 1000)), (48, 236)), 'strands': Q('b', (850, 600), (980, 600), (980, 760), (850, 760), (96, 120), 180),
}
MADE = {'face': (400, 347), 'skin': (96, 64), 'silver': (32, 16), 'fur': (210, 72)}
flat.setup(FLAT, CUT, MADE, {'torsoF': (V(0, 7, 0), V(.92, 1, 1)), 'torsoB': (V(0, 7, 0), V(.92, 1, 1)), 'scarf': (V(0, 8.6, 0), V(.84, .92, 1)), 'hairF': (V(0, 11.8, 0), V(.92, .96, 1)), 'hairB': (V(0, 11.8, 0), V(.9, .97, 1))}, (), {'hair': 'strands', 'bootcuff': 'fur'})

# the end of the hair round the head: angle (0 in front, 90 her left), height; the hair in the two pictures without brow, ears and quiver (the right half of the back counts for both)
SIDE = [(12, 12.5), (26, 12.45), (38, 12.1), (50, 11.6), (64, 11.15), (78, 10.95), (92, 10.95), (97, 10.0), (110, 9.5), (135, 9.3), (160, 9.2)]
ENDS = [(-180, 9.2)] + [(-a, y) for a, y in SIDE[::-1]] + [(0, 12.4)] + SIDE + [(180, 9.2)]
LOCKS = {'f': [(530, 555), (470, 500), (455, 400), (470, 300), (510, 240), (505, 200), (560, 155), (600, 140), (690, 80), (760, 62), (850, 72), (920, 62), (1000, 85), (1090, 150), (1140, 165), (1170, 210), (1175, 245), (1210, 330), (1225, 420), (1220, 500), (1175, 535), (1140, 555), (1130, 480), (1060, 410), (985, 345), (920, 348), (840, 350), (690, 343), (640, 390), (600, 450), (560, 510)]}
HALF = [(773, 62), (850, 50), (930, 80), (1010, 135), (1070, 155), (1090, 200), (1120, 290), (1150, 380), (1155, 430), (1145, 500), (1110, 520), (1112, 600), (1135, 700), (1140, 770), (1110, 800), (1090, 900), (1060, 1030), (1000, 950), (980, 1030), (900, 1085), (773, 1085)]
LOCKS['b'] = HALF + [(1546 - x, y) for x, y in HALF[::-1]]


# ---------------------------------------------------------------- paint
def painted(path):
    from PIL import Image, ImageDraw, ImageFilter
    pic = flat.pictures(path); im = Image.fromarray; rs = np.random.RandomState(4); cut = flat.straight(pic, CUT); blur = lambda q, r: np.array(im(np.clip(q, 0, 255).astype('uint8')).filter(ImageFilter.GaussianBlur(r))).astype(float); Y, X = np.mgrid[0:1664, 0:1248]
    def area(*shapes):
        h = Image.new('L', (1248, 1664))
        for s in shapes: ImageDraw.Draw(h).polygon(s, fill=255)
        return np.array(h) > 0
    keep = lambda a, f, b, r=5: spread(a, im(np.where(f, 255, 0).astype('uint8')).filter(ImageFilter.MinFilter(r)), b)
    for k, (p, b, wh) in FLAT.items():
        a = pic[p][1].copy(); m = flat.MID[p]; q = a.astype(int); cloth = (q.min(2) > 112) & (q.max(2) - q.min(2) < 42)
        def patched(a, f, *straps):     # even cloth within f, with the straps that go on over it
            c = a[905:945, 735:775].reshape(-1, 3).mean(0) if p == 'b' else a[905:950, 560:590].reshape(-1, 3).mean(0); n = blur(rs.rand(1664, 1248) * 255, 14); a = np.where(f[:, :, None], np.clip(c + (n - n.mean())[:, :, None] * 1.3, 0, 255), a).astype('uint8'); i = im(a); d = ImageDraw.Draw(i)
            for w, c in ((34, (62, 42, 36)), (27, (126, 86, 64))): [d.line(l, fill=c, width=w) for l in straps]
            return np.where(f[:, :, None], np.array(i), a)
        if k == 'torsoF': t = [(428, 640), (510, 640), (518, 1018), (436, 1018)]; a = patched(a, area(t, [(1290 - x, y) for x, y in t]), [(745, 978), (870, 1030)], [(545, 978), (420, 1030)])     # without the braids
        if k == 'torsoB':     # without the quiver: the left half is the right one; the belt goes on evenly
            a[1012:1140, 603:728] = a[1012:1140, 728:748].mean(1)[:, None]; a = patched(a, area([(560, 700), (680, 830), (728, 1012), (560, 1012)]), [(560, 866), (760, 991)], [(560, 923), (720, 812)]); a[:, 358:603] = a[:, 603:848][:, ::-1]
        if k == 'scarf': a = keep(a, q[:, :, 2] > q[:, :, 0] + 8, b)
        if k == 'tunF': a = keep(a, cloth & ((Y < 1335) | (abs(X - m) < 88)) & (Y > 1192) & ~area([(470, 1120), (545, 1120), (520, 1275), (470, 1275)]), b, 7)
        if k == 'tunB': a = keep(a, cloth & ((Y < 1330) | (abs(X - m) < 50)) & (Y > 1205), b, 7)
        if k in ('hairF', 'hairB'):     # only the hair, with equal light on both sides, so that front and back meet
            a = pic[p][0].copy()
            if p == 'b': a[:, 603 - 310:520] = a[:, 687:603 + 310 + 1][:, ::-1][:, :227]
            q = a.astype(int); a = keep(a, area([P(*c, 180) for c in LOCKS[p]]) & (q[:, :, 2] > q[:, :, 0] - 30), b, 11); q = a[b[1]:b[3], b[0]:b[2]].astype(float); c = blur(q, 38); w = np.clip((np.abs(np.linspace(-1, 1, q.shape[1])) - .5) / .35, 0, 1)[None, :, None]; a[b[1]:b[3], b[0]:b[2]] = np.clip((q + (np.array((226, 228, 234)) - c) * w) * .93, 0, 255)
        if k in ('tunF', 'tunB'): a[1130:1215] = (a[1130:1215] * np.linspace(.62, 1, 85)[:, None, None]).astype('uint8')     # in the shade of the belts
        cut[k] = im(a).crop(b).resize(wh, Image.LANCZOS)
    q = np.array(paladin_2.pelt(rs).crop((0, 6, 84, 66)).resize((210, 72), Image.BICUBIC)).astype(float); cut['fur'] = im(np.clip((212 + (q - q.mean((0, 1))) * 1.7) * np.array((1, .985, .94)) * np.linspace(1.05, .9, 72)[:, None, None], 0, 255).astype('uint8'))     # coarser than hers, and greyer; cut['strands'] = cut['strands'].point(lambda v: int(v * .93))
    u = np.abs(np.linspace(-1, 1, 96))[None, :, None]; q = blur(rs.rand(64, 96) * 255, 6); cut['skin'] = im(np.clip(np.array([252, 226, 204]) * (1 - u ** 2) + np.array([238, 192, 168]) * u ** 2 + (q - q.mean())[:, :, None] * .5, 0, 255).astype('uint8'))
    v = np.linspace(-1, 1, 16)[:, None, None]; cut['silver'] = im(np.clip(np.array([206, 210, 218]) - 60 * np.abs(v + .15) + 14 * rs.rand(1, 4, 1).repeat(8, 1), 0, 255).astype('uint8'))
    face = paint.face(*MADE['face'], rs, **{**paint.WOMAN, 'hair': (132, 136, 146)}); o = Image.new('L', (1600, 1388)); d = ImageDraw.Draw(o)     # the shared face, with two strokes of blue on each cheek
    for s in (0, 1):
        for t in ([(30, 222), (58, 226), (92, 241), (88, 246), (56, 238), (32, 231)], [(32, 244), (52, 247), (78, 260), (74, 264), (50, 258), (34, 252)]): d.polygon([((392 - x if s else x) * 4, y * 4) for x, y in t], fill=215)
    face.paste(Image.new('RGB', face.size, (112, 142, 172)), (0, 0), o.resize(face.size, Image.LANCZOS)); cut['face'] = face; flat.sheet(cut, OUT + '.png')


# ---------------------------------------------------------------- fur: a ring of tufts round an arm or a leg
def tuft(c, d, r, high, n, back=V(0, 0, 1)):
    """c: its middle, d: downwards along the limb, r: how wide, high: from edge to edge."""
    x = np.cross(back, d); x /= np.linalg.norm(x); z = np.cross(d, x); R = lambda t, w, j=0.0: [c + d * (t * high + j * (1 if i % 2 else -1)) + (x * math.cos(2 * math.pi * i / n) + z * math.sin(2 * math.pi * i / n)) * w for i in range(n + 1)]
    j = .11 if H.L == 0 else 0; grid(pick([R(-.5, r * .8, j * .6), R(-.12, r * 1.1), R(.5, r * 1.14, j), R(.4, r * .8)], [R(-.5, r * .9), R(.1, r * 1.16), R(.5, r)], [R(-.5, r), R(.5, r * 1.1)]), lambda u, v: cell('fur', .05 + .9 * tri(u * 2), v), lambda m: c + d * ((m - c) @ d), smooth=H.L > 0)


# ---------------------------------------------------------------- body: tunic, arms, legs
trunk, wide = ranger.trunk, assassin_2.wide
def body():
    H.part('Body'); bind(rig.torso); mid = lambda m: V(0, m[1], 0); round_(trunk, pick((8.8, 8.2, 7.4, 6.5, 5.7, 4.95), (8.8, 7.6, 6.1, 4.95), (8.7, 4.95)), 'torsoF', 'torsoB', all_round(pick(16, 8, 4)), mid)
    N_ = all_round(pick(12, 6, 4)); grid([[el(a, r, r * .94, y) for a in N_] for y, r in ((9.3, 1.24), (8.5, 1.45))], lambda u, v: cell('skin', tri(u * 3), v), mid)
    for s in (1, -1):
        ranger.leg(s, False); ranger.arm(s); K = '.L' if s > 0 else '.R'; e, wr = rig.AT['Fore' + K], rig.AT['Hand' + K]; fa = (wr - e) / np.linalg.norm(wr - e); x = 1.6 * s; n = pick(12, 6, 4); down = V(0, -1, 0)
        bind(rig.leg(K)); tuft(V(x, 1.95, 0), down, 1.06, .9, n)
        if H.L == 2: continue
        bind(rig.arm(K)); tuft(e + fa * -.12, fa, 1.02, .75, n)
        if H.L: continue
        tuft(wr - fa * .18, fa, .82, .42, n); bind(rig.leg(K)); laid([[V(x + math.sin(q) * r, y, z + math.cos(q) * r) for q in (-.55, 0, .55)] for y, r, z in ((1.58, .9, .02), (1.0, .86, .06), (.6, .9, .1))], None, V(x, 1.1, 0), uv=lambda q: cell('laces', .5 + (q[0] - x) / 1.0, (1.6 - q[1]) / 1.02))


# ---------------------------------------------------------------- shoulders: fur over a blue plate over fur
def shoulders():
    H.part('Shoulders')
    for s in (1, -1):
        M = lambda x, y, z: V(x * s, y, z); K = '.L' if s > 0 else '.R'; bind(rig.shoulder(K)); up = M(.42, 1, 0); up /= np.linalg.norm(up); x = np.cross(up, V(0, 0, 1)) * s; b = np.stack([x, up, V(0, 0, 1)], 1); c = M(2.72, 7.95, 0); n = pick(14, 7, 4)
        rows = [[c + up * (1.28 * math.sin(math.radians(e)) + (.13 * (1 if i % 2 else -1) if H.L == 0 and k < 2 else 0)) + b @ V(math.sin(q) * 1.62, 0, math.cos(q) * 1.78) * math.cos(math.radians(e)) * (1.06 if e < 0 else 1) for i, q in enumerate(np.linspace(0, 2 * math.pi, n + 1))] for k, e in enumerate(pick((-10, 22, 52, 90), (-8, 42, 90), (0, 90)))]
        grid(rows[::-1], lambda u, v: cell('fur', .04 + .92 * tri(u * 2), v), c - up * .4, smooth=H.L > 0)
        if H.L == 2: continue
        bind(rig.shoulder(K, .75)); m = pick(6, 4)
        for name, t, high, r in (('plate', .1, .98, 1.55), ('fur', 1.02, .38, 1.46)):
            q = c - up * t + x * .12; E = [ring(q, r, r * 1.06, 0, 180, m, 2.2, b), ring(q - up * high + x * .18, r + .08, r * 1.1, 0, 180, m, 2.2, b)]
            if name == 'fur' and H.L == 0: E[1] = [p - up * (.1 if i % 2 else -.06) for i, p in enumerate(E[1])]
            grid(E, lambda u, v: cell(name, .97 - .94 * tri(u * 2), v), q - x)


# ---------------------------------------------------------------- torn skirt of the tunic, open at two places in front
def skirt():
    H.part('Skirt'); mid = lambda m: V(0, m[1] + .3, 0); bind(rig.skirt); N_ = all_round(pick(12, 6, 4)); grid([[el(a, rx, rz, y, 2.3) for a in N_] for y, rx, rz in pick(((5.1, 1.98, 1.5), (4.0, 2.3, 1.5), (3.55, 1.5, .5)), ((5.1, 1.98, 1.5), (4.0, 2.3, 1.45), (3.6, 1.5, .5)), ((5.0, 1.98, 1.5), (3.7, 2.0, 1.0)))], lambda u, v: cell('pants', tri(u * 6), v), lambda m: V(0, m[1] + .5, 0))
    n = pick(22, 9, 5); B = list(np.linspace(27, 333, n + 1)); torn = (.05, .42, -.1, .3, 0, .5, -.05, .25, .08, .38, -.12)
    def low(a): i = round((a % 360 - 27) / 306 * n); d = min(a % 360, 360 - a % 360); return 2.62 - .5 * max(0, (d - 130) / 50) + (torn[i % 11] if H.L == 0 else .15)
    f = lambda a, t: wide(a, 5.0 + (low(a) - 5.0) * t, .02 + .1 * t + (.05 * t * math.cos(math.radians(a * 9)) if H.L == 0 else 0)); round_(f, pick((0, .5, 1), (0, 1), (0, 1)), 'tunF', 'tunB', B, mid)
    if H.L == 0: G = [a if a <= 180 else a - 360 for a in B]; grid([[f(a, t) * V(.95, 1, .94) for a in G] for t in (1, .4)], lambda u, v: cell('sleeve', tri(u * 6), .5), lambda m: m + V(m[0], 0, m[2]), dark=.35)     # its inside
    bind(rig.cloth('ClothFront')); U = pick((-1, -.72, -.45, -.2, 0, .25, .5, .75, 1), (-1, 0, 1), (-1, 0, 1)); hem = dict(zip(U, pick((2.5, 2.72, 2.25, 2.3, 1.85, 2.25, 2.15, 2.6, 2.45), (2.5, 1.95, 2.5), (2.5, 1.95, 2.5)))); pt = lambda u, t: (lambda y: V((.9 + .1 * t) * u, y, 1.78 + .27 * (5.0 - y) - .12 * abs(u) + (.05 * math.cos(u * 7) * t if H.L == 0 else 0)))(5.0 + (hem[u] - 5.0) * t)
    R = [[pt(u, t) for u in U] for t in pick((0, .5, 1), (0, 1), (0, 1))]; laid(R, 'tunF', lambda m: m - V(0, 0, 2), H.L == 0)
    if H.L == 0: laid([[p - V(0, 0, .1) for p in r] for r in R[1:]], None, lambda m: m + V(0, 0, 2), uv=lambda q: cell('sleeve', .5 + .4 * q[0], .5), dark=.35)


def scarf():
    H.part('Scarf'); bind(rig.only('Chest')); S_ = ((1.42, 1.4, 9.3, 9.35), (1.84, 1.84, 9.2, 9.35), (1.98, 2.02, 8.6, 8.9), (1.72, 1.86, 7.95, 8.35)); f = lambda a, r: (lambda q: el(a, q[0], q[1], q[2] + (q[3] - q[2]) * (1 - math.cos(math.radians(a))) / 2 + (.05 * math.sin(math.radians(a * 2)) if H.L == 0 else 0)))(S_[r]); round_(f, pick((0, 1, 2, 3), (1, 2, 3), (1, 3)), 'scarf', 'scarf', all_round(pick(14, 7, 4)), lambda m: V(m[0] * .6, m[1] - .3, m[2] * .6))
    if H.L == 0: A = all_round(14); grid([[f(a, 3) for a in A], [f(a, 3) * V(.84, 1, .84) + V(0, .1, 0) for a in A]], lambda u, v: seen('scarf', V(tri(u * 6) - .5, 8.3, 0)), V(0, 12, 0), dark=.35)


# ---------------------------------------------------------------- belts, disc, pouches, ice crystal, knife
def belt():
    H.part('Belt'); bind(rig.torso); mid = lambda m: V(0, m[1], 0)
    if H.L == 2: return
    A = all_round(pick(16, 8)); high = lambda a: 5.9 + .12 * max(0, 1 - abs(a) / 40); f = lambda a, t: trunk(a, high(a) + (4.86 - high(a)) * t, .12); round_(f, (0, 1), 'torsoF', 'torsoB', A, mid)
    if H.L == 0:
        for t in (0, 1): grid([[f(a, t) for a in A], [f(a, t) * V(.93, 1, .92) for a in A]], lambda u, v: cell('leather', tri(u * 6), v), V(0, 5.4, 0), dark=.2)
        stone([(50 * math.sin(q), -47 * math.cos(q)) for q in np.linspace(0, 2 * math.pi, 11)[:-1]], P(838, 430), 1.72, .14)
    bind(rig.skirt)
    for w in pick((1, -1), (1,)): g = lambda a, d: wide(a, 4.66 + .16 * w * math.sin(math.radians(a)) + d, .15 + .03 * w); grid([[g(a, .15) for a in A], [g(a, -.15) for a in A]], lambda u, v: cell('leather', tri(u * 6), v), mid)
    for a in (-72, 72): ranger.pouch(wide(a, 4.3, .5), V(1.0, 1.3, .62))
    if H.L: return
    bind(rig.skirt); q = wide(40, 3.95, .3); tube([q + V(0, d, 0) for d in (.52, .2, -.3, -.66)], [.02, .22, .22, .02], 6, 'ice', 1, False); tube([q + V(0, .5, 0), q + V(-.05, .95, -.12)], [.04, .04], 3, 'leather', 1, False)
    q = wide(-38, 4.2, .28); tube([q + V(.06, .62, 0), q + V(.03, .3, 0), q, q - V(.08, .6, 0)], [.1, .09, .13, .02], 5, 'knife', 1, False)


# ---------------------------------------------------------------- head, hair
def head():
    H.head(True)
    if H.L == 0:
        bind(rig.only('Head'))
        for s in (1, -1): tube([V(2.16 * s, y, .05) for y in (10.0, 9.8, 9.6, 9.35)], [.03, .04, .11, .01], 4, 'silver', 1, False)     # earrings


def skull(x, y, off=.06): z = math.sqrt(max(.04, 1 - (x / 2.5) ** 2 - (max(0, y - 11.7) / 2.75) ** 2)); p = V(x, y, -2.42 * z); n = V(x / 6.25, max(0, y - 11.7) / 7.6, -z / 2.42); return p + n / np.linalg.norm(n) * off
def plaits():     # the braids that meet behind, raised a little, with the drawn ones on them
    bind(rig.only('Head'))
    def braid(way, k, w):
        t = np.linspace(0, len(way) - 1, k); C = [skull(float(np.interp(i, range(len(way)), [c[0] for c in way])), float(np.interp(i, range(len(way)), [c[1] for c in way]))) for i in t]; rows = []
        for i, c in enumerate(C): d = C[min(i + 1, k - 1)] - C[max(i - 1, 0)]; o = c - V(0, 11.3, 0); o /= np.linalg.norm(o); u = np.cross(d, o); u /= np.linalg.norm(u); h = w * (1.15 if i % 2 else .8) * (.5 if i in (0, k - 1) else 1); rows.append([c + u * h, c + o * h * .8, c - u * h])
        laid(rows, 'hairB', V(0, 11.3, 0), False)
    for s in (1, -1): braid([(1.98 * s, 13.2), (1.48 * s, 12.8), (.83 * s, 12.35), (.12 * s, 11.85)], 9, .26); braid([(2.35 * s, 12.15), (1.85 * s, 11.87), (1.07 * s, 11.6), (.3 * s, 11.48)], 9, .24)


def hair():
    fighter_2.short(ENDS, [-180, -135, -97, -92, -64, -38, -12, 0, 12, 38, 64, 92, 97, 135, 180], [-180, -110, -92, -50, -12, 12, 50, 92, 110, 180])
    bind(rig.only('Head'))     # from its ends to the temples, so that it doesn't stand off
    for g in (1, -1): A = [g * a for a in pick((26, 38, 50, 64, 78, 92), (38, 64, 92), (39, 92))]; c = lambda a: fighter_2.cap(a, 1, ENDS); grid([[c(a) + V(0, .02, 0) for a in A], [el(a, 1.9, 1.9, c(a)[1] + .12) for a in A]], lambda u, v: cell('strands', .1 + .8 * tri(u * 3), .3 + .5 * v), V(0, 15, 0), dark=.12)
    follow = lambda q: (lambda t: {'Head': 1 - .85 * t, 'Chest': .85 * t})(rig.ramp(9.6 - q[1], 0, 1.8)); bind(follow)     # long behind, its ends torn into points
    U = np.linspace(-1, 1, pick(12, 4, 2) + 1); tip = (8.7, 7.9, 8.5, 7.5, 8.1, 7.3, 7.9, 7.35, 8.2, 7.5, 8.5, 7.8, 8.7); rowsY = pick((11.0, 9.9, 9.0, 0), (10.8, 9.2, 0), (10.6, 0)); W = lambda y: float(np.interp(y, (7.4, 8.6, 9.8, 11), (2.0, 2.3, 2.28, 2.1))); Z = lambda y: float(np.interp(y, (7.4, 8.4, 9.4, 11), (2.62, 2.66, 2.56, 2.3)))
    R = [[(lambda h: V(W(h) * u, h, -Z(h) + 1.35 * abs(u) ** 2.4 * (1 if h > 8.9 else .75) - (.07 * math.cos(u * 15) if H.L == 0 and h < 10 else 0)))(y or (tip[i] if H.L == 0 else 7.55 + .7 * abs(u))) for i, u in enumerate(U)] for y in rowsY]
    laid(R, 'hairB', lambda m: m + V(0, 0, 2))
    if H.L == 2: return
    laid([[p + V(0, 0, .16) for p in r] for r in R[1:]], None, lambda m: m - V(0, 0, 2), uv=lambda q: cell('strands', .5 + .4 * math.sin(q[0] * 3), .5), dark=.25)
    for s in (1, -1):     # the braid before each ear, tied with blue, over scarf and tunic
        M = lambda x, y, z: V(x * s, y, z); bind(follow); k = pick(13, 4); Y = np.linspace(10.0, 6.3, k); w = lambda i, y: ((.62, .44)[i % 2] if y > 7.9 else .3 if y > 7.5 else .52 if y > 6.6 else .04) if H.L == 0 else (.55, .55, .5, .05)[i]
        paladin.curl([M(float(np.interp(y, (6.3, 8, 9.3, 10.0), (1.66, 1.72, 2.1, 2.2))), y, float(np.interp(y, (6.3, 7.4, 8.4, 9.2, 10.0), (2.02, 2.16, 2.2, 1.35, .3)))) for y in Y], [w(i, y) for i, y in enumerate(Y)], 'braid')
    if H.L == 0: plaits(); tail = [(11.5, .3, 2.62), (11.2, .36, 2.68), (10.95, .22, 2.7), (10.3, .42, 2.78), (9.5, .4, 2.84), (8.7, .04, 2.82)]; bind(follow); laid([[V(-w, y, -z + .18), V(-w * .4, y, -z - w * .3), V(w * .4, y, -z - w * .3), V(w, y, -z + .18)] for y, w, z in tail], 'hairB', lambda m: V(m[0] * .5, m[1], 0), False)
    paladin.ears()


if __name__ == '__main__':
    if len(sys.argv) > 1: painted(sys.argv[1])
    H.OUT = OUT; H.save(flat.build((body, shoulders, skirt, scarf, belt, head, hair)))
