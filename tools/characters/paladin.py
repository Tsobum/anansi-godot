# The paladin: white and gold plate, long fair hair with a braid, narrow cape with a sun, on the skeleton of rig.py. Parts: Body, Shoulders, Cape, Belt, Head, Hair; levels near, raid, far.
#   python3 tools/characters/paladin.py PICTURE     PICTURE: front and back drawn on template/hero_template.png; writes assets/characters/paladin.png and paladin.glb
#   python3 tools/characters/paladin.py PICTURE knight     the female knight: the same model with a sheet of her own, knight.png (after the paladin's, whose shoulder suns she wears)
#   python3 tools/characters/paladin.py             only the model
# Units as in plate_hero.py, whose legs and arms she wears in her own paint.
import os, sys, math
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rig, paint, flat, plate_hero as H
from rig import V
from plate_hero import put, grid, ring, tube, box, bind, axes, pick, cell
from flat import seen, round_, laid, el, tri, all_round
OUT = os.path.dirname(os.path.abspath(__file__)) + '/../../assets/characters/paladin'
FLAT = {
    'torso': ('f', (425, 725, 865, 1185), (288, 300)), 'tabard': ('f', (538, 1130, 754, 1498), (150, 256)), 'capeB': ('b', (415, 750, 795, 1494), (220, 430)),
    'hairF': ('f', (375, 208, 915, 700), (324, 295)), 'hairB': ('b', (360, 208, 850, 940), (300, 448)), 'padF': ('f', (262, 728, 486, 900), (168, 129)), 'padB': ('b', (222, 712, 430, 885), (156, 130)),
}
Q = lambda p, a, b, c, d, wh: (p, tuple((x + 100, y + 180) for x, y in (a, b, c, d)), wh)     # corners measured on a cut that starts at 100, 180
CUT = {
    'mail': Q('f', (655, 1035), (700, 1035), (700, 1105), (655, 1105), (64, 96)), 'lame': Q('f', (184, 668), (284, 705), (276, 728), (180, 694), (112, 32)),
    'tasset': Q('f', (312, 1008), (402, 1022), (384, 1056), (274, 1100), (112, 72)), 'belt': Q('b', (640, 872), (703, 868), (703, 905), (640, 912), (96, 40)), 'buckle': Q('f', (503, 888), (586, 888), (586, 946), (503, 946), (72, 48)), 'pouch': Q('f', (714, 912), (806, 890), (822, 1016), (728, 1030), (88, 104)), 'leather': Q('b', (242, 986), (300, 992), (296, 1020), (234, 1014), (64, 32)),
    'shin': Q('f', (345, 1238), (456, 1238), (460, 1336), (344, 1326), (112, 96)), 'knee': Q('f', (332, 1126), (450, 1126), (450, 1236), (332, 1236), (104, 96)), 'toe': Q('f', (345, 1374), (425, 1374), (418, 1402), (334, 1402), (96, 48)),
    'vambrace': Q('f', (120, 818), (188, 850), (156, 972), (94, 958), (88, 120)), 'cuff': Q('f', (94, 966), (156, 980), (138, 1026), (78, 1016), (80, 48)), 'glove': Q('f', (92, 1042), (140, 1036), (138, 1082), (100, 1086), (48, 48)), 'disc': Q('f', (319, 622), (386, 622), (386, 688), (319, 688), (56, 56)),
    'sun': ('f', ((555, 808), (735, 808), (735, 988), (555, 988)), (64, 64)),
    'strands': Q('b', (330, 430), (450, 430), (450, 560), (330, 560), (120, 112)), 'side': Q('b', (252, 1098), (294, 1082), (250, 1288), (208, 1246), (64, 160)),
}
MADE = {'face': (400, 347), 'gold': (32, 16), 'plain': (80, 48)}
flat.setup(FLAT, CUT, MADE, {'hairB': (V(0, 11.0, 0), V(.93, .97, 1)), 'hairF': (V(0, 11.8, 0), V(.92, .95, 1))}, (), {'pants': 'mail', 'steel': 'plain', 'hair': 'strands', 'dome2': 'plain', 'pauldron': 'plain'})


# what differs in each picture: places of the patches; colours of the hair, its sides, the dark and the light metal, the shoulder, the bare plate, the trim; where the hair ends on the cape, and which rows of cloth go on above it
LOOKS = {
    'paladin': dict(flat={}, cut={}, hair=(228, 206, 166), sides=(226, 204, 164), metal=((220, 212, 206), (240, 234, 224)), pad=(243, 237, 226), plain=(232, 225, 215), trim=(206, 176, 112), cape=(936, 968)),
    'knight': dict(flat={'capeB': (422, 750, 788, 1427), 'tabard': (541, 1130, 749, 1438)}, cut={'side': ('f', ((318, 1180), (356, 1180), (342, 1460), (284, 1415)), (64, 160)), 'lame': ('f', ((284, 848), (384, 885), (377, 902), (281, 867)), (112, 32))}, hair=(178, 124, 82), sides=(176, 122, 80), metal=((200, 197, 195), (230, 227, 222)), pad=(226, 222, 216), plain=(208, 204, 199), trim=(200, 154, 84), cape=(960, 1000)),
}


def painted(path, who):
    from PIL import Image, ImageFilter
    pic = flat.pictures(path); im = Image.fromarray; rs = np.random.RandomState(4); lk = LOOKS[who]; cut = flat.straight(pic, {**CUT, **lk['cut']})
    if who != 'paladin': x, y, w, h = flat.CELL['sun']; cut['sun'] = Image.open(OUT + '.png').convert('RGB').crop((x, y, x + w, y + h))
    for k, (p, b, wh) in FLAT.items():
        b = lk['flat'].get(k, b)
        a = pic[p][1].copy()
        if k == 'torso':     # the locks and discs that lie over the breastplate are parts of their own: the metal below them is drawn upwards
            for x0, x1, sg in ((400, 540, 1), (750, 890, -1)):
                t = np.linspace(0, 1, x1 - x0)[::sg][None, :, None]; m = np.array(lk['metal'][0]) * (1 - t) + np.array(lk['metal'][1]) * t + np.array(im((rs.rand(168, x1 - x0) * 255).astype('uint8')).filter(ImageFilter.GaussianBlur(9)))[:, :, None] * 1.2 - 150; k_ = np.clip(np.minimum(np.arange(168), np.arange(168)[::-1]) / 14, 0, 1)[:, None, None] * np.clip((1 - t) * 8, 0, 1); a[790:958, x0:x1] = np.clip(a[790:958, x0:x1] * (1 - k_) + m * k_, 0, 255)
        if k == 'capeB':     # above, the hair hangs over it: the cloth beside the sun goes on up to the shoulders
            e, y0 = lk['cape']; b_ = a[y0:y0 + 32].copy(); b_[:, 530:676] = b_[:, [529]] + (b_[:, [676]].astype(float) - b_[:, [529]]) * np.linspace(0, 1, 146)[None, :, None]; a[750:e] = np.array(im(b_[np.linspace(0, 31, e - 750).astype(int)]).filter(ImageFilter.GaussianBlur(2)))
            if who != 'paladin': n = 60; t = np.linspace(0, 1, n)[:, None, None]; q = a[e:e + n, 494:716].astype(float); up = a[e - 1, 494:716].astype(float)[None] * .9; a[e:e + n, 494:716] = up * (1 - t) + q * t; g = np.linspace(1, .9, 60)[:, None, None]; a[e - 60:e, 494:716] = a[e - 60:e, 494:716] * g     # it runs softly into the folds
        if k in ('padF', 'padB'):     # the sun on the shoulder is a part of its own
            y1 = 812; m = np.linspace(1, .93, y1 - b[1])[:, None, None] * np.array(lk['pad']) + np.array(im((rs.rand(y1 - b[1], b[2] - b[0]) * 255).astype('uint8')).filter(ImageFilter.GaussianBlur(9)))[:, :, None] - 128; w_ = np.clip((y1 - np.arange(b[1], y1)) / 16, 0, 1)[:, None, None]; a[b[1]:y1, b[0]:b[2]] = np.clip(a[b[1]:y1, b[0]:b[2]] * (1 - w_) + m * w_, 0, 255)
        if k in ('hairF', 'hairB'):     # equal light on both sides, so that front and back meet
            q = a[b[1]:b[3], b[0]:b[2]].astype(float); c = np.array(im(np.clip(q, 0, 255).astype('uint8')).filter(ImageFilter.GaussianBlur(38))).astype(float); n = q.shape[1]; w_ = np.clip((np.abs(np.linspace(-1, 1, n)) - .45) / .4, 0, 1)[None, :, None]; w_ = w_ * (np.arange(q.shape[0]) < (260 if k == 'hairF' else 560))[:, None, None]; a[b[1]:b[3], b[0]:b[2]] = np.clip(q + (np.array(lk['sides']) - c) * w_, 0, 255)
        if k == 'capeB':     # the trim goes on up to the shoulders
            for y in range(750, lk['cape'][0]):
                for x0, sg in ((474, 1), (734, -1)): a[y, min(x0, x0 + sg * 16):max(x0, x0 + sg * 16)] = lk['trim']
        c = im(a).crop(b)
        if k == 'torso': c = c.point(lambda v: int(v * .95))
        cut[k] = c.resize(wh, Image.LANCZOS)
    if who == 'knight':     # her tiara is a model of its own (headgear.py): the hair below it is the paladin's, in her colours
        old = Image.open(OUT + '.png').convert('RGB'); x, y, w, h = flat.CELL['hairB']; box = (90, 15, 210, 90); lum = lambda q: np.array(q.convert('L')).astype(float); mine = np.array(cut['hairB'].crop(box)).reshape(-1, 3); mine = mine[np.argsort(mine.sum(1))]; his = np.sort(lum(old.crop((x + box[0], y + box[1], x + box[2], y + box[3]))).ravel())
        x, y, w, h = flat.CELL['hairF']; l = lum(old.crop((x, y, x + w, y + h))); t = np.interp(l, his[::40], np.linspace(0, len(mine) - 1, len(his[::40]))); lut = np.array([mine[max(0, i - 60):i + 60].mean(0) for i in range(0, len(mine), 40)]); new = np.stack([np.interp(t, np.arange(len(lut)) * 40, lut[:, i]) for i in range(3)], 2)
        X = np.abs(np.arange(w) / w * 540 + 375 - 645); edge = (np.interp(X, (0, 60, 95, 125, 150, 178, 270), (326, 310, 312, 326, 340, 366, 372)) - 208) * h / 492; m = np.clip((edge[None] - np.arange(h)[:, None]) / 7 + .5, 0, 1)[:, :, None]; cut['hairF'] = im((np.array(cut['hairF']) * (1 - m) + new * m).astype('uint8'))
    m = cut['mail'].crop((4, 4, 60, 92)).resize((22, 32), Image.LANCZOS); cut['mail'] = Image.new('RGB', (64, 96)); [cut['mail'].paste(m, (x, y)) for x in range(0, 64, 22) for y in range(0, 96, 32)]
    a = np.array(cut['strands']).astype(float); c = a.mean((0, 1)); cut['strands'] = im(np.clip(np.array(lk['hair']) + (a - c) * 1.15, 0, 255).astype('uint8'))
    a = np.array(paint.face(*MADE['face'], rs, **paint.WOMAN)); n = 95; a[:n] = a[n:n + 12].mean(0)[None] * np.linspace(.96, 1, n)[:, None, None]; cut['face'] = im(a); q = np.array(im((rs.rand(48, 80) * 255).astype('uint8')).filter(ImageFilter.GaussianBlur(5))); cut['plain'] = im(np.clip(np.linspace(1, .9, 48)[:, None, None] * np.array(lk['plain']) + (q - q.mean())[:, :, None] * 1.5, 0, 255).astype('uint8'))     # her brow is open: no shadow of a fringe
    v = np.linspace(-1, 1, 16)[:, None, None]; cut['gold'] = im(np.clip(np.array([222, 188, 118]) - 60 * np.abs(v) + 12 * rs.rand(1, 4, 1).repeat(8, 1), 0, 255).astype('uint8')); flat.sheet(cut, os.path.dirname(OUT) + '/' + who + '.png')


# ---------------------------------------------------------------- body: breastplate, mail, tassets, tabard; legs and arms
def hips(a, y, off=0.0): t = min((5.3 - y) / 2.2, 1.6); return el(a, 2.02 + .5 * t + off, 1.56 + .52 * t + off, y, 2.2)


def body():
    H.part('Body'); bind(rig.torso); n = pick(18, 8, 4)
    R = pick([(9.1, 1.2, 1.2), (8.62, 1.32, 1.3), (8.35, 1.7, 1.45), (7.5, 2.15, 1.75), (6.6, 2.2, 1.78), (5.95, 2.24, 1.8), (5.88, 2.02, 1.58), (5.1, 2.04, 1.6)], [(9.1, 1.2, 1.2), (8.35, 1.7, 1.45), (6.6, 2.22, 1.8), (5.1, 2.04, 1.6)], [(8.6, 1.6, 1.4), (5.1, 2.04, 1.6)])
    rim = lambda a, r: el(a, r[1], r[2], r[0] + (.28 * max(0, 1 - abs(a) / 40) if r[0] in (5.95, 5.88) else 0), 2.2)
    round_(rim, R, 'torso', None, all_round(n), lambda m: V(0, m[1], 0)); grid([[rim(a, r) for a in np.linspace(90, 270, n // 2 + 1)] for r in R], lambda u, v: cell('plain', tri(u * 4), .1 + .8 * tri(v * 4)), lambda m: V(0, m[1], 0))
    # the middle of the sun stands out
    if H.L == 0: c = V(0, 7.24, 1.76); k = [c + V(.36 * math.cos(q), .36 * math.sin(q), 0) for q in np.arange(8) * math.pi / 4]; laidfan(k, c + V(0, 0, .2), 'torso')
    # mail below the belt, the point of the plate over it
    bind(rig.skirt); mid = lambda m: V(0, m[1] + .4, 0)
    grid([[hips(a, y) for a in np.linspace(0, 360, pick(16, 8, 4) + 1)] for y in pick((5.2, 4.2, 3.1), (5.2, 3.1), (5.2, 3.1))], lambda u, v: cell('mail', tri(u * 12), v), mid, dark=.06)
    A = np.linspace(-40, 40, pick(5, 3, 3)); bind(rig.torso)
    if H.L < 2: laid([[hips(a, 5.3, .06) for a in A], [hips(a, 4.36 + .5 * abs(a) / 40, .14) for a in A]], 'torso', mid, False)
    # tassets, one plate over the other
    bind(rig.skirt)
    for s in (1, -1):
        ang = np.linspace(36, 104, pick(5, 3, 2)); w = lambda y0, y1, o0, o1, tip: [[hips(s * a, y0, o0) for a in ang], [hips(s * (a * 1.0 - 2), y1 - tip * math.sin(math.pi * (a - 36) / 68), o1) for a in ang]]
        grid(w(4.45, 3.32, .12, .42, .2), lambda u, v: cell('tasset', 1 - u, v), mid, smooth=False)
        if H.L < 2: grid(w(5.1, 4.2, .1, .4, .1), lambda u, v: cell('lame', u, v), mid, smooth=False)
        # the skirts of the coat, at the sides behind
        if H.L < 2: P = lambda a, y, o: hips(s * a, y, o); g = [[P(98, 3.9, .1), P(134, 3.9, .1)], [P(100, 2.4, .3), P(136, 2.4, .25)], [P(104, 1.75, .45), P(138, 1.2, .4)]]; grid(g if H.L == 0 else [g[0], g[2]], lambda u, v: cell('side', u, v), mid, smooth=False)
    # the tabard
    bind(rig.cloth('ClothFront')); Z = lambda y: 1.72 + .27 * (5.2 - y); X = lambda y: .97 + .035 * (5.2 - y)
    rows = [[V(X(y) * u, y - (.22 * (1 - u * u) if y < 2 else 0), Z(y) + .1 * (1 - u * u) + (.06 * math.cos(u * 7) * (5 - y) / 4 if H.L == 0 else 0)) for u in np.linspace(-1, 1, pick(7, 3, 2))] for y in pick((4.8, 3.6, 2.3, 1.28), (4.8, 1.28), (4.8, 1.28))]; laid(rows, 'tabard', lambda m: m - V(0, 0, 2), H.L == 0)
    keep = H.CELL['pants']
    for s in (1, -1): H.CELL['pants'] = H.CELL['plain']; H.leg(s); H.CELL['pants'] = keep; H.arm(s)


def laidfan(k, tip, name): put([(k[i], k[(i + 1) % len(k)], tip) for i in range(len(k))], [(seen(name, k[i]), seen(name, k[(i + 1) % len(k)]), seen(name, tip)) for i in range(len(k))], tip - V(0, 0, 2), True)


# ---------------------------------------------------------------- shoulders
def shoulders():
    H.part('Shoulders')
    for s in (1, -1):
        M = lambda x, y, z: V(x * s, y, z); K = '.L' if s > 0 else '.R'; bind(rig.shoulder(K)); up = M(.42, 1, 0); up /= np.linalg.norm(up); x = M(1, -.42, 0); x /= np.linalg.norm(x); b = np.stack([x, up, V(0, 0, 1)], 1); c = M(2.92, 7.85, 0); n = pick(12, 6, 4)
        def uv(q):     # the picture goes round the dome: rim to rim, foot to top
            d = b.T @ (q - c); f = abs(math.atan2(d[0], abs(d[2]) + 1e-9)) / (math.pi / 2); h = min(max(d[1] / 1.4, 0), 1) ** .8; rim = V(-2.5 - 1.28 * f, float(np.interp(f, (0, .2, 1), (7.62, 7.6, 8.12))), 0); p = rim + (V(-3.0, 8.86, 0) - rim) * h; return seen('padF', p) if q[2] > -.01 else seen('padB', V(-p[0], p[1], 0))
        E = pick((-6, 22, 50, 74, 90), (-6, 42, 90), (0, 90)); rows = [[c + up * 1.4 * math.sin(math.radians(e)) + b @ V(math.sin(q) * 1.5 * math.cos(math.radians(e)) * (1.06 if e < 0 else 1), 0, math.cos(q) * 1.66 * math.cos(math.radians(e)) * (1.06 if e < 0 else 1)) for q in np.linspace(0, 2 * math.pi, n + 1)] for e in E]
        laid(rows, None, c - up * .4, uv=uv)
        if H.L == 2: continue
        o = b @ V(math.cos(.98), math.sin(.98), 0); q0 = c + b @ V(1.5 * math.cos(.98), 1.4 * math.sin(.98), 0); g = axes(o); m_ = pick(16, 8); sun = [(math.sin(2 * math.pi * i / m_) * k_, math.cos(2 * math.pi * i / m_) * k_) for i in range(m_) for k_ in [(.74, .32, .5, .32)[i % 4] if m_ == 16 else (.68, .3)[i % 2]]]; st = [q0 + o * (.06 - .22 * (x_ * x_ + y_ * y_)) + g @ V(x_, y_, 0) for x_, y_ in sun]; t_ = [cell('sun', .5 + x_ * .62, .5 - y_ * .62) for x_, y_ in sun]     # the sun on the shoulder
        put([(st[i], st[(i + 1) % m_], q0 + o * .2) for i in range(m_)], [(t_[i], t_[(i + 1) % m_], cell('sun', .5, .5)) for i in range(m_)], q0 - o * 2, False)
        bind(rig.shoulder(K, .75))     # the plates below it
        for i in range(pick(2, 1)): q = c - up * (.05 + .5 * i) + x * (.12 + .06 * i); r = 1.42 - .1 * i; grid([ring(q, r, r * 1.08, 0, 180, pick(6, 3), 2.2, b), ring(q - up * .62 + x * .1, r * .98, r * 1.05, 0, 180, pick(6, 3), 2.2, b)], lambda u, v: cell('lame', tri(u * 2), v), q - x)
        bind(rig.shoulder(K, .3)); k = pick(7, 4); T = np.linspace(-.1, math.pi - .5, k); lo = [M(1.98 + .2 * math.sin(t), 7.95 + 1.0 * math.sin(t), 1.5 * math.cos(t)) for t in T]; hi = [p + M(-.12, .42 * math.sin(max(t, 0)) ** .6 + .02, .05 * math.cos(t)) for p, t in zip(lo, T)]
        grid([hi, lo], lambda u, v: cell('lame', tri(u * 2), 1 - v), M(4, 8, 0), smooth=False)     # its collar
        if H.L == 0: grid([[p + M(.09, -.02, 0) for p in hi], [p + M(.14, 0, 0) for p in lo]], lambda u, v: cell('plain', u, v), M(0, 8, 0), smooth=False); grid([hi, [p + M(.09, -.02, 0) for p in hi]], lambda u, v: cell('gold', u, v), M(2, 7, 0), smooth=False)
        for q, r, m_ in ((M(2.02, 7.88, 1.86), .36, 9), (M(1.2, 8.06, 1.62), .22, 6))[:pick(2, 1)]:     # gold discs
            bind(rig.shoulder(K, .2) if r > .3 else rig.only('Chest')); m_ = pick(m_, 5); f = lambda z, w: [q + V(w * math.cos(2 * math.pi * j / m_), w * math.sin(2 * math.pi * j / m_), z) for j in range(m_)]; a, e = f(-.1, r), f(.08, r * .94)
            if H.L == 0: grid([a, e], lambda u, v: cell('gold', u, v), q, True, dark=.15)
            put([(e[j], e[(j + 1) % m_], q + V(0, 0, .17)) for j in range(m_)], [(cell('disc', .5 + .46 * math.cos(2 * math.pi * j / m_), .5 - .46 * math.sin(2 * math.pi * j / m_)), cell('disc', .5 + .46 * math.cos(2 * math.pi * (j + 1) / m_), .5 - .46 * math.sin(2 * math.pi * (j + 1) / m_)), cell('disc', .5, .5)) for j in range(m_)], q - V(0, 0, 1), False)


# ---------------------------------------------------------------- cape, belt
def cape():
    H.part('Cape'); hang = rig.cloth('ClothBack'); bind(lambda q: rig.torso(q) if q[1] > 5.3 else hang(q)); ys = pick((8.7, 7.4, 6.2, 5.2, 3.9, 2.5, 1.56), (8.7, 5.2, 1.56), (8.7, 1.56))
    X = lambda y: float(np.interp(y, (1.5, 5.2, 8.7), (1.80, 1.45, 1.22))); Z = lambda y: -float(np.interp(y, (1.3, 5.2, 6.5, 8.0, 8.7), (3.0, 2.24, 2.06, 1.86, 1.45)))
    rows = [[V(X(y) * u, y - (.44 * (1 - u ** 4) if y < 2 else 0), Z(y) - .12 * (1 - u * u) + (.09 * math.cos(u * 6.5) * (8.7 - y) / 7 if H.L == 0 else 0)) for u in np.linspace(-1, 1, pick(9, 4, 2))] for y in ys]
    laid(rows, 'capeB', lambda m: m + V(0, 0, 2), H.L < 2); laid([[p + V(0, 0, .2) for p in r] for r in rows], 'capeB', lambda m: m - V(0, 0, 2), H.L < 2, .3) if H.L == 0 else None


def belt():
    H.part('Belt'); bind(rig.torso); n = pick(16, 8, 4)
    grid([ring((0, y, 0), a, b, -180, 180, n, 2.2) for y, a, b in ((5.68, 2.18, 1.74), (5.02, 2.22, 1.78))], lambda u, v: cell('belt', tri(u * 8), v), lambda m: V(0, m[1], 0))
    if H.L == 0: grid([ring((0, 5.68, 0), 2.18, 1.74, -180, 180, n, 2.2), ring((0, 5.68, 0), 1.95, 1.5, -180, 180, n, 2.2)], lambda u, v: cell('leather', tri(u * 6), v), V(0, 5, 0), dark=.2)
    if H.L == 2: return
    box(V(0, 5.36, 1.82), V(.92, .66, .16), np.eye(3), 'buckle', 'gold')
    p = hips(66, 4.45, .62); w = rig.skirt(p); bind(lambda _: w); o = p - V(0, p[1], 0); o[2] *= 2.0; b = axes(o - V(0, .12, 0)); size = V(1.12, 1.3, .72); box(p, size, b, 'pouch', 'leather'); q = [p + b @ (V(x, y, -1) * size / 2) for x, y in ((1, 1), (-1, 1), (-1, -1), (1, -1))]; put([(q[0], q[1], q[2]), (q[0], q[2], q[3])], [[cell('leather', *c) for c in k] for k in (((0, 0), (1, 0), (1, 1)), ((0, 0), (1, 1), (0, 1)))], p, False, .1)
    if H.L: return
    grid([[p + b @ V(x * .58, y, z) for x in (-1, 1)] for y, z in ((.67, -.3), (.74, .1), (.6, .42), (.1, .46))], lambda u, v: cell('pouch', u, v * .5), p, smooth=False)
    # the strap that hangs across to his right
    bind(rig.skirt); S = [hips(a, y, o) for a, y, o in ((-24, 5.05, .24), (-44, 4.66, .42), (-66, 4.4, .56), (-86, 4.28, .6))]; grid([[q + V(0, .14, 0), q - V(0, .14, 0)] for q in S], lambda u, v: cell('belt', v, u), lambda m: V(0, m[1], 0), smooth=False)


# ---------------------------------------------------------------- head, hair
def head(): H.head(True)


HL = ((0, 7, 14, 25, 39, 52, 66, 90, 180), (12.5, 12.72, 12.9, 12.3, 11.5, 11.0, 10.98, 11.0, 11.0))     # where the hair ends over the brow and the ears
def follow(q):
    """The long hair starts on the head and comes to rest on the back; its ends sway a little."""
    t = rig.ramp(9.7 - q[1], 0, 2.2); return {'Head': 1 - .8 * t, 'Chest': .62 * t, 'Tail': .18 * t} if q[2] < 0 else {'Head': 1 - .7 * t, 'Chest': .7 * t}
def cap(a, r, line=HL):
    yb = float(np.interp(abs(a), *line)); t = math.radians(90 * (1 - r)); part_ = .1 * (1 - min(abs(a), 24) / 24) * r; e = 11.9; top = 14.3
    y = yb + (top - yb) * math.sin(t) if yb < e else yb + (top - yb) * math.sin(t); k = math.sqrt(max(0, 1 - ((y - e) / (top + .0001 - e)) ** 2)) if y > e else 1.0; return el(a, (2.5 - part_) * k + .001, (2.42 - part_) * k + .001, y)
def long_(a, r):
    """The hair behind: r 0 at the ears, 4 its ends."""
    d = 180 - abs(a); s = 1 if a >= 0 else -1; y, rx, rz, w = ((11.2, 2.45, 2.37, 90), (9.9, 2.6, 2.42, 90), (8.9, 2.66, 2.5, 82), (7.9, 2.6, 2.68, 62), (7.05, 2.45, 2.72, 56))[r]; f = 1 + (.035 * math.cos(math.radians(d * 9)) * r / 4 if H.L == 0 else 0)
    return el(s * (180 - d * w / 90), rx * f, rz * f, y - (.3 * math.cos(math.radians(d * 11)) if r == 4 and H.L == 0 else 0) + (.004 * d if r == 4 else 0), 2.7 if r > 1 else 2.0)


def hair(braid_=True, front=None, ear=90, line=HL, long_=long_):
    """front: what hangs before the ears, if not her locks. ear: the angle where the long hair begins. line: where the hair ends over the brow. long_: the shape of the long hair."""
    cap = lambda a, r: globals()['cap'](a, r, line)
    H.part('Hair'); bind(rig.only('Head')); mid = lambda m: V(0, min(m[1], 12) - .3, 0); A = pick([-180, -150, -120, -90, -66, -52, -39, -25, -14, -7, 0, 7, 14, 25, 39, 52, 66, 90, 120, 150, 180], [-180, -120, -66, -39, -14, 0, 14, 39, 66, 120, 180], [-180, -90, -39, 0, 39, 90, 180])
    round_(cap, pick((0, .25, .5, .75, 1), (0, .5, 1), (0, .55, 1)), 'hairF', 'hairB', A, mid)
    bind(follow); B = list(np.linspace(ear, 360 - ear, pick(15, 7, 5))); round_(long_, pick((0, 1, 2, 3, 4), (0, 2, 4), (0, 4)), None, 'hairB', B, lambda m: V(0, m[1] + .2, 0))
    if H.L == 2: return
    # its inside, seen below the ears and round the brow
    G = np.linspace(100, 260, pick(7, 4)); grid([[long_(a if a <= 180 else a - 360, q) * V(.85, 1, .84) for a in G] for q in pick((0, 2, 3), (0, 3))], lambda u, v: cell('strands', tri(u * 3), v), lambda m: V(0, m[1], 0) + V(m[0], 0, m[2]) * 3, dark=.25)
    if H.L == 0: bind(rig.only('Head')); E = [a for a in A if abs(a) <= 90]; grid([[cap(a, 1) for a in E], [cap(a, 1) * V(.86, 1, .86) + V(0, .12, 0) for a in E]], lambda u, v: cell('strands', tri(u * 5), .5), V(0, 14, 0), dark=.25)
    # the braid, round the back of the head, and its clasp: a small sun
    if braid_: plait()
    (front or locks)()
    ears()


def plait(low=11.35, clasp=True):
    bind(rig.only('Head')); k = pick(19, 7); C = []
    for a in np.linspace(70, 290, k): b = a if a <= 180 else a - 360; d = (180 - abs(b)) / 110; C.append((b, low + (12.2 - low) * d ** 1.3 - (.0 if d < .8 else (d - .8) * 1.5)))
    def braid(q): a = math.pi - abs(math.atan2(q[0], q[2])); a = min(a * .8, 1.4); return seen('hairB', V(math.copysign(2.5 * math.sin(a), q[0]), q[1], 0))
    rows = []
    for i, (a, y) in enumerate(C): w = ((.31 if i % 2 else .22) if H.L == 0 else .27) * (.3 if i in (0, k - 1) else 1); o = el(a, 1, .97, 0); c = el(a, 2.48, 2.4, y); rows.append([c + V(0, w, 0), c + o * w * .95 + V(0, w * .3, 0), c + o * w * .95 - V(0, w * .4, 0), c - V(0, w, 0)] if H.L == 0 else [c + V(0, w, 0), c + o * w, c - V(0, w, 0)])
    laid(rows, None, lambda m: V(m[0] * .9, m[1], m[2] * .9), False, 0, braid)
    if H.L == 0 and clasp: c = V(0, 11.2, -2.72); st = [c + V(math.sin(q) * r, math.cos(q) * r, .1) for q, r in ((math.pi * i / 8, (.66, .3, .44, .3)[i % 4]) for i in range(16))]; put([(st[i], st[(i + 1) % 16], c - V(0, 0, .16)) for i in range(16)], [(seen('hairB', st[i]), seen('hairB', st[(i + 1) % 16]), seen('hairB', c)) for i in range(16)], c + V(0, 0, 2), False)


def curl(P, W, name='strands'):
    rows = []
    for i, (p, w) in enumerate(zip(P, W)): d = P[min(i + 1, len(P) - 1)] - P[max(i - 1, 0)]; o = p - V(0, p[1], 0); o /= np.linalg.norm(o); t = np.cross(d, o); t /= np.linalg.norm(t); rows.append([p + t * w / 2, p + o * w * .3, p - t * w / 2, p - o * w * .12, p + t * w / 2] if H.L == 0 else [p + t * w / 2, p + o * w * .3, p - t * w / 2])
    grid(rows, lambda u, v: cell(name, .05 + .75 * tri(u * 2), .02 + .96 * v), lambda m: sum(P) / len(P) * 0 + min(P, key=lambda q: np.linalg.norm(q - m)), smooth=False)


def locks():
    # locks before the ears, over the armour, and curls beside the shoulders
    bind(follow)
    for s in (1, -1):
        M = lambda x, y, z: V(x * s, y, z); curl(pick([M(2.0, 11.3, 1.12), M(2.1, 10.3, 1.08), M(1.98, 9.5, 1.45), M(1.92, 8.8, 1.88), M(1.7, 8.1, 2.12), M(1.66, 7.5, 2.16), M(1.5, 7.05, 2.16), M(1.56, 6.75, 2.14)], [M(2.02, 11.3, 1.1), M(1.82, 9.0, 1.75), M(1.45, 7.0, 2.2)]), pick((.5, .62, .6, .56, .5, .4, .26, .03), (.75, .6, .05)))


def ears(sides=(1, -1)):
    if H.L == 0:
        bind(rig.only('Head'))
        for s in sides:
            c = V(1.98 * s, 10.42, .1); d = V(.7 * s, 0, -.3); e = [c + d * (.35 + .65 * math.cos(q)) + V(0, .54 * math.sin(q), 0) for q in np.linspace(-math.pi / 2 - .3, math.pi / 2 + .3, 8)]; m = c + d * .45 + V(.02 * s, 0, .1); f = lambda u, v: cell('face', u, v)
            put([(e[i], e[i + 1], m) for i in range(7)], [(f(.06, .42), f(.09, .42), f(.1, .66))] * 7, m - V(.5 * s, 0, 2), True, .04); put([(e[i], e[i + 1], c + d * .3 + V(0, 0, -.3)) for i in range(7)], [(f(.06, .42), f(.09, .42), f(.07, .5))] * 7, c + V(0, 0, 2), True, .14)


if __name__ == '__main__':
    if len(sys.argv) > 1: painted(sys.argv[1], sys.argv[2] if len(sys.argv) > 2 else 'paladin')
    H.OUT = OUT; H.save(flat.build((body, shoulders, cape, belt, head, hair)))
