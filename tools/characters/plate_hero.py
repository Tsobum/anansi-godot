# The chunky plate hero, as parts that can be swapped: body, head (shared face), hair, helmet, sword. Three levels: near, raid, far.
#   python3 tools/characters/plate_hero.py     writes assets/characters/plate_hero.glb (one node per part and level, on the skeleton of rig.py)
# Show Sheath always, and Sword (on the back) or Drawn (in the right hand).
# Units while building: hundredths of the picture, 15.9 high, feet at 0, facing +z, his left is +x. Written at 1.6 high.
import os, sys, json, struct, math
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rig
from paint import CUT, SHAPE, FACE, TORSO, BLADE, N, WING, CHEEK, TAIL, TABARD
OUT = os.path.dirname(os.path.abspath(__file__)) + '/../../assets/characters/plate_hero'
V = lambda *a: np.array(a, float)
CELL = {**{k: v[:4] for k, v in CUT.items()}, **{k: v[:4] for k, v in SHAPE.items()}, 'face': FACE, 'torso': TORSO, 'blade': BLADE}
L = 0      # level
parts = {}
now = None
BIND = None     # which bones the next corners follow


def pick(*a): return a[min(L, len(a) - 1)]
def part(n):
    global now
    now = parts.setdefault(n, {'p': [], 'n': [], 'uv': [], 'c': [], 'b': []})
def bind(f):
    global BIND
    BIND = f
NY = N     # height of the sheet
def cell(n, u, v, inset=2.0):
    x, y, w, h = CELL[n]; u, v = min(max(u, 0), 1), min(max(v, 0), 1)
    return ((x + inset + u * (w - 2 * inset)) / N, (y + inset + v * (h - 2 * inset)) / NY)


def put(tris, uvs, away, smooth=True, dark=0.0):
    """tris: triples of points; away: point or function giving the inside, so that every face looks outward."""
    P, NR, T = [], [], []
    for t, uv in zip(tris, uvs):
        t = [np.asarray(q, float) for q in t]; n = np.cross(t[1] - t[0], t[2] - t[0]); l = np.linalg.norm(n)
        if l < 1e-6: continue
        m = sum(t) / 3; o = m - (away(m) if callable(away) else away)
        if n @ o < 0: t = [t[0], t[2], t[1]]; uv = [uv[0], uv[2], uv[1]]; n = -n
        P.append(t); NR.append(n); T.append(uv)
    near = {}
    if smooth:
        for t, n in zip(P, NR):
            for q in t: near.setdefault(tuple(np.round(q, 3)), []).append(n)
    for t, n, uv in zip(P, NR, T):
        u = n / np.linalg.norm(n)
        for q, w in zip(t, uv):
            k = u
            if smooth:
                s = sum((m for m in near[tuple(np.round(q, 3))] if m @ u / np.linalg.norm(m) > 0.45), np.zeros(3)); k = s / np.linalg.norm(s)
            now['p'].append(q); now['n'].append(k); now['uv'].append(w); now['c'].append(1.0 - dark); now['b'].append(rig.four(BIND(q)))


def grid(pts, uvf, away, closed=False, smooth=True, dark=0.0):
    """pts[row][col]; uvf(col 0..1, row 0..1)."""
    T, U = [], []; R = len(pts); C = len(pts[0])
    for i in range(R - 1):
        for j in range(C - 1 if not closed else C):
            k = (j + 1) % C; a, b, c, d = pts[i][j], pts[i][k], pts[i + 1][k], pts[i + 1][j]; e = C if closed else C - 1
            q = [uvf(j / e, i / (R - 1)), uvf((j + 1) / e, i / (R - 1)), uvf((j + 1) / e, (i + 1) / (R - 1)), uvf(j / e, (i + 1) / (R - 1))]
            T += [(a, b, c), (a, c, d)]; U += [(q[0], q[1], q[2]), (q[0], q[2], q[3])]
    put(T, U, away, smooth, dark)


def ring(c, rx, rz, a0, a1, n, sq=2.0, basis=None, end=True):
    """Points round c; angle 0 is the front (+z), 90 his left (+x)."""
    out = []
    for i in range(n + (1 if end else 0)):
        a = math.radians(a0 + (a1 - a0) * i / n); s, k = math.sin(a), math.cos(a); r = (abs(s) ** sq + abs(k) ** sq) ** (-1 / sq); q = V(s * r * rx, 0, k * r * rz)
        out.append(np.asarray(c, float) + (q if basis is None else basis @ q))
    return out


def tube(line, rad, n, name, flat=1.0, caps=True, rep=1, dark=0.0, up=V(0, 0, 1)):
    rows = []
    for i, p in enumerate(line):
        d = line[min(i + 1, len(line) - 1)] - line[max(i - 1, 0)]; d = d / np.linalg.norm(d); s = np.cross(d, up); s /= np.linalg.norm(s); t = np.cross(s, d)
        rows.append([p + (s * math.cos(2 * math.pi * j / n) + t * math.sin(2 * math.pi * j / n) * flat) * rad[i] for j in range(n)])
    f = (lambda u, v: cell(name, v, abs((u * 2 * rep) % 2 - 1))) if name in ('sheath', 'grip', 'belt', 'blade', 'arrow') else (lambda u, v: cell(name, abs((u * 2 * rep) % 2 - 1), v))
    def mid(m):
        best = min(range(len(line) - 1), key=lambda i: np.linalg.norm(m - (line[i] + line[i + 1]) / 2)); a, b = line[best], line[best + 1]; t = min(max((m - a) @ (b - a) / ((b - a) @ (b - a)), 0.02), .98); return a + (b - a) * t
    grid(rows, f, mid, True, n > 4, dark)
    if caps:
        for r, p, o in ((rows[0], line[0], line[1]), (rows[-1], line[-1], line[-2])):
            if np.linalg.norm(r[0] - p) > .04: fan(r, name, o, dark)


def fan(r, name, away, dark=0.0):
    c = sum(r) / len(r); n = len(r); at = lambda j: cell(name, .5 + .45 * math.cos(2 * math.pi * j / n), .5 + .45 * math.sin(2 * math.pi * j / n))
    put([(r[j], r[(j + 1) % n], c) for j in range(n)], [(at(j), at(j + 1), cell(name, .5, .5)) for j in range(n)], away, False, dark)


def ears(o):
    """Triangles of a simple outline."""
    idx = list(range(len(o))); area = sum(o[i][0] * o[(i + 1) % len(o)][1] - o[(i + 1) % len(o)][0] * o[i][1] for i in range(len(o))); s = 1 if area > 0 else -1; out = []
    cr = lambda a, b, c: ((b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0])) * s
    while len(idx) > 3:
        best = None
        for k in range(len(idx)):
            a, b, c = idx[k - 1], idx[k], idx[(k + 1) % len(idx)]
            if cr(o[a], o[b], o[c]) <= 0 or any(cr(o[a], o[b], o[q]) >= 0 and cr(o[b], o[c], o[q]) >= 0 and cr(o[c], o[a], o[q]) >= 0 for q in idx if q not in (a, b, c)): continue
            l = np.hypot(o[a][0] - o[c][0], o[a][1] - o[c][1]); best = min(best or (1e9,), (l, k, a, b, c))
        if best is None: break
        out.append(best[2:]); idx.pop(best[1])
    return out + [tuple(idx)]


def plate(name, outline, place, thick, away):
    """A flat shape cut out of the picture: place(u, v) gives its spot (u, v 0..1 in the box of the outline), thick its thickness."""
    x0, y0, x1, y1 = min(v[0] for v in outline), min(v[1] for v in outline), max(v[0] for v in outline), max(v[1] for v in outline)
    uv = [((a - x0) / (x1 - x0), (b - y0) / (y1 - y0)) for a, b in outline]; A = [np.asarray(place(*q), float) for q in uv]; B = [np.asarray(place(*q), float) + thick for q in uv]; T = [cell(name, *q, 3) for q in uv]; c = sum(A) / len(A) + thick / 2
    for t in ears(outline):
        put([[A[i] for i in t]], [[T[i] for i in t]], A[t[0]] + thick, False); put([[B[i] for i in t]], [[T[i] for i in t]], B[t[0]] - thick, False)
    if L < 1:
        for i in range(len(A)):
            j = (i + 1) % len(A); e = B[j] - A[i]; g = (A[i] + A[j]) / 2; ox, oy = uv[j][1] - uv[i][1], uv[i][0] - uv[j][0]; eps = .01; inn = np.asarray(place((uv[i][0] + uv[j][0]) / 2 + ox * eps, (uv[i][1] + uv[j][1]) / 2 + oy * eps), float)
            sg = 1 if sum(o1[0] * o2[1] - o2[0] * o1[1] for o1, o2 in zip(uv, uv[1:] + uv[:1])) > 0 else -1
            ins = g - (inn - g) * 50 * sg
            put([(A[i], A[j], B[j]), (A[i], B[j], B[i])], [(T[i], T[j], T[j]), (T[i], T[j], T[i])], ins, False, .25)


def gem(c, r, out, name='pauldron', h=.45):
    """A square stud with a point: brooches, studs."""
    out = out / np.linalg.norm(out); s = np.cross(V(0, 1, 0), out); s /= np.linalg.norm(s); t = np.cross(out, s); q = [c + s * r, c + t * r, c - s * r, c - t * r]; tip = c + out * r * h
    b = [(.47, .5), (.31, .27), (.16, .5), (.31, .87)]
    put([(q[i], q[(i + 1) % 4], tip) for i in range(4)], [(cell(name, *b[i]), cell(name, *b[(i + 1) % 4]), cell(name, .31, .5)) for i in range(4)], c - out, False)


def box(c, s, basis, name, side=None):
    P = lambda x, y, z: c + basis @ (V(x, y, z) * s / 2); side = side or name
    F = lambda a, b, d, e, n, w: put([(a, b, d), (a, d, e)], [(cell(n, 0, 0), cell(n, 1, 0), cell(n, 1, 1)), (cell(n, 0, 0), cell(n, 1, 1), cell(n, 0, 1))], c, False, w)
    F(P(-1, 1, 1), P(1, 1, 1), P(1, -1, 1), P(-1, -1, 1), name, 0)
    for a, b in (((-1, -1), (-1, 1)), ((1, 1), (1, -1))): F(P(a[0], 1, a[1]), P(b[0], 1, b[1]), P(b[0], -1, b[1]), P(a[0], -1, a[1]), side, .15)
    F(P(-1, 1, -1), P(1, 1, -1), P(1, 1, 1), P(-1, 1, 1), side, 0); F(P(-1, -1, 1), P(1, -1, 1), P(1, -1, -1), P(-1, -1, -1), side, .4)


def axes(z, up=V(0, 1, 0)):
    z = z / np.linalg.norm(z); x = np.cross(up, z); x /= np.linalg.norm(x); return np.stack([x, np.cross(z, x), z], 1)


# ---------------------------------------------------------------- body
CHEST = [(5.3, 1.98, 1.45), (6.3, 2.15, 1.62), (7.3, 2.48, 1.86), (8.3, 2.5, 1.8), (9.2, 1.6, 1.3)]


def chest(a, y, off=0.0):
    ys = [c[0] for c in CHEST]; return ring((0, y, 0), np.interp(y, ys, [c[1] for c in CHEST]) + off, np.interp(y, ys, [c[2] for c in CHEST]) + off, a, a, 1, 2.3)[0]


def ribbon(way, w, name, off=.1):
    rows = []; 
    for i, (a, y) in enumerate(way):
        p = chest(a, y, off); q = chest(*way[min(i + 1, len(way) - 1)], off) - chest(*way[max(i - 1, 0)], off); o = p - V(0, y, 0); o /= np.linalg.norm(o); s = np.cross(q, o); s /= np.linalg.norm(s); rows.append([p + s * w / 2, p + s * w * .25 + o * .07, p - s * w * .25 + o * .07, p - s * w / 2] if L == 0 else [p + s * w / 2, p - s * w / 2])
    grid(rows, lambda u, v: cell(name, v, u), lambda m: V(0, m[1], 0), smooth=False)


def skirt():
    top, bot = (5.35, 2.02, 1.5), (3.42, 3.02, 2.35)
    bind(rig.skirt); pan = [(15, 66, 0), (66, 112, 0), (112, 164, 1)] if L < 2 else []
    for s in (1, -1):
        for a0, a1, back in pan:
            n = pick(3, 1); rows = []
            for k in range(pick(3, 2)):
                t = k / pick(2, 1); out = .10 * math.sin(math.pi * t); low = lambda a: .22 * math.sin(math.radians(min(abs(a) * 1.0, 180)))
                rows.append([ring((0, top[0] + (bot[0] - top[0]) * t - low(a) * t, 0), top[1] + (bot[1] - top[1]) * t + out, top[2] + (bot[2] - top[2]) * t + out, s * a, s * a, 1, 2.2)[0] for a in np.linspace(a0, a1, n + 1)])
            grid(rows, (lambda u, v: cell('scales', u, v)) if not back else (lambda u, v: cell('scales', 1 - u, v)), lambda m: V(0, m[1] + .6, 0), smooth=True)
    if L == 2:
        grid([ring((0, y, 0), a, b, 45, 405, 4, 2, None, False) for y, a, b in (top, bot)], lambda u, v: cell('scales', abs((u * 4) % 2 - 1), v), lambda m: V(0, m[1] + .6, 0), True, False)
    if L < 2:     # the cloths in front and behind
        for s in (1, -1):
            bind(rig.cloth('ClothFront' if s > 0 else 'ClothBack')); z0, z1 = 1.56 * s, 2.62 * s; f = lambda x, y, d=0: V(x, y, z0 + (z1 - z0) * (5.3 - y) / 2.6 + d * s)
            g = [f(.9 * s, 5.3), f(-.9 * s, 5.3), f(-1.08 * s, 3.3), f(0, 2.66), f(1.08 * s, 3.3)]; t = [(.95, 0), (.05, 0), (.03, .75), (.5, .97), (.97, .75)]
            put([(g[0], g[1], g[2]), (g[0], g[2], g[4]), (g[4], g[2], g[3])], [[cell('tabard', *t[i]) for i in q] for q in ((0, 1, 2), (0, 2, 4), (4, 2, 3))], V(0, 5, 0), False)


def leg(s):
    K = '.L' if s > 0 else '.R'; bind(rig.leg(K)); x = 1.62 * s; n = pick(8, 5, 3); P = lambda y, r, z=0.0, dx=0.0: ring((x + dx * s, y, z), r, r * .95, 0, 360, n, 2, None, False)
    mir = lambda name, r=2: (lambda u, v: cell(name, abs((u * r) % 2 - 1), v))
    if L == 2:
        grid([P(4.0, 1.0), P(.05, .95, .2)], mir('shin'), lambda m: V(x, m[1], 0), True); return
    grid([P(4.6, 1.02, 0, -.35), P(2.75, 1.3, .06), P(2.05, .84)] if L == 0 else [P(4.2, 1.1, 0, -.3), P(2.1, 1.12)], mir('pants', 4), lambda m: V(x, m[1], 0), True, dark=.05)
    bind(rig.only('Calf' + K)); A = lambda y, r, z=0.0, h=180: [q for q in ring((x, y, z), r, r * 1.04, -h, h, pick(8, 4), 2.2)]
    g = [A(2.22, .84, .05), A(1.45, .86, .05), A(.62, 1.0, .08)] if L == 0 else [A(2.2, .9, 0, 180), A(.6, 1.0, .05, 180)]
    grid(g, lambda u, v: cell('shin', .12 + .76 * abs((u * 2 + .5) % 2 - 1), v), lambda m: V(x, m[1], -.1))
    if L == 0: grid([A(1.98, .92), A(1.72, .92)], lambda u, v: cell('belt', abs((u * 2) % 2 - 1), v), lambda m: V(x, m[1], 0))
    # knee: a hexagon with a ridge
    bind(lambda q: {'Calf' + K: .55, 'Thigh' + K: .45}); k = [V(x - .78, 2.75, .92), V(x, 3.12, 1.3), V(x + .78, 2.75, .92), V(x + .74, 2.1, .84), V(x, 1.78, 1.12), V(x - .74, 2.1, .84)]; c = V(x, 2.5, 1.62); t = [(.03, .35), (.5, 0), (.97, .35), (.95, .85), (.5, 1), (.05, .85)]
    put([(k[i], k[(i + 1) % 6], c) for i in range(6)], [(cell('knee', *t[i]), cell('knee', *t[(i + 1) % 6]), cell('knee', .5, .5)) for i in range(6)], V(x, 2.4, .2), False)
    # boot: rows from heel to toe
    bind(rig.only('Foot' + K)); B = [(-.95, .55, .62), (-.55, .84, .92), (.35, .9, .92), (1.15, .92, .66), (1.62, .6, .34)] if L == 0 else [(-.9, .7, .8), (.4, .9, .85), (1.6, .66, .38)]
    m_ = pick(6, 2); rows = [[V(x + w * math.cos(math.pi * j / m_), 0.02 + h * math.sin(math.pi * j / m_) ** .8, z) for j in range(m_ + 1)] for z, w, h in B]
    grid(rows, lambda u, v: cell('toe', .15 + .7 * u, .12 + .7 * v), lambda q: V(x, .1, min(max(q[2], -.6), 1.0)), dark=.16)
    e = rows[-1]; put([(e[j], e[j + 1], e[0]) for j in range(1, m_)], [(cell('toe', .5, .4), cell('toe', .52, .4), cell('toe', .5, .42))] * (m_ - 1), V(x, .1, 0), False, .1)
    if L == 0:
        e = rows[0]; put([(e[j], e[j + 1], e[0]) for j in range(1, m_)], [(cell('toe', .5, .4), cell('toe', .52, .4), cell('toe', .5, .42))] * (m_ - 1), V(x, .1, 1), False, .2)
        rows = [[V(x + (w + .07) * math.cos(math.pi * j / 6), .1 + (h + .07) * math.sin(math.pi * j / 6) ** .8, z) for j in range(7)] for z, w, h in ((.45, .92, .9), (1.02, .95, .74))]; grid(rows, lambda u, v: cell('lame', u, v), V(x, .1, .4))


def arm(s):
    M = lambda x, y, z: V(x * s, y, z); sh, el, wr = M(2.5, 8.5, 0), M(3.62, 6.65, -.12), M(4.05, 4.95, .12)
    n = pick(7, 4, 3); K = '.L' if s > 0 else '.R'; bind(rig.arm(K))
    if L == 2: tube([sh, M(4.1, 3.6, .2)], [.85, .8], 3, 'vambrace', 1, False); return
    ua = (el - sh) / np.linalg.norm(el - sh); fa = (wr - el) / np.linalg.norm(wr - el)
    if L == 0: tube([sh, el - ua * .42, el + fa * .42, wr], [.84, .78, .72, .62], n, 'pants', 1, False, 2)
    else: tube([sh, el, wr], [.84, .74, .62], n, 'pants', 1, False, 2)
    bind(rig.only('Fore' + K))
    fa = (wr - el) / np.linalg.norm(wr - el); out = M(1, .1, .45); out -= fa * (out @ fa); bs = np.stack([np.cross(-fa, out / np.linalg.norm(out)), -fa, out / np.linalg.norm(out)], 1)
    at = lambda t: el + (wr - el) * t
    R = lambda t, r, h, k: ring(at(t), r, r, -h, h, k, 2, bs)
    if L == 0:
        for t, r, nm in ((.96, .74, 'belt'),): grid([R(t - .07, r, 180, 6), R(t + .07, r, 180, 6)], lambda u, v: cell(nm, u, v), lambda m: at((m - el) @ fa / np.linalg.norm(wr - el)), smooth=True)
    inn = lambda m: el + fa * ((m - el) @ fa)
    grid([R(.16, 1.14, 88, 4), R(.55, .95, 84, 4), R(1.0, 1.04, 88, 4)] if L == 0 else [R(.16, 1.14, 95, 2), R(1.0, 1.04, 95, 2)], lambda u, v: cell('vambrace', u, v), inn)
    if L == 0:
        grid([R(1.0, .94, 74, 4), R(1.42, 1.0, 62, 4)], lambda u, v: cell('cuff', u, v), inn)
        # elbow cop
        bind(lambda q: {'Arm' + K: .45, 'Fore' + K: .55})
        c = el + M(.62, .2, .15); o = M(1, .15, .25); o /= np.linalg.norm(o); b = axes(o); k = [c + b @ V(.7 * math.sin(q), .7 * math.cos(q), 0) for q in np.radians(np.arange(6) * 60)]; tip = c + o * .42; t = [(.5, 0), (.97, .35), (.95, .85), (.5, 1), (.05, .85), (.03, .35)]
        put([(k[i], k[(i + 1) % 6], tip) for i in range(6)], [(cell('knee', *t[i]), cell('knee', *t[(i + 1) % 6]), cell('knee', .5, .5)) for i in range(6)], c - o, False)
    # glove: a palm, a block of curled fingers, a thumb
    h = wr + fa * .62 + M(0, 0, .12); bind(rig.only('Hand' + K))
    if L == 0:
        tube([wr + fa * .1, h, h + fa * .55 + M(-.02, 0, .1)], [.55, .74, .68], 6, 'glove', .82, True, 1, 0, M(1, 0, 0))
        tube([h + fa * .45 + M(.06, 0, .12), h + fa * 1.0 + M(-.05, 0, .16), h + fa * 1.18 + M(-.5, .08, .16)], [.68, .6, .4], 5, 'glove', .8, True, 1, 0, M(1, 0, 0))
        tube([h + M(-.2, .1, .42), h + fa * .5 + M(-.32, 0, .72), h + fa * .92 + M(-.42, 0, .62)], [.28, .3, .2], 4, 'glove')
    else: tube([wr, h + fa * .2, h + fa * 1.1 + M(-.15, 0, .15)], [.5, .78, .5], 4, 'glove', .85, False, 1, 0, M(1, 0, 0))


def pauldron(s):
    M = lambda x, y, z: V(x * s, y, z); up = M(.52, 1, 0); up /= np.linalg.norm(up); x = M(1, -.52, 0); x /= np.linalg.norm(x); b = np.stack([x, up, V(0, 0, 1)], 1); c = M(3.0, 8.05, 0); inn = c - up * .3
    K = '.L' if s > 0 else '.R'; bind(rig.shoulder(K)); n = pick(10, 6, 4); el = pick((0, 28, 58, 90), (0, 48, 90), (0, 90))
    rows = [ring(c + up * 1.55 * math.sin(math.radians(e)), 1.58 * math.cos(math.radians(e)) + .001, 1.7 * math.cos(math.radians(e)) + .001, -90, 270, n, 2.2, b, False) for e in el]
    if L == 0: rows.insert(0, ring(c - up * .16, 1.74, 1.86, -90, 270, n, 2.2, b, False))
    def paint(u, v):     # the studs of the picture sit on the outside
        a = abs(((u * 2 + (0 if s > 0 else 0)) % 2) - 1); return cell('dome2', .1 + .8 * a, .95 - .8 * v) if L == 0 else cell('pauldron', 1 - a, 1 - v)
    if L == 0: grid(rows[:2], lambda u, v: cell('lame', abs((u * 4) % 2 - 1), 1 - v), inn, True); rows = rows[1:]
    grid(rows, paint, inn, True)
    if L == 0:     # studs
        for a, e, r in ((50, 26, .44), (112, 30, .4), (80, 62, .34)): o = ring(V(0, 0, 0), math.cos(math.radians(e)), math.cos(math.radians(e)), a, a, 1, 2.2, b)[0] + up * math.sin(math.radians(e)); q = c + b @ ((b.T @ o) * V(1.56, 1.53, 1.68)); gem(q, r, o)
    if L == 0:
        bind(rig.shoulder(K, .75)); q = c - up * .1 + x * .3; grid([ring(q, 1.3, 1.45, 10, 170, pick(5, 3), 2.2, b), ring(q - up * .78 + x * .08, 1.24, 1.36, 10, 170, pick(5, 3), 2.2, b)], lambda u, v: cell('lame', u, v), q - x)


def scarf():
    bind(rig.only('Chest')); n, m = pick((14, 4), (6, 2), (4, 1)); rows = []
    for k in range(m + 1):
        t = math.radians(-70 + 215 * k / m); rows.append([])
        for i in range(n):
            a = 2 * math.pi * i / n; f = max(0, math.cos(a)); wob = .07 * math.sin(3 * a + k) if L == 0 else 0
            r = 1.72 + .72 * math.cos(t) + wob; y = 8.94 + .72 * math.sin(t) - .62 * f * f + .1 * math.sin(a * 2 + 1); rows[-1].append(V(math.sin(a) * r * 1.03, y, math.cos(a) * r * .93 + .12 * f))
    grid(rows, lambda u, v: cell('scarf', abs((u * 2 + .5) % 2 - 1), .96 - .9 * v), lambda q: V(0, 8.9, 0) + V(q[0], 0, q[2]) / max(np.hypot(q[0], q[2]), .01) * 1.6, True)
    # its tail, blown to his left
    bind(rig.tail)
    U = [(745, 822), (690, 884), (640, 943), (590, 979), (540, 1001), (500, 1016), (440, 1046), (403, 1136)]; D = [(908, 936), (878, 1050), (786, 1212), (700, 1157), (600, 1165), (550, 1080), (478, 1062), (406, 1132)]
    if L: keep = pick(0, (0, 2, 7), (0, 7)); U = [U[i] for i in keep]; D = [D[i] for i in keep]
    x0, y0, x1, y1 = 401, 818, 912, 1216; q = pick(2, 1); front, back, T = [], [], []
    for u, d in zip(U, D):
        front.append([]); T.append([])
        for j in range(q + 1):
            a, b = u[0] + (d[0] - u[0]) * j / q, u[1] + (d[1] - u[1]) * j / q; w = (912 - a) / 511
            front[-1].append(V((965 - a) / 100, (1770 - b) / 100, -2.5 - .8 * w - .28 * math.sin(w * 7 + j * 1.9) * min(1, w * 2.5))); T[-1].append(cell('tail', (a - x0) / (x1 - x0), (b - y0) / (y1 - y0)))
    for side in (1, -1):
        t, uv = [], []
        for i in range(len(front) - 1):
            for j in range(q): A = [(i, j), (i, j + 1), (i + 1, j + 1), (i + 1, j)]; pt = [front[a][b] + V(0, 0, .05 * side) for a, b in A]; c = [T[a][b] for a, b in A]; t += [(pt[0], pt[1], pt[2]), (pt[0], pt[2], pt[3])]; uv += [(c[0], c[1], c[2]), (c[0], c[2], c[3])]
        put(t, uv, lambda m: m - V(0, 0, side), True, 0 if side < 0 else .15)


def body():
    part('Body'); n = pick(14, 6, 4); bind(rig.torso)
    ys = CHEST if L == 0 else [CHEST[0], CHEST[2], CHEST[4]] if L == 1 else [CHEST[0], CHEST[3]]
    grid([ring((0, y, 0), a, b, -180, 180, n, 2.3) for y, a, b in reversed(ys)], lambda u, v: cell('torso', u, v), lambda m: V(0, m[1], 0))
    scarf(); skirt()
    for s in (1, -1): leg(s); arm(s); pauldron(s)
    bind(rig.torso)
    if L == 2: return
    # straps and belts
    if L == 0:
        S = lambda a, b, k: [(a[0] + (b[0] - a[0]) * i / k, a[1] + (b[1] - a[1]) * i / k) for i in range(k + 1)]
        ribbon(S((-44, 8.7), (62, 5.95), 6), .46, 'strap'); ribbon(S((-128, 8.6), (-236, 5.95), 6), .42, 'strap', .13); ribbon(S((-218, 8.2), (-122, 6.0), 6), .40, 'strap', .06)
        p = chest(-9, 7.72, .24); box(p, V(.62, .72, .14), axes(p - V(0, 7.5, 0)) @ np.array([[.86, .5, 0], [-.5, .86, 0], [0, 0, 1.0]]), 'buckle', 'steel')
        for x, y, r in ((.62, 7.35, .42), (-.72, 7.02, .34)): q = chest(math.degrees(math.atan2(x, 1.8)), y, .02); gem(q, r, q - V(0, y - .2, 0))
        for s in (1, -1): gem(V(1.66 * s, 8.12, 1.86), .56, V(.34 * s, .1, 1)); 
    grid([ring((0, y, 0), a, b, -180, 180, pick(14, 6), 2.3) for y, a, b in ((5.82, 2.16, 1.66), (5.2, 2.2, 1.7))], lambda u, v: cell('belt', abs((u * 4) % 2 - 1), v), lambda m: V(0, m[1], 0))
    if L == 0:
        for y, w in ((5.82, 1),): grid([ring((0, y, 0), 2.18, 1.68, -180, 180, 14, 2.3), ring((0, y, 0), 1.95, 1.45, -180, 180, 14, 2.3)], lambda u, v: cell('leather', u, v), V(0, 5.5, 0), dark=.1)
    box(V(0, 5.5, 1.72), V(1.1, 1.0, .22), np.eye(3), 'buckle', 'steel')
    # pouches behind his right hip
    bind(rig.only('Hips'))
    for a, w, y in ((-140, 1.05, 4.95), (-104, .82, 5.0)) if L == 0 else ():
        c = ring((0, y, 0), 2.62, 2.12, a, a, 1)[0]; box(c, V(w, 1.05, .6), axes(V(c[0], 0, c[2] * 1.3)), 'pouch', 'leather')
    # the empty sheath on his left hip
    bind(rig.only('Scabbard'))
    a, b = V(2.72, 5.55, .1), V(3.95, 1.75, -2.2); d = (b - a) / np.linalg.norm(b - a); w = pick(6, 3)
    tube([a, b + d * (0 if L == 0 else .8)], [.42, .33], w, 'sheath', .55, False)
    if L == 0: tube([b - d * .1, b + d * .42, b + d * .95], [.38, .33, .03], w, 'steel', .55, False)
    if L == 0:
        tube([a - d * .22, a + d * .14], [.46, .45], 6, 'steel', .6, False); fan([a - d * .1 + q for q in (V(.3, 0, .2), V(-.3, 0, .2), V(-.3, 0, -.2), V(.3, 0, -.2))], 'leather', a + d, .75)
        for t in (.55, .95): tube([a + d * t, a + d * (t + .16)], [.47, .46], 6, 'leather', .62, False)


# ---------------------------------------------------------------- head, hair, helmet, sword
def head(tall=False):
    """tall: with the forehead, for hair that leaves it open."""
    part('Head'); bind(rig.only('Head')); n = pick(14, 8, 5); R = pick([(12.35, 1.93), (11.2, 2.08), (10.3, 2.06), (9.65, 1.86), (9.2, 1.42), (8.98, .85)], [(12.4, 1.9), (10.3, 2.1), (9.05, 1.2)], [(12.4, 2.0), (9.1, 1.7)])
    if tall: R = [(13.15, 1.5)] + R
    rows = [ring((0, y, 0), r, r * .94, -180, 180, n, 2.35) for y, r in R]; T, U = [], []
    for i in range(len(rows) - 1):
        for j in range(n):
            q = [rows[i][j], rows[i][j + 1], rows[i + 1][j + 1], rows[i + 1][j]]; back = sum(p[2] for p in q) < .8
            uv = [cell('face', (p[0] / 4.2 + .5) if not back else .03 + .05 * (k % 2), (12.54 - p[1]) / 3.64 if not back else .62 + .1 * (k // 2)) for k, p in enumerate(q)]; T += [(q[0], q[1], q[2]), (q[0], q[2], q[3])]; U += [(uv[0], uv[1], uv[2]), (uv[0], uv[2], uv[3])]
    put(T, U, lambda m: V(0, min(max(m[1], 10.2), 11.5), 0)); fan(rows[-1][:-1], 'pants', V(0, 12, 0), .2)


def lockk(root, tip, w, away, bend=V(0, 0, 0), dark=0.0, back=False):
    """A pointed lock of hair with a ridge."""
    d = tip - root; o = (root + tip) / 2 - away; o -= d * (o @ d) / (d @ d); o /= np.linalg.norm(o); s = np.cross(d, o); s /= np.linalg.norm(s); m = root + d * .5 + bend
    a, b, r = root - s * w / 2, root + s * w / 2, root + o * w * .22; ma, mb, mr = m - s * w * .42, m + s * w * .42, m + o * w * .26; h = lambda u, v: cell('hair', u, v)
    c = (w * 7) % .7
    if L: put([(a, tip, r), (r, tip, b)], [(h(c, .1), h(c + .1, .95), h(c + .1, .1)), (h(c + .1, .1), h(c + .1, .95), h(c + .2, .1))], away, False, dark); return
    put([(a, ma, r), (r, ma, mr), (r, mr, b), (b, mr, mb), (ma, tip, mr), (mr, tip, mb)], [(h(c, .05), h(c, .5), h(c + .12, .05)), (h(c + .12, .05), h(c, .5), h(c + .12, .5)), (h(c + .12, .05), h(c + .12, .5), h(c + .25, .05)), (h(c + .25, .05), h(c + .12, .5), h(c + .25, .5)), (h(c, .5), h(c + .12, .97), h(c + .12, .5)), (h(c + .12, .5), h(c + .12, .97), h(c + .25, .5))], away, False, dark)
    if back: put([(a, ma, b), (b, ma, mb), (ma, tip, mb)], [(h(c, .05), h(c, .5), h(c + .25, .05)), (h(c + .25, .05), h(c, .5), h(c + .25, .5)), (h(c, .5), h(c + .12, .97), h(c + .25, .5))], m + o * 5, False, .3)


def hair():
    part('Hair'); H = lambda a, y, r: ring((0, y, 0), r, r * .95, a, a, 1, 2.2)[0]; mid = V(0, 11, 0)
    if L == 2: grid([ring((0, 11.6, 0), 2.35, 2.25, 70, 290, 3), ring((0, 9.7, 0), 2.3, 2.2, 70, 290, 3)], lambda u, v: cell('hair', u, v), mid); return
    # fringe: root angle, root height, tip angle, tip height, width
    for a, y, b, t, w in ([(-58, 12.45, -66, 10.75, 1.0), (-36, 12.5, -44, 11.15, .95), (-14, 12.5, -26, 11.3, .9), (6, 12.5, -3, 10.95, 1.0), (24, 12.5, 17, 11.35, .8), (42, 12.5, 38, 11.15, .95), (60, 12.45, 66, 10.7, 1.0)] if L == 0 else [(-52, 12.4, -60, 10.7, 1.5), (0, 12.5, -6, 10.9, 1.9), (52, 12.4, 60, 10.7, 1.5)]): lockk(H(a, y, 2.2), H(b, t, 2.34), w, mid, (H(b, 11.7, 2.3) - H(a, 11.7, 2.3)) * .1 + V(0, 0, .06))
    for s in (1, -1):     # tufts beside the helmet, curling out
        for a, y, x, t, z, w in ((62, 11.75, 3.3, 11.75, 1.1, .8), (66, 11.2, 3.05, 10.95, 1.05, .75), (98, 11.7, 3.45, 11.45, -.7, .8)) if L == 0 else ((66, 11.6, 3.3, 11.5, 1.0, 1.0),): lockk(H(a * s, y, 2.0), V(x * s, t, z), w, V(0, 11.6, 0), V(0, -.22, 0), 0, True)
    k = pick(8, 3)
    grid([ring((0, y, 0), r, r * .96, 78, 282, k, 2.1) for y, r in (((12.0, 2.15), (10.9, 2.36), (9.9, 2.3)) if L == 0 else ((12.0, 2.2), (10.2, 2.38)))], lambda u, v: cell('hair', abs((u * 2) % 2 - 1), v * .7), lambda m: V(0, m[1], 0))
    m = pick(9, 4)
    for i in range(m): a = 86 + 188 * (i + .5) / m; lockk(H(a, 10.95, 2.4), H(a + (6 if i % 2 else -5), 9.25 + .22 * (i % 2), 2.5), 1.12 if L == 0 else 1.8, V(0, 10.4, 0), V(0, 0, 0))


def helmet():
    part('Helmet'); c = V(0, 12.6, 0); n = pick(16, 8, 6); A, B, HI = 2.66, 2.8, 2.62
    el = pick((0, 24, 48, 70, 90), (0, 42, 90), (0, 90)); rows = [ring((0, 12.6 + HI * math.sin(math.radians(e)), 0), A * math.cos(math.radians(e)) + .001, B * math.cos(math.radians(e)) + .001, 0, 360, n, 2.15, None, False) for e in el]
    def dome(u, v): a = (u * 360) % 360; q = abs(((a + 90) % 180) - 90) / 90; return cell('dome2' if L and a > 180 else 'dome', .5 + .5 * q if False else q, 1 - v)
    grid(rows, dome, c - V(0, 1, 0), True)
    # comb over the top, from brow to neck
    if L < 2:
        ts = np.radians(np.linspace(28, 158, pick(8, 3))); mid, l, r = [], [], []
        for t in ts: q = V(0, 12.6 + HI * math.sin(t), B * math.cos(t)); o = V(0, math.sin(t), math.cos(t)); k = .28 + .36 * math.sin(min(1, (t - ts[0]) / (ts[-1] - ts[0]) + .12) * math.pi) ** .7; mid.append(q + o * k); l.append(q + V(.42, 0, 0) - o * .08); r.append(q - V(.42, 0, 0) - o * .08)
        for e, sd in ((l, 1), (r, -1)): grid([mid, e], lambda u, v: cell('dome2', .1 + .5 * v, u), c + V(-3. * sd, 0, 0) * .0, smooth=False, dark=0 if sd > 0 else .06)
    # brow band with the knots: a prow in front
    pk = lambda a: max(0.0, 1 - abs(a) / 78)
    for s in (1, -1):
        ang = np.linspace(0, 82, pick(6, 3, 1) + 1); up, lo, tin, bin_ = [], [], [], []
        for a in ang:
            k = pk(a); r = 2.9 + .55 * k ** 2; P = lambda rr, y: V(math.sin(math.radians(a)) * rr * s, y, math.cos(math.radians(a)) * rr * 1.02); yu, yl = 13.05 + 1.1 * k ** 1.15, 12.12 - .3 * k ** 3
            up.append(P(r - .12, yu)); lo.append(P(r, yl)); tin.append(P(2.35, yu + .05)); bin_.append(P(2.1, yl + .1))
        grid([up, lo], lambda u, v: cell('knot', u, v), V(0, 12.4, 0), smooth=False)
        if L == 0: grid([tin, up], lambda u, v: cell('lame', u, v), V(0, 11, 0)); grid([lo, bin_], lambda u, v: cell('lame', u, v), V(0, 14, 0), dark=.35)
        # neck guard: flares behind
        ang = np.linspace(180, 80, pick(6, 3, 2) + 1); G = [[], [], [], []]
        for a in ang:
            k = max(0, (a - 80) / 100); 
            for g, (r, y) in zip(G, ((2.74, 12.72 + .62 * k ** 3), (2.86, 12.0), (3.16, 10.72 + .1 * k), (2.4, 11.2))): g.append(V(math.sin(math.radians(a)) * r * s, y, math.cos(math.radians(a)) * r * 1.02))
        grid(G[:3] if L == 0 else [G[0], G[2]], lambda u, v: cell('guard', u, v), lambda m: V(0, m[1] + .4, 0)); 
        # cheek guards hang from the discs
        if L < 2:
            K = CHEEK if L == 0 else [CHEEK[i] for i in (0, 1, 3, 4, 5)]
            def on(u, v, s=s): a = math.radians(50 + 44 * u); r = 2.44 + .1 * v; return V(math.sin(a) * r * s, 12.1 - 2.6 * v, math.cos(a) * r)
            plate('cheek', K, on, V(math.sin(1.1) * .16 * s, 0, math.cos(1.1) * .16), None)
        # wing
        W = pick([q for i, q in enumerate(WING) if i not in (1, 5, 12, 16)], [WING[i] for i in (0, 2, 4, 6, 9, 14, 15)], [WING[i] for i in (0, 4, 15)])
        plate('wing', W, lambda u, v, s=s: V((2.92 + .62 * u + .72 * (1 - v)) * s, 11.75 + 3.6 * (1 - v), .35 - 1.75 * u), V(.13 * s, 0, .05), None)
        if L < 2:
            k = pick(9, 5); q = V(2.92 * s, 12.15, .25); f = lambda x, r: [q + V(x * s, r * math.cos(2 * math.pi * i / k), r * .92 * math.sin(2 * math.pi * i / k)) for i in range(k)]
            if L == 0: grid([f(0, .66), f(.34, .62)], lambda u, v: cell('steel', u, v), q, True, dark=.1); fan(f(.34, .62), 'disc', q)
            if L == 0: grid([f(.34, .36), f(.46, .3)], lambda u, v: cell('steel', u, v), q, True); fan(f(.46, .3), 'disc', q)


def hilt(at, x, up=V(0, 0, 1)):
    """Pommel, grip and guard; at(t): t along the sword from the pommel, x: along the guard."""
    n = pick(6, 3, 3)
    if L == 2: tube([at(-.3), at(2.7)], [.3, .3], 3, 'grip', 1, False, 1, 0, up); return
    if L == 1: tube([at(-.4), at(.4)], [.4, .4], 3, 'steel', .8, False, 1, 0, up); tube([at(.3), at(2.7)], [.26, .26], 3, 'grip', 1, False, 1, 0, up); g = at(2.75); tube([g - x * 1.3, g + x * 1.3], [.27, .27], 3, 'steel', .8, False); return
    tube([at(-.42), at(-.12), at(.36), at(.5)], [.16, .4, .36, .2], 4, 'steel', .8, True, 1, 0, up); tube([at(.45), at(2.55)], [.22, .24], n, 'grip', 1, False, 1, 0, up)
    g = at(2.7); d = at(1) - at(0)     # guard: bends towards the blade, wider at its ends
    for s in (1, -1): tube([g, g + x * .8 * s + d * .1, g + x * 1.32 * s + d * .34], [.27, .2, .3], 4, 'steel', .75)

def sword():
    # sheathed on his back: the sheath stays there, the hilt goes when he draws
    a, b = V(4.5, 12.0, -2.0), V(2.6, 8.65, -2.14); d = (b - a) / np.linalg.norm(b - a); at = lambda t: a + d * t; n = pick(6, 4, 3)
    x = np.cross(d, V(0, 0, 1)); x /= np.linalg.norm(x); bind(rig.only('Chest'))
    part('Sheath')
    if L == 2: tube([at(2.4), at(6)], [.3, .3], 3, 'sheath', .7, False)
    elif L == 1: tube([at(2.85), at(6)], [.44, .36], 4, 'sheath', .6, False)
    else:
        tube([at(2.85), at(3.5), at(5.9)], [.44, .46, .36], n, 'sheath', .6, True)
        tube([at(3.35), at(3.62)], [.5, .5], 6, 'leather', .66, False); tube([at(5.7), at(6.1), at(6.5)], [.4, .34, .04], 5, 'steel', .62, False)
    part('Sword'); hilt(at, x)
    # drawn: the same sword with its blade, in the right hand, edge along the forearm
    part('Drawn'); bind(rig.only('Hand.R')); wr = rig.AT['Hand.R']; fa = wr - rig.AT['Fore.R']; fa /= np.linalg.norm(fa); d = V(0, 0, 1); x = fa - d * (fa @ d); x /= np.linalg.norm(x); c = wr + fa * 1.3 + V(.34, 0, .1) - d * 1.55; at = lambda t: c + d * t
    hilt(at, x, np.cross(x, d)); e = pick((2.85, 6.6, 7.5), (2.85, 7.4), (2.6, 7.4)); tube([at(t) for t in e], pick((.5, .43, .03), (.5, .1), (.45, .1)), pick(4, 4, 3), 'blade', .3, False, 1, 0, np.cross(x, d))


# ---------------------------------------------------------------- file
def build():
    global L, parts
    out = {}
    for L, nm in enumerate(('near', 'raid', 'far')):
        parts = {}
        for f in (body, head, hair, helmet, sword): f()
        for p, m in parts.items(): out[p + '_' + nm] = m
        print('STAT', nm, {p: len(m['p']) // 3 for p, m in parts.items()}, 'all', sum(len(m['p']) for m in parts.values()) // 3)
    return out


def save(out):
    done = {}
    for name, m in out.items():
        p = np.array(m['p']) * rig.SCALE; low = np.array(m['p'])[:, 1]; shade = np.array(m['c']) * (0.86 + .14 * np.clip(low / 6, 0, 1)); down = np.array(m['n'])[:, 1]; shade *= 1 - .14 * np.clip(-down, 0, 1)
        rows = np.round(np.hstack([p, np.array(m['n']), np.array(m['uv']), shade[:, None], np.array(m['b'])]), 4); u, inv = np.unique(rows, axis=0, return_inverse=True)
        # which way a corner points as a whole: the outline goes there (kept as the tangent, so that it bends with the body)
        way = {}
        for q, k in zip(np.round(p, 3), np.array(m['n'])): way.setdefault(tuple(q), []).append(k)
        way = {k: sum({tuple(np.round(v, 1)): v for v in vs}.values()) for k, vs in way.items()}; w = np.array([way.get(tuple(q), n_) for q, n_ in zip(np.round(u[:, :3], 3), u[:, 3:6])]); w /= np.maximum(np.linalg.norm(w, axis=1), .01)[:, None]
        done[name] = {'p': u[:, :3], 'n': u[:, 3:6], 'uv': u[:, 6:8], 'shade': u[:, 8], 'way': w, 'b': u[:, 9:], 'idx': inv.ravel()}
    rig.write(OUT + '.glb', done)


if __name__ == '__main__': save(build())
