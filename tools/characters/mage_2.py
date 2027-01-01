# The male mage: dark blue coat with two woven bands over a silver breastplate, high collar, two round clasps, full white cloak with a blue inside, silver on shoulders, arms and legs, tabard, short silver hair and a short beard, on the skeleton of rig.py. Parts: Body, Shoulders, Coat, Cape, Collar, Belt, Head, Beard, Hair; levels near, raid, far.
#   python3 tools/characters/mage_2.py PICTURE     PICTURE: front and back drawn on template/hero_template.png; writes assets/characters/mage_2.png and mage_2.glb
#   python3 tools/characters/mage_2.py             only the model
# The cloak is whole and wide; the picture from behind shows it as a narrow cloth. He has the face of all men; the beard lies over it.
import os, sys, math
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rig, paint, flat, plate_hero as H, paladin, forest_ranger as ranger, forest_ranger_3, assassin_2, fighter_2, archer, cleric_3
from rig import V
from plate_hero import put, grid, bind, pick, cell, tube
from flat import seen, round_, laid, el, tri, all_round
OUT = os.path.dirname(os.path.abspath(__file__)) + '/../../assets/characters/mage_2'
FLAT = {'torsoF': ('f', (400, 745, 890, 1200), (330, 306)), 'hairF': ('f', (335, 180, 955, 735), (320, 286)), 'hairB': ('b', (293, 180, 913, 735), (320, 286)), 'tab': ('f', (540, 1120, 750, 1490), (130, 230)), 'padF': ('f', (235, 690, 535, 895), (170, 116)), 'padB': ('b', (193, 690, 493, 895), (170, 116)), 'swag': ('b', (425, 735, 781, 940), (150, 88)), 'clasp': ('f', (575, 1036, 717, 1160), (110, 96)), 'disc': ('f', (443, 812, 527, 896), (64, 64)), 'beard': ('f', (440, 640, 850, 790), (200, 74))}
CUT = {k: (p, c, wh) for k, (p, *c, wh) in {
    'vambrace': ('f', (242, 952), (297, 1008), (252, 1130), (186, 1130), (96, 136)), 'cuff': ('f', (190, 1142), (250, 1134), (238, 1172), (178, 1180), (72, 48)), 'wrap': ('f', (290, 1012), (358, 1036), (300, 1140), (258, 1124), (72, 92)), 'sleeve': ('f', (285, 940), (420, 905), (395, 1000), (290, 1000), (104, 72)), 'lame': ('f', (292, 838), (385, 866), (368, 896), (262, 886), (112, 40)),
    'boot': ('b', (412, 1482), (514, 1502), (512, 1526), (412, 1516), (100, 48)), 'foot': ('f', (440, 1530), (545, 1535), (555, 1590), (416, 1590), (136, 60)), 'heel': ('b', (432, 1535), (512, 1535), (512, 1590), (430, 1590), (80, 48)), 'shin': ('f', (460, 1425), (572, 1425), (552, 1526), (455, 1510), (120, 96)), 'knee': ('f', (452, 1312), (552, 1312), (552, 1422), (452, 1422), (96, 92)),
    'hip': ('f', (500, 1124), (594, 1140), (545, 1262), (456, 1300), (88, 128)), 'bandA': ('f', (469, 905), (507, 905), (499, 1050), (459, 1050), (34, 112)), 'bandB': ('f', (446, 1180), (481, 1188), (458, 1290), (418, 1282), (34, 84)), 'bandC': ('f', (418, 1290), (456, 1296), (428, 1490), (378, 1470), (34, 130)),
}.items()}
MADE = {'face': (400, 347), 'dark': (32, 32), 'skin': (48, 32), 'steel': (32, 16), 'cape': (112, 304), 'blue': (96, 160), 'coat': (110, 210), 'navy': (64, 48), 'high': (120, 60), 'lapel': (40, 60), 'strands': (96, 120)}
flat.setup(FLAT, CUT, MADE, {'torsoF': (V(0, 7, 0), V(.92, 1, 1)), 'hairF': (V(0, 11.8, 0), V(.92, .96, 1)), 'hairB': (V(0, 11.8, 0), V(.92, .96, 1))}, (), {'hair': 'strands', 'pants': 'dark', 'glove': 'skin', 'leather': 'steel', 'bootcuff': 'boot'})

# the end of the hair round the head: angle (0 in front, 90 his left), height; the face in the picture, where no hair is
BACK = [(94, 11.0), (100, 10.5), (110, 10.1), (124, 9.9), (142, 10.0), (160, 9.85), (180, 9.9)]
ENDS = [(-a, y) for a, y in BACK[::-1]] + [(-80, 11.0), (-66, 10.9), (-58, 11.3), (-48, 12.0), (-40, 11.35), (-34, 12.0), (-22, 12.42), (-6, 12.5), (10, 12.38), (22, 12.45), (34, 12.05), (44, 11.35), (51, 12.0), (59, 11.3), (66, 10.9), (80, 11.0)] + BACK
FACE = [(440, 650), (452, 575), (468, 520), (500, 430), (511, 510), (528, 455), (552, 403), (620, 399), (678, 410), (690, 408), (712, 399), (768, 405), (784, 450), (794, 515), (812, 440), (828, 520), (838, 575), (845, 650), (960, 650), (960, 800), (330, 800), (330, 650)]
NAPE = [(330, 545), (372, 535), (396, 600), (422, 628), (600, 604), (780, 628), (810, 600), (830, 535), (880, 545), (880, 800), (330, 800)]


def painted(path):
    from PIL import Image, ImageDraw, ImageFilter
    from thief import spread
    pic = flat.pictures(path); im = Image.fromarray; rs = np.random.RandomState(4); cut = flat.straight(pic, CUT); u8 = lambda q: im(np.clip(q, 0, 255).astype('uint8')); blur = lambda q, r: np.array(u8(q).filter(ImageFilter.GaussianBlur(r))).astype(float)
    # the beard: the grey within its outline, with the strokes in it
    s = pic['f'][0].astype(int); g = Image.new('L', (s.shape[1], s.shape[0])); ImageDraw.Draw(g).polygon([(440, 575), (456, 575), (472, 655), (520, 682), (555, 698), (588, 662), (640, 648), (702, 662), (738, 700), (775, 684), (818, 655), (836, 575), (852, 575), (852, 800), (440, 800)], fill=255); ImageDraw.Draw(g).ellipse((592, 672, 698, 704), fill=0)
    grey = im((((s.max(2) - s.min(2)) < 40) & (s.sum(2) < 745)).astype('uint8') * 255).filter(ImageFilter.MedianFilter(5)).filter(ImageFilter.MaxFilter(5)).filter(ImageFilter.MinFilter(5)); beard = np.minimum(np.array(g), np.array(grey)); jaw = im(beard)
    def cloth(c, k=.4): q = archer.cloth(rs, c); return np.array(c) + (q - q.mean((0, 1))) * k
    for k, (p, b, wh) in FLAT.items():
        a = (pic[p][0] if k in ('clasp', 'disc', 'tab', 'swag', 'beard') else pic[p][1]).copy()
        if k in ('hairF', 'hairB'): f = Image.new('L', (a.shape[1], a.shape[0]), 255); ImageDraw.Draw(f).polygon(FACE if p == 'f' else NAPE, fill=0); f = blur(np.array(f.filter(ImageFilter.MinFilter(7))), 2)[b[1]:b[3], b[0]:b[2], None] / 255; h = forest_ranger_3.tresses(rs, b[2] - b[0], b[3] - b[1], tone=(200, 199, 201), line_=(146, 142, 150)); a[b[1]:b[3], b[0]:b[2]] = np.clip(a[b[1]:b[3], b[0]:b[2]] * f + h * (1 - f), 0, 255)
        if k == 'torsoF': q = np.array(u8(cloth((56, 72, 110), .6)).resize((260, 330), Image.BICUBIC)); a[890:1220, 385:522] = q[:, :137]; a[890:1220, 768:905] = q[:, 137::-1][:, :137]     # the coat without its bands, which stand off
        if k == 'swag': f = Image.new('L', (a.shape[1], a.shape[0])); ImageDraw.Draw(f).polygon([(430, 748), (440, 742), (520, 778), (603, 796), (690, 778), (766, 742), (776, 748), (700, 885), (650, 915), (603, 926), (550, 915), (505, 885)], fill=255); ImageDraw.Draw(f).ellipse((400, 808, 492, 900), fill=0); ImageDraw.Draw(f).ellipse((714, 808, 806, 900), fill=0); a = spread(a, f, b)
        if k == 'beard': a = spread(a, jaw.filter(ImageFilter.MinFilter(3)), b)
        if k in ('padF', 'padB'): m = flat.MID[p]; f = Image.new('L', (a.shape[1], a.shape[0])); ImageDraw.Draw(f).polygon([(m + x, y) for x, y in ((-376, 772), (-320, 748), (-188, 704), (-150, 740), (-118, 830), (-165, 850), (-200, 862), (-262, 842), (-345, 802))], fill=255); ImageDraw.Draw(f).ellipse((m - 212, 800, m - 106, 908), fill=0); a = spread(a, f, b); q = np.array(f) < 128; a[q] = a[q] * .2 + np.array((206, 203, 208)) * .8
        cut[k] = im(a).crop(b).resize(wh, Image.LANCZOS)
    cut['strands'] = u8(forest_ranger_3.tresses(rs, 288, 120, tone=(206, 204, 204), line_=(140, 136, 144))[:, 96:192])
    def piece(c, k, box, wh): return np.array(u8(cloth(c, k)).crop(box).resize(wh, Image.LANCZOS)).astype(float)
    cut['cape'] = u8(piece((226, 223, 218), .4, (60, 0, 172, 318), (112, 304))); cut['blue'] = u8(piece((92, 112, 142), .5, (60, 0, 172, 300), (96, 160)))
    q = piece((58, 74, 112), .7, (40, 0, 220, 318), (110, 210)); q[196:] = (150, 176, 208); q[194:196] = (38, 40, 58); q[208:] = (64, 58, 66); cut['coat'] = u8(q)     # a light border along the hem
    cut['navy'] = u8(piece((54, 70, 108), .6, (40, 60, 168, 156), (64, 48)))
    q = piece((60, 76, 114), .7, (40, 40, 220, 130), (120, 60)); q[:7] = (222, 220, 220); q[7:9] = (60, 54, 62); q[:2] = (84, 76, 76); cut['high'] = u8(q)     # the collar, with its white rim
    q = piece((216, 215, 220), .5, (40, 40, 100, 130), (40, 60)); e = np.minimum(np.arange(40), 39 - np.arange(40)); q[:, e < 2] = (84, 76, 78); q[:, (e > 4) & (e < 6)] = (156, 152, 162); q[:2] = (84, 76, 78); cut['lapel'] = u8(q)
    q = blur(rs.rand(32, 32) * 255, 3); q = (q - q.mean())[:, :, None]; cut['dark'] = u8(np.array([66, 60, 60]) + q * .8); q = blur(rs.rand(32, 48) * 255, 5); q = (q - q.mean())[:, :, None]; cut['skin'] = u8(np.array([246, 208, 180]) + q * .5)
    v = np.linspace(-1, 1, 16)[:, None, None]; cut['steel'] = u8(np.array([196, 194, 198]) - 54 * np.abs(v + .15) + 14 * rs.rand(1, 4, 1).repeat(8, 1))
    w, h = MADE['face']; f = np.array(paint.face(w, h, rs, **{**paint.MAN, 'hair': (152, 148, 148)})).astype(float); b = [int(round(q)) for q in (645 - 2.1 * flat.DOT, flat.FEET - 12.54 * flat.DOT, 645 + 2.1 * flat.DOT, flat.FEET - 8.9 * flat.DOT)]     # the face is drawn flat from the front, so the beard fits where it is in the picture
    i = Image.new('L', jaw.size); ImageDraw.Draw(i).polygon([(440, 560), (452, 560), (462, 640), (505, 705), (560, 752), (645, 790), (730, 752), (785, 705), (828, 640), (838, 560), (852, 560), (852, 800), (440, 800)], fill=255); beard = np.maximum(np.minimum(beard, 255 - np.array(i)), np.array(i))     # and on round the jaw
    jaw = im(np.minimum(np.array(jaw), 255 - np.array(i))); full = im(beard)
    m = np.array(full.filter(ImageFilter.GaussianBlur(1)).crop(b).resize((w, h), Image.LANCZOS)).astype(float)[:, :, None] / 255; n = np.array(im(spread(pic['f'][0], jaw, (440, 560, 850, 800))).crop(b).resize((w, h), Image.LANCZOS)); cut['face'] = u8(f * (1 - m) + n * m); flat.sheet(cut, OUT + '.png')


# ---------------------------------------------------------------- body: breastplate, inner collar, legs and arms with plates
trunk, wide = ranger.trunk, assassin_2.wide
def body():
    H.part('Body'); bind(rig.torso); mid = lambda m: V(0, m[1], 0); A = all_round(pick(16, 8, 4)); Y = pick((8.9, 8.2, 7.4, 6.5, 5.7, 4.95), (8.9, 7.6, 6.1, 4.95), (8.7, 4.95)); f = lambda q: seen('torsoF', q) if q[2] > -.2 else cell('navy', .5 + q[0] / 6, (8.9 - q[1]) / 4)
    for lo, hi in ((-90, 90), (90, 270)): U = np.linspace(lo, hi, len(A) // 2 + 1); laid([[trunk(a, y) for a in U] for y in Y], None, mid, uv=(lambda q: seen('torsoF', q)) if lo < 0 else lambda q: cell('navy', .5 + q[0] / 6, min(max((8.9 - q[1]) / 4, .02), .98)))
    N_ = all_round(pick(12, 6, 4)); nk = lambda a, r, y: el(a, r, r * .94, y); grid([[nk(a, r, y) for a in N_] for y, r in ((9.3, 1.2), (8.5, 1.3))], lambda u, v: cell('skin', tri(u * 3), .3 + .4 * v), mid)
    if H.L < 2:
        for r, a0, n_, top in ((1.36, 14, 'dark', 9.0), (1.58, 30, 'navy', 9.0)):
            B = np.linspace(a0, 360 - a0, pick(13, 7)); R = [[nk(a, r + k, y - .22 * max(0, 1 - (min(a, 360 - a) - a0) / 40)) for a in B] for y, k in ((top, 0), (8.3, .2))]; grid(R, lambda u, v: cell(n_, tri(u * 2), v), mid)
            if H.L == 0 and r > 1.5: grid([[p + V(0, .05, 0) for p in R[0]], [p * V(1.02, 1, 1.02) - V(0, .09, 0) for p in R[0]]], lambda u, v: cell('steel', tri(u * 5), v), mid)
    for s in (1, -1): ranger.leg(s); ranger.arm(s, True, .06); assassin_2.shin(s, 0)


# ---------------------------------------------------------------- shoulders: domes with raised rims, plates and white cloth below
def shoulders():
    ranger.shoulders(((-1.5, -2.2), (7.72, 7.75, 8.3), (-2.3, 9.0)), 1)
    if H.L == 2: return
    for s in (1, -1):
        K = '.L' if s > 0 else '.R'; M = lambda x, y, z: V(x * s, y, z); up = M(.5, 1, 0); up /= np.linalg.norm(up); x = M(1, -.5, 0); x /= np.linalg.norm(x); b = np.stack([x, up, V(0, 0, 1)], 1); c = M(2.86, 7.75, 0); bind(rig.shoulder(K))
        for o, h, w in ((-.45, 1.16, 1.5), (.62, 1.08, 1.42))[:pick(2, 1)]:     # the raised rims across
            T = np.radians(np.linspace(-80, 80, pick(7, 4))); tube([c + x * (o + .1) + up * (h + .08) * math.cos(t) + V(0, 0, (w + .06) * math.sin(t)) for t in T], [.17] * len(T), pick(4, 3), 'steel', 1, False, 1, 0, x)
        bind(rig.shoulder(K, .75)); q = c - up * .62 + x * .16; grid([H.ring(q, 1.38, 1.46, 0, 180, pick(6, 3), 2.2, b), H.ring(q - up * .72 + x * .2, 1.48, 1.56, 0, 180, pick(6, 3), 2.2, b)], lambda u, v: cell('cape', .1 + .8 * tri(u * 2), .2 + .2 * v), q - x)


# ---------------------------------------------------------------- the long coat, its bands, hip plates, tabard
def along(y, x, off):     # the point of the trunk, or of the coat, that lies x from the middle
    f = (lambda a: trunk(a, y, off)) if y > 5.1 else (lambda a: wide(a, y, off)); lo, hi = 0.0, 88.0
    for _ in range(22): m = (lo + hi) / 2; lo, hi = (m, hi) if f(m)[0] < x else (lo, m)
    return lo
EDGE = lambda y: float(np.interp(y, (1.0, 3.0, 5.0, 7.5), (2.28, 1.92, 1.5, 1.46)))     # where the coat opens
def coat():
    H.part('Coat'); mid = lambda m: V(0, m[1] + .3, 0); hem = 1.0; w = lambda y: float(np.interp(y, (1.0, 5.0), (.62, .42)))
    for s in (1, -1):
        bind(rig.skirt); T = pick((0, .14, .3, .46, .64, .82, 1), (0, .3, .65, 1), (0, .5, 1)); Y = pick((5.05, 3.9, 2.4, hem), (5.05, 3.0, hem), (5.0, hem)); N_ = len(T) - 1
        def at(t, y): a0 = along(y, EDGE(y), .1); a = a0 + (180 - a0) * t; return wide(s * a, y + (.1 * math.cos(t * 14) if y < 1.5 and H.L == 0 else 0), .1 + (.06 * (5 - y) / 4 * math.cos(t * 19) if H.L == 0 else 0) - .12 * max(0, -math.cos(math.radians(a))))
        R = [[at(t, y) for t in T] for y in Y]; grid(R, lambda u, v: cell('coat', .03 + .94 * tri(u * 2), .01 + .98 * (Y[0] - Y[min(round(v * (len(Y) - 1)), len(Y) - 1)]) / (Y[0] - hem)), mid)
        if H.L == 0: grid([[p * V(.95, 1, .95) for p in r] for r in R], lambda u, v: cell('navy', tri(u * 2), v), lambda m: m * V(2, 1, 2), dark=.2)
        if H.L == 2: continue
        for names, Y2, b in ((('bandA', 'bandA'), (7.35, 6.1, 4.95), rig.torso), (('bandB', 'bandC'), (4.97, 3.3, hem), rig.skirt)):     # the woven bands
            bind(b)
            for k, n in enumerate(names):
                P = [[(trunk if y > 5.1 else wide)(s * along(y, EDGE(y) + e, .2), y, .24 if y > 5.1 and y < 6.2 else .2) for e in (0, w(y))] for y in (Y2[k], Y2[k + 1])]; grid(P, lambda u, v: cell(n, .02 + .96 * (1 - u), v), mid, smooth=False)
                if H.L == 0: grid([[p[0] for p in P], [p[0] * V(.93, 1, .93) for p in P]], lambda u, v: cell('navy', u, v), V(4 * s, 4, 2), smooth=False, dark=.1)
        bind(rig.skirt); B = pick((10, 26, 42, 56), (10, 50)); grid([[wide(s * a, y - k * (1 - i / (len(B) - 1)), .05) for i, a in enumerate(B)] for y, k in ((5.0, 0), (3.1, -.45))], lambda u, v: cell('hip', .97 - .94 * u, .02 + .96 * v), mid)     # silver on the hips
    bind(rig.cloth('ClothFront')); Z = lambda y: 1.94 + .25 * (5.0 - y); uv = lambda q: seen('tab', V(q[0] * .98, q[1], 0))
    low = lambda u: 1.14 + .52 * abs(u); U = pick((-1, -.5, 0, .5, 1), (-1, 0, 1), (-1, 0, 1)); pt = lambda u, y: V(.6 * u, y or low(u), Z(y or low(u)) + .1 - .06 * abs(u)); R = [[pt(u, y) for u in U] for y in pick((4.9, 3.6, 2.4, 0), (4.9, 0), (4.9, 0))]; laid(R, None, lambda m: m - V(0, 0, 2), False, uv=uv)
    if H.L == 0: laid([[p - V(0, 0, .08) for p in r] for r in R], None, lambda m: m + V(0, 0, 2), uv=lambda q: cell('navy', .5 + .5 * q[0], .5), dark=.15)
    if H.L < 2:
        for s in (1, -1): laid([[V(s * x, y - (.25 * (x - .5) / .5 if y < 2 else 0) * -1, Z(y) - .1 * (x - .5)) for x in (.5, 1.02)] for y in pick((4.9, 3.3, 1.55), (4.9, 1.55))], None, lambda m: m - V(0, 0, 2), False, uv=uv)     # white cloth beside it


# ---------------------------------------------------------------- cloak with its fold, high collar
def cloak():
    ranger.cape('blue', .1, 1.18, 1.2, False); bind(rig.only('Chest')); U = np.linspace(-1, 1, pick(12, 6, 3) + 1)
    grid([[el(180 - 70 * u, 1.98, 1.84, 8.85) for u in U], [el(180 - 76 * u, 2.3, 2.26, 8.6) for u in U], [V(2.22 * u, 8.1, -2.18 + .5 * u * u) for u in U]], lambda u, v: cell('cape', .04 + .92 * tri(u * (4 if H.L < 2 else 3)), .05 - .05 * v), lambda m: m * V(.5, 1, .5) - V(0, .6, 0))
    if H.L == 2: return
    W = np.linspace(-1, 1, pick(10, 4) + 1); g = lambda u, t: V(1.84 * u, (8.72 - .3 * (1 - u * u)) + ((7.0 + 1.0 * abs(u) ** 2.4) - (8.72 - .3 * (1 - u * u))) * t, -2.36 - .3 * math.sin(math.pi * min(t, .8)) * (1 - .5 * u * u) + .42 * u * u)     # the fold that hangs across
    R = [[g(u, t) for u in W] for t in pick((0, .35, .7, 1), (0, 1))]; laid(R, None, lambda m: m + V(0, 0, 2), uv=lambda q: seen('swag', V(-q[0], q[1], 0)))
    if H.L == 0: grid([R[-1], [p + V(0, .12, .3) for p in R[-1]]], lambda u, v: cell('cape', tri(u * 3), .5), V(0, 10, -2), dark=.3)


def collar():
    H.part('Collar'); bind(rig.only('Chest')); n = pick(14, 8, 4); mid = lambda m: V(0, m[1] - .6, 0)
    def at(t, v):     # t: -1..1 from his right end round the back; v: 0 at the top, 1 at the foot
        k = abs(t); a = 180 * (1 - t) if False else 180 + t * float(np.interp(v, (0, 1), (112, 138))); top = float(np.interp(k, (0, .6, 1), (10.2, 9.95, 9.62))); foot = float(np.interp(k, (0, .6, 1), (8.6, 8.5, 7.8))); y = top + (foot - top) * v; r = float(np.interp(k, (0, .55, 1), (2.3, 2.62, 2.86))); q = el(a, r + (2.05 - r) * v ** .8, (float(np.interp(k, (0, .6, 1), (2.78, 2.6, 2.5))) + (float(np.interp(k, (0, .6, 1), (2.14, 2.0, 1.98))) - float(np.interp(k, (0, .6, 1), (2.78, 2.6, 2.5)))) * v ** .8), y); return q
    T = np.linspace(-1, 1, n + 1); V_ = pick((0, .5, 1), (0, 1), (0, 1)); R = [[at(t, v) for t in T] for v in V_]
    for j in range(n):
        end = j in (0, n - 1); u0, u1 = T[j], T[j + 1]; f = (lambda u, v: cell('lapel', .03 + .94 * u, .02 + .96 * v)) if end else (lambda u, v: cell('high', .03 + .94 * tri((u0 + (u1 - u0) * u + 1) * 1.5), .01 + .98 * v)); grid([[r[j], r[j + 1]] for r in R], f, mid)
    if H.L < 2: I = [[p * V(.93, 1, .93) for p in r] for r in R]; grid(I, lambda u, v: cell('navy', tri(u * 3), v), lambda m: m * V(3, 1, 3), dark=.12)
    if H.L == 0: grid([R[0], I[0]], lambda u, v: cell('steel', tri(u * 5), v), V(0, 7, 0), smooth=False)


# ---------------------------------------------------------------- belt, buckle, jewel, round clasps
def belt():
    H.part('Belt')
    if H.L == 2: return
    bind(rig.torso); A = np.linspace(-44, 44, pick(6, 3) + 1); f = lambda a, y: wide(a, y, .12); laid([[f(a, y) for a in A] for y in (5.5, 4.9)], None, lambda m: V(0, m[1], 0), uv=lambda q: seen('torsoF', q)); n = pick(10, 6)
    if H.L == 0: grid([[f(a, 5.5) for a in A], [f(a, 5.5) * V(.93, 1, .92) for a in A]], lambda u, v: cell('steel', tri(u * 4), v), V(0, 5, 0)); cleric_3.star('clasp', (645, 1098), (58, 68, 58, 68), 0, 2.02, 30); cleric_3.star('clasp', (645, 1098), (27, 27, 27, 27), 0, 2.16, 19); bind(rig.only('Chest')); cleric_3.star('torsoF', (645, 896), (62, 30, 100, 30), 0, 1.86, 17)
    bind(rig.only('Chest'))
    for s in (1, -1):
        c = V(1.68 * s, 7.72, 2.02); o = V(.3 * s, .1, 1); o /= np.linalg.norm(o); g = paladin.axes(o); e = [c + g @ V(.44 * math.cos(q), .44 * math.sin(q), 0) for q in np.linspace(0, 2 * math.pi, n + 1)]; uv = lambda q: cell('disc', .5 + .46 * math.cos(q), .5 - .46 * math.sin(q)); Q_ = np.linspace(0, 2 * math.pi, n + 1)
        put([(e[i], e[i + 1], c + o * .16) for i in range(n)], [(uv(Q_[i]), uv(Q_[i + 1]), cell('disc', .5, .5)) for i in range(n)], c - o * 3, False)
        if H.L == 0: grid([e, [p - o * .3 for p in e]], lambda u, v: cell('steel', tri(u * 4), v), c - o * .15, dark=.15)


# ---------------------------------------------------------------- head, beard, hair
def head(): H.head(True)
def beard():
    """The beard stands off at the chin; the rest of it is painted on the face."""
    H.part('Beard'); bind(rig.only('Head'))
    if H.L == 2: return
    A = np.linspace(-94, 94, pick(12, 4) + 1); k = lambda a: abs(a) / 94; zig = lambda i: (.1 if i % 2 else -.04) if H.L == 0 else 0
    R = [[el(a, 1.62 + .34 * k(a), 1.66, 9.38 + .5 * k(a) ** 2, 2.3) for a in A], [el(a, 1.46 + .4 * k(a), 1.62, 9.0 + .55 * k(a) ** 2, 2.3) for a in A], [el(a, 1.0 + .6 * k(a), 1.3, 8.74 + .6 * k(a) ** 1.3 + zig(i), 2.2) for i, a in enumerate(A)]]
    laid(R if H.L == 0 else [R[0], R[2]], None, lambda m: V(0, 9.6, 0), uv=lambda q: seen('beard', q))
    if H.L == 0: grid([R[2], [el(a, .9, .9, 9.05 + .3 * k(a), 2.2) for a in A]], lambda u, v: cell('strands', tri(u * 2), .5 + .4 * v), V(0, 10, 0), dark=.25)


def hair():
    fighter_2.short(ENDS, [-180, -142, -110, -100, -94, -58, -48, -40, -34, -22, 10, 34, 44, 51, 59, 94, 100, 110, 142, 180], [-180, -120, -96, -58, -40, -22, 10, 44, 59, 96, 120, 180], (.95, .93, .97))
    if H.L == 2: return
    if H.L == 0:
        bind(rig.only('Head'))
        for q, t, w in (((.75, 13.9, .1), (.3, 14.7, .1), .32), ((-1.5, 13.3, .1), (-2.4, 13.75, -.1), .34), ((-2.25, 12.45, .1), (-3.05, 11.98, -.1), .4), ((2.25, 12.5, .1), (3.05, 12.12, -.1), .4), ((-2.4, 11.55, 0), (-2.9, 10.98, -.2), .34), ((2.4, 11.5, 0), (2.68, 10.85, -.2), .32)):
            q, t = V(*q), V(*t); d = (t - q) / np.linalg.norm(t - q); u = np.cross(d, V(0, 0, 1)); u /= np.linalg.norm(u); cleric_3.spike([q + u * w, q + V(0, 0, w * 1.5), q - u * w, q - V(0, 0, w * 1.5)], t, 'strands')
    paladin.ears()


if __name__ == '__main__':
    if len(sys.argv) > 1: painted(sys.argv[1])
    H.OUT = OUT; H.save(flat.build((body, shoulders, coat, cloak, collar, belt, head, beard, hair)))
