# The male arctic ranger: brown leather vest with straps and studs, plaited silver belt, hanging leather strips with points, white fur over the shoulders with a bear's head on the right one, long full cloak of fur, fur at elbows, wrists and knees, mittens, blond hair combed back with a braid, on the skeleton of rig.py. Parts: Body, Skirt, Belt, Cape, Fur, Bear, Head, Hair; levels near, raid, far.
#   python3 tools/characters/arctic_ranger_2.py PICTURE     PICTURE: front and back drawn on template/hero_template.png; writes assets/characters/arctic_ranger_2.png and arctic_ranger_2.glb
#   python3 tools/characters/arctic_ranger_2.py             only the model
# The picture from behind has only the short fur; in front the long cloak shows, and here it is whole and wide.
import os, sys, math
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rig, paint, flat, plate_hero as H, paladin, paladin_2, pirate_2, forest_ranger as ranger, arctic_ranger, assassin_2, fighter_2, wash
from rig import V
from plate_hero import put, grid, bind, pick, cell, tube
from flat import seen, round_, laid, el, tri, all_round
OUT = os.path.dirname(os.path.abspath(__file__)) + '/../../assets/characters/arctic_ranger_2'
FLAT = {'torsoF': ('f', (400, 725, 890, 1130), (370, 306)), 'torsoB': ('b', (358, 725, 848, 1130), (200, 165)), 'hairF': ('f', (335, 170, 955, 735), (320, 291)), 'hairB': ('b', (293, 170, 913, 735), (320, 291)), 'bear': ('f', (175, 645, 445, 925), (230, 238)), 'disc': ('f', (765, 753, 857, 845), (80, 80))}
CUT = {
    'cape': ('b', ((430, 705), (780, 705), (745, 950), (465, 950)), (244, 290)), 'sleeve': ('f', ((905, 938), (1020, 930), (1030, 962), (925, 995)), (110, 60)), 'vambrace': ('f', ((212, 1012), (322, 1050), (283, 1112), (208, 1094)), (120, 90)), 'glove': ('f', ((188, 1165), (245, 1165), (236, 1250), (182, 1235)), (60, 80)), 'lame': ('f', ((908, 868), (1018, 852), (1032, 890), (938, 908)), (100, 52)),
    'pants': ('f', ((718, 1318), (862, 1318), (858, 1364), (722, 1370)), (140, 60)), 'shorts': ('b', ((515, 1172), (690, 1172), (690, 1220), (515, 1220)), (120, 40)), 'knee': ('f', ((420, 1290), (545, 1290), (545, 1402), (420, 1402)), (96, 90)), 'boot': ('f', ((432, 1450), (556, 1450), (554, 1496), (436, 1496)), (130, 56)), 'foot': ('f', ((435, 1540), (545, 1540), (565, 1582), (408, 1582)), (136, 50)), 'heel': ('b', ((390, 1525), (505, 1525), (530, 1580), (365, 1580)), (90, 46)),
    'knot': ('b', ((440, 1088), (770, 1088), (770, 1130), (440, 1130)), (200, 30)), 'strip': ('b', ((457, 1152), (493, 1154), (481, 1256), (447, 1252)), (40, 104)), 'dark': ('f', ((477, 1112), (506, 1114), (480, 1256), (450, 1252)), (40, 104)), 'braid': ('f', ((445, 604), (471, 602), (492, 735), (463, 740)), (40, 130)),
}
MADE = {'face': (400, 347), 'skin': (64, 48), 'steel': (32, 16), 'fur': (210, 72), 'lining': (96, 96), 'collar': (64, 32), 'strands': (80, 100), 'mouth': (32, 32), 'ivory': (24, 16)}
flat.setup(FLAT, CUT, MADE, {'torsoF': (V(0, 7, 0), V(.95, 1, 1)), 'torsoB': (V(0, 7, 0), V(.94, 1, 1)), 'hairF': (V(0, 11.8, 0), V(.92, .96, 1)), 'hairB': (V(0, 11.8, 0), V(.92, .88, 1)), 'bear': (V(-3.5, 8.4, 0), V(.95, .93, 1))}, (), {'hair': 'strands', 'gold': 'steel', 'wrap': 'vambrace', 'bootcuff': 'boot', 'leather': 'dark'})

BACK = [(94, 10.95), (100, 10.2), (112, 9.8), (126, 9.5), (140, 9.6), (160, 9.35), (180, 9.25)]
ENDS = [(-a, y) for a, y in BACK[::-1]] + [(-80, 11.0), (-66, 11.0), (-58, 11.3), (-52, 11.95), (-45, 12.36), (-30, 12.5), (-14, 12.36), (0, 12.15), (14, 12.36), (30, 12.5), (45, 12.36), (52, 11.95), (58, 11.3), (66, 11.0), (80, 11.0)] + BACK
mirror = lambda h, m: h + [(2 * m - x, y) for x, y in h[::-1]]
FACE = mirror([(330, 800), (330, 650), (466, 650), (468, 560), (472, 502), (480, 482), (489, 450), (496, 420), (524, 409), (560, 404), (602, 416), (645, 433)], 645)
NAPE = [(290, 600), (384, 600), (399, 655), (500, 655), (603, 672), (706, 655), (808, 655), (826, 600), (920, 600), (920, 800), (290, 800)]
LEATHER, FUR = (112, 72, 54), (232, 226, 214)
BEAR = [(440, 655), (392, 652), (372, 658), (345, 668), (300, 690), (262, 718), (252, 752), (212, 786), (190, 796), (184, 812), (194, 830), (222, 842), (262, 838), (300, 826), (328, 838), (330, 858), (300, 876), (262, 892), (236, 898), (238, 916), (262, 922), (320, 912), (378, 880), (400, 872), (440, 880)]
FILL = {'torsoF': (mirror([(470, 735), (440, 860), (430, 903), (434, 974), (450, 1013), (447, 1053), (447, 1140)], 645), LEATHER), 'torsoB': (mirror([(392, 735), (392, 960), (408, 1013), (404, 1053), (404, 1140)], 603), LEATHER), 'bear': (BEAR, FUR), 'disc': ([(811 + 41 * math.cos(q), 799 + 41 * math.sin(q)) for q in np.linspace(0, 6.283, 24)], (150, 112, 66))}


def painted(path):
    from PIL import Image
    rs = np.random.RandomState(4); kept = {}
    def before(pic):
        a = pic['f'][0]; a[846:975, 468:534] = a[846:975, 1290 - 533:1290 - 467][:, ::-1]     # no braid on the vest
        wash.over(pic, 'b', [(380, 725), (826, 725), (826, 950), (760, 985), (680, 1034), (603, 1058), (526, 1034), (446, 985), (380, 950)], LEATHER, rs)
        for s in (0, 1): wash.over(pic, 'f', [(x if s else 1290 - x, y) for x, y in ((400, 725), (532, 725), (532, 800), (516, 852), (470, 880), (400, 890))], LEATHER, rs)
    raw = flat.pictures(path)['f'][0]
    for k in ('disc', 'bear'): _, b, wh = FLAT[k]; f = wash.blur(np.array(wash.within(FILL[k][0], raw)), 1)[:, :, None] / 255; kept[k] = wash.image(raw * f + np.array(FILL[k][1]) * (1 - f)).crop(b).resize(wh, Image.LANCZOS)     # before anything is painted over
    cut = wash.patches(path, FLAT, CUT, rs, (FACE, NAPE, (222, 182, 112), (146, 100, 58)), FILL, paper=236, light=('cape',), before=before, white=254); cut.update(kept); cut['cape'] = wash.image(np.array(cut['cape']).astype(float) * np.array((.9, .88, .85)) - 4)
    q = np.array(paladin_2.pelt(rs).crop((0, 6, 84, 66)).resize((210, 72), Image.BICUBIC)).astype(float); cut['fur'] = wash.image((204 + (q - q.mean((0, 1))) * 1.5) * np.array((1, .98, .93)) * np.linspace(1.05, .9, 72)[:, None, None])
    cut['lining'] = wash.image(wash.cloth(rs, (184, 176, 166), .5)[40:136, 20:116]); cut['collar'] = wash.even(rs, (76, 58, 52), 64, 32, 1.2); cut['skin'] = wash.skin(rs); cut['steel'] = wash.metal(rs, (172, 168, 162)); cut['mouth'] = wash.even(rs, (44, 36, 38), 32, 32, 1); cut['ivory'] = wash.even(rs, (240, 230, 206), 24, 16, .6)
    cut['face'] = paint.face(*MADE['face'], rs, **{**paint.MAN, 'hair': (176, 128, 66), 'thick': .15}); flat.sheet(cut, OUT + '.png')


# ---------------------------------------------------------------- body
trunk, wide = ranger.trunk, assassin_2.wide
def limb(K): sh, e = rig.AT['Arm' + K], rig.AT['Fore' + K]; return sh, (e - sh) / np.linalg.norm(e - sh)
def body():
    H.part('Body'); bind(rig.torso); mid = lambda m: V(0, m[1], 0); A = all_round(pick(16, 8, 4)); Y = pick((8.9, 8.2, 7.4, 6.5, 5.7, 4.95), (8.9, 7.6, 6.1, 4.95), (8.7, 4.95))
    for lo, hi, name in ((-90, 90, 'torsoF'), (90, 270, 'torsoB')): U = np.linspace(lo, hi, len(A) // 2 + 1); laid([[trunk(a, y) for a in U] for y in Y], None, mid, uv=lambda q, name=name: seen(name, q))
    N_ = all_round(pick(12, 6, 4)); grid([[el(a, r, r * .94, y) for a in N_] for y, r in ((9.3, 1.25), (8.5, 1.42))], lambda u, v: cell('collar', tri(u * 2), v), mid); skin = H.CELL['skin']
    for s in (1, -1):
        K = '.L' if s > 0 else '.R'; x = 1.6 * s; ranger.leg(s, s < 0); H.CELL['skin'] = H.CELL['glove']; ranger.arm(s, False, .1); H.CELL['skin'] = skin     # mittens
        e, wr = rig.AT['Fore' + K], rig.AT['Hand' + K]; fa = (wr - e) / np.linalg.norm(wr - e); n = pick(12, 6, 4); down = V(0, -1, 0); bind(rig.leg(K)); arctic_ranger.tuft(V(x, 1.95, 0), down, 1.06, .8, n)
        if H.L == 2: continue
        bind(rig.arm(K)); arctic_ranger.tuft(e - fa * .1, fa, 1.04, .7, n); arctic_ranger.tuft(wr - fa * .12, fa, .84, .5, n)
        if H.L: continue
        bind(rig.leg(K)); R = lambda y, r, z=0.0: [V(x + math.sin(q) * r, y, z + math.cos(q) * r) for q in np.linspace(0, 2 * math.pi, 11)]
        for y, h, r, name in ((3.3, .13, 1.2, 'strip'), (.86, .11, .9, 'steel')): grid([R(y + h, r, .04), R(y - h, r + .02, .04)], lambda u, v: cell(name, .5 if name == 'strip' else tri(u * 2), tri(u * 2) if name == 'strip' else v), lambda m: V(x, m[1], 0)); grid([R(y + h, r, .04), R(y + h, r - .14, .04)], lambda u, v: cell(name, .5, .5), V(x, -9, 0), dark=.2)


# ---------------------------------------------------------------- strips of leather with steel points, belts
def skirt():
    H.part('Skirt'); mid = lambda m: V(0, m[1] + .3, 0); bind(rig.skirt); S = all_round(pick(14, 8, 5)); grid([[wide(a, y, o) for a in S] for y, o in pick(((5.0, -.02), (4.45, .02), (3.55, -.3)), ((5.0, 0), (3.6, -.2)), ((5.0, 0), (3.6, -.2)))], lambda u, v: cell('shorts', tri(u * 4), .02 + .96 * v), mid)
    if H.L == 2: return
    for s in (1, -1):
        for a in pick((36, 56, 76, 100, 121, 142), (45, 76, 110, 138)):
            name = 'dark' if s < 0 and a < 80 else 'strip'; w = pick(7.5, 11); low = 3.45 + .12 * math.sin(math.radians(a)); R = [[wide(s * (a + k * w), y, o) for k in (-1, 1)] for y, o in pick(((4.85, .1), (4.1, .19), (low, .3)), ((4.85, .1), (low, .3)))]
            uv = lambda u, v: cell(name, .06 + .88 * u, .02 + .96 * v); grid(R, uv, mid)
            p = wide(s * a, low - .42, .33); e0, e1 = [q + (q - p) * V(.12, 0, .12) for q in R[-1]]; ridge = wide(s * a, low - .05, .42); t = [cell('steel', .1, .3), cell('steel', .6, .3), cell('steel', .4, .8)]
            put([(e0, ridge, p), (ridge, e1, p)], [(t[0], t[1], t[2]), (t[1], t[0], t[2])], V(0, 3.4, 0), False)
            if H.L == 0: B = [[q * V(.96, 1, .96) for q in r] for r in R]; grid(B, uv, lambda m: m * V(2, 1, 2), dark=.35); put([(e0, e1, p)], [(t[0], t[1], t[2])], lambda m: m * V(2, 1, 2), False, .3); [grid([[r[i] for r in R], [r[i] for r in B]], uv, lambda m: R[1][1 - i], dark=.25) for i in (0, 1)]
def belt():
    H.part('Belt')
    if H.L == 2: return
    bind(rig.torso); mid = lambda m: V(0, m[1], 0); A = all_round(pick(16, 8)); f = lambda a, y: wide(a, y, .08); round_(f, (5.84, 5.14), 'torsoF', 'torsoB', A, mid); grid([[wide(a, y, .13) for a in A] for y in (5.16, 4.68)], lambda u, v: cell('knot', tri(u * 4), .02 + .96 * v), mid)
    if H.L == 0: grid([[f(a, 5.84) for a in A], [f(a, 5.84) * V(.93, 1, .92) for a in A]], lambda u, v: cell('collar', tri(u * 6), v), V(0, 5.4, 0), dark=.2)


# ---------------------------------------------------------------- fur: cloak, shoulders, the bear
def cape(): pirate_2.cape(tuple(.12 + .3 * (i % 2) + .12 * math.cos(i * 2.7) for i in range(19)))
ROWS = ((24, 1.5, 1.45, (8.9, 9.1, 9.35, 9.35, 9.3)), (25, 2.55, 2.15, (8.75, 9.1, 9.5, 9.35, 9.2)), (26, 3.7, 2.65, (8.3, 8.7, 9.15, 8.6, 8.2)), (30, 4.45, 3.0, (7.7, 7.65, 7.8, 7.1, 5.7)))
def fur():
    H.part('Fur'); n = pick(13, 5, 3); rows = pick((0, 1, 2, 3), (0, 1, 2, 3), (1, 2, 3))
    for s in (1, -1):
        small = lambda q: q if s > 0 else V(q[0] + max(0, -q[0] - 2.1) * .62, q[1] - max(0, -q[0] - 2.1) * .1, q[2])     # room for the bear
        K = '.L' if s > 0 else '.R'; bind(lambda q: (lambda t: {'Chest': 1 - t, 'Shoulder' + K: .5 * t, 'Arm' + K: .5 * t})(rig.ramp(abs(q[0]), 1.6, 3.9)))
        def at_(c, r): i = min(int(r), 2); g, rx, rz, *y = [x + (z - x) * (r - i) for x, z in zip((*ROWS[i][:3], *ROWS[i][3]), (*ROWS[i + 1][:3], *ROWS[i + 1][3]))]; a = g + (180 - g) * c; return small(el(s * a, rx, rz, float(np.interp(a, (0, 45, 90, 135, 180), y)), 2.0))
        C = np.linspace(0, 1, n + 1); zig = lambda i, r: V(0, (.2 if i % 2 else -.2) if r == 3 and H.L == 0 and i < n else 0, 0); M = [[at_(c, r) + zig(i, r) for i, c in enumerate(C)] for r in rows]; grid(M, lambda u, v: cell('cape', .03 + .94 * u, .02 + .5 * v), lambda m: V(m[0] * .6, m[1] - 1, m[2] * .4))
        if H.L: continue
        grid([M[-1], [q * V(.9, 1, .88) + V(0, .2, 0) for q in M[-1]]], lambda u, v: cell('lining', tri(u * 3), .5), V(2 * s, 12, 0), dark=.2); edge = [r[0] for r in M]; grid([edge, [q * V(1, 1, .86) for q in edge]], lambda u, v: cell('fur', u, v), V(3.5 * s, 8.6, 1.5), dark=.1)
        for r, k in ((2.35, 11), (1.6, 9)):     # tufts that stand off
            T, U = [], []
            for i in range(k):
                c = (i + .5 + .2 * (-1) ** int(r * 2)) / (k + .3); p, q = at_(c, r - .5), at_(c, r); d = q - p; d /= np.linalg.norm(d); o = V(q[0] * .6, .9, q[2]); o -= d * (o @ d); o /= np.linalg.norm(o); x = np.cross(d, o); j = .06 + .8 * i / k; L_ = [q - d * .5 + o * .02, q - x * .3 - d * .1 + o * .05, q + d * .62 + o * .16 + x * .12, q + x * .3 - d * .1 + o * .05]; w = [cell('cape', j + u, v) for u, v in ((.04, .1), (0, .22), (.05, .5), (.09, .22))]; T += [(L_[0], L_[1], L_[2]), (L_[0], L_[2], L_[3])]; U += [(w[0], w[1], w[2]), (w[0], w[2], w[3])]
            put(T, U, lambda m: V(m[0] * .6, m[1] - 1, m[2] * .4), False)
    if H.L == 2: return
    bind(rig.only('Chest')); f = lambda a, y, o: el(a, 2.86 + o, 2.86 + o, y, 2.0)     # the two round brooches
    for s in (1, -1):
        c = f(35 * s, 8.12, .1); o = V(.45 * s, .12, 1); o /= np.linalg.norm(o); x = np.cross(V(0, 1, 0), o); x /= np.linalg.norm(x); u = np.cross(o, x); k = pick(12, 6); Q = np.linspace(0, 2 * math.pi, k + 1); e = [c + (x * math.cos(q) + u * math.sin(q)) * .47 for q in Q]; w = [cell('disc', .5 + .46 * math.cos(q), .5 - .46 * math.sin(q)) for q in Q]
        put([(e[i], e[i + 1], c + o * .1) for i in range(k)], [(w[i], w[i + 1], cell('disc', .5, .5)) for i in range(k)], c - o * 3, False)
        if H.L == 0: grid([e, [p - o * .2 for p in e]], lambda u, v: cell('disc', .5 + .45 * math.cos(u * 6.28), .5 + .45 * math.sin(u * 6.28)), c - o * .1, dark=.2)
    sh, ua = limb('.L'); x = V(1, 0, 0) - ua * ua[0]; x /= np.linalg.norm(x); z = np.cross(ua, x); z *= 1 if z[2] > 0 else -1; bind(rig.arm('.L'))     # the leather plate on his left arm
    sh_ = lambda t, r: [sh + ua * t + (x * math.sin(math.radians(q)) + z * math.cos(math.radians(q))) * r for q in np.linspace(-15, 195, pick(7, 4))]; grid([sh_(.1, 1.1), sh_(.95, 1.16)], lambda u, v: cell('lame', .97 - .94 * tri(u * 2), .03 + .94 * v), lambda m: sh + ua * ((m - sh) @ ua), smooth=False)


def bear():
    """Its head on his right shoulder: the drawn side on both sides, mouth open, fangs."""
    H.part('Bear'); bind(rig.shoulder('.R', .7)); n = pick(10, 6, 4); z0 = .35; off = V(-.42, .3, 0); uv = lambda q: seen('bear', q - off)
    def loft(rows, mid):
        R = [[off + V(x, (t + b) / 2 + (t - b) / 2 * math.cos(q), z0 + w * math.sin(q)) for q in np.linspace(0, 2 * math.pi, n + 1)] for x, t, b, w in rows]; laid(R, None, mid, uv=uv); e = R[-1]; c = sum(e[:-1]) / n; put([(e[i], e[i + 1], c) for i in range(n)], [tuple(uv(k) for k in (e[i], e[i + 1], c)) for i in range(n)], c + V(1, 0, 0), True)
    top = ((-1.9, 9.3, 7.5, 1.0), (-2.5, 9.72, 7.35, 1.28), (-3.1, 9.62, 7.55, 1.2), (-3.55, 9.25, 7.9, 1.0), (-3.95, 8.82, 7.98, .7), (-4.45, 8.52, 7.88, .52), (-4.78, 8.34, 7.9, .36)); loft(top if H.L == 0 else [top[i] for i in pick(0, (0, 1, 3, 4, 6), (0, 2, 6))], lambda m: off + V((m - off)[0] * .9 - .35, 8.5 - .1 * (-(m - off)[0] - 2), z0))
    if H.L == 2: return
    jaw = ((-2.6, 8.0, 7.2, .8), (-3.3, 7.72, 7.06, .66), (-3.9, 7.42, 7.0, .46), (-4.3, 7.3, 7.02, .3)); loft(jaw if H.L == 0 else jaw[::3], lambda m: off + V((m - off)[0] * .9 - .35, 7.4, z0))
    c = off + V(-4.84, 8.2, z0); tube([c + V(.16, .1, 0), c, c + V(-.14, -.02, 0)], [.2, .25, .1], pick(7, 4), 'mouth', 1, True)
    for s in (1, -1):
        p = off + V(-2.5, 9.5, z0 + .8 * s); m = pick(6, 3); Q = np.linspace(-.3, math.pi + .3, m + 1); e = [p + V(-.02, .42 * math.sin(q), .36 * math.cos(q) * s) + V(0, .05, 0) for q in Q]; g = lambda u, v: cell('fur', .2 + .6 * u, v)     # ears
        put([(e[i], e[i + 1], p + V(.22, .0, 0)) for i in range(m)], [(g(.1, .3), g(.9, .3), g(.5, .9))] * m, p - V(3, 0, 0), True); put([(e[i], e[i + 1], p + V(.06, .02, 0)) for i in range(m)], [(g(.1, .3), g(.9, .3), g(.5, .9))] * m, p + V(3, 0, 0), True, .3)
        if H.L: continue
        for x, y, w, h in ((-4.5, 7.95, .36, -.42), (-4.15, 7.98, .44, -.26), (-3.85, 8.0, .52, -.22), (-4.15, 7.3, .24, .42), (-3.75, 7.42, .36, .24)): q = off + V(x, y, z0 + w * s); tube([q, q + V(.03, h, 0)], [.075, .005], 4, 'ivory', 1, False)


# ---------------------------------------------------------------- head, hair
def head(): H.head(True)
def hair():
    fighter_2.short(ENDS, [-180, -140, -112, -100, -94, -66, -52, -45, -30, 0, 30, 45, 52, 66, 94, 100, 112, 140, 180], [-180, -126, -96, -58, -45, 0, 45, 58, 96, 126, 180], (.93, .92, .95))
    if H.L == 2: return
    bind(rig.only('Head'))
    if H.L == 0:
        for s in (1, -1): paladin.curl([V(.75 * s, 12.62, 2.3), V(1.12 * s, 12.72, 2.42), V(1.38 * s, 12.3, 2.34), V(1.42 * s, 11.75, 2.2)], (.06, .14, .12, .02))     # two loose locks over the brow
    bind(lambda q: (lambda t: {'Head': 1 - .85 * t, 'Chest': .85 * t})(rig.ramp(9.8 - q[1], 0, 1.4)))     # the braid before his right ear, over the fur
    P = pick([(-2.2, 11.7, 1.05), (-2.24, 11.1, 1.2), (-2.2, 10.5, 1.35), (-2.12, 9.9, 1.6), (-2.0, 9.4, 2.1), (-1.88, 8.9, 2.55), (-1.76, 8.4, 2.84), (-1.66, 7.9, 2.9)], [(-2.2, 11.7, 1.05), (-2.12, 9.9, 1.6), (-1.66, 7.9, 2.9)]); tube([V(*p) for p in P], [pick((.25, .2)[i % 2], .24) for i in range(len(P))], pick(6, 3), 'braid', 1, False)
    tube([V(-1.66, 7.96, 2.86), V(-1.63, 7.74, 2.88)], [.17, .17], pick(6, 3), 'steel', 1, True); paladin.curl([V(-1.64, 7.8, 2.86), V(-1.6, 7.35, 2.84), V(-1.56, 6.75, 2.66)], (.2, .46, .03)); paladin.ears()


if __name__ == '__main__':
    if len(sys.argv) > 1: painted(sys.argv[1])
    H.OUT = OUT; H.save(flat.build((body, skirt, belt, cape, fur, bear, head, hair)))
