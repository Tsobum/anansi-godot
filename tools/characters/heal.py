# Takes join lines out of the sheets of paint: where the front and the back picture meet at the sides of a piece, a narrow band is painted anew from what lies next to it on both sides, and the tones of both pictures are brought together.
#   python3 tools/characters/heal.py raiders|shared [NAME ...]       raider.py and shared.py do it as their last step
import os, sys, json
import numpy as np
from PIL import Image
from scipy.spatial import cKDTree
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rig, shared as K
DIR = os.path.dirname(os.path.abspath(__file__)) + '/../../assets/figures/'; Z = .05
# piece: half the width of the band that is painted anew, how much the tones of the sides are brought together, where the band lies (0: in the middle between front and back)
WHAT = {'raiders': {'head-humanoid': (0, .9), 'head-plain': (0, .9), 'head-round': (0, .9), 'helmet-spiked': (0, .7), 'helmet-visor': (0, .7), 'helmet-horned': (0, .7), 'helmet-arena': (0, .7), 'helmet-storm': (0, .6)},
        'shared': {'hair-cleric_3': (.5, .9), 'hair': (.16, .9), 'shoulders': (.42, .5), 'mantle': (.3, .6)}}


def smooth(p, c, at, r):
    """The mean colour round each place, seen from a distance r."""
    k = np.round(p / .18).astype(int); _, i, n = np.unique(k, axis=0, return_inverse=True, return_counts=True); i = i.ravel(); m = np.stack([np.bincount(i, v) / n for v in np.hstack([p, c]).T], 1); out = np.empty((len(at), 3))
    for a in range(0, len(at), 4000): d = ((at[a:a + 4000, None] - m[None, :, :3]) ** 2).sum(2); w = np.exp(-d / (2 * r * r)) * np.minimum(n, 12); out[a:a + 4000] = w @ m[:, 3:] / w.sum(1)[:, None]
    return out


def piece(pic, m, band, tone):
    v = m['p'][m['idx']] / rig.SCALE; ear = ((v[..., 1] > 9.8) & (v[..., 1] < 11) & (abs(v[..., 0]) > 2.05) & (abs(v[..., 2]) < .35)).all(1); m = {**m, 'idx': m['idx'][~ear]}       # ears keep their skin
    N = len(pic); P, q, n = K.texels(m, N); P = np.clip(P, 0, N - 1); q = q / rig.SCALE; n = n / np.maximum(np.linalg.norm(n, axis=1), 1e-6)[:, None]; c = pic[P[:, 1], P[:, 0]]; ok = c[:, 3] > 128; col = c[:, :3].copy(); z = q[:, 2] - Z
    if ok.sum() < 50: return
    if band:       # what lies just outside the band, mirrored into it from both sides, one fading into the other
        for s in (1, -1):
            g = ok & (q[:, 0] * s > 0); b = np.flatnonzero(g & (abs(z) < band)); far = g & (abs(z) >= band)
            if len(b) < 20 or far.sum() < 20: continue
            key = lambda p, w: np.hstack([p, w * .5]); got = []
            for e in (1, -1):
                src = np.flatnonzero(far & (z * e > 0) & (z * e < 3.2 * band))
                if len(src) < 10: got.append(None); continue
                t = q[b].copy(); t[:, 2] = 2 * e * band - z[b] + Z; d, i = cKDTree(key(q[src], n[src])).query(key(t, n[b]), k=min(4, len(src))); w = 1 / (d + .01); got.append((col[src][i] * w[..., None]).sum(1) / w.sum(1)[:, None])
            if None in [None if a is None else 1 for a in got]: continue
            u = np.clip(z[b] / band * .5 + .5, 0, 1); u = (u * u * (3 - 2 * u))[:, None]; col[b] = got[0] * u + got[1] * (1 - u)
    if tone:
        side = np.clip((abs(n[:, 0]) - .35) / .35, 0, 1)[:, None] * tone; f = np.flatnonzero(ok & (side[:, 0] > 0))
        for s in (1, -1):
            g = ok & (q[:, 0] * s > 0); i = f[g[f]]
            if len(i): col[i] += side[i] * (smooth(q[g], col[g], q[i], 1.5) - smooth(q[g], col[g], q[i], .55))
    pic[P[ok, 1], P[ok, 0], :3] = np.clip(col[ok], 0, 255)


def sheet(job):
    folder, name, todo = job
    for lv in K.SIZE:
        f = DIR + folder + '/' + name + '_' + lv + '.webp'; pic = np.array(Image.open(f).convert('RGBA')).astype(float)
        for m, w in todo:
            if m.get(lv): piece(pic, m[lv], *w)
        Image.fromarray(np.uint8(pic.round()), 'RGBA').save(f, quality=92, method=4, exact=True)
    return name


def heal(folder, names=()):
    from multiprocessing import Pool
    h = K.load(DIR + folder + ('/humanoid.glb' if folder == 'raiders' else '/shared_heroes.glb')); L = json.load(open(DIR + folder + '/looks.json')); what = WHAT[folder]; jobs = []
    for n, pieces in L.items():
        if names and n not in names: continue
        jobs.append((folder, n, [({lv: {**h[w + '_' + lv], 'idx': h[w + '_' + lv]['idx'].reshape(-1, 3).astype(int)} for lv in K.SIZE if w + '_' + lv in h}, what.get(w) or what[w.split('-')[0]]) for w in pieces if w in what or w.split('-')[0] in what]))
    with Pool(4) as p:
        for n in p.imap_unordered(sheet, [j for j in jobs if j[2]]): print('healed', n, flush=True)


if __name__ == '__main__': heal(sys.argv[1], sys.argv[2:])
