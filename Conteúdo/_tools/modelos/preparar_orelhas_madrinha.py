"""Separa as orelhas da mula madrinha em dois pivôs próprios, para o jogo mexê-las.

Antes: `orelha`, `orelha.001` (pêlo escuro) e `orelha_dentro`, `orelha_dentro.001` ficavam presas ao vazio
`Nuca`, e o exportador (`_juntar_rigidas`) juntava as duas orelhas numa malha só.
Depois: `Orelha E` e `Orelha D` (vazios na base de cada orelha, filhos do `Nuca`), cada um com a sua orelha
e o seu forro. O jogo gira esses dois nós (fora do passo, que não os anima).

Uso (dentro do Blender, num dos Mula-V5-Madrinha*.blend):
    blender -b <arquivo.blend> --python preparar_orelhas_madrinha.py
Grava o próprio .blend. Rodar de novo não duplica nada.
"""
import bpy
from mathutils import Vector

nuca = bpy.data.objects["Nuca"]
JA_FEITO = "Orelha E" in bpy.data.objects


def centro_base(o):
    """Centro da base (o ponto mais baixo, no Blender Z para cima) da malha, em coordenadas do mundo."""
    pts = [o.matrix_world @ Vector(c) for c in o.bound_box]
    zmin = min(p.z for p in pts)
    base = [p for p in pts if abs(p.z - zmin) < 1e-4]
    return sum(base, Vector()) / len(base)


def novo_pivo(nome, pos_mundo):
    e = bpy.data.objects.new(nome, None)
    e.empty_display_type = "ARROWS"
    e.empty_display_size = 0.08
    for col in nuca.users_collection:
        col.objects.link(e)
    e.parent = nuca
    e.matrix_parent_inverse = nuca.matrix_world.inverted()
    e.matrix_world.translation = pos_mundo
    return e


def prender(o, pivo):
    mw = o.matrix_world.copy()
    o.parent = pivo
    o.matrix_parent_inverse = pivo.matrix_world.inverted()
    o.matrix_world = mw


if JA_FEITO:
    print("ORELHAS: ja separadas, nada a fazer")
else:
    bpy.context.view_layer.update()
    pecas = {"Orelha D": ["orelha", "orelha_dentro"], "Orelha E": ["orelha.001", "orelha_dentro.001"]}   # a mula olha para -Y: o lado -X é o direito
    for nome, nomes in pecas.items():
        malhas = [bpy.data.objects[n] for n in nomes]
        pivo = novo_pivo(nome, centro_base(malhas[0]))
        bpy.context.view_layer.update()
        for m in malhas:
            prender(m, pivo)
        print("ORELHAS %s pivo=%s pecas=%s" % (nome, tuple(round(v, 3) for v in pivo.matrix_world.translation), nomes))
    bpy.ops.wm.save_mainfile()
    print("ORELHAS_OK")
