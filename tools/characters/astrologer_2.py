# The male astrologer: black coat over a buttoned waistcoat, gold edges, sun and moon at his breast, high collar, black and gold shoulder plates, charms at his belt, full cloak painted as a night sky with golden compasses, black hair with a violet sheen, on the skeleton of rig.py. Parts: Body, Shoulders, Skirt, Cape, Collar, Belt, Head, Hair; levels near, raid, far.
#   python3 tools/characters/astrologer_2.py PICTURE     PICTURE: front and back drawn on template/hero_template.png; writes assets/characters/astrologer_2.png and astrologer_2.glb
#   python3 tools/characters/astrologer_2.py             only the model
# The cloak is whole and wide; the picture from behind shows it as a narrow cloth. Its sky has the colours of the picture, with stars and compasses drawn anew so that they stay round.
import os, sys, math
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rig, paint, flat, plate_hero as H, paladin, forest_ranger as ranger, forest_ranger_3, assassin_2, fighter_2, archer
from rig import V
from plate_hero import put, grid, bind, pick, cell, tube
from flat import seen, laid, el, tri, all_round
OUT = os.path.dirname(os.path.abspath(__file__)) + '/../../assets/characters/astrologer_2'
FLAT = {'torsoF': ('f', (400, 725, 890, 1130), (340, 281)), 'vest': ('f', (470, 1095, 840, 1245), (230, 93)), 'hairF': ('f', (335, 170, 955, 735), (320, 291)), 'hairB': ('b', (293, 170, 913, 735), (320, 291)), 'padF': ('f', (270, 710, 490, 870), (150, 109)), 'padB': ('b', (228, 710, 448, 870), (150, 109)), 'sun': ('f', (740, 796, 850, 906), (90, 90))}
CUT = {
    'vambrace': ('f', ((200, 965), (290, 990), (252, 1130), (178, 1152)), (100, 140)), 'cuff': ('f', ((181, 1160), (236, 1140), (232, 1178), (180, 1196)), (72, 48)), 'wrap': ('f', ((295, 1014), (348, 1039), (298, 1148), (257, 1126)), (72, 92)), 'sleeve': ('f', ((289, 926), (401, 901), (370, 989), (301, 1001)), (104, 72)), 'lame': ('f', ((285, 848), (368, 844), (355, 868), (265, 880)), (112, 36)),
    'boot': ('b', ((408, 1452), (518, 1454), (508, 1530), (408, 1520)), (100, 60)), 'heel': ('b', ((432, 1525), (506, 1525), (508, 1598), (424, 1598)), (80, 48)), 'bootcuff': ('f', ((488, 1386), (590, 1386), (590, 1448), (488, 1442)), (100, 60)), 'pants': ('f', ((455, 1265), (545, 1265), (545, 1350), (455, 1350)), (72, 72)), 'toe': ('f', ((414, 1566), (470, 1553), (489, 1584), (401, 1586)), (100, 34)),
    'tail': ('f', ((851, 1112), (776, 1126), (873, 1376), (939, 1351)), (110, 190)), 'high': ('b', ((560, 666), (650, 666), (650, 766), (560, 766)), (80, 84)), 'lapel': ('f', ((496, 712), (518, 712), (540, 796), (484, 788)), (56, 80)),
}
MADE = {'face': (400, 347), 'black': (64, 64), 'foot': (136, 72), 'gold': (32, 16), 'steel': (32, 16), 'strap': (64, 16), 'cape': (330, 300), 'violet': (64, 64), 'crystal': (32, 32), 'strands': (80, 100)}
flat.setup(FLAT, CUT, MADE, {'torsoF': (V(0, 7, 0), V(.95, 1, 1)), 'vest': (V(0, 4.5, 0), V(.95, 1, 1)), 'hairF': (V(0, 11.8, 0), V(.92, .96, 1)), 'hairB': (V(0, 11.8, 0), V(.92, .96, 1))}, (), {'hair': 'strands', 'skin': 'black', 'glove': 'black', 'leather': 'strap'})

# the end of the hair round the head: angle (0 in front, 90 his left), height; the face in the picture, where no hair is
BACK = [(94, 11.2), (100, 11.15), (110, 11.05), (124, 10.85), (136, 10.2), (148, 9.85), (180, 9.8)]
ENDS = [(-a, y) for a, y in BACK[::-1]] + [(-80, 11.0), (-68, 10.45), (-62, 10.8), (-57, 11.3), (-46, 11.4), (-34, 11.6), (-22, 11.95), (-16, 11.6), (-10, 11.15), (-7, 12.5), (28, 12.5), (31, 12.0), (34, 11.45), (39, 11.9), (46, 11.6), (56, 11.35), (62, 10.85), (68, 10.4), (80, 11.0)] + BACK
FACE = [(440, 660), (466, 645), (470, 606), (480, 588), (468, 545), (468, 518), (505, 498), (540, 472), (568, 448), (580, 470), (600, 505), (624, 529), (613, 480), (608, 440), (612, 398), (645, 398), (700, 398), (746, 397), (757, 440), (754, 494), (768, 456), (778, 448), (800, 480), (815, 502), (813, 560), (818, 606), (822, 645), (850, 660), (960, 660), (960, 800), (330, 800), (330, 660)]
NAPE = [(330, 540), (378, 535), (410, 590), (430, 648), (442, 664), (505, 664), (600, 662), (705, 664), (765, 664), (778, 648), (792, 600), (830, 530), (880, 530), (880, 800), (330, 800)]
TORSO = [(540, 742), (534, 796), (452, 804), (436, 870), (430, 960), (426, 1026), (456, 1040), (456, 1130), (834, 1130), (834, 1040), (862, 1026), (860, 960), (856, 870), (846, 806), (745, 796), (742, 742)]
VEST = [(500, 1100), (486, 1195), (552, 1218), (572, 1196), (588, 1236), (770, 1190), (800, 1180), (780, 1100)]
PAD = [(478, 722), (337, 733), (330, 768), (308, 800), (292, 845), (380, 836), (392, 848), (428, 835), (430, 815), (470, 785), (478, 745)]


def painted(path):
    from PIL import Image, ImageDraw, ImageFilter
    from thief import spread
    pic = flat.pictures(path); im = Image.fromarray; rs = np.random.RandomState(4); cut = flat.straight(pic, CUT); u8 = lambda q: im(np.clip(q, 0, 255).astype('uint8')); blur = lambda q, r: np.array(u8(q).filter(ImageFilter.GaussianBlur(r))).astype(float)
    def within(o, a): f = Image.new('L', (a.shape[1], a.shape[0])); ImageDraw.Draw(f).polygon(o, fill=255); return f
    def even(c, n, k): q = blur(rs.rand(n, n) * 255, 5); return u8(np.array(c) + (q - q.mean())[:, :, None] * k)
    for k, (p, b, wh) in FLAT.items():
        if k == 'padB': continue
        a = (pic[p][0] if k in ('padF', 'sun', 'vest') else pic[p][1]).copy(); o = {'torsoF': TORSO, 'vest': VEST, 'padF': PAD}.get(k)
        if k in ('hairF', 'hairB'): f = im(255 - np.array(within(FACE if p == 'f' else NAPE, a))); f = blur(np.array(f.filter(ImageFilter.MinFilter(7))), 2)[b[1]:b[3], b[0]:b[2], None] / 255; h = forest_ranger_3.tresses(rs, b[2] - b[0], b[3] - b[1], tone=(62, 60, 76), line_=(36, 34, 46)); a[b[1]:b[3], b[0]:b[2]] = np.clip(a[b[1]:b[3], b[0]:b[2]] * f + h * (1 - f), 0, 255)
        for who, o_, c_ in (('padF', [(318, 786), (338, 756), (362, 826), (352, 850), (270, 860), (280, 790)], (70, 67, 74)), ('padF', [(376, 744), (378, 728), (430, 724), (430, 747), (412, 757), (416, 774), (396, 772), (392, 756)], (82, 78, 86)), ('torsoF', [(736, 850), (760, 800), (795, 786), (840, 800), (858, 850), (848, 890), (800, 906), (752, 896)], (58, 54, 62))):     # a star and a scroll that would meet their mirror image; the sun and moon, a part of their own
            if who == k: f = np.array(within(o_, a).filter(ImageFilter.GaussianBlur(2))).astype(float)[:, :, None] / 255; a = np.clip(a * (1 - f) + (np.array(c_) + 8 * (blur(rs.rand(*a.shape[:2]) * 255, 4) / 127 - 1)[:, :, None] * 3) * f, 0, 255).astype('uint8')
        if o: f = within(o, a); a = spread(a, f, b); q = np.array(f) < 128; a[q] = a[q] * .25 + np.array((54, 51, 58)) * .75
        cut[k] = im(a).crop(b).resize(wh, Image.LANCZOS)
    cut['padB'] = cut['padF']; cut['strands'] = u8(forest_ranger_3.tresses(rs, 240, 100, tone=(82, 79, 102), line_=(44, 42, 56))[:, 80:160])
    # the cloak: the sky of the picture without its marks, spread over the whole width; then stars, compasses and the golden edge
    w, h = MADE['cape']; Q = 3; W, G = w * Q, h * Q; s = im(pic['b'][0]).crop((445, 750, 765, 1400)); s = np.array(s).astype(float); m = ((s[:, :, 0] > s[:, :, 2] - 2) | (s.min(2) > 190)).astype('uint8') * 255; m = 1 - np.array(im(m).filter(ImageFilter.MaxFilter(7))).astype(float)[:, :, None] / 255; run = lambda q, r_, x: np.apply_along_axis(lambda l: np.convolve(np.pad(l, r_, 'edge'), np.ones(2 * r_ + 1) / (2 * r_ + 1), 'valid'), x, q); B_ = lambda q, r_: run(run(run(run(q, r_, 0), r_, 1), r_, 0), r_, 1); g = B_(s * m, 16) / np.maximum(B_(m, 16), .02); s = np.clip(B_(s * m + g * (1 - m), 3), 0, 255) * .9
    v, u = np.mgrid[0:G, 0:W] / np.array([G - 1., W - 1.])[:, None, None]; y = 60 + v * (1290 - 750 - 60 + 70 * (1 - np.abs(2 * u - 1))); half = 128 + 16 * np.clip(y / 540, 0, 1); x = 158 + (2 * u - 1) * half; q = s[np.clip(y, 0, 649).astype(int), np.clip(x, 0, 319).astype(int)].astype(float); q = blur(q, 5)
    n = np.array(im((rs.rand(9, 8) * 255).astype('uint8')).resize((W, G), Image.BICUBIC)).astype(float) / 255 - .5; f = np.sin((2 * u - 1) * 13 + 1.2 * n); q = q * (1.1 + .11 * f * (.3 + .7 * v) + .22 * n)[:, :, None] + np.array((6, 4, 16)) * v[:, :, None]
    c = u8(q); d = ImageDraw.Draw(c); gold, pale = (196, 156, 96), (246, 242, 250); wide_ = lambda y_: W / (2 * (2.2 + 1.85 * y_ / G)); high_ = G / 7.5     # dots to a step of the world, so that circles stay round on the cloak
    def star(x_, y_, r, col, thin=.16): k = wide_(y_) / high_; d.polygon([(x_ + math.cos(t * math.pi / 4) * (r if t % 2 == 0 else r * thin) * k, y_ + math.sin(t * math.pi / 4) * (r if t % 2 == 0 else r * thin)) for t in range(8)], fill=col)
    for _ in range(95): x_, y_, r = rs.randint(30, W - 30), rs.randint(30, G - 60), rs.choice((2, 2, 3, 3, 4, 5)); d.ellipse((x_ - r, y_ - r, x_ + r, y_ + r), fill=pale)
    for x_, y_, r in ((300, 210, 46), (640, 150, 30), (760, 420, 34), (560, 480, 40), (210, 420, 26), (680, 770, 44), (420, 800, 32), (160, 560, 26), (860, 600, 24)): star(x_, y_, r, pale)
    for x_, y_, r in ((270, 620, 118), (700, 320, 92), (790, 690, 52)):
        k = wide_(y_) / high_; E_ = lambda t: (x_ - t * k, y_ - t, x_ + t * k, y_ + t)
        for t, e in ((1, 5), (.74, 4)): d.ellipse(E_(r * t), outline=gold, width=e)
        for a in range(8): z = math.radians(a * 45 + 22.5); d.line([(x_ + math.cos(z) * r * .2 * k, y_ + math.sin(z) * r * .2), (x_ + math.cos(z) * r * k, y_ + math.sin(z) * r)], fill=gold, width=3)
        star(x_, y_, r * 1.32, gold, .1); z = r * .6; d.polygon([(x_ + math.cos(t * math.pi / 4 + math.pi / 4) * (z if t % 2 == 0 else z * .22) * k, y_ + math.sin(t * math.pi / 4 + math.pi / 4) * (z if t % 2 == 0 else z * .22)) for t in range(8)], fill=gold); star(x_, y_, r * .16, pale, .6)
    for s_ in (0, 1):     # scrolls in the corners, a point in the middle
        X = lambda t: W - t if s_ else t
        for p_ in (((30, G - 210), (62, G - 150), (70, G - 90), (130, G - 76), (210, G - 30)), ((34, G - 120), (74, G - 88), (118, G - 34)), ((W // 2, G - 170), (W // 2 - 26, G - 96), (W // 2 - 110, G - 34))): d.line([(X(a), b) for a, b in p_], fill=gold, width=9, joint='curve')
    for a, b, col in ((0, 8, (74, 56, 44)), (8, 34, gold), (15, 22, (226, 190, 128)), (34, 41, (60, 46, 50))): [d.rectangle((i, i - 60, W - 1 - i, G - 1 - i), outline=col) for i in range(a, b)]
    cut['cape'] = c.resize((w, h), Image.LANCZOS)
    for k in ('tail', 'vambrace', 'wrap', 'cuff', 'boot', 'bootcuff', 'sleeve', 'lame', 'lapel'): c = np.array(cut[k]); f = np.array(im(np.where(c.min(2) > 205, 255, 0).astype('uint8')).filter(ImageFilter.MaxFilter(5))) > 128; c[f] = np.median(c[~f], 0); cut[k] = im(c)     # without the paper beside them
    cut['black'] = even((56, 53, 60), 64, .9); cut['violet'] = even((92, 72, 138), 64, 1.5)
    g = np.array(cut['boot'].resize((136, 72))).astype(float); t = np.array(cut['toe'].resize((136, 34))); g[38:] = t; g[34:38] = (40, 32, 34); cut['foot'] = u8(g); cut.pop('toe')
    v = np.linspace(-1, 1, 16)[:, None, None]; g = 16 * rs.rand(1, 4, 1).repeat(8, 1); cut['gold'] = u8(np.array([212, 172, 106]) - np.array([74, 72, 56]) * np.abs(v + .1) + g); cut['steel'] = cut['gold']; q = blur(rs.rand(16, 64) * 255, 2); q = (q - q.mean())[:, :, None]; cut['strap'] = u8(np.array([62, 58, 66]) * (1.1 - .6 * np.abs(v) ** 5) + q * .6)
    c = Image.new('RGB', (32, 32), (126, 78, 196)); d = ImageDraw.Draw(c); d.polygon([(0, 0), (16, 0), (10, 31), (0, 31)], fill=(176, 130, 234)); d.polygon([(22, 0), (31, 0), (31, 31), (18, 31)], fill=(88, 50, 150)); cut['crystal'] = c
    cut['face'] = paint.face(*MADE['face'], rs, **{**paint.MAN, 'hair': (40, 36, 42), 'thick': .13}); cut['toe'] = cut['strap'].resize(CUT['toe'][2]); flat.sheet(cut, OUT + '.png')


# ---------------------------------------------------------------- body: waistcoat and short coat, collar, legs and arms
trunk, wide = ranger.trunk, assassin_2.wide
def body():
    H.part('Body'); bind(rig.torso); mid = lambda m: V(0, m[1], 0); A = all_round(pick(16, 8, 4)); Y = pick((8.9, 8.2, 7.4, 6.5, 5.7, 4.95), (8.9, 7.6, 6.1, 4.95), (8.7, 4.95))
    for lo, hi in ((-90, 90), (90, 270)): U = np.linspace(lo, hi, len(A) // 2 + 1); laid([[trunk(a, y) for a in U] for y in Y], None, mid, uv=(lambda q: seen('torsoF', q)) if lo < 0 else lambda q: cell('black', .5 + q[0] / 6, min(max((8.9 - q[1]) / 4, .02), .98)))
    N_ = all_round(pick(12, 6, 4)); nk = lambda a, r, y: el(a, r, r * .94, y); grid([[nk(a, r, y) for a in N_] for y, r in ((9.3, 1.2), (8.5, 1.3))], lambda u, v: cell('face', .04 + .04 * tri(u * 3), .55), mid)
    if H.L == 0:     # the collar of his shirt
        B = np.linspace(12, 348, 13); R = [[nk(a, 1.4 + k, y - .3 * max(0, 1 - (min(a, 360 - a) - 12) / 40)) for a in B] for y, k in ((9.1, .16), (8.3, .1))]; grid(R, lambda u, v: cell('black', tri(u * 2), v), mid)
        grid([[p * V(1.02, 1, 1.02) + V(0, .03, 0) for p in R[0]], [p * V(1.02, 1, 1.02) - V(0, .12, 0) for p in R[0]]], lambda u, v: cell('gold', tri(u * 5), v), mid); grid([[p * V(.91, 1, .91) for p in r_] for r_ in R], lambda u, v: cell('black', tri(u * 2), v), lambda m: m * V(3, 1, 3), dark=.2)
    for s in (1, -1): ranger.leg(s, False); ranger.arm(s, True, .06)


# ---------------------------------------------------------------- shoulders: plates, a strip, the cloth of the cloak over the arm
def shoulders():
    ranger.shoulders(((-1.95, -1.78), (8.4, 7.86, 7.76), (-2.5, 8.94)), 1)
    if H.L == 2: return
    for s in (1, -1):
        K = '.L' if s > 0 else '.R'; M = lambda x, y, z: V(x * s, y, z); up = M(.5, 1, 0); up /= np.linalg.norm(up); x = M(1, -.5, 0); x /= np.linalg.norm(x); b = np.stack([x, up, V(0, 0, 1)], 1); c = M(2.86, 7.75, 0); bind(rig.shoulder(K, .75)); q = c - up * .6 + x * .16
        R = [H.ring(q, 1.34, 1.42, 0, 180, pick(6, 3), 2.2, b), H.ring(q - up * .72 + x * .22, 1.44, 1.5, 0, 180, pick(6, 3), 2.2, b)]; grid(R, lambda u, v: cell('black', .1 + .8 * tri(u * 2), .1 + .8 * v), q - x)
        if H.L == 0: e = R[1]; grid([[p + up * .1 + x * .02 for p in e], [p - up * .05 + x * .03 for p in e]], lambda u, v: cell('violet', tri(u * 3), v), q - x * 2)


# ---------------------------------------------------------------- waistcoat below the belt, coat tails, charms
def skirt():
    H.part('Skirt'); mid = lambda m: V(0, m[1] + .3, 0); bind(rig.skirt); S = all_round(pick(14, 8, 5))
    if H.L < 2: grid([[wide(a, y, -.14) for a in S] for y in (5.1, 3.7)], lambda u, v: cell('black', tri(u * 6), tri(v * 2)), mid)
    for s in (1, -1):
        T = pick((0, .2, .4, .6, .8, 1), (0, .5, 1), (0, 1))     # the coat tails, longest in front
        def at(c, t): y = 5.02 + (float(np.interp(c, (0, .4, 1), (1.55, 2.0, 2.3))) - 5.02) * t; a0 = float(np.interp(y, (1.6, 5.0), (50, 34))); return wide(s * (a0 + (150 - a0) * c), y, .07 + .05 * t + (.08 * t * math.cos(c * 15) if H.L == 0 else 0))
        R = [[at(c, t) for c in T] for t in pick((0, .33, .67, 1), (0, .5, 1), (0, 1))]; grid(R, lambda u, v: cell('tail', .97 - .94 * min(u * 1.9, 1), .02 + .95 * v), mid)
        if H.L == 0: grid([[p * V(.95, 1, .95) for p in r] for r in R], lambda u, v: cell('violet', u, v), lambda m: m * V(2, 1, 2), dark=.15); e = [r[0] for r in R] + R[-1][1:]; c = sum(e) / len(e); grid([e, [p * V(.95, 1, .95) for p in e]], lambda u, v: cell('gold', tri(u * 5), v), c * V(1, 1, 1) + V(-.9 * s, .6, -.8))     # and the edge between
        if H.L == 0: p = R[-1][0]; tube([p, p - V(0, .22, 0)], [.03, .03], 3, 'gold', 1, False); charm(p - V(0, .2, 0), .5, .13, 'gold')     # a star at each tip
    A = np.linspace(-44, 44, pick(8, 4, 2) + 1); low = lambda a: float(np.interp(a, (-44, -24, -15, 44), (4.05, 3.86, 3.72, 4.2))); R = [[wide(a, 5.05 + (low(a) - 5.05) * t, .03 + .1 * t) for a in A] for t in pick((0, .5, 1), (0, 1), (0, 1))]; bind(rig.cloth('ClothFront')); laid(R, None, mid, uv=lambda q: seen('vest', q))
    if H.L == 0:
        grid([R[-1], [p * V(.93, 1, .93) for p in R[-1]]], lambda u, v: cell('black', tri(u * 3), v), V(0, 6, 0), dark=.2)
        for x, y, l, n in ((-1.14, 4.95, 1.6, 'gold'), (1.24, 4.5, 1.6, 'crystal')): z = 2.16 + .14 * (5 - y); p = V(x, y, z); q = V(x, y - l, z + .12 * l); tube([p, q], [.035, .035], 3, 'gold', 1, False); charm(q, .56, .15, n)


def charm(p, long, r, name): tube([p, p - V(0, long * .42, 0), p - V(0, long, 0)], [.01, r, .01], 4, name, .6, False, 1, 0, V(0, 0, 1))


# ---------------------------------------------------------------- the cloak: the sky outside and inside
LOW = 1.15
def cape():
    H.part('Cape'); hang = rig.cloth('ClothBack'); bind(lambda q: {'Chest': 1.0} if q[1] > 7.4 else rig.torso(q) if q[1] > 5.3 else hang(q)); n = pick(14, 6, 4); U = np.linspace(-1, 1, n + 1)
    X = lambda y: float(np.interp(y, (1.0, 5.2, 8.7), (4.05, 3.05, 2.2))); Z = lambda y: -float(np.interp(y, (1.0, 5.2, 7.0, 8.7), (3.5, 2.6, 2.35, 1.9))); P = lambda u, y: V(X(y) * u, y + (.12 * math.cos(u * 9) - .12 * (1 - abs(u)) if y < 2 and H.L < 2 else 0), Z(y) + .6 * u * u + (.15 * math.cos(u * 14) * (8.7 - y) / 7 if H.L == 0 else 0))
    Y = pick((8.7, 6.9, 5.2, 3.3, LOW), (8.7, 5.2, LOW), (8.7, LOW)); R = [[P(u, y) for u in U] for y in Y]; uv = lambda u, v: cell('cape', .99 - .98 * u, .01 + .98 * (8.7 - Y[min(round(v * (len(Y) - 1)), len(Y) - 1)]) / (8.7 - LOW)); grid(R, uv, lambda m: m + V(0, 0, 2))
    if H.L == 0: grid([[p + V(0, 0, .2) for p in r] for r in R], uv, lambda m: m - V(0, 0, 2), dark=.08)


# ---------------------------------------------------------------- high collar, open in front
def collar():
    H.part('Collar'); bind(rig.only('Chest')); n = pick(14, 8, 4); mid = lambda m: V(0, m[1] - .6, 0); I_ = lambda k, *v: float(np.interp(k, (0, .6, 1), v))
    def at(t, v): k = abs(t); a = 180 + t * float(np.interp(v, (0, 1), (116, 138))); y = I_(k, 9.85, 9.65, 9.3) * (1 - v) + I_(k, 8.55, 8.5, 7.9) * v; r = I_(k, 2.15, 2.4, 2.55); z = I_(k, 2.85, 2.6, 2.3); w = v ** .8; return el(a, r + (2.02 - r) * w, z + (I_(k, 2.1, 2.0, 1.98) - z) * w, y)     # t: from his right end round the back; v: 0 at the top
    T = np.linspace(-1, 1, n + 1); R = [[at(t, v) for t in T] for v in pick((0, .5, 1), (0, 1), (0, 1))]
    for j in range(n):
        u0, u1 = T[j], T[j + 1]; f = (lambda u, v, j=j: cell('lapel', .03 + .94 * (u if j else 1 - u), .02 + .96 * v)) if j in (0, n - 1) else (lambda u, v: cell('high', .03 + .94 * tri((u0 + (u1 - u0) * u + 1) * 1.5), .01 + .98 * v)); grid([[r[j], r[j + 1]] for r in R], f, mid)
    if H.L < 2: I = [[p * V(.92, 1, .92) for p in r] for r in R]; grid(I, lambda u, v: cell('violet', tri(u * 3), v), lambda m: m * V(3, 1, 3), dark=.1)
    if H.L == 0: grid([R[0], I[0]], lambda u, v: cell('gold', tri(u * 5), v), V(0, 7, 0), smooth=False); [grid([[at(t, v) * V(1.015, 1, 1.015) for t in T] for v in e], lambda u, v: cell('gold', tri(u * 5), v), mid) for e in ((0, .1), (.72, .83))]


# ---------------------------------------------------------------- belt; sun and moon at his breast
def belt():
    H.part('Belt')
    if H.L == 2: return
    bind(rig.torso); mid = lambda m: V(0, m[1], 0); f = lambda a, y: wide(a, y, .12); A = np.linspace(-62, 62, pick(8, 4) + 1); laid([[f(a, y) for a in A] for y in (5.64, 5.04)], None, mid, uv=lambda q: seen('torsoF', q)); grid([[f(a, y) for a in np.linspace(62, 298, pick(8, 4) + 1)] for y in (5.64, 5.04)], lambda u, v: cell('strap', tri(u * 3), v), mid)
    bind(rig.only('Chest')); n = pick(14, 6); c = V(1.55, 7.76, 2.2); o = V(.28, .08, 1); o /= np.linalg.norm(o); g = paladin.axes(o); Q_ = np.linspace(0, 2 * math.pi, n + 1); r = lambda i: .56 if i % 2 == 0 or H.L else .44; e = [c + g @ V(r(i) * math.cos(q), r(i) * math.sin(q), 0) for i, q in enumerate(Q_)]; w = lambda i: cell('sun', .5 + .84 * r(i) * math.cos(Q_[i]), .5 - .84 * r(i) * math.sin(Q_[i]))
    put([(e[i], e[i + 1], c + o * .14) for i in range(n)], [(w(i), w(i + 1), cell('sun', .5, .5)) for i in range(n)], c - o * 3, False)
    if H.L == 0: grid([e, [p - o * .3 for p in e]], lambda u, v: cell('gold', tri(u * 4), v), c - o * .15, dark=.15)


# ---------------------------------------------------------------- head, hair
def head(): H.head(True)
def hair():
    fighter_2.short(ENDS, [-180, -148, -124, -110, -94, -68, -62, -57, -34, -22, -16, -10, -7, 10, 28, 31, 34, 39, 56, 62, 68, 94, 110, 124, 148, 180], [-180, -136, -96, -68, -56, -22, -10, -7, 10, 28, 34, 40, 56, 68, 96, 136, 180], (.95, .93, .97))
    if H.L == 2: return
    if H.L == 0:
        bind(rig.only('Head'))
        for q, m, t, w in (((-.75, 13.85), (-1.45, 14.02), (-1.88, 14.42), .4), ((.75, 13.85), (.85, 14.35), (.45, 14.72), .36), ((.9, 13.8), (1.5, 13.98), (1.98, 13.84), .36), ((-1.75, 13.1), (-2.45, 12.98), (-3.05, 13.22), .44), ((-2.15, 12.5), (-2.6, 11.95), (-2.95, 11.45), .44), ((-2.2, 11.75), (-2.55, 11.3), (-2.95, 11.05), .36), ((1.9, 13.0), (2.5, 12.7), (3.0, 12.85), .44), ((2.2, 12.3), (2.65, 11.85), (3.1, 11.75), .42), ((2.25, 11.7), (2.55, 11.25), (2.85, 10.95), .36)):     # locks that stand off
            z = lambda p, k: V(*p, k); tube([z(q, 0), z(m, 0), z(t, -.1)], [w, w * .62, .01], 5, 'strands', .6, False, 1, 0, V(0, 0, 1))
    paladin.ears()


if __name__ == '__main__':
    if len(sys.argv) > 1: painted(sys.argv[1])
    H.OUT = OUT; H.save(flat.build((body, shoulders, skirt, cape, collar, belt, head, hair)))
