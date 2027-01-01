# How heroes hold and use their weapons: our own movements for the arms on top of the library's (moves.py), for blades, heavy weapons, staffs, polearms, bows and crossbows.
# Used by moves.py; the weapons themselves are made by weapons.py.
import math
import numpy as np
import rig
from rig import V, AT, BONES, NAMES, SCALE
unit = lambda v: v / np.linalg.norm(v)
def frame(y, z): y = unit(y); z = unit(z - y * (z @ y)); return np.stack([np.cross(y, z), y, z], 1)
# a hand at rest: fingers (y) and the weapon it holds (z); where the weapon goes through it
FRAMES = {k: frame(AT['Hand' + k] - AT['Fore' + k], V(0, 0, 1)) for k in ('.L', '.R')}
FRAME = FRAMES['.R']
GRIP = {k: AT['Hand' + k] + unit(AT['Hand' + k] - AT['Fore' + k]) * 1.15 + V(-.12 * s, 0, .15) for k, s in (('.L', 1), ('.R', -1))}
NOCK = GRIP['.L'] - FRAMES['.L'][:, 1] * .154 / SCALE     # the middle of the bowstring (weapons.py)
HAND_L, HAND_R = NAMES.index('Hand.L'), NAMES.index('Hand.R')
ease = lambda x: (lambda x: x * x * (3 - 2 * x))(min(max(x, 0.), 1.))


def arm(g, q, k, grip, D, elbow, roll=None):
    """Brings a hand to a place so that its weapon points along D; the elbow points to `elbow`. roll: where its edge looks."""
    s = q['Arm' + k]; A, B = AT['Fore' + k] - AT['Arm' + k], AT['Hand' + k] - AT['Fore' + k]; la, lb = np.linalg.norm(A), np.linalg.norm(B); off = GRIP[k] - AT['Hand' + k]; D = unit(D); f = unit(grip - s)
    for _ in range(12):
        y = f if roll is None else roll; y = y - D * (y @ D); y = unit(y) if np.linalg.norm(y) > .15 else unit(V(0, -1, 0) - D * -D[1]); R = np.stack([np.cross(y, D), y, D], 1) @ FRAMES[k].T; w = grip - R @ off; d = w - s; n = np.linalg.norm(d)
        if n > (la + lb) * .985: w = s + d / n * (la + lb) * .985; n = (la + lb) * .985
        d = unit(w - s); c = (la * la + n * n - lb * lb) / (2 * la * n); e = unit(elbow - d * (elbow @ d)); el = s + d * la * c + e * la * math.sqrt(max(0, 1 - c * c)); f = unit(f * .4 + unit(w - el) * .6)
    bend = -e; g['Arm' + k] = frame(el - s, bend) @ frame(A, V(0, 0, 1)).T; g['Fore' + k] = frame(w - el, bend) @ frame(B, V(0, 0, 1)).T; g['Hand' + k] = R; q['Fore' + k] = el; q['Hand' + k] = w; return w + R @ off


def world(M, clip, i):
    t, Q, H = clip; g, q = {}, {}
    for b in NAMES: a = BONES[b][0]; r = M.mat(Q[b][i]); g[b] = g[a] @ r if a else r; q[b] = q[a] + g[a] @ (AT[b] - AT[a]) if a else H[i] / SCALE
    return g, q
def places(g, q):
    for b in NAMES[1:]: a = BONES[b][0]; q[b] = q[a] + g[a] @ (AT[b] - AT[a])
def pack(M, fps, poses, H, loop):
    n = len(poses); Q = {}
    for b in NAMES:
        a = BONES[b][0]; v = [M.quat((g[a].T if a else np.eye(3)) @ g[b]) for g in poses]
        for i in range(1, n):
            if v[i] @ v[i - 1] < 0: v[i] = -v[i]
        Q[b] = np.array(v)
    H = np.array(H)
    if loop:
        for v in (H, *Q.values()): v[-1] = v[0]
    return np.arange(n) / fps, Q, H


# standing and walking: for each hand where it is (on the chest's own scale), where the weapon points, where the elbow points
OUT_R, OUT_L = V(-.8, -.6, -.5), V(.8, -.6, -.5)
CALM = {'blade': {'.R': (V(-4.5, 4.9, 1.9), V(-.22, .5, .85), OUT_R)},
        'pair': {'.R': (V(-4.4, 4.9, 2.1), V(.1, .45, .9), OUT_R), '.L': (V(4.4, 4.9, 2.1), V(-.1, .45, .9), OUT_L)},
        'heavy': {'.R': (V(-4.5, 5.9, 2.3), V(-.36, .9, -.34), OUT_R, V(-1, -.3, .5))},
        'pole': {'.R': (V(-4.7, 5.9, 2.5), V(-.03, 1, .03), OUT_R)},
        'bow': {'.L': (V(4.7, 5.0, 1.7), V(.1, .8, .62), OUT_L)},
        'crossbow': {'.R': (V(-2.7, 5.9, 3.1), V(.28, .2, .95), OUT_R, V(0, -1, .2)), '.L': (V(-.9, 6.3, 5.0), V(.5, .2, .4), OUT_L)}}


def calm(M, fps, base, hold):
    poses, H = [], []
    for i in range(len(base[0])):
        g, q = world(M, base, i); C = g['Hips'] if hold == 'pole' else g['Chest']
        for k, (at, D, el, *roll) in CALM[hold].items(): arm(g, q, k, q['Chest'] + C @ (at - AT['Chest']), D if hold == 'pole' else C @ D, C @ el, *roll)
        poses.append(g); H.append(base[2][i])
    return pack(M, fps, poses, H, True)


def keys(K, f):
    """Between keys (frame, *values), eased."""
    for a, b in zip(K, K[1:]):
        if f <= b[0]: t = ease((f - a[0]) / (b[0] - a[0])); return [x + (y - x) * t for x, y in zip(a[1:], b[1:])]
    return list(K[-1][1:])


def act(M, fps, ready, n, pose):
    """A strike while standing: pose(frame) gives how far the chest turns (degrees to his right) and both hands."""
    poses, H = [], []
    for f in range(n + 1):
        g, q = world(M, ready, 0); turn, hands = pose(f); r = M.turn(V(0, 1, 0), -turn); head = g['Head']; part = M.turn(V(0, 1, 0), -turn * .4); flat = lambda b: M.part_of(g[b], .5)
        g['Spine'] = part @ flat('Spine'); g['Chest'] = r @ flat('Chest'); g['Head'] = M.turn(V(0, 1, 0), -turn * .12) @ M.straighten(frame(V(0, 1, 0), V(0, 0, 1)), 1)
        for k in ('.L', '.R'): g['Shoulder' + k] = g['Chest']
        g['Tail'] = g['Chest']; places(g, q); base = V(q['Hips'][0], q['Hips'][1] - 4.6, q['Hips'][2])
        for k, (at, D, el, *roll) in hands.items(): arm(g, q, k, base + at, D, el, *roll)
        poses.append(g); H.append(ready[2][0])
    return pack(M, fps, poses, H, True)


def shoot(f):     # nock, draw, hold, let go
    ready, full, loose = 7, 18, 26; pull = ease((f - ready) / (full - ready)) if f < loose else 0
    if f < ready: r = V(-3.6, 6.2, .6) + (V(-1.0, 7.75, 4.3) - V(-3.6, 6.2, .6)) * ease(f / ready)
    elif f < loose: r = V(-1.0, 7.75, 4.3) + (V(-1.75, 7.9, 1.9) - V(-1.0, 7.75, 4.3)) * pull
    else: r = keys([(loose, V(-1.75, 7.9, 1.9)), (loose + 3, V(-2.7, 7.8, 1.0)), (36, V(-3.6, 6.2, .6))], f)[0]
    return 38, {'.L': (V(-.6, 7.75, 5.5 if f < loose or f > loose + 6 else 5.3), V(-.12, 1, .03), V(.7, -.7, 0)), '.R': (r, V(.3, 1, .2), V(-.8, .1, -.6))}
DRAWN = [1 if 7 <= f < 26 else 0 for f in range(37)]
def cast(f):      # lifts the staff, then sends the spell forward
    at, D, t, l = keys([(0, V(-4.3, 6.0, 2.6), V(0, 1, .05), 0., V(3.4, 6.0, 2.8)), (12, V(-4.0, 8.2, 1.9), V(-.1, 1, -.3), 18., V(2.9, 7.4, 2.6)), (18, V(-2.9, 7.9, 4.2), V(.15, .8, .75), -16., V(1.9, 8.2, 4.6)), (29, V(-2.9, 7.8, 4.2), V(.15, .82, .7), -14., V(2.0, 8.3, 4.6)), (40, V(-4.3, 6.0, 2.6), V(0, 1, .05), 0., V(3.4, 6.0, 2.8))], f)
    return t, {'.R': (at, D, V(-.8, -.6, -.2)), '.L': (l, V(-.2, 1, -.5), V(.8, -.6, -.2))}
def thrust(f):
    at, D, t = keys([(0, V(-3.9, 5.6, 1.6), V(.18, .28, .95), 22.), (9, V(-3.7, 6.3, -.7), V(.2, .1, 1), 40.), (14, V(-2.5, 6.8, 4.4), V(.08, -.02, 1), -22.), (20, V(-2.6, 6.7, 4.2), V(.08, 0, 1), -18.), (32, V(-3.9, 5.6, 1.6), V(.18, .28, .95), 22.)], f); return t, {'.R': (at, D, V(-.8, .2, -.5)), '.L': (at + unit(D) * 3.4 + V(.2, 0, 0), D, V(.8, -.6, 0))}
def bolt(f):
    at, D = keys([(0, V(-2.0, 6.9, 2.7), V(.04, 0, 1)), (8, V(-1.9, 7.7, 2.8), V(.03, .03, 1)), (14, V(-1.9, 7.7, 2.8), V(.03, .03, 1)), (16, V(-1.9, 8.0, 2.2), V(.03, .22, 1)), (24, V(-2.0, 6.7, 2.7), V(.04, -.1, 1)), (36, V(-2.0, 6.9, 2.7), V(.04, 0, 1))], f); return 20, {'.R': (at, D, OUT_R, V(0, -1, 0)), '.L': (at + unit(D) * 2.6 + V(.3, -.3, 0), V(.6, .3, .5), V(.7, -.7, 0))}


def mirror(clip):
    """The same strike with the other hand."""
    t, Q, H = clip; other = lambda b: b[:-1] + ('R' if b[-1] == 'L' else 'L') if b[-2:] in ('.L', '.R') else b; return t, {b: Q[other(b)] * np.array([1, -1, -1, 1]) for b in NAMES}, H * np.array([-1, 1, 1])


def add(M, fps, out):
    """All of them, after the library's movements (the raiders only know those)."""
    for hold in CALM:
        for m in ('idle', 'walk'): out[hold + '_' + m] = calm(M, fps, out[m], hold)
    out['strike_4'] = mirror(out['strike_1'])
    for name, n, pose in (('shoot', 36, shoot), ('cast', 40, cast), ('thrust', 32, thrust), ('bolt', 36, bolt)): out[name] = act(M, fps, out['idle'], n, pose)
