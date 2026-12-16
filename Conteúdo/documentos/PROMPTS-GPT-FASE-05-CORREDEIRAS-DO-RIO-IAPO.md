# Prompts para o GPT gerar os modelos 3D da Fase 5: Corredeiras do Rio Iapó (1935)

**Era:** Retorno / convergência fluvial · **Chefão:** A Balsa de Ferro (embarcação armada) · **Mecânica:** Nadar contra a correnteza (canal cavado no terreno). · **Clima:** chuva, vento forte, neblina

Mesmo método da Fase 2: o GPT escreve **um script Python do Blender 5.3 (`bpy`) por item**. Antes de começar, abra **`PROMPTS-GPT-00-REGRAS-E-CATALOGO.md`** e cole o bloco *REGRAS TÉCNICAS DO JOGO* no GPT **uma vez** (use a mesma conversa nas fases seguintes). Depois cole só o bloco de cada item abaixo.

## As 10 tocas da fase
- 1 Margem Molhada (folha de rota, corda)
- 2 Nós do Vau (4 cordas)
- 3 Madeira Rio Abaixo (3 madeiras)
- 4 Marco do Iapó (marco, pedra da correnteza)
- 5 Ponte Sumida (ponte, pedra)
- 6 Sinal dos Tropeiros (água, vento, pássaro)
- 7 Caminho de Cordas (3 cordas)
- 8 Balsa Esperando (hélice, válvula, âncora)
- 9 Redemoinho (pegadas)
- 10 Margem do Berrante (chefão)

## Reaproveitados (NÃO gerar de novo)

| Item | Onde se usa nesta fase | Origem |
|---|---|---|
| `pegada` | toca 9 | já existe no jogo |
| `corda_tropeiro` | tocas 1, 2, 7 (Fase 2) | Fase 2 |
| `passaro` | toca 6 | já existe no jogo |
| `vento` | toca 6 | já existe no jogo |

## Itens NOVOS desta fase

### Folha de rota molhada
*Arquivo: `folha_rota_molhada` · Onde entra: pista de entrada e toca 1 · Medidas: 0,25 x 0,2 x 0,01 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Folha de rota molhada
NOME DO ARQUIVO: folha_rota_molhada.blend
MEDIDAS: 0,25 x 0,2 x 0,01 m
DESCRIÇÃO: Folha de papel dobrada ao meio, amarelada, encharcada e enrugada, tinta escorrida, cantos curvos.

```

### Nó de corda preso à margem
*Arquivo: `no_corda_margem` · Onde entra: rastro da fase · Medidas: 0,5 x 0,4 x 0,6 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Nó de corda preso à margem
NOME DO ARQUIVO: no_corda_margem.blend
MEDIDAS: 0,5 x 0,4 x 0,6 m
DESCRIÇÃO: Estaca de madeira cravada na margem com um nó de corda grossa enrolado, ponta pendendo, lama e capim na base.

```

### Madeira arrastada pela correnteza
*Arquivo: `madeira_arrastada` · Onde entra: toca 3 · Medidas: 1,4 x 0,25 x 0,25 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Madeira arrastada pela correnteza
NOME DO ARQUIVO: madeira_arrastada.blend
MEDIDAS: 1,4 x 0,25 x 0,25 m
DESCRIÇÃO: Tronco curto rachado, casca descascada, desbotado, galho quebrado, lodo na ponta.

```

### Marco do Iapó
*Arquivo: `marco_iapo` · Onde entra: toca 4 · Medidas: 0,4 x 0,4 x 1,3 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Marco do Iapó
NOME DO ARQUIVO: marco_iapo.blend
MEDIDAS: 0,4 x 0,4 x 1,3 m
DESCRIÇÃO: Marco de pedra quadrado com topo piramidal e uma linha de cheia gravada, líquen e barro.

```

### Pedra da correnteza
*Arquivo: `pedra_correnteza` · Onde entra: toca 4 e 5 · Medidas: 1,0 x 0,8 x 0,6 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Pedra da correnteza
NOME DO ARQUIVO: pedra_correnteza.blend
MEDIDAS: 1,0 x 0,8 x 0,6 m
DESCRIÇÃO: Pedra grande lisa arredondada, metade molhada (mais escura), um sulco de água na base.

```

### Ponte de tábuas sumida pela cheia
*Arquivo: `ponte_submersa` · Onde entra: toca 5 · Medidas: 8 x 1,6 x 0,9 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Ponte de tábuas sumida pela cheia
NOME DO ARQUIVO: ponte_submersa.blend
MEDIDAS: 8 x 1,6 x 0,9 m
DESCRIÇÃO: Variante da `ponte` existente: tábuas parcialmente quebradas, corrimão de corda rompido, um pilar torto.
Foque só em quebrar peças.
```

### Caminho de cordas (corda esticada na travessia)
*Arquivo: `caminho_cordas` · Onde entra: toca 7 · Medidas: 6 x 0,2 x 1,2 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Caminho de cordas (corda esticada na travessia)
NOME DO ARQUIVO: caminho_cordas.blend
MEDIDAS: 6 x 0,2 x 1,2 m
DESCRIÇÃO: Corda grossa esticada entre dois mourões com bóias de cabaça penduradas e nós a cada metro.
Peças: `mouroes`, `corda`, `boias`.
```

### Hélice de ferro
*Arquivo: `helice_ferro` · Onde entra: toca 8 e chefão · Medidas: 0,7 x 0,25 x 0,7 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Hélice de ferro
NOME DO ARQUIVO: helice_ferro.blend
MEDIDAS: 0,7 x 0,25 x 0,7 m
DESCRIÇÃO: Hélice de 4 pás largas de ferro com cubo central e eixo curto, ferrugem.
Origem no eixo, para o jogo girar.
```

### Válvula de latão
*Arquivo: `valvula_latao` · Onde entra: toca 8; reusada nas Fases 7 e 2 · Medidas: 0,2 x 0,2 x 0,3 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Válvula de latão
NOME DO ARQUIVO: valvula_latao.blend
MEDIDAS: 0,2 x 0,2 x 0,3 m
DESCRIÇÃO: Válvula de volante: corpo de latão, volante de 4 raios, cano curto de cada lado, patina verde.
Peça `volante` separada (origem no eixo).
```

### Âncora de ferro
*Arquivo: `ancora_ferro` · Onde entra: toca 8 · Medidas: 0,6 x 0,15 x 0,9 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Âncora de ferro
NOME DO ARQUIVO: ancora_ferro.blend
MEDIDAS: 0,6 x 0,15 x 0,9 m
DESCRIÇÃO: Âncora de almirantado de ferro com argola e corrente curta, ferrugem.

```

### Berrante
*Arquivo: `berrante` · Onde entra: toca 10 · Medidas: 0,15 x 0,15 x 0,6 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Berrante
NOME DO ARQUIVO: berrante.blend
MEDIDAS: 0,15 x 0,15 x 0,6 m
DESCRIÇÃO: Berrante de chifre de boi com boquilha e tira de couro, chifre curvo claro com ponta escura.

```

### A Balsa de Ferro (chefão)
*Arquivo: `balsa_ferro` · Onde entra: toca 10, arena no rio · Medidas: 9 m (eixo Y) x 3,5 m x 3,8 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: A Balsa de Ferro (chefão)
NOME DO ARQUIVO: balsa_ferro.blend
MEDIDAS: 9 m (eixo Y) x 3,5 m x 3,8 m
DESCRIÇÃO: Balsa de toras grossas com chapas de ferro rebitadas, cabine blindada com fendas, chaminé baixa, duas hélices atrás, aríete na proa, três válvulas de latão no teto (`valvula_1..3`), âncora de proa, bandeira do Corvo.
Peças que giram: `helice_1`, `helice_2` (origem no eixo). Frente -Y. Tri máx. 4.500.
```

### Cincerro de bronze (presente: mula madrinha)
*Arquivo: `cincerro_bronze` · Onde entra: fenda da Fase 5 · Medidas: 0,18 x 0,14 x 0,2 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Cincerro de bronze (presente: mula madrinha)
NOME DO ARQUIVO: cincerro_bronze.blend
MEDIDAS: 0,18 x 0,14 x 0,2 m
DESCRIÇÃO: Sino oco de bronze com badalo de ferro e argola de couro (a mula V5 já tem o cincerro; faça só para o ícone do item).

```

---

## Ordem sugerida
1. Folha de rota, nós, madeira, marco, pedra. 2. Corda esticada e ponte submersa. 3. Hélice, válvula, âncora. 4. Berrante. 5. Balsa de Ferro.

## Conferência antes de entregar
Sem chão/câmera/luz, frente para -Y, base em z=0, ação "Animation" ligada à armadura nos personagens, `TRIANGULOS=` dentro do limite.
