# Everything heroes wear over their shared pieces (hoods, hats, masks, quivers, swords on the back) in one file with one sheet, for the game.
#   python3 tools/characters/worn.py     writes assets/figures/shared/headgear.glb, headgear_near|raid|far.webp and wears.json
import json
import numpy as np
from PIL import Image
import rig, shared as K
WEARS = {'knight': ['hat-tiara'], 'astrologer': ['hat-veil'], 'forest_ranger': ['hat-hood'], 'forest_ranger_2': ['back-quiver'], 'mage': ['hat-witch_hat'], 'assassin_2': ['hat-black_hood', 'mask-skull_mask'], 'archer': ['hat-green_hood'], 'archer_2': ['back-hip_quiver'], 'arctic_ranger': ['back-quiver'], 'forest_ranger_3': ['hat-leaf_hood', 'back-quiver'], 'cleric_2': ['hat-white_hood'], 'paladin_3': ['back-great_sword'], 'pirate_2': ['back-hip_sword'], 'fire_ranger': ['mask-face_cloth', 'back-back_sword'], 'red_wizard': ['hat-red_hood'], 'fire_ranger_2': ['hat-turban', 'mask-brown_cloth']}
out = {}
for w in sorted({w for L in WEARS.values() for w in L}):
    for name, m in K.load(K.SRC + w.split('-')[1] + '.glb').items(): out[w + '_' + name.rsplit('_', 1)[1]] = {**m, 'idx': m['idx'].ravel()}
rig.write(K.OUT + 'headgear.glb', out); json.dump(WEARS, open(K.OUT + 'wears.json', 'w'), indent=0); sheet = Image.open(K.SRC + 'headgear.png').convert('RGB')
for lv, n in K.SIZE.items(): sheet.resize((n, n), Image.LANCZOS).save(K.OUT + 'headgear_' + lv + '.webp', quality=92, method=4)
