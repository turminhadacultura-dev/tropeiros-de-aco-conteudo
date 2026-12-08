import bpy, sys, json
for path in sys.argv[sys.argv.index("--")+1:]:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=path)
    out=[]
    for o in bpy.data.objects:
        if o.type!='MESH': continue
        out.append({"n":o.name,"loc":[round(v,3) for v in o.location],"rot":[round(v,3) for v in o.rotation_euler],"scl":[round(v,3) for v in o.scale]})
    print("ORIG::"+json.dumps(out,ensure_ascii=False))
