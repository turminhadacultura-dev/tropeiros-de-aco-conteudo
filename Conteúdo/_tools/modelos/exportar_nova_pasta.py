# Exporta para o jogo as peças dos .blend da "Nova pasta" (16/12/2026).
#
# Uso (um Blender por arquivo):
#   blender -b "Nova pasta/Equilibrio-da-Bruaca.blend" --python exportar_nova_pasta.py -- equilibrio
#
# Cada PLANO diz que .glb sai do .blend, com quais objetos (e os filhos deles) e com que origem.
# As malhas viram UMA malha por .glb (materiais lisos, como o otimizar_modelos.py faz), na pose
# do quadro 1, e os eixos seguem o padrão do Blender -> Godot do glTF (a frente do Blender, -Y,
# chega virada para +Z).
#
# Os `.glb` vão direto para `Tropeiros de Aço/art/modelos/...`. Não altera o .blend.

import bpy
import os
import re
import sys
from mathutils import Matrix, Vector

AQUI = os.path.dirname(os.path.abspath(__file__))
CONTEUDO = os.path.dirname(os.path.dirname(AQUI))
JOGO = os.path.join(os.path.dirname(CONTEUDO), "Tropeiros de Aço")
MODELOS = os.path.join(JOGO, "art", "modelos")

# O material liso é o mesmo do otimizar_modelos.py (não duplico: carrego o trecho do arquivo).
_src = open(os.path.join(AQUI, "otimizar_modelos.py"), encoding="utf-8").read()
_a = _src.index("def _cor(")
_b = _src.index("def _fora_de_cena(")
exec(compile("import bpy\nfrom mathutils import Vector\n" + _src[_a:_b], "otimizar_modelos(trecho)", "exec"))
# (define _cor, _lisos e material_liso)


def com_filhos(o):
    r = [o]
    for f in o.children:
        r += com_filhos(f)
    return r


def objeto(nome):
    o = bpy.data.objects.get(nome)
    if o is None:
        raise SystemExit("objeto não achado: " + nome)
    return o


def malha_unica(nome, objs, origem, liso=True):
    """Junta os objetos numa malha só, no referencial `origem` (Matrix), com materiais lisos."""
    dg = bpy.context.evaluated_depsgraph_get()
    inv = origem.inverted()
    temp = []
    for o in objs:
        if o.type not in ("MESH", "CURVE", "SURFACE", "FONT", "META"):
            continue
        eo = o.evaluated_get(dg)
        try:
            me = bpy.data.meshes.new_from_object(eo, preserve_all_data_layers=True, depsgraph=dg)
        except RuntimeError:
            continue
        if me is None or len(me.polygons) == 0:
            continue
        mx = inv @ eo.matrix_world
        me.transform(mx)
        if mx.determinant() < 0:
            me.flip_normals()
        me.materials.clear()
        for s in ([x.material for x in o.material_slots] or [None]):
            me.materials.append(material_liso(s) if liso else s)
        t = bpy.data.objects.new(nome + "__temp", me)
        bpy.context.scene.collection.objects.link(t)
        temp.append(t)
    if not temp:
        raise SystemExit("nada para exportar em " + nome)
    alvo = temp[0]
    if len(temp) > 1:
        with bpy.context.temp_override(active_object=alvo, object=alvo,
                                       selected_objects=temp, selected_editable_objects=temp):
            bpy.ops.object.join()
    # o nome tem de ser exato ("corpo", não "corpo.001"): o jogo acha a peça pelo nome
    for velho in (bpy.data.objects.get(nome), bpy.data.meshes.get(nome)):
        if velho is not None and velho not in (alvo, alvo.data):
            velho.name = nome + "__original"
    alvo.name = nome
    alvo.data.name = nome
    return alvo


def gravar(glb, peca):
    os.makedirs(os.path.dirname(glb), exist_ok=True)
    for o in bpy.context.scene.objects:
        o.select_set(False)
    peca.select_set(True)
    bpy.ops.export_scene.gltf(filepath=glb, export_format="GLB", use_selection=True, export_yup=True,
                              export_apply=True, export_animations=False, export_materials="EXPORT")
    tris = sum(len(p.vertices) - 2 for p in peca.data.polygons)
    lo = Vector((1e9,) * 3)
    hi = -lo
    for c in peca.bound_box:
        lo = Vector(map(min, lo, c))
        hi = Vector(map(max, hi, c))
    print("EXPORTADO %s  tri=%d  kb=%d  bbox_blender lo=(%.2f,%.2f,%.2f) hi=(%.2f,%.2f,%.2f)" % (
        os.path.relpath(glb, JOGO), tris, os.path.getsize(glb) / 1024, *lo, *hi))
    return tris


def so_a_junta(nome_do_vazio, excluir=()):
    """O vazio e tudo o que está dentro dele, menos os vazios (e filhos) de `excluir`."""
    raiz = objeto(nome_do_vazio)
    fora = set()
    for e in excluir:
        fora.update(com_filhos(objeto(e)))
    return [o for o in com_filhos(raiz) if o not in fora]


def na_origem(o, zero_z=False):
    """A origem na posição (x, y) de um objeto (z = 0 se `zero_z`)."""
    t = o.matrix_world.translation.copy()
    if zero_z:
        t.z = 0
    return Matrix.Translation(t)


# ---------------------------------------------------------------------------------------------
# Os planos
# ---------------------------------------------------------------------------------------------

def plano_equilibrio():
    bpy.context.scene.frame_set(1)
    bpy.context.view_layer.update()
    pasta = os.path.join(MODELOS, "objetos")
    cargas = {
        "sal_grande": "Saco de sal", "sal": "Saquinho de sal", "charque": "Manta de charque",
        "charque_pequeno": "Charque miúdo", "ferramentas": "Machado e enxada",
        "panela": "Panela de ferro", "rapadura": "Rapadura na palha",
    }
    for id_, nome in cargas.items():
        e = objeto(nome)
        # A origem no pé da carga (z = 0): o jogo a põe sobre o couro.
        p = malha_unica("bruaca_" + id_, com_filhos(e), na_origem(e, zero_z=True))
        gravar(os.path.join(pasta, "bruaca_%s.glb" % id_), p)
    # Os dois cestos pendurados (origem no ponto de onde pendem, no braço da cangalha).
    for lado, nome in (("esq", "Bruaca • Esquerda"), ("dir", "Bruaca • Direita")):
        e = objeto(nome)
        p = malha_unica("bruaca_cesto_" + lado, com_filhos(e), na_origem(e))
        gravar(os.path.join(pasta, "bruaca_cesto_%s.glb" % lado), p)
    # A cangalha (gira no eixo), sem os cestos.
    c = objeto("Cangalha • eixo da balança")
    objs = so_a_junta(c.name, excluir=("Bruaca • Esquerda", "Bruaca • Direita"))
    p = malha_unica("bruaca_cangalha", objs, na_origem(c))
    gravar(os.path.join(pasta, "bruaca_cangalha.glb"), p)
    # O cavalete: pernas, travessas e o eixo de ferro.
    objs = [o for o in bpy.data.objects if re.match(r"(Perna do cavalete|Travessa do cavalete|Eixo de ferro)", o.name)]
    p = malha_unica("bruaca_cavalete", objs, Matrix.Identity(4))
    gravar(os.path.join(pasta, "bruaca_cavalete.glb"), p)
    # O couro estendido.
    objs = [objeto("Couro estendido"), objeto("Bainha do couro")]
    p = malha_unica("bruaca_couro", objs, Matrix.Identity(4))
    gravar(os.path.join(pasta, "bruaca_couro.glb"), p)


def raiz_de(o):
    while o.parent:
        o = o.parent
    return o


def plano_fenda():
    """Fenda-Fogueira-Apagada.blend: o esconderijo da Fase 1 (a fogueira com as moitas, as pedras e o
    capim em volta) e o rasgo da fenda (o zigue-zague azul)."""
    bpy.context.scene.frame_set(1)
    bpy.context.view_layer.update()
    pasta = os.path.join(MODELOS, "objetos")
    fogo = objeto("Pista • fogueira apagada")
    c = fogo.matrix_world.translation
    escolhidos = []
    for o in bpy.context.scene.objects:
        if o.type not in ("MESH", "CURVE"):
            continue
        r = raiz_de(o)
        if not re.match(r"(Pista|Moita da picada|Pedra do capão|Capim)", r.name):
            continue
        w = r.matrix_world.translation
        if (w.xy - c.xy).length <= 5.2:
            escolhidos.append(o)
    print("ESCONDERIJO objetos:", len(escolhidos))
    # A origem no pé da fogueira, sem a rotação do vazio (a rotação fica na malha).
    p = malha_unica("fogueira_apagada", escolhidos, Matrix.Translation(Vector((c.x, c.y, 0.0))))
    gravar(os.path.join(pasta, "fogueira_apagada.glb"), p)
    # O rasgo: o miolo escuro e os dois veios de contorno, com a origem no pé da fenda.
    luz = objeto("Luz fria da fenda").matrix_world.translation
    objs = [objeto("Interior da fenda"), objeto("Veio luminoso"), objeto("Veio luminoso.001")]
    p = malha_unica("fenda_rasgo", objs, Matrix.Translation(Vector((luz.x, luz.y, 0.0))))
    gravar(os.path.join(pasta, "fenda_rasgo.glb"), p)


def plano_mula_blindada():
    """Mula-Blindada-Ze-Espora.blend: a mula do chefão da Fase 1, em peças por junta (os mesmos
    nomes do mula.glb: corpo, pescoco, cabeca, cauda, perna_xx, canela_xx) mais as chapas de
    ferro à parte (para elas caírem da mula quando o Zé Espora vai ao chão)."""
    bpy.context.scene.frame_set(1)
    bpy.context.view_layer.update()
    pasta = os.path.join(MODELOS, "personagens")
    chapas = [o for o in bpy.data.objects if re.match(r"(Placa lateral|Rebite|Peitoral de ferro|Testeira)", o.name)]
    objs = [o for o in bpy.data.objects if o.type == "MESH" and not o.name.startswith("REF_") and o not in chapas]
    # as peças da mula: cada objeto sem pai (e seus filhos que não são chapa) numa malha só, com o nome da peça
    pecas = []
    for o in objs:
        if o.parent is not None:
            continue
        membros = [m for m in com_filhos(o) if m not in chapas]
        pecas.append(malha_unica(o.name, membros, Matrix.Identity(4)))
    # Os 'nós' do glb vão todos sob um vazio só, para sair um único arquivo.
    for o in bpy.context.scene.objects:
        o.select_set(False)
    for o in pecas:
        o.select_set(True)
    glb = os.path.join(pasta, "mula_blindada.glb")
    bpy.ops.export_scene.gltf(filepath=glb, export_format="GLB", use_selection=True, export_yup=True,
                              export_apply=True, export_animations=False, export_materials="EXPORT")
    print("EXPORTADO personagens/mula_blindada.glb  peças:", sorted(o.name for o in pecas),
          "kb=%d tri=%d" % (os.path.getsize(glb) / 1024, sum(len(p.data.polygons) for p in pecas)))
    # As chapas: cada placa lateral com os seus rebites (os mais próximos), o peitoral e a testeira.
    placas = [o for o in chapas if o.name.startswith("Placa lateral")]
    rebites = [o for o in chapas if o.name.startswith("Rebite")]

    def centro(o):
        v = [o.matrix_world @ Vector(c) for c in o.bound_box]
        return sum(v, Vector()) / 8
    grupos = {p.name: [p] for p in placas}
    for r in rebites:
        cr = centro(r)
        p = min(placas, key=lambda q: (centro(q) - cr).length)
        grupos[p.name].append(r)
    for o in chapas:
        if o.name.startswith(("Peitoral", "Testeira")):
            grupos[o.name] = [o]
    saidas = []
    for i, (nome, membros) in enumerate(sorted(grupos.items())):
        nome_no = "chapa_" + re.sub(r"[^a-z0-9]+", "_", nome.lower()).strip("_")
        saidas.append(malha_unica(nome_no, membros, Matrix.Identity(4)))
    for o in bpy.context.scene.objects:
        o.select_set(False)
    for o in saidas:
        o.select_set(True)
    glb = os.path.join(pasta, "mula_blindada_chapas.glb")
    bpy.ops.export_scene.gltf(filepath=glb, export_format="GLB", use_selection=True, export_yup=True,
                              export_apply=True, export_animations=False, export_materials="EXPORT")
    print("EXPORTADO personagens/mula_blindada_chapas.glb  chapas:", sorted(o.name for o in saidas), "kb=%d" % (os.path.getsize(glb) / 1024))


def _cores_medias():
    """O .glb só leva cor constante ou textura: troca as rampas procedurais pela cor média."""
    def cor_media(no):
        pilha, vistos, rampas = [no], set(), []
        while pilha:
            n = pilha.pop()
            if n in vistos:
                continue
            vistos.add(n)
            if n.type == "VALTORGB":
                rampas.append(n)
            pilha += [i.links[0].from_node for i in n.inputs if i.is_linked]
        if not rampas:
            return None
        cores = [e.color for e in rampas[0].color_ramp.elements]
        return [sum(c[k] for c in cores) / len(cores) for k in range(4)]
    for m in bpy.data.materials:
        if not m.use_nodes:
            continue
        p = next((n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED"), None)
        if p is None or not p.inputs["Base Color"].is_linked:
            continue
        c = cor_media(p.inputs["Base Color"].links[0].from_node)
        for l in list(p.inputs["Base Color"].links):
            m.node_tree.links.remove(l)
        if c:
            p.inputs["Base Color"].default_value = c


def _juntar_rigidas(nomes):
    """Junta, entre os objetos de `nomes`, as peças rígidas presas à mesma junta (osso ou vazio) com o
    mesmo material. Devolve os nomes que sobraram."""
    from collections import defaultdict
    objs = [bpy.data.objects[n] for n in nomes]
    grupos = defaultdict(list)
    for o in objs:
        if o.type == "MESH" and len(o.material_slots) == 1 and o.material_slots[0].material                 and not any(m.type == "ARMATURE" for m in o.modifiers) and o.parent is not None:
            grupos[(o.parent.name, o.parent_bone, o.material_slots[0].material.name)].append(o.name)
    sobrou = set(nomes)
    for pecas in grupos.values():
        if len(pecas) < 2:
            continue
        for o in bpy.context.scene.objects:
            o.select_set(False)
        for n in pecas:
            bpy.data.objects[n].select_set(True)
        bpy.context.view_layer.objects.active = bpy.data.objects[pecas[0]]
        bpy.ops.object.join()
        sobrou -= set(pecas[1:])
    return sorted(sobrou)


def plano_montaria():
    """Ze-Espora-Montar-e-Desmontar.blend: a mula blindada (V5, com o passo) e o Zé Espora (esqueleto, com
    a animação de montar e desmontar), em dois .glb com a mesma origem: um encaixa no outro."""
    sc = bpy.context.scene
    pasta = os.path.join(MODELOS, "personagens")
    for o in list(bpy.data.objects):
        if o.type in ("CAMERA", "LIGHT") or o.name == "Plane" or o.name.startswith("REF_"):
            bpy.data.objects.remove(o)
    _cores_medias()
    todos = list(bpy.data.objects)
    zes = [o for o in todos if "Zé Espora" in [c.name for c in o.users_collection] or o.name.startswith("Zé Espora")]
    # quem é do Zé: o esqueleto dele e tudo o que está preso nele
    arm_ze = next(o for o in todos if o.type == "ARMATURE" and "Zé" in o.name)
    ze = set(com_filhos(arm_ze)) | set(o for o in todos if any(m.type == "ARMATURE" and m.object == arm_ze for m in getattr(o, "modifiers", [])))
    ze |= set(o for o in zes)
    mula = [o for o in todos if o not in ze]
    print("MONTARIA mula=%d ze=%d" % (len(mula), len(ze)))
    for nome, grupo, ini, fim in (("ze_montaria", list(ze), 1, 128),):
        grupo = [o for o in grupo]
        sel = [bpy.data.objects[n] for n in _juntar_rigidas([o.name for o in grupo])]
        for o in bpy.context.scene.objects:
            o.select_set(False)
        for o in sel:
            o.select_set(True)
        sc.frame_start, sc.frame_end = ini, fim
        glb = os.path.join(pasta, nome + ".glb")
        bpy.ops.export_scene.gltf(filepath=glb, export_format="GLB", use_selection=True, export_yup=True,
                                  export_apply=True, export_materials="EXPORT", export_animations=True,
                                  export_animation_mode="ACTIVE_ACTIONS", export_frame_range=True)
        print("EXPORTADO personagens/%s.glb kb=%d objetos=%d" % (nome, os.path.getsize(glb) / 1024, len(sel)))


def plano_mula_v5(saida="mula_v5_blindada"):
    """Mula-V5-Blindada-Ze-Espora.blend: a mula blindada de verdade (corpo contínuo com esqueleto, passo de
    4 tempos nas juntas). O passo vem de vazios animados e o esqueleto os segue por restrições, então
    o esqueleto é 'assado' (bake) antes de exportar, e o glb sai com a animação do passo (1-33, em laço)."""
    sc = bpy.context.scene
    for o in list(bpy.data.objects):
        if o.type in ("CAMERA", "LIGHT") or o.name == "Plane" or o.name.startswith("REF_") or o.name.startswith("Piso"):
            bpy.data.objects.remove(o)
    _cores_medias()
    arm = next(o for o in bpy.data.objects if o.type == "ARMATURE")
    # o esqueleto da Mula-V5-Blindada vem oculto na vista: oculto, ele não pode ser selecionado nem assado
    # (o .glb saía sem armadura e o corpo ficava parado)
    arm.hide_set(False)
    arm.hide_viewport = False
    for o in sc.objects:
        o.select_set(False)
    arm.select_set(True)
    bpy.context.view_layer.objects.active = arm
    # o bake de POSE só roda em modo de pose e só leva os ossos selecionados (nas mulas de 16/12 o bake era cancelado
    # em silêncio e o .glb saía sem a animação dos ossos: as pernas ficavam paradas e os cascos soltos)
    bpy.ops.object.mode_set(mode="POSE")
    for osso in arm.pose.bones:
        osso.select = True
    bpy.ops.nla.bake(frame_start=1, frame_end=33, only_selected=True, visual_keying=True,
                     clear_constraints=True, use_current_action=False, bake_types={"POSE"})
    bpy.ops.object.mode_set(mode="OBJECT")
    nomes = _juntar_rigidas([o.name for o in bpy.data.objects])
    for o in sc.objects:
        o.select_set(False)
    for n in nomes:
        bpy.data.objects[n].select_set(True)
    sc.frame_start, sc.frame_end = 1, 33
    glb = os.path.join(MODELOS, "personagens", saida + ".glb")
    bpy.ops.export_scene.gltf(filepath=glb, export_format="GLB", use_selection=True, export_yup=True,
                              export_apply=True, export_materials="EXPORT", export_animations=True,
                              export_animation_mode="ACTIVE_ACTIONS", export_frame_range=True,
                              export_force_sampling=True)
    print("EXPORTADO personagens/%s.glb kb=%d objetos=%d" % (saida, os.path.getsize(glb) / 1024, len(nomes)))


def gravar_varias(glb, pecas):
    """Várias peças num .glb só (cada uma com o seu nome e a sua posição)."""
    os.makedirs(os.path.dirname(glb), exist_ok=True)
    for o in bpy.context.scene.objects:
        o.select_set(False)
    for p in pecas:
        p.select_set(True)
    bpy.ops.export_scene.gltf(filepath=glb, export_format="GLB", use_selection=True, export_yup=True,
                              export_apply=True, export_animations=False, export_materials="EXPORT")
    print("EXPORTADO %s  pecas=%d  kb=%d" % (os.path.relpath(glb, JOGO), len(pecas), os.path.getsize(glb) / 1024))


TRILHO_Y = -8.28   # a linha do trilho, no Blender, nos arquivos das estações e do trem
R4 = Matrix(((0, 1, 0), (-1, 0, 0), (0, 0, 1))).to_4x4()   # a frente do trem (-X no Blender) vira -Y local = +Z no Godot


def _caixa(objs):
    lo = Vector((1e9,) * 3)
    hi = -lo
    for o in objs:
        if o.type != "MESH":
            continue
        for c in o.bound_box:
            w = o.matrix_world @ Vector(c)
            lo = Vector(map(min, lo, w))
            hi = Vector(map(max, hi, w))
    return lo, hi


def plano_estacao(arquivo_glb, colecoes, fora=()):
    """A estação (casa, plataforma, rampas e o que mais houver) numa malha só. A origem é o centro da linha
    (x = 0, y = TRILHO_Y, no chão); no jogo o modelo entra com Modelos.criar (que gira meia volta) a 17 m
    do terreiro do pouso. A via férrea e o chão de apresentação ficam de fora (o jogo faz os trilhos)."""
    bpy.context.scene.frame_set(1)
    objs = []
    for cn in colecoes:
        objs += list(bpy.data.collections[cn].all_objects)
    objs = [o for o in objs if o.type in ("MESH", "FONT", "CURVE") and not any(k in o.name for k in fora)]
    origem = Matrix.Translation((0, TRILHO_Y, 0))
    p = malha_unica("estacao", objs, origem)
    lo, hi = _caixa([o for o in objs if o.type == "MESH"])
    print("ESTACAO %s lo=(%.2f,%.2f,%.2f) hi=(%.2f,%.2f,%.2f)" % (arquivo_glb, *lo, *hi))
    gravar(os.path.join(MODELOS, "cenario", arquivo_glb + ".glb"), p)


def plano_estacao_trilhos():
    plano_estacao("estacao_trilhos", ["01 Estação de madeira", "02 Plataforma e rampas", "04 Caixa d’água", "05 Mesa e relógio de bolso"],
                  fora=("Caixa do relógio", "Algarismo", "relógio", "Relógio", "Argola"))


def plano_estacao_pequena():
    plano_estacao("estacao_pequena", ["Edifício da estação", "Plataforma"])


def plano_estacao_grande():
    plano_estacao("estacao_grande", ["Edifício da estação", "Plataforma", "Bilheteria · casa anexa", "Depósito · casa anexa"])


def plano_relogio():
    """O relógio de bolso detalhado da bancada, na pose do quadro 1, com a origem no meio da base."""
    bpy.context.scene.frame_set(1)
    objs = list(bpy.data.collections["Relógio de bolso • design e animação"].all_objects)
    objs = [o for o in objs if o.type in ("MESH", "FONT", "CURVE")]
    lo, hi = _caixa([o for o in objs if o.type == "MESH"])
    print("RELOGIO lo=(%.3f,%.3f,%.3f) hi=(%.3f,%.3f,%.3f)" % (*lo, *hi))
    # o desenho é grande (0,28 m, para ler o mostrador): no jogo ele fica com a metade do tamanho
    p = malha_unica("relogio", objs, Matrix.Translation(((lo.x + hi.x) / 2, (lo.y + hi.y) / 2, lo.z)) @ Matrix.Scale(2.0, 4))
    mod = p.modifiers.new("dec", "DECIMATE")
    mod.ratio = 0.22
    with bpy.context.temp_override(object=p, active_object=p):
        bpy.ops.object.modifier_apply(modifier="dec")
    gravar(os.path.join(MODELOS, "objetos", "relogio.glb"), p)


CARROS = (("01 Locomotiva • 11 m", "trem_locomotiva"), ("02 Tênder • 6,5 m", "trem_tender"),
          ("03 Vagão de passageiros • 10 m", "trem_vagao_passageiros"), ("04 Vagão de carga • 10 m", "trem_vagao_carga"))


def plano_trem():
    """Cada carro do trem num .glb: 'corpo' (tudo o que não gira), 'roda_N' (a roda e os raios, com a
    origem no eixo) e 'biela_N' (só a locomotiva). A frente do trem chega virada para +Z, o eixo das
    rodas é o X, e o jogo gira as rodas pela distância andada."""
    sc = bpy.context.scene
    sc.frame_set(1)
    for o in list(bpy.data.objects):
        if o.type in ("CAMERA", "LIGHT"):
            bpy.data.objects.remove(o)
    for cn, nome in CARROS:
        col = bpy.data.collections[cn]
        objs = list(col.all_objects)
        eixos = sorted([o for o in objs if o.type == "EMPTY" and o.name.startswith("Eixo de rotação da roda")], key=lambda o: o.name)
        bielas = sorted([o for o in objs if o.type == "MESH" and o.name.startswith("Biela lateral")], key=lambda o: o.name)
        das_rodas = set()
        for e in eixos:
            das_rodas.update(com_filhos(e))
        corpo = [o for o in objs if o.type in ("MESH", "FONT", "CURVE") and o not in das_rodas and o not in bielas]
        lo, hi = _caixa([o for o in objs if o.type == "MESH"])
        cx = (lo.x + hi.x) / 2
        O = Matrix.Translation((cx, TRILHO_Y, 0)) @ R4
        Oinv = O.inverted()
        pecas = [malha_unica("corpo", corpo, O)]
        for k, e in enumerate(eixos):
            M = Matrix.Translation(e.matrix_world.translation) @ R4
            p = malha_unica("roda_%d" % k, [o for o in com_filhos(e) if o.type == "MESH"], M)
            p.matrix_world = Oinv @ M
            pecas.append(p)
        for k, b in enumerate(bielas):
            M = Matrix.Translation(b.matrix_world.translation) @ R4
            p = malha_unica("biela_%d" % k, [b], M)
            p.matrix_world = Oinv @ M
            pecas.append(p)
        # os pontos que o jogo precisa (no referencial do Godot: x, y = z do Blender, z = -y local)
        for o in objs:
            if o.type == "MESH" and any(s in o.name.lower() for s in ("chamin", "farol", "lanterna", "apito", "sino")):
                l = Oinv @ o.matrix_world.translation
                print("PONTO %s %s godot=(%.2f, %.2f, %.2f)" % (nome, o.name, l.x, l.z, -l.y))
        print("CARRO %s centro_x=%.3f x=[%.2f..%.2f] comprimento=%.2f rodas=%d bielas=%d" % (nome, cx, lo.x, hi.x, hi.x - lo.x, len(eixos), len(bielas)))
        for k, e in enumerate(eixos):
            print("  RODA %d lado=%s pos_godot=(%.2f, %.2f, %.2f)" % (k, "esq" if e.matrix_world.translation.y > TRILHO_Y else "dir",
                  (Oinv @ e.matrix_world.translation).x, (Oinv @ e.matrix_world.translation).z, -(Oinv @ e.matrix_world.translation).y))
        gravar_varias(os.path.join(MODELOS, "cenario", nome + ".glb"), pecas)


def plano_pistas():
    """Pistas-de-Viamao.blend: a ferradura no toco, o bilhete no mourão, a fita vermelha e o mourão marcado.
    Cada modelo tem a origem no pé (x, y do objeto, z = 0), como os da oficina que eles substituem; o `Papel`
    e a `Fita` saem à parte porque o jogo mexe neles."""
    def um(glb, principal, outros=()):
        t = objeto(principal).matrix_world.translation
        origem = Matrix.Translation((t.x, t.y, 0))
        pecas = [malha_unica(principal, [objeto(principal)], origem)]
        for n in outros:
            pecas.append(malha_unica(n, [objeto(n)], origem))
        gravar_varias(os.path.join(MODELOS, glb + ".glb"), pecas)
    um("objetos/ferradura", "ferradura")
    um("cenario/bilhete_faca", "bilhete_faca", ("Papel",))
    um("cenario/fita", "fita", ("Fita",))
    um("cenario/marca_facao", "marca_facao")


def plano_capanga_saque():
    """Capanga-Saque-V2.blend: o braço direito do Capanga sacando o revólver. As 4 peças que se mexem (o braço,
    o cotovelo, o punho e o revólver) saem em `personagens/corvo_capanga_saque.glb`, cada uma na sua junta
    (vértices no referencial do vazio), e as posições quadro a quadro vão para `data/saque_capanga.json`, já no
    referencial do corpo do jogo: Nf = G·A·M·A⁻¹ (A = Blender → glTF; G = o giro de meia volta do `Modelos.criar`).
    O resto do personagem sai do otimizador (`otimizar_modelos.py --um`)."""
    import json
    sc = bpy.context.scene
    sc.frame_set(1)
    bpy.context.view_layer.update()
    A = Matrix(((1, 0, 0, 0), (0, 0, 1, 0), (0, -1, 0, 0), (0, 0, 0, 1)))
    G = Matrix(((-1, 0, 0, 0), (0, 1, 0, 0), (0, 0, -1, 0), (0, 0, 0, 1)))
    GA, Ainv = G @ A, A.inverted()
    juntas = (("braco_d", "braco_d"), ("cotovelo", "Articulação do cotovelo"), ("punho", "punho"), ("revolver", "Revólver do Capanga"))
    pecas = []
    for nome, no in juntas:
        o = objeto(no)
        membros = [x for x in com_filhos(o) if x.type == "MESH"]
        M1 = o.matrix_world.copy()
        M1 = Matrix.Translation(M1.to_translation()) @ M1.to_quaternion().to_matrix().to_4x4()
        pecas.append(malha_unica(nome, membros, M1))
    gravar_varias(os.path.join(MODELOS, "personagens", "corvo_capanga_saque.glb"), pecas)
    quadros = sc.frame_end - sc.frame_start + 1
    dados = {"fps": sc.render.fps, "quadros": quadros, "pecas": {}}
    for nome, no in juntas:
        # (a malha_unica renomeou o original para "<nome>__original" quando a peça nova tomou o nome)
        o = bpy.data.objects.get(no + "__original") or bpy.data.objects[no]
        lista = []
        for f in range(sc.frame_start, sc.frame_end + 1):
            sc.frame_set(f)
            bpy.context.view_layer.update()
            M = o.matrix_world.copy()
            N = GA @ M @ Ainv
            lista.append([round(N[r][c], 5) for c in range(3) for r in range(3)] + [round(N[r][3], 5) for r in range(3)])
        dados["pecas"][nome] = lista
    destino = os.path.join(JOGO, "data", "saque_capanga.json")
    with open(destino, "w", encoding="utf-8") as fh:
        json.dump(dados, fh)
    print("SAQUE quadros=%d  json kb=%d" % (quadros, os.path.getsize(destino) / 1024))


JUNTAS_GESTO = ("corpo", "cabeca", "braco_d", "braco_e", "cajado", "punho", "coxa_d", "coxa_e", "canela_d", "canela_e", "pe_d", "pe_e")


def plano_gesto(nome):
    """Original-V6-<Gesto>.blend (o sapo tropeiro fazendo um gesto): cada junta vira uma peça de
    `personagens/gesto_<nome>.glb` (vértices no referencial do vazio no quadro 1) e as posições quadro a quadro
    vão para `data/gesto_<nome>.json`, no referencial do corpo do jogo (Nf = G·A·M·A⁻¹, como no saque)."""
    import json
    sc = bpy.context.scene
    sc.frame_set(sc.frame_start)
    bpy.context.view_layer.update()
    A = Matrix(((1, 0, 0, 0), (0, 0, 1, 0), (0, -1, 0, 0), (0, 0, 0, 1)))
    G = Matrix(((-1, 0, 0, 0), (0, 1, 0, 0), (0, 0, -1, 0), (0, 0, 0, 1)))
    GA, Ainv = G @ A, A.inverted()
    juntas = [bpy.data.objects[n] for n in JUNTAS_GESTO if n in bpy.data.objects]
    nomes = {o: o.name for o in juntas}
    for o in juntas:          # os vazios saem do caminho: as peças novas levam o nome exato da junta
        o.name = nomes[o] + "__junta"
    pecas = []
    for o in juntas:
        membros = [x for x in com_filhos(o) if x.type == "MESH"]
        if not membros:
            continue
        M1 = o.matrix_world.copy()
        M1 = Matrix.Translation(M1.to_translation()) @ M1.to_quaternion().to_matrix().to_4x4()
        pecas.append((nomes[o], malha_unica(nomes[o], membros, M1)))
    gravar_varias(os.path.join(MODELOS, "personagens", "gesto_%s.glb" % nome), [p for _, p in pecas])
    quadros = sc.frame_end - sc.frame_start + 1
    dados = {"fps": sc.render.fps, "quadros": quadros, "juntas": {}}
    for o in juntas:
        if nomes[o] not in [n for n, _ in pecas]:
            continue
        original = o
        lista = []
        for f in range(sc.frame_start, sc.frame_end + 1):
            sc.frame_set(f)
            bpy.context.view_layer.update()
            N = GA @ original.matrix_world.copy() @ Ainv
            lista.append([round(N[r][c], 4) for c in range(3) for r in range(3)] + [round(N[r][3], 4) for r in range(3)])
        dados["juntas"][nomes[o]] = lista
    destino = os.path.join(JOGO, "data", "gesto_%s.json" % nome)
    with open(destino, "w", encoding="utf-8") as fh:
        json.dump(dados, fh, separators=(",", ":"))
    print("GESTO %s quadros=%d juntas=%d json kb=%d" % (nome, quadros, len(dados["juntas"]), os.path.getsize(destino) / 1024))


PLANOS = {"gesto_aceno": lambda: plano_gesto("aceno"), "gesto_apontar": lambda: plano_gesto("apontar"),
          "gesto_conversar": lambda: plano_gesto("conversar"), "gesto_entregar": lambda: plano_gesto("entregar"),
          "capanga_saque": plano_capanga_saque, "pistas": plano_pistas, "mula_v5": plano_mula_v5, "montaria": plano_montaria, "equilibrio": plano_equilibrio, "fenda": plano_fenda, "mula_blindada": plano_mula_blindada,
          "estacao_trilhos": plano_estacao_trilhos, "estacao_pequena": plano_estacao_pequena, "estacao_grande": plano_estacao_grande,
          "relogio": plano_relogio, "trem": plano_trem}

if __name__ == "__main__" or True:
    args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    for a in args:
        # "mula_v5:<saida>" = o plano mula_v5 gravando personagens/<saida>.glb (as mulas V5 de 16/12)
        if a.startswith("mula_v5:"):
            plano_mula_v5(a.split(":", 1)[1])
        else:
            PLANOS[a]()
    print("EXPORTAR_OK")
