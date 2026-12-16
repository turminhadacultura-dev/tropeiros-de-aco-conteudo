"""Exporta um pouso do GPT (Fases 3 a 10) para art/modelos/cenario/pouso_<nome>.glb.
Uso: blender -b <arquivo.blend> --python exportar_pouso.py
Diferente do exportar_gpt.py: NAO apaga `piso*` (o piso da casa e peça do pouso); remove camera, luz, REF_ e o
Empty PORTA_DORMIR, cuja posição (sistema do Blender) é impressa na linha `PORTA <nome> x y z`."""
import bpy, os
JOGO = "C:/Users/E.Brizola/OneDrive/Desktop/PROJETO/Tropeiros de Aço/art/modelos/cenario/"
nome = os.path.splitext(os.path.basename(bpy.data.filepath))[0]
porta = None
for o in list(bpy.data.objects):
    if o.name.startswith("PORTA_DORMIR"):
        porta = tuple(round(v, 3) for v in o.matrix_world.translation)
        bpy.data.objects.remove(o)
    elif o.type in ("CAMERA", "LIGHT") or o.name.startswith("REF_"):
        bpy.data.objects.remove(o)
for o in bpy.context.scene.objects:
    o.hide_set(False); o.hide_viewport = False; o.select_set(o.type == "MESH")
caminho = JOGO + "pouso_" + nome + ".glb"
bpy.ops.export_scene.gltf(filepath=caminho, export_format="GLB", export_yup=True, use_selection=True, export_apply=True, export_animations=False)
print("PORTA", nome, *porta)
print("EXPORTADO", nome, os.path.getsize(caminho) // 1024, "kb")
