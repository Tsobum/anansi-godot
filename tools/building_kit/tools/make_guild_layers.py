# Draws layer 45 of the shared sheet, the first of its tenth row: "guild" cells for the thieves' guild (dark and weathered shingles, cracked
# plaster between old beams, pointed and boarded windows, a barred portal, tracery, ivy, torn cloth). Run after the scripts for the thieves'
# houses and before make_watercolour.py; it adds the row when the sheet has none.
# Cell positions match kit/guild_parts.gd. Needs Pillow + numpy.   python3 tools/make_guild_layers.py [PREVIEW.png]
from guild_ink import *

shingles(0, 0, 160, 128, (84, 70, 68), 12, 16, 1, 0)
shingles(160, 0, 160, 128, (150, 84, 62), 10, 13, 3, 0)

# Storeys: plaster between beams. Posts at both sides are half as wide, so that copies meet.
def storey(x, y, inside):
    c = Cell(x, y, 128, 96); plaster(c); inside(c); [beam(c, a, -2, a, 98, 7) for a in (0, 64, 128)]; beam(c, -2, 3, 130, 3, 7); beam(c, -2, 92, 130, 92, 8.5); c.done()
def s_plain(c): beam(c, 4, 88, 58, 10, 5.5); beam(c, 124, 88, 70, 10, 5.5); beam(c, 32, 50, 3, 50, 4.5); beam(c, 96, 50, 125, 50, 4.5)
def s_board(c):
    for x in (0, 64):
        curve(c, x + 3, 48, x + 20, 90, x + 5, 78, 5); curve(c, x + 61, 48, x + 44, 90, x + 59, 78, 5); beam(c, x + 2, 66, x + 62, 66, 4.5); c.rect(x + 19, 16, x + 45, 62, WOOD); c.rect(x + 23, 20, x + 41, 58, NIGHT, INK, 1); beam(c, x + 32, 20, x + 32, 58, 2); beam(c, x + 23, 38, x + 41, 38, 2)
        [board(c, x + 15 + ran(-1, 1), yy + ran(-5, 5), x + 49 + ran(-1, 1), yy + ran(-5, 5), 5.4) for yy in (26, 39, 52)]
def s_lattice(c): [(beam(c, x + 6, 88, x + 18, 64, 4.5), beam(c, x + 58, 88, x + 46, 64, 4.5), beam(c, x + 3, 62, x + 61, 62, 4), pane(c, x + 17, 18, x + 47, 54)) for x in (0, 64)]
def s_gothic(c): [(beam(c, x + 6, 88, x + 20, 68, 4.5), beam(c, x + 58, 88, x + 44, 68, 4.5), gothic(c, x + 32, 19, 19, 68, 3), c.rect(x + 17, 67, x + 47, 71, mul(WOOD, 1.1), INK, 1)) for x in (0, 64)]
storey(320, 0, s_plain); storey(320, 96, s_board); storey(320, 192, s_lattice); storey(320, 288, s_gothic)

# Gables: the picture covers the whole width at its foot and is cut to the roof's outline.
c = Cell(0, 128, 160, 192); plaster(c)
for x in (28, 54, 106, 132): beam(c, x, -4, x, 196, 7)
beam(c, 80, -4, 80, 196, 8); beam(c, -2, 128, 162, 128, 9); beam(c, 20, 76, 140, 76, 7); beam(c, -2, 187, 162, 187, 10)
for s in (0, 1): f = lambda v: 160 - v if s else v; beam(c, f(4), 124, f(26), 92, 5.5); beam(c, f(56), 124, f(78), 92, 5.5); beam(c, f(30), 182, f(4), 146, 5.5); beam(c, f(58), 72, f(76), 40, 5.5)
[c.disc(x, 128, 1.8, IRON, INK, .6) for x in (16, 42, 68, 92, 118, 144)]; [pane(c, x, 142, x + 13, 170, 1) for x in (35, 112)]; c.done()
c = Cell(160, 128, 160, 112); plaster(c); beam(c, 80, -4, 80, 40, 7); beam(c, 40, 40, 120, 40, 6); beam(c, -2, 107, 162, 107, 10); beam(c, 2, 78, 158, 78, 5.5)
for s in (0, 1): f = lambda v: 160 - v if s else v; beam(c, f(52), 38, f(52), 104, 6); beam(c, f(28), 60, f(28), 104, 6); curve(c, f(56), 40, f(79), 6, f(76), 34, 5); curve(c, f(30), 80, f(50), 104, f(34), 98, 5); curve(c, f(2), 104, f(26), 80, f(20), 100, 5)
c.rect(63, 46, 97, 76, WOOD); c.rect(67, 50, 93, 73, NIGHT, INK, 1); beam(c, 80, 50, 80, 73, 2); board(c, 58, 58, 102, 48, 6); board(c, 58, 62, 102, 64, 6); board(c, 59, 74, 101, 71, 6); beam(c, 60, 82, 98, 102, 4.5); beam(c, 98, 82, 60, 102, 4.5); c.done()
c = Cell(160, 240, 160, 112); plaster(c); beam(c, 80, -4, 80, 116, 8); beam(c, 34, 66, 126, 66, 7); beam(c, -2, 107, 162, 107, 10)
for s in (0, 1): f = lambda v: 160 - v if s else v; beam(c, f(76), 62, f(56), 34, 6); beam(c, f(76), 102, f(46), 70, 6); beam(c, f(44), 66, f(44), 104, 6); beam(c, f(40), 100, f(20), 78, 5.5)
c.done()

# Single windows and doors
c = Cell(448, 0, 64, 64); pane(c, 7, 7, 57, 55, 2); beam(c, 7, 24, 57, 24, 2.2); c.done()
c = Cell(448, 64, 64, 72); stone_arch(c, 32, 34, 12, 64, 10); p = round_(32, 34, 12, 64); c.clip(p, lambda o: (o.rect(0, 0, 64, 72, GLASS, None), lattice(o, 0, 0, 64, 72))); c.poly(p, None); beam(c, 32, 12, 32, 64, 2.6); c.rect(1, 63, 63, 71, mul(STONE, 1.1), INK, 1.1); c.done()
c = Cell(448, 136, 64, 72); stone_arch(c, 32, 34, 12, 64, 10); p = round_(32, 34, 12, 64); c.clip(p, lambda o: (o.rect(0, 0, 64, 72, mul(PALE, .72), None), [o.line([(x, 0), (x, 72)], INK, .9) for x in (22, 28, 35, 42)])); c.poly(p, None); board(c, 13, 30, 51, 24, 6); board(c, 13, 38, 51, 45, 6); board(c, 13, 57, 51, 54, 6); c.rect(1, 63, 63, 71, mul(STONE, 1.1), INK, 1.1); c.done()
c = Cell(448, 208, 64, 72); stone_arch(c, 32, 34, 12, 64, 10); p = round_(32, 34, 12, 64); c.clip(p, lambda o: o.rect(0, 0, 64, 72, NIGHT, None)); c.poly(p, None); [c.line([(x, 14), (x, 64)], IRON, 2) for x in (22, 28.6, 35.3, 42)]; [c.line([(15, y), (49, y)], IRON, 2) for y in (30, 47)]; c.rect(1, 63, 63, 71, mul(STONE, 1.1), INK, 1.1); c.done()
c = Cell(0, 320, 128, 96)                                          # three pointed windows in one frame
c.rect(3, 86, 125, 95, WOOD); gothic(c, 25, 24, 28, 87, 4); gothic(c, 103, 24, 28, 87, 4); gothic(c, 64, 38, 8, 87, 5); c.done()
c = Cell(128, 352, 64, 96); gothic(c, 32, 46, 9, 88, 4, 4.5); c.rect(1, 87, 63, 95, WOOD); c.done()
c = Cell(192, 352, 112, 120); stone_arch(c, 56, 78, 19, 121, 15, 11); p = round_(56, 78, 19, 121)      # portal, barred with planks
c.clip(p, lambda o: (o.rect(0, 0, 112, 120, mul(WOOD, .98), None), [o.line([(x, 0), (x, 120)], INK, 1) for x in range(17, 100, 8)])); c.poly(p, None); c.line([(56, 19), (56, 120)], INK, 2)
board(c, 20, 44, 92, 38, 8); board(c, 19, 62, 94, 60, 7); board(c, 20, 106, 92, 70, 8); board(c, 20, 72, 92, 105, 8); board(c, 19, 112, 94, 113, 8); board(c, 46, 24, 53, 50, 7); c.poly([(48, 0), (64, 0), (62, 20), (50, 20)], mul(STONE, 1.12)); c.done()
c = Cell(448, 288, 64, 96); beam(c, 32, 0, 32, 96, 7); beam(c, 2, 90, 62, 90, 9)      # tracery for the head of a gable, cut out
for s in (0, 1):
    f = lambda v: 64 - v if s else v; beam(c, f(5), 88, f(29), 6, 5); curve(c, f(30), 58, f(11), 84, f(12), 58, 4); curve(c, f(30), 84, f(12), 70, f(22), 66, 3); curve(c, f(30), 40, f(20), 58, f(20), 44, 3); c.disc(f(21), 77, 2.6, mul(WOOD, 1.2), INK, .8)
c.done()
c = Cell(304, 384, 80, 128)                                        # ivy, cut out: thick at the foot, thin above
way = [(40 + 13 * math.sin(k * .7) + (k - 6) * .8, 128 - k * 10.2) for k in range(13)]; c.line(way, (96, 74, 52), 1.8); side = [(way[4], (64, 74)), (way[6], (14, 46)), (way[2], (12, 96)), (way[8], (60, 26))]
for a, b in side: c.line([a, b], (96, 74, 52), 1.3)
def leaves(x, y, r, n):
    for _ in range(n): a, k = ran(0, 6.28), random.random() ** .7; px, py = x + r * k * math.cos(a), y + r * .8 * k * math.sin(a); g = mul(random.choice(LEAF), ran(.86, 1.14)); q = ran(1.7, 3.1); c.poly([(px - q, py), (px, py - q), (px + q, py), (px, py + q * 1.2)], g, mul(g, .6), .5)
for k, (x, y) in enumerate(way): leaves(x, y, max(3.5, 15 - k * 1.0), max(6, 40 - k * 3))
for a, b in side: [leaves(a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t, 6 - 2 * t, 10) for t in (.4, .75, 1)]
c.done()
c = Cell(384, 384, 64, 64); c.rect(1, 1, 63, 63, mul(PALE, .84)); [c.line([(x, 1), (x, 63)], INK, 1) for x in range(9, 60, 9)]; c.line([(32, 1), (32, 63)], INK, 2)      # cellar hatch
for y in (14, 48): [(c.rect(*sorted((x0, x1))[:1], y - 2, max(x0, x1), y + 2, IRON, INK, .8)) for x0, x1 in ((3, 25), (61, 39))]
c.done()
c = Cell(384, 448, 32, 64); c.rect(-1, 1, 33, 5, WOOD, INK, 1); c.poly([(4, 5), (28, 5), (27, 40), (29, 52), (22, 46), (19, 62), (14, 50), (10, 57), (6, 44)], (156, 70, 62)); [c.line([(x, 8), (x + 1, 42)], (128, 52, 50), 1.6) for x in (10, 17, 23)]; c.disc(16, 22, 4.4, (196, 168, 120), INK, .7); c.done()      # torn cloth
c = Cell(0, 416, 128, 40); c.rect(-1, 0, 129, 7, PALE); c.rect(-1, 33, 129, 40, PALE)      # turned balusters, cut out
for k in range(8): x = 16 * k + 8; c.poly([(x - 2.4, 7), (x + 2.4, 7), (x + 1.6, 13), (x + 5, 21), (x + 2, 28), (x + 3, 33), (x - 3, 33), (x - 2, 28), (x - 5, 21), (x - 1.6, 13)], mul(PALE, 1.06), INK, 1)
c.done()
c = Cell(0, 456, 128, 32); c.rect(-1, 0, 129, 11, WOOD); c.line([(0, 4), (128, 4)], mul(WOOD, .8), .8)      # beam with the brackets under it, cut out
for k in range(4): x = 32 * k + 16; c.poly([(x - 4.5, 11), (x + 4.5, 11), (x + 4.5, 22), (x + 2.5, 30), (x - 2.5, 30), (x - 4.5, 22)], mul(WOOD, .92)); c.disc(x, 20, 1.2, INK)
c.done()
c = Cell(0, 488, 128, 24); [c.rect(128 * k / 9 + .8, 0, 128 * (k + 1) / 9 - .8, 22 - (k * 5) % 4, mul((150, 84, 62), ran(.8, 1.2)), INK, 1) for k in range(9)]; c.done()      # lowest row of tiles
c = Cell(128, 448, 64, 64); plaster(c); [beam(c, x, -2, x, 66, 6) for x in (0, 64)]; beam(c, -2, 3, 66, 3, 6); beam(c, -2, 61, 66, 61, 7); beam(c, 4, 57, 60, 8, 5); c.done()      # small panel
c = Cell(416, 448, 32, 64); c.rect(2, 2, 30, 60, WOOD); c.rect(6, 6, 26, 55, NIGHT, INK, 1); beam(c, 16, 6, 16, 55, 2); [board(c, -1, y + s, 33, y - s, 5) for y, s in ((16, 4), (30, -3), (44, 3))]; c.done()      # narrow boarded window

c = Cell(448, 384, 64, 112); stone_arch(c, 32, 42, 11, 113, 10, 9); p = round_(32, 42, 11, 113)      # door, nailed up
c.clip(p, lambda o: (o.rect(0, 0, 64, 113, mul(WOOD, 1.02), None), [o.line([(x, 0), (x, 113)], INK, 1) for x in (18, 25, 32, 39, 46)])); c.poly(p, None); board(c, 13, 42, 51, 37, 7); board(c, 13, 92, 51, 54, 7); board(c, 13, 100, 51, 103, 7); c.disc(46, 72, 2.4, None, IRON, 1.2); c.done()
c = Cell(192, 472, 112, 40); plaster(c); beam(c, -2, 4, 114, 4, 6); beam(c, -2, 36, 114, 36, 6); [beam(c, x, 4, x, 36, 5) for x in (0, 28, 56, 84, 112)]; c.done()      # low band of panels
finish(9)
