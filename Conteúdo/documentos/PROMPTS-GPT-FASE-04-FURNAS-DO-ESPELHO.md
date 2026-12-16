# Prompts para o GPT gerar os modelos 3D da Fase 4: Furnas do Espelho (1884)

**Era:** Dimensão alternativa (reflexo invertido) · **Chefão:** O Reflexo de Aço (cópia sombria do Chico) · **Mecânica:** Orientação com gravidade que oscila (ar leve/pesado) e cascata que sobe. · **Clima:** neblina média, sem chuva, tons violeta

Mesmo método da Fase 2: o GPT escreve **um script Python do Blender 5.3 (`bpy`) por item**. Antes de começar, abra **`PROMPTS-GPT-00-REGRAS-E-CATALOGO.md`** e cole o bloco *REGRAS TÉCNICAS DO JOGO* no GPT **uma vez** (use a mesma conversa nas fases seguintes). Depois cole só o bloco de cada item abaixo.

## As 10 tocas da fase
- 1 Clareira do Espelho (cristal azul, espelho quebrado, moldura de ouro)
- 2 Mata de Cristal (5 cristais)
- 3 O Bicho que Não Cai (sapo, libélula)
- 4 Rastro na Barranca (pegadas)
- 5 Três Marcos do Refletido (cristal, bússola cravada, frasco de eco)
- 6 Sol do Outro Lado (sol, nuvem)
- 7 Escuta ao Contrário
- 8 Noite Violeta (lua, vaga-lumes)
- 9 Coisas do Joaquim (cantil, chave torta, ampulheta)
- 10 Platô das Furnas (chefão)

## Reaproveitados (NÃO gerar de novo)

| Item | Onde se usa nesta fase | Origem |
|---|---|---|
| `pegada` | toca 4 | já existe no jogo |
| `sapo` | toca 3 | já existe no jogo |
| `libelula` | toca 3 | já existe no jogo |
| `chave_torta` | toca 9 (Fase 2) | Fase 2 |
| `vaga_lume` | toca 8 | já existe no jogo |
| `passaro` | toca 7 | já existe no jogo |
| `grilo` | toca 7 | já existe no jogo |
| `vento` | toca 7 | já existe no jogo |
| `nuvem` | toca 6 | já existe no jogo |

## Itens NOVOS desta fase

### Espelho pequeno amarrado em estaca
*Arquivo: `espelho_estaca` · Onde entra: pista de entrada · Medidas: 0,35 x 0,1 x 1,3 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Espelho pequeno amarrado em estaca
NOME DO ARQUIVO: espelho_estaca.blend
MEDIDAS: 0,35 x 0,1 x 1,3 m
DESCRIÇÃO: Estaca de madeira com um espelho oval de moldura simples amarrado com barbante, vidro de cor azul pálida lisa (sem textura).

```

### Cristal azul (base para as outras cores)
*Arquivo: `cristal_azul` · Onde entra: tocas 1, 2, 5; reusado nas Fases 7 e 9 com outra cor · Medidas: 0,18 x 0,18 x 0,45 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Cristal azul (base para as outras cores)
NOME DO ARQUIVO: cristal_azul.blend
MEDIDAS: 0,18 x 0,18 x 0,45 m
DESCRIÇÃO: Cristal prismático de 6 faces com ponta, levemente torto, translúcido azul (emissão fraca), base irregular de pedra.
Peças: `cristal` (um único material "cristal", para o jogo recolorir), `base`. Tri máx. 150.
```

### Lasca de cristal cravada no chão
*Arquivo: `lasca_cristal` · Onde entra: rastro da fase · Medidas: 0,1 x 0,05 x 0,3 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Lasca de cristal cravada no chão
NOME DO ARQUIVO: lasca_cristal.blend
MEDIDAS: 0,1 x 0,05 x 0,3 m
DESCRIÇÃO: Caco pontudo de cristal azul cravado inclinado, com um pouco de terra na base.

```

### Aglomerado de cristais
*Arquivo: `aglomerado_cristais` · Onde entra: props da fase: cristais · Medidas: 1,6 x 1,4 x 1,8 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Aglomerado de cristais
NOME DO ARQUIVO: aglomerado_cristais.blend
MEDIDAS: 1,6 x 1,4 x 1,8 m
DESCRIÇÃO: Grupo de 7 cristais de tamanhos diferentes saindo de uma rocha, pontas voltadas para vários lados.
Tri máx. 600.
```

### Espelho quebrado
*Arquivo: `espelho_quebrado` · Onde entra: toca 1 · Medidas: 0,4 x 0,04 x 0,55 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Espelho quebrado
NOME DO ARQUIVO: espelho_quebrado.blend
MEDIDAS: 0,4 x 0,04 x 0,55 m
DESCRIÇÃO: Espelho de mão oval com o vidro rachado em estrela, cabo curto de madeira.

```

### Moldura de ouro
*Arquivo: `moldura_ouro` · Onde entra: toca 1 · Medidas: 0,5 x 0,05 x 0,65 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Moldura de ouro
NOME DO ARQUIVO: moldura_ouro.blend
MEDIDAS: 0,5 x 0,05 x 0,65 m
DESCRIÇÃO: Moldura retangular ornamentada em dourado velho, cantos com folhas, vazia.

```

### Bússola cravada
*Arquivo: `bussola_cravada` · Onde entra: toca 5 · Medidas: 0,1 x 0,1 x 0,05 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Bússola cravada
NOME DO ARQUIVO: bussola_cravada.blend
MEDIDAS: 0,1 x 0,1 x 0,05 m
DESCRIÇÃO: Bússola de latão com tampa aberta, cravada na terra, agulha fora de lugar.
Peça `agulha` separada.
```

### Frasco de eco
*Arquivo: `frasco_eco` · Onde entra: toca 5 · Medidas: 0,1 x 0,1 x 0,22 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Frasco de eco
NOME DO ARQUIVO: frasco_eco.blend
MEDIDAS: 0,1 x 0,1 x 0,22 m
DESCRIÇÃO: Frasco de vidro com rolha de cortiça, dentro uma névoa azulada (esfera emissiva fraca).

```

### Cantil amassado
*Arquivo: `cantil_amassado` · Onde entra: toca 9 · Medidas: 0,18 x 0,1 x 0,22 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Cantil amassado
NOME DO ARQUIVO: cantil_amassado.blend
MEDIDAS: 0,18 x 0,1 x 0,22 m
DESCRIÇÃO: Cantil metálico redondo amassado de um lado, tampa de rosca com correntinha, tira de couro.

```

### Ampulheta
*Arquivo: `ampulheta` · Onde entra: toca 9 · Medidas: 0,1 x 0,1 x 0,2 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Ampulheta
NOME DO ARQUIVO: ampulheta.blend
MEDIDAS: 0,1 x 0,1 x 0,2 m
DESCRIÇÃO: Ampulheta de madeira e vidro, areia dourada quase toda embaixo.
Peça `areia` separada.
```

### O Reflexo de Aço (chefão)
*Arquivo: `reflexo_aco` · Onde entra: toca 10 · Medidas: 1,0 m de altura*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: O Reflexo de Aço (chefão)
NOME DO ARQUIVO: reflexo_aco.blend
MEDIDAS: 1,0 m de altura
DESCRIÇÃO: Cópia sombria do Chico Léguas (sapo de chapéu largo e poncho) feita de aço escuro e espelho: pele cinza-metal, olhos brancos, peito com 3 rachaduras emissivas (peças `rachadura_1..3`), poncho de chapas. Pose neutra em pé.
Esqueleto do Maquinista Caldeira (Fase 2): `Raiz`,`Quadril`,`Tronco`,`Cabeca`,`Braco_E/D`,`Antebraco_E/D`,`Perna_E/D`,`Canela_E/D`. Ação "Animation" (parado respirando, 33 quadros, laço). Tri máx. 6.000.
```

---

## Ordem sugerida
1. Cristal azul e aglomerado. 2. Espelhos e moldura. 3. Bússola, frasco, cantil, ampulheta. 4. Reflexo de Aço.

## Conferência antes de entregar
Sem chão/câmera/luz, frente para -Y, base em z=0, ação "Animation" ligada à armadura nos personagens, `TRIANGULOS=` dentro do limite.
