# Turns the single heroes into what the game draws: a few shared bodies and light add-on pieces (shared_heroes.glb), and for every hero one sheet of paint (and a list of the pieces he wears, looks.json).
# The paint of each hero is moved from his own model onto the shared shapes, point by point. Where his cloth ends sooner than the shared piece (torn hems, strips), the sheet is see-through.
#   python3 tools/characters/shared.py [hero ...]       needs numpy, scipy, pillow, xatlas, trimesh, embreex, fast_simplification
import sys, os, json, struct, glob
import numpy as np
from scipy.spatial import cKDTree
from scipy.ndimage import distance_transform_edt
from PIL import Image
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
import rig
SRC, OUT = HERE + '/../../assets/characters/', HERE + '/../../assets/figures/shared/'
ARMOUR = {'cloth': 'astrologer astrologer_2 cleric mage mage_2 red_wizard red_wizard_2 red_wizard_3', 'leather': 'arctic_ranger arctic_ranger_2 assassin assassin_2 druid druid_2 fire_ranger fire_ranger_2 forest_ranger forest_ranger_2 forest_ranger_3 pirate pirate_2 thief thief_2',
          'mail': 'cleric_2 cleric_3', 'plate': 'archer archer_2 fighter_2 paladin paladin_2 paladin_3 paladin_4 plate_hero'}
RECOLOUR = {'cleric_mail': 'cleric', 'knight': 'paladin'}
# slot: the parts of a single hero that it takes its paint from (the first one that he has gives the shape), its place in the sheet of 1024. Things only one hero has lie where he has nothing else.
SLOT = {'body': (['Body', 'Pendant'], (0, 0, 704, 704)), 'head': (['Head'], (704, 0, 320, 320)), 'hair': (['Hair', 'Circlet'], (704, 320, 320, 384)), 'cape': (['Cape'], (0, 704, 320, 320)), 'skirt': (['Skirt', 'Coat', 'Robe', 'Front', 'Sash'], (320, 704, 256, 320)),
        'mantle': (['Mantle', 'Frill', 'Fur', 'Leaves', 'Cloth', 'Brooch'], (576, 704, 192, 192)), 'shoulders': (['Shoulders', 'Shoulder'], (768, 704, 256, 192)), 'collar': (['Cowl', 'Scarf', 'Collar', 'Hood'], (576, 896, 192, 128)),
        'belt': (['Belt', 'Dagger', 'Book', 'Jewels'], (768, 896, 256, 128)), 'helmet': (['Helmet'], (0, 704, 320, 320)), 'beard': (['Beard'], (768, 704, 256, 192)), 'bear': (['Bear'], (768, 704, 256, 192)), 'sword': (['Sword', 'Sheath'], (704, 480, 320, 224)), 'tail': (['Tail'], (576, 704, 192, 192))}
ALIKE = {'hair': .016}       # how far two pieces may differ on average and still be one shape
# heroes whose body was made in one with skirt, scarf or shoulder plates: these slots take what sticks out of the body, and borrow a shape
LOOSE = {'thief': {'skirt': None}, 'cleric': {'skirt': None}, 'plate_hero': {'skirt': None, 'shoulders': 'paladin_2', 'collar': 'forest_ranger_2', 'belt': 'archer'}, 'paladin': {'skirt': None}}
BROAD = 'archer cleric_3 fighter_2 paladin paladin_2 paladin_3 paladin_4'       # they share the broad shoulder plates of paladin_2
SIZE = {'near': 1024, 'raid': 512, 'far': 256}


def load(path):
    b = open(path, 'rb').read(); n = struct.unpack('<I', b[12:16])[0]; j = json.loads(b[20:20 + n]); B = b[28 + n:]; out = {}
    def acc(i):
        a = j['accessors'][i]; v = j['bufferViews'][a['bufferView']]; c = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4}[a['type']]
        return np.frombuffer(B, {5126: '<f4', 5125: '<u4', 5123: '<u2', 5121: 'u1'}[a['componentType']], a['count'] * c, v['byteOffset']).reshape(-1, c)
    for x in j['nodes']:
        if 'mesh' in x:
            q = j['meshes'][x['mesh']]['primitives'][0]; a = {k: acc(i) for k, i in q['attributes'].items()}
            out[x['name']] = {'p': a['POSITION'].astype(float), 'n': a['NORMAL'].astype(float), 'uv': a['TEXCOORD_0'].astype(float), 'shade': a['COLOR_0'][:, 0] / 255., 'way': a['TANGENT'][:, :3], 'b': np.hstack([a['JOINTS_0'], a['WEIGHTS_0']]).astype(float), 'idx': acc(q['indices']).reshape(-1, 3).astype(int)}
    return out


def points(m, n, rs):
    P = m['p'][m['idx']]; a = np.linalg.norm(np.cross(P[:, 1] - P[:, 0], P[:, 2] - P[:, 0]), axis=1) + 1e-9; k = rs.choice(len(P), n, p=a / a.sum()); u = rs.rand(n, 2); f = u.sum(1) > 1; u[f] = 1 - u[f]
    return P[k, 0] + (P[k, 1] - P[k, 0]) * u[:, :1] + (P[k, 2] - P[k, 0]) * u[:, 1:], k


def groups(H):
    """Which hero lends his shape to which others: slot -> hero -> hero."""
    rs = np.random.RandomState(1); shape = {}
    def far(ms):
        Q = [points(m, 2500, rs)[0] for m in ms]; T = [cKDTree(q) for q in Q]; D = np.array([[t.query(q)[0].mean() for t in T] for q in Q]); return np.maximum(D, D.T)
    shape['body'] = {}
    for k, names in ARMOUR.items():
        names = names.split(); D = far([H[h]['Body_near'] for h in names]); b = names[int(D.mean(1).argmin())]; shape['body'].update({h: b for h in names})
    shape['head'] = {h: 'forest_ranger_2' for h in H}; shape['head']['red_wizard_2'] = 'red_wizard_2'; shape['cape'] = {h: CLOAK for h in H if main(H[h], 'cape')}; shape['skirt'] = {h: 'all' for h in H if main(H[h], 'skirt') or 'skirt' in LOOSE.get(h, {})}
    for s in SLOT:
        if s in shape: continue
        names = [h for h in H if main(H[h], s) and not (s == 'beard' and len(H[h]['Beard_near']['idx']) < 100)]; D = far([H[h][main(H[h], s) + ('_near' if s == 'hair' else '_raid')] for h in names]); left = set(range(len(names))); shape[s] = {}; th = ALIKE.get(s, .022)
        while left:
            b = max(sorted(left), key=lambda i: (sum(D[i, j] < th for j in left), -D[i, sorted(left)].sum())); c = [j for j in left if D[b, j] < th]; left -= set(c); shape[s].update({names[j]: names[b] for j in c})
        if s == 'shoulders': shape[s].update({h: 'paladin_2' for h in BROAD.split()})
        shape[s].update({h: shape[s].get(w, w) for h, x in LOOSE.items() for t, w in x.items() if t == s})
    return shape


CLOAK = 'archer_2'       # the full cloak that everyone with a cloak wears


def bell(H, lv):
    """One skirt for all: the average of theirs, as long as the longest. Where a hero's own ends sooner, his sheet is see-through."""
    n, ys = {'near': (16, [.6, .54, .46, .36, .25, .14]), 'raid': (12, [.6, .5, .36, .14]), 'far': (6, [.58, .16])}[lv]; R = np.zeros((len(ys), n)); W = R.copy(); an = np.arange(n) * 2 * np.pi / n
    for h in H.values():
        for p in ('Skirt_near', 'Coat_near', 'Robe_near'):
            if p not in h: continue
            q = points(h[p], 6000, np.random.RandomState(2))[0]; a = np.arctan2(q[:, 0], q[:, 2]); r = np.hypot(q[:, 0], q[:, 2])
            for i, y in enumerate(ys):
                for j in range(n):
                    k = (abs(q[:, 1] - y) < .03) & (abs((a - an[j] + np.pi) % (2 * np.pi) - np.pi) < np.pi / n)
                    if k.sum() > 4: R[i, j] += np.percentile(r[k], 75); W[i, j] += 1
    R = R / np.maximum(W, 1)
    for i in range(1, len(ys)): R[i] = np.where(W[i] > 2, np.maximum(R[i], R[i - 1] * 1.02), R[i - 1] * 1.12)
    R = (R + R[:, (-np.arange(n)) % n]) / 2; R = (2 * R + np.roll(R, 1, 1) + np.roll(R, -1, 1)) / 4; p = np.array([[R[i, j] * np.sin(an[j]), y, R[i, j] * np.cos(an[j])] for i, y in enumerate(ys) for j in range(n)]); nor = p * [1, 0, 1]; nor /= np.linalg.norm(nor, axis=1)[:, None]; nor = nor + [0, .25, 0]; nor /= np.linalg.norm(nor, axis=1)[:, None]
    idx = [t for i in range(len(ys) - 1) for j in range(n) for a, b, c, d in [(i * n + j, i * n + (j + 1) % n, (i + 1) * n + (j + 1) % n, (i + 1) * n + j)] for t in ((a, c, b), (a, d, c))]
    return {'p': p, 'n': nor, 'shade': np.ones(len(p)), 'way': nor, 'b': np.array([rig.four(rig.skirt(q / rig.SCALE)) for q in p], float), 'idx': np.array(idx)}


def light(m, want):
    """Fewer triangles, the same outline."""
    import fast_simplification as fs
    key = np.round(m['p'], 4); u, inv = np.unique(key, axis=0, return_inverse=True); inv = inv.ravel(); T = inv[m['idx']]; T = T[(T[:, 0] != T[:, 1]) & (T[:, 1] != T[:, 2]) & (T[:, 0] != T[:, 2])]
    if len(T) <= want: return m
    from scipy.sparse import coo_matrix
    from scipy.sparse.csgraph import connected_components
    part = connected_components(coo_matrix((np.ones(len(T) * 2), (np.r_[T[:, 0], T[:, 1]], np.r_[T[:, 1], T[:, 2]])), (len(u), len(u))), directed=False)[1][T[:, 0]]; ps, ts, o = [], [], 0
    for c in np.unique(part):       # every lock for itself, so that none goes flat
        t = T[part == c]; v, t = np.unique(t, return_inverse=True); t = t.reshape(-1, 3); q = u[v]; n = max(int(len(t) * want / len(T)), min(len(t), 10))
        if n < len(t):
            for how in (3, 5, 7, 9):
                q2, t2 = fs.simplify(q.astype(np.float32), t.astype(np.int32), target_reduction=1 - n / len(t), agg=how)
                if len(t2) <= n * 1.1: break
            if len(t2) >= 4: q, t = np.asarray(q2, float), np.asarray(t2, int)
        ps.append(q); ts.append(t + o); o += len(q)
    p, t = np.concatenate(ps), np.concatenate(ts); k = cKDTree(m['p']).query(p)[1]; fn = np.cross(p[t[:, 1]] - p[t[:, 0]], p[t[:, 2]] - p[t[:, 0]]); nor = np.zeros(p.shape)
    for i in range(3): np.add.at(nor, t[:, i], fn)
    size = np.zeros(len(p)); [np.add.at(size, t[:, i], np.linalg.norm(fn, axis=1)) for i in range(3)]; flat = np.linalg.norm(nor, axis=1) < .4 * size; nor[flat] = p[flat] - [0, 1.05, 0]       # both sides of a thin lock
    nor /= np.maximum(np.linalg.norm(nor, axis=1), 1e-9)[:, None]
    return {'p': p, 'n': nor, 'shade': np.ones(len(p)), 'way': m['way'][k], 'b': m['b'][k], 'idx': t}


def main(h, s): return next((p for p in SLOT[s][0] if p + '_near' in h), None) if s != 'body' else 'Body'


def unwrap(m, box, keep=None):
    """A new layout for the whole piece, no two places on the same paint."""
    import xatlas
    x, y, w, h = box; side = int((w * h) ** .5); at = xatlas.Atlas(); at.add_mesh((m['p'] * m.get('k', np.ones(len(m['p'])))[:, None]).astype(np.float32) * 10, m['idx'].astype(np.uint32), m['n'].astype(np.float32)); c = xatlas.ChartOptions(); c.max_iterations = 4; c.normal_deviation_weight = 1.0; o = xatlas.PackOptions(); o.padding = 4; o.resolution = side; o.bruteForce = True
    at.generate(c, o); v, idx, uv = at[0]; r = {k: m[k][v] for k in ('p', 'n', 'shade', 'way', 'b')}; r['shade'] = np.ones(len(v)); uv = uv * [w - 6, h - 6] + [x + 3, y + 3]
    if keep: r[keep] = m[keep][v]
    return {**r, 'uv': uv / 1024, 'idx': idx.astype(int)}


def texels(m, N):
    """Every pixel of the sheet that lies on the piece: where it is, and which way it looks."""
    uv = m['uv'] * N; P, K, W = [], [], []
    for t, tri in enumerate(m['idx']):
        a, b, c = uv[tri]; lo = np.floor(np.minimum(np.minimum(a, b), c) - 1).astype(int); hi = np.ceil(np.maximum(np.maximum(a, b), c) + 1).astype(int); d = (b[0] - a[0]) * (c[1] - a[1]) - (c[0] - a[0]) * (b[1] - a[1])
        if abs(d) < 1e-9: continue
        X, Y = np.meshgrid(np.arange(lo[0], hi[0]), np.arange(lo[1], hi[1])); x, y = X.ravel() + .5 - a[0], Y.ravel() + .5 - a[1]; u = (x * (c[1] - a[1]) - (c[0] - a[0]) * y) / d; v = ((b[0] - a[0]) * y - x * (b[1] - a[1])) / d; w = np.stack([1 - u - v, u, v], 1); ok = (w > -.0001).all(1)
        P.append(np.stack([X.ravel(), Y.ravel()], 1)[ok]); K.append(np.full(ok.sum(), t)); W.append(w[ok])
    P, K, W = np.concatenate(P), np.concatenate(K), np.concatenate(W); T = m['idx'][K]
    return P, (m['p'][T] * W[:, :, None]).sum(1), (m['n'][T] * W[:, :, None]).sum(1)


def nearest(p, A, B, C):
    """The closest place on triangles, as shares of the corners."""
    ab, ac, ap = B - A, C - A, p - A; dot = lambda a, b: (a * b).sum(-1); d00, d01, d11, d20, d21 = dot(ab, ab), dot(ab, ac), dot(ac, ac), dot(ap, ab), dot(ap, ac); den = np.maximum(d00 * d11 - d01 * d01, 1e-14); v = (d11 * d20 - d01 * d21) / den; w = (d00 * d21 - d01 * d20) / den
    best = np.stack([1 - v - w, v, w], -1); inside = (best >= 0).all(-1); r = np.where(inside, 0.0, 9.0)
    for i, j, P, Q in ((0, 1, A, B), (1, 2, B, C), (2, 0, C, A)):
        e = Q - P; t = np.clip(dot(p - P, e) / np.maximum(dot(e, e), 1e-14), 0, 1); dd = np.linalg.norm(p - P - e * t[..., None], axis=-1); s = np.zeros(best.shape); s[..., i] = 1 - t; s[..., j] = t; k = ~inside & (dd < r); best[k] = s[k]; r = np.where(k, dd, r)
    return best


def hit(p, d, A, B, C, reach):
    """The first triangle that each ray meets: its number (or -1) and the shares of its corners."""
    import trimesh
    m = trimesh.Trimesh(np.stack([A, B, C], 1).reshape(-1, 3) * 100, np.arange(len(A) * 3).reshape(-1, 3), process=False); at, ray, tri = m.ray.intersects_location(p * 100, d, multiple_hits=False); at /= 100; k = np.linalg.norm(at - p[ray], axis=1) < reach
    no = np.full(len(p), -1); W = np.zeros((len(p), 3)); at, ray, tri = at[k], ray[k], tri[k]; no[ray] = tri; W[ray] = nearest(at, A[tri], B[tri], C[tri]); return no, W


def move(piece, source, sheet, N, slot, wide=1, hood=False):
    """The paint of source (parts of one hero), laid on the shared piece: what is seen when looking straight at it, else what lies nearest. Returns pixels, colours and how solid they are."""
    P, pos, nor = texels(piece, N); nor /= np.maximum(np.linalg.norm(nor, axis=1), 1e-6)[:, None]; o = 0; M = {k: [] for k in ('p', 'n', 'uv', 'shade', 'idx')}
    for m in source:
        for k in M: M[k].append(m[k] + (o if k == 'idx' else 0))
        o += len(m['p'])
    M = {k: np.concatenate(v) for k, v in M.items()}; T = M['idx']
    if slot == 'cape': pos = pos * [abs(M['p'][:, 0]).max() / abs(piece['p'][:, 0]).max() * .995, 1, 1]       # his cloak, spread to the full width
    A, B, C = (M['p'][T[:, i]] for i in range(3)); Q, tri = points(M, 60000, np.random.RandomState(3)); fn = np.cross(B - A, C - A); fn /= np.maximum(np.linalg.norm(fn, axis=1), 1e-12)[:, None]; fn *= np.sign((fn * M['n'][T].mean(1)).sum(1) + 1e-9)[:, None]
    tree = cKDTree(np.hstack([Q, fn[tri] * .04])); col = np.zeros((len(P), 4)); H_, W_ = sheet.shape[:2]; out, deep = RAY.get(slot, (.02, .04)); look = -nor
    if slot == 'skirt': look = -nor * [1, 0, 1]; look /= np.maximum(np.linalg.norm(look, axis=1), 1e-6)[:, None]
    for i in range(0, len(P), 60000):
        z = slice(i, i + 60000); ok, w1 = hit(pos[z] - look[z] * out, look[z], A, B, C, out + deep)
        q = pos[z] + nor[z] * .006; k = tri[tree.query(np.hstack([q, nor[z] * .04]), 10)[1]]; w = nearest(q[:, None], A[k], B[k], C[k]); c = (np.stack([A[k], B[k], C[k]], 2) * w[..., None]).sum(2); d = q[:, None] - c; far = np.linalg.norm(d, axis=-1) + .05 * (1 - (fn[k] * nor[z][:, None]).sum(-1)); b = far.argmin(1); r = np.arange(len(b)); k, w = k[r, b], w[r, b]; off = np.linalg.norm(d[r, b], axis=1) > EDGE.get(slot, .035 * wide)
        y = ok >= 0; k[y] = ok[y]; w[y] = w1[y]
        uv = (M['uv'][T[k]] * w[..., None]).sum(1); sh = (M['shade'][T[k]] * w).sum(1); x, y_ = np.clip(uv[:, 0] * W_ - .5, 0, W_ - 1.001), np.clip(uv[:, 1] * H_ - .5, 0, H_ - 1.001); x0, y0 = x.astype(int), y_.astype(int); fx, fy = (x - x0)[:, None], (y_ - y0)[:, None]
        rgb = (sheet[y0, x0] * (1 - fx) + sheet[y0, x0 + 1] * fx) * (1 - fy) + (sheet[y0 + 1, x0] * (1 - fx) + sheet[y0 + 1, x0 + 1] * fx) * fy; cold = np.array([.62, .66, .84]); col[z, :3] = rgb * (cold + (1 - cold) * sh[:, None])
        col[z, 3] = 255 * ((y | ~off) if slot not in ('body', 'head') else 1)      # past the edge of his cloth
    if wide > 1 and slot == 'skirt': col[pos[:, 1] > .44, 3] = 255       # from afar nothing else closes the waist
    if wide > 1 and slot == 'hair' and hood: col[pos[:, 2] < .1, 3] = 0       # nor may hair come through a hood
    return P, col


RAY = {'skirt': (.14, .09), 'cape': (.10, .10), 'mantle': (.05, .05), 'hair': (.04, .05), 'body': (.025, .03), 'head': (.012, .02), 'shoulders': (.06, .06), 'belt': (.05, .05), 'collar': (.05, .05), 'tail': (.01, .01)}      # from how far outside, and how deep, to look
HOODED = 'archer cleric_2 forest_ranger forest_ranger_3 red_wizard assassin_2 astrologer fire_ranger_2'.split()
EDGE = {'skirt': .009, 'cape': .014, 'mantle': .018}       # how far past the end of his cloth the paint still goes on
LEVEL = {'near': lambda s: 'near' if s in ('body', 'head', 'sword', 'helmet', 'tail') else 'raid', 'raid': lambda s: 'raid', 'far': lambda s: 'far'}


def loose(h, body):
    """What sticks out of a body made in one piece."""
    m = h['Body_near']; c = m['p'][m['idx']].mean(1); d = cKDTree(points(body, 30000, np.random.RandomState(4))[0]).query(c)[0]; return {**m, 'idx': m['idx'][(d > .02) | ((c[:, 1] > .42) & (c[:, 1] < .61) & (abs(c[:, 0]) < .3))]}, {**m, 'idx': m['idx'][d <= .03]}


def whole(h):
    """The plate hero: the end of his scarf becomes a part of its own, sword and scabbard one part."""
    for lv in SIZE:
        m = h['Body_' + lv]; k = ((m['b'][:, :4] == rig.NAMES.index('Tail')) * m['b'][:, 4:]).sum(1)[m['idx']].max(1) > .05; h['Tail_' + lv] = {**m, 'idx': m['idx'][k]}; a, b = h['Sword_' + lv], h.get('Sheath_' + lv)
        if b: h['Sword_' + lv] = {q: np.concatenate([a[q], b[q] + (len(a['p']) if q == 'idx' else 0)]) for q in a}


def origin(h, s, body, name):
    src = [h[p + '_near'] for p in SLOT[s][0] if p + '_near' in h]; who = {'cleric_mail': 'cleric', 'knight': 'paladin'}.get(name, name)
    if s == 'head' and 'Beard_near' in h and len(h['Beard_near']['idx']) < 100: src.append(h['Beard_near'])
    if who in LOOSE and (s == 'body' or s in LOOSE[who]): out, rest = loose(h, body); src = [rest] + src[1:] if s == 'body' else src + [out] + ([h['Belt_near']] if s == 'skirt' and 'Belt_near' in h else [])
    return src


def sheets(job):
    name, h, pieces, wears = job; sheet = np.asarray(Image.open(SRC + name + '.png').convert('RGB')).astype(float)
    for lv, small in SIZE.items():
        N = 1024 if lv == 'near' else small * 2; pic = np.zeros((N, N, 4)); got = np.zeros((N, N), bool)
        for s, who in wears.items():
            m = pieces.get((s, who, lv))
            if m is None: continue
            P, col = move(m, origin(h, s, pieces['body', wears['body'], 'near'], name), sheet, N, s, 3 if lv == 'far' else 1, name in HOODED); P = np.clip(P, 0, N - 1); pic[P[:, 1], P[:, 0]] = col; got[P[:, 1], P[:, 0]] = True
        i = distance_transform_edt(~got, return_distances=False, return_indices=True); pic = pic[i[0], i[1]]; pic = pic if N == small else pic.reshape(small, 2, small, 2, 4).mean((1, 3)); Image.fromarray(np.uint8(np.clip(pic, 0, 255).round()), 'RGBA').save(OUT + name + '_' + lv + '.webp', quality=92, method=4, exact=True)
    return name


if __name__ == '__main__':
    os.makedirs(OUT, exist_ok=True); H = {h: load(SRC + h + '.glb') for g in ARMOUR.values() for h in g.split()}; whole(H['plate_hero']); H['cleric'].update({k.replace('Cape', 'Mantle'): H['cleric'].pop(k) for k in ('Cape_near', 'Cape_raid', 'Cape_far')}); shape = groups(H); pieces = {}
    for s, who in shape.items():
        for b in sorted(set(who.values())):
            for lv in SIZE:
                m = bell(H, lv) if s == 'skirt' else light(H[b]['Hair_near'], 440 if b in ('cleric', 'arctic_ranger') else 300) if s == 'hair' and lv == 'near' else light(H[b]['Hair_raid'], 48) if s == 'hair' and lv == 'far' else H[b].get(main(H[b], s) + '_' + LEVEL[lv](s))
                if (s, lv) == ('head', 'far') and b != 'red_wizard_2': m = {**m, 'p': m['p'] * np.where(m['p'][:, 2:] < 0, [.86, 1, .78], [1, 1, 1])}       # the back of the head stays inside the hair
                if m is not None: pieces[s, b, lv] = unwrap(m, SLOT[s][1])
    kind = {h: a for a, g in ARMOUR.items() for h in g.split()}; label = {(s, b): s + '-' + (kind[b] if s == 'body' else ('bald' if b == 'red_wizard_2' else 'all') if s == 'head' else b) for s, b, _ in pieces}
    rig.write(OUT + 'shared_heroes.glb', {label[s, b] + '_' + lv: {**m, 'idx': m['idx'].ravel()} for (s, b, lv), m in pieces.items()})
    wears = {h: {s: shape[s][h] for s in SLOT if h in shape[s]} for h in H}; names = {**{h: h for h in H}, **RECOLOUR}
    json.dump({n: [label[s, b] for s, b in wears[h].items()] for n, h in names.items()}, open(OUT + 'looks.json', 'w'), indent=0); import knight_2; knight_2.join()       # he has no single model
    for s in SLOT: print(s.ljust(10), len(set(shape[s].values())), 'shapes for', len(shape[s]), {b: '/'.join(str(len(pieces[s, b, l]['idx'])) if (s, b, l) in pieces else '0' for l in SIZE) for b in sorted(set(shape[s].values()))})
    for lv in SIZE: t = [sum(len(pieces[s, b, lv]['idx']) for s, b in w.items() if (s, b, lv) in pieces) for w in wears.values()]; print(lv, 'triangles a hero', min(t), sum(t) // len(t), max(t))
    from multiprocessing import Pool
    want = sys.argv[1:] or list(names); jobs = [(n, H[h], pieces, wears[h]) for n, h in names.items() if n in want]
    with Pool(4) as p:
        for n in p.imap_unordered(sheets, jobs): print(n, flush=True)
    import heal; heal.heal('shared', want)
