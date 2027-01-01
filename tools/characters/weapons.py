# The weapons heroes hold: shapes of the "Low Poly Weapon Pack" by Kickin' It Studios (free to use and change in games; not to be sold as models), made thicker for chunky hands,
# painted like the heroes, cut down for raids and bound to a hand. Our own bowstring, because it must bend.
#   python tools/characters/weapons.py FOLDER_OF_THE_PACK (the one with image texture; needs bpy)     writes assets/figures/shared/weapons.glb
#   python3 tools/characters/weapons.py paint     writes weapons_near|raid|far.webp
import os, sys, glob
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rig, holds
from rig import V
OUT = os.path.dirname(os.path.abspath(__file__)) + '/../../assets/figures/shared/'
STRING, ARROW = len(rig.NAMES), len(rig.NAMES) + 1     # two bones that only the game knows (Bodies._bake)
# pack name: length, thickness, where along it the hand holds it (in the pack's metres)
SHAPES = {'Arming_Sword': (.92, 1.9, -.20), 'Leaf_Blade': (1.0, 1.9, -.17), 'Offset_Sword': (.9, 2.1, -.22), 'Cutlass': (.95, 1.8, -.20), 'Scimitar': (.8, 1.9, -.24), 'Kriegmesser': (.72, 1.9, -.18),
          'Dagger': (.95, 2.0, -.12), 'Kukri': (.9, 1.8, -.13), 'Great_Sword': (.8, 1.9, -.36), 'War_Hammer': (.78, 1.8, -.42), 'Spiked_Club': (.85, 1.3, -.52), 'Double_Hammer': (.75, 1.7, -.6), 'Macuahuitl': (1.0, 1.35, -.5),
          'Double_Axe': (.95, 1.5, -.4), 'Spear': (.74, 2.1, -.19), 'Flared_Spear': (.7, 2.0, -.28), 'Halberd': (.66, 2.0, -.42), 'Pitchfork': (.74, 1.6, -.4), 'Wizard_Staff': (.7, 1.9, -.38), 'Bow': (.52, 1.3, 0), 'Crossbow': (.78, 1.1, -.3)}
LEVELS = {'near': 400, 'raid': 72, 'far': 24}     # at most this many triangles
SIZE = {'near': 256, 'raid': 128, 'far': 64}
# what the pack's picture of nine colours becomes: colour, how streaky, across (1) or along the weapon (0)
PAINT = {(0, 0): ((139, 86, 48), .2), (1, 0): ((196, 156, 104), .16), (2, 0): ((70, 74, 88), .14), (0, 1): ((206, 48, 84), .25), (1, 1): ((244, 240, 226), .05), (2, 1): ((186, 197, 212), .13), (0, 2): ((138, 134, 128), .15), (1, 2): ((30, 32, 42), .2), (2, 2): ((232, 212, 164), .1)}


def read(path):
    """Corners, triangles and the swatch of each triangle."""
    import bpy
    bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.fbx(filepath=path); o = next(o for o in bpy.data.objects if o.type == 'MESH'); M = np.array(o.matrix_world)
    o.data.transform(o.matrix_world); o.matrix_world.identity(); return o


def cut(o, most):
    import bpy
    d = o.copy(); d.data = o.data.copy(); bpy.context.collection.objects.link(d); d.data.calc_loop_triangles(); n = len(d.data.loop_triangles)
    if n > most:
        m = d.modifiers.new('d', 'DECIMATE'); m.ratio = most / n * .98; m.use_collapse_triangulate = True
    e = d.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh(); e.calc_loop_triangles(); p = np.array([v.co for v in e.vertices]); uv = e.uv_layers[0].data
    t = np.array([t.vertices for t in e.loop_triangles]); c = np.array([np.mean([uv[l].uv for l in t.loops], 0) for t in e.loop_triangles]); return p, t, np.clip((c * 3).astype(int), 0, 2)


def piece(p, t, sw, along, bones=None):
    """Facets with hard edges; p in the game's metres, along: 0..1 for the paint."""
    n = np.cross(p[t[:, 1]] - p[t[:, 0]], p[t[:, 2]] - p[t[:, 0]]); big = np.linalg.norm(n, axis=1); ok = big > 1e-9; t, sw, n = t[ok], sw[ok], n[ok] / big[ok][:, None]; key = np.round(p / 1e-4).astype(int); _, same = np.unique(key, axis=0, return_inverse=True); same = same.ravel(); way = np.zeros((same.max() + 1, 3))
    for a, m in zip(t, n): np.add.at(way, same[a], m)
    way /= np.linalg.norm(way, axis=1, keepdims=True) + 1e-9; i = t.ravel(); N = np.repeat(n, 3, 0); s = np.repeat(sw, 3, 0); a = along[i]; u = np.tile([.2, .8, .5], len(t)); uv = np.stack([(s[:, 0] + .08 + .84 * u) / 3, (2 - s[:, 1] + .08 + .84 * np.clip(a, 0, 1)) / 3], 1)
    light = np.repeat(.5 + .5 * np.abs(n @ (V(.5, .35, .8) / np.linalg.norm(V(.5, .35, .8)))), 3); b = np.zeros((len(i), 8)); b[:, 4] = 1; b[:, 0] = holds.HAND_R if bones is None else np.asarray(bones)[i]
    return {'p': p[i], 'n': N, 'uv': uv, 'shade': light, 'way': way[same[i]], 'b': b, 'idx': np.arange(len(i))}


def tube(a, b, r):
    d = (b - a) / np.linalg.norm(b - a); x = np.cross(d, V(1, 0, 0) if abs(d[0]) < .8 else V(0, 1, 0)); x /= np.linalg.norm(x); y = np.cross(d, x); ring = [r * (x * np.cos(k) + y * np.sin(k)) for k in (0, 2.094, 4.189)]
    return np.array([a + q for q in ring] + [b + q for q in ring]), np.array([t for k in range(3) for t in ((k, (k + 1) % 3, 3 + (k + 1) % 3), (k, 3 + (k + 1) % 3, 3 + k))])


def join(parts):
    out = {k: np.concatenate([q[k] for q in parts]) for k in ('p', 'n', 'uv', 'shade', 'way', 'b')}; out['idx'] = np.arange(len(out['p'])); return out


def paint():
    from PIL import Image
    from scipy.ndimage import gaussian_filter
    r = np.random.default_rng(3); n = 768; im = np.zeros((n, n, 3)); k = n // 3
    for (x, y), (c, streak) in PAINT.items():
        g = gaussian_filter(r.normal(size=(k, k)), (40, 5)); g /= g.std(); w = gaussian_filter(r.normal(size=(k, k)), 22); w /= w.std(); v = 1 + streak * (.5 * g + .5 * w); im[(y) * k:(y + 1) * k, x * k:(x + 1) * k] = np.array(c) * v[..., None] + np.array([-5, 0, 9]) * w[..., None]
    im = Image.fromarray(np.uint8(np.clip(im, 0, 255)))
    for lv, s in SIZE.items(): im.resize((s, s), Image.LANCZOS).save(OUT + 'weapons_' + lv + '.webp', quality=92, method=4)


if __name__ == '__main__' and sys.argv[1] == 'paint': paint()
elif __name__ == '__main__':
    out = {}; F = holds.FRAME; grip = holds.GRIP['.R'] * rig.SCALE
    place = lambda across, along, side, hand='.R': holds.GRIP[hand] * rig.SCALE + np.outer(along, holds.FRAMES[hand][:, 2]) + np.outer(across, holds.FRAMES[hand][:, 1]) + np.outer(side, holds.FRAMES[hand][:, 0])
    for name, (long, thick, hold) in SHAPES.items():
        o = read(glob.glob(sys.argv[1] + '/*fbx_' + name + '.fbx')[0])
        for lv, most in LEVELS.items():
            p, t, sw = cut(o, most if name != 'Bow' else {'near': 400, 'raid': 70, 'far': 24}[lv]); v = (p[:, 1] - p[:, 1].min()) / np.ptp(p[:, 1]); fat = long * thick
            if name == 'Bow':      # limbs along the weapon, the string towards the archer; the pack's string goes
                far = np.abs(p[:, 0]); keep = ~((sw[:, 0] == 1) & (sw[:, 1] == 2) & (far[t].max(1) > .6)) if lv == 'near' else np.ones(len(t), bool); q = place((p[:, 1] + .02) * long * 1.1, p[:, 0] * long, p[:, 2] * fat, '.L'); parts = [piece(q, t[keep], sw[keep], far / 1.23, np.full(len(p), holds.HAND_L))]
                mid = holds.NOCK * rig.SCALE
                for e in (-1.2, 1.2):
                    tip = place(np.array([-.28 * long * 1.1]), np.array([e * long]), np.zeros(1), '.L')[0]; a, b = tube(tip, mid, {'near': .004, 'raid': .006, 'far': .008}[lv]); parts.append(piece(a, b, np.tile([1, 1], (len(b), 1)), np.zeros(6), [holds.HAND_L] * 3 + [STRING] * 3))
                m = join(parts)
            elif name == 'Crossbow': m = piece(place(-p[:, 2] * fat * 1.1, (p[:, 1] - hold) * long, p[:, 0] * long), t, sw, v)
            else: m = piece(place(p[:, 0] * fat, (p[:, 1] - hold) * long, p[:, 2] * fat), t, sw, v)
            out[name.lower() + '_' + lv] = m
    o = read(glob.glob(sys.argv[1] + '/*fbx_Broadhead_Arrow.fbx')[0])     # flies from the origin along z; only there while the bow is drawn
    for lv, most in (('near', 120), ('raid', 20)):
        p, t, sw = cut(o, most); long = .6; q = np.stack([p[:, 0] * long * 1.5, p[:, 2] * long * 1.5, (p[:, 1] - p[:, 1].min()) * long], 1); a = piece(q, t, sw, (p[:, 1] - p[:, 1].min()) / np.ptp(p[:, 1]), np.full(len(p), ARROW)); out['bow_' + lv] = join([out['bow_' + lv], a])
    for k, m in out.items():      # which way round: outwards, as the file wants it
        T = m['idx'].reshape(-1, 3); q = m['p']; n = np.cross(q[T[:, 1]] - q[T[:, 0]], q[T[:, 2]] - q[T[:, 0]]); vol = (q[T[:, 0]] * n).sum() / 6 if not k.startswith('bow') else 1
        if vol < 0: m['idx'] = T[:, ::-1].ravel(); m['n'] = -m['n']; m['way'] = -m['way']
    rig.write(OUT + 'weapons.glb', out); print({k[:-5]: [len(out[k[:-5] + '_' + l]['idx']) // 3 for l in LEVELS] for k in out if k.endswith('_near')})
