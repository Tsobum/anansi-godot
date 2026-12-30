# Item icons for the hero page: assets/ui/items.png, cells of 96 px, 10 in a row, in the order of game/ui/item_art.gd (which this script writes).
# Most come from "Low-Poly Fantasy RPG Loot" by Code-Built Props (CC0; made by an AI, so the shop page must say so); the shapes it lacks are drawn here.
# All get the watercolour of the buildings. The pack itself is not in this repository.   python3 -I tools/make_item_icons.py PACK_FOLDER
import os, sys, math
from multiprocessing import Pool
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
ROOT = os.path.dirname(os.path.abspath(__file__)) + '/..'; S, CELL, ROW = 512, 96, 10
WASH = open(ROOT + '/tools/building_kit/tools/make_watercolour.py').read().split('sheet = Image.open(R')[0]
STEEL = (150, 158, 170); LIGHT = (198, 206, 216); DARK = (96, 104, 118); WOOD = (150, 98, 62); WOOD_D = (104, 66, 46); GOLD = (222, 170, 70); GOLD_L = (244, 206, 110); RED = (178, 52, 48); BONE = (226, 216, 194); CRYSTAL = (120, 196, 226); INK = (28, 26, 34)

def along(t, s, a=(70, 442), b=(446, 66)):                           # a point on the diagonal: t from the grip to the tip, s to its left
    dx, dy = b[0] - a[0], b[1] - a[1]; l = math.hypot(dx, dy); return (a[0] + dx * t + dy / l * s, a[1] + dy * t - dx / l * s)
def bar(t0, t1, w0, w1, col, off=0): return [([along(t0, off + w0), along(t1, off + w1), along(t1, off), along(t0, off)], col), ([along(t0, off - w0), along(t1, off - w1), along(t1, off), along(t0, off)], tuple(int(v * .78) for v in col))]
def curved(bend, w, tip, col, edge, t0=.27, n=7):                    # blade that bends away from the diagonal
    out = []; mid = lambda q: bend * math.sin(q * math.pi / 2) ** 2; wide = lambda q: w * (1 + tip * q) * (1 if q < .86 else max(0, (1 - q) / .14))
    for k in range(n):
        a, b = k / n, (k + 1) / n; T = lambda q: t0 + (1 - t0) * q
        out += [([along(T(a), mid(a) + wide(a)), along(T(b), mid(b) + wide(b)), along(T(b), mid(b)), along(T(a), mid(a))], col), ([along(T(a), mid(a) - wide(a)), along(T(b), mid(b) - wide(b)), along(T(b), mid(b)), along(T(a), mid(a))], edge)]
    return out
def grip(col=WOOD_D, end=GOLD, guard=GOLD, gw=40, t=.27): return bar(.03, t - .03, 15, 15, col) + [([along(x, 15), along(x + .02, 15), along(x + .02, -15), along(x, -15)], GOLD_L) for x in (.08, .13, .18)] + bar(-.02, .035, 20, 20, end) + bar(t - .035, t, gw, gw, guard)
def ring(cx, cy, r, n, a0=0): return [(cx + r * math.cos(a0 + 2 * math.pi * k / n), cy + r * math.sin(a0 + 2 * math.pi * k / n)) for k in range(n)]
def gem(cx, cy, r, col, n=8): p = ring(cx, cy, r, n, .4); return [([(cx, cy), p[k], p[(k + 1) % n]], tuple(min(255, int(v * (1.14 - .09 * abs(((k + 5) % n) - n / 2)))) for v in col)) for k in range(n)]
def cloak(col, clasp=GOLD): d = tuple(int(v * .74) for v in col); l = tuple(min(255, int(v * 1.2)) for v in col); return [([(176, 96), (256, 120), (238, 440), (92, 452)], col), ([(336, 96), (256, 120), (274, 440), (420, 452)], d), ([(200, 100), (256, 120), (256, 440), (176, 446)], l), ([(312, 100), (256, 120), (256, 440), (336, 446)], col), ([(168, 72), (256, 48), (344, 72), (330, 128), (256, 150), (182, 128)], l), ([(196, 84), (256, 68), (316, 84), (256, 124)], tuple(int(v * .5) for v in col))] + gem(256, 142, 24, clasp)
def robe(col, trim, belt): d = tuple(int(v * .78) for v in col); return [([(190, 76), (74, 196), (118, 268), (192, 206)], d), ([(322, 76), (438, 196), (394, 268), (320, 206)], tuple(int(v * .66) for v in col)), ([(186, 72), (256, 96), (256, 448), (132, 448)], col), ([(326, 72), (256, 96), (256, 448), (380, 448)], d), ([(186, 72), (214, 66), (270, 230), (242, 240)], trim), ([(326, 72), (298, 66), (242, 214), (264, 236)], trim), ([(168, 236), (344, 236), (350, 274), (164, 274)], belt), ([(132, 448), (380, 448), (376, 424), (136, 424)], trim), ([(238, 256), (268, 256), (280, 352), (252, 352)], belt)]
POLE = bar(-.02, .84, 12, 12, WOOD) + bar(-.05, .02, 17, 17, STEEL)
def tine(s, t0, t1): return [([along(t0, s + 11), along(t1 - .06, s + 11), along(t1, s), along(t0, s)], LIGHT), ([along(t0, s - 11), along(t1 - .06, s - 11), along(t1, s), along(t0, s)], STEEL)]
def claws(col, band): return [([(120, 300), (262, 262), (300, 404), (160, 446)], band), ([(120, 300), (262, 262), (250, 240), (110, 276)], tuple(min(255, int(v * 1.25)) for v in band))] + [q for k in range(3) for q in (([(140 + 48 * k, 282 - 13 * k), (176 + 48 * k, 272 - 13 * k), (274 + 58 * k, 116 - 26 * k), (196 + 50 * k, 168 - 20 * k)], col), ([(176 + 48 * k, 272 - 13 * k), (274 + 58 * k, 116 - 26 * k), (212 + 50 * k, 192 - 20 * k)], tuple(int(v * .76) for v in col)))]
def lute(body, neck, strings): return bar(.40, .86, 17, 13, neck) + bar(.86, 1.0, 26, 20, WOOD_D) + gem(*along(.24, 0), 128, body, 12) + [(ring(*along(.30, 0), 36, 10), (52, 38, 36))] + bar(.06, .10, 48, 48, WOOD_D) + [([along(.08, s), along(.9, s * .35), along(.9, s * .35 - 3), along(.08, s - 5)], strings) for s in (-14, 2, 18)]
def pistol(metal, wood, band): d = tuple(int(v * .76) for v in metal); return [([(64, 330), (150, 226), (212, 262), (136, 410), (84, 404)], wood), ([(136, 410), (212, 262), (236, 272), (164, 420)], tuple(int(v * .72) for v in wood)), ([(150, 226), (440, 128), (448, 158), (212, 262)], wood), ([(166, 200), (446, 100), (454, 130), (180, 236)], metal), ([(180, 236), (454, 130), (458, 146), (188, 252)], d), ([(432, 92), (466, 82), (478, 142), (446, 154)], band), ([(300, 148), (326, 139), (342, 188), (316, 198)], band), ([(196, 180), (226, 128), (254, 140), (232, 196)], d), ([(214, 270), (262, 254), (268, 312), (228, 318)], None)] + [([(214, 268), (226, 264), (236, 306), (262, 296), (258, 256), (270, 252), (276, 306), (230, 320)], band)]
def totem(col, a, b): d = tuple(int(v * .72) for v in col); return [([(176, 60), (256, 40), (256, 460), (190, 452)], col), ([(336, 60), (256, 40), (256, 460), (322, 452)], d), ([(120, 150), (182, 128), (184, 196), (140, 200)], a), ([(392, 150), (330, 128), (328, 196), (372, 200)], tuple(int(v * .8) for v in a)), ([(178, 214), (334, 214), (330, 236), (182, 236)], a), ([(182, 340), (330, 340), (328, 362), (184, 362)], a)] + [(q, c) for y in (112, 268) for q, c in ((ring(222, y, 20, 6), b), (ring(290, y, 20, 6), b), (ring(222, y, 8, 5), INK), (ring(290, y, 8, 5), INK), ([(226, y + 44), (286, y + 44), (270, y + 72), (242, y + 72)], (62, 40, 36)))]
DRAWN = {
    'katana': curved(-34, 15, -.1, LIGHT, STEEL) + grip((62, 58, 74), GOLD, DARK, 34), 'storm_katana': curved(-34, 15, -.1, (170, 226, 246), (84, 150, 206)) + grip((52, 60, 104), GOLD, GOLD, 34),
    'short_katana': curved(-18, 16, -.1, LIGHT, STEEL, .34) + grip((58, 78, 72), DARK, GOLD, 32, .34), 'curved_sword': curved(-74, 21, .55, LIGHT, STEEL) + grip(WOOD_D, GOLD, GOLD, 46),
    'trident': POLE + bar(.70, .75, 74, 74, DARK) + tine(0, .74, 1.06) + tine(63, .72, .97) + tine(-63, .72, .97), 'halberd': POLE + tine(0, .82, 1.06) + [([along(.62, 10), along(.86, 10), along(.95, 112), along(.76, 134), along(.57, 104)], LIGHT), ([along(.57, 104), along(.76, 134), along(.95, 112), along(.76, 104)], STEEL), ([along(.70, -10), along(.80, -10), along(.76, -86)], STEEL)] + bar(.62, .86, 18, 18, DARK),
    'lance': bar(.30, 1.05, 36, 2, BONE) + bar(.44, .5, 33, 30, RED) + bar(.62, .67, 24, 21, RED) + bar(.24, .31, 62, 44, STEEL) + bar(-.02, .25, 15, 15, WOOD_D), 'dragon_lance': bar(.30, 1.05, 38, 2, (222, 96, 62)) + bar(.44, .5, 35, 32, GOLD) + bar(.62, .67, 26, 22, GOLD) + bar(.24, .31, 66, 46, GOLD) + bar(-.02, .25, 15, 15, WOOD_D),
    'club': bar(.0, .30, 16, 20, WOOD_D) + bar(.30, .82, 24, 56, WOOD) + bar(.82, .98, 56, 34, WOOD) + [q for t, s in ((.5, 26), (.66, -24), (.78, 22), (.86, -18)) for q in gem(*along(t, s), 17, LIGHT, 6)], 'greatsword': bar(.26, .90, 34, 30, LIGHT) + bar(.90, 1.05, 30, 1, LIGHT) + grip(WOOD_D, STEEL, DARK, 72, .26), 'holy_sword': bar(.26, .90, 32, 28, (246, 240, 220)) + bar(.90, 1.05, 28, 1, (246, 240, 220)) + bar(.30, .8, 8, 6, GOLD_L) + grip((60, 84, 142), GOLD, GOLD, 78, .26) + gem(*along(.25, 0), 26, CRYSTAL),
    'claws': claws(LIGHT, (122, 78, 54)), 'wraps': [([(150, 190), (330, 130), (392, 300), (212, 364)], BONE), ([(150, 190), (330, 130), (318, 98), (176, 116), (138, 158)], (244, 236, 218)), ([(212, 364), (392, 300), (400, 386), (246, 440)], (196, 182, 158))] + [([(158 + 16 * k, 214 + 44 * k), (338 + 16 * k, 152 + 44 * k), (342 + 16 * k, 164 + 44 * k), (162 + 16 * k, 226 + 44 * k)], (186, 168, 142)) for k in range(5)] + [([(180, 126), (206, 120), (212, 172), (186, 182)], (206, 192, 168)), ([(262, 108), (286, 106), (294, 146), (268, 154)], (206, 192, 168)), ([(118, 214), (152, 190), (184, 278), (152, 296)], (226, 212, 188))],
    'pistol': pistol(STEEL, WOOD, GOLD), 'sky_pistol': pistol((140, 196, 226), (74, 84, 136), GOLD), 'lute': lute((206, 142, 78), WOOD, BONE), 'siren_lute': lute((92, 172, 178), (214, 206, 190), GOLD_L),
    'cloak': cloak((158, 58, 54)), 'shadow_cloak': cloak((82, 74, 116), (170, 120, 206)), 'banner_cloak': cloak((58, 96, 158), GOLD_L), 'robe': robe((186, 172, 142), WOOD, WOOD_D), 'blue_robe': robe((74, 116, 188), GOLD_L, GOLD), 'gi': robe((232, 226, 212), (206, 198, 182), (56, 50, 58)),
    'totem': totem(WOOD, (98, 148, 86), GOLD_L), 'heart_totem': totem((122, 92, 66), (214, 92, 80), (150, 220, 130)),
}
A = lambda n: 'RL_' + n      # items of the Equipment tab -> picture
PACK = {
    'wpn_short_sword': 'Weapon_Dagger_Gold', 'wpn_iron_sword': 'Weapon_Sword_Iron', 'wpn_steel_blade': 'Weapon_Sword_Iron', 'wpn_rapier': 'Weapon_Sword_Gold', 'uniq_crowds_roar': 'Weapon_Sword_Crystal',
    'wpn_oak_staff': 'Weapon_Staff_Iron', 'wpn_crystal_rod': 'Weapon_Staff_Crystal', 'uniq_void_staff': 'Weapon_Staff_Gold', 'wpn_mace_sun': 'Weapon_Mace_Iron', 'wpn_morningstar': 'Weapon_Mace_Gold', 'uniq_mercys_flail': 'Weapon_Mace_Gold', 'uniq_headsplitter': 'Weapon_Mace_Crystal', 'wpn_hammer': 'Tool_Hammer',
    'wpn_knife': 'Weapon_Dagger_Iron', 'wpn_dagger': 'Weapon_Dagger_Iron', 'uniq_repeatcutter': 'Weapon_Dagger_Gold', 'uniq_widows_kiss': 'Weapon_Dagger_Crystal', 'wpn_spear': 'Weapon_Spear_Iron', 'uniq_zinkrof': 'Weapon_Spear_Crystal', 'wpn_great_axe': 'Weapon_Axe_Iron',
    'wpn_bow': 'Weapon_Bow_Iron', 'wpn_long_bow': 'Weapon_Bow_Iron', 'uniq_emberstring': 'Weapon_Bow_Gold', 'leg_frostwind_longbow': 'Weapon_Bow_Crystal', 'uniq_hurricane': 'Weapon_Bow_Crystal', 'wpn_crossbow': 'Weapon_Crossbow_Iron',
    'arm_leather': 'Armour_Chestplate_Leather', 'arm_light_leather': 'Armour_Chestplate_Leather', 'arm_studded': 'Armour_Chestplate_Leather', 'arm_plate': 'Armour_Chestplate_Iron', 'arm_half_plate': 'Armour_Chestplate_Iron', 'arm_elf_plate': 'Armour_Chestplate_Gold', 'uniq_ironwill_plate': 'Armour_Chestplate_Iron', 'uniq_herald_arzon': 'Armour_Chestplate_Gold',
    'arm_iron_shield': 'Shield_Heater_Iron', 'arm_bone_shield': 'Shield_Round_Wood', 'arm_tower_shield': 'Shield_Tower', 'arm_buckler': 'Shield_Buckler', 'arm_kite_shield': 'Shield_Kite_Gold', 'uniq_mirrorshield': 'Shield_Ward_Crystal', 'uniq_anvil_bulwark': 'Shield_Tower',
    'acc_ring_prot': 'Jewel_Ring_Sapphire', 'acc_ring_might': 'Jewel_Ring_Ruby', 'uniq_sirens_ring': 'Jewel_Ring_Emerald', 'uniq_spymaster_signet': 'Jewel_Ring_Gold', 'uniq_astrolabe': 'Quest_Compass', 'uniq_engineers_lens': 'Jewel_Ring_Silver',
    'acc_amulet': 'Jewel_Amulet_Gold', 'acc_circlet': 'Quest_Crown', 'uniq_mindlance': 'Quest_Crown', 'acc_holy_symbol': 'Jewel_Amulet_Gold', 'uniq_tearsofalamir': 'Jewel_Amulet_Crystal', 'uniq_wardens_oath': 'Jewel_Amulet_Gold', 'uniq_censer_purity': 'Quest_Lantern', 'leg_lifebloom_seed': 'Gem_Emerald', 'uniq_corsair_compass': 'Quest_Compass', 'leg_phoenix_feather': 'Material_Feather',
}
TINT = {      # the pack's breastplates in other metals, for mail and for named armour
    'arm_chainmail': ('Iron', (.86, .88, .92), 1), 'arm_banded_chain': ('Iron', (.92, .84, .74), 1), 'arm_scale': ('Iron', (.66, .92, .74), 1), 'arm_elf_chain': ('Iron', (.98, 1.04, .84), 1), 'uniq_burningchain': ('Iron', (1.45, .74, .46), 1), 'uniq_drowplate': ('Iron', (.66, .58, .92), 0), 'uniq_bloodskin': ('Leather', (1.35, .62, .62), 0),
}
OWN = {
    'wpn_flamberge': 'greatsword', 'uniq_holy_avenger': 'holy_sword', 'uniq_kings_guard': 'holy_sword', 'wpn_katana': 'katana', 'wpn_daito': 'katana', 'wpn_wakizashi': 'short_katana', 'wpn_ninjato': 'short_katana', 'uniq_storm_edge': 'storm_katana', 'wpn_cutlass': 'curved_sword', 'wpn_scimitar': 'curved_sword', 'wpn_trident': 'trident', 'wpn_halberd': 'halberd', 'wpn_lance': 'lance', 'leg_dragonheart_lance': 'dragon_lance', 'wpn_war_club': 'club',
    'wpn_claw': 'claws', 'wpn_hand_wraps': 'wraps', 'uniq_iron_palm': 'wraps', 'wpn_flintlock': 'pistol', 'uniq_sky_dancer': 'sky_pistol', 'wpn_lute': 'lute', 'uniq_sirens_lyre': 'siren_lute', 'acc_cloak': 'cloak', 'uniq_shadowstep': 'shadow_cloak', 'uniq_last_keep_banner': 'banner_cloak', 'arm_robe': 'robe', 'uniq_blueshroud': 'blue_robe', 'arm_gi': 'gi', 'acc_totem': 'totem', 'uniq_heartwood_totem': 'heart_totem',
}
def outlined(im, w=9):
    a = im.getchannel('A'); wide = a.filter(ImageFilter.GaussianBlur(w / 2)).point(lambda v: min(255, v * 6)); o = Image.new('RGBA', im.size, INK + (0,)); o.putalpha(wide); o.alpha_composite(im); return o
def draw(parts):
    im = Image.new('RGBA', (S * 2, S * 2)); d = ImageDraw.Draw(im)
    for p, col in parts:
        if col: q = [(x * 2, y * 2) for x, y in p]; d.polygon(q, fill=col + (255,)); d.line(q + [q[0]], fill=tuple(int(v * .62) for v in col) + (255,), width=4)
    return outlined(im.resize((S, S), Image.LANCZOS))
def mail(im):                                                        # rings of mail over the metal
    a = im.getchannel('A'); o = Image.new('RGBA', im.size); d = ImageDraw.Draw(o)
    for r in range(0, S // 20):
        for k in range(0, S // 24): x, y = k * 24 + 12 * (r % 2), r * 20; d.arc((x, y, x + 24, y + 22), 10, 170, fill=(48, 50, 60, 150), width=5)
    inner = a.filter(ImageFilter.MinFilter(25)); o.putalpha(Image.fromarray((np.array(o.getchannel('A')) * (np.array(inner) / 255.)).astype('uint8'))); im.alpha_composite(o); return im
def load(pack, n): return Image.open(f'{pack}/Icons/RL_{n}/RL_{n}_outline_512.png').convert('RGBA')

kit = {'__file__': ROOT + '/tools/building_kit/tools/make_watercolour.py', '__name__': 'wash'}; exec(WASH, kit)
def wet(job):
    k, a = job; ground = Image.new('RGBA', (S, S), (238, 228, 206, 255)); ground.alpha_composite(a); w = kit['paint'](ground, 7 + k, False).convert('RGBA'); w.putalpha(a.getchannel('A')); return w.resize((CELL - 4, CELL - 4), Image.LANCZOS)

if __name__ == '__main__':
    pack = sys.argv[1]
    order, cell = [], {}
    def add(key, make):
        if key not in order: order.append(key); cell[key] = make()
        return order.index(key)
    where = {}
    for i, n in PACK.items(): where[i] = add(n, lambda: load(pack, n))
    for i, (n, t, m) in TINT.items():
        def make():
            im = load(pack, 'Armour_Chestplate_' + n); a = np.array(im).astype(float); a[..., :3] = np.clip(a[..., :3] * t, 0, 255); im = Image.fromarray(a.astype('uint8')); return mail(im) if m else im
        where[i] = add(i, make)
    for i, n in OWN.items(): where[i] = add(n, lambda: draw(DRAWN[n]))
    sheet = Image.new('RGBA', (ROW * CELL, -(-len(order) // ROW) * CELL))
    with Pool() as pool:
        for k, w in enumerate(pool.map(wet, [(k, cell[n]) for k, n in enumerate(order)])): sheet.paste(w, (k % ROW * CELL + 2, k // ROW * CELL + 2))
    sheet.save(ROOT + '/assets/ui/items.png')
    lines = ''.join('\t"%s": %d,\n' % (i, where[i]) for i in sorted(where))
    open(ROOT + '/game/ui/item_art.gd', 'w').write('class_name ItemArt\n## Pictures of the items of the Equipment tab. Written by tools/make_item_icons.py: change it there.\n\nconst CELL := %d\nconst ROW := %d\nconst PLACE := {\n%s}\n\n## Null for an item without a picture.\nstatic func picture(id: String) -> AtlasTexture:\n\tif not PLACE.has(id):\n\t\treturn null\n\tvar t := AtlasTexture.new()\n\tt.atlas = preload("res://assets/ui/items.png")\n\tt.region = Rect2(PLACE[id] %% ROW * CELL, PLACE[id] / ROW * CELL, CELL, CELL)\n\treturn t\n' % (CELL, ROW, lines))
    print(len(where), 'items,', len(order), 'pictures')
