"""Blender: --background --python Montar-Capanga.py -- /pasta/do/pacote"""
import sys
from pathlib import Path

import bpy
from mathutils import Matrix, Vector

root = Path(sys.argv[sys.argv.index("--") + 1]).resolve()
source = root / "Corvo-Capanga.blend"
preview = "--preview" in sys.argv
if preview:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    for name, pos in [("corpo", (0, 0, .5)), ("braco_d", (-.30, 0, 1.01)),
                      ("punho", (-.566, -.38, .875))]:
        bpy.ops.object.empty_add(location=pos)
        bpy.context.object.name = name
else:
    bpy.ops.wm.open_mainfile(filepath=str(source))

scene = bpy.context.scene
body, arm, hand = (bpy.data.objects[name] for name in ("corpo", "braco_d", "punho"))
scene.frame_set(1)
bpy.context.view_layer.update()
body_origin = body.matrix_world.translation.copy()
shoulder = Vector((-.30, 0, 1.01))
hand_origin = Vector((-.566, -.38, .875))
hip = body_origin + Vector((-.363, -.08, .23))

bpy.ops.wm.obj_import(filepath=str(root / "Revolver_02.obj"), forward_axis='Y', up_axis='Z')
parts = [obj for obj in bpy.context.selected_objects if obj.type == "MESH"]
assert parts, "OBJ sem malha"
bpy.context.view_layer.objects.active = parts[0]
bpy.ops.object.join()
prop = bpy.context.object
prop.name = "Revólver do Capanga"
points = [prop.matrix_world @ v.co for v in prop.data.vertices]
low, high = min(p.z for p in points), max(p.z for p in points)
scale = .285 / (high - low)
pivot = Vector((0, -.81, -1.48))
for vertex, p in zip(prop.data.vertices, points):
    x,y,z = (p-pivot)*scale
    vertex.co = Vector((x, -y, -z))
prop.matrix_world = Matrix.Identity(4)

hide = bpy.data.materials.new("Couro escuro do coldre")
hide.diffuse_color = (.072, .031, .016, 1)
hide.use_nodes = True
hide.node_tree.nodes.get("Principled BSDF").inputs["Base Color"].default_value = hide.diffuse_color
def piece(name, offset, dimensions, turn=0):
    bpy.ops.mesh.primitive_cube_add(size=1, location=hip+Vector(offset))
    obj=bpy.context.object
    obj.name=name
    obj.dimensions=dimensions
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    obj.rotation_euler[0]=turn
    obj.data.materials.append(hide)
    bevel=obj.modifiers.new("Bordas do couro","BEVEL")
    bevel.width=.012
    bevel.segments=3
    bpy.context.view_layer.update()
    world=obj.matrix_world.copy()
    obj.parent=body
    obj.matrix_parent_inverse=body.matrix_world.inverted()
    obj.matrix_basis=world

piece("Alça do coldre",(.033,0,-.035),(.050,.082,.103))
piece("Coldre da cintura",(0,-.058,-.126),(.112,.102,.205),.35)
piece("Aba externa do coldre",(-.055,-.043,-.083),(.025,.128,.117),.19)

for obj in (body, arm, hand, prop):
    if obj.animation_data and obj.animation_data.action:
        obj.animation_data.action.use_fake_user=True
    obj.animation_data_clear()
for name in ("braco_e","cabeca","coxa_d","coxa_e","canela_d","canela_e","pe_d","pe_e"):
    obj=bpy.data.objects.get(name)
    if obj:
        if obj.animation_data and obj.animation_data.action:
            obj.animation_data.action.use_fake_user=True
        obj.animation_data_clear()

arm.location=shoulder
arm.rotation_mode=hand.rotation_mode=prop.rotation_mode="XYZ"
# Animation poses are staged for the cartoon character, using whole-arm motion.
keys=[(1,(-.42,-.08,.68),0),
      (8,(-.48,-.05,.69),.12),
      (14,tuple(hip),.26),
      (20,(-.42,-.16,.94),-.36),
      (29,(-.47,-.41,1.06),-.78),
      (36,(-.46,-.40,1.02),-.70)]
for frame,xyz,angle in keys:
    arm.rotation_euler.x=angle
    hand.location=xyz
    hand.rotation_euler.x=angle
    prop.location=hip if frame<=14 else hand.location
    prop.rotation_euler.x=0 if frame<=14 else angle
    for obj,paths in [(arm,("rotation_euler",)),(hand,("location","rotation_euler")),
                      (prop,("location","rotation_euler"))]:
        for path in paths:
            obj.keyframe_insert(path,frame=frame)
for obj in (arm,hand,prop):
    obj.animation_data.action.name="Saque • "+obj.name
scene.frame_start=1
scene.frame_end=36
scene.timeline_markers.clear()
for frame,name in [(1,"Repouso"),(14,"Contato"),(20,"Retirada"),(36,"Final")]:
    scene.timeline_markers.new(name,frame=frame)
scene.frame_set(1)
output=root/("Previa-Coldre-e-Saque.blend" if preview else "Corvo-Capanga-Saque.blend")
bpy.ops.wm.save_as_mainfile(filepath=str(output),compress=True)
