# Paints assets/figures/druid.png: face, coat, cape and boots. The rest of the figure has plain colours.
#   python3 tools/figures/paint_druid.py      Needs Pillow.
import math, os, random
from PIL import Image, ImageDraw, ImageFilter
random.seed(8); Q = 4; INK = (74, 46, 38); im = Image.new('RGB', (256 * Q, 256 * Q), (255, 255, 255)); d = ImageDraw.Draw(im)
def mul(c, f): return tuple(max(0, min(255, int(v * f))) for v in c)
def P(p): return [(x * Q, y * Q) for x, y in p]
def poly(p, c): d.polygon(P(p), fill=c)
def rect(x0, y0, x1, y1, c, o=None, t=1.5): d.rectangle([x0 * Q, y0 * Q, x1 * Q, y1 * Q], fill=c, outline=o, width=int(t * Q))
def oval(x, y, rx, ry, c): d.ellipse([(x - rx) * Q, (y - ry) * Q, (x + rx) * Q, (y + ry) * Q], fill=c)
def line(p, c, t): d.line(P(p), fill=c, width=int(t * Q), joint='curve')
SKIN = (244, 198, 166); TAN = (205, 176, 131); GREEN = (131, 160, 60); LEATHER = (112, 72, 50); GOLD = (222, 176, 84)
# face: 64..192 x 0..128, seen from the front
rect(62, 0, 192, 128, SKIN); oval(128, 118, 44, 12, mul(SKIN, .93))
for s in (-1, 1):
    x = 128 + s * 27
    oval(x, 78, 13.5, 19, INK); oval(x + s * .5, 80, 11.5, 16.5, (250, 248, 240)); oval(x - s * 1, 80, 9.6, 14.5, (58, 112, 52)); oval(x - s * 1, 85, 7.4, 8.6, (112, 176, 78)); oval(x - s * 1, 79, 4.6, 7, (30, 52, 30)); oval(x - s * 1 - 3, 72, 3, 3.8, (255, 255, 255))
    line([(x - 15, 62), (x, 58.5), (x + 15, 62)] if s < 0 else [(x + 15, 62), (x, 58.5), (x - 15, 62)], INK, 4)
    line([(128 + s * 12, 53), (128 + s * 38, 45)], (92, 60, 46), 4.6)
    oval(128 + s * 44, 101, 8, 4.6, (238, 160, 138)); [oval(128 + s * (38 + k * 6), 97 + k % 2 * 4, 1.3, 1.3, (206, 128, 100)) for k in range(3)]
line([(122, 111), (128, 108.5), (134, 111)], (150, 84, 70), 2.4); oval(128, 100, 2.4, 1.5, mul(SKIN, .86))
# cape: 192..256 x 0..64; boots: 0..64 x 32..96
rect(192, 0, 256, 64, mul(GREEN, .92)); [line([(196 + i * 12, 0), (194 + i * 13, 64)], mul(GREEN, .78), 1.6) for i in range(5)]; rect(192, 56, 256, 64, mul(GREEN, 1.16)); line([(192, 55), (256, 55)], mul(GREEN, .6), 1.4)
rect(0, 32, 62, 98, (96, 67, 47)); [line([(0, y), (62, y + 5)], (140, 104, 74), 4) for y in (44, 58, 72, 86)]
# coat: front 0..128, back 128..256 x 128..256
for x0 in (0, 128):
    rect(x0, 128, x0 + 128, 256, TAN); [line([(x0 + 64 + (i - 4) * 12, 190), (x0 + 64 + (i - 4) * 16, 256)], mul(TAN, .84), 1.6) for i in range(9)]; rect(x0, 246, x0 + 128, 256, mul(TAN, .82))
poly([(50, 128), (78, 128), (74, 188), (84, 256), (44, 256), (54, 188)], GREEN)
for s in (-1, 1): line([(64 + s * 13, 128), (64 + s * 10, 188), (64 + s * 20, 256)], mul(TAN, .62), 2.4)
for y in range(134, 186, 9): line([(58, y), (70, y + 7)], (234, 216, 170), 1.6); line([(70, y), (58, y + 7)], (234, 216, 170), 1.6)
for x0 in (0, 128): rect(x0, 184, x0 + 128, 200, LEATHER); line([(x0, 185), (x0 + 128, 185)], mul(LEATHER, 1.35), 1.6); line([(x0, 200), (x0 + 128, 200)], mul(LEATHER, .6), 1.6)
rect(53, 181, 75, 203, GOLD, mul(GOLD, .55)); rect(58, 187, 70, 197, LEATHER)
for x in (24, 88): rect(x, 198, x + 17, 216, mul(LEATHER, 1.12), mul(LEATHER, .55)); rect(x, 198, x + 17, 205, mul(LEATHER, .9), mul(LEATHER, .55))
rect(0, 0, 60, 30, (255, 255, 255))
im = im.resize((256, 256), Image.LANCZOS); im.save(os.path.dirname(os.path.abspath(__file__)) + '/../../assets/figures/druid.png')
