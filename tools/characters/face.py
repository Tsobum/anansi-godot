"""Paints the face laid over the front of the head (assets/characters/face.png). Clear where the skin shows through."""
import os
from PIL import Image, ImageDraw, ImageFilter
N = 1024
img = Image.new("RGBA", (N, N), (120, 60, 45, 0))
def layer(draw, blur=0):
    l = Image.new("RGBA", (N, N), (0, 0, 0, 0)); draw(ImageDraw.Draw(l))
    if blur: l = l.filter(ImageFilter.GaussianBlur(blur))
    img.alpha_composite(l)
def both(f):
    def g(d):
        for s in (-1, 1): f(d, lambda x: N / 2 + s * x)
    return g
def oval(d, X, x, y, rx, ry, c):
    a, b = sorted((X(x - rx), X(x + rx))); d.ellipse((a, y - ry, b, y + ry), fill=c)
layer(both(lambda d, X: oval(d, X, 262, 660, 82, 46, (226, 96, 84, 92))), 22)                         # cheeks
layer(both(lambda d, X: oval(d, X, 172, 470, 84, 92, (132, 66, 50, 70))), 18)                         # shadow round the eye
layer(both(lambda d, X: d.polygon([(X(98), 520), (X(104), 440), (X(150), 398), (X(214), 392), (X(262), 432), (X(248), 520), (X(206), 562), (X(136), 562)], fill=(252, 248, 240, 255))), 2)
layer(both(lambda d, X: oval(d, X, 172, 482, 56, 82, (34, 44, 84, 255))), 1)                          # iris, dark above
layer(both(lambda d, X: oval(d, X, 172, 512, 44, 48, (72, 128, 196, 255))), 7)
layer(both(lambda d, X: oval(d, X, 172, 484, 25, 42, (16, 18, 34, 255))), 2)
layer(lambda d: [d.ellipse((N / 2 + x - 17, 424, N / 2 + x + 17, 464), fill=(255, 255, 255, 255)) for x in (-192, 152)])
layer(lambda d: [d.ellipse((N / 2 + x - 9, 524, N / 2 + x + 9, 542), fill=(214, 236, 255, 230)) for x in (-150, 194)])
layer(both(lambda d, X: d.polygon([(X(82), 470), (X(98), 418), (X(150), 378), (X(218), 372), (X(284), 418), (X(300), 452), (X(258), 440), (X(212), 408), (X(150), 412), (X(108), 446)], fill=(52, 28, 28, 255))), 2)   # lashes
layer(both(lambda d, X: d.line([(X(134), 566), (X(172), 572), (X(214), 564)], fill=(120, 58, 48, 190), width=9)), 2)
layer(both(lambda d, X: d.polygon([(X(62), 368), (X(74), 326), (X(170), 286), (X(270), 288), (X(322), 330), (X(262), 322), (X(172), 330)], fill=(255, 0, 255, 255))), 2)       # brows: take the colour of the hair (see the shader)
layer(lambda d: d.line([(N / 2 - 58, 752), (N / 2 - 20, 762), (N / 2 + 24, 760), (N / 2 + 62, 744)], fill=(124, 52, 46, 240), width=13, joint="curve"), 2)
layer(lambda d: d.line([(N / 2 - 26, 800), (N / 2 + 26, 800)], fill=(150, 80, 62, 90), width=12), 6)
img = img.resize((256, 256), Image.LANCZOS)
out = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../assets/characters/face.png")
os.makedirs(os.path.dirname(out), exist_ok=True); img.save(out)
