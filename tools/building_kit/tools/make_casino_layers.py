# Draws layer 46 of the shared sheet: "casino" cells for the dice den, the gambling hall and the grand casino (green shingles, lit leaded
# lights, coloured glass, arcades with crossed rails, a vaulted cellar with casks). Run after make_guild_layers.py and before
# make_watercolour.py. Whatever is lamp yellow here shines at night, and so does the coloured glass (art_cutout.gdshader).
# Cell positions match kit/casino_parts.gd. Layers 47 to 49 are free.   python3 tools/make_casino_layers.py [PREVIEW.png]
from guild_ink import *
random.seed(461)
LAMP = (255, 208, 104); GEM = [(196, 62, 54), (54, 98, 168), (72, 140, 84), (240, 186, 66), (132, 78, 150)]

def light(c, x0, y0, x1, y1): [c.rect(x0, y0 + (y1 - y0) * k / 16, x1, y0 + (y1 - y0) * (k + 1) / 16 + 1, mul(LAMP, .93 + .07 * math.sin(math.pi * (k + 1) / 17)), None) for k in range(16)]
def leads(c, x0, y0, x1, y1, step=5, col=(150, 98, 52)):
    for k in range(-40, 80): c.line([(x0 + k * step, y0), (x0 + k * step + y1 - y0, y1)], col, .6); c.line([(x0 + k * step, y1), (x0 + k * step + y1 - y0, y0)], col, .6)
def lit(c, x0, y0, x1, y1, bars=2, across=0, lead=False):      # window with a lamp behind it
    c.rect(x0 - 2.6, y0 - 2.6, x1 + 2.6, y1 + 2.6, WOOD); light(c, x0, y0, x1, y1)
    if lead: c.clip([(x0, y0), (x1, y0), (x1, y1), (x0, y1)], lambda o: leads(o, x0, y0, x1, y1))
    c.rect(x0, y0, x1, y1, None, INK, 1)
    for i in range(1, bars): x = x0 + (x1 - x0) * i / bars; beam(c, x, y0, x, y1, 1.8)
    for i in range(1, across + 1): y = y0 + (y1 - y0) * i / (across + 1); c.line([(x0, y), (x1, y)], mul(WOOD, .8), 1.2)
    c.rect(x0 - 4, y1 + 1.6, x1 + 4, y1 + 4.6, mul(WOOD, 1.1), INK, 1)
def arched(c, cx, w, y0, y1, lamp=False):      # small leaded light with a round head
    c.poly(round_(cx, w + 6, y0 - 3, y1), mul(WOOD, 1.08)); p = round_(cx, w, y0, y1)
    c.clip(p, (lambda o: (light(o, cx - w, y0 - 2, cx + w, y1), leads(o, cx - w, y0 - 2, cx + w, y1, 4.4))) if lamp else (lambda o: (o.rect(cx - w, y0 - 3, cx + w, y1, GLASS, None), lattice(o, cx - w, y0 - 3, cx + w, y1, 4.4)))); c.poly(p, None, INK, 1); c.rect(cx - w / 2 - 4, y1, cx + w / 2 + 4, y1 + 3.4, mul(WOOD, 1.1), INK, 1)

shingles(0, 0, 160, 128, (112, 138, 112), 9, 12, 3, 0)      # weathered, blue-green
shingles(160, 0, 160, 128, (92, 116, 66), 12, 14, 0, 0)      # deep green

# Coloured glass: six pointed windows between posts
c = Cell(320, 0, 192, 64); plaster(c); beam(c, -2, 3, 194, 3, 6); beam(c, -2, 60, 194, 60, 8)
for i in range(6):
    cx = 16 + 32 * i; p = ogive(cx, 21, 9, 55); c.poly(ogive(cx, 26, 6, 56), mul(WOOD, 1.05)); k = i % 3; a, b, e = GEM[k], GEM[(k + 2) % 5], GEM[3]
    def glass(o):
        o.rect(cx - 13, 5, cx + 13, 56, a, None); o.poly([(cx, 13), (cx + 9, 34), (cx, 54), (cx - 9, 34)], e, INK, .8); o.poly([(cx, 24), (cx + 5, 34), (cx, 44), (cx - 5, 34)], b, INK, .8); o.disc(cx, 34, 1.8, (250, 226, 150), INK, .5)
        for y in (20, 48): [o.disc(cx + s * 8, y, 2.6, b, INK, .6) for s in (-1, 1)]
    c.clip(p, glass); c.poly(p, None, INK, 1.1)
[beam(c, x, 0, x, 64, 5.5) for x in range(0, 193, 32)]; c.done()
c = Cell(320, 64, 96, 64); plaster(c)      # three lights in one frame
beam(c, -2, 3, 98, 3, 6); beam(c, -2, 60, 98, 60, 7); [arched(c, x, 20, 11, 50, True) for x in (19, 48, 77)]; [beam(c, x, 0, x, 64, 4) for x in (2, 33.5, 62.5, 94)]; c.done()
c = Cell(416, 64, 96, 64); c.rect(0, 0, 96, 64, WOOD, None)      # bay window
[(light(c, x, 7, x + 26, 50), c.clip([(x, 7), (x + 26, 7), (x + 26, 50), (x, 50)], lambda o: leads(o, x, 7, x + 26, 50, 6)), c.rect(x, 7, x + 26, 50, None, INK, 1.1)) for x in (4, 35, 66)]
beam(c, -2, 3, 98, 3, 6); beam(c, -2, 57, 98, 57, 10); c.done()

def storey(x, y, inside, w=128):
    c = Cell(x, y, w, 96); plaster(c); inside(c); [beam(c, a, -2, a, 98, 7) for a in range(0, w + 1, 64)]; beam(c, -2, 3, w + 2, 3, 7); beam(c, -2, 92, w + 2, 92, 8.5); c.done()
def s_arch(c):
    beam(c, 2, 66, 126, 66, 4.5); arched(c, 32, 17, 20, 60); [beam(c, 32 + s * 15, 6, 32 + s * 15, 88, 4.5) for s in (-1, 1)]; curve(c, 68, 34, 84, 7, 72, 14, 5); curve(c, 124, 34, 108, 7, 120, 14, 5)
def s_lit(c):
    beam(c, 2, 63, 62, 63, 4.5); lit(c, 17, 17, 47, 54, 2, 0, True); [beam(c, 32 + s * 21, 6, 32 + s * 21, 90, 4) for s in (-1, 1)]; [(beam(c, 12 + 14 * k, 66, 24 + 14 * k, 87, 2.6), beam(c, 24 + 14 * k, 66, 12 + 14 * k, 87, 2.6)) for k in (0, 1, 2)]
    beam(c, 96, 5, 96, 90, 5); beam(c, 70, 88, 92, 34, 5); beam(c, 122, 88, 100, 34, 5)
def s_hall(c):
    beam(c, 3, 60, 61, 60, 4); lit(c, 20, 18, 44, 54, 2, 2); beam(c, 6, 88, 20, 62, 4.5); beam(c, 58, 88, 44, 62, 4.5); c.rect(80, 17, 112, 90, mul(WOOD, .8)); c.rect(84, 21, 108, 90, mul(WOOD, 1.12)); [c.line([(x, 21), (x, 90)], INK, .8) for x in (92, 100)]; c.disc(104, 56, 1.6, IRON, INK, .6)
storey(0, 128, s_arch); storey(128, 128, s_lit); storey(256, 128, s_hall)

# Arcade of a gallery, cut out: posts, round arches, crossed rail. Two bays.
c = Cell(384, 128, 128, 96); c.rect(-1, 0, 129, 7, WOOD); c.rect(-1, 89, 129, 97, WOOD); c.rect(-1, 57, 129, 62, PALE)
for x in (0, 64):
    a = [(x + 32 - 27 * math.cos(math.pi * k / 12), 33 - 24 * math.sin(math.pi * k / 12)) for k in range(13)]
    c.poly([(x + 2, 6), (x + 2, 40)] + [(x + 5, 40)] + a[:7] + [(x + 32, 6)], mul(WOOD, 1.06), INK, 1); c.poly([(x + 62, 6), (x + 62, 40), (x + 59, 40)] + a[:5:-1] + [(x + 32, 6)], mul(WOOD, 1.06), INK, 1)
    [(beam(c, x + 5 + 18.5 * k, 63, x + 22 + 18.5 * k, 88, 2.8, PALE), beam(c, x + 22 + 18.5 * k, 63, x + 5 + 18.5 * k, 88, 2.8, PALE)) for k in range(3)]
[beam(c, x, 0, x, 96, 7) for x in (0, 64, 128)]; c.done()

# Gables
def braces(c, *lines):
    for s in (0, 1): f = lambda v: 160 - v if s else v; [beam(c, f(a), b, f(d), e, t) for a, b, d, e, t in lines]
c = Cell(0, 224, 160, 112); plaster(c); beam(c, 80, -4, 80, 24, 6); beam(c, 44, 34, 116, 34, 5.5); beam(c, 58, 78, 102, 78, 5); braces(c, (56, 30, 56, 104, 6)); [beam(c, x, 80, x, 104, 4) for x in (66, 75, 85, 94)]
for s in (0, 1): f = lambda v: 160 - v if s else v; curve(c, f(52), 56, f(18), 104, f(28), 60, 6)
arched(c, 80, 30, 40, 72); beam(c, 80, 40, 80, 72, 2); beam(c, -2, 107, 162, 107, 10); c.done()
c = Cell(160, 224, 160, 112); plaster(c); beam(c, 80, -4, 80, 44, 6.5); beam(c, 42, 44, 118, 44, 6); beam(c, 6, 84, 154, 84, 5); braces(c, (52, 40, 52, 104, 6), (26, 66, 26, 104, 5.5))
for s in (0, 1): f = lambda v: 160 - v if s else v; curve(c, f(62), 42, f(78), 8, f(78), 30, 5)
lit(c, 66, 52, 94, 76, 2, 0, True); beam(c, -2, 107, 162, 107, 10); c.done()
c = Cell(320, 224, 160, 112); plaster(c); beam(c, 80, -4, 80, 30, 7); braces(c, (56, 44, 56, 104, 6), (54, 102, 30, 66, 6), (28, 84, 28, 104, 5))      # round window under carved boards
c.disc(80, 66, 21, mul(WOOD, 1.1), INK, 1.4); c.disc(80, 66, 16, GLASS, INK, 1.2); [c.line([(80, 66), (80 + 16 * math.cos(t), 66 + 16 * math.sin(t))], WOOD, 2.2) for t in [math.pi * k / 4 for k in range(8)]]; c.disc(80, 66, 5, mul(WOOD, 1.2), INK, 1)
for s in (0, 1):
    for k in range(8): x, y = 74 - k * 9.6, 8 + k * 13.4; x = 160 - x if s else x; c.disc(x + (6 if s == 0 else -6), y + 5, 6.4, mul(WOOD, 1.1), INK, 1.1)
    for k in range(8): x, y = 74 - k * 9.6, 8 + k * 13.4; x = 160 - x if s else x; c.disc(x + (6 if s == 0 else -6), y + 5, 2, mul(WOOD, .7))
beam(c, -2, 107, 162, 107, 10); c.done()

c = Cell(0, 336, 128, 40); c.rect(-1, 2, 129, 8, PALE); c.rect(-1, 33, 129, 40, WOOD)      # plain railing, cut out
[c.rect(x - 1.7, 8, x + 1.7, 33, mul(PALE, ran(.92, 1.08)), INK, .9) for x in range(8, 128, 11)]; c.done()
c = Cell(0, 376, 80, 88); stone_arch(c, 40, 54, 13, 88, 11); p = round_(40, 54, 13, 88)      # cellar with casks
def casks(o):
    o.rect(0, 0, 80, 88, (58, 50, 50), None); o.rect(0, 0, 80, 34, (76, 68, 64), None)
    for x, y in ((27, 76), (53, 76), (40, 54)): o.disc(x, y, 12.6, mul(WOOD, .8), INK, 1.4); o.disc(x, y, 10, PALE, INK, 1); [o.line([(x + d, y - 9), (x + d, y + 9)], mul(PALE, .66), .9) for d in (-5, 0, 5)]; o.disc(x, y + 3, 1.6, INK)
c.clip(p, casks); c.poly(p, None); c.done()
c = Cell(80, 376, 96, 112); stone_arch(c, 48, 66, 15, 112, 14, 11); p = round_(48, 66, 15, 112)      # double door
c.clip(p, lambda o: (o.rect(0, 0, 96, 112, mul(WOOD, 1.14), None), [o.line([(x, 0), (x, 112)], INK, .9) for x in (24, 32, 40, 56, 64, 72)])); c.poly(p, None); c.line([(48, 15), (48, 112)], INK, 2)
for y in (46, 94): [(c.rect(min(a, b), y - 2, max(a, b), y + 2, IRON, INK, .8), c.poly([(b, y - 4), (b + (5 if b < 48 else -5), y), (b, y + 4)], IRON, INK, .8)) for a, b in ((16, 38), (80, 58))]
[c.disc(x, 72, 3.2, None, IRON, 1.4) for x in (42, 54)]; c.done()
c = Cell(176, 336, 64, 64); lit(c, 7, 7, 57, 55, 2, 0, True)      # coloured panes with a lamp behind them
for i in range(5):
    for j in range(5):
        x, y = 12 + i * 10, 12 + j * 10
        if (i + j) % 2 == 0: c.poly([(x, y - 5), (x + 5, y), (x, y + 5), (x - 5, y)], [(240, 140, 70), (255, 226, 140), (214, 196, 110), (236, 116, 70)][(i * 2 + j) % 4], (150, 98, 52), .6)
beam(c, 32, 7, 32, 55, 2.4); c.done()
c = Cell(128, 336, 48, 40); lit(c, 6, 6, 42, 32, 2, 1); c.done()      # low window
c = Cell(240, 336, 48, 64); lit(c, 7, 6, 41, 54, 2, 3); c.done()      # window with small panes
c = Cell(288, 336, 64, 72); c.rect(4, 2, 60, 13, STONE); c.rect(2, 60, 62, 71, mul(STONE, 1.08))      # window between stone lintels
[c.rect(x, y, x + 10, y + 12, mul(STONE, ran(.94, 1.1)), INK, .9) for x in (5, 49) for y in (13, 25, 37, 49)]; c.rect(15, 13, 49, 60, WOOD); c.rect(18, 16, 46, 57, GLASS, INK, 1); c.poly([(18, 50), (40, 16), (46, 16), (46, 22), (24, 57), (18, 57)], mul(GLASS, 1.25), None); [beam(c, x, 16, x, 57, 2) for x in (27, 37)]; [c.line([(18, y), (46, y)], WOOD, 1.6) for y in (30, 43)]; c.done()
c = Cell(352, 336, 96, 112); p = round_(48, 92, 3, 111)      # arched dormer: a door behind a small balcony
def loggia(o):
    o.rect(0, 0, 96, 112, mul(PLASTER, .86), None); o.poly(round_(48, 34, 38, 100), mul(WOOD, .82)); o.poly(round_(48, 27, 43, 100), mul(WOOD, 1.1)); [o.line([(x, 44), (x, 100)], INK, .8) for x in (42, 48, 54)]; o.disc(57, 72, 1.5, IRON)
    beam(o, 2, 34, 94, 34, 6); beam(o, 48, 4, 48, 34, 5); beam(o, 46, 34, 22, 10, 4.5); beam(o, 50, 34, 74, 10, 4.5)
    o.rect(0, 72, 96, 77, PALE); [o.poly([(x - 2, 77), (x + 2, 77), (x + 1.4, 82), (x + 4, 90), (x + 1.6, 98), (x + 2, 102), (x - 2, 102), (x - 1.6, 98), (x - 4, 90), (x - 1.4, 82)], mul(PALE, 1.05), INK, .9) for x in range(14, 90, 11)]; o.rect(0, 102, 96, 112, WOOD)
    [beam(o, x, 34, x, 112, 7) for x in (6, 90)]
c.clip(p, loggia); c.line([(48 - 44 * math.cos(math.pi * k / 16), 49 - 44 * math.sin(math.pi * k / 16)) for k in range(17)], INK, 7); c.line([(48 - 44 * math.cos(math.pi * k / 16), 49 - 44 * math.sin(math.pi * k / 16)) for k in range(17)], WOOD, 5); c.done()
# Sides of the stair tower
for x, lamp in ((448, 0), (176, 1)):
    c = Cell(x, 400 if lamp else 336, 64, 112); plaster(c); beam(c, 2, 26, 62, 26, 5); beam(c, 2, 82, 62, 82, 5)
    if lamp: lit(c, 20, 34, 44, 72, 1, 0, True); [beam(c, 32 + s * 17, 26, 32 + s * 17, 82, 4) for s in (-1, 1)]
    else: beam(c, 5, 79, 59, 29, 5.5); beam(c, 59, 79, 5, 29, 5.5)
    [beam(c, a, -2, a, 114, 9) for a in (0, 64)]; beam(c, -2, 3, 66, 3, 7); beam(c, -2, 108, 66, 108, 9); c.done()
c = Cell(240, 408, 96, 104); plaster(c); [beam(c, x, 0, x, 104, 6) for x in (0, 96)]; beam(c, -2, 4, 98, 4, 7); beam(c, -2, 98, 98, 98, 9); beam(c, 4, 90, 40, 12, 5); beam(c, 92, 90, 56, 12, 5); c.done()      # panel with braces
finish(9, 1)
