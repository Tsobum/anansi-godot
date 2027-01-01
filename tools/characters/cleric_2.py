# The second cleric: shirt of chain mail with golden edges, crossed belts with a hip ornament and an ice crystal, white shoulder cape and torn white cloak with a blue inside, short white trousers, bronze on the arms, white boots, brown hair, on the skeleton of rig.py. Her white hood is a model of its own (headgear.py). Parts: Body, Skirt, Cape, Mantle, Belt, Head, Hair; levels near, raid, far.
#   python3 tools/characters/cleric_2.py PICTURE     PICTURE: front and back drawn on template/hero_template.png; writes assets/characters/cleric_2.png and cleric_2.glb
#   python3 tools/characters/cleric_2.py             only the model
# The cloak is as wide and long as in the picture from the front; the picture from behind shows only a narrow strip of it. She wears the first forest ranger's legs, arms and cloak in her own paint.
import os, sys, math
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rig, paint, flat, plate_hero as H, paladin, forest_ranger as ranger, forest_ranger_3, assassin_2, fighter_2, archer, paladin_2
from rig import V
from plate_hero import put, grid, bind, pick, cell, tube
from flat import seen, round_, laid, el, tri, all_round
from paladin_2 import P, Q, stone
OUT = os.path.dirname(os.path.abspath(__file__)) + '/../../assets/characters/cleric_2'
FLAT = {'torsoF': ('f', (400, 745, 890, 1200), (330, 306)), 'torsoB': ('b', (358, 745, 848, 1200), (330, 306)), 'hairF': ('f', (335, 180, 955, 735), (320, 286)), 'hairB': ('b', (293, 180, 913, 735), (320, 286)), 'orn': ('f', (714, 1002, 922, 1246), (128, 150)), 'star': ('f', (778, 1418, 837, 1498), (56, 76))}
CUT = {
    'vambrace': Q('f', (180, 205), (262, 285), (208, 480), (106, 490), (96, 136)), 'cuff': Q('f', (122, 512), (188, 512), (165, 556), (92, 578), (72, 48)), 'wrap': Q('f', (272, 312), (340, 352), (286, 488), (215, 470), (72, 92)), 'sleeve': Q('f', (250, 150), (370, 205), (345, 265), (270, 265), (72, 60)), 'armplate': Q('f', (262, 28), (350, 50), (318, 116), (224, 108), (72, 60)),
    'bootcuff': Q('b', (396, 895), (676, 908), (680, 998), (384, 978), (140, 48)), 'boot': Q('b', (425, 1022), (640, 1022), (632, 1188), (420, 1188), (120, 92)), 'foot': Q('f', (1030, 1090), (1190, 1090), (1212, 1236), (1022, 1236), (136, 60)),
    'shorts': Q('b', (880, 590), (1100, 580), (1120, 680), (850, 690), (110, 64)), 'pouch': Q('f', (1206, 700), (1266, 706), (1256, 832), (1197, 832), (56, 100)), 'leather': Q('f', (515, 342), (596, 360), (596, 412), (507, 390), (110, 28)), 'collar': Q('f', (726, 895), (808, 915), (828, 958), (726, 942), (64, 36), 180), 'mail': Q('f', (600, 70), (900, 70), (900, 290), (600, 290), (110, 84)),
}
MADE = {'face': (400, 347), 'skin': (96, 64), 'gold': (32, 16), 'mantle': (180, 90), 'cape': (112, 304), 'blue': (96, 160), 'strands': (96, 120), 'glove': (32, 32), 'ruffle': (32, 16)}
flat.setup(FLAT, CUT, MADE, {'torsoF': (V(0, 7, 0), V(.92, 1, 1)), 'torsoB': (V(0, 7, 0), V(.92, 1, 1)), 'hairF': (V(0, 11.8, 0), V(.92, .96, 1)), 'hairB': (V(0, 11.8, 0), V(.92, .96, 1))}, (), {'hair': 'strands', 'pants': 'skin', 'steel': 'gold'})

# the end of the hair round the head: angle (0 in front, 90 her left), height; the fringe in the picture
BACK = [(94, 10.7), (99, 9.9), (108, 9.5), (118, 9.7), (130, 9.3), (142, 9.5), (155, 9.15), (168, 9.4), (180, 9.1)]
ENDS = [(-a, y) for a, y in BACK[::-1]] + [(-80, 10.8), (-62, 10.85), (-50, 11.0), (-38, 11.2), (-27, 11.15), (-18, 11.6), (-12, 10.9), (-4, 11.3), (3, 11.05), (11, 11.7), (18, 12.1), (28, 11.7), (38, 11.05), (50, 10.95), (64, 10.8), (80, 10.8)] + BACK
FRINGE = [(x, y + 82) for x, y in forest_ranger_3.FRINGE]


def painted(path):
    from PIL import Image, ImageDraw, ImageFilter
    pic = flat.pictures(path); im = Image.fromarray; rs = np.random.RandomState(4); cut = flat.straight(pic, CUT); blur = lambda q, r: np.array(im(np.clip(q, 0, 255).astype('uint8')).filter(ImageFilter.GaussianBlur(r))).astype(float); hair = lambda w, h: forest_ranger_3.tresses(rs, w, h, tone=(154, 106, 76), line_=(98, 56, 36))
    for k, (p, b, wh) in FLAT.items():
        a = (pic[p][0] if k in ('orn', 'star') else pic[p][1]).copy(); m = flat.MID[p]
        if k == 'torsoF': a[1000:1250, 742:930] = a[1000:1250, 2 * m - 929:2 * m - 741][:, ::-1]     # without the ornament, which stands off
        if k == 'torsoB': a[740:1250, 480:728] = np.tile(a[740:1250, 734:784], (1, 5, 1))[:, :248]; a[1000:1250, 300:480] = a[1000:1250, 2 * m - 479:2 * m - 299][:, ::-1]     # mail under the cloak
        if k in ('hairF', 'hairB'):     # the drawn fringe on painted hair, with equal light at the sides, so that front and back meet
            h = hair(b[2] - b[0], b[3] - b[1])
            if p == 'f': f = Image.new('L', (1248, 1664)); ImageDraw.Draw(f).polygon([P(*c, 180) for c in FRINGE], fill=255); f = blur(np.array(f.filter(ImageFilter.MinFilter(9))), 4)[b[1]:b[3], b[0]:b[2], None] / 255; h = h * (1 - f) + pic[p][0][b[1]:b[3], b[0]:b[2]] * f
            a[b[1]:b[3], b[0]:b[2]] = np.clip(h, 0, 255)
        cut[k] = im(a).crop(b).resize(wh, Image.LANCZOS)
    cut['strands'] = im(hair(288, 120)[:, 96:192].astype('uint8')); u8 = lambda q: im(np.clip(q, 0, 255).astype('uint8'))
    soft = lambda c: (lambda q: np.array(c) + (q - q.mean((0, 1))) * (.5, .48, .42))(archer.cloth(rs, c)); white = soft((222, 214, 198)); cut['cape'] = u8(white).crop((60, 0, 172, 318)).resize((112, 304), Image.LANCZOS); q = np.array(u8(soft((224, 217, 202))).crop((20, 60, 240, 325)).resize((180, 90), Image.LANCZOS)).astype(float); q[84:] = (112, 88, 66); cut['mantle'] = u8(q)
    cut['blue'] = u8(soft((138, 158, 170))).crop((60, 0, 172, 300)).resize((96, 160), Image.LANCZOS)
    u = np.abs(np.linspace(-1, 1, 96))[None, :, None]; q = blur(rs.rand(64, 96) * 255, 6); cut['skin'] = u8(np.array([252, 226, 204]) * (1 - u ** 2) + np.array([242, 200, 176]) * u ** 2 + (q - q.mean())[:, :, None] * .5)
    v = np.linspace(-1, 1, 16)[:, None, None]; cut['gold'] = u8(np.array([186, 146, 98]) - 60 * np.abs(v + .15) + 14 * rs.rand(1, 4, 1).repeat(8, 1)); q = blur(rs.rand(32, 32) * 255, 3); q = (q - q.mean())[:, :, None]; cut['glove'] = u8(np.array([86, 78, 74]) + q * .7); cut['ruffle'] = u8(np.array([84, 78, 74]) + q[:16] * .7)
    cut['face'] = paint.face(*MADE['face'], rs, **{**paint.WOMAN, 'hair': (122, 74, 48)}); flat.sheet(cut, OUT + '.png')


# ---------------------------------------------------------------- body: mail, collar; short trousers with a dark ruffle, legs, arms
trunk, wide = ranger.trunk, assassin_2.wide
def body():
    H.part('Body'); bind(rig.torso); mid = lambda m: V(0, m[1], 0); A = all_round(pick(16, 8, 4)); round_(trunk, pick((8.8, 8.2, 7.4, 6.5, 5.7, 4.95), (8.8, 7.6, 6.1, 4.95), (8.7, 4.95)), 'torsoF', 'torsoB', A, mid)
    N_ = all_round(pick(12, 6, 4)); grid([[el(a, r, r * .94, y) for a in N_] for y, r in ((9.3, 1.24), (8.5, 1.45))], lambda u, v: cell('skin', tri(u * 3), v), mid)
    if H.L < 2: B = np.linspace(16, 344, pick(13, 7)); grid([[el(a, r, r * .96, y - .3 * max(0, 1 - min(a, 360 - a) / 60)) for a in B] for y, r in ((9.36, 1.42), (8.45, 1.66))], lambda u, v: cell('collar', 1 - tri(u * 2), v), mid)
    bind(rig.skirt); grid([[el(a, rx, rz, y, 2.3) for a in N_] for y, rx, rz in pick(((5.1, 2.0, 1.54), (4.3, 2.4, 1.64), (3.75, 2.2, 1.2), (3.6, 1.4, .4)), ((5.1, 2.0, 1.54), (4.2, 2.4, 1.6), (3.65, 1.6, .6)), ((5.0, 2.0, 1.54), (3.7, 2.1, 1.1)))], lambda u, v: cell('shorts', tri(u * 4), v), lambda m: V(0, m[1] + .5, 0))
    for s in (1, -1):
        K = '.L' if s > 0 else '.R'; x = 1.6 * s; n = pick(10, 6, 4); ranger.leg(s, False); ranger.arm(s); bind(rig.leg(K)); R = lambda y, r, dx=0.0: [V(x - dx * s + math.sin(q) * r, y, math.cos(q) * r) for q in np.linspace(0, 2 * math.pi, n + 1)]; grid([R(4.5, 1.18, .25), R(3.38, 1.32)], lambda u, v: cell('shorts', tri(u * 3), .2 + .8 * v), lambda m: V(x, m[1], 0))
        sh, e = rig.AT['Arm' + K], rig.AT['Fore' + K]; d = np.linalg.norm(e - sh); ua = (e - sh) / d
        if H.L == 2: continue
        bind(rig.arm(K)); tube([sh + V(-.5 * s, -.08, 0), sh + ua * d * .2, sh + ua * d * .6], [.78, .93, .97], pick(8, 5), 'mail', 1, False, 2)     # sleeve of mail
        o = V(s, 0, 0) - ua * (s * ua[0]); o /= np.linalg.norm(o); z = np.cross(o, ua); z *= 1 if z[2] > 0 else -1; c = sh + ua * d * .6; out = lambda m: c + ua * ((m - c) @ ua); arc = lambda t, r, q0, q1, m_, k=0.0: [c + ua * (t - k * (1 - abs(tri(j / m_ * 2) - 1))) + (o * math.cos(q) + z * math.sin(q)) * r for j, q in enumerate(np.linspace(q0, q1, m_ + 1))]
        if H.L == 0: grid([arc(-.1, 1.0, 0, 2 * math.pi, 9), arc(.22, 1.0, 0, 2 * math.pi, 9)], lambda u, v: cell('leather', tri(u * 3), v), out)
        grid([arc(-.42, 1.02, -1.15, 1.15, 4, -.0), arc(-.1, 1.12, -1.3, 1.3, 4), arc(.28, 1.12, -1.15, 1.15, 4)] if H.L == 0 else [arc(-.4, 1.02, -1.2, 1.2, 2), arc(.28, 1.1, -1.2, 1.2, 2)], lambda u, v: cell('armplate', .04 + .92 * u, .04 + .92 * v), out, smooth=False)     # bronze plate on the outside
        if H.L: continue
        bind(rig.leg(K)); rf = lambda y, r: [V(x + math.sin(q) * r, y, math.cos(q) * r) for q in np.linspace(0, 2 * math.pi, 21)]; top = rf(3.42, 1.25); grid([top, [V(p[0], 3.24 - (.2 if i % 2 else 0), p[2]) for i, p in enumerate(rf(3.2, 1.24))]], lambda u, v: cell('ruffle', tri(u * 5), v), lambda m: V(x, m[1], 0)); grid([R(3.38, 1.32), R(3.5, 1.02)], lambda u, v: cell('shorts', tri(u * 3), .95), V(x, 5, 0), dark=.35)
        grid([R(2.34, 1.02), R(2.28, 1.14), R(1.5, 1.26), R(1.62, .9)], lambda u, v: cell('bootcuff', tri(u * 2), v), lambda m: V(x, m[1], 0))     # turned down
        k = [(1100, 963), (1138, 997), (1112, 1020), (1126, 1040), (1103, 1080), (1080, 1040), (1092, 1020), (1063, 997)]; w = lambda a, b: V(x + (a - 1101) / 1.6 / 95.68 * 1.25, (1591 - 820 - b / 1.6) / 95.68 + .06, 1.36); u = lambda a, b: cell('star', (120 + a / 1.6 - 778) / 59, (820 + b / 1.6 - 1418) / 80); c_ = w(1101, 1000) + V(0, 0, .14); put([(w(*k[i]), w(*k[(i + 1) % 8]), c_) for i in range(8)], [(u(*k[i]), u(*k[(i + 1) % 8]), u(1101, 1000)) for i in range(8)], V(x, 1.5, 0), False)     # golden star
        if s > 0: grid([R(3.0, 1.24), R(2.72, 1.27)], lambda u, v: cell('leather', tri(u * 4), v), lambda m: V(x, m[1], 0)); ranger.pouch(V(2.86, 2.8, .1), V(.5, .8, .3), rig.leg(K)); grid([[V(1.72 + d_, y, z_) for d_ in (-.09, .09)] for y, z_ in ((4.5, 1.86), (3.4, 1.42), (2.95, 1.34))], lambda u, v: cell('leather', v, u), V(1.6, 3.5, 0))     # strap round her left thigh, hung from the ornament


# ---------------------------------------------------------------- the mail below the belt, belts, ornament
HEM = ((0, 20, 45, 70, 110, 180), (4.08, 4.36, 4.64, 4.76, 4.7, 4.5))
def skirt():
    H.part('Skirt'); mid = lambda m: V(0, m[1] + .3, 0); bind(rig.skirt)
    if H.L == 2: return
    A = all_round(pick(18, 8)); low = lambda a: float(np.interp(min(abs(a), 360 - abs(a)), *HEM)); f = lambda a, t: wide(a, 5.2 + (low(a) - 5.2) * t, .05 + .2 * t); round_(f, (0, 1), 'torsoF', 'torsoB', A, mid)
    if H.L == 0: grid([[f(a, 1) + V(0, .09, 0) + el(a, .03, .03, 0) for a in A], [f(a, 1) - V(0, .03, 0) + el(a, .04, .04, 0) for a in A]], lambda u, v: cell('gold', tri(u * 6), v), mid); grid([[f(a, 1) for a in A], [f(a, 1) * V(.93, 1, .92) for a in A]], lambda u, v: cell('leather', tri(u * 6), v), V(0, 9, 0), dark=.3)


ORN = [(960, 400), (1022, 345), (1090, 352), (1160, 302), (1215, 375), (1255, 530), (1273, 672), (1150, 605), (1150, 540), (1085, 522), (1050, 530), (985, 475), (1008, 440)]     # its outline, on the cut from 120, 820 enlarged 1.6 times
def belt():
    H.part('Belt'); bind(rig.torso); mid = lambda m: V(0, m[1], 0)
    if H.L == 2: return
    A = all_round(pick(16, 8)); f = lambda a, y: wide(a, y, .16); round_(f, pick((6.02, 5.3, 4.5), (6.02, 4.5)), 'torsoF', 'torsoB', A, mid)
    if H.L == 0: grid([[f(a, 6.02) for a in A], [f(a, 6.02) * V(.93, 1, .92) for a in A]], lambda u, v: cell('mail', tri(u * 6), v * .2), V(0, 5.4, 0))
    bind(rig.skirt); at = lambda x, y, o: wide(28 + (x - 960) * 82 / 313, (1591 - 820 - y / 1.6) / 95.68, o); u = lambda x, y: cell('orn', (120 + x / 1.6 - 714) / 208, (820 + y / 1.6 - 1002) / 244); k = ORN if H.L == 0 else ORN[::2]; n = len(k); E = [at(*p, .3) for p in k]; c = (1125, 445); away = V(0, 5, 0)
    put([(E[i], E[(i + 1) % n], at(*c, .5)) for i in range(n)], [(u(*k[i]), u(*k[(i + 1) % n]), u(*c)) for i in range(n)], away, False)
    if H.L: return
    grid([E + E[:1], [at(*p, .1) for p in k + k[:1]]], lambda a, v: cell('gold', tri(a * 6), v), at(*c, .3), smooth=False, dark=.2); k = [(1172, 363), (1224, 400), (1216, 466), (1160, 425)]; c = (1192, 412); E = [at(*p, .42) for p in k]; put([(E[i], E[(i + 1) % 4], at(*c, .62)) for i in range(4)], [(u(*k[i]), u(*k[(i + 1) % 4]), u(*c)) for i in range(4)], away, False)     # the crystal


# ---------------------------------------------------------------- shoulder cape, clasp
ROWS = ((24, 1.5, 1.42, (8.8, 9.1, 9.35, 9.35, 9.3)), (24, 2.45, 1.95, (8.35, 8.95, 9.32, 9.25, 9.1)), (25, 3.3, 2.3, (7.95, 8.4, 8.98, 8.6, 8.3)), (26, 3.72, 2.52, (7.72, 7.95, 8.38, 7.85, 7.5)))     # as in archer_2
def mantle():
    H.part('Mantle'); n = pick(10, 5, 3); rows = pick((0, 1, 2, 3), (0, 1, 2, 3), (1, 2, 3))
    for s in (1, -1):
        K = '.L' if s > 0 else '.R'; bind(lambda q: (lambda t: {'Chest': 1 - t, 'Shoulder' + K: .5 * t, 'Arm' + K: .5 * t})(rig.ramp(abs(q[0]), 1.6, 3.9)))
        def at_(c, r): g, rx, rz, y = ROWS[r]; a = g + (180 - g) * c; return el(s * a, rx, rz, float(np.interp(a, (0, 45, 90, 135, 180), y)) + (.05 * math.cos(c * 24) if H.L == 0 and r == 3 else 0), 2.0)
        C = np.linspace(0, 1, n + 1); M = [[at_(c, r) for c in C] for r in rows]; grid(M, lambda u, v: cell('mantle', u, .02 + .96 * v), lambda m: V(m[0] * .6, m[1] - 1, m[2] * .4))
        if H.L == 0: grid([M[-1], [q * V(.9, 1, .88) + V(0, .14, 0) for q in M[-1]]], lambda u, v: cell('blue', tri(u * 3), .5), V(2 * s, 12, 0), dark=.3); rim = [r[0] for r in M]; grid([rim, [q * V(1, 1, .9) - V(0, .05, .05) for q in rim]], lambda u, v: cell('mantle', .5, .5), V(3 * s, 8.5, 2), dark=.15)
    if H.L: return
    bind(rig.only('Chest')); y = 811
    for x in (584, 706): stone([(0, -19), (24, 0), (0, 19), (-24, 0)], (x, y), 2.1, .12)
    tube([V(.55 * math.sin(q), 8.15 + .15 * math.cos(q), 2.16) for q in np.linspace(0, 2 * math.pi, 9)], [.05] * 9, 3, 'gold', 1, False)


# ---------------------------------------------------------------- head, hair
def head(): H.head(True)
def hair():
    fighter_2.short(ENDS, [-180, -142, -108, -99, -94, -50, -38, -18, -12, 3, 18, 38, 50, 94, 99, 108, 142, 180], [-180, -120, -96, -38, -12, 18, 38, 96, 120, 180], (.9, .84, .9))
    if H.L == 2: return
    def follow(q): t = rig.ramp(9.6 - q[1], 0, 1.2); return {'Head': 1 - .8 * t, 'Chest': .8 * t}
    bind(follow)
    for s in (1, -1): paladin.curl(pick([V(2.02 * s, 11.4, 1.3), V(2.1 * s, 10.5, 1.3), V(2.0 * s, 9.7, 1.5), V(1.78 * s, 9.05, 1.95), V(1.5 * s, 8.5, 2.32), V(1.56 * s, 8.0, 2.5)], [V(2.0 * s, 11.4, 1.3), V(2.04 * s, 9.8, 1.5), V(1.55 * s, 8.1, 2.45)]), pick((.75, .85, .7, .68, .5, .03), (.9, .8, .05)))     # locks before the ears
    paladin.ears()
    if H.L == 0:     # earrings: triangles
        bind(rig.only('Head'))
        for s in (1, -1): c = V(2.3 * s, 9.5, .25); tube([c + V(0, .42, 0), c + V(0, .2, 0), c + V(-.17, -.12, 0), c + V(.17, -.12, 0), c + V(0, .2, 0)], [.03] * 5, 3, 'gold', 1, False)


if __name__ == '__main__':
    if len(sys.argv) > 1: painted(sys.argv[1])
    H.OUT = OUT; H.save(flat.build((body, skirt, lambda: ranger.cape('blue', .1, 1.15, 1.25), mantle, belt, head, hair)))
