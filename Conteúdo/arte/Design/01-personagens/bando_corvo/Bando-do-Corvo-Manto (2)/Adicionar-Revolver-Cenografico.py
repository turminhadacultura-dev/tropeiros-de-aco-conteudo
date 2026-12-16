"""Execute no Blender 5.3 com a pasta extraída do ZIP como argumento."""
import sys
from pathlib import Path

import bpy
from mathutils import Vector

root = Path(sys.argv[sys.argv.index("--") + 1])

def material(name, color, metallic):
    mat = bpy.data.materials.new(name)
    mat.diffuse_color = (*color, 1)
    mat.use_nodes = True
    shader = mat.node_tree.nodes.get("Principled BSDF")
    shader.inputs["Base Color"].default_value = (*color, 1)
    shader.inputs["Metallic"].default_value = metallic
    shader.inputs["Roughness"].default_value = .52
    return mat

def attach(obj, name, mat, parent):
    obj.name = name
    obj.data.materials.append(mat)
    world = obj.matrix_world.copy()
    obj.parent = parent
    obj.matrix_world = world

for source in sorted(root.rglob("Corvo-*.blend")):
    if source.stem.endswith("-Figurino"):
        continue
    bpy.ops.wm.open_mainfile(filepath=str(source))
    parent = bpy.data.objects["corpo"]
    metal = material("Ferro escurecido", (.05, .065, .079), .7)
    wood = material("Madeira da empunhadura", (.18, .063, .023), 0)
    leather = material("Couro do coldre", (.062, .029, .013), 0)
    def block(name, location, dimensions, mat, angle=0):
        bpy.ops.mesh.primitive_cube_add(size=1, location=location)
        obj = bpy.context.object
        obj.dimensions = dimensions
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
        obj.rotation_euler.y = angle
        bevel = obj.modifiers.new("Arestas arredondadas", "BEVEL")
        bevel.width = .007
        bevel.segments = 2
        bpy.context.view_layer.update()
        attach(obj, name, mat, parent)

    block("Coldre", (.344, -.08, .564), (.092, .105, .158), leather, -.18)
    block("Armação cenográfica", (.348, -.086, .654), (.066, .073, .065), metal, -.18)
    block("Empunhadura à mostra", (.385, -.085, .699), (.072, .055, .057), wood, -.51)
    bpy.ops.mesh.primitive_cylinder_add(vertices=12, radius=.027, depth=.058, location=(.343,-.089,.656))
    attach(bpy.context.object, "Tambor cenográfico", metal, parent)
    bpy.ops.wm.save_as_mainfile(filepath=str(source.with_stem(source.stem+"-Figurino")), compress=True)
