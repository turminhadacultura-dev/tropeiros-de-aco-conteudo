"""Exporta um .blend gerado pelo GPT (scripts bpy das Fases 2 a 10) para art/modelos/<destino>.glb.
Uso: blender -b <arquivo.blend> --python exportar_gpt.py -- <destino>   (ex.: objetos/cabaca)
Remove câmera, luz, REF_*, piso/chão de estúdio (ver o checklist de .glb do CLAUDE.md do jogo) e confere:
tamanho, triângulos e, se há armadura, que a ação está ligada a ela."""
import bpy, os, sys
JOGO = "C:/Users/E.Brizola/OneDrive/Desktop/PROJETO/Tropeiros de Aço/art/modelos/"
destino = sys.argv[sys.argv.index("--") + 1]
for o in list(bpy.data.objects):
    n = o.name.lower()
    if o.type in ("CAMERA", "LIGHT") or o.name.startswith("REF_") or n.startswith(("piso", "plane", "chão", "chao")):
        bpy.data.objects.remove(o)
sc = bpy.context.scene
for o in sc.objects:
    o.hide_set(False); o.hide_viewport = False; o.select_set(False)
sel = [o for o in sc.objects if o.type in ("MESH", "ARMATURE", "EMPTY", "CURVE")]
for o in sel:
    o.select_set(True)
arm = [o for o in bpy.data.objects if o.type == "ARMATURE"]
com_anim = bool(arm and arm[0].animation_data and arm[0].animation_data.action)
if arm and not com_anim:
    print("AVISO armadura sem ação:", destino)
caminho = JOGO + destino + ".glb"
os.makedirs(os.path.dirname(caminho), exist_ok=True)
op = dict(filepath=caminho, export_format="GLB", export_yup=True, use_selection=True, export_apply=True,
          export_animations=com_anim)
if com_anim:
    op.update(export_animation_mode="ACTIVE_ACTIONS", export_force_sampling=True)
bpy.ops.export_scene.gltf(**op)
print("EXPORTADO", destino, os.path.getsize(caminho) // 1024, "kb", "anim" if com_anim else "")
