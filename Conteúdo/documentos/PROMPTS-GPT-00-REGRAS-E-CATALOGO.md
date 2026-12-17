# Prompts para o GPT: regras gerais e catálogo (Fases 2 a 10)

Em todas as dez fases há dois tipos de lugar. Os **pousos** são pontos de parada da trilha, com descanso e retorno após desmaio. Cada pouso deve ter identidade própria, baseada no lugar e na época da fase. Na era ferroviária, as estações cumprem essa função. As **tocas do Corvo** são esconderijos do bando, acessados pela picada. Nelas, Chico Léguas cumpre desafios e segue as pistas de Joaquim para encontrar a próxima toca. A última leva ao confronto e à pista final da fase.

Ao cadastrar uma peça, indique se ela entra no pouso da trilha, no esconderijo do Corvo ou na arena.

Este arquivo vale para os 9 arquivos de fase (`PROMPTS-GPT-FASE-2-...` e `PROMPTS-GPT-FASE-03` a `-10`). O GPT escreve **scripts Python do Blender 5.3**; você roda, confere e me entrega os `.blend`.

## Como usar
1. Abra uma conversa no GPT e cole o bloco **REGRAS TÉCNICAS** abaixo **uma vez**. Diga: *"Guarde estas regras; vou pedir um objeto por vez."*
2. Abra o arquivo da fase e cole, um por vez, só o bloco de cada item.
3. Rode o script no Blender (`blender -b --python script.py` ou Scripting → Run Script), confira e guarde o `.blend` em `Conteúdo/arte/Design/`.
4. Me avise: eu exporto o `.glb` (com o checklist) e ligo no jogo.
5. Se o script falhar, cole o erro de volta no GPT.

**Itens repetidos entre fases:** cada item é gerado **uma só vez**, na primeira fase em que aparece; nas fases seguintes ele fica na tabela *Reaproveitados*. Quando a variação é só de cor/material (cristal azul → dourado → gelo; válvula de latão → aço; pinhão → pinhão com gelo), reaproveita-se a mesma malha e troca-se o material no jogo.

## REGRAS TÉCNICAS DO JOGO (cole uma vez)

```
Você é um modelador 3D técnico. Escreva UM script Python para o Blender 5.3 (`bpy`, rodando com `blender -b --python script.py`) que constrói, do zero, o objeto descrito abaixo e o salva em `.blend`. Não use arquivos externos nem imagens; só malhas, materiais simples e (se pedido) um esqueleto/animação.

REGRAS TÉCNICAS DO JOGO (obrigatórias):
1. Comece com `bpy.ops.wm.read_factory_settings(use_empty=True)`. A cena final tem só o objeto: SEM câmera, luz, chão, "Plane" ou piso de estúdio. Pode haver um boneco de escala chamado `REF_Pessoa_1.75m` (objetos `REF_*` não vão para o jogo).
2. Unidades: 1 unidade = 1 metro. Z para cima. A FRENTE do objeto aponta para -Y (vista Frontal do Blender). A origem fica no chão, no centro da peça (z = 0).
3. Pouco polígono: objeto pequeno até ~800 triângulos, construção/veículo até ~4.000, personagem até ~6.000. Sem subdivisão pesada; faces planas ou levemente arredondadas (estilo low-poly pintado à mão). Aplique os modificadores no fim.
4. Materiais: só Principled BSDF com `Base Color` sólido (sem textura/rampa), roughness 0.6–0.9, metallic 0 (use 0.4 só em ferro/latão). Dê nome claro a cada material (ex.: "ferro_enferrujado", "latao", "madeira_escura", "fuligem").
5. Nomes: cada peça com nome em português, descritivo. Peças que se mexem no jogo têm nome fixo, dado na ficha (ex.: `corpo`, `roda_1`, `Luz`). Junte (join) peças rígidas do mesmo material em um objeto só, para reduzir objetos (máx. ~40 objetos no total).
6. Escala de cada objeto: respeite as medidas da ficha. Tudo centralizado e com a base em z = 0.
7. Se a ficha pedir ANIMAÇÃO: esqueleto simples (ossos nomeados), uma ação chamada "Animation", quadros 1–33, 24 fps, em laço. Antes de entregar, garanta que a ação existe e que ela está ligada à armadura (`armature.animation_data.action`).
8. No fim do script: salve em `./<nome_do_arquivo>.blend`, imprima no console `TRIANGULOS=<n>` e `OBJETOS=<n>`, e imprima o tamanho `LARGURA x PROFUNDIDADE x ALTURA` em metros. Faça um render de conferência de 4 vistas só se pedido.
9. NÃO exporte .glb (o projeto exporta depois). Nunca apague nada fora da cena que você mesmo criou.

ESTILO VISUAL: 3D de animação estilizado, formas arredondadas e legíveis, aspecto pintado à mão com desgaste leve. Época: 1901, ferrovia chegando aos Campos Gerais (Paraná, Brasil), clima chuvoso. Paleta: cinza-ardósia, ferro enferrujado (#6b4a3a), fuligem (#2a2a2c), latão (#b08d3c), verde-sálvia (#9fb08c), barro vermelho (#9a4a2c), madeira escura (#4a3626).
PERSONAGENS: sapos antropomórficos (pele verde lisa com pintas, olhos grandes, boca larga e fina, sem beiço grosso), roupa de tropeiro/ferroviário de 1901.
```

## Catálogo: onde cada item é gerado

| Fase | Arquivo | Itens novos | Reaproveitados |
|---|---|---|---|
| 2 | `PROMPTS-GPT-FASE-2-TRILHOS.md` | 18 | itens que já existiam |
| 3 | `PROMPTS-GPT-FASE-03-CAMINHO-DE-PEABIRU.md` | 18 | 10 |
| 4 | `PROMPTS-GPT-FASE-04-FURNAS-DO-ESPELHO.md` | 11 | 9 |
| 5 | `PROMPTS-GPT-FASE-05-CORREDEIRAS-DO-RIO-IAPO.md` | 13 | 4 |
| 6 | `PROMPTS-GPT-FASE-06-MUROS-DE-CAPAO-ALTO.md` | 12 | 7 |
| 7 | `PROMPTS-GPT-FASE-07-ARENITOS-DE-VILA-VELHA.md` | 11 | 8 |
| 8 | `PROMPTS-GPT-FASE-08-NOITE-NA-VILA-NOVA-DE-CASTRO.md` | 15 | 4 |
| 9 | `PROMPTS-GPT-FASE-09-BOSQUE-DA-GEADA-NEGRA.md` | 13 | 7 |
| 10 | `PROMPTS-GPT-FASE-10-PAREDOES-DO-CANION-GUARTELA.md` | 11 | 7 |

### Itens já existentes no jogo (nunca gerar)
`trem_locomotiva`, `trem_tender`, `trem_vagao_carga`, `trem_vagao_passageiros`, `estacao_grande`, `estacao_pequena`, `relogio`, `fita`, `marca_facao`, `marco_trilha`, `poste_sinal`, `bilhete_faca`, `lampiao`, `ferradura`, `cuia`, `panela`, `pegada`, `pedras_empilhadas`, `marco_antigo`, `sapo`, `libelula`, `peixe`, `grilo`, `passaro`, `vaga_lume`, `pinhao`, `vento`, `nuvem`, `toca_barraca`, `trempe_caldeirao`, `bandeira_corvo`, `ponte`, `gruta`, `cerca`, `placa_seta`, `fogueira`, `fenda_rasgo`, `sela`, `caixote`, `saco_de_mantimentos`, `araucaria_adulta`, `araucaria_seca`, `arvore_imbuia`, `tropeiro_poncho_inverno`, `tropeiro_capa_inverno`, `joaquim`, `seu_bento`, `dona_firmina`, `bando_corvo`, `corvo_vigia`, `mula`, `mula_v5_adulta`

### Índice de todos os itens gerados

| Item | Fase onde é gerado |
|---|---|
| `trilho_reto` | Fase 2 |
| `trilho_desvio` | Fase 2 |
| `ponte_ferro` | Fase 2 |
| `tunel_boca` | Fase 2 |
| `sinal_ferroviario` | Fase 2 |
| `cancela_cruzamento` | Fase 2 |
| `quadro_horarios` | Fase 2 |
| `torre_agua` | Fase 2 |
| `relogio_estacao` | Fase 2 |
| `sucata_vapor` | Fase 2 |
| `engrenagem_latao` | Fase 2 |
| `chave_torta` | Fase 2 |
| `lenha_feixe` | Fase 2 |
| `locomotiva_blindada` | Fase 2 |
| `maquinista_caldeira` | Fase 2 |
| `mestre_estacao` | Fase 2 |
| `relogio_bolso_quebrado` | Fase 2 |
| `corda_tropeiro` | Fase 2 |
| `pedra_mao` | Fase 3 |
| `lajes_peabiru` | Fase 3 |
| `cabaca` | Fase 3 |
| `pedra_figura` | Fase 3 |
| `fibra_trancada` | Fase 3 |
| `muro_pedra_caido` | Fase 3 |
| `imbuia_oca` | Fase 3 |
| `circulo_pedras` | Fase 3 |
| `raiz_tuberosa` | Fase 3 |
| `altar_pedra` | Fase 3 |
| `tijolo_boleado` | Fase 3 |
| `caco_ceramica` | Fase 3 |
| `pedra_lava` | Fase 3 |
| `cortina_cipos` | Fase 3 |
| `ruina_arco` | Fase 3 |
| `runa_pedra` | Fase 3 |
| `guardiao_pedra` | Fase 3 |
| `botas_morro` | Fase 3 |
| `espelho_estaca` | Fase 4 |
| `cristal_azul` | Fase 4 |
| `lasca_cristal` | Fase 4 |
| `aglomerado_cristais` | Fase 4 |
| `espelho_quebrado` | Fase 4 |
| `moldura_ouro` | Fase 4 |
| `bussola_cravada` | Fase 4 |
| `frasco_eco` | Fase 4 |
| `cantil_amassado` | Fase 4 |
| `ampulheta` | Fase 4 |
| `reflexo_aco` | Fase 4 |
| `folha_rota_molhada` | Fase 5 |
| `no_corda_margem` | Fase 5 |
| `madeira_arrastada` | Fase 5 |
| `marco_iapo` | Fase 5 |
| `pedra_correnteza` | Fase 5 |
| `ponte_submersa` | Fase 5 |
| `caminho_cordas` | Fase 5 |
| `helice_ferro` | Fase 5 |
| `valvula_latao` | Fase 5 |
| `ancora_ferro` | Fase 5 |
| `berrante` | Fase 5 |
| `balsa_ferro` | Fase 5 |
| `cincerro_bronze` | Fase 5 |
| `muro_taipa` | Fase 6 |
| `portao_fazenda` | Fase 6 |
| `marca_taipa` | Fase 6 |
| `mangueira_arvore` | Fase 6 |
| `chave_portao` | Fase 6 |
| `fecho_tropa` | Fase 6 |
| `corrente_ferro` | Fase 6 |
| `curral_porteira` | Pousos da Fase 6 |
| `casarao_fazenda` | Pousos da Fase 6 |
| `barracao_fazenda` | Pousos da Fase 6 |
| `chicote_correntes` | Fase 6 |
| `capataz_sombra` | Fase 6 |
| `arenito_pilar` | Fase 7 |
| `arenito_taca` | Fase 7 |
| `pena_metal` | Fase 7 |
| `risco_vertical` | Fase 7 |
| `espelho_pedra` | Fase 7 |
| `apoio_escalada` | Fase 7 |
| `caramujo_pedra` | Fase 7 |
| `ninho_aco` | Fase 7 |
| `corvo_aco` | Fase 7 |
| `pluma_metal` | Fase 7 |
| `arreio_presente` | Fase 7 |
| `paralelepipedo_rua` | Fase 8 |
| `lacre_preto` | Fase 8 |
| `marca_telha` | Fase 8 |
| `casarao_colonial` | Fase 8 |
| `telhado_plano` | Fase 8 |
| `torre_sineira` | Fase 8 |
| `vitrine_loja` | Fase 8 |
| `janela_azul` | Fase 8 |
| `poste_gas` | Fase 8 |
| `oficina_ferreiro` | Fase 8 |
| `cartucho_gatilho` | Fase 8 |
| `jornal_circulado` | Fase 8 |
| `revolver_1899` | Fase 8 |
| `saque_natural` | Fase 8 |
| `irmao_gatilho` | Fase 8 |
| `placa_gelo` | Fase 9 |
| `galho_quebrado` | Fase 9 |
| `cabana_gelada` | Fase 9 |
| `pedra_grossa` | Fase 9 |
| `tronco_cristal` | Fase 9 |
| `rocha_lobo` | Fase 9 |
| `arvore_nevada` | Fase 9 |
| `monte_pinhas` | Fase 9 |
| `toca_pedra` | Fase 9 |
| `araucaria_caida` | Fase 9 |
| `lobo_ceracao` | Fase 9 |
| `relogio_congelado` | Fase 9 |
| `facao_presente` | Fase 9 |
| `parede_canion` | Fase 10 |
| `pintura_rupestre` | Fase 10 |
| `ponte_suspensa` | Fase 10 |
| `nucleo_maquina` | Fase 10 |
| `refletor_dourado` | Fase 10 |
| `cano_pulso` | Fase 10 |
| `maquina_tempo` | Fase 10 |
| `comandante_corvo` | Fase 10 |
| `sombra_exercito` | Fase 10 |
| `corrente_joaquim` | Fase 10 |
| `dunkfield_jones` | Fase 10 |
