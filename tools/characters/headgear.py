# Headgear and the quiver: models of their own that any hero can wear, on the Head or Chest bone of rig.py, with one small sheet for all of them. Levels near, raid, far.
#   python3 tools/characters/headgear.py [veil PICTURE] [hood PICTURE] [quiver PICTURE] [witch_hat PICTURE] [black_hood PICTURE] [green_hood PICTURE] [leaf_hood PICTURE] [white_hood PICTURE] [great_sword PICTURE] [hip_sword PICTURE] [back_sword PICTURE] [red_hood PICTURE] [turban PICTURE]     writes assets/characters/tiara.glb, veil.glb, hood.glb, quiver.glb, witch_hat.glb, black_hood.glb, skull_mask.glb, green_hood.glb, leaf_hood.glb, white_hood.glb, great_sword.glb, hip_sword.glb, back_sword.glb, red_hood.glb, face_cloth.glb, turban.glb, brown_cloth.glb and hip_quiver.glb; with the picture of the astrologer, the forest ranger, the second forest ranger, the hat, the second assassin (hood and mask) the archer the third forest ranger, the second cleric the third paladin the second pirate, a red wizard or a fire ranger also their patches in the sheet, headgear.png
import os, sys, math
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rig, paladin, flat, plate_hero as H
from thief import spread
from rig import V
from plate_hero import put, grid, bind, pick, cell
from flat import tri
OUT = os.path.dirname(os.path.abspath(__file__)) + '/../../assets/characters/'
H.N, H.NY = 1024, 1280; H.CELL = {'turbanF': (812, 1028, 210, 150), 'turbanB': (588, 1098, 218, 172), 'mouth': (812, 1182, 150, 92), 'redF': (0, 1028, 290, 242), 'redB': (294, 1028, 290, 242), 'plum': (588, 1028, 64, 64), 'scroll': (656, 1028, 150, 48), 'gold': (0, 0, 128, 32), 'border': (136, 0, 200, 48), 'veil': (0, 56, 248, 412), 'hoodF': (256, 56, 252, 216), 'hoodB': (256, 276, 252, 232), 'quiver': (336, 0, 176, 52), 'arrow': (0, 470, 176, 40), 'shaft': (184, 470, 64, 16), 'strap': (184, 490, 64, 20),
    'crown': (516, 0, 300, 220), 'brim': (516, 224, 240, 88), 'under': (516, 316, 240, 88), 'ribbon': (516, 408, 160, 40), 'star': (820, 0, 120, 124), 'cat': (820, 128, 128, 108), 'fur': (820, 240, 96, 72), 'ear': (920, 240, 48, 64),
    'blackF': (0, 516, 252, 216), 'blackB': (0, 736, 252, 232), 'mask': (256, 516, 300, 324), 'greenF': (560, 516, 252, 216), 'greenB': (560, 736, 252, 232), 'leafF': (816, 516, 204, 176), 'leafB': (816, 696, 204, 188), 'sprig': (764, 316, 192, 176), 'whiteF': (256, 844, 204, 176), 'whiteB': (816, 888, 204, 136), 'blue': (560, 972, 64, 48), 'blade': (516, 452, 240, 56), 'grip': (632, 972, 96, 32), 'gem': (736, 972, 32, 32), 'scabbard': (464, 848, 88, 28), 'gripblue': (464, 880, 88, 28), 'gripbrown': (464, 912, 88, 28), 'black': (464, 944, 88, 60), 'sand': (772, 972, 40, 32)}     # gold: across a stroke of metal


flat.FLAT = {**flat.FLAT, 'hoodF': ('f', (352, 192, 938, 712), (252, 216)), 'hoodB': ('b', (314, 192, 892, 736), (252, 232)),
    'blackF': ('f', (365, 190, 925, 712), (252, 216)), 'blackB': ('b', (323, 190, 883, 736), (252, 232)), 'mask': ('f', (455, 335, 835, 745), (300, 324)), 'greenF': ('f', (352, 200, 938, 712), (252, 216)), 'greenB': ('b', (310, 200, 896, 736), (252, 232)), 'leafF': ('f', (335, 160, 955, 712), (204, 176)), 'leafB': ('b', (293, 160, 913, 736), (204, 188)), 'sprig': ('f', (335, 285, 515, 450), (192, 176)), 'whiteF': ('f', (315, 190, 975, 740), (204, 176)), 'whiteB': ('b', (273, 190, 933, 740), (204, 136)), 'redF': ('f', (315, 190, 975, 740), (290, 242)), 'redB': ('b', (273, 190, 933, 740), (290, 242)), 'turbanF': ('f', (355, 185, 925, 545), (210, 150)), 'turbanB': ('b', (325, 185, 885, 610), (218, 172)), 'mouth': ('f', (478, 590, 814, 750), (150, 92))}
flat.INNER.update({'hoodB': (V(0, 11.8, 0), V(.88, .95, 1)), 'blackF': (V(0, 11.8, 0), V(.95, .97, 1)), 'blackB': (V(0, 11.8, 0), V(.88, .95, 1)), 'greenF': (V(0, 11.8, 0), V(.95, .95, 1)), 'greenB': (V(0, 11.8, 0), V(.88, .94, 1)), 'leafF': (V(0, 11.8, 0), V(1, .99, 1)), 'leafB': (V(0, 11.8, 0), V(.95, .97, 1)), 'whiteF': (V(0, 11.8, 0), V(.97, .97, 1)), 'whiteB': (V(0, 11.8, 0), V(.93, .96, 1)), 'redF': (V(0, 11.8, 0), V(.97, .97, 1)), 'redB': (V(0, 11.8, 0), V(.9, .96, 1)), 'turbanF': (V(0, 12.4, 0), V(.9, .9, 1)), 'turbanB': (V(0, 12.4, 0), V(.88, .9, 1))})     # keeps off its light rim


def painted(what, path):
    from PIL import Image, ImageDraw, ImageFilter
    rs = np.random.RandomState(4); a = np.zeros((32, 128, 3)); v = np.linspace(-1, 1, 32)[:, None, None]; a[:32] = np.array([238, 200, 116]) - np.array([74, 82, 78]) * np.abs(v) ** 1.5 + 14 * (np.array(Image.fromarray((rs.rand(1, 12) * 255).astype('uint8')).resize((128, 1), Image.BICUBIC)).astype(float) / 255 - .5)[:, :, None]
    pic = flat.pictures(path); s = Image.new('RGB', (H.N, H.NY), (90, 90, 96)); os.path.exists(OUT + 'headgear.png') and s.paste(Image.open(OUT + 'headgear.png').convert('RGB'), (0, 0)); s.paste(Image.fromarray(np.clip(a, 0, 255).astype('uint8')), (0, 0))
    if what in ('black_hood', 'green_hood'):
        for k in (what.split('_')[0] + 'F', what.split('_')[0] + 'B'): p, b, wh = flat.FLAT[k]; c = Image.fromarray(pic[p][1]).crop(b); s.paste((c if p == 'f' else c.transpose(Image.FLIP_LEFT_RIGHT)).resize(wh, Image.LANCZOS), H.CELL[k][:2])
        if what == 'green_hood': s.save(OUT + 'headgear.png'); return
        h = [(645, 344), (560, 388), (504, 432), (486, 480), (474, 550), (488, 588), (506, 640), (526, 684), (560, 712), (600, 730), (645, 733)]; f = Image.new('L', (1248, 1664)); ImageDraw.Draw(f).polygon(h + [(1290 - x, y) for x, y in h[::-1]], fill=255); _, b, wh = flat.FLAT['mask']     # the mask without its signs, spread over its rim
        s.paste(Image.fromarray(spread(flat.plain(pic['f'][0], [[(560, 376), (596, 376), (602, 452), (572, 452)], [(626, 362), (664, 362), (664, 484), (626, 484)], [(696, 382), (722, 382), (718, 450), (690, 450)]]), f.filter(ImageFilter.MinFilter(5)), b)).crop(b).resize(wh, Image.LANCZOS), H.CELL['mask'][:2]); s.save(OUT + 'headgear.png'); return
    if what == 'white_hood':
        h = [(848, 236), (945, 284), (1045, 342), (1122, 405), (1172, 490), (1214, 575), (1254, 655), (1292, 750), (1262, 815), (1130, 900), (848, 940)]; h = [(120 + x / 1.6, 180 + y / 1.6) for x, y in h]; f = Image.new('L', (1248, 1664), 255); ImageDraw.Draw(f).polygon(h + [(1290 - x, y) for x, y in h[::-1]], fill=0)     # the opening, filled from its edge
        for k in ('whiteF', 'whiteB'): p, b, wh = flat.FLAT[k]; c = Image.fromarray(spread(pic[p][1], f, b) if p == 'f' else pic[p][1]).crop(b); s.paste((c if p == 'f' else c.transpose(Image.FLIP_LEFT_RIGHT)).resize(wh, Image.LANCZOS), H.CELL[k][:2])
        n = np.array(Image.fromarray((rs.rand(6, 7) * 255).astype('uint8')).resize((64, 48), Image.BICUBIC)).astype(float)[:, :, None] / 255 - .5; s.paste(Image.fromarray(np.clip(np.array((126, 160, 182)) * (1 + .3 * n), 0, 255).astype('uint8')), H.CELL['blue'][:2]); s.save(OUT + 'headgear.png'); return
    if what == 'red_hood':
        h = [(645, 270), (588, 284), (515, 326), (448, 374), (412, 416), (386, 478), (356, 558), (332, 620), (326, 652), (352, 706), (420, 762), (645, 770)]; f = Image.new('L', (1248, 1664), 255); ImageDraw.Draw(f).polygon(h + [(1290 - x, y) for x, y in h[::-1]], fill=0)     # the opening and its border, filled from the edge
        s.paste(flat.straight(pic, {'scroll': ('f', ((694, 290), (842, 388), (814, 430), (672, 338)), (150, 48))})['scroll'], H.CELL['scroll'][:2])
        for k in ('redF', 'redB'): p, b, wh = flat.FLAT[k]; c = Image.fromarray(spread(pic[p][1], f, b) if p == 'f' else pic[p][1]).crop(b); s.paste((c if p == 'f' else c.transpose(Image.FLIP_LEFT_RIGHT)).resize(wh, Image.LANCZOS), H.CELL[k][:2])
        n = np.array(Image.fromarray((rs.rand(8, 8) * 255).astype('uint8')).resize((64, 64), Image.BICUBIC)).astype(float)[:, :, None] / 255 - .5; s.paste(Image.fromarray(np.clip(np.array((70, 62, 68)) * (1 + .35 * n), 0, 255).astype('uint8')), H.CELL['plum'][:2]); s.save(OUT + 'headgear.png'); return
    if what == 'turban':     # and the cloth over mouth and chin
        L = {'turbanF': [(374, 460), (384, 389), (410, 349), (426, 310), (485, 265), (537, 219), (602, 206), (651, 201), (707, 209), (746, 229), (772, 231), (811, 268), (853, 284), (866, 320), (891, 353), (891, 388), (907, 414), (899, 450), (907, 476), (883, 525), (804, 474), (749, 430), (690, 419), (602, 420), (547, 432), (472, 476), (405, 535), (390, 506)], 'turbanB': [(343, 414), (356, 353), (381, 320), (400, 274), (430, 268), (498, 229), (544, 206), (586, 201), (707, 219), (746, 235), (772, 265), (824, 310), (834, 346), (864, 388), (857, 421), (871, 457), (860, 506), (844, 532), (772, 568), (694, 591), (602, 596), (511, 592), (439, 568), (358, 526), (342, 493), (348, 454)], 'mouth': [(480, 624), (602, 597), (654, 592), (726, 603), (812, 624), (804, 672), (746, 721), (655, 742), (544, 714), (491, 672)]}
        for k, h in L.items(): p, b, wh = flat.FLAT[k]; f = Image.new('L', (1248, 1664)); ImageDraw.Draw(f).polygon(h, fill=255); c = Image.fromarray(spread(pic[p][0], f.filter(ImageFilter.MinFilter(9)), b)).crop(b); s.paste(c.resize(wh, Image.LANCZOS), H.CELL[k][:2])
        s.save(OUT + 'headgear.png'); return
    if what == 'leaf_hood':     # the leaves at its edge and the arrows are not part of the cloth
        for k in ('leafF', 'leafB'):
            p, b, wh = flat.FLAT[k]; c = pic[p][1].copy(); m = flat.MID[p]
            if p == 'f': h = [(848, 148), (940, 190), (1045, 246), (1122, 310), (1166, 400), (1206, 490), (1242, 590), (1272, 670), (1240, 752), (1130, 815), (848, 880)]; h = [(120 + x / 1.6, 180 + y / 1.6) for x, y in h]; f = Image.new('L', (1248, 1664), 255); ImageDraw.Draw(f).polygon(h + [(2 * m - x, y) for x, y in h[::-1]], fill=0)     # the opening, filled from its edge below
            if p == 'f': c[280:460, 335:520] = c[280:460, 2 * m - 520:2 * m - 335][:, ::-1]; c[:, 43:500] = c[:, 2 * m - 499:2 * m - 42][:, ::-1]; c = np.array(spread(c, f, b))
            else: h = Image.new('L', (1248, 1664)); d = ImageDraw.Draw(h); d.rectangle((715, 490, 1247, 900), fill=255); d.rectangle((815, 270, 1247, 500), fill=255); h = np.array(h.filter(ImageFilter.GaussianBlur(14))).astype(float)[:, 43:, None] / 255; o = np.pad(c[:, ::-1], ((0, 0), (1248, 1248), (0, 0)), 'edge'); i = 2 * 1248 - 1 - (2 * m - np.arange(43, 1248)); c = c.astype(float); c[:, 43:] = c[:, 43:] * (1 - h) + o[:, i] * h; c = c.astype('uint8')
            c = Image.fromarray(c).crop(b); s.paste((c if p == 'f' else c.transpose(Image.FLIP_LEFT_RIGHT)).resize(wh, Image.LANCZOS), H.CELL[k][:2])
        _, b, wh = flat.FLAT['sprig']; s.paste(Image.fromarray(pic['f'][0]).crop(b).resize(wh, Image.LANCZOS), H.CELL['sprig'][:2]); s.save(OUT + 'headgear.png'); return
    if what == 'witch_hat':
        c = np.array(pic['b'][1]); c = Image.fromarray(c); s.paste(c.crop((1455 - 1248, 415, 2110 - 1248, 895)).resize((300, 220), Image.LANCZOS), H.CELL['crown'][:2])
        q = {'brim': ('b', ((452, 1000), (832, 990), (950, 1108), (452, 1182)), (240, 88)), 'under': ('f', ((560, 985), (860, 975), (860, 1145), (560, 1165)), (240, 88)), 'ribbon': ('b', ((452, 902), (752, 902), (752, 962), (452, 962)), (160, 40)), 'star': ('f', ((335, 712), (537, 712), (537, 926), (335, 926)), (120, 124)),
             'cat': ('f', ((722, 730), (906, 730), (906, 880), (722, 880)), (128, 108)), 'fur': ('f', ((925, 802), (985, 808), (985, 834), (925, 834)), (96, 72)), 'ear': ('f', ((838, 690), (900, 690), (900, 775), (838, 775)), (48, 64))}
        for k, c in flat.straight(pic, q).items(): s.paste(c, H.CELL[k][:2])
        s.save(OUT + 'headgear.png'); return
    if what == 'quiver':
        q = {'quiver': ('b', ((414, 662), (634, 1034), (548, 1092), (312, 728)), (176, 52)), 'arrow': ('f', ((973, 562), (944, 637), (931, 626), (953, 562)), (176, 40)), 'shaft': ('b', ((300, 652), (306, 648), (330, 690), (323, 694)), (64, 16)), 'strap': ('b', ((600, 906), (690, 836), (702, 852), (612, 926)), (64, 20))}
        for k, c in flat.straight(pic, q).items():
            if k == 'arrow': c = np.array(c); m = c.min(2) > 205; c[m] = np.median(c[~m], 0); c = Image.fromarray(c).filter(ImageFilter.GaussianBlur(1))     # without the paper beside it
            s.paste(c, H.CELL[k][:2])
        s.save(OUT + 'headgear.png'); return
    if what == 'great_sword':
        q = {'blade': ('b', ((757, 701), (287, 1411), (373, 1469), (843, 759)), (240, 56)), 'grip': ('b', ((960, 478), (852, 630), (880, 650), (988, 496)), (96, 32)), 'gem': ('b', ((830, 668), (848, 688), (834, 706), (816, 690)), (32, 32))}
        for k, c in flat.straight(pic, q).items(): s.paste(c, H.CELL[k][:2])
        s.save(OUT + 'headgear.png'); return
    if what in ('hip_sword', 'back_sword'):
        q = {'scabbard': ('f', ((372, 1190), (258, 1428), (296, 1446), (416, 1208)), (88, 28)), 'gripblue': ('f', ((488, 1002), (436, 1100), (456, 1112), (509, 1010)), (88, 28))} if what == 'hip_sword' else {'gripbrown': ('b', ((945, 562), (855, 672), (884, 694), (978, 588)), (88, 28)), 'sand': ('b', ((1000, 630), (1016, 630), (1018, 700), (1002, 700)), (40, 32))}
        for k, c in flat.straight(pic, q).items(): s.paste(c, H.CELL[k][:2])
        if what == 'back_sword': s.paste(flat.straight(pic, {'black': ('f', ((500, 664), (790, 664), (760, 724), (540, 724)), (88, 60))})['black'], H.CELL['black'][:2])     # his face cloth
        s.save(OUT + 'headgear.png'); return
    if what == 'hood':
        for k in ('hoodF', 'hoodB'): p, b, wh = flat.FLAT[k]; c = Image.fromarray(pic[p][1]).crop(b); s.paste((c if p == 'f' else c.transpose(Image.FLIP_LEFT_RIGHT))     # so that the light of both meets at the sides
               .resize(wh, Image.LANCZOS), H.CELL[k][:2])
        s.save(OUT + 'headgear.png'); return
    a = pic['b'][1]; q = Image.fromarray(a[770:900, 560:680]); m = Image.fromarray(np.where(np.array(q).min(2) > 188, 255, 0).astype('uint8')).filter(ImageFilter.MaxFilter(13)).filter(ImageFilter.GaussianBlur(3)); a[770:900, 560:680] = np.array(Image.composite(q.filter(ImageFilter.MedianFilter(41)), q, m))     # without the bare spots of the paper
    s.paste(flat.straight(pic, {'b': ('b', ((429, 606), (423, 796), (467, 796), (469, 606)), (200, 48))})['b'], (136, 0)); s.paste(Image.fromarray(pic['b'][1]).crop((395, 215, 811, 905)).resize((248, 412), Image.LANCZOS), (0, 56)); s.save(OUT + 'headgear.png')


# ---------------------------------------------------------------- tiara: strokes as in the owner's picture, right half; dots from the middle, height above the ground in dots
BASE = [(0, 1287), (28, 1292), (60, 1296), (95, 1293), (125, 1281), (150, 1268), (178, 1240)]
STROKES = [
    (BASE, (10, 8, 7, 7, 7, 7, 3)), ([(0, 1294), (28, 1318), (46, 1326), (84, 1329)], (7, 7, 6, 7)), ([(84, 1329), (100, 1306), (118, 1297), (136, 1297)], (7, 6, 6, 7)), ([(136, 1297), (148, 1276), (161, 1267)], (6, 6, 6)),
    ([(28, 1318), (13, 1332), (3, 1352)], (7, 7, 8)), ([(41, 1324), (40, 1339)], (6, 9)), ([(83, 1327), (89, 1351)], (9, 3)), ([(136, 1297), (138, 1313)], (6, 9)), ([(161, 1266), (166, 1277)], (5, 8)),
    ([(0, 1397), (12, 1367), (0, 1348)], (4, 7, 6)), ([(5, 1350), (14, 1360), (25, 1356), (24, 1345)], (6, 7, 8, 6)), ([(62, 1296), (59, 1314), (72, 1310)], (6, 6, 4)), ([(100, 1306), (89, 1295)], (5, 5)), ([(136, 1297), (124, 1282)], (5, 5)),
]
def stand(x, y):
    """A dot of the picture, on the hair, leaning back a little: as far out as the hair at the foot of the tiara."""
    b = float(np.interp(abs(x), *zip(*BASE))) / flat.DOT - .06; k = math.sqrt(1 - ((b - 11.9) / 2.4) ** 2); x /= flat.DOT; return V(x, y / flat.DOT, 2.42 * k * math.sqrt(max(0, 1 - (x / (2.5 * k)) ** 2)) + .1 - .32 * max(0, y / flat.DOT - b - .06))


def tiara():
    H.part('Tiara'); bind(rig.only('Head')); T, U, back = [], [], []; c = lambda v: cell('gold', .5, v)
    for s in (1, -1):
        if H.L:     # from afar: a band with points
            P = [stand(s * x, y) for x, y in ((0, 1284), (60, 1292), (125, 1278), (166, 1254))][::pick(1, 1, 3)]; Q = [stand(s * x, y) for x, y in ((0, 1306), (60, 1312), (125, 1294), (166, 1254))][::pick(1, 1, 3)]
            for i in range(len(P) - 1):
                T.append((P[i], P[i + 1], Q[i])); U.append((c(.2), c(.2), c(.6)))
                if i < len(P) - 2: T.append((P[i + 1], Q[i + 1], Q[i])); U.append((c(.2), c(.6), c(.6)))
            for x, w, y, y1 in ((0, 17, 1300, 1397), (86, 12, 1300, 1350), (138, 9, 1282, 1313))[:pick(3, 3, 1)]: T.append((stand(s * max(x - w, 0), y), stand(s * (x + w), y), stand(s * x, y1))); U.append((c(.3), c(.8), c(.5)))
            continue
        for line, wide in STROKES:     # every stroke has a ridge
            q = [np.array(p, float) for p in line]; rows = []
            for i, p in enumerate(q):
                d = q[min(i + 1, len(q) - 1)] - q[max(i - 1, 0)]; o = np.array([-d[1], d[0]]) / np.linalg.norm(d) * wide[i] * .74; m = stand(s * p[0], p[1]); up = m - V(0, m[1], 0); rows.append([stand(s * (p[0] + o[0]), p[1] + o[1]), m + up / np.linalg.norm(up) * .08, stand(s * (p[0] - o[0]), p[1] - o[1])])
            for A, B in zip(rows, rows[1:]):
                for j, (v0, v1) in enumerate(((0, .5), (.5, 1))): T += [(A[j], A[j + 1], B[j + 1]), (A[j], B[j + 1], B[j])]; U += [(c(v0), c(v1), c(v1)), (c(v0), c(v1), c(v0))]
                back += [(A[0], A[2], B[2]), (A[0], B[2], B[0])]
    put(T, U, lambda m: V(m[0] * .5, m[1], m[2] * .5), False)
    if back: put(back, [(c(.3), c(.7), c(.7)), (c(.3), c(.7), c(.3))] * (len(back) // 2), lambda m: V(m[0] * 1.5, m[1], m[2] * 1.5), False, .1)


# ---------------------------------------------------------------- veil: over the crown, open at the face, down the back. Rows from the brow to the hem, each from the middle to his left edge
VEIL = np.array([
    [(0, 13.62, 1.95), (1.02, 13.36, 1.93), (2.02, 12.55, 1.55), (2.72, 11.3, .4), (3.0, 9.75, -.15)],
    [(0, 14.52, .6), (1.15, 14.2, .5), (2.1, 13.5, .35), (2.78, 11.75, -.25), (2.98, 9.65, -.65)],
    [(0, 14.35, -1.1), (1.15, 14.0, -1.15), (2.12, 13.05, -1.12), (2.74, 11.3, -1.05), (2.84, 9.6, -1.35)],
    [(0, 12.95, -2.5), (1.1, 12.75, -2.38), (2.02, 12.0, -1.98), (2.5, 10.7, -1.8), (2.5, 9.2, -2.05)],
    [(0, 10.7, -2.82), (1.05, 10.55, -2.76), (1.72, 10.15, -2.6), (2.08, 9.4, -2.55), (2.14, 8.55, -2.6)],
    [(0, 8.7, -2.98), (1.0, 8.6, -2.98), (1.55, 8.4, -2.95), (1.84, 8.05, -2.93), (1.93, 7.7, -2.92)],
    [(0, 6.72, -3.12), (1.0, 6.85, -3.08), (1.5, 6.95, -3.05), (1.76, 7.05, -3.03), (1.88, 7.1, -3.02)]], float)


def curve(P, t):
    """A smooth line through the points P, t 0..1."""
    n = len(P) - 1; t = min(max(t, 0), 1) * n; i = min(int(t), n - 1); f = t - i; g = lambda k: P[k] if 0 <= k <= n else (2 * P[0] - P[1] if k < 0 else 2 * P[n] - P[n - 1]); a, b, c, d = g(i - 1), g(i), g(i + 1), g(i + 2); return .5 * (2 * b + (c - a) * f + (2 * a - 5 * b + 4 * c - d) * f * f + (3 * b - a - 3 * c + d) * f ** 3)


def veil():
    H.part('Veil'); bind(lambda q: paladin.follow(q) if q[1] < 9.7 else {'Head': 1.0}); W = .4
    def at(u, v, d=0.0):
        a = abs(u); q = curve([curve(r, a) for r in VEIL], v); q = q * V(math.copysign(1, u) if u else 0, 1, 1); k = max(0, v - .5) * 2
        if H.L == 0: q = q + V(0, .1 * k * math.cos(u * 9), -.09 * k * math.cos(u * 11))
        q = V(0, 11.5, 0) + (q - V(0, 11.5, 0)) * pick(1, 1.08, 1.1)     # with fewer corners it stands off, so that the hair stays under it
        return q * V(1 - d / 2.7, 1, 1 - d / 2.7) - V(0, d * .7 * max(0, 1 - 2 * v), 0)
    line = lambda f: sum(np.linalg.norm(f((i + 1) / 24) - f(i / 24)) for i in range(24)); U = np.linspace(0, 1, pick(7, 4, 3)); Vs = np.linspace(0, 1, pick(9, 5, 4))
    ub = lambda v: 1 - W / line(lambda t: at(t, v)); vb = lambda u: W / line(lambda t: at(u, t))
    for s in (1, -1):
        def grid_(us, vs, uv, d=0.0, dark=0.0): P = [[at(s * u(v) if callable(u) else s * u, v, d) for u in us] for v in vs]; grid(P, uv, lambda m: V(0, min(m[1], 12), 0) if not d else m * V(3, 1, 3), dark=dark)
        # the middle
        lo, hi = vb(.5), 1 - vb(.5) * 1.05; half = lambda v: float(np.interp(v, (0, .12, .3, .5, 1), (.3, .6, .78, .66, .6)))
        grid_([(lambda v, k=k: k * ub(v)) for k in U], [lo + (hi - lo) * v for v in Vs], lambda u, v: cell('veil', .5 - s * .5 * u * half(v), .02 + .95 * v))
        if H.L == 2: continue
        # the border: along the face, down the edge, along the hem
        along = lambda i, n: tri(i * n * .5)
        n = len(U) - 1; grid_(U, (0, lo), lambda u, v: cell('border', along(u, n), v)); grid_(U, (1, hi), lambda u, v: cell('border', along(u, n // 2), v))
        e = [lo + (hi - lo) * v for v in Vs[::2]] if H.L == 0 else (lo, hi); grid_((lambda v: 1, ub), e, lambda u, v: cell('border', along(v, 2), u))
        if H.L == 0: grid_((.45, .7, 1), np.linspace(0, 1, 7), lambda u, v: cell('veil', .5 - s * (.2 + .2 * u), .3 + .5 * v), .2, .3)     # its inside


# ---------------------------------------------------------------- hood: pointed, open at the face, with a tip behind; it ends in a cowl
EDGE = ((0, 12, 26, 38, 47, 54, 60, 68, 180), (12.62, 12.5, 12.05, 11.6, 11.1, 10.4, 9.75, 9.15, 9.15))     # where it ends, from the brow to the shoulders
WIDE = ((9.15, 9.6, 10.2, 11.4, 12.45, 13.5, 13.95, 14.35, 14.62), (2.45, 2.72, 2.9, 2.68, 2.46, 2.05, 1.55, .8, .001))
def hooded(a, f, edge=EDGE, wide=WIDE, tip=1.15):
    """a: angle, 0 in front; f: 0 the edge, 1 the point"""
    yb = float(np.interp(abs(a), *edge)); y = yb + (wide[0][-1] - yb) * f; r = float(np.interp(y, *wide)); q = flat.el(a, r, r * (1.03 if abs(a) < 90 else .95), y); t = tip * math.exp(-((180 - abs(a)) / 20) ** 2 - ((y - 12.75) / .55) ** 2); return q - V(0, .1 * t, t)


def hood(line=EDGE, front='hoodF', back='hoodB', wide=WIDE, inside=None, tip=1.15):
    hooded_ = lambda a, f: hooded(a, f, line, wide, tip); H.part('Hood'); bind(rig.only('Head')); A = pick([-180, -156, -132, -108, -84, -68, -60, -54, -47, -38, -26, -12, 0, 12, 26, 38, 47, 54, 60, 68, 84, 108, 132, 156, 180], [-180, -145, -105, -68, -54, -38, 0, 38, 54, 68, 105, 145, 180], [-180, -110, -62, -38, 0, 38, 62, 110, 180]); mid = lambda m: V(0, min(m[1], 12.5) - .3, 0)
    flat.round_(hooded_, pick((1, .9, .8, .66, .45, .2, 0), (1, .82, .66, .3, 0), (1, .75, 0)), front, back, A, mid)
    if H.L == 2: return
    E = [a for a in A if abs(a) <= 68]; edge = [hooded_(a, 0) for a in E]; turn = lambda k, y: [p * V(k, 1, k) + V(0, y, 0) for p in edge]     # the turned edge and the inside round the face
    grid([edge, turn(.93, -.05)], lambda u, v: cell(front, .3 + .4 * tri(u * 4), .12), V(0, 13.5, 0), dark=.1)
    if H.L == 0: grid([turn(.93, -.05), turn(.84, .35)], lambda u, v: cell(inside or back, .3 + .4 * tri(u * 4), .85 if not inside else v), lambda m: m * V(2, 1, 2), dark=.35)


# ---------------------------------------------------------------- the black hood: the same, wider open; and the mask of a skull under it
BLACK = ((0, 12, 26, 38, 45, 49, 52, 60, 68, 180), (13.05, 12.95, 12.62, 12.2, 11.2, 10.3, 9.6, 9.2, 9.12, 9.12))
def black_hood(): hood(BLACK, 'blackF', 'blackB')


def green_hood():
    hood(EDGE, 'greenF', 'greenB')
    if H.L: return
    P = [((x - 645) / 95.68, (1591 - y) / 95.68) for x, y in ((645, 298), (666, 350), (654, 360), (662, 376), (645, 393), (628, 376), (636, 360), (624, 350))]; z = lambda y: float(np.interp(y, (12.5, 13.5), (2.62, 2.2))); c = V(0, 13.0, z(13.0) + .16); k = [V(x, y, z(y)) for x, y in P]; u = [flat.seen('greenF', V(x, y, 0)) for x, y in P]     # the arrowhead
    put([(k[i], k[(i + 1) % 8], c) for i in range(8)], [(u[i], u[(i + 1) % 8], flat.seen('greenF', V(0, 13.0, 0))) for i in range(8)], c - V(0, 0, 2), False); grid([k + k[:1], [p - V(0, 0, .2) for p in k + k[:1]]], lambda u, v: cell('mask', .5, .4), c - V(0, 0, .2), smooth=False, dark=.3)


LEAF = ((0, 12, 26, 38, 47, 54, 60, 68, 180), (13.72, 13.62, 13.3, 12.85, 12.35, 11.7, 10.6, 9.25, 9.15))
LEAVES = [((485, 335), (435, 260), (454, 175), (497, 255)), ((505, 300), (512, 235), (553, 188), (556, 240)), ((520, 320), (540, 250), (595, 215), (580, 275)), ((510, 345), (560, 305), (625, 330), (570, 358)), ((485, 345), (415, 278), (352, 282), (395, 345)), ((480, 350), (405, 355), (352, 418), (430, 415)), ((488, 350), (468, 355), (458, 415), (505, 385))]     # foot, side, tip, side; on a cut that starts at 120, 180 and is enlarged 1.6 times
def leaf_hood():
    """Wide open in front, with a sprig of leaves at the right of its edge."""
    hood(LEAF, 'leafF', 'leafB', ((9.15, 9.6, 10.2, 11.4, 12.45, 13.5, 14.1, 14.6, 14.95), (2.5, 2.95, 3.12, 3.0, 2.78, 2.28, 1.65, .85, .001)))
    if H.L == 2: return
    n = V(-.62, .2, .76); n /= np.linalg.norm(n); u = V(.77, 0, .63); u /= np.linalg.norm(u); v = np.cross(n, u); c = V(-1.95, 12.55, 1.95); T, U = [], []
    for k in LEAVES if H.L == 0 else LEAVES[:1] + LEAVES[3:6]:
        q = [c + (u * (x - 490) + v * (345 - y)) / 1.6 / flat.DOT * .95 + n * h for (x, y), h in zip(k, (.1, .1, .3, .1))]; w = [cell('sprig', (120 + x / 1.6 - 335) / 180, (180 + y / 1.6 - 285) / 165) for x, y in k]; T += [(q[0], q[1], q[2]), (q[0], q[2], q[3])]; U += [(w[0], w[1], w[2]), (w[0], w[2], w[3])]
    put(T, U, c - n * 3, False)
    if H.L == 0: put([[p - n * .05 for p in t] for t in T], U, c + n * 3, False, .25)


def white_hood(): hood(((0, 12, 26, 38, 47, 54, 60, 68, 180), (13.42, 13.32, 13.02, 12.62, 12.1, 11.4, 10.4, 9.25, 9.15)), 'whiteF', 'whiteB', ((9.15, 9.6, 10.2, 11.4, 12.45, 13.3, 13.9, 14.35, 14.65), (2.5, 2.98, 3.2, 3.04, 2.76, 2.28, 1.65, .9, .001)), 'blue', .45)     # white with a drawn border, blue inside

def red_hood():
    line, wide = ((0, 12, 26, 38, 47, 54, 60, 68, 180), (13.25, 13.12, 12.78, 12.4, 11.95, 11.3, 10.4, 9.3, 9.2)), ((9.2, 9.6, 10.2, 11.4, 12.45, 13.3, 13.9, 14.35, 14.68), (2.5, 2.98, 3.22, 3.02, 2.7, 2.22, 1.62, .9, .001)); hood(line, 'redF', 'redB', wide, 'plum', 1.05)     # the red wizard's, with a border of golden scrolls
    E = pick((-68, -60, -54, -47, -38, -26, -12, 0, 12, 26, 38, 47, 54, 60, 68), (-68, -54, -38, 0, 38, 54, 68), (-62, -38, 0, 38, 62)); Q = [np.array((a / 19, float(np.interp(abs(a), *line)))) for a in E]; R = [[], []]
    for i, q in enumerate(Q):
        t = Q[min(i + 1, len(Q) - 1)] - Q[max(i - 1, 0)]; n = np.array((-t[1], t[0])) / np.linalg.norm(t)
        for r, k in zip(R, (-.03, .46)): a, y = q + n * k; a *= 19; yb = float(np.interp(abs(a), *line)); r.append(hooded(a, (y - yb) / (wide[0][-1] - yb), line, wide, 1.05) * V(1.02, 1, 1.02) + V(0, .02, .03))
    grid(R[::-1], lambda u, v: cell('scroll', tri(u * 4), .03 + .94 * v), lambda m: V(0, min(m[1], 12.5) - .3, 0))


SIDE = ((8.93, 9.2, 9.6, 10.15, 10.5, 10.9, 11.4, 12.1, 12.5, 13.05), (.52, 1.0, 1.28, 1.48, 1.68, 1.8, 1.76, 1.72, 1.6, 1.2)); DEEP = ((8.93, 9.3, 9.9, 10.4, 10.85, 11.2, 11.6, 12.4, 13.05), (2.1, 2.28, 2.36, 2.34, 2.3, 2.26, 2.34, 2.32, 2.12))     # half its width, how far it stands out in the middle
BUMP = ((.85, 11.72, .5, .2, .12), (.82, 11.22, .42, .22, -.17), (0, 11.0, .2, .4, .12), (1.3, 10.75, .35, .2, .1), (0, 10.33, .2, .2, -.1), (1.22, 10.05, .3, .35, -.17))     # brows, eyes, bridge, cheekbones, nose, hollow cheeks: where, how wide and high, how deep
def skull_mask():
    H.part('Mask'); bind(rig.only('Head')); W = pick((-1, -.74, -.47, -.22, 0, .22, .47, .74, 1), (-1, -.5, 0, .5, 1), (-1, 0, 1)); Y = pick((13.05, 12.4, 11.78, 11.5, 11.2, 10.8, 10.35, 9.9, 9.3, 8.93), (13.05, 11.7, 11.2, 10.4, 8.95), (13.05, 11.0, 8.95))
    def point(w, y): x = w * float(np.interp(y, *SIDE)); return V(x, y, float(np.interp(y, *DEEP)) * math.sqrt(1 - (x / 2.4) ** 2) + sum(d * math.exp(-((abs(x) - c) / a) ** 2 - ((y - e) / b) ** 2) for c, e, a, b, d in BUMP))
    R = [[point(w, y) for w in W] for y in Y]; flat.laid(R, 'mask', V(0, 11, -1))
    near_ = lambda y: (float(np.interp(y, (10.6, 12.4), (2.2, 1.7))), float(np.interp(y, (10.6, 12.4), (2.14, 1.7))), y)     # inside the hood
    for s, j in ((-1, 0), (1, -1)): grid([[r[j] * V(.99, 1, 1) - V(0, 0, .05), flat.el(s * 80, *near_(r[j][1])), flat.el(s * 104, *near_(r[j][1]))] for r in (R[2:9:2] + [R[9]] if H.L == 0 else R[1:])], lambda u, v: cell('blackB', .3 + .3 * u, .3 + .5 * v), lambda m: V(0, m[1], -.3), dark=.3)     # the black cloth it is sewn on
    if H.L: return
    rim = [r[0] for r in R] + R[-1][1:-1] + [r[-1] for r in R[::-1]]; grid([rim, [p * V(.97, 1, .97) - V(0, 0, .3) for p in rim]], lambda u, v: cell('mask', .14 + .03 * v, .3 + .2 * tri(u * 6)), V(0, 11, 0), dark=.25)


# ---------------------------------------------------------------- quiver: across the back, over a cape, with arrows at his left shoulder and a strap to the right one
def quiver(a=V(2.5, 9.35, -2.95), b=V(.15, 5.45, -3.12), size=1.0, hold=rig.only('Chest'), strap=True):
    """a: its mouth, b: its foot."""
    H.part('Quiver'); bind(hold); d = (b - a) / np.linalg.norm(b - a); x = np.cross(d, V(0, 0, 1)); x /= np.linalg.norm(x); z = np.cross(x, d); z *= -np.sign(z[2]); n = pick(10, 6, 4); long = np.linalg.norm(b - a)
    side = lambda q: .5 + .47 * float(np.clip(q @ x_, -1, 1)); x_ = x if x[0] < 0 else -x     # the picture lies on it from behind
    R = lambda t, r: [a + d * long * t + (x * math.cos(q) + z * math.sin(q)) * r * size for q in np.linspace(0, 2 * math.pi, n + 1)]
    def shell(rows, dark=0.0, out=True):
        P = [R(t, r) for t, r in rows]; T, U = [], []; uv = lambda p, i: cell('quiver', min(max(rows[i][0], .01), .99), .5 - .47 * float(np.clip((p - a) @ x_ / (.72 * size), -1, 1)))
        for i in range(len(P) - 1):
            for j in range(n): c = [(i, j), (i, j + 1), (i + 1, j + 1), (i + 1, j)]; q = [P[k][l] for k, l in c]; w = [uv(p, k) for p, (k, _) in zip(q, c)]; T += [(q[0], q[1], q[2]), (q[0], q[2], q[3])]; U += [(w[0], w[1], w[2]), (w[0], w[2], w[3])]
        ax = lambda m: a + d * ((m - a) @ d); put(T, U, ax if out else (lambda m: 2 * m - ax(m)), True, dark)
    shell(pick([(0, .7), (.1, .74), (.12, .68), (.86, .62), (.88, .68), (1, .64)], [(0, .72), (1, .62)], [(0, .72), (1, .62)])); shell([(1, pick(.64, .62, .62)), (1.02, .001)], .15)
    if H.L == 0: shell([(0, .7), (.0, .58), (.14, .56)], .4, False); shell([(.14, .57), (.13, .001)], .6)
    # arrows: a shaft and its feathers
    A = [(-.3, .1, -.05, 1.75), (.02, .3, .12, 2.1), (.3, .05, .1, 1.95), (-.05, -.25, -.12, 1.6), (.28, -.28, .22, 1.5)] if H.L == 0 else [(-.2, .1, -.05, 1.8), (.22, 0, .15, 1.9)][:pick(5, 2, 1)]
    for u, v, lean, up in [[k * size for k in q] for q in A]:
        p = a + x * u + z * v + d * .3; t = a + x * (u + lean) + z * v * 1.3 - d * up
        if H.L == 0: H.tube([p, t], [.055 * size ** .5] * 2, 4, 'shaft', 1, True)
        e = (p - t) / np.linalg.norm(t - p); H.tube([t, t + e * .8 * size, t + e * 1.05 * size], [k * size for k in ((.27, .25, .05) if H.L == 0 else (.34, .3, .05))], 4, 'arrow', .4, True, 2)     # feathers
    if H.L < 2 and strap:     # its strap, up to his right shoulder
        S = [V(.95, 6.6, -2.55), V(-.1, 7.35, -2.62), V(-1.2, 8.15, -2.56), V(-1.95, 8.75, -2.1)][::pick(1, 3)]; grid([[q + V(.09, .15, 0), q - V(.09, .15, 0)] for q in S], lambda u, v: cell('strap', v, u), lambda m: m + V(0, 0, 1), smooth=False)


def sheathed(a, b, grip, follow, up=V(0, 0, 1)):
    """A sword in its sheath. a: the middle of its guard, b: the end of the sheath."""
    H.part('Sword'); bind(follow); long = np.linalg.norm(b - a); d = (b - a) / long; x = np.cross(d, up); x /= np.linalg.norm(x); at = lambda t, s=0.0: a + d * t + x * s; n = pick(6, 4, 3)
    H.tube([at(.1), at(long * .5), at(long - 1.0)], [.36, .34, .31], n, 'scabbard', .5, False, 1, 0, up) if H.L < 2 else H.tube([at(0), at(long)], [.38, .2], 3, 'scabbard', .6, False, 1, 0, up)
    H.tube([at(-.1), at(-1.75)], [.19, .17], n, grip, 1, False, 1, 0, up)
    if H.L == 2: return
    H.tube([at(long - 1.05), at(long - .45), at(long)], [.37, .33, .03], n, 'gold', .6, False, 1, 0, up); H.tube([at(-1.7), at(-1.85), at(-2.1), at(-2.25)], [.2, .3, .32, .16], pick(6, 4), 'gold', 1, True, 1, 0, up)
    for s in (1, -1): H.tube([at(0), at(-.03, .5 * s), at(-.18, .95 * s), at(-.22, 1.15 * s)], [.24, .13, .15, .17], pick(5, 3), 'gold', .8, True, 1, 0, up)


def hip_sword(): sheathed(V(-2.1, 4.95, 1.75), V(-3.55, .95, .35), 'gripblue', rig.skirt)     # the pirate's, at his right hip

def back_sword():     # the fire ranger's, across his cloak; ribbons at its pommel
    a, b = V(-2.5, 9.2, -3.1), V(3.9, 2.2, -3.75); sheathed(a, b, 'gripbrown', rig.only('Chest'))
    if H.L: return
    p = a + (a - b) / np.linalg.norm(a - b) * 1.7
    for dx, dy in ((-.75, -1.3), (-.1, -1.75)): R = [p + V(dx * t + .1 * math.sin(t * 5), dy * t, -.25 - .12 * math.sin(t * 6)) for t in (0, .35, .7, 1)]; [grid([[q - V(.13, 0, .07 * o), q + V(.13, 0, -.07 * o)] for q in R], lambda u, v: cell('sand', u, v), lambda m, o=o: m + V(0, 0, o)) for o in (1, -1)]


def face_cloth():
    """A black cloth over mouth and chin, tied behind."""
    H.part('Mask'); bind(rig.only('Head')); A = flat.all_round(pick(14, 8, 5)); r = lambda y: float(np.interp(y, (8.95, 9.2, 9.65, 10.3), (.95, 1.5, 1.94, 2.13))) + pick(.03, .06, .2)
    top = lambda a: 9.92 + .34 * max(0, math.cos(math.radians(a))) ** 3 + .14 * max(0, -math.cos(math.radians(a)))
    grid([[flat.el(a, r(y(a)), r(y(a)) * .95, y(a), 2.35) for a in A] for y in pick((top, lambda a: 9.66, lambda a: 9.24, lambda a: 8.96), (top, lambda a: 9.3, lambda a: 8.96), (top, lambda a: 8.96))], lambda u, v: cell('black', tri(u * 2), v), lambda m: V(0, 9.9, 0))
    if H.L: return
    H.tube([V(-.2, 9.72, -2.2), V(0, 9.74, -2.45), V(.2, 9.72, -2.2)], [.1, .24, .1], 5, 'black', 1, True, 1, 0, V(0, 1, 0))
    for s in (1, -1): R = [(V(.05 * s, 9.7, -2.42), .1), (V(.38 * s, 9.35, -2.72), .24), (V(.66 * s, 8.8, -2.9), .02)]; [grid([[c - V(w, 0, .07 * o), c + V(w, 0, -.07 * o)] for c, w in R], lambda u, v: cell('black', u, v), lambda m, o=o: m + V(0, 0, o)) for o in (1, -1)]


def turban():
    """Brown cloth wound round the head, with a knot behind and two torn ends that fly."""
    H.part('Turban'); bind(rig.only('Head')); A = flat.all_round(pick(20, 10, 6)); line = lambda a: float(np.interp(abs(a), (0, 22, 40, 58, 85, 125, 160, 180), (12.22, 12.1, 11.75, 11.3, 11.0, 10.75, 10.45, 10.4)))
    def at(a, t): yb = line(a); y = yb + (14.72 - yb) * math.sin(math.radians(90 * t)); r = float(np.interp(y - .25 * math.cos(math.radians(a)), (10.1, 10.9, 11.6, 12.5), (2.76, 2.96, 3.02, 3.0))) * math.sqrt(max(0, 1 - (max(0, y - 12.5) / 2.22) ** 2)) + .001; w = .055 * math.cos(t * 17 + math.sin(math.radians(a + 40)) * 2.2) * (1 - t) if H.L == 0 else 0; return flat.el(a, r * (1 + w), r * (.93 if abs(a) < 90 else .97) * (1 + w), y, 2.1)
    flat.round_(at, pick((1, .9, .78, .64, .5, .37, .25, .12, 0), (1, .8, .5, .25, 0), (1, .6, 0)), 'turbanF', 'turbanB', A, lambda m: V(0, min(m[1], 12.6) - .2, 0))
    if H.L == 2: return
    e = [at(a, 0) for a in A]; grid([e, [p * V(.86, 1, .86) + V(0, .12, 0) for p in e]], lambda u, v: cell('turbanB', .3 + .4 * tri(u * 4), .85), V(0, 15, 0), dark=.35)
    k = V(1.35, 10.5, -2.55); C = lambda u, v: cell('turbanB', .3 + .4 * v, .72 + .14 * u); H.tube([k + V(-.34, .12, .1), k + V(0, 0, -.12), k + V(.34, -.12, .1)], [.12, .3, .12], pick(6, 4), 'turbanB', .3, True)
    for P, W in (((k, V(2.3, 9.75, -3.0), V(3.3, 9.55, -3.3), V(4.2, 9.65, -3.35), V(5.0, 9.05, -3.5)), (.3, .5, .56, .62, .3)), ((k, V(2.0, 9.3, -3.15), V(2.9, 8.5, -3.5), V(3.8, 8.3, -3.7), V(4.5, 7.5, -3.85)), (.3, .5, .6, .66, .26))):
        R = []
        for i, (p, w) in list(enumerate(zip(P, W)))[::pick(1, 2)]: d = P[min(i + 1, 4)] - P[max(i - 1, 0)]; n = V(-d[1], d[0], 0) / math.hypot(d[0], d[1]); j = d / np.linalg.norm(d) * (.34 if i == 4 and H.L == 0 else 0); R.append([p + n * w / 2 + j, p - j + V(0, 0, .05), p - n * w / 2 + j * .5])
        for o in (1, -1): grid([[p - V(0, 0, .05 * o) for p in r] for r in R], C, lambda m, o=o: m + V(0, 0, o), smooth=False)


def brown_cloth():
    """The same cloth over mouth and chin."""
    H.part('Mask'); bind(rig.only('Head')); A = flat.all_round(pick(16, 8, 5)); r = lambda y: float(np.interp(y, (8.65, 9.2, 9.65, 10.3), (1.25, 1.6, 1.98, 2.15))) + pick(.03, .06, .2); top = lambda a: 9.95 + .3 * max(0, math.cos(math.radians(a))) ** 12 + .2 * max(0, -math.cos(math.radians(a)))
    grid([[flat.el(a, r(y(a)), r(y(a)) * .95 + .1 * k * max(0, math.cos(math.radians(a))) ** 20, y(a), 2.35) for a in A] for y, k in pick(((top, 1), (lambda a: 9.64, .6), (lambda a: 9.22, 0), (lambda a: 8.65, 0)), ((top, 1), (lambda a: 9.3, 0), (lambda a: 8.65, 0)), ((top, 1), (lambda a: 8.65, 0)))], lambda u, v: cell('mouth', .5 + .47 * math.sin(2 * math.pi * (u - .5)), .03 + .94 * v), lambda m: V(0, 9.9, 0))


def hip_quiver(): quiver(V(-3.0, 5.5, -.75), V(-2.15, 3.35, -1.5), .72, rig.skirt, False)     # a small one at the right hip, with the same paint


# ---------------------------------------------------------------- great sword: across the back over a cloak, hilt at his right shoulder; its blade is drawn on both sides
def great_sword(a=V(-2.5, 9.3, -3.1), b=V(2.5, 1.9, -3.85)):
    """a: the middle of its guard, b: its point."""
    H.part('Sword'); bind(rig.only('Chest')); long = np.linalg.norm(b - a); d = (b - a) / long; x = np.cross(d, V(0, 0, 1)); x /= np.linalg.norm(x); x *= -np.sign(x[0]); z = np.cross(x, d); z *= -np.sign(z[2]); at = lambda t, s, o=0.0: a + d * t + x * s + z * o     # t: along it, s: to his right, o: away from him
    rows = pick([(.35, .44), (1.1, .5), (long * .55, .44), (long - 1.1, .42), (long, .01)], [(.35, .48), (long - 1.1, .43), (long, .01)], [(.35, .5), (long, .05)])
    for o in (1, -1): grid([[at(t, s * w, o * (.13 if s == 0 else .01)) for s in (-1, 0, 1)] for t, w in rows], lambda u, v: cell('blade', .02 + .96 * (rows[min(round(v * (len(rows) - 1)), len(rows) - 1)][0] - .35) / (long - .35), .04 + .92 * u), lambda m: m - z * o, smooth=False)
    H.tube([at(-.3, 0), at(-2.75, 0)], [.2, .19], pick(7, 4, 3), 'grip', 1, False, 1, 0, z)
    if H.L == 2: H.tube([at(0, -1.3), at(0, 1.3)], [.3, .3], 3, 'gold', 1, False, 1, 0, z); return
    n = pick(5, 4); H.tube([at(-.45, 0), at(-.1, 0), at(.35, 0), at(.75, 0)], [.24, .46, .42, .04], 4, 'gold', .6, True, 1, 0, z); H.tube([at(-2.62, 0), at(-2.8, 0), at(-3.05, 0), at(-3.2, 0)], [.27, .3, .36, .2], n, 'gold', .8, True, 1, 0, z)
    for s in (1, -1):     # the guard: each arm ends in a hook up and a shorter one down
        H.tube([at(.05, .3 * s), at(.28, .85 * s), at(.05, 1.3 * s), at(-.5, 1.45 * s), at(-1.05, 1.25 * s)], [.26, .2, .25, .17, .02], n, 'gold', .6, False, 1, 0, z); H.tube([at(.1, 1.1 * s), at(.5, 1.32 * s), at(.85, 1.2 * s)], [.2, .15, .02], pick(4, 3), 'gold', .6, False, 1, 0, z)
    if H.L: return
    Q = np.linspace(0, 2 * math.pi, 8); H.tube([at(-3.5 - .36 * math.cos(q), .36 * math.sin(q)) for q in Q], [.085] * 8, 4, 'gold', 1, False, 1, 0, z); H.tube([at(-3.75, 0), at(-4.1, .06)], [.13, .02], 4, 'gold', 1, False, 1, 0, z)     # a ring at its end
    for o in (1, -1): k = [at(-.28, 0, .27 * o), at(.06, .22, .27 * o), at(.4, 0, .27 * o), at(.06, -.22, .27 * o)]; t = at(.06, 0, .4 * o); uv = [(.5, .04), (.96, .5), (.5, .96), (.04, .5)]; put([(k[i], k[(i + 1) % 4], t) for i in range(4)], [(cell('gem', *uv[i]), cell('gem', *uv[(i + 1) % 4]), cell('gem', .5, .5)) for i in range(4)], at(.06, 0), False)


# ---------------------------------------------------------------- witch's hat: a crooked crown, a ribbon with a star, a wide brim that rises in front, and a cat asleep on it
CROWN = [((2088, 850), (1632, 850)), ((2052, 740), (1672, 740)), ((2015, 650), (1690, 660)), ((1985, 570), (1700, 605)), ((1905, 490), (1700, 602)), ((1810, 426), (1685, 608)), ((1690, 465), (1630, 614)), ((1610, 508), (1580, 600)), ((1540, 522), (1560, 600)), ((1512, 590), (1540, 636)), ((1470, 655), (1470, 668))]     # across it from her right to her left, dots of the picture seen from behind
def foot(a): return 13.45 + .5 * math.cos(math.radians(a))     # where the ribbon meets the brim
def brim(a, t, up=0.0):
    c = math.cos(math.radians(a)); y1 = float(np.interp(abs(a), (0, 45, 90, 135, 180), (13.95, 13.3, 12.25, 11.4, 11.05))) + (.09 * math.sin(math.radians(a * 3 + 40)) if H.L == 0 else 0); f = foot(a); return flat.el(a, 2.86 + 2.5 * t, 2.7 + (1.5 if c > 0 else 2.1) * t, f + (y1 - f) * t ** 1.25 + .16 * math.sin(math.pi * t) + up)


def witch_hat():
    H.part('Hat'); bind(rig.only('Head')); n = pick(20, 10, 6); A = flat.all_round(n); B = flat.all_round(pick(14, 8, 5)); away = lambda m: V(0, m[1], 0)
    grid([[brim(a, t) for a in A] for t in pick((0, .5, 1), (0, 1), (0, 1))], lambda u, v: cell('brim', tri(u * 4), v), lambda m: m - V(0, 9, 0))
    edge = [brim(a, 1, -.1) for a in A]; grid([[brim(a, 1) for a in A], edge], lambda u, v: cell('brim', tri(u * 4), .97), lambda m: V(0, m[1], 0)) if H.L == 0 else None; grid([edge, [brim(a, .5, -.16) for a in A], [flat.el(a, 2.25, 2.1, foot(a) + .15) for a in A]][::pick(1, 2, 2)], lambda u, v: cell('under', tri(u * 4), 1 - v), lambda m: m + V(0, 9, 0))
    ys = lambda a, r, dy: flat.el(a, r, r * .95, foot(a) + dy); grid([[ys(a, r, d) for a in B] for r, d in pick(((2.86, .92), (2.98, .45), (2.93, 0)), ((2.9, .92), (2.95, 0)), ((2.9, .92), (2.95, 0)))], lambda u, v: cell('ribbon', tri(u * 4), v), away)
    # the crown: rings along its bend, painted straight from in front and from behind
    k = pick(12, 6, 4); P, W = [], []
    for i, (a, b) in enumerate(CROWN if H.L == 0 else [CROWN[j] for j in pick(0, (0, 3, 5, 7, 8, 10), (0, 5, 10))]):
        g = lambda p: V((1857 - p[0]) * .0123, 14.3 + (850 - p[1]) * .0076, 0); a_, b_ = g(a), g(b); m, h = (a_ + b_) / 2, (a_ - b_) / 2; r = np.linalg.norm(h); lean = .4 * max(0, 1 - (m[1] - 14.3) / 2.2) / 2.2; row, uv = [], []
        for j in range(k + 1): q = 2 * math.pi * j / k; z = math.sin(q) * r * (.93 if r > 1 else .8); p = m + h * math.cos(q); row.append(V(p[0], p[1] + lean * z, z)); d = math.cos(q); d = (.5 * d + .5 * (1 - 2 * math.acos(min(max(d, -1), 1)) / math.pi)) * .93; x, y = [(a[l] + b[l]) / 2 + (a[l] - b[l]) / 2 * d for l in (0, 1)]; uv.append(cell('crown', (x - 1455) / 655, (y - 415) / 480))
        P.append(row); W.append(uv)
    T, U, IN = [], [], {}; key = lambda m: tuple(np.round(m, 4)); C_ = [sum(r[:-1]) / k for r in P]
    for i, (C, D, E, F) in enumerate(zip(P, P[1:], W, W[1:])):
        for j in range(k): IN.update({key((C[j] + C[j + 1] + D[j + 1]) / 3): (C_[i] + C_[i + 1]) / 2, key((C[j] + D[j + 1] + D[j]) / 3): (C_[i] + C_[i + 1]) / 2}); T += [(C[j], C[j + 1], D[j + 1]), (C[j], D[j + 1], D[j])]; U += [(E[j], E[j + 1], F[j + 1]), (E[j], F[j + 1], F[j])]
    put(T, U, lambda m: IN[key(m)])
    # the star
    O = [(433, 720), (470, 772), (530, 782), (498, 842), (506, 910), (440, 886), (380, 918), (384, 850), (343, 804), (402, 785)]; a = -40; o = flat.el(-20, 1, 1, .14); o /= np.linalg.norm(o); b = H.axes(o); c = flat.el(a, 3.32, 3.2, foot(a) + .6); f = lambda x, y, z: c + b @ V((x - 437) * .0098, (825 - y) * .0098, z); w = lambda x, y: cell('star', (x - 335) / 202, (y - 712) / 214, 0)
    O = O if H.L < 2 else [O[i] for i in (0, 2, 4, 6, 8)]; e = [f(*q, 0) for q in O]; N_ = len(O)
    for z, inn in ((.26, -1), (-.16, 1))[:pick(2, 2, 1)]: put([(e[i], e[(i + 1) % N_], f(437, 828, z)) for i in range(N_)], [(w(*O[i]), w(*O[(i + 1) % N_]), w(437, 828)) for i in range(N_)], c + o * inn, False)
    cat()


def cat():
    fur = lambda u, v: cell('fur', tri(u * 2), v); on = lambda a, t, up: brim(a, t) + V(0, up, 0); c = on(27, .42, .68); G = lambda x, y, z: c + V(x * .97 + z * .15, y, z * .98 - x * .15); m_ = pick(10, 6, 4)
    face = lambda q: (lambda d: cell('cat', .5 + d[0] * .97 / .84 * .47, .52 - d[1] / .7 * .47) if d[2] > -.05 else cell('fur', .5 + d[0] * .5, .5 - d[1] * .5))(q - c)
    rows = [[G(.84 * math.cos(e) * math.sin(a), .68 * math.sin(e) - .02, .66 * math.cos(e) * math.cos(a)) for a in np.linspace(-math.pi, math.pi, m_ + 1)] for e in np.radians(pick((-88, -45, 0, 38, 68, 89), (-88, 0, 50, 89), (-80, 20, 88)))]; flat.laid(rows, None, c, uv=face)
    for s in (1, -1)[:pick(2, 2, 2)]:     # ears, pink in front
        t = [(.70, 1.04), (.22, .56), (.76, .22)]; p = [G(s * x, y, .08 if i else .02) for i, (x, y) in enumerate(t)]; d = G(s * .45, .4, -.34); put([tuple(p)], [[cell('ear', *q) for q in ((.76, .03), (.05, .55), (.9, .93))]], c - V(0, 0, 3), False); put([(p[0], p[1], d), (p[0], p[2], d)], [[cell('fur', .3, .3), cell('fur', .6, .6), cell('fur', .4, .8)]] * 2, G(s * .45, .4, 0), False)
    B = [(34, .4, .42, .4), (46, .42, .5, .6), (58, .42, .55, .7), (68, .42, .42, .58), (74, .42, .25, .12)][::pick(1, 2, 4)]; H.tube([on(a, t, u) for a, t, u, _ in B], [r for *_, r in B] if H.L < 2 else [.5, .4], pick(7, 5, 3), 'fur', 1, False)
    if H.L == 2: return
    # its tail, over the edge of the brim
    out = lambda a, y, k=1.03: brim(a, 1) * V(k, 1, k) + V(0, y, 0); H.tube([on(70, .5, .3), on(66, .8, .2), out(62, .02), out(57, -.42), out(49, -.62), out(41, -.5), out(38, -.36)][::pick(1, 2)], [.16, .17, .17, .17, .17, .16, .06][::pick(1, 2)], pick(5, 3), 'fur', 1, False)
    if H.L == 0:     # paws
        for a, t, a1, t1 in ((36, .55, 22, .72), (20, .5, 12, .66)): H.tube([on(a, t, .14), on((a + a1) / 2, (t + t1) / 2, .16), on(a1, t1, .13), on(a1 - 2, t1 + .05, .1)], [.2, .2, .2, .06], 5, 'fur', .8, False)


if __name__ == '__main__':
    for k in range(1, len(sys.argv) - 1, 2): painted(sys.argv[k], sys.argv[k + 1])
    for name, f in (('tiara', tiara), ('veil', veil), ('hood', hood), ('quiver', quiver), ('witch_hat', witch_hat), ('black_hood', black_hood), ('skull_mask', skull_mask), ('green_hood', green_hood), ('hip_quiver', hip_quiver), ('leaf_hood', leaf_hood), ('white_hood', white_hood), ('great_sword', great_sword), ('hip_sword', hip_sword), ('red_hood', red_hood), ('back_sword', back_sword), ('face_cloth', face_cloth), ('turban', turban), ('brown_cloth', brown_cloth)): H.OUT = OUT + name; H.save(flat.build((f,)))
