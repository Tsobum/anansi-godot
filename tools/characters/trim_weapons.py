"""Trims the weapon models to three versions and writes them as plain numbers for bake.gd.

    python -I tools/characters/trim_weapons.py <folder with the pack's fbx files>      (needs `pip install bpy`)

Source: Low Poly Weapon Pack by Kickin' It Studios (use and changes allowed in any game, not for resale as models).
Each weapon stands up along +Y with the hand at the origin; one unit is the height of a hero. The blade faces +X.
"""
import bpy, sys, glob, json, os
from mathutils import Vector
# name: file, length, where the hand holds it (part of the length from the lower end), thicker (across, deep), triangles near/raid/far
WANT = {
    "sword": ("Arming_Sword", .60, .11, (1.9, 2.2), (120, 54, 14)),
    "curved_sword": ("Scimitar", .60, .10, (1.6, 2.6), (180, 58, 16)),
    "dagger": ("Dagger", .32, .16, (1.5, 2.0), (130, 44, 12)),
    "two_handed_sword": ("Great_Sword", .88, .15, (1.7, 2.6), (184, 60, 16)),
    "polearm": ("Halberd", 1.20, .40, (1.7, 1.9), (186, 60, 18)),
    "axe": ("Bearded_Axe", .58, .20, (1.5, 1.9), (196, 60, 18)),
    "hammer": ("War_Hammer", .62, .20, (1.6, 2.4), (224, 60, 20)),
    "staff": ("Wizard_Staff", 1.12, .40, (1.7, 1.7), (154, 60, 18)),
    "bow": ("Bow", .84, .50, (1.0, 0.9), (192, 60, 18)),
}
bpy.context.preferences.filepaths.use_scripts_auto_execute = False
out = {}
for name, (file, length, grip, thick, goals) in WANT.items():
    path = [f for f in glob.glob(os.path.join(glob.escape(sys.argv[-1]), "*.fbx")) if f.endswith("fbx_" + file + ".fbx")][0]
    out[name] = []
    for goal in goals:
        bpy.ops.wm.read_factory_settings(use_empty=True)
        bpy.ops.import_scene.fbx(filepath=path)
        o = [x for x in bpy.data.objects if x.type == "MESH"][0]
        o.data.calc_loop_triangles()
        m = o.modifiers.new("d", "DECIMATE"); m.ratio = min(1.0, goal / len(o.data.loop_triangles))
        e = o.evaluated_get(bpy.context.evaluated_depsgraph_get()); d = e.data; d.calc_loop_triangles()
        p = [o.matrix_world @ v.co for v in d.vertices]
        if name == "bow": p = [Vector((v.y, v.x, v.z)) for v in p]
        else: p = [Vector((v.x, v.y, v.z)) for v in p]
        lo = [min(v[i] for v in p) for i in range(3)]; hi = [max(v[i] for v in p) for i in range(3)]
        if goal == goals[0]: box = (lo, hi)
        lo, hi = box; s = length / (hi[1] - lo[1])
        # the shaft, not the box, is the middle: the mean of the corners near the hand
        near = [v for v in p if abs((v.y - lo[1]) * s - grip * length) < .12 * length] or p
        if goal == goals[0]: mid = ((max(v.x for v in near) + min(v.x for v in near)) / 2, (max(v.z for v in near) + min(v.z for v in near)) / 2)
        q = [[round((v.x - mid[0]) * s * thick[0], 4), round((v.y - lo[1]) * s - grip * length, 4), round((v.z - mid[1]) * s * thick[1], 4)] for v in p]
        mats = [(x.material.name if x.material else "?") for x in o.material_slots]
        tris = [[list(t.vertices), t.material_index, [round(c, 3) for c in ((o.matrix_world.to_3x3() @ t.normal).normalized())]] for t in d.loop_triangles]
        out[name].append({"points": q, "tris": [[t[0], mats[t[1]]] for t in tris]})
    print("WEAPON", name, [len(x["tris"]) for x in out[name]], sorted({t[1] for x in out[name] for t in x["tris"]}))
json.dump(out, open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "weapons.json"), "w"), separators=(",", ":"))
