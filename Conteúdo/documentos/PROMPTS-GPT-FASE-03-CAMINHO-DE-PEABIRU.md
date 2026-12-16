# Prompts para o GPT gerar os modelos 3D da Fase 3: Caminho de Peabiru (1701)

**Era:** Passado ancestral (pré-colonial) · **Chefão:** Guardião de Pedra do Peabiru (golem) · **Mecânica:** Achar objetos (3 por toca); ruínas de pedra e o caminho de lajes. · **Clima:** neblina espessa, sem chuva, vento fraco

Mesmo método da Fase 2: o GPT escreve **um script Python do Blender 5.3 (`bpy`) por item**. Antes de começar, abra **`PROMPTS-GPT-00-REGRAS-E-CATALOGO.md`** e cole o bloco *REGRAS TÉCNICAS DO JOGO* no GPT **uma vez** (use a mesma conversa nas fases seguintes). Depois cole só o bloco de cada item abaixo.

## As 10 tocas da fase
- 1 Clareira do Peabiru (cabaça, pedra de figura, fibra trançada)
- 2 Muro Caído (pegadas)
- 3 Imbuia Oca (sapo, libélula, pássaro)
- 4 Círculo de Pedras (5 raízes)
- 5 Altar de Pedra (nuvem, sol, araucária gigante)
- 6 Vasilha Quebrada (tijolo boleado, caco de cerâmica, pedra de lava)
- 7 Cortina de Cipós (vento, grilo, pássaro)
- 8 Pedras do Caminho (pedras empilhadas, marco antigo)
- 9 Noite no Peabiru (lua, Cruzeiro, vaga-lumes)
- 10 Última Clareira (chefão)

## Reaproveitados (NÃO gerar de novo)

| Item | Onde se usa nesta fase | Origem |
|---|---|---|
| `pegada` | pegadas (toca 2) | já existe no jogo |
| `sapo` | bicho da toca 3 | já existe no jogo |
| `libelula` | bicho da toca 3 | já existe no jogo |
| `passaro` | toca 3 e 7 | já existe no jogo |
| `pedras_empilhadas` | toca 8 | já existe no jogo |
| `marco_antigo` | toca 8 | já existe no jogo |
| `vaga_lume` | toca 9 | já existe no jogo |
| `vento` | toca 7 | já existe no jogo |
| `grilo` | toca 7 | já existe no jogo |
| `araucaria_adulta` | árvore gigante: usar a araucária existente | já existe no jogo |

## Itens NOVOS desta fase

### Pedra com a marca de uma mão
*Arquivo: `pedra_mao` · Onde entra: pista de entrada da fase · Medidas: 0,6 x 0,4 x 0,5 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Pedra com a marca de uma mão
NOME DO ARQUIVO: pedra_mao.blend
MEDIDAS: 0,6 x 0,4 x 0,5 m
DESCRIÇÃO: Pedra baixa e lisa de arenito cinza com uma mão (impressão em baixo-relevo, 5 dedos) na face de cima, líquen nos cantos.

```

### Caminho de lajes (trecho de 4 m)
*Arquivo: `lajes_peabiru` · Onde entra: rastro: o caminho de pedras · Medidas: 4 m (eixo Y) x 1,6 m x 0,15 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Caminho de lajes (trecho de 4 m)
NOME DO ARQUIVO: lajes_peabiru.blend
MEDIDAS: 4 m (eixo Y) x 1,6 m x 0,15 m
DESCRIÇÃO: Lajes irregulares de pedra assentadas lado a lado, juntas com capim, gastas pelo uso, bordas arredondadas.
Tri máx. 700.
```

### Cabaça
*Arquivo: `cabaca` · Onde entra: toca 1 · Medidas: 0,22 x 0,22 x 0,3 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Cabaça
NOME DO ARQUIVO: cabaca.blend
MEDIDAS: 0,22 x 0,22 x 0,3 m
DESCRIÇÃO: Cabaça em forma de pera, casca marrom-dourada, rolha de madeira e cordão de fibra no pescoço.

```

### Pedra de figura
*Arquivo: `pedra_figura` · Onde entra: toca 1 · Medidas: 0,25 x 0,18 x 0,12 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Pedra de figura
NOME DO ARQUIVO: pedra_figura.blend
MEDIDAS: 0,25 x 0,18 x 0,12 m
DESCRIÇÃO: Seixo achatado com uma figura gravada (espiral com um sol), cor ocre.

```

### Fibra trançada
*Arquivo: `fibra_trancada` · Onde entra: toca 1 · Medidas: 0,3 x 0,3 x 0,06 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Fibra trançada
NOME DO ARQUIVO: fibra_trancada.blend
MEDIDAS: 0,3 x 0,3 x 0,06 m
DESCRIÇÃO: Pequena esteira redonda de fibra vegetal trançada, cor palha.

```

### Muro de pedra caído (ruína)
*Arquivo: `muro_pedra_caido` · Onde entra: toca 2 e ruínas · Medidas: 3 x 0,7 x 1,1 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Muro de pedra caído (ruína)
NOME DO ARQUIVO: muro_pedra_caido.blend
MEDIDAS: 3 x 0,7 x 1,1 m
DESCRIÇÃO: Trecho de muro de pedras sem argamassa, parte desmoronada com pedras espalhadas, musgo, raízes finas.

```

### Imbuia oca (tronco com buraco)
*Arquivo: `imbuia_oca` · Onde entra: toca 3 e esconderijo da fenda · Medidas: 1,6 x 1,6 x 3,5 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Imbuia oca (tronco com buraco)
NOME DO ARQUIVO: imbuia_oca.blend
MEDIDAS: 1,6 x 1,6 x 3,5 m
DESCRIÇÃO: Tronco grosso de imbuia com um buraco grande na base, casca escura sulcada, raízes de apoio, musgo. Só tronco e base (a copa vem da vegetação).

```

### Círculo de pedras
*Arquivo: `circulo_pedras` · Onde entra: toca 4 e esconderijo da fenda · Medidas: 3,2 m de diâmetro x 0,5 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Círculo de pedras
NOME DO ARQUIVO: circulo_pedras.blend
MEDIDAS: 3,2 m de diâmetro x 0,5 m
DESCRIÇÃO: Anel de 12 pedras grandes arredondadas, no centro terra batida e carvão, capim nas frestas.

```

### Raiz (coletável)
*Arquivo: `raiz_tuberosa` · Onde entra: toca 4, coletar 5 · Medidas: 0,25 x 0,08 x 0,08 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Raiz (coletável)
NOME DO ARQUIVO: raiz_tuberosa.blend
MEDIDAS: 0,25 x 0,08 x 0,08 m
DESCRIÇÃO: Raiz comprida tipo mandioca, casca marrom, ponta clara, com terra.

```

### Altar de pedra
*Arquivo: `altar_pedra` · Onde entra: toca 5 · Medidas: 1,8 x 1,2 x 1,0 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Altar de pedra
NOME DO ARQUIVO: altar_pedra.blend
MEDIDAS: 1,8 x 1,2 x 1,0 m
DESCRIÇÃO: Laje larga de pedra sobre dois blocos de apoio, face de cima plana com sulcos circulares gravados, líquen.

```

### Tijolo boleado
*Arquivo: `tijolo_boleado` · Onde entra: toca 6 · Medidas: 0,2 x 0,12 x 0,08 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Tijolo boleado
NOME DO ARQUIVO: tijolo_boleado.blend
MEDIDAS: 0,2 x 0,12 x 0,08 m
DESCRIÇÃO: Tijolo de barro com cantos arredondados, cor terracota, manchas de queimado.

```

### Caco de cerâmica
*Arquivo: `caco_ceramica` · Onde entra: toca 6 · Medidas: 0,15 x 0,12 x 0,02 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Caco de cerâmica
NOME DO ARQUIVO: caco_ceramica.blend
MEDIDAS: 0,15 x 0,12 x 0,02 m
DESCRIÇÃO: Caco curvo de cerâmica antiga com grafismo em linhas pretas e vermelhas sobre fundo creme (cores sólidas, sem textura).

```

### Pedra de lava
*Arquivo: `pedra_lava` · Onde entra: toca 6 · Medidas: 0,2 x 0,16 x 0,14 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Pedra de lava
NOME DO ARQUIVO: pedra_lava.blend
MEDIDAS: 0,2 x 0,16 x 0,14 m
DESCRIÇÃO: Pedra vulcânica escura e porosa, buracos pequenos, brilho fosco.

```

### Cortina de cipós
*Arquivo: `cortina_cipos` · Onde entra: toca 7 e esconderijo da fenda · Medidas: 2,5 x 0,6 x 3 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Cortina de cipós
NOME DO ARQUIVO: cortina_cipos.blend
MEDIDAS: 2,5 x 0,6 x 3 m
DESCRIÇÃO: Vários cipós grossos pendurados de um galho horizontal, folhas pequenas, pontas soltas.

```

### Arco de pedra em ruína
*Arquivo: `ruina_arco` · Onde entra: ruínas (props da fase) · Medidas: 3 x 0,9 x 3 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Arco de pedra em ruína
NOME DO ARQUIVO: ruina_arco.blend
MEDIDAS: 3 x 0,9 x 3 m
DESCRIÇÃO: Arco de pedra seca meio desmoronado, uma coluna maior que a outra, pedras caídas na base, musgo.
Tri máx. 1.500.
```

### Pedra com runas
*Arquivo: `runa_pedra` · Onde entra: ponto fraco do chefão · Medidas: 0,5 x 0,3 x 0,5 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Pedra com runas
NOME DO ARQUIVO: runa_pedra.blend
MEDIDAS: 0,5 x 0,3 x 0,5 m
DESCRIÇÃO: Pedra lisa com 3 símbolos gravados e emissivos fracos (azul-turquesa), para o jogo acender quando atingida.
Peças: `pedra`, `runas` (material emissivo).
```

### Guardião de Pedra (chefão, golem)
*Arquivo: `guardiao_pedra` · Onde entra: toca 10 · Medidas: 3,2 m de altura*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Guardião de Pedra (chefão, golem)
NOME DO ARQUIVO: guardiao_pedra.blend
MEDIDAS: 3,2 m de altura
DESCRIÇÃO: Golem de blocos de pedra empilhados com musgo e raízes, tronco largo, braços grossos, cabeça de pedra com dois olhos azuis emissivos, 3 runas no peito (peças `runa_1..3`), formas arredondadas. Pose neutra em pé.
Esqueleto do Maquinista Caldeira (Fase 2): `Raiz`,`Quadril`,`Tronco`,`Cabeca`,`Braco_E/D`,`Antebraco_E/D`,`Perna_E/D`,`Canela_E/D`. Ação "Animation" (parado respirando, 33 quadros, laço). Tri máx. 6.000.
```

### Botas de morro (presente da fase)
*Arquivo: `botas_morro` · Onde entra: fenda da Fase 3 · Medidas: 0,32 x 0,12 x 0,3 m (par)*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Botas de morro (presente da fase)
NOME DO ARQUIVO: botas_morro.blend
MEDIDAS: 0,32 x 0,12 x 0,3 m (par)
DESCRIÇÃO: Par de botas de couro marrom de cano alto, solado grosso com grampos, cadarço de couro, barro seco.
Tri máx. 700.
```

---

## Ordem sugerida
1. Pedra da mão, lajes, ruína em arco. 2. Itens das tocas 1 e 6. 3. Imbuia oca, círculo de pedras, cortina de cipós, altar. 4. Guardião de Pedra e runas. 5. Botas de morro.

## Conferência antes de entregar
Sem chão/câmera/luz, frente para -Y, base em z=0, ação "Animation" ligada à armadura nos personagens, `TRIANGULOS=` dentro do limite.
