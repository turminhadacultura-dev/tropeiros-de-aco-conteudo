# Tira fotos de um .glb (frente, tres quartos, lado e costas) para conferir o modelo.
#   blender -b --factory-startup --python previa_glb.py -- saida a.glb [b.glb ...]
import os
import sys
import bpy
from mathutils import Vector

args = sys.argv[sys.argv.index("--") + 1:]
saida = args[0]
os.makedirs(saida, exist_ok=True)

for path in args[1:]:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=path)
    cena = bpy.context.scene
    objs = [o for o in cena.objects if o.type == "MESH"]
    lo = Vector((1e9, 1e9, 1e9))
    hi = -lo
    for o in objs:
        for c in o.bound_box:
            w = o.matrix_world @ Vector(c)
            lo = Vector(map(min, lo, w))
            hi = Vector(map(max, hi, w))
    centro = (lo + hi) / 2
    raio = max((hi - lo).length / 2, 0.3)

    cena.render.engine = "BLENDER_WORKBENCH"
    cena.display.shading.light = "STUDIO"
    cena.display.shading.color_type = "MATERIAL"
    cena.display.shading.show_shadows = True
    cena.display.shading.show_cavity = True
    cena.render.resolution_x = 700
    cena.render.resolution_y = 700
    cena.world = cena.world or bpy.data.worlds.new("mundo")

    cam_data = bpy.data.cameras.new("REF_cam")
    cam_data.lens = 50
    cam = bpy.data.objects.new("REF_cam", cam_data)
    cena.collection.objects.link(cam)
    cena.camera = cam

    nome = os.path.splitext(os.path.basename(path))[0]
    vistas = {"frente": (0, -1, 0.15), "tres_quartos": (0.8, -1, 0.55), "lado": (1, 0, 0.1), "costas": (-0.5, 1, 0.3)}
    for v, d in vistas.items():
        d = Vector(d).normalized()
        cam.location = centro + d * raio * 3.6
        cam.rotation_euler = (centro - cam.location).to_track_quat("-Z", "Y").to_euler()
        cena.render.filepath = os.path.join(saida, "%s_%s.png" % (nome, v))
        bpy.ops.render.render(write_still=True)
    print("PREVIA_OK", nome)
