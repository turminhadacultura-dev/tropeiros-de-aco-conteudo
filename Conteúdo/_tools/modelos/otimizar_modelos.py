# Otimiza para o jogo os modelos do Blender que estão nas pastas de Conteúdo/.
#
# Uso (pelo Otimizar-Modelos.bat, na pasta Conteúdo):
#   blender -b --factory-startup --python otimizar_modelos.py --            -> só os novos ou mudados
#   blender -b --factory-startup --python otimizar_modelos.py -- tudo       -> refaz todos
#
# O que entra: toda pasta de Conteúdo/ com .blend (menos as que começam com "_", o espelho
# Android e a própria Modelos-Jogo). Em cada pasta vale só a versão mais nova de cada modelo:
#   - "Sapo-V2" ... "Sapo-V6"  -> só o Sapo-V6 (sai como sapo.glb: a V7 vai substituí-lo);
#   - um .blend sem número salvo ANTES da versão mais nova da pasta é rascunho (fica de fora);
#     salvo DEPOIS (como Brasa, Erva-Mate e Mel) é um modelo próprio;
#   - um .blend com nome começado por "_" fica sempre de fora.
#
# O que sai, em Conteúdo/Modelos-Jogo/<pasta>/:
#   <nome>.glb   uma malha por junta (corpo, cabeca, braco_d...), na pose de descanso, com cores lisas
#                (os nomes dos materiais ficam: o jogo tinge "pele", "poncho", "chapeu"...), sem a
#                animação (o jogo anima as juntas pelo código) e com no máximo ALVO_TRIANGULOS;
#   <nome>.png   a prévia do modelo otimizado;
#   <nome>.json  os números (a lista em Conteúdo/arte/Design/Modelos-Otimizados.md é feita a partir deles).

import bpy
import json
import math
import os
import re
import subprocess
import sys
import time
import unicodedata
from mathutils import Matrix, Vector

VERSAO = 2                 # mude quando o jeito de otimizar mudar: refaz todos os modelos
ALVO_TRIANGULOS = 15000    # os personagens atuais do jogo têm de 2,5 a 7 mil

# Juntas que o jogo não tem: a peça vai junto com a junta do jogo que a carrega.
# O tropeiro do jogo (scripts/npc/tropeiro.gd) só mexe em corpo, cabeca, coxa_e/d, canela_e/d e
# braco_e/d; o pé anda com a canela, e o cajado fica na mão direita (a esquerda leva o lampião).
JUNTAS_DO_JOGO = {"pe_d": "canela_d", "pe_e": "canela_e", "punho": "braco_d", "cajado": "braco_d"}

AQUI = os.path.dirname(os.path.abspath(__file__))
CONTEUDO = os.path.dirname(os.path.dirname(AQUI))
SAIDA = os.path.join(CONTEUDO, "Modelos-Jogo")
# Desde a reorganização de 15/12/2026 o Design fica em Conteúdo/arte/Design (era Conteúdo/Design).
DESIGN = os.path.join(CONTEUDO, "arte", "Design")
LISTA = os.path.join(DESIGN, "Modelos-Otimizados.md")
# "animacoes": poses/quadros de animação (um .blend por clipe), não modelos para o jogo.
PASTAS_FORA = {"caminho-das-tropas-android", "Modelos-Jogo", "animacoes"}

args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []


def slug(texto):
    t = unicodedata.normalize("NFKD", texto).encode("ascii", "ignore").decode()
    t = re.sub(r"[^a-zA-Z0-9]+", "_", t).strip("_").lower()
    return t or "peca"


# ---------------------------------------------------------------------------------------------
# Um modelo: roda dentro do Blender com o .blend aberto.
# ---------------------------------------------------------------------------------------------

def _cor(sock, prof=0):
    """Cor média que chega numa entrada de cor (os materiais procedurais viram uma cor lisa)."""
    if prof > 12:
        return None
    if not sock.is_linked:
        v = sock.default_value
        try:
            return Vector(tuple(v)[:3])
        except TypeError:
            return Vector((v, v, v))
    n = sock.links[0].from_node
    if n.type == "VALTORGB":
        els = n.color_ramp.elements
        return sum((Vector(e.color[:3]) for e in els), Vector()) / len(els)
    if n.type == "RGB":
        return Vector(n.outputs[0].default_value[:3])
    if n.type in ("MIX_RGB", "MIX"):
        if n.type == "MIX_RGB":
            fac, a, b, modo = n.inputs[0], n.inputs[1], n.inputs[2], n.blend_type
        else:
            fac = n.inputs["Factor"]
            a = next(s for s in n.inputs if s.identifier == "A_Color")
            b = next(s for s in n.inputs if s.identifier == "B_Color")
            modo = n.blend_type
        f = fac.default_value if not fac.is_linked else 0.5
        ca = _cor(a, prof + 1)
        cb = _cor(b, prof + 1)
        if ca is None:
            return cb
        if cb is None:
            return ca
        if modo == "MULTIPLY":
            return ca * (1 - f) + Vector(x * y for x, y in zip(ca, cb)) * f
        return ca.lerp(cb, f)
    if n.type == "TEX_IMAGE" and n.image and n.image.size[0] > 0:
        px = list(n.image.pixels)
        k = len(px) // 4
        return Vector((sum(px[0::4]) / k, sum(px[1::4]) / k, sum(px[2::4]) / k))
    if n.type in ("BRIGHTCONTRAST", "HUE_SAT", "GAMMA", "INVERT", "CURVE_RGB"):
        cor = next((s for s in n.inputs if s.type == "RGBA"), None)
        return _cor(cor, prof + 1) if cor else None
    return None


_lisos = {}


def material_liso(m):
    """Cópia do material com cor lisa (sem texturas procedurais nem relevo). Mantém o nome."""
    if m is None:
        m = _lisos.get(None) or bpy.data.materials.new("cinza")
        _lisos[None] = m
        return m
    if m.name in _lisos:
        return _lisos[m.name]
    cor = Vector(m.diffuse_color[:3])
    rug, metal, alfa, emis, emis_f = 0.7, 0.0, 1.0, None, 0.0
    if m.use_nodes and m.node_tree:
        bs = next((n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED"), None)
        if bs:
            c = _cor(bs.inputs["Base Color"])
            if c is not None:
                cor = c
            if not bs.inputs["Roughness"].is_linked:
                rug = bs.inputs["Roughness"].default_value
            if not bs.inputs["Metallic"].is_linked:
                metal = bs.inputs["Metallic"].default_value
            if not bs.inputs["Alpha"].is_linked:
                alfa = bs.inputs["Alpha"].default_value
            ef = bs.inputs.get("Emission Strength")
            ec = bs.inputs.get("Emission Color")
            if ef is not None and ec is not None and not ef.is_linked and ef.default_value > 0:
                emis, emis_f = _cor(ec), ef.default_value
    novo = bpy.data.materials.new(m.name + "__liso")
    novo.use_nodes = True
    nt = novo.node_tree
    bs = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    bs.inputs["Base Color"].default_value = (*cor, 1.0)
    bs.inputs["Roughness"].default_value = rug
    bs.inputs["Metallic"].default_value = metal
    bs.inputs["Alpha"].default_value = alfa
    if emis is not None and bs.inputs.get("Emission Color") is not None:
        bs.inputs["Emission Color"].default_value = (*emis, 1.0)
        bs.inputs["Emission Strength"].default_value = emis_f
    novo.diffuse_color = (*cor, alfa)
    novo.use_backface_culling = False
    _lisos[m.name] = novo
    return novo


def _fora_de_cena(o):
    if o.hide_render or o.name.startswith("REF_"):
        return True
    for c in o.users_collection:
        if c.hide_render or re.search(r"est[uú]dio", c.name, re.I):
            return True
    return False


def _pose_de_descanso(cena):
    """Tira a animação e põe cada junta onde ela estava quando as peças foram presas nela."""
    for o in cena.objects:
        if o.animation_data:
            o.animation_data.action = None
            for t in o.animation_data.nla_tracks:
                t.mute = True
        if o.type == "ARMATURE":
            o.data.pose_position = "REST"

    def prof(o):
        d, p = 0, o.parent
        while p:
            d, p = d + 1, p.parent
        return d

    for e in sorted((o for o in cena.objects if o.type == "EMPTY"), key=prof):
        filhos = [c for c in e.children if c.parent_type == "OBJECT"]
        if filhos:
            inv = filhos[0].matrix_parent_inverse
            if inv != Matrix.Identity(4):
                e.matrix_world = inv.inverted()
                bpy.context.view_layer.update()


def _junta(o):
    """A junta de uma peça: a primeira junta (empty) acima dela; sem junta, a própria peça."""
    p = o.parent
    while p is not None:
        if p.type == "EMPTY":
            return p
        p = p.parent
    return None


def _triangulos(objs, dg):
    n = 0
    for o in objs:
        eo = o.evaluated_get(dg)
        try:
            me = eo.to_mesh()
        except RuntimeError:
            continue
        if me:
            me.calc_loop_triangles()
            n += len(me.loop_triangles)
        eo.to_mesh_clear()
    return n


def otimizar_um(glb, js, png, origem):
    cena = bpy.context.scene
    objs0 = [o for o in cena.objects if o.type in ("MESH", "CURVE", "SURFACE", "META", "FONT")]
    pecas = [o for o in objs0 if not _fora_de_cena(o)]
    # o chão do estúdio (um plano enorme) fica de fora mesmo fora da coleção do estúdio
    pecas = [o for o in pecas if max(o.dimensions) < 50]
    dg = bpy.context.evaluated_depsgraph_get()
    tris_antes = _triangulos(pecas, dg)

    _pose_de_descanso(cena)
    dg = bpy.context.evaluated_depsgraph_get()
    dg.update()

    grupos = {}
    for o in pecas:
        j = _junta(o)
        pele = any(m.type == "ARMATURE" for m in getattr(o, "modifiers", []))
        if j is not None and not pele:
            chave, pivo = slug(j.name), j.matrix_world.normalized().copy()
            pivo = Matrix.Translation(pivo.to_translation()) @ pivo.to_quaternion().to_matrix().to_4x4()
        else:
            chave, pivo = (slug(o.name) if pele else "base"), Matrix.Identity(4)
        grupos.setdefault(chave, [pivo, []])[1].append(o)
    for de, para in JUNTAS_DO_JOGO.items():
        if de in grupos and para in grupos:
            grupos[para][1].extend(grupos.pop(de)[1])

    col = bpy.data.collections.new("JOGO")
    cena.collection.children.link(col)
    saidas = []
    for chave, (pivo, membros) in sorted(grupos.items()):
        inv = pivo.inverted()
        temp = []
        for o in membros:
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
            slots = [s.material for s in o.material_slots] or [None]
            for m in slots:
                me.materials.append(material_liso(m))
            t = bpy.data.objects.new(chave + "__temp", me)
            col.objects.link(t)
            temp.append(t)
        if not temp:
            continue
        alvo = temp[0]
        if len(temp) > 1:
            with bpy.context.temp_override(active_object=alvo, object=alvo,
                                           selected_objects=temp, selected_editable_objects=temp):
                bpy.ops.object.join()
        # o nome tem de ser exato ("corpo", não "corpo.001"): o jogo acha a peça pelo nome
        for velho in (bpy.data.objects.get(chave), bpy.data.meshes.get(chave)):
            if velho is not None and velho not in (alvo, alvo.data):
                velho.name = chave + "__original"
        alvo.name = chave
        alvo.data.name = chave
        alvo.matrix_world = pivo
        saidas.append(alvo)

    dg = bpy.context.evaluated_depsgraph_get()
    tris_juntos = _triangulos(saidas, dg)
    razao = min(1.0, ALVO_TRIANGULOS / tris_juntos) if tris_juntos else 1.0
    if razao < 0.999:
        for o in saidas:
            d = o.modifiers.new("menos", "DECIMATE")
            d.decimate_type = "COLLAPSE"
            d.ratio = razao
            d.use_collapse_triangulate = True
        dg = bpy.context.evaluated_depsgraph_get()
        for o in saidas:
            novo = bpy.data.meshes.new_from_object(o.evaluated_get(dg), preserve_all_data_layers=True, depsgraph=dg)
            velho = o.data
            o.modifiers.clear()
            o.data = novo
            novo.name = o.name
            bpy.data.meshes.remove(velho)
    dg = bpy.context.evaluated_depsgraph_get()
    tris_depois = _triangulos(saidas, dg)

    # Exporta só as peças novas.
    for o in cena.objects:
        o.select_set(False)
    for o in saidas:
        o.select_set(True)
    os.makedirs(os.path.dirname(glb), exist_ok=True)
    opcoes = dict(filepath=glb, export_format="GLB", use_selection=True, export_yup=True,
                  export_apply=True, export_animations=False, export_materials="EXPORT")
    bpy.ops.export_scene.gltf(**opcoes)

    # Tamanho (em metros) do modelo otimizado.
    lo = Vector((1e9, 1e9, 1e9))
    hi = -lo
    for o in saidas:
        for c in o.bound_box:
            w = o.matrix_world @ Vector(c)
            lo = Vector(map(min, lo, w))
            hi = Vector(map(max, hi, w))
    tam = hi - lo

    _previa(cena, saidas, lo, hi, png)

    mats = sorted({s.material.name.replace("__liso", "") for o in saidas for s in o.material_slots if s.material})
    info = dict(
        versao_script=VERSAO, origem=origem, origem_mtime=os.path.getmtime(bpy.data.filepath),
        glb=os.path.basename(glb), previa=os.path.basename(png),
        feito_em=time.strftime("%d/%m/%Y %H:%M"),
        objetos_antes=len(pecas), pecas=[o.name for o in saidas],
        triangulos_antes=tris_antes, triangulos_depois=tris_depois,
        materiais=mats, tamanho_m=[round(tam.x, 2), round(tam.y, 2), round(tam.z, 2)],
        chao=round(lo.z, 3), glb_kb=round(os.path.getsize(glb) / 1024),
    )
    with open(js, "w", encoding="utf-8") as f:
        json.dump(info, f, ensure_ascii=False, indent=1)
    print("OTIMIZADO_OK", json.dumps(info, ensure_ascii=False))


def _previa(cena, saidas, lo, hi, png):
    for o in cena.objects:
        o.hide_render = o not in saidas
    centro = (lo + hi) / 2
    raio = max((hi - lo).length / 2, 0.3)
    cena.render.engine = "BLENDER_WORKBENCH"
    sh = cena.display.shading
    sh.light = "STUDIO"
    sh.color_type = "MATERIAL"
    sh.show_shadows = True
    sh.show_cavity = True
    cena.render.resolution_x = 1200
    cena.render.resolution_y = 700
    cena.render.resolution_percentage = 100
    cena.render.film_transparent = False
    cena.render.image_settings.file_format = "PNG"
    cena.world = cena.world or bpy.data.worlds.new("mundo")
    cd = bpy.data.cameras.new("REF_previa")
    cd.type = "ORTHO"
    cam = bpy.data.objects.new("REF_previa", cd)
    cena.collection.objects.link(cam)
    cena.camera = cam
    # O modelo duas vezes, lado a lado: de frente e de três quartos (a cópia divide a malha).
    tam = hi - lo
    lado = max(tam.x, tam.y) * 0.75
    giro = Matrix.Rotation(math.radians(-35), 4, "Z")
    copias = []
    for o in saidas:
        c = o.copy()
        cena.collection.objects.link(c)
        c.matrix_world = Matrix.Translation(Vector((lado, 0, 0)) + centro) @ giro @ Matrix.Translation(-centro) @ o.matrix_world
        copias.append(c)
    for o in saidas:
        o.matrix_world = Matrix.Translation(Vector((-lado, 0, 0))) @ o.matrix_world
    cd.ortho_scale = max((2 * lado + max(tam.x, tam.y)) * 1.1, tam.z * 1.3 * 1200 / 700)
    cam.location = centro + Vector((0, -10, 0))
    cam.rotation_euler = (centro - cam.location).to_track_quat("-Z", "Y").to_euler()
    cena.render.filepath = png
    bpy.ops.render.render(write_still=True)


# ---------------------------------------------------------------------------------------------
# A rodada: escolhe os arquivos, chama um Blender para cada um e refaz a lista.
# ---------------------------------------------------------------------------------------------

def _versao(nome):
    m = re.match(r"^(.*?)[-_ ]?[Vv](\d+)$", nome)
    return (m.group(1), int(m.group(2))) if m else (None, None)


def escolher():
    """[(pasta, arquivo .blend, nome de saída)] e a lista dos rascunhos que ficam de fora."""
    escolhidos, rascunhos = [], []
    for raiz, dirs, arqs in os.walk(CONTEUDO):
        dirs[:] = sorted(d for d in dirs if not d.startswith((".", "_")) and d not in PASTAS_FORA)
        blends = sorted(a for a in arqs if a.lower().endswith(".blend"))
        if not blends:
            continue
        rel = os.path.relpath(raiz, CONTEUDO)
        info = []
        for a in blends:
            nome = a[:-6]
            base, v = _versao(nome)
            info.append((a, nome, base, v, os.path.getmtime(os.path.join(raiz, a))))
        maior = {}
        for a, nome, base, v, t in info:
            if v is not None and v > maior.get(base, -1):
                maior[base] = v
        ultima = max((t for a, nome, base, v, t in info if v is not None), default=None)
        # Nas pastas do Design (Design/<categoria>/<peça>) a saída fica em Modelos-Jogo/<categoria>/<peça>/
        # e, se só um modelo da pasta vale, ele leva o nome da pasta (o nome do arquivo no jogo).
        rel_design = os.path.relpath(raiz, DESIGN)
        no_design = not rel_design.startswith("..") and rel_design.count(os.sep) >= 1
        rel_saida = rel_design if no_design else rel
        antes = len(escolhidos)
        for a, nome, base, v, t in info:
            if nome.startswith("_"):
                rascunhos.append((rel, a, "começa com _"))
            elif v is not None and v < maior[base]:
                rascunhos.append((rel, a, "versão antiga (vale a V%d)" % maior[base]))
            elif v is None and ultima is not None and t < ultima:
                rascunhos.append((rel, a, "rascunho (salvo antes da última versão da pasta)"))
            else:
                escolhidos.append((rel_saida, os.path.join(raiz, a), slug(base if v is not None else nome)))
        if no_design and len(escolhidos) - antes == 1:
            r_, b_, _ = escolhidos[-1]
            escolhidos[-1] = (r_, b_, slug(os.path.basename(raiz)))
    return escolhidos, rascunhos


def situacao_das_pastas():
    """[(categoria, peça, situação)] de cada pasta Design/<categoria>/<peça>."""
    design = DESIGN
    linhas = []
    if not os.path.isdir(design):
        return linhas
    for cat in sorted(os.listdir(design)):
        dcat = os.path.join(design, cat)
        if not os.path.isdir(dcat) or cat.startswith(("_", ".")):
            continue
        for peca in sorted(os.listdir(dcat)):
            dp = os.path.join(dcat, peca)
            if not os.path.isdir(dp):
                continue
            blends = [a for a in os.listdir(dp) if a.lower().endswith(".blend")]
            saida = os.path.join(SAIDA, cat, peca)
            glbs = [a for a in os.listdir(saida) if a.endswith(".glb")] if os.path.isdir(saida) else []
            if glbs:
                s = "✅ otimizado (%s)" % ", ".join(sorted(glbs))
            elif blends:
                s = "🟡 em modelagem (%d .blend)" % len(blends)
            else:
                s = "⬜ a fazer"
            linhas.append((cat, peca, s))
    return linhas


def rodada(tudo):
    blender = bpy.app.binary_path
    escolhidos, rascunhos = escolher()
    feitos, erros = [], []
    for rel, blend, nome in escolhidos:
        pasta = os.path.join(SAIDA, rel)
        glb = os.path.join(pasta, nome + ".glb")
        js = os.path.join(pasta, nome + ".json")
        png = os.path.join(pasta, nome + ".png")
        origem = os.path.relpath(blend, CONTEUDO)
        if not tudo and os.path.exists(glb) and os.path.exists(js):
            try:
                with open(js, encoding="utf-8") as f:
                    velho = json.load(f)
                if (velho.get("versao_script") == VERSAO and velho.get("origem") == origem
                        and abs(velho.get("origem_mtime", 0) - os.path.getmtime(blend)) < 1):
                    print("  em dia:  %s" % origem)
                    continue
            except (OSError, ValueError):
                pass
        print("  otimizando: %s  ->  Modelos-Jogo/%s/%s.glb" % (origem, rel.replace(os.sep, "/"), nome))
        t0 = time.time()
        r = subprocess.run([blender, "-b", "--factory-startup", blend, "--python", os.path.abspath(__file__),
                            "--", "--um", glb, js, png, origem],
                           capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=1800)
        if r.returncode == 0 and "OTIMIZADO_OK" in r.stdout:
            with open(js, encoding="utf-8") as f:
                d = json.load(f)
            print("      pronto em %.0f s: %d -> %d triângulos, %d peças" % (
                time.time() - t0, d["triangulos_antes"], d["triangulos_depois"], len(d["pecas"])))
            feitos.append(origem)
        else:
            erros.append(origem)
            print("      ERRO. Fim da saída do Blender:")
            print("\n".join((r.stdout + r.stderr).strip().splitlines()[-25:]))
    escrever_lista(rascunhos)
    print("")
    print("Otimizados agora: %d   Com erro: %d   Lista: %s" % (len(feitos), len(erros), LISTA))
    return 1 if erros else 0


def escrever_lista(rascunhos):
    modelos = []
    for raiz, dirs, arqs in os.walk(SAIDA):
        for a in sorted(arqs):
            if a.endswith(".json"):
                try:
                    with open(os.path.join(raiz, a), encoding="utf-8") as f:
                        d = json.load(f)
                except (OSError, ValueError):
                    continue
                d["_pasta"] = os.path.relpath(raiz, SAIDA).replace(os.sep, "/")
                modelos.append(d)
    modelos.sort(key=lambda d: (d["_pasta"], d["glb"]))
    L = []
    L.append("# Modelos otimizados para o jogo")
    L.append("")
    L.append("Lista feita pelo `Otimizar-Modelos.bat` (pasta `Conteúdo`) em %s. **Não edite à mão**: ela é refeita a cada rodada." % time.strftime("%d/%m/%Y %H:%M"))
    L.append("")
    L.append("Os arquivos prontos ficam em `Conteúdo/Modelos-Jogo/<pasta>/`: o `.glb` (uma malha por junta, pose de descanso, cores lisas, sem animação), a prévia `.png` e os números `.json`. O que se planeja modelar está no [Inventário 3D](Inventario-3D.md).")
    L.append("")
    L.append("| Modelo | Pasta | Feito de | Peças (juntas) | Triângulos | Tamanho (L × P × A) | Arquivo | Atualizado |")
    L.append("|---|---|---|---|---|---|---|---|")
    for d in modelos:
        nome = d["glb"][:-4]
        caminho = "../Modelos-Jogo/%s/%s" % (d["_pasta"], d["glb"])
        L.append("| **%s** | %s | `%s` | %d: %s | %s → **%s** | %.2f × %.2f × %.2f m | [%s](%s) (%d KB) | %s |" % (
            nome, d["_pasta"], os.path.basename(d["origem"]), len(d["pecas"]), ", ".join(d["pecas"]),
            "{:,}".format(d["triangulos_antes"]).replace(",", "."), "{:,}".format(d["triangulos_depois"]).replace(",", "."),
            d["tamanho_m"][0], d["tamanho_m"][1], d["tamanho_m"][2], d["glb"], caminho.replace(" ", "%20"), d["glb_kb"], d["feito_em"]))
    L.append("")
    L.append("## Prévias")
    L.append("")
    for d in modelos:
        prev = "../Modelos-Jogo/%s/%s" % (d["_pasta"], d["previa"])
        L.append("### %s" % d["glb"][:-4])
        L.append("")
        L.append("![%s](%s)" % (d["glb"][:-4], prev.replace(" ", "%20")))
        L.append("")
        L.append("Materiais: %s" % ", ".join(d["materiais"]))
        L.append("")
    if rascunhos:
        L.append("## Ficaram de fora")
        L.append("")
        L.append("| Pasta | Arquivo | Por quê |")
        L.append("|---|---|---|")
        for rel, a, motivo in rascunhos:
            L.append("| %s | `%s` | %s |" % (rel.replace(os.sep, "/"), a, motivo))
        L.append("")
    pastas = situacao_das_pastas()
    if pastas:
        feitas = sum(1 for p in pastas if p[2].startswith("✅"))
        andando = sum(1 for p in pastas if p[2].startswith("🟡"))
        L.append("## Tudo o que falta fazer (pastas do Design)")
        L.append("")
        L.append("%d pastas: **%d otimizadas**, %d em modelagem, %d a fazer. Salve o `.blend` na pasta da peça e rode o `Otimizar-Modelos.bat`." % (
            len(pastas), feitas, andando, len(pastas) - feitas - andando))
        cat_atual = None
        for cat, peca, s in pastas:
            if cat != cat_atual:
                L.append("")
                L.append("### %s" % cat)
                L.append("")
                L.append("| Peça | Situação |")
                L.append("|---|---|")
                cat_atual = cat
            L.append("| `%s` | %s |" % (peca, s))
        L.append("")
    os.makedirs(os.path.dirname(LISTA), exist_ok=True)
    with open(LISTA, "w", encoding="utf-8") as f:
        f.write("\n".join(L))


if "--um" in args:
    i = args.index("--um")
    otimizar_um(*args[i + 1:i + 5])
else:
    print("Pasta de conteúdo: %s" % CONTEUDO)
    codigo = rodada("tudo" in args)
    sys.exit(codigo)
