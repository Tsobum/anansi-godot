# Cuts the painted patches of a hero out of the owner's pictures into one sheet, and draws the shared face (two eyes, a smile, no nose).
#   python3 tools/characters/paint.py FRONT.png BACK.png     writes assets/characters/plate_hero.png; cells are used by plate_hero.py
import os, sys, math, random
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
OUT = os.path.dirname(os.path.abspath(__file__)) + '/../../assets/characters/plate_hero.png'
N = 1024; K = 2000 / 1932     # corners are measured on pictures of 1932 pixels
# name: x, y, w, h in the sheet; picture; corners top left, top right, bottom right, bottom left
CUT = {
    'dome': (0, 0, 192, 192, 'b', (770, 300), (912, 258), (932, 445), (728, 490)),
    'dome2': (192, 0, 192, 192, 'b', (1020, 262), (1150, 305), (1208, 480), (1000, 448)),
    'knot': (384, 0, 320, 128, 'f', (888, 330), (1190, 470), (1184, 554), (888, 512)),
    'guard': (704, 0, 256, 192, 'b', (962, 452), (708, 540), (676, 700), (962, 655)),
    'disc': (384, 128, 64, 64, 'f', (1175, 480), (1258, 480), (1258, 610), (1175, 610)),
    'hair': (448, 128, 256, 64, 'b', (770, 690), (1190, 688), (1160, 750), (800, 750)),
    'scarf': (0, 192, 320, 96, 'f', (800, 835), (1120, 842), (1056, 925), (836, 905)),
    'pauldron': (320, 192, 192, 128, 'f', (1190, 850), (1360, 838), (1395, 960), (1170, 965)),
    'lame': (512, 192, 128, 48, 'f', (1262, 1030), (1398, 1000), (1405, 1026), (1268, 1056)),
    'vambrace': (640, 192, 128, 128, 'f', (1300, 1160), (1440, 1160), (1430, 1285), (1312, 1262)),
    'cuff': (768, 192, 128, 80, 'f', (1318, 1290), (1436, 1295), (1436, 1365), (1318, 1348)),
    'shin': (896, 192, 128, 128, 'f', (1108, 1572), (1250, 1580), (1258, 1672), (1128, 1692)),
    'knee': (512, 240, 128, 80, 'f', (1098, 1520), (1228, 1518), (1222, 1572), (1102, 1572)),
    'toe': (768, 272, 128, 48, 'f', (1150, 1718), (1262, 1712), (1262, 1760), (1140, 1760)),
    'scales': (0, 320, 224, 192, 'f', (990, 1268), (1132, 1264), (1178, 1398), (1032, 1448)),
    'belt': (224, 320, 288, 32, 'b', (850, 1202), (1080, 1209), (1080, 1240), (838, 1238)),
    'strap': (224, 352, 288, 32, 'b', (842, 1132), (1090, 942), (1114, 966), (850, 1162)),
    'buckle': (224, 384, 128, 128, 'f', (836, 1170), (942, 1174), (938, 1260), (834, 1248)),
    'glove': (352, 384, 128, 64, 'f', (1290, 1385), (1418, 1392), (1402, 1452), (1292, 1455)),
    'pants': (352, 448, 160, 64, 'b', (712, 1470), (912, 1472), (900, 1540), (725, 1525)),
    'pouch': (512, 320, 96, 96, 'b', (1090, 1230), (1194, 1218), (1198, 1322), (1090, 1330)),
    'sheath': (512, 416, 192, 40, 'b', (738, 1350), (560, 1556), (590, 1582), (776, 1374)),
    'grip': (512, 456, 128, 40, 'b', (546, 612), (628, 738), (602, 752), (524, 620)),
    'steel': (640, 456, 64, 40, 'b', (610, 780), (735, 706), (745, 722), (620, 800)),
    'leather': (608, 320, 96, 96, 'b', (640, 1440), (690, 1400), (720, 1420), (660, 1490)),
}
# shapes with an outline of their own: x, y, w, h; picture; box in the picture; outline
WING = [(1207, 480), (1222, 405), (1262, 372), (1318, 300), (1364, 240), (1374, 262), (1362, 345), (1380, 345), (1372, 405), (1352, 438), (1366, 440), (1352, 482), (1322, 508), (1338, 516), (1305, 548), (1262, 578), (1240, 500)]
CHEEK = [(1146, 572), (1212, 600), (1216, 690), (1203, 778), (1080, 812), (1092, 716), (1138, 692)]
TAIL = [(745, 818), (690, 880), (640, 940), (590, 975), (540, 997), (500, 1012), (440, 1042), (401, 1138), (470, 1062), (548, 1078), (562, 1152), (640, 1184), (700, 1160), (786, 1216), (850, 1090), (912, 935), (820, 890)]
TABARD = [(882, 1262), (1056, 1262), (1076, 1452), (969, 1508), (864, 1452)]
SHAPE = {'wing': (704, 320, 128, 224, 'f', WING), 'cheek': (832, 320, 128, 192, 'f', CHEEK), 'tail': (0, 512, 320, 256, 'b', TAIL), 'tabard': (320, 512, 192, 224, 'b', TABARD)}
FACE = (512, 544, 480, 416)     # x -2.1..2.1, y 8.9..12.54
BLADE = (512, 968, 384, 48)     # guard to point; edge, ridge, edge
TORSO = (0, 768, 512, 256)      # all around, from the back over his left side... u 0 = back, .5 = front; y 5.3..9.2


def bleed(im, mask, steps=24):
    a = np.array(im).astype(float); m = np.array(mask) > 128
    for _ in range(steps):
        s = np.zeros_like(a); w = np.zeros(m.shape)
        for dy, dx in ((0, 1), (0, -1), (1, 0), (-1, 0)):
            r = np.roll(m, (dy, dx), (0, 1)); s += np.roll(a, (dy, dx), (0, 1)) * r[..., None]; w += r
        new = ~m & (w > 0); a[new] = s[new] / w[new][:, None]; m |= new
    return Image.fromarray(a.astype('uint8'))


# one face for all human men, one for all human women: brows from the middle outward, their thickness, the mouth (lowest point, half its width)
MAN = dict()
WOMAN = dict(skin=((254, 234, 214), (251, 226, 204)), hair=(74, 54, 46), brow=((.66, 11.31), (.86, 11.35), (1.06, 11.34), (1.27, 11.27), (1.46, 11.15)), thick=.066, mouth=(9.62, .42))


def face(w, h, rs, skin=((250, 222, 194), (246, 212, 182)), hair=(126, 58, 30), brow=((.55, 11.08), (.95, 11.27), (1.42, 11.32)), thick=.1, mouth=(9.98, .52)):
    """The shared face: two eyes, a smile, no nose. brow: points outward from the middle; mouth: its lowest point and half its width."""
    Q = 3; f = Image.new('RGB', (w * Q, h * Q), skin[0])
    blot = Image.fromarray((rs.rand(9, 11) * 255).astype('uint8')).resize(f.size, Image.BICUBIC); f = Image.composite(f, Image.new('RGB', f.size, skin[1]), blot)
    P = lambda u, v: ((u + 2.1) / 4.2 * w * Q, (12.54 - v) / 3.64 * h * Q); U = w * Q / 4.2
    blush = Image.new('L', f.size); bd = ImageDraw.Draw(blush)
    for s in (-1, 1): a, b = P(s * 1.45, 9.86); bd.ellipse([a - .38 * U, b - .24 * U, a + .38 * U, b + .24 * U], fill=150)
    f.paste((238, 150, 128), (0, 0), blush.filter(ImageFilter.GaussianBlur(.11 * U)))
    # shadow under the hair and round the edge
    e = Image.new('L', f.size); ed = ImageDraw.Draw(e); ed.rectangle([0, 0, f.width, P(0, 11.72)[1]], fill=120); f.paste((226, 168, 138), (0, 0), e.filter(ImageFilter.GaussianBlur(.14 * U)))
    d = ImageDraw.Draw(f); INK = (58, 34, 28)
    for s in (-1, 1):
        a, b = P(s * 1.0, 10.5); d.ellipse([a - .2 * U, b - .36 * U, a + .2 * U, b + .36 * U], fill=(38, 26, 24)); d.ellipse([a - .13 * U, b + .02 * U, a + .13 * U, b + .3 * U], fill=(92, 58, 44)); d.ellipse([a - .10 * U, b - .2 * U, a + .10 * U, b + .1 * U], fill=(30, 20, 20)); d.ellipse([a - .09 * U, b - .28 * U, a + .03 * U, b - .1 * U], fill=(255, 252, 246))
        d.line([P(s * a, b) for a, b in brow], fill=hair, width=int(thick * U), joint='curve')
        for k in range(5): a, b = P(s * 1.45 + (k - 2) * .13, 9.86); d.line([(a - .04 * U, b + .09 * U), (a + .05 * U, b - .09 * U)], fill=(226, 128, 108), width=int(.02 * U))
    a, b = P(0, mouth[0]); d.arc([a - mouth[1] * U, b - mouth[1] * .55 / .52 * U, a + mouth[1] * U, b + .02 * U], 22, 158, fill=INK, width=int(.055 * U))
    return f.resize((w, h), Image.LANCZOS)


def main():
    pic = {'f': Image.open(sys.argv[1]).convert('RGB'), 'b': Image.open(sys.argv[2]).convert('RGB')}
    sheet = Image.new('RGB', (N, N), (120, 110, 100)); random.seed(4); rs = np.random.RandomState(4)
    for x, y, w, h, p, a, b, c, d in CUT.values():
        q = [v * K for v in (*a, *d, *c, *b)]
        sheet.paste(pic[p].transform((w * 2, h * 2), Image.QUAD, q, Image.BICUBIC).resize((w, h), Image.LANCZOS), (x, y))
    for n in ('dome', 'dome2', 'guard'):     # calmer light on the helmet and the breastplate: the game adds its own
        x, y, w, h = CUT[n][:4]; a = np.array(sheet.crop((x, y, x + w, y + h))).astype(float); l = a.mean(2, keepdims=True); a = (a * .9 + l * .1) * (.62 + .0021 * l) * np.array([.93, .94, .97]); sheet.paste(Image.fromarray(np.clip(a, 0, 255).astype('uint8')), (x, y))
    for x, y, w, h, p, o in SHAPE.values():
        x0, y0, x1, y1 = min(v[0] for v in o), min(v[1] for v in o), max(v[0] for v in o), max(v[1] for v in o)
        cut = pic[p].crop([int(v * K) for v in (x0, y0, x1, y1)]).resize((w, h), Image.LANCZOS)
        m = Image.new('L', (w, h)); ImageDraw.Draw(m).polygon([((u - x0) / (x1 - x0) * w, (v - y0) / (y1 - y0) * h) for u, v in o], fill=255)
        sheet.paste(bleed(cut, m.filter(ImageFilter.MinFilter(5)), 40), (x, y))
    # the drawn blade: the metal of the helmet, a light and a dark side
    x, y, w, h = BLADE; a = np.array(sheet.crop((20, 30, 180, 150)).resize((w, h), Image.BICUBIC)).astype(float); a = a.mean(2, keepdims=True) * .35 + np.array([120, 127, 138]); v = np.abs(np.linspace(-1, 1, h))[:, None, None]; a[:h // 2] += 30; a[h // 2:] -= 14; a = np.where(v < .07, a * .55, np.where(v > .8, a + 28, a)); sheet.paste(Image.fromarray(np.clip(a, 0, 255).astype('uint8')), (x, y))
    # the face
    x, y, w, h = FACE; sheet.paste(face(w, h, rs, **MAN), (x, y))
    # the breast and back plate over a blue coat
    x, y, w, h = TORSO; g = lambda n: sheet.crop((CUT[n][0], CUT[n][1], CUT[n][0] + CUT[n][2], CUT[n][1] + CUT[n][3]))
    tx, ty, tw, th = SHAPE['tail'][:4]; blue = sheet.crop((tx + 170, ty + 90, tx + 260, ty + 170)).resize((w, h), Image.BICUBIC); d = ImageDraw.Draw(blue); I2 = (52, 46, 52)
    for mid, half, name in ((.5, .135, 'dome2'), (0.0, .15, 'dome'), (1.0, .15, 'dome')):
        o = [((mid + s * half * r) * w, v * h) for s, r, v in ((-1, .78, 0), (1, .78, 0), (1, 1.12, .28), (1, 1.05, .62), (1, .74, 1), (-1, .74, 1), (-1, 1.05, .62), (-1, 1.12, .28))]
        m = Image.new('L', (w, h)); ImageDraw.Draw(m).polygon(o, fill=255); t = g(name).resize((int(half * 2.4 * w), h)); lay = Image.new('RGB', (w, h)); lay.paste(t, (int((mid - half * 1.2) * w), 0)); blue.paste(lay, (0, 0), m)
        d.line(o + [o[0]], fill=I2, width=3); d.line([(mid * w, 0), (mid * w, h)], fill=(96, 98, 112), width=2); d.line([(mid * w + 2, 0), (mid * w + 2, h)], fill=(226, 226, 222), width=1)
    sheet.paste(blue, (x, y))
    os.makedirs(os.path.dirname(OUT), exist_ok=True); sheet.save(OUT)


if __name__ == '__main__': main()
