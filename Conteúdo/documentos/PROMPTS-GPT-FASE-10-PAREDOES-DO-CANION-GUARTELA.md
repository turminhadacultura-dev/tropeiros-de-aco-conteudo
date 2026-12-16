# Prompts para o GPT gerar os modelos 3D da Fase 10: Paredões do Cânion Guartelá (1871)

**Era:** Clímax — convergência de eras · **Chefão:** Comandante Corvo · **Mecânica:** A luta final: máquina do tempo, fissuras e sombras. · **Clima:** chuva, vento forte, raios roxos

Mesmo método da Fase 2: o GPT escreve **um script Python do Blender 5.3 (`bpy`) por item**. Antes de começar, abra **`PROMPTS-GPT-00-REGRAS-E-CATALOGO.md`** e cole o bloco *REGRAS TÉCNICAS DO JOGO* no GPT **uma vez** (use a mesma conversa nas fases seguintes). Depois cole só o bloco de cada item abaixo.

## As 10 tocas da fase
- 1 Parede Pintada (pintura rupestre)
- 2 Ponte Suspensa (ponte, fissura)
- 3 Núcleo Azul (pulso, vento, fissura)
- 4 Sombra do Corvo (4 pegadas)
- 5 Núcleo Vermelho (núcleo, refletor)
- 6 Parede do Tempo
- 7 Silêncio das Engrenagens
- 8 Corrente do Joaquim (3 núcleos)
- 9 Último Paredão
- 10 Máquina do Tempo (chefão)

## Reaproveitados (NÃO gerar de novo)

| Item | Onde se usa nesta fase | Origem |
|---|---|---|
| `engrenagem_latao` | toca 7 e máquina (Fase 2) | Fase 2 |
| `ampulheta` | enfeite opcional da máquina (Fase 4) | Fase 4 |
| `fenda_rasgo` | fissura temporal: já existe | já existe no jogo |
| `pegada` | toca 4 | já existe no jogo |
| `joaquim` | toca 8: modelo existente, amarrado | já existe no jogo |
| `vento` | toca 3, 7 | já existe no jogo |
| `valvula_latao` | tubulação opcional da máquina (Fase 5) | Fase 5 |

## Itens NOVOS desta fase

### Paredão do cânion (módulo de 10 m)
*Arquivo: `parede_canion` · Onde entra: props da fase: canion · Medidas: 10 x 4 x 12 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Paredão do cânion (módulo de 10 m)
NOME DO ARQUIVO: parede_canion.blend
MEDIDAS: 10 x 4 x 12 m
DESCRIÇÃO: Parede vertical de arenito rosado com estratos e fendas, trecho de 10 m para repetir lado a lado, base com pedras caídas e poucos arbustos.
Tri máx. 1.500.
```

### Painel de pintura rupestre
*Arquivo: `pintura_rupestre` · Onde entra: toca 1; props: pinturas_rupestres · Medidas: 2,4 x 0,1 x 1,6 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Painel de pintura rupestre
NOME DO ARQUIVO: pintura_rupestre.blend
MEDIDAS: 2,4 x 0,1 x 1,6 m
DESCRIÇÃO: Placa de rocha lisa com figuras simples em vermelho e branco: sapos de pé com bastão, uma onça, sol e linhas em onda (materiais sólidos, sem textura), borda irregular de rocha.

```

### Ponte suspensa
*Arquivo: `ponte_suspensa` · Onde entra: toca 2 · Medidas: 14 x 2 x 3 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Ponte suspensa
NOME DO ARQUIVO: ponte_suspensa.blend
MEDIDAS: 14 x 2 x 3 m
DESCRIÇÃO: Ponte de cordas e tábuas sobre o vão, dois pares de postes de madeira nas pontas, corrimão de corda, algumas tábuas faltando.
Tri máx. 1.800.
```

### Núcleo da máquina (azul e vermelho)
*Arquivo: `nucleo_maquina` · Onde entra: tocas 3, 5, 6, 8, 9 · Medidas: 0,6 x 0,6 x 0,8 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Núcleo da máquina (azul e vermelho)
NOME DO ARQUIVO: nucleo_maquina.blend
MEDIDAS: 0,6 x 0,6 x 0,8 m
DESCRIÇÃO: Cápsula de vidro em suporte de latão com uma esfera luminosa no centro e anéis giratórios; duas variantes de material: `nucleo_azul` e `nucleo_vermelho` (emissivo).
Peças `anel_1..2` (origem no eixo).
```

### Refletor dourado
*Arquivo: `refletor_dourado` · Onde entra: toca 5 e 9 · Medidas: 0,6 x 0,3 x 0,6 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Refletor dourado
NOME DO ARQUIVO: refletor_dourado.blend
MEDIDAS: 0,6 x 0,3 x 0,6 m
DESCRIÇÃO: Disco côncavo de latão polido em haste, mira para um ponto, pequenos parafusos.

```

### Cano de pulso da máquina
*Arquivo: `cano_pulso` · Onde entra: toca 3 e 7 · Medidas: 3 x 0,4 x 0,4 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Cano de pulso da máquina
NOME DO ARQUIVO: cano_pulso.blend
MEDIDAS: 3 x 0,4 x 0,4 m
DESCRIÇÃO: Cano grosso de ferro com juntas de latão e três anéis luminosos que o jogo faz pulsar (peças `anel_1..3`, emissivas).

```

### A Máquina do Tempo (cenário do chefão)
*Arquivo: `maquina_tempo` · Onde entra: toca 10 · Medidas: 8 x 8 x 7 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: A Máquina do Tempo (cenário do chefão)
NOME DO ARQUIVO: maquina_tempo.blend
MEDIDAS: 8 x 8 x 7 m
DESCRIÇÃO: Artefato circular grande de ferro e latão: anel vertical de 6 m com engrenagens nas bordas, plataforma de pedra no centro, quatro suportes de núcleo, cabos grossos, painel de comandos. Estética steampunk (use a `engrenagem_latao` como referência de estilo).
Peças: `anel` (gira, origem no centro), `engrenagem_1..4`, `nucleo_slot_1..4`. Tri máx. 4.500.
```

### Comandante Corvo (chefão)
*Arquivo: `comandante_corvo` · Onde entra: toca 10 · Medidas: 1,35 m de altura (os outros sapos têm ~1,05 m), ombros de 0,6 m de largura*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Comandante Corvo (chefão)
NOME DO ARQUIVO: comandante_corvo.blend
MEDIDAS: 1,35 m de altura (os outros sapos têm ~1,05 m), ombros de 0,6 m de largura
DESCRIÇÃO: Sapo antropomórfico MUITO mais forte e robusto que todos os outros sapos do jogo: bem mais alto e largo, peito de barril, ombros largos, pescoço grosso, braços e antebraços musculosos e grossos, mãos grandes, pernas firmes e pesadas, postura ereta e dominante (as proporções dos outros sapos são magras e leves; o dele é um brutamontes de ombros largos). Pele cinza-esverdeada escura com cicatrizes, olhos estreitos amarelos, boca larga e fina com sorriso cruel, poncho longo preto aberto nos ombros para mostrar o volume do corpo, chapéu preto de aba larga com penas de corvo, botas altas e pesadas. Pose neutra em pé, braços um pouco afastados do corpo.
Esqueleto do Maquinista Caldeira (Fase 2): `Raiz`,`Quadril`,`Tronco`,`Cabeca`,`Braco_E/D`,`Antebraco_E/D`,`Perna_E/D`,`Canela_E/D`. Ação "Animation" (parado respirando, 33 quadros, laço). Tri máx. 6.000. Ossos com escala maior (ombros e antebraços grossos).
```

### Soldado-sombra (Exército de Sombras)
*Arquivo: `sombra_exercito` · Onde entra: ataque do chefão · Medidas: 1,0 m de altura*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Soldado-sombra (Exército de Sombras)
NOME DO ARQUIVO: sombra_exercito.blend
MEDIDAS: 1,0 m de altura
DESCRIÇÃO: Silhueta de sapo de poncho e chapéu feita de névoa escura: corpo em formas lisas escuras, olhos emissivos roxos, sem rosto, base em nuvem (sem pés).
Tri máx. 800.
```

### Corrente do Joaquim
*Arquivo: `corrente_joaquim` · Onde entra: toca 8 · Medidas: 1,2 x 0,1 x 0,1 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Corrente do Joaquim
NOME DO ARQUIVO: corrente_joaquim.blend
MEDIDAS: 1,2 x 0,1 x 0,1 m
DESCRIÇÃO: Corrente grossa com grilhão aberto, um pedaço de poncho marrom preso, elos de ferro.

```

### Dunkfield Jones (final secreto)
*Arquivo: `dunkfield_jones` · Onde entra: cena final · Medidas: 1,2 m de altura*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Dunkfield Jones (final secreto)
NOME DO ARQUIVO: dunkfield_jones.blend
MEDIDAS: 1,2 m de altura
DESCRIÇÃO: Sapo inventor alto e fino de casaca longa marrom empoeirada, óculos de latão na testa, colete com relógio de bolso, luvas, expressão curiosa e gentil. Pose neutra em pé.
Esqueleto do Maquinista Caldeira (Fase 2): `Raiz`,`Quadril`,`Tronco`,`Cabeca`,`Braco_E/D`,`Antebraco_E/D`,`Perna_E/D`,`Canela_E/D`. Ação "Animation" (parado respirando, 33 quadros, laço). Tri máx. 6.000.
```

---

## Ordem sugerida
1. Paredão e painel rupestre. 2. Ponte suspensa. 3. Núcleos, refletor, cano de pulso. 4. Máquina do Tempo. 5. Comandante Corvo, soldado-sombra, corrente. 6. Dunkfield Jones.

## Conferência antes de entregar
Sem chão/câmera/luz, frente para -Y, base em z=0, ação "Animation" ligada à armadura nos personagens, `TRIANGULOS=` dentro do limite.
