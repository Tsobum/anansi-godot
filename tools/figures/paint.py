# Paints assets/figures/<class>.png: face, coat, cape, boots and shield. The rest of a figure has plain colours.
#   python3 tools/figures/paint.py      Needs Pillow.
import os, random
from PIL import Image, ImageDraw
Q = 4; INK = (52, 32, 30); OUT = os.path.dirname(os.path.abspath(__file__)) + '/../../assets/figures/'
def mul(c, f): return tuple(max(0, min(255, int(v * f))) for v in c)
SKIN = (246, 202, 168); GOLD = (240, 180, 64); LEATHER = (118, 74, 50); STEEL = (205, 214, 226); RED = (216, 58, 52)
class Sheet:
    def __init__(s): random.seed(8); s.im = Image.new('RGB', (256 * Q, 256 * Q), (255, 255, 255)); s.d = ImageDraw.Draw(s.im)
    def P(s, p): return [(x * Q, y * Q) for x, y in p]
    def poly(s, p, c, o=None, t=2):
        s.d.polygon(s.P(p), fill=c)
        if o: s.line(p + [p[0]], o, t)
    def rect(s, x0, y0, x1, y1, c, o=None, t=1.5): s.d.rectangle([x0 * Q, y0 * Q, x1 * Q, y1 * Q], fill=c, outline=o, width=int(t * Q))
    def oval(s, x, y, rx, ry, c, o=None, t=2): s.d.ellipse([(x - rx) * Q, (y - ry) * Q, (x + rx) * Q, (y + ry) * Q], fill=c, outline=o, width=int(t * Q))
    def line(s, p, c, t): s.d.line(s.P(p), fill=c, width=int(t * Q), joint='curve')
    def face(s, iris, brow, freckles=False):                         # 64..192 x 0..128
        s.rect(62, 0, 192, 128, SKIN); s.oval(128, 120, 44, 10, mul(SKIN, .93))
        for k in (-1, 1):
            x = 128 + k * 27; s.oval(x, 77, 14.5, 20.5, INK); s.oval(x + k * .5, 79.5, 12, 17, (255, 253, 246)); s.oval(x - k, 80, 10, 15, mul(iris, .55)); s.oval(x - k, 85, 7.8, 9.4, iris); s.oval(x - k, 78, 4.8, 7.4, (24, 26, 34)); s.oval(x - k - 3.4, 71.5, 3.4, 4.2, (255, 255, 255))
            s.line([(x - k * 16, 62), (x, 57), (x + k * 16, 61)], INK, 5); s.line([(128 + k * 11, 51), (128 + k * 40, 42)], brow, 6.4)
            s.oval(128 + k * 45, 101, 9, 5.2, (242, 150, 128)); freckles and [s.oval(128 + k * (38 + j * 6), 97 + j % 2 * 4, 1.4, 1.4, (206, 128, 100)) for j in range(3)]
        s.line([(121, 111), (128, 108.5), (135, 111)], (150, 70, 60), 3); s.oval(128, 100, 2.6, 1.6, mul(SKIN, .82))
    def cape(s, c, edge):                                            # 192..256 x 0..64
        s.rect(192, 0, 256, 64, c); [s.line([(196 + i * 12, 0), (194 + i * 13, 64)], mul(c, .74), 2.4) for i in range(5)]; s.rect(192, 55, 256, 64, edge); s.line([(192, 54), (256, 54)], mul(c, .5), 1.6)
    def boots(s, c, band): s.rect(0, 32, 62, 98, c); [s.line([(0, y), (62, y + 5)], band, 4.4) for y in (44, 60, 76)]
    def coat(s, c, belt=LEATHER, folds=True):                        # front 0..128, back 128..256 x 128..256
        for x in (0, 128):
            s.rect(x, 128, x + 128, 256, c); folds and [s.line([(x + 64 + (i - 4) * 12, 196), (x + 64 + (i - 4) * 16, 256)], mul(c, .76), 2.2) for i in range(9)]; s.rect(x, 244, x + 128, 256, mul(c, .7))
    def belt(s, c=LEATHER):
        for x in (0, 128): s.rect(x, 184, x + 128, 200, c); s.line([(x, 185), (x + 128, 185)], mul(c, 1.4), 2); s.line([(x, 200), (x + 128, 200)], mul(c, .5), 2)
        s.rect(53, 180, 75, 204, GOLD, mul(GOLD, .5), 2); s.rect(59, 187, 69, 197, c)
    def save(s, name): s.rect(0, 0, 60, 30, (255, 255, 255)); s.im.resize((256, 256), Image.LANCZOS).save(OUT + name + '.png')
# ---- druid
s = Sheet(); TAN = (222, 190, 138); GREEN = (136, 178, 56); s.face((104, 190, 70), (98, 58, 42), True); s.cape(GREEN, mul(GREEN, 1.25)); s.boots((106, 72, 50), (160, 116, 80)); s.coat(TAN)
s.poly([(48, 128), (80, 128), (75, 188), (88, 256), (40, 256), (53, 188)], mul(GREEN, 1.02))
for k in (-1, 1): s.line([(64 + k * 15, 128), (64 + k * 11, 188), (64 + k * 24, 256)], mul(TAN, .52), 3)
for y in range(134, 182, 11): s.line([(58, y), (70, y + 8)], (246, 230, 184), 2.2); s.line([(70, y), (58, y + 8)], (246, 230, 184), 2.2)
s.belt(); [s.rect(x, 200, x + 19, 220, mul(LEATHER, 1.15), mul(LEATHER, .45), 2) for x in (20, 90)]; s.save('druid')
# ---- fighter: breastplate, red cloth between steel plates
s = Sheet(); s.face((92, 120, 160), (92, 54, 34)); s.cape(RED, mul(RED, .8)); s.boots(STEEL, mul(STEEL, .6)); s.coat(STEEL, folds=False)
for x in (0, 128):
    s.line([(x + 64, 134), (x + 64, 184)], mul(STEEL, .62), 2.4); s.line([(x + 14, 162), (x + 64, 174), (x + 114, 162)], mul(STEEL, .6), 2.8); s.line([(x + 18, 158), (x + 64, 169), (x + 110, 158)], (244, 248, 252), 2)
    [s.rect(x + i * 32 + 2, 200, x + i * 32 + 30, 250, mul(STEEL, .92), mul(STEEL, .48), 2) for i in range(4)]
s.poly([(46, 200), (82, 200), (88, 256), (40, 256)], RED, mul(RED, .5)); s.line([(64, 202), (64, 254)], mul(RED, .7), 2.4); s.belt()
s.oval(224, 96, 31, 31, mul(STEEL, .8), INK, 1.5); s.oval(224, 96, 24, 24, RED, mul(STEEL, .5), 2); s.poly([(224, 78), (238, 96), (224, 114), (210, 96)], STEEL, mul(STEEL, .5)); s.oval(224, 96, 6, 6, GOLD, INK, 1); s.save('fighter')
# ---- mage: blue coat with golden seams, a blue stone at the neck
s = Sheet(); BLUE = (79, 116, 196); s.face((80, 120, 206), (104, 56, 34)); s.cape(mul(BLUE, .9), GOLD); s.boots((116, 74, 50), (168, 116, 76)); s.coat(BLUE)
s.poly([(52, 128), (76, 128), (74, 188), (86, 256), (42, 256), (54, 188)], (58, 80, 150))
for k in (-1, 1): s.line([(64 + k * 12, 128), (64 + k * 10, 188), (64 + k * 22, 256)], GOLD, 4.4)
for x in (0, 128): s.rect(x, 243, x + 128, 250, GOLD)
s.belt((98, 62, 44)); s.oval(64, 142, 8, 9, (120, 226, 255), GOLD, 2.4); s.save('mage')
