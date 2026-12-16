# Prompts para o GPT gerar os modelos 3D da Fase 7: Arenitos de Vila Velha (1820)

**Era:** Passado geológico / weird west · **Chefão:** Corvo-de-Aço (autômato voador) · **Mecânica:** Escalar: paredes de arenito, apoios e sombra dourada. · **Clima:** céu limpo, vento forte

Mesmo método da Fase 2: o GPT escreve **um script Python do Blender 5.3 (`bpy`) por item**. Antes de começar, abra **`PROMPTS-GPT-00-REGRAS-E-CATALOGO.md`** e cole o bloco *REGRAS TÉCNICAS DO JOGO* no GPT **uma vez** (use a mesma conversa nas fases seguintes). Depois cole só o bloco de cada item abaixo.

## As 10 tocas da fase
- 1 Pena no Arenito (pena de metal, cristal dourado)
- 2 Riscos da Escalada (3 riscos)
- 3 Pinheiro Solitário (pinheiro, risco)
- 4 Fresta da Taça (espelho de pedra, cristal)
- 5 Corda da Tropa (3 cordas)
- 6 Asa do Corvo (som)
- 7 Caramujo de Pedra (pegadas)
- 8 Sombra Dourada (sol, espelho, cristal)
- 9 Ninho do Aço (válvula de aço)
- 10 Topo da Taça (chefão)

## Reaproveitados (NÃO gerar de novo)

| Item | Onde se usa nesta fase | Origem |
|---|---|---|
| `cristal_azul` | cristal dourado (tocas 1, 4, 8): mesma malha, material dourado emissivo fraco | Fase 4 |
| `corda_tropeiro` | toca 5 (corda da tropa) | Fase 2 |
| `valvula_latao` | toca 9: válvula de aço: mesma malha, material aço escuro | Fase 5 |
| `pegada` | toca 7 | já existe no jogo |
| `araucaria_adulta` | pinheiro solitário: araucária existente | já existe no jogo |
| `passaro` | toca 6 | já existe no jogo |
| `grilo` | toca 6 | já existe no jogo |
| `vento` | toca 6 | já existe no jogo |

## Itens NOVOS desta fase

### Pilar de arenito
*Arquivo: `arenito_pilar` · Onde entra: props da fase: arenitos · Medidas: 3 x 3 x 9 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Pilar de arenito
NOME DO ARQUIVO: arenito_pilar.blend
MEDIDAS: 3 x 3 x 9 m
DESCRIÇÃO: Torre natural de arenito avermelhado com estratos horizontais, topo mais largo (cogumelo), erosão em sulcos, base com pedras soltas, pouco mato nas fendas.
Tri máx. 1.200.
```

### Taça de arenito (formação da arena)
*Arquivo: `arenito_taca` · Onde entra: toca 10, o Topo da Taça · Medidas: 12 x 12 x 5 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Taça de arenito (formação da arena)
NOME DO ARQUIVO: arenito_taca.blend
MEDIDAS: 12 x 12 x 5 m
DESCRIÇÃO: Formação em forma de taça rasa: paredões em volta e piso côncavo, estratos visíveis, bordas irregulares, uma abertura para a descida.
Tri máx. 2.500.
```

### Pena de metal
*Arquivo: `pena_metal` · Onde entra: pista de entrada e toca 1 · Medidas: 0,05 x 0,02 x 0,3 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Pena de metal
NOME DO ARQUIVO: pena_metal.blend
MEDIDAS: 0,05 x 0,02 x 0,3 m
DESCRIÇÃO: Pena grande de aço escuro, nervura central e barbelas em lâminas finas, brilho metálico, uma ponta cravada em pedra.

```

### Risco vertical (marca de escalada)
*Arquivo: `risco_vertical` · Onde entra: rastro e tocas 2, 3 · Medidas: 0,6 x 0,1 x 0,9 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Risco vertical (marca de escalada)
NOME DO ARQUIVO: risco_vertical.blend
MEDIDAS: 0,6 x 0,1 x 0,9 m
DESCRIÇÃO: Placa de arenito com três cortes verticais paralelos, bordas claras recentes.

```

### Espelho de pedra
*Arquivo: `espelho_pedra` · Onde entra: toca 4 e 8 · Medidas: 0,5 x 0,12 x 0,7 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Espelho de pedra
NOME DO ARQUIVO: espelho_pedra.blend
MEDIDAS: 0,5 x 0,12 x 0,7 m
DESCRIÇÃO: Placa lisa de obsidiana polida em forma de oval, moldura rústica de pedra, reflexo escuro.

```

### Apoio de escalada (saliência)
*Arquivo: `apoio_escalada` · Onde entra: mecânica da fase · Medidas: 0,8 x 0,3 x 0,6 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Apoio de escalada (saliência)
NOME DO ARQUIVO: apoio_escalada.blend
MEDIDAS: 0,8 x 0,3 x 0,6 m
DESCRIÇÃO: Placa de parede de arenito com uma saliência para mãos e pés (topo plano).
Peças: `placa`, `apoio`.
```

### Caramujo de pedra
*Arquivo: `caramujo_pedra` · Onde entra: toca 7 · Medidas: 2,2 x 2,2 x 1,6 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Caramujo de pedra
NOME DO ARQUIVO: caramujo_pedra.blend
MEDIDAS: 2,2 x 2,2 x 1,6 m
DESCRIÇÃO: Formação espiral de arenito parecida com uma concha de caramujo, patamares em rampa subindo em espiral.

```

### Ninho do aço
*Arquivo: `ninho_aco` · Onde entra: toca 9 · Medidas: 1,4 x 1,4 x 0,6 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Ninho do aço
NOME DO ARQUIVO: ninho_aco.blend
MEDIDAS: 1,4 x 1,4 x 0,6 m
DESCRIÇÃO: Ninho redondo feito de lâminas e canos de aço retorcidos e arames, com válvula no centro, pena de aço solta.

```

### Corvo-de-Aço (chefão, autômato voador)
*Arquivo: `corvo_aco` · Onde entra: toca 10 · Medidas: 4 m de envergadura, 2 m de comprimento*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Corvo-de-Aço (chefão, autômato voador)
NOME DO ARQUIVO: corvo_aco.blend
MEDIDAS: 4 m de envergadura, 2 m de comprimento
DESCRIÇÃO: Corvo gigante mecânico: corpo de chapas e rebites cinza-escuro, pescoço articulado, bico de aço, olhos vermelhos emissivos, asas de plumas de lâmina com estrutura de engrenagens, turbina de vapor em cada asa com válvula de latão (`valvula_1..2`, pontos fracos), pés de garra.
Esqueleto: `Raiz`,`Corpo`,`Pescoco`,`Cabeca`,`Asa_E1/E2`,`Asa_D1/D2`,`Cauda`. Ação "Animation" (bater de asas em laço, 33 quadros). Tri máx. 6.000.
```

### Pluma de metal (projétil)
*Arquivo: `pluma_metal` · Onde entra: ataque do chefão · Medidas: 0,08 x 0,02 x 0,5 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Pluma de metal (projétil)
NOME DO ARQUIVO: pluma_metal.blend
MEDIDAS: 0,08 x 0,02 x 0,5 m
DESCRIÇÃO: Lâmina em forma de pena, ponta afiada, aço azulado.

```

### Arreio (presente da fase)
*Arquivo: `arreio_presente` · Onde entra: fenda da Fase 7 · Medidas: 0,6 x 0,25 x 0,5 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Arreio (presente da fase)
NOME DO ARQUIVO: arreio_presente.blend
MEDIDAS: 0,6 x 0,25 x 0,5 m
DESCRIÇÃO: Arreio de couro com cabeçada, rédeas, argolas e fivelas de latão, bordado simples.

```

---

## Ordem sugerida
1. Pilar e taça de arenito. 2. Pena, risco, apoio de escalada. 3. Espelho de pedra e caramujo. 4. Ninho e pluma. 5. Corvo-de-Aço.

## Conferência antes de entregar
Sem chão/câmera/luz, frente para -Y, base em z=0, ação "Animation" ligada à armadura nos personagens, `TRIANGULOS=` dentro do limite.
