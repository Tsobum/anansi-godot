# The heroes' movements: clips of the Universal Animation Library 1 and 2 (Quaternius, CC0), and for getting hurt and falling KayKit Character Animations (Kay Lousberg, CC0), carried over to our own skeleton (rig.py) and fitted to the chunky body.
#   python3 tools/characters/moves.py UAL1_Standard.glb UAL2_Standard.glb Rig_Medium_General.glb Rig_Medium_Simulation.glb     writes assets/figures/hero_moves.glb
import os, sys, json, struct, math
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rig
from rig import V, AT, BONES, NAMES, SCALE
OUT = os.path.dirname(os.path.abspath(__file__)) + '/../../assets/figures/hero_moves.glb'
# our name: clips joined one after another, loop, how far straight arms are held off the body
MOVES = {'idle': (('Idle_Loop',), True, 20), 'walk': (('Walk_Loop',), True, 20), 'ready': (('Sword_Idle',), True, 8), 'strike_1': (('Sword_Regular_A', 'Sword_Regular_A_Rec'), False, 8), 'strike_2': (('Sword_Regular_B', 'Sword_Regular_B_Rec'), False, 8), 'strike_3': (('Sword_Regular_C',), False, 8),
         'hurt_1': (('Hit_A',), False, 8), 'hurt_2': (('Hit_B',), False, 8), 'fall_1': (('Death_A',), False, 4), 'fall_2': (('Death_B',), False, 4), 'call': (('Cheering',), False, 8)}
FPS = 30
POINT = (AT['Hand.R'] - AT['Fore.R']) / np.linalg.norm(AT['Hand.R'] - AT['Fore.R']) * 1.3 + V(.34, 0, .1 + 7.5 - 1.55)     # the sword's point, seen from the hand (plate_hero.py)


def mat(q):
    x, y, z, w = np.asarray(q, float) / np.linalg.norm(q); return np.array([[1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)], [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)], [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)]])
def quat(m):
    k = np.array([[m[0, 0] - m[1, 1] - m[2, 2], 0, 0, 0], [m[0, 1] + m[1, 0], m[1, 1] - m[0, 0] - m[2, 2], 0, 0], [m[0, 2] + m[2, 0], m[1, 2] + m[2, 1], m[2, 2] - m[0, 0] - m[1, 1], 0], [m[2, 1] - m[1, 2], m[0, 2] - m[2, 0], m[1, 0] - m[0, 1], m.trace()]]) / 3
    return np.linalg.eigh(k)[1][:, -1]
def turn(axis, deg):
    a = np.asarray(axis, float); a = a / np.linalg.norm(a); s = math.sin(math.radians(deg) / 2); return mat([*(a * s), math.cos(math.radians(deg) / 2)])
def part_of(m, t):
    """The turn m, done only for the share t."""
    q = quat(m); q = q if q[3] > 0 else -q; w = min(q[3], 1); a = math.degrees(2 * math.acos(w)); return np.eye(3) if a < 1e-3 else turn(q[:3], a * t)


def straighten(m, share):
    """Takes away a share of the forward lean, keeps the rest of the turn."""
    f = m[:, 2]; up = m[:, 1]; flat = V(f[0], 0, f[2]); flat /= np.linalg.norm(flat); a = math.degrees(math.atan2(up @ flat, up[1])); return turn(np.cross(flat, V(0, 1, 0)), a * share) @ m if abs(a) > .01 else m


class Clips:
    def __init__(self, path):
        b = open(path, 'rb').read(); n = struct.unpack('<I', b[12:16])[0]; self.j = json.loads(b[20:20 + n]); self.b = b[28 + n:]; self.n = self.j['nodes']; self.par = {c: i for i, q in enumerate(self.n) for c in q.get('children', [])}; self.clip = {a['name']: a for a in self.j['animations']}
    def acc(self, i):
        a = self.j['accessors'][i]; v = self.j['bufferViews'][a['bufferView']]; k = {'SCALAR': 1, 'VEC3': 3, 'VEC4': 4}[a['type']]; assert a['componentType'] == 5126; return np.frombuffer(self.b, '<f4', a['count'] * k, v.get('byteOffset', 0) + a.get('byteOffset', 0)).reshape(-1, k)
    def pose(self, o={}):
        out = {}
        def g(i):
            if i not in out:
                q = self.n[i]; r = mat(o.get((i, 'rotation'), q.get('rotation', [0, 0, 0, 1]))); t = np.array(o.get((i, 'translation'), q.get('translation', [0, 0, 0])), float)
                if i in self.par: a, b = g(self.par[i]); r, t = a @ r, a @ t + b
                out[i] = (r, t)
            return out[i]
        for i in range(len(self.n)): g(i)
        return {self.n[i].get('name'): v for i, v in out.items()}
    def frames(self, name):
        a = self.clip[name]; ch = [(c['target']['node'], c['target']['path'], self.acc(a['samplers'][c['sampler']]['input'])[:, 0], self.acc(a['samplers'][c['sampler']]['output'])) for c in a['channels']]; end = max(c[2][-1] for c in ch); out = []
        for t in np.linspace(0, end, round(end * FPS) + 1):
            o = {}
            for node, path, ts, v in ch:
                if path == 'scale': continue
                i = min(max(np.searchsorted(ts, t) - 1, 0), max(len(ts) - 2, 0)); k = min(i + 1, len(ts) - 1); f = min(max((t - ts[i]) / max(ts[k] - ts[i], 1e-6), 0), 1); p, q = v[i], v[k]
                if path == 'rotation' and p @ q < 0: q = -q
                o[(node, path)] = p + (q - p) * f
            out.append(self.pose(o))
        return out


class Kay(Clips):
    """KayKit's figure, told as if it had the library's bones: y along each limb, z where its joint bends to. It stands with its arms spread."""
    BONES = {'pelvis': 'hips', 'spine_01': 'spine', 'spine_03': 'chest', 'Head': 'head', **{a + '_' + k: b + '.' + k for k in 'lr' for a, b in (('clavicle', 'chest'), ('upperarm', 'upperarm'), ('lowerarm', 'lowerarm'), ('hand', 'wrist'), ('thigh', 'upperleg'), ('calf', 'lowerleg'), ('foot', 'foot'))}}
    BONES['clavicle_l'] = BONES['clavicle_r'] = 'chest'
    def pose(self, o={}):
        p = super().pose(o)
        if not o: self.rest = p
        out = {}
        for a, b in self.BONES.items():
            m, at = p[b]; side = 1 if a.endswith('_l') else -1; was = self.rest[b][0]
            if a[:5] in ('upper', 'lower', 'hand_'): m = m @ was.T @ frame(V(side, 0, 0), V(0, 0, 1))
            elif a[:5] in ('thigh', 'calf_'): m = m @ was.T @ frame(V(0, -1, 0), V(0, 0, -1))
            out[a] = (m, at)
        return out


def frame(y, z): y = y / np.linalg.norm(y); z = z - y * (z @ y); z /= np.linalg.norm(z); return np.stack([np.cross(y, z), y, z], 1)
def limbs():
    """How our limbs lie at rest, told the way the library tells it: y along the limb, z where the joint bends to."""
    F = {}
    for k, u in (('.L', 'l'), ('.R', 'r')):
        hand = AT['Hand' + k]; fore = hand - AT['Fore' + k]
        F['Arm' + k] = ('upperarm_' + u, frame(AT['Fore' + k] - AT['Arm' + k], V(0, 0, 1))); F['Fore' + k] = ('lowerarm_' + u, frame(fore, V(0, 0, 1))); F['Hand' + k] = ('hand_' + u, frame(fore, V(0, 0, 1)))
        F['Thigh' + k] = ('thigh_' + u, frame(AT['Calf' + k] - AT['Thigh' + k], V(0, 0, -1))); F['Calf' + k] = ('calf_' + u, frame(AT['Foot' + k] - AT['Calf' + k], V(0, 0, -1)))
    return F


def soles_of(g, q):
    """Heights of what may touch the ground: the corners of the boots and the lower edge of the shin plates."""
    F = [(q['Foot' + k] + g['Foot' + k] @ (V(AT['Foot' + k][0] + x, 0, z) - AT['Foot' + k]))[1] for k in ('.L', '.R') for x, z in ((-.55, -.95), (.55, -.95), (-.9, .9), (.9, .9), (-.6, 1.62), (.6, 1.62))]
    return F + [(q['Calf' + k] + g['Calf' + k] @ (V(AT['Calf' + k][0] + x, .6, z) - AT['Calf' + k]))[1] for k in ('.L', '.R') for x, z in ((-.75, .85), (.75, .85), (0, 1.15))]


def skin():
    """Corners of a plain hero with the bones they follow: who falls must lie on the ground, not in it."""
    b = open(os.path.dirname(OUT) + '/shared/shared_heroes.glb', 'rb').read(); n = struct.unpack('<I', b[12:16])[0]; j, b = json.loads(b[20:20 + n]), b[28 + n:]; P, J, W = [], [], []
    def part(i): a = j['accessors'][i]; v = j['bufferViews'][a['bufferView']]; return np.frombuffer(b[v['byteOffset']:v['byteOffset'] + v['byteLength']], {5126: np.float32, 5123: np.uint16, 5121: np.uint8}[a['componentType']]).reshape(a['count'], -1)
    for m in j['meshes']:
        if m['name'].endswith('_far') and m['name'].split('-')[0] in ('body', 'head'): a = m['primitives'][0]['attributes']; P.append(part(a['POSITION']) / SCALE); J.append(part(a['JOINTS_0'])); W.append(part(a['WEIGHTS_0']).astype(float))
    return np.vstack(P), np.vstack(J), np.vstack(W)
def lowest(g, q, body):
    P, J, W = body; A = np.array([g.get(b, g['Chest']) for b in NAMES]); T = np.array([q[b] - a @ AT[b] for b, a in zip(NAMES, A)]); return (W * ((A[J] @ P[:, None, :, None])[..., 0] + T[J])[..., 1]).sum(1).min()


def carry(src, clips, loop, off):
    rest = src.pose(); F = limbs(); hurt, fall = clips[0].startswith('Hit'), clips[0].startswith('Death'); body = skin() if fall else None; P = [p for i, c in enumerate(clips) for p in src.frames(c)[1 if i else 0:]]; leg = lambda p: np.linalg.norm(p['calf_l'][1] - p['thigh_l'][1]) + np.linalg.norm(p['foot_l'][1] - p['calf_l'][1])
    big = (AT['Thigh.L'][1] - AT['Foot.L'][1]) / leg(rest); G, H, soles = [], [], []
    for p in P:
        d = lambda n: p[n][0] @ rest[n][0].T; g = {'Hips': d('pelvis'), 'Spine': d('spine_01'), 'Chest': d('spine_03')}
        calm = clips[0] in ('Idle_Loop', 'Walk_Loop')     # he stands straighter than the library's man
        if not (hurt or fall): g['Spine'] = straighten(g['Spine'], .6 if calm else .3); g['Chest'] = straighten(g['Chest'], .6 if calm else .3)
        g['Head'] = d('Head') if hurt or fall else straighten(g['Chest'] @ part_of(g['Chest'].T @ d('Head'), .8), .85)     # a big head turns a little less, and the helmet must not hide the face
        for k, u, s in (('.L', 'l', 1), ('.R', 'r', -1)):
            g['Shoulder' + k] = g['Chest'] @ part_of(g['Chest'].T @ d('clavicle_' + u), .8)
            for b in ('Arm', 'Fore', 'Hand', 'Thigh', 'Calf'): n, f = F[b + k]; g[b + k] = p[n][0] @ f.T
            g['Foot' + k] = d('foot_' + u)
            # keep the arm outside the broad chest: the more it hangs, the more it is held off
            y = p['upperarm_' + u][0][:, 1]; hang = max(0.0, -(g['Chest'].T @ y)[1]); out = turn(g['Chest'][:, 2], off * hang * s)
            for b, t in (('Arm', 1), ('Fore', .45), ('Hand', .45)): g[b + k] = part_of(out, t) @ g[b + k]
        # the cloths swing with the leg in front of them
        fw = [math.degrees(math.atan2(*((g['Hips'].T @ g['Thigh' + k] @ (AT['Calf' + k] - AT['Thigh' + k]))[[2, 1]] * V(1, -1)))) for k in ('.L', '.R')]
        near = [1 - .8 * rig.ramp(abs((AT['Thigh' + k] + g['Hips'].T @ g['Thigh' + k] @ (AT['Calf' + k] - AT['Thigh' + k]))[0]), 1.7, 2.6) for k in ('.L', '.R')]     # a leg set wide leaves room for the cloth
        g['ClothFront'] = g['Hips'] @ turn(V(1, 0, 0), -max(0, *((a - 10) * b for a, b in zip(fw, near))) * .85); g['ClothBack'] = g['Hips'] @ turn(V(1, 0, 0), max(0, *((-a - 10) * b for a, b in zip(fw, near))) * .85)
        g['Scabbard'] = g['Hips']
        # height: the lower foot touches the ground as in the library
        q = {'Hips': V(0, 0, 0)}
        for b in NAMES[1:]: a = BONES[b][0]; q[b] = q[a] + g[a] @ (AT[b] - AT[a])
        low = soles_of(g, q)
        was = [(p['foot_' + u][1] + d('foot_' + u) @ (V(0, 0, z) - V(0, rest['foot_' + u][1][1], 0)))[1] for u in 'lr' for z in (-.05, .2)]
        hip = -lowest(g, q, body) if fall else max(0, min(was)) * big - min(low)
        for a in range(0, 1 if fall else 60, 1):     # the scabbard tips back before it can touch the ground
            m = turn(g['Hips'][:, 0], a) @ g['Hips']
            if (V(0, hip, 0) + q['Scabbard'] + m @ (V(4.2, .9, -2.75) - AT['Scabbard']))[1] > .55: break
        g['Scabbard'] = m
        for k in () if fall else ('.L', '.R'):     # nor may the hands: the elbow bends more
            reach = AT['Hand' + k] - AT['Fore' + k]; reach = reach * (1 + 2.1 / np.linalg.norm(reach)); low_ = g['Fore' + k] @ reach
            for a in range(0, 80, 2):
                m = turn(np.cross(low_, V(0, 1, 0)), a)
                if (V(0, hip, 0) + q['Fore' + k] + m @ low_)[1] > .75: break
            g['Fore' + k], g['Hand' + k] = m @ g['Fore' + k], m @ g['Hand' + k]
            q['Hand' + k] = q['Fore' + k] + g['Fore' + k] @ (AT['Hand' + k] - AT['Fore' + k])
        if clips[0].startswith('Sword'):     # nor may the blade
            for a in range(0, 70, 2):
                m = turn(np.cross(g['Hand.R'][:, 2], V(0, 1, 0)), a) @ g['Hand.R']
                if (V(0, hip, 0) + q['Hand.R'] + m @ POINT)[1] > .25: break
            g['Hand.R'] = m
        if clips[0] == 'Cheering': g['Hand.R'] = g['Hips'] @ part_of(g['Hips'].T @ g['Hand.R'], .22)     # a staff stays upright, a blade points ahead and up
        w = (p['pelvis'][1] - rest['pelvis'][1]) * big; H.append(V(w[0], hip, w[2])); G.append(g)
        soles.append([H[-1] + q['Foot' + k] for k in ('.L', '.R')])
    n = len(G); t = np.arange(n) / FPS
    # the scarf's tail comes a moment later than the chest and flutters
    slow = [G[0]['Chest']]; turns = 3 if loop else 1
    for r in range(turns):
        for i in range(n): slow.append(slow[-1] @ part_of(slow[-1].T @ G[i]['Chest'], .22))
    slow = slow[-n:]; waves = max(1, round(t[-1] / (1.3 if clips[0] == 'Idle_Loop' else .67)))
    for i in range(n):
        a = 2 * math.pi * waves * i / (n - 1); k = 1 if clips[0] == 'Idle_Loop' else 1.8; G[i]['Tail'] = G[i]['Chest'] @ part_of(G[i]['Chest'].T @ slow[i], 1.0) @ turn(V(0, 1, 0), 5 * k * math.sin(a) + 3 * k) @ turn(V(0, 0, 1), 3.5 * k * math.sin(a + 1.1))
    Q = {}
    for b in NAMES:
        a = BONES[b][0]; q = [quat((G[i][a].T if a else np.eye(3)) @ G[i][b]) for i in range(n)]
        for i in range(1, n):
            if q[i] @ q[i - 1] < 0: q[i] = -q[i]
        Q[b] = np.array(q)
    H = np.array(H)
    if loop:
        for v in (H, *Q.values()): v[-1] = v[0]
    H[:, [0, 2]] -= H[:, [0, 2]].mean(0) if loop else H[0, [0, 2]]
    s = np.array(soles); v = np.diff(s[:, :, 2], axis=0) * FPS; down = s[1:, :, 1] < s[:, :, 1].min() + .12
    return t, Q, H * SCALE, -np.median(v[down]) * SCALE


def between(a, b, t):
    b = np.where((a * b).sum(-1, keepdims=True) < 0, -b, b); q = a + (b - a) * t; return q / np.linalg.norm(q, axis=-1, keepdims=True)
def join(strike, ready, before=5, after=8):
    """A strike that starts and ends in the ready stance."""
    t, Q, H = strike; _, R, K = ready; ease = lambda x: x * x * (3 - 2 * x); q, n = {}, len(t)
    for b in NAMES:
        head = np.array([between(R[b][0], Q[b][0], ease(i / before)) for i in range(before)]); body = np.array([between(Q[b][i], R[b][0], ease(max(0, i - (n - 1 - after)) / after)) for i in range(n)]); v = np.vstack([head, body])
        for i in range(1, len(v)):
            if v[i] @ v[i - 1] < 0: v[i] = -v[i]
        q[b] = v
    h = np.vstack([[K[0] + (H[0] - K[0]) * ease(i / before) for i in range(before)], [H[i] + (K[0] - H[i]) * ease(max(0, i - (n - 1 - after)) / after) for i in range(n)]])
    for i in range(len(h)):     # a foot may not sink while one pose turns into the other
        g, p = {}, {}
        for b in NAMES: a = BONES[b][0]; r = mat(q[b][i]); g[b] = g[a] @ r if a else r; p[b] = p[a] + g[a] @ (AT[b] - AT[a]) if a else h[i] / SCALE
        h[i, 1] += max(0, -min(soles_of(g, p))) * SCALE
    return np.arange(n + before) / FPS, q, h

def slump(idle, n=42):
    """How Medusa dies: the coil of her body stays where it lies, she rears up once and sinks down over it."""
    _, Q, H = idle; ease = lambda x: x * x * (3 - 2 * x); k = lambda t, *K: np.interp(t, *zip(*K)); q = {b: [] for b in NAMES}
    for i in range(n + 1):
        t = i / n; e = lambda *K: k(t, *K); d = {'Chest': (e((0, 0), (.2, -14), (.34, -10), (.62, 88), (.72, 80), (1, 84)), e((.3, 0), (.62, 16), (1, 20))), 'Head': (e((0, 0), (.2, -18), (.5, 18), (.66, -14), (.8, 6), (1, 4)), e((.4, 0), (.8, 30), (1, 34)))}
        for s, a in ((1, '.L'), (-1, '.R')): d['Arm' + a] = (e((0, 0), (.2, 24), (.55, -60), (.72, -104 - 12 * s), (1, -108 - 12 * s)), 0)
        for b in NAMES: x, y = d.get(b, (0, 0)); q[b].append(quat(mat(Q[b][0]) @ turn(V(0, 1, 0), y) @ turn(V(1, 0, 0), x)))
    for b in NAMES:
        for i in range(1, n + 1):
            if q[b][i] @ q[b][i - 1] < 0: q[b][i] = -q[b][i]
    return np.arange(n + 1) / FPS, {b: np.array(v) for b, v in q.items()}, np.repeat(H[:1], n + 1, 0)


if __name__ == '__main__':
    lib = [(Kay if 'Rig_' in f else Clips)(f) for f in sys.argv[1:]]; out = {}
    for name, (clips, loop, off) in MOVES.items():
        src = next(l for l in lib if clips[0] in l.clip); t, q, h, speed = carry(src, clips, loop, off); out[name] = join((t, q, h), out['ready']) if name.startswith('strike') else (t, q, h); t, q, h = out[name]; print('STAT', name, 'seconds', round(t[-1], 2), 'hips', h[:, 1].min().round(3), h[:, 1].max().round(3), 'speed over the ground', round(speed, 2) if name == 'walk' else '')
    out['fall_coil'] = slump(out['idle']); import holds; holds.add(sys.modules[__name__], FPS, out); rig.write(OUT, {}, out, {'drawn': holds.DRAWN, 'nock': (holds.NOCK * SCALE).tolist(), 'grip_l': (holds.GRIP['.L'] * SCALE).tolist(), 'grip_r': (holds.GRIP['.R'] * SCALE).tolist()})
