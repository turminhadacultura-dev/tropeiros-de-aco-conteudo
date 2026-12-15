# Zé Espora, passo 2: passa as animações do Mixamo (FBX em "Conteúdo/modelos de 3d") para o esqueleto do sapo.
# Como o sapo tem outras proporções e outra pose de descanso, a conversão é pela DIREÇÃO de cada osso:
#   rotação do osso do sapo = (giro do osso do Mixamo desde a T-pose) aplicado à T-pose do sapo.
# Rodar:  blender -b Ze-Espora-base.blend --python Ze-Espora-2-Animar.py     -> grava Ze-Espora.blend
# (o .blend base e o resultado ficam em Conteúdo/arte/personagens/Ze-Espora/; este script e os FBX, em animacoes/)
import bpy, sys
from mathutils import Vector as V, Matrix
from pathlib import Path

D = Path(__file__).resolve().parent
PERSONAGEM = Path(bpy.data.filepath).parent   # arte/personagens/Ze-Espora (onde está o Ze-Espora-base.blend)
FBX = D.parents[1] / 'mixamo'   # Conteúdo/arte/animacoes/mixamo
mx = 'mixamorig:'
ACOES = [
    ('Standing Idle Looking Ver. 1', 'parado_olhando'),
    ('Standing Walk Back', 'andar_de_costas'),
    ('Standing Run Back', 'correr_de_costas'),
    ('Standing Melee Attack Backhand', 'ataque_revez'),
    ('Standing Melee Attack 360 High', 'ataque_giro_alto'),
    ('Standing Melee Combo Attack Ver. 3', 'combo_ataque'),
    ('Sword And Shield Impact', 'impacto'),
    ('Standing React Large From Right', 'reacao_golpe_direita'),
    ('Sword And Shield Death', 'morte'),
]
ORDEM = ['Hips', 'Spine', 'Spine1', 'Spine2', 'Neck', 'Head',
         'LeftArm', 'LeftForeArm', 'LeftHand', 'RightArm', 'RightForeArm', 'RightHand',
         'LeftUpLeg', 'LeftLeg', 'LeftFoot', 'RightUpLeg', 'RightLeg', 'RightFoot']
PAI = {}
S = bpy.context.scene
arm = next(o for o in bpy.data.objects if o.type == 'ARMATURE')
for n in ORDEM:
    b = arm.data.bones[mx + n]
    PAI[n] = b.parent.name[len(mx):] if b.parent else None
trest = {n: arm.matrix_world @ arm.data.bones[mx + n].matrix_local for n in ORDEM}
Y = V((0, 1, 0))
S.render.fps = 30
arm.animation_data_create()
for a in list(bpy.data.actions):
    bpy.data.actions.remove(a)
for pb in arm.pose.bones:
    pb.rotation_mode = 'QUATERNION'


def r3(m):
    return m.to_3x3().normalized()


relatorio = []
for arquivo, nome in ACOES:
    antes = set(bpy.data.objects)
    bpy.ops.import_scene.fbx(filepath=str(FBX / (arquivo + '.fbx')))
    novos = [o for o in bpy.data.objects if o not in antes]
    src = next(o for o in novos if o.type == 'ARMATURE')
    ac_src = src.animation_data.action
    f0, f1 = [int(round(x)) for x in ac_src.frame_range]
    srest = {n: src.matrix_world @ src.data.bones[mx + n].matrix_local for n in ORDEM}
    giro = {}
    for n in ORDEM:
        ds = r3(srest[n]) @ Y
        dt = r3(trest[n]) @ Y
        A = dt.rotation_difference(ds).to_matrix()
        giro[n] = A @ r3(trest[n])          # a T-pose do sapo, apontando como a do Mixamo
    k = 0.44                                  # sapo / Mixamo (comprimento das pernas)
    hips_rest_s = srest['Hips'].translation.copy()

    acao = bpy.data.actions.new(nome)
    acao.use_fake_user = True
    arm.animation_data.action = acao
    for q in range(f0, f1 + 1):
        S.frame_set(q)
        se = src.evaluated_get(bpy.context.evaluated_depsgraph_get())
        pose = {}
        for n in ORDEM:
            Rs = r3(src.matrix_world @ se.pose.bones[mx + n].matrix)
            D_ = Rs @ r3(srest[n]).inverted()
            Rt = D_ @ giro[n]
            if PAI[n] is None:
                ps = (src.matrix_world @ se.pose.bones[mx + n].matrix).translation
                cabeca = trest[n].translation + (ps - hips_rest_s) * k
                base = trest[n]
            else:
                p = PAI[n]
                M_p = pose[p] @ trest[p].inverted()
                cabeca = M_p @ trest[n].translation
                base = M_p @ trest[n]
            Mdes = Matrix.Translation(cabeca) @ Rt.to_4x4()
            pose[n] = Mdes
            basis = base.inverted() @ Mdes
            pb = arm.pose.bones[mx + n]
            pb.rotation_quaternion = basis.to_quaternion()
            pb.keyframe_insert('rotation_quaternion', frame=q - f0 + 1)
            if PAI[n] is None:
                pb.location = basis.translation
                pb.keyframe_insert('location', frame=q - f0 + 1)
    acao.use_frame_range = True; acao.frame_start = 1
    acao.frame_end = float(f1 - f0 + 1)
    relatorio.append((nome, f1 - f0 + 1))
    # limpa o que veio do FBX
    for o in novos:
        bpy.data.objects.remove(o)
    if ac_src and ac_src.users == 0:
        bpy.data.actions.remove(ac_src)
    for ar in [a for a in bpy.data.armatures if a.users == 0]:
        bpy.data.armatures.remove(ar)

arm.animation_data.action = bpy.data.actions['parado_olhando']
S.frame_start, S.frame_end = 1, int(bpy.data.actions['parado_olhando'].frame_end)
print('ACOES', relatorio)
bpy.context.preferences.filepaths.save_version = 0
bpy.ops.wm.save_as_mainfile(filepath=str(PERSONAGEM / 'Ze-Espora.blend'))
print('FEITO animar')
