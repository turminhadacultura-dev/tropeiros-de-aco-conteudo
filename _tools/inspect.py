import bpy, sys, json
for path in sys.argv[sys.argv.index("--")+1:]:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=path)
    objs = []
    for o in bpy.data.objects:
        if o.type != 'MESH': continue
        mats = [m.name for m in o.data.materials if m]
        bb = [o.matrix_world @ __import__('mathutils').Vector(c) for c in o.bound_box]
        xs=[v.x for v in bb]; ys=[v.y for v in bb]; zs=[v.z for v in bb]
        objs.append({"nome": o.name, "mat": mats, "tri": len(o.data.loop_triangles) if o.data.loop_triangles else 0,
                     "min": [round(min(xs),2),round(min(ys),2),round(min(zs),2)],
                     "max": [round(max(xs),2),round(max(ys),2),round(max(zs),2)]})
    print("MODELO::" + json.dumps({"file": path, "objetos": objs}, ensure_ascii=False))
