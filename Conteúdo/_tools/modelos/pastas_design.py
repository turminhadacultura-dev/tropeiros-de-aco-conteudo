# Cria em Conteúdo/arte/Design/ uma pasta para cada modelo a fazer (do Inventario-3D.md).
# Pode rodar de novo: só cria o que falta e nunca apaga nem mexe no que já está nas pastas.
#   python -I "Conteúdo/_tools/modelos/pastas_design.py"
#
# O nome da pasta é o nome do arquivo no jogo: o .blend salvo em Design/04-cenario/fogueira/
# sai do Otimizar-Modelos.bat como Modelos-Jogo/04-cenario/fogueira/fogueira.glb.

import os

AQUI = os.path.dirname(os.path.abspath(__file__))
DESIGN = os.path.join(os.path.dirname(os.path.dirname(AQUI)), "arte", "Design")

# categoria -> (pasta do jogo em art/modelos, [(nome, o que é)])
GRUPOS = {
    "01-personagens": ("personagens", [
        ("tropeiro", "Os tropeiros (base do tropeiro-sapo). Já existe tropeiro.glb no jogo."),
        ("chico_leguas", "Chico Léguas, o protagonista: lampião e o que se vê em primeira pessoa, a pé e montado."),
        ("joaquim", "Joaquim: idade, roupa, chapéu e pose de resgate. Já existe joaquim.glb no jogo."),
        ("seu_bento", "Seu Bento: variação de roupa e postura sobre a base comum."),
        ("dona_firmina", "Dona Firmina: variação de roupa e postura sobre a base comum."),
        ("bando_corvo", "Bando do Corvo (base). Já existe bando_corvo.glb no jogo."),
        ("bando_corvo_vigia", "Vigia do Bando do Corvo: silhueta própria, mesma identidade do bando."),
        ("bando_corvo_salteador", "Salteador do Bando do Corvo: silhueta própria, mesma identidade do bando."),
        ("dunkfield_jones", "Dunkfield Jones (final secreto): sobretudo empoeirado, óculos de latão, relógio no colete. Confirmar se aparece em 3D."),
        ("mula", "Mula de montaria. Já existe mula.glb no jogo."),
        ("mula_carga", "Mula de carga: manta, cangalha, bruacas e fardo. Já existe mula_carga.glb no jogo."),
        ("mula_madrinha", "Mula madrinha da tropa."),
    ]),
    "02-chefoes": ("chefes", [
        ("ze_espora", "Fase 1 — Zé Espora e a mula blindada. Separar cavaleiro, montaria e placas."),
        ("maquinista_caldeira", "Fase 2 — Maquinista Caldeira e a locomotiva especial (reusar o trem comum)."),
        ("guardiao_pedra", "Fase 3 — Guardião de Pedra do Peabiru: blocos do corpo, pilares, raízes, pedras caídas."),
        ("reflexo_aco", "Fase 4 — Reflexo de Aço: silhueta do Chico, peito espelhado com três rachaduras, estilhaços."),
        ("balsa_ferro", "Fase 5 — Balsa de Ferro: casco, convés, rede e peças móveis."),
        ("capataz_sombra", "Fase 6 — Capataz Sombra: silhueta, correntes, iluminação."),
        ("corvo_aco", "Fase 7 — Corvo-de-Aço: corpo, asas articuladas, penas metálicas e turbina."),
        ("irmaos_gatilho", "Fase 8 — Irmãos Gatilho: dois personagens distinguíveis de longe."),
        ("lobo_cerracao", "Fase 9 — Lobo da Cerração: silhueta, patas e pelagem legíveis na névoa."),
        ("comandante_corvo", "Fase 10 — Comandante Corvo."),
        ("maquina_tempo", "Fase 10 — Máquina do Tempo de Dunkfield Jones: núcleo, refletores e partes móveis."),
    ]),
    "03-bichos": ("bichos", [
        ("casa_marimbondo", "Casa de marimbondo (e o enxame)."),
        ("curucaca", "Curucaca: asas fechadas, decolagem, voo e pouso."),
        ("garca", "Garça: asas fechadas, decolagem, voo e pouso."),
        ("jararaca", "Jararaca: conferir o movimento."),
        ("ninho", "Ninho."),
        ("onca", "Onça: perseguição e fuga."),
        ("quero_quero", "Quero-quero: asas fechadas, decolagem, voo e pouso."),
    ]),
    "04-cenario": ("cenario", [(n, "") for n in [
        "bandeira_corvo", "bandeirolas", "bilhete_faca", "cavalete", "cerca", "fita", "fogueira", "gruta",
        "marca_facao", "marco_trilha", "placa_rancho", "placa_seta", "placa_trilha", "ponte", "poste_sinal",
        "rancho_casa", "rancho_galpao", "rancho_palanque", "toca_barraca", "toca_rede", "toca_suprimentos",
        "trempe_caldeirao"]]),
    "05-objetos": ("objetos", [(n, "") for n in [
        "caixote", "cuia", "ferradura", "grilo", "lampiao", "libelula", "marco_antigo", "nuvem", "panela",
        "passaro", "pedras_empilhadas", "pegada", "peixe", "pinhao", "saco_de_mantimentos", "sapo", "sela",
        "vaga_lume", "vento",
        # os que hoje o jogo monta por código (Props.make), sem arquivo próprio
        "ampulheta", "berrante_joaquim", "bussola_cravada", "cabaca", "cantil_metal", "cantil_pequeno",
        "cartucho_gatilho", "ceramica_fragmento", "chave_portao", "chave_torta", "corda_tropa",
        "corda_tropeiro", "cristal", "cristal_azul", "cristal_dourado", "cristal_gelo", "croqui_arenito",
        "cruzamento", "espelho_pedra", "espelho_quebrado", "estribo_fazenda", "fecho_tropa",
        "fibra_trancada", "folha_rota", "frasco_de_eco", "jornal_circulado", "lacre_preto",
        "lampiao_apagado", "lenco_arvore", "lenha_fazenda", "madeira_rio", "marca_espelho", "marca_telha",
        "marco_iapo", "moldura_ouro", "nucleo_maquina", "pedra_correnteza", "pedra_de_figura",
        "pedra_de_lava", "pedra_gelo", "pegada_geada", "pegada_taipa", "pena_metal", "pinhao_gelo",
        "pintura_rupestre", "poncho_lobo", "raiz", "rastro_cristal", "refletor_dourado", "relogio",
        "relogio_vila", "risco_arenito", "ruina_altar", "ruina_circulo", "ruina_laje", "ruina_muro",
        "sino_fora_hora", "tijolo_bolado", "valvula_aco", "vestigio"]]),
    "06-vegetacao": ("vegetacao", [(n, "Tem versão _longe no jogo (a de longe, mais simples).") for n in [
        "araucaria_adulta", "araucaria_gigante", "araucaria_jovem", "araucaria_seca", "arbusto_alto",
        "arbusto_baixo", "arbusto_dourado", "arbusto_outono", "arbusto_verde", "arvore_bracatinga",
        "arvore_capao", "arvore_erva_mate", "arvore_imbuia", "chao_pinhoes", "gravata", "jeriva",
        "pedra_1", "pedra_2", "pedra_3", "rochedo", "samambaia", "taboa"]] + [
        ("capim", ""), ("capim_dourado", "")]),
    "07-enigmas": ("enigmas", [
        ("fenda_temporal", "Base comum: fenda, plataforma, engrenagens e fragmentos flutuantes (ativo e resolvido)."),
        ("equilibrio_bruaca", "Fase 1 — cavalete, cangalha, duas bruacas e cargas."),
        ("trilha_das_pedras", "Fase 3 — pedras giratórias e marcas de caminho."),
        ("pedras_da_correnteza", "Fase 5 — pedras que acendem em sequência."),
        ("sombras_de_pedra", "Fase 7 — três espelhos, parede e silhueta."),
        ("relogio_congelado", "Fase 9 — mostrador congelado e três ponteiros."),
    ]),
    "08-cenarios-das-fases": ("cenario", [
        ("fase01_caminho_viamao", "Trilha de terra, vau, ponte, pouso, picada, mourões e acampamento."),
        ("fase02_caminho_trilhos", "Estação, plataforma, trilhos, dormentes, ponte ferroviária, túnel, locomotiva, tênder e vagões."),
        ("fase03_peabiru", "Trilha de pedras, ruínas, lajes, altar, círculos, imbuia e araucária com lenço."),
        ("fase04_furnas_espelho", "Furnas, platôs, cascata ascendente e cristais violetas."),
        ("fase05_corredeiras_iapo", "Margens, pedras molhadas, troncos e canal de nado."),
        ("fase06_muros_capao_alto", "Taipa, portão, pátio da fazenda, trechos de muro e abrigos."),
        ("fase07_arenitos_vila_velha", "Módulos de arenito, fendas, saliências e patamares escaláveis."),
        ("fase08_vila_nova_castro", "Fachadas, beirais, cumeeiras, telhas, sino e relógio da vila."),
        ("fase09_geada_negra", "Bosque, chão congelado, troncos, pinhas e geada."),
        ("fase10_canion_guartela", "Paredões, pintura rupestre, bordas do cânion, arena final e ponte suspensa."),
    ]),
}

novas = 0
for cat, (grupo_jogo, itens) in GRUPOS.items():
    for nome, sobre in itens:
        pasta = os.path.join(DESIGN, cat, nome)
        if not os.path.isdir(pasta):
            os.makedirs(pasta)
            novas += 1
        leia = os.path.join(pasta, "LEIA-ME.txt")
        if not os.path.exists(leia):
            with open(leia, "w", encoding="utf-8") as f:
                f.write("%s\n\n" % nome)
                if sobre:
                    f.write("%s\n\n" % sobre)
                f.write("Salve aqui o .blend (pode ser em versões: %s-V1, %s-V2...).\n" % (nome, nome))
                f.write("O Otimizar-Modelos.bat gera Conteúdo/Modelos-Jogo/%s/%s/%s.glb.\n" % (cat, nome, nome))
                f.write("No jogo, o arquivo fica em art/modelos/%s/%s.glb.\n" % (grupo_jogo, nome))
total = sum(len(i) for _, i in GRUPOS.values())
print("Pastas: %d (novas agora: %d) em %s" % (total, novas, DESIGN))
