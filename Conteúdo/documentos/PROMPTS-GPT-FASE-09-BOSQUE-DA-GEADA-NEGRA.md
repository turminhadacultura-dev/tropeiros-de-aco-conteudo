# Prompts para o GPT gerar os modelos 3D da Fase 9: Bosque da Geada Negra (1953)

**Era:** Inverno dos Campos Gerais (anomalia) · **Chefão:** O Lobo da Cerração (fera corrompida) · **Mecânica:** Não escorregar: o gelo e a cerração. · **Clima:** neve, cerração densa, vento moderado

Mesmo método da Fase 2: o GPT escreve **um script Python do Blender 5.3 (`bpy`) por item**. Antes de começar, abra **`PROMPTS-GPT-00-REGRAS-E-CATALOGO.md`** e cole o bloco *REGRAS TÉCNICAS DO JOGO* no GPT **uma vez** (use a mesma conversa nas fases seguintes). Depois cole só o bloco de cada item abaixo.

## As 10 tocas da fase
- 1 Pinhão no Gelo (pinhão, pegada na geada)
- 2 Pedra que Não Escorrega (pegadas)
- 3 Araucária Quebrada (galho, vento, gelo)
- 4 Pegada da Fera (4 pegadas)
- 5 Cabana Gelada (poncho rasgado, cristal de gelo, pedra grossa)
- 6 Cerração Anda (passos no gelo)
- 7 Cristal no Tronco (3 cristais de gelo)
- 8 Caminho Invisível (pegadas)
- 9 Rocha do Lobo
- 10 Arena da Cerração (chefão)

## Reaproveitados (NÃO gerar de novo)

| Item | Onde se usa nesta fase | Origem |
|---|---|---|
| `pinhao` | toca 1: pinhão no gelo: mesmo modelo com material coberto de gelo | já existe no jogo |
| `pegada` | tocas 1, 2, 4, 8, 9 | já existe no jogo |
| `tropeiro_poncho_inverno` | toca 5: poncho rasgado = o existente, rasgado só no material | já existe no jogo |
| `araucaria_seca` | apoio da cena | já existe no jogo |
| `vento` | toca 3, 6 | já existe no jogo |
| `grilo` | toca 6 | já existe no jogo |
| `cristal_azul` | cristal de gelo: base na Fase 4 | Fase 4 |

## Itens NOVOS desta fase

### Placa de gelo (piso escorregadio)
*Arquivo: `placa_gelo` · Onde entra: mecânica da fase · Medidas: 3 x 3 x 0,08 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Placa de gelo (piso escorregadio)
NOME DO ARQUIVO: placa_gelo.blend
MEDIDAS: 3 x 3 x 0,08 m
DESCRIÇÃO: Placa irregular de gelo translúcido azul-claro com rachaduras e bolhas, bordas biseladas, neve nas bordas.
Material liso (roughness 0,1), tri máx. 200.
```

### Galho quebrado de araucária
*Arquivo: `galho_quebrado` · Onde entra: toca 3 · Medidas: 2,5 x 0,7 x 0,5 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Galho quebrado de araucária
NOME DO ARQUIVO: galho_quebrado.blend
MEDIDAS: 2,5 x 0,7 x 0,5 m
DESCRIÇÃO: Galho grosso de araucária partido, folhas em escamas caídas, geada em cima.

```

### Cabana gelada
*Arquivo: `cabana_gelada` · Onde entra: toca 5 · Medidas: 4 x 3,5 x 3 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Cabana gelada
NOME DO ARQUIVO: cabana_gelada.blend
MEDIDAS: 4 x 3,5 x 3 m
DESCRIÇÃO: Cabana de troncos com telhado de tábuas coberto de neve, janela quebrada, porta aberta, gelo pendurado no beiral.

```

### Pedra grossa
*Arquivo: `pedra_grossa` · Onde entra: toca 5 e 9 · Medidas: 0,9 x 0,7 x 0,6 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Pedra grossa
NOME DO ARQUIVO: pedra_grossa.blend
MEDIDAS: 0,9 x 0,7 x 0,6 m
DESCRIÇÃO: Pedra grande arredondada com neve em cima e musgo escuro na lateral.

```

### Tronco com cristais de gelo
*Arquivo: `tronco_cristal` · Onde entra: toca 7 · Medidas: 1,2 x 1,2 x 3 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Tronco com cristais de gelo
NOME DO ARQUIVO: tronco_cristal.blend
MEDIDAS: 1,2 x 1,2 x 3 m
DESCRIÇÃO: Tronco de pinheiro coberto de cristais de gelo saindo da casca em espinhos, neve na base. Os cristais coletáveis usam a malha do `cristal_azul` (Fase 4) com material de gelo.

```

### Rocha do Lobo
*Arquivo: `rocha_lobo` · Onde entra: toca 9 · Medidas: 3 x 2,5 x 2 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Rocha do Lobo
NOME DO ARQUIVO: rocha_lobo.blend
MEDIDAS: 3 x 2,5 x 2 m
DESCRIÇÃO: Rocha larga em forma de dorso de lobo, arranhões profundos de garra, neve e tufos de pelo cinza.

```

### Árvore nevada (2 variantes)
*Arquivo: `arvore_nevada` · Onde entra: props da fase: gelo · Medidas: 3 x 3 x 6 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Árvore nevada (2 variantes)
NOME DO ARQUIVO: arvore_nevada.blend
MEDIDAS: 3 x 3 x 6 m
DESCRIÇÃO: Araucária com galhos carregados de neve (cobertura branca nos topos): `arvore_nevada_1` e `arvore_nevada_2`.
Tri máx. 900.
```

### Monte de pinhas
*Arquivo: `monte_pinhas` · Onde entra: fenda da Fase 9 (esconderijo) · Medidas: 0,8 x 0,8 x 0,4 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Monte de pinhas
NOME DO ARQUIVO: monte_pinhas.blend
MEDIDAS: 0,8 x 0,8 x 0,4 m
DESCRIÇÃO: Montinho de 14 pinhas de araucária de vários tamanhos com neve em cima.

```

### Toca de pedra
*Arquivo: `toca_pedra` · Onde entra: fenda da Fase 9 (esconderijo) · Medidas: 2,5 x 2 x 1,6 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Toca de pedra
NOME DO ARQUIVO: toca_pedra.blend
MEDIDAS: 2,5 x 2 x 1,6 m
DESCRIÇÃO: Abertura baixa em um bloco de rocha, interior escuro, neve na entrada, pegadas pequenas.

```

### Araucária caída
*Arquivo: `araucaria_caida` · Onde entra: fenda da Fase 9 (esconderijo) · Medidas: 8 x 1,6 x 1,6 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Araucária caída
NOME DO ARQUIVO: araucaria_caida.blend
MEDIDAS: 8 x 1,6 x 1,6 m
DESCRIÇÃO: Tronco grande deitado com raízes levantadas, copa quebrada, musgo e geada.

```

### O Lobo da Cerração (chefão)
*Arquivo: `lobo_ceracao` · Onde entra: toca 10 · Medidas: 2,6 m de comprimento, 1,6 m de altura*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: O Lobo da Cerração (chefão)
NOME DO ARQUIVO: lobo_ceracao.blend
MEDIDAS: 2,6 m de comprimento, 1,6 m de altura
DESCRIÇÃO: Lobo gigante corrompido: pelagem cinza-escura em tufos, olhos brancos emissivos, cristais de gelo azuis espetados no peito (`cristal_peito_1..3`, pontos fracos), garras de gelo. Pose neutra em pé, quatro patas.
Esqueleto: `Raiz`,`Corpo`,`Pescoco`,`Cabeca`,`Perna_FE/FD/TE/TD` (2 ossos cada), `Cauda`. Ação "Animation" (parado respirando, 33 quadros). Tri máx. 6.000.
```

### Relógio congelado (enigma da fenda)
*Arquivo: `relogio_congelado` · Onde entra: fenda da Fase 9 · Medidas: 0,6 x 0,15 x 0,6 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Relógio congelado (enigma da fenda)
NOME DO ARQUIVO: relogio_congelado.blend
MEDIDAS: 0,6 x 0,15 x 0,6 m
DESCRIÇÃO: Relógio de parede coberto por uma crosta de gelo, mostrador visível, ponteiros presos (variante do `relogio_estacao`).

```

### Facão (presente da fase)
*Arquivo: `facao_presente` · Onde entra: fenda da Fase 9 · Medidas: 0,55 x 0,06 x 0,1 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Facão (presente da fase)
NOME DO ARQUIVO: facao_presente.blend
MEDIDAS: 0,55 x 0,06 x 0,1 m
DESCRIÇÃO: Facão de lâmina larga levemente curva, cabo de madeira com rebites, bainha de couro.

```

---

## Ordem sugerida
1. Placa de gelo, árvore nevada, galho. 2. Tronco com cristais, pedra, rocha. 3. Cabana, toca, monte de pinhas, araucária caída. 4. Lobo da Cerração. 5. Relógio congelado e facão.

## Conferência antes de entregar
Sem chão/câmera/luz, frente para -Y, base em z=0, ação "Animation" ligada à armadura nos personagens, `TRIANGULOS=` dentro do limite.
