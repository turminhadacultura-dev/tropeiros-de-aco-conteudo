# Prompts para o GPT gerar os modelos 3D da Fase 6: Muros de Capão Alto (1760)

**Era:** Era das grandes fazendas (XVIII) · **Chefão:** Capataz Sombra (tenente com chicote de correntes) · **Mecânica:** Furtividade em área construída: muros, lampiões e vigias. · **Clima:** céu aberto, pouca neblina

Mesmo método da Fase 2: o GPT escreve **um script Python do Blender 5.3 (`bpy`) por item**. Antes de começar, abra **`PROMPTS-GPT-00-REGRAS-E-CATALOGO.md`** e cole o bloco *REGRAS TÉCNICAS DO JOGO* no GPT **uma vez** (use a mesma conversa nas fases seguintes). Depois cole só o bloco de cada item abaixo.

## As 10 tocas da fase

A lista descreve os esconderijos e seus desafios. As construções grandes da fazenda ficam nos pousos da trilha. O portão do Capataz fica na arena da toca 10.
- 1 Lampião Apagado (lampião, pegada na taipa)
- 2 Taipa Úmida (3 pegadas na taipa)
- 3 Lenha e Pegada (3 lenhas)
- 4 Caminho de Mangueiras (mangueira, sombra)
- 5 Chave no Barracão (chave do portão, fecho)
- 6 Vigias da Madrugada (som)
- 7 Curral Silencioso (pegadas)
- 8 Fecho Quebrado (fecho, corrente, lampião)
- 9 Casa do Capataz (pegadas)
- 10 Portão de Capão Alto (chefão)

## Reaproveitados (NÃO gerar de novo)

| Item | Onde se usa nesta fase | Origem |
|---|---|---|
| `lampiao` | toca 1 e 8: usar o existente (versão apagada = mesmo modelo com luz desligada) | já existe no jogo |
| `pegada` | pegada na taipa: pegada existente sobre a marca_taipa | já existe no jogo |
| `lenha_feixe` | toca 3 (Fase 2) | Fase 2 |
| `passaro` | toca 6 | já existe no jogo |
| `grilo` | toca 6 | já existe no jogo |
| `vento` | toca 6 | já existe no jogo |
| `cerca` | cercas do curral | já existe no jogo |

## Itens NOVOS desta fase

### Muro de taipa (trecho de 4 m)
*Arquivo: `muro_taipa` · Onde entra: galeria dos pousos · Medidas: 4 x 0,5 x 2,6 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Muro de taipa (trecho de 4 m)
NOME DO ARQUIVO: muro_taipa.blend
MEDIDAS: 4 x 0,5 x 2,6 m
DESCRIÇÃO: Muro de barro (taipa) caiado, telhadinho de telhas no topo, manchas de umidade e reboco caído mostrando o barro, base de pedra.
Tri máx. 600.
```

### Portão da fazenda
*Arquivo: `portao_fazenda` · Onde entra: toca 10, arena · Medidas: 4,2 x 0,4 x 3,4 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Portão da fazenda
NOME DO ARQUIVO: portao_fazenda.blend
MEDIDAS: 4,2 x 0,4 x 3,4 m
DESCRIÇÃO: Dois pilares de taipa e um portão duplo de madeira reforçado com tiras de ferro, fecho central com corrente e cadeado grande (peças `fecho_1..3`, pontos fracos).
Peças: `folha_E`, `folha_D` (pivôs nas dobradiças), `fecho_1..3`. Tri máx. 1.800.
```

### Marca na taipa úmida
*Arquivo: `marca_taipa` · Onde entra: rastro da fase · Medidas: 0,6 x 0,05 x 0,5 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Marca na taipa úmida
NOME DO ARQUIVO: marca_taipa.blend
MEDIDAS: 0,6 x 0,05 x 0,5 m
DESCRIÇÃO: Placa de parede de taipa com 3 arranhões paralelos e uma mancha escura de umidade.

```

### Mangueira (árvore de alameda)
*Arquivo: `mangueira_arvore` · Onde entra: toca 4 · Medidas: 4 x 4 x 6 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Mangueira (árvore de alameda)
NOME DO ARQUIVO: mangueira_arvore.blend
MEDIDAS: 4 x 4 x 6 m
DESCRIÇÃO: Mangueira de copa redonda e densa, tronco grosso, folhas escuras e alongadas em tufos grandes (low-poly).

```

### Chave do portão
*Arquivo: `chave_portao` · Onde entra: toca 5 · Medidas: 0,25 x 0,07 x 0,04 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Chave do portão
NOME DO ARQUIVO: chave_portao.blend
MEDIDAS: 0,25 x 0,07 x 0,04 m
DESCRIÇÃO: Chave grande de ferro forjado, haste longa, argola grande, dentes simples.

```

### Fecho de tropa
*Arquivo: `fecho_tropa` · Onde entra: toca 5 e 8 · Medidas: 0,3 x 0,15 x 0,2 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Fecho de tropa
NOME DO ARQUIVO: fecho_tropa.blend
MEDIDAS: 0,3 x 0,15 x 0,2 m
DESCRIÇÃO: Cadeado grosso de ferro com corrente curta, ferrugem.

```

### Corrente de ferro
*Arquivo: `corrente_ferro` · Onde entra: toca 8 · Medidas: 1,0 x 0,08 x 0,08 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Corrente de ferro
NOME DO ARQUIVO: corrente_ferro.blend
MEDIDAS: 1,0 x 0,08 x 0,08 m
DESCRIÇÃO: Corrente de 12 elos grossos de ferro, esticada, com um gancho em cada ponta.
Origem em uma ponta.
```

### Curral com porteira
*Arquivo: `curral_porteira` · Onde entra: pouso 2 · Medidas: 5 x 4 x 1,5 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Curral com porteira
NOME DO ARQUIVO: curral_porteira.blend
MEDIDAS: 5 x 4 x 1,5 m
DESCRIÇÃO: Cercado de tábuas grossas e mourões, porteira de madeira com tranca, chão de terra batida, cocho.

```

### Casa grande da fazenda (casa do capataz)
*Arquivo: `casarao_fazenda` · Onde entra: pouso 3 · Medidas: 9 x 6 x 5 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Casa grande da fazenda (casa do capataz)
NOME DO ARQUIVO: casarao_fazenda.blend
MEDIDAS: 9 x 6 x 5 m
DESCRIÇÃO: Casa de taipa com varanda de colunas de madeira, telhado de quatro águas de telha, portas de duas folhas, janelas com grade, chaminé.
Tri máx. 3.500.
```

### Barracão
*Arquivo: `barracao_fazenda` · Onde entra: pouso 1 · Medidas: 6 x 4 x 3,5 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Barracão
NOME DO ARQUIVO: barracao_fazenda.blend
MEDIDAS: 6 x 4 x 3,5 m
DESCRIÇÃO: Galpão de madeira com telhado de telha, porta grande de correr, janela alta, ferramentas penduradas na lateral.

```

### Chicote de correntes
*Arquivo: `chicote_correntes` · Onde entra: arma do chefão · Medidas: 1,4 x 0,1 x 0,1 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Chicote de correntes
NOME DO ARQUIVO: chicote_correntes.blend
MEDIDAS: 1,4 x 0,1 x 0,1 m
DESCRIÇÃO: Cabo curto de couro com 5 correntes de elos grossos terminando em pontas de ferro.
Origem no cabo.
```

### Capataz Sombra (chefão)
*Arquivo: `capataz_sombra` · Onde entra: toca 10 · Medidas: 1,1 m de altura*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Capataz Sombra (chefão)
NOME DO ARQUIVO: capataz_sombra.blend
MEDIDAS: 1,1 m de altura
DESCRIÇÃO: Sapo antropomórfico alto, tenente de 1760: casaca longa preta com botões de latão, chapéu de aba virada, capa curta, botas altas, olhos estreitos amarelos, chicote de correntes numa mão, lampião na outra. Pose neutra em pé.
Esqueleto do Maquinista Caldeira (Fase 2): `Raiz`,`Quadril`,`Tronco`,`Cabeca`,`Braco_E/D`,`Antebraco_E/D`,`Perna_E/D`,`Canela_E/D`. Ação "Animation" (parado respirando, 33 quadros, laço). Tri máx. 6.000.
```

---

## Ordem sugerida
1. Muro de taipa, portão e marca. 2. Mangueira, chave, fecho, corrente. 3. Curral, barracão e casa grande. 4. Chicote e Capataz Sombra.

## Conferência antes de entregar
Sem chão/câmera/luz, frente para -Y, base em z=0, ação "Animation" ligada à armadura nos personagens, `TRIANGULOS=` dentro do limite.
