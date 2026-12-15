# Zé Espora, passo 3: exporta o .glb com o esqueleto e as 9 animações.
# blender -b Ze-Espora.blend --python Ze-Espora-3-Exportar.py
import bpy
from pathlib import Path
D = Path(bpy.data.filepath).parent
for o in list(bpy.data.objects):
    if o.type in ('CAMERA', 'LIGHT') or o.name == 'Plane':
        bpy.data.objects.remove(o)
arm = next(o for o in bpy.data.objects if o.type == 'ARMATURE')
# O .glb só leva cor constante ou textura: os materiais de pele, couro, tecido etc. pintam a cor por
# nós procedurais (mistura + rampa de duas cores), que o exportador ignora e deixa tudo branco.
# Troca cada um pela cor média da rampa (o .blend em disco não é alterado: este script não salva).
def cor_media(no):
    pilha, vistos, rampas = [no], set(), []
    while pilha:
        n = pilha.pop()
        if n in vistos:
            continue
        vistos.add(n)
        if n.type == 'VALTORGB':
            rampas.append(n)
        pilha += [i.links[0].from_node for i in n.inputs if i.is_linked]
    if not rampas:
        return None
    cores = [e.color for e in rampas[0].color_ramp.elements]
    return [sum(c[k] for c in cores) / len(cores) for k in range(4)]
for m in bpy.data.materials:
    if not m.use_nodes:
        continue
    p = next((n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED'), None)
    if p is None or not p.inputs['Base Color'].is_linked:
        continue
    c = cor_media(p.inputs['Base Color'].links[0].from_node)
    for l in list(p.inputs['Base Color'].links):
        m.node_tree.links.remove(l)
    if c:
        p.inputs['Base Color'].default_value = c
# Junta as peças presas ao mesmo osso e com o mesmo material: eram 570 peças soltas (570 desenhos por
# quadro no jogo), viram umas 60. Só as peças rígidas (presas a um osso, 1 material, sem pele); também em memória.
from collections import defaultdict
grupos = defaultdict(list)
for o in bpy.data.objects:
    if o.type == 'MESH' and o.parent_type == 'BONE' and len(o.material_slots) == 1 and o.material_slots[0].material \
            and not any(m.type == 'ARMATURE' for m in o.modifiers):
        grupos[(o.parent, o.parent_bone, o.material_slots[0].material)].append(o)
antes = sum(1 for o in bpy.data.objects if o.type == 'MESH')
for pecas in grupos.values():
    if len(pecas) < 2:
        continue
    for o in bpy.data.objects:
        o.select_set(False)
    for o in pecas:
        o.select_set(True)
    bpy.context.view_layer.objects.active = pecas[0]
    bpy.ops.object.join()
print('PEÇAS', antes, '->', sum(1 for o in bpy.data.objects if o.type == 'MESH'))
# deixa cada ação como uma faixa do NLA (o exportador manda uma animação por faixa)
arm.animation_data.action = None
for a in bpy.data.actions:
    t = arm.animation_data.nla_tracks.new(); t.name = a.name
    st = t.strips.new(a.name, 1, a); st.name = a.name
bpy.ops.export_scene.gltf(filepath=str(D / 'Ze-Espora.glb'), export_format='GLB', export_animations=True,
                          export_animation_mode='NLA_TRACKS', export_apply=True, export_yup=True)
print('GLB', (D / 'Ze-Espora.glb').stat().st_size // 1024, 'KB')
# o jogo lê o modelo de "Tropeiros de Aço/art/modelos/personagens/ze_espora.glb": copia para lá
import shutil
JOGO = D.parents[4] / 'Tropeiros de Aço/art/modelos/personagens/ze_espora.glb'
shutil.copyfile(D / 'Ze-Espora.glb', JOGO)
print('copiado para', JOGO)
