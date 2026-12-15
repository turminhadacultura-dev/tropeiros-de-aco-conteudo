# Zé Espora, passo 1: parte do Sapo-V6.blend, troca as cores, acrescenta o que é dele
# (esporas, laço, rebenque, barbicacho, fitas vermelhas) e cria o esqueleto (nomes do Mixamo).
# Rodar:  blender -b --python Ze-Espora-1-Montar.py      -> grava Ze-Espora-base.blend
import bpy, sys, math
from math import pi, sin, cos
from mathutils import Vector as V, Matrix
from mathutils.bvhtree import BVHTree
from pathlib import Path

D = Path(__file__).resolve().parent
art = D.parents[3] / 'Tropeiros de Aço/art'   # PROJETO/Tropeiros de Aço
sys.path.insert(0, str(art / 'blender/oficina'))
import ferramentas as F

bpy.ops.wm.open_mainfile(filepath=str(D.parents[1] / 'Design/01-personagens/tropeiro/Sapo-V6.blend'))   # Conteúdo/arte/Design/01-personagens/tropeiro
S = bpy.context.scene
M = bpy.data.materials


def T(nome, pts, r, m, lados=6, tampa=True):
    pts = [V(p) for p in pts]
    rr = [r] * len(pts) if isinstance(r, (int, float)) else list(r)
    return F.tubo(nome, pts, rr, m, lados=lados, tampa=tampa)


def mat(nome):
    return M[nome]


# ---------------------------------------------------------------- 1. o Sapo parado na pose de descanso
REST = {'corpo': (0, 0, .50), 'cabeca': (0, 0, 1.12), 'cajado': (-.566, -.38, .875), 'punho': (-.566, -.38, .875)}
for s, lado in [(1, 'e'), (-1, 'd')]:
    REST['coxa_' + lado] = (s * .207, 0, .50)
    REST['canela_' + lado] = (s * .207, 0, .26)
    REST['braco_' + lado] = (s * .30, 0, 1.01)
    REST['pe_' + lado] = (s * .207, 0, .08)
empties = {o.name: o for o in bpy.data.objects if o.type == 'EMPTY'}
for n, o in empties.items():
    o.animation_data_clear()
    if n in REST:
        o.location = REST[n]
    o.rotation_euler = (0, 0, 0)
    o.scale = (1, 1, 1)
bpy.context.view_layer.update()

# mantém o 'joint' de cada peça, solta do empty guardando a posição no mundo
pecas = [o for o in bpy.data.objects if 'joint' in o and o.type == 'MESH']
for o in pecas:
    w = o.matrix_world.copy()
    o.parent = None
    o.matrix_world = w
for o in list(bpy.data.objects):
    if o.type == 'EMPTY':
        bpy.data.objects.remove(o)
for a in list(bpy.data.actions):
    bpy.data.actions.remove(a)
# o cajado do Tropeiro sai (o Zé leva rebenque)
sai = [o for o in pecas if o['joint'] == 'cajado']
pecas = [o for o in pecas if o not in sai]
for o in sai:
    bpy.data.objects.remove(o)

# ---------------------------------------------------------------- 2. cores do Zé
def recolorir(m, c, k=(.65, 1.35)):
    """c = cor linear (como o surface() do V6): refaz as duas pontas da rampa de ruído."""
    for n in m.node_tree.nodes:
        if n.type == 'VALTORGB':
            for e, kk in zip(n.color_ramp.elements, k):
                e.color = (*[x * kk for x in c], 1)
    m.diffuse_color = (*c, 1)

print('MATERIAIS', sorted(m.name for m in M))
recolorir(mat('poncho'), (.030, .027, .027))
recolorir(mat('poncho_franja'), (.018, .016, .016))
recolorir(mat('chapeu'), (.013, .010, .008))
recolorir(mat('chapeu_fita'), (.42, .028, .02), (.8, 1.2))
sangue = F.material('Vermelho do Zé', (.62, .08, .06), rugosidade=.8)
aco = F.material('Aço das esporas', (.60, .62, .66), rugosidade=.28, metal=.85)
couro_e = F.material('Couro escuro', (.17, .10, .06), rugosidade=.7)
corda = F.material('Corda do laço', (.74, .60, .38), rugosidade=.95)
cabo_m = F.material('Cabo do rebenque', (.20, .11, .06), rugosidade=.55)
cicatriz = F.material('Cicatriz', (.62, .70, .44), rugosidade=.5)

# bordado do poncho (losangos e orlas ocre) em vermelho-sangue
for o in pecas:
    if o.name.startswith(('Losango tecido', 'Miolo')):
        o.data.materials.clear()
        o.data.materials.append(sangue)
# a pena sai; entram as fitas vermelhas
sai = [o for o in pecas if o.name.startswith(('Pena', 'Haste'))]
pecas = [o for o in pecas if o not in sai]
for o in sai:
    bpy.data.objects.remove(o)

# ---------------------------------------------------------------- 3. o que é só dele
novas = []  # (objeto, osso)


def nova(o, osso):
    novas.append((o, osso))
    return o


# 3a. esporas (nas botas): argola no calcanhar, haste para trás e a roseta de pontas
for s in (-1, 1):
    x = s * .207
    arg = [(x + .098 * cos(a), .012 + .098 * sin(a), .118) for a in [i * 2 * pi / 24 for i in range(25)]]
    # a argola só dá a volta por trás (do lado de fora da bota, passando pelo calcanhar)
    arg = [(x + .099 * cos(a), .004 + .099 * sin(a), .118) for a in [-pi * .15 + i * (pi * 1.30) / 14 for i in range(15)]]
    nova(T('Espora • argola', arg, .0075, aco, lados=6, tampa=False), 'foot')
    nova(T('Espora • haste', [(x, .096, .118), (x, .150, .105), (x, .205, .088)], [.011, .009, .008], aco, lados=6), 'foot')
    # roseta: disco com 8 pontas (cunhas) girando em x
    cx, cy, cz = x, .222, .082
    for i in range(8):
        a = i * 2 * pi / 8
        d = V((0, sin(a), cos(a)))
        nova(T('Espora • ponta', [V((cx, cy, cz)) + d * .012, V((cx, cy, cz)) + d * .052], [.0085, .0025], aco, lados=4), 'foot')
    nova(F.cilindro('Espora • roseta', (cx - .007, cy, cz), .026, .014, aco, lados=14, giro=(0, pi / 2, 0)), 'foot')
    # correia de couro por cima do peito do pé
    nova(T('Espora • correia', [(x - .089, -.002, .125), (x - .06, -.075, .165), (x, -.105, .176), (x + .06, -.075, .165), (x + .089, -.002, .125)], .0085, couro_e, lados=6), 'foot')

# 3b. laço enrolado no quadril esquerdo (o Zé gira o laço sobre o chapéu)
cx, cy, cz = .385, .03, .50
import random
rg = random.Random(5)
corda2 = F.material('Corda do laço escura', (.50, .38, .22), rugosidade=.95)
for i in range(13):
    r = .105 - (i % 3) * .004 + rg.uniform(-.003, .003)
    gx = cx - .052 + i * .0088          # voltas lado a lado, como corda enrolada
    pts = [(gx + .004 * sin(a * 2 + i), cy + r * cos(a), cz + r * 1.12 * sin(a)) for a in [j * pi / 12 for j in range(25)]]
    nova(T('Laço • volta', pts, .0082, corda if i % 2 else corda2, lados=6, tampa=False), 'spine')
for gx in (-.03, .03):   # duas amarras de couro dão a volta no rolo
    pts = [(cx + gx + .006 * sin(a), cy + (.118 * cos(a)), cz + .132 * sin(a)) for a in [j * pi / 12 for j in range(25)]]
    nova(T('Laço • amarra', pts, .0072, couro_e, lados=6, tampa=False), 'spine')
for dx in (-.03, .03):
    nova(T('Laço • atilho', [(cx + dx, cy - .115, cz + .005), (cx + dx, cy - .125, cz + .08), (cx + dx, cy - .075, cz + .14)], .006, couro_e, lados=6), 'spine')
nova(T('Laço • ponta solta', [(cx + .04, cy + .06, cz - .12), (cx + .06, cy + .09, cz - .21), (cx + .045, cy + .12, cz - .30), (cx + .07, cy + .09, cz - .36)], [.009, .009, .008, .007], corda, lados=6), 'spine')
nova(T('Laço • alça da guaiaca', [(cx - .05, cy, cz + .13), (cx - .12, cy - .01, cz + .12), (cx - .15, cy - .03, cz + .09)], .007, couro_e, lados=6), 'spine')

# 3c. rebenque na mão direita (o punho fechado em x = -.566 segura um cabo vertical)
hx, hy = -.566, -.38
nova(T('Rebenque • cabo', [(hx, hy, .72), (hx + .004, hy, .90), (hx, hy, 1.06)], [.020, .024, .026], cabo_m, lados=8), 'rhand')
nova(F.esfera('Rebenque • castão', (hx, hy, 1.075), 1, aco, escala=(.032, .032, .026), detalhe=2, suave=False), 'rhand')
nova(F.cilindro('Rebenque • virola', (hx, hy, .700), .031, .028, aco, lados=10), 'rhand')
nova(T('Rebenque • tira', [(hx, hy, .70), (hx + .02, hy - .03, .55), (hx + .06, hy - .02, .38), (hx + .10, hy + .04, .27), (hx + .12, hy + .06, .22)],
            [.030, .028, .024, .020, .016], couro_e, lados=6), 'rhand')
nova(T('Rebenque • laçada do pulso', [(hx, hy + .02, 1.03), (hx + .09, hy + .09, .96), (hx + .12, hy + .06, .86), (hx + .06, hy + .02, .84)], .011, couro_e, lados=6), 'rhand')

# 3d. fitas vermelhas atrás do chapéu e o barbicacho (a correia de queixo)
for k, dx in enumerate((-.045, .05)):
    rows = []
    for j in range(13):
        t = j / 12
        rows.append([(dx + u + .02 * t * (1 if k else -1), .245 + .03 * t + .02 * sin(t * 5 + k), 1.55 - .43 * t + .02 * sin(t * 7 + k)) for u in (-.026, .026)])
    fs = [(j * 2, j * 2 + 1, j * 2 + 3, j * 2 + 2) for j in range(12)]
    vs = [tuple(p) for r in rows for p in r]
    nova(F.malha('Fita do chapéu', vs, fs, sangue), 'head')

cab = next(o for o in pecas if o.name == 'Rosto')
bm = bpy.context.evaluated_depsgraph_get()
bvh = BVHTree.FromObject(cab, bm)
for s in (-1, 1):
    guia = [(s * .245, .035, 1.52), (s * .262, .020, 1.40), (s * .268, -.030, 1.30), (s * .245, -.125, 1.21), (s * .185, -.215, 1.14), (s * .095, -.255, 1.095), (0, -.262, 1.085)]
    pts = []
    for p in guia[1:]:
        loc, nor, idx, dist = bvh.find_nearest(V(p))
        pts.append(loc + nor * .014)
    pts.insert(0, V(guia[0]))
    nova(T('Barbicacho', pts, .0105, couro_e, lados=6), 'head')

# 3e. uma cicatriz de cavalgada na bochecha esquerda (do Zé)
loc, nor, idx, d = bvh.find_nearest(V((.20, -.17, 1.29)))
a = loc + nor * .003
pts = [a + V((-.05, -.01, .06)) * (t / 4 - .5) * 2 + nor * .004 for t in range(5)]
nova(T('Cicatriz', pts, .0055, cicatriz, lados=4), 'head')

# ---------------------------------------------------------------- 4. esqueleto
arm_data = bpy.data.armatures.new('Zé Espora')
arm = bpy.data.objects.new('Zé Espora • esqueleto', arm_data)
S.collection.objects.link(arm)
bpy.context.view_layer.objects.active = arm
bpy.ops.object.mode_set(mode='EDIT')
E = arm_data.edit_bones
mx = 'mixamorig:'
OSSOS = {}   # nome mixamo -> (cabeça, cauda, pai)


def osso(nome, h, t, pai=None):
    OSSOS[nome] = (V(h), V(t), pai)


osso('Hips', (0, 0, .48), (0, 0, .60))
osso('Spine', (0, 0, .60), (0, 0, .75), 'Hips')
osso('Spine1', (0, 0, .75), (0, 0, .90), 'Spine')
osso('Spine2', (0, 0, .90), (0, 0, 1.03), 'Spine1')
osso('Neck', (0, 0, 1.03), (0, 0, 1.10), 'Spine2')
osso('Head', (0, 0, 1.10), (0, 0, 1.50), 'Neck')
for lado, s in (('Left', 1), ('Right', -1)):
    ombro = V((s * .30, 0, 1.01))
    cotovelo = V((s * .49, -.07, .837))
    pulso = V((s * .62, -.133, .632)) if s > 0 else V((-.566, -.325, .875))
    mao = pulso + (pulso - cotovelo).normalized() * .13
    osso(lado + 'Arm', ombro, cotovelo, 'Spine2')
    osso(lado + 'ForeArm', cotovelo, pulso, lado + 'Arm')
    osso(lado + 'Hand', pulso, mao, lado + 'ForeArm')
    x = s * .207
    osso(lado + 'UpLeg', (x, 0, .50), (x, 0, .26), 'Hips')
    osso(lado + 'Leg', (x, 0, .26), (x, 0, .08), lado + 'UpLeg')
    osso(lado + 'Foot', (x, 0, .08), (x, -.17, .03), lado + 'Leg')
for n, (h, t, pai) in OSSOS.items():
    b = E.new(mx + n)
    b.head, b.tail = h, t
    if pai:
        b.parent = E[mx + pai]
bpy.ops.object.mode_set(mode='OBJECT')
arm.show_in_front = True

# ---------------------------------------------------------------- 5. quem fica em qual osso
def osso_da_peca(o):
    j = o['joint'] if 'joint' in o else None
    n = o.name.split('.')[0]
    if j == 'cabeca':
        return 'Head'
    if j == 'corpo':
        if n in ('Quadril', 'Cintura bombacha', 'Guaiaca', 'Fivela', 'Pino', 'Bolsa', 'Tampa', 'Fecho', 'Pesponto') or n.startswith('Rebite lateral'):
            return 'Hips'
        return 'Spine1'
    if j in ('braco_e', 'braco_d'):
        lado = 'Left' if j.endswith('e') else 'Right'
        if n in ('Ombro', 'Manga'):
            return lado + 'Arm'
        if n.startswith(('Palma', 'Dedo', 'Polegar')):
            return lado + 'Hand'
        return lado + 'ForeArm'
    if j == 'punho':
        return 'RightHand'
    if j and j.startswith('canela'):
        return ('Left' if j.endswith('e') else 'Right') + 'Leg'
    if j and j.startswith('pe'):
        return ('Left' if j.endswith('e') else 'Right') + 'Foot'
    if j and j.startswith('coxa'):
        return ('Left' if j.endswith('e') else 'Right') + 'UpLeg'
    return 'Spine1'


def osso_nova(tag, o):
    if tag == 'foot':
        return 'LeftFoot' if o.location.x > 0 or (o.data.vertices and (o.matrix_world @ o.data.vertices[0].co).x > 0) else 'RightFoot'
    if tag == 'rhand':
        return 'RightHand'
    if tag == 'head':
        return 'Head'
    if tag == 'spine':
        return 'Hips'
    return 'Spine1'


def centro_x(o):
    vs = [(o.matrix_world @ v.co).x for v in o.data.vertices]
    return sum(vs) / len(vs)


def prender(o, nome):
    b = arm.data.bones[mx + nome]
    base = o.matrix_basis.copy()
    o.matrix_basis = Matrix.Identity(4)
    o.parent = arm
    o.parent_type = 'BONE'
    o.parent_bone = b.name
    o.matrix_parent_inverse = Matrix.Identity(4)
    bpy.context.view_layer.update()
    P = o.matrix_world.copy()
    o.matrix_basis = base
    o.matrix_parent_inverse = P.inverted()


# a primeira peça mede o que o Blender faz com a "cauda" do osso; o resto usa a mesma regra
bpy.context.view_layer.update()
resultados = {}
for o in pecas:
    if o.name.split('.')[0] == 'Calça bombacha':
        continue
    nome = osso_da_peca(o)
    prender(o, nome)
    resultados[nome] = resultados.get(nome, 0) + 1
for o, tag in novas:
    if tag == 'foot':
        nome = 'LeftFoot' if centro_x(o) > 0 else 'RightFoot'
    else:
        nome = osso_nova(tag, o)
    prender(o, nome)
    resultados[nome] = resultados.get(nome, 0) + 1
print('OSSOS_PECAS', resultados)

# a bombacha deforma: vira filha do esqueleto, com pesos coxa/canela (os mesmos do gancho do V6)
for o in pecas:
    if o.name.split('.')[0] != 'Calça bombacha':
        continue
    lado = 'Left' if centro_x(o) > 0 else 'Right'
    for m_ in [m for m in o.modifiers if m.type == 'HOOK']:
        o.modifiers.remove(m_)
    o.parent = arm
    o.parent_type = 'OBJECT'
    o.matrix_parent_inverse = Matrix.Identity(4)
    up = o.vertex_groups.new(name=mx + lado + 'UpLeg')
    lo = o.vertex_groups.new(name=mx + lado + 'Leg')
    n = len(o.data.vertices)
    for i in range(n):
        linha = i // 20
        w = [1, 1, 1, .92, .72, .46, .12][linha] if linha < 7 else 0
        if w > 0:
            lo.add([i], w, 'REPLACE')
        if w < 1:
            up.add([i], 1 - w, 'REPLACE')
    md = o.modifiers.new('Esqueleto', 'ARMATURE')
    md.object = arm
    o.modifiers.move(len(o.modifiers) - 1, 0)

# ---------------------------------------------------------------- 6. limpar o ateliê e salvar
S.render.fps = 30
for o in list(bpy.data.objects):
    if o.type in ('LIGHT',):
        o.hide_set(False)
arm.name = 'Zé Espora • esqueleto'
bpy.context.preferences.filepaths.save_version = 0
bpy.ops.wm.save_as_mainfile(filepath=str(D / 'Ze-Espora-base.blend'))
print('FEITO base')
