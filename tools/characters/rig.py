# The skeleton every hero shares, how skin follows it, and the .glb writer. Units as in plate_hero.py: 15.9 high, feet at 0, facing +z, his left (.L) is +x.
import json, struct, math
import numpy as np
V = lambda *a: np.array(a, float)
SCALE = 1.6 / 15.9
# bone: parent, where it turns
BONES = {'Hips': (None, V(0, 5.0, 0)), 'Spine': ('Hips', V(0, 5.7, 0)), 'Chest': ('Spine', V(0, 7.0, 0)), 'Head': ('Chest', V(0, 9.15, 0))}
for s, k in ((1, '.L'), (-1, '.R')):
    BONES.update({'Shoulder' + k: ('Chest', V(.9 * s, 8.4, 0)), 'Arm' + k: ('Shoulder' + k, V(2.5 * s, 8.5, 0)), 'Fore' + k: ('Arm' + k, V(3.62 * s, 6.65, -.12)), 'Hand' + k: ('Fore' + k, V(4.05 * s, 4.95, .12)),
                  'Thigh' + k: ('Hips', V(1.55 * s, 4.4, 0)), 'Calf' + k: ('Thigh' + k, V(1.62 * s, 2.45, 0)), 'Foot' + k: ('Calf' + k, V(1.62 * s, .75, 0))})
BONES.update({'ClothFront': ('Hips', V(0, 5.3, 1.5)), 'ClothBack': ('Hips', V(0, 5.3, -1.5)), 'Tail': ('Chest', V(1.0, 8.9, -2.3)), 'Scabbard': ('Hips', V(2.72, 5.5, .1))})
NAMES = list(BONES)
AT = {k: v[1] for k, v in BONES.items()}


def ramp(x, a, b): return min(max((x - a) / (b - a), 0.0), 1.0)
def mix(a, b, t): return {k: a.get(k, 0) * (1 - t) + b.get(k, 0) * t for k in {*a, *b}}
def only(name): return lambda q: {name: 1.0}
def torso(q):
    y = q[1]; return mix({'Hips': 1.0}, {'Spine': 1.0}, ramp(y, 5.4, 6.4)) if y < 6.5 else mix({'Spine': 1.0}, {'Chest': 1.0}, ramp(y, 6.5, 7.8))
def leg(k):
    def f(q):
        y = q[1]
        if y > 3.2: return mix({'Thigh' + k: 1.0}, {'Hips': 1.0}, .6 * ramp(y, 3.9, 4.8))
        if y > 1.3: return mix({'Calf' + k: 1.0}, {'Thigh' + k: 1.0}, ramp(y, 2.0, 2.9))
        return mix({'Foot' + k: 1.0}, {'Calf' + k: 1.0}, ramp(y, .4, .95))
    return f
def arm(k):
    sh, el, wr = AT['Arm' + k], AT['Fore' + k], AT['Hand' + k]; a, b = el - sh, wr - el; la, lb = np.linalg.norm(a), np.linalg.norm(b)
    def f(q):
        t = (q - el) @ (a / la + b / lb) / 2
        if t < -1.0: return mix({'Shoulder' + k: 1.0}, {'Arm' + k: 1.0}, .55 + .45 * ramp((q - sh) @ a / la, -.3, .7))
        return mix({'Arm' + k: 1.0}, {'Fore' + k: 1.0}, ramp(t, -.45, .45))
    return f
def shoulder(k, t=.5): return lambda q: {'Shoulder' + k: 1 - t, 'Arm' + k: t}
def skirt(q):
    """The hem follows the leg below it, the belt stays."""
    low = ramp(5.3 - q[1], 0, 2.1); side = ramp(q[0], -1.1, 1.1); t = .75 * low; return {'Hips': 1 - t, 'Thigh.L': t * side, 'Thigh.R': t * (1 - side)}
def cloth(name): return lambda q: {'Hips': 1 - ramp(5.3 - q[1], 0, .5), name: ramp(5.3 - q[1], 0, .5)}
def tail(q): t = ramp(q[0], .6, 2.2); return {'Chest': 1 - t, 'Tail': t}


def four(w):
    """The four strongest bones of a corner, as numbers and shares that add up to 1."""
    w = sorted(((v, NAMES.index(k)) for k, v in w.items() if v > .004), reverse=True)[:4]; s = sum(v for v, _ in w); w += [(0, 0)] * (4 - len(w)); return [i for _, i in w] + [v / s for v, _ in w]


def write(path, meshes, moves=None, extras=None):
    """meshes: name -> dict p n uv shade way b(8) idx, in game size. moves: name -> (times, {bone: quaternions}, hips places)."""
    blob, views, acc, out = b'', [], [], []
    def add(a, kind, ty, target=None, mm=False, unit=False):
        nonlocal blob
        a = np.ascontiguousarray(a, kind); views.append({'buffer': 0, 'byteOffset': len(blob), 'byteLength': a.nbytes, **({'target': target} if target else {})}); blob += a.tobytes(); blob += b'\0' * (-len(blob) % 4)
        acc.append({'bufferView': len(views) - 1, 'componentType': {np.float32: 5126, np.uint16: 5123, np.uint8: 5121}[kind], 'count': len(a), 'type': ty, **({'min': np.atleast_1d(a.min(0)).tolist(), 'max': np.atleast_1d(a.max(0)).tolist()} if mm else {}), **({'normalized': True} if unit else {})})
        return len(acc) - 1
    nodes = [{'name': k, 'translation': ((AT[k] - (AT[p] if p else 0)) * SCALE).tolist(), 'children': [NAMES.index(c) for c in NAMES if BONES[c][0] == k]} for k, (p, _) in BONES.items()]
    for n in nodes:
        if not n['children']: del n['children']
    inv = np.tile(np.eye(4), (len(NAMES), 1, 1)); inv[:, 3, :3] = [-AT[k] * SCALE for k in NAMES]     # columns first
    skin = {'joints': list(range(len(NAMES))), 'skeleton': 0, 'inverseBindMatrices': add(inv.reshape(-1, 16), np.float32, 'MAT4')}
    for name, m in meshes.items():
        at = {'POSITION': add(m['p'], np.float32, 'VEC3', 34962, True), 'NORMAL': add(m['n'], np.float32, 'VEC3', 34962), 'TEXCOORD_0': add(m['uv'], np.float32, 'VEC2', 34962), 'COLOR_0': add(np.repeat(np.round(m['shade'][:, None] * 255), 4, 1), np.uint8, 'VEC4', 34962, unit=True),
              'TANGENT': add(np.hstack([m['way'], np.ones((len(m['p']), 1))]), np.float32, 'VEC4', 34962), 'JOINTS_0': add(m['b'][:, :4], np.uint8, 'VEC4', 34962), 'WEIGHTS_0': add(m['b'][:, 4:], np.float32, 'VEC4', 34962)}
        out.append({'name': name, 'primitives': [{'attributes': at, 'indices': add(m['idx'], np.uint16, 'SCALAR', 34963)}]}); nodes.append({'name': name, 'mesh': len(out) - 1, 'skin': 0})
    anim = []
    for name, (t, turns, hips) in (moves or {}).items():
        ti = add(np.asarray(t), np.float32, 'SCALAR', None, True); sam, ch = [], []
        for bone, val, ty, path_ in [(b, q, 'VEC4', 'rotation') for b, q in turns.items()] + [('Hips', hips, 'VEC3', 'translation')]:
            sam.append({'input': ti, 'output': add(val, np.float32, ty), 'interpolation': 'LINEAR'}); ch.append({'sampler': len(sam) - 1, 'target': {'node': NAMES.index(bone), 'path': path_}})
        anim.append({'name': name, 'samplers': sam, 'channels': ch})
    j = {'asset': {'version': '2.0'}, 'scene': 0, 'scenes': [{'nodes': [0] + list(range(len(NAMES), len(nodes)))}], 'nodes': nodes, 'skins': [skin], 'accessors': acc, 'bufferViews': views, 'buffers': [{'byteLength': len(blob)}]}
    if out: j['meshes'] = out
    if extras: j['extras'] = extras
    if anim: j['animations'] = anim
    j = json.dumps(j).encode(); j += b' ' * (-len(j) % 4)
    open(path, 'wb').write(struct.pack('<4sII', b'glTF', 2, 28 + len(j) + len(blob)) + struct.pack('<I4s', len(j), b'JSON') + j + struct.pack('<I4s', len(blob), b'BIN\0') + blob)
