# Tropeiros de Aço — levantamento das músicas e proposta de trilha

*08/12/2026. É só uma proposta: nada foi ligado no código. Quem escolhe é o usuário.*

## Como foi medido

- **Duração e BPM** medidos no próprio áudio (Python: decodificação do MP3 + autocorrelação
  dos ataques). O BPM de faixa sem batida marcada é incerto e vem com **(?)**; em algumas
  pode ser o dobro ou a metade.
- **O clima** vem do **título** e de três medidas: *brilho* (escuro/claro, pelo centro do
  espectro), *percussão* (quanto ataque de batida) e *dinâmica* (se a faixa cresce e cai ou
  fica no mesmo volume). **Eu não escuto as faixas**: o clima é uma leitura, não uma audição.
  Vale ouvir antes de fechar, sobretudo para saber **se a faixa tem voz cantada** (a medida
  não mostra isso, e voz atrapalha na exploração e nos diálogos).
- Todas as faixas de música têm nas etiquetas o artista **ArtfulJasmine44**, com data de
  07/12/2026.

## O que o git mostra como apagado

**Nada se perdeu.** As 6 faixas que o git mostra como apagadas de `musicas/` foram **movidas
para as subpastas**, com o mesmo áudio:

| Antes (solta) | Agora |
|---|---|
| Travessia dos Picos | `furnas/` |
| Emboscada na Selva | `puzzle/` |
| Cidade Encantada | `trilhos/` |
| Trilha dos Tropeiros (Exploração) (1), Estrada Estelar, Mercado dos Feiticeiros | `via mao/` |

As subpastas ainda não estão no git (`??`). Quando o usuário commitar o workspace, o git
vai ver isso como a mudança de lugar que de fato foi.

**Cópias repetidas** (mesmo áudio, nome diferente): *Torres de Cristal* e *Torres de Cristal (1)*;
*Túneis Esquecidos* e *Túneis Esquecidos (1)*; *Trilha dos Tropeiros (Exploração) (2)* e
`via mao/Trilha dos Tropeiros (Exploração) (1)`; *Os Tropeiros de Aço* `.mp3` e `.wav`.
Já *Câmara Profunda (1)* e *Tema de Abertura (1)* são **outra versão** (duração diferente).

Na pasta também está um instalador, `Nexus-Desktop-Windows-Setup.exe` (270 MB), que não é
música.

## 1. O levantamento (37 faixas de música diferentes + 4 sons de ambiente)

### O tema do jogo e as variações dele (todas a ~110 BPM: a mesma melodia em roupas diferentes)

| Faixa | Duração | BPM | Clima (leitura) |
|---|---|---|---|
| Tropeiros de Aço (Tema Principal) | 2:57 | 110 | O tema. Volume estável, fim em fade. |
| Tropeiros de Aço - **Extended escolhida** | 4:08 | 110 | O tema longo. Começa bem baixo (entrada lenta) e termina alto. O nome diz "escolhida". |
| Tropeiros de Aço - Extended | 4:42 | 107 | Outra versão longa; tem um vale no meio e cresce até o fim. |
| Tropeiros de Aço - Extended Outro | 2:52 | 110 | O tema com final: **termina alto, sem fade** (parece cortado). |
| Tropeiros de Aço - Tema de Abertura | 2:40 | 110 | O tema com entrada lenta; dois vales no meio. |
| Tropeiros de Aço - Tema de Abertura (1) | 2:44 | 107 | Outra versão, mais clara, entra direto. |
| Tropeiros de Aço - Marcha dos Tropeiros | 2:59 | 110 | Marcha: o tema andando. |
| Tropeiros de Aço - Subtle Sanfona Mix | 3:03 | 110 | O tema com sanfona, suave; **termina alto** (cortado?). |
| Tropeiros de Aço (16-Bit Retro Mix) | 2:55 | 110 | O tema em chiptune; muito constante, batida firme. |
| Tropeiros de Aço (Heavy Metal Fusion) | 2:57 | 110 | O tema em metal. |
| Tropeiros de Aço (Dark & Ominous) | 2:57 | 110 | O tema sombrio, ameaçador. |
| Tropeiros de Aço - Vitória dos Tropeiros | 2:24 | 110 | O tema triunfante; volume alto do começo ao fim. |
| Os Tropeiros de Aço (mp3 = wav) | 2:34 | 124 | Mais rápida que o tema; pelo nome, parece **a canção** do jogo (pode ter voz). |

### Exploração e lugares

| Faixa | Duração | BPM | Clima (leitura) |
|---|---|---|---|
| Trilha dos Tropeiros (Exploração) | 2:42 | 96 | Caminhada, escura e calma (pouca batida). |
| Trilha dos Tropeiros (Exploração) (2) | 2:58 | 95 | Outra versão; muito dinâmica (sobe e desce, começa quase em silêncio). |
| Estrada Estelar | 3:00 | 95 | Caminhada média, cresce aos poucos. |
| Mercado dos Feiticeiros | 2:42 | 117 | Agitada e constante, muita batida; a mais "movimentada" da Fase 1. |
| Taverna do Tropeiro | 2:34 | 100 | Pouso, roda de conversa (pelo nome). |
| Cidade Encantada | 2:59 | 100 | Misteriosa, média, cresce e cai. |
| Travessia dos Picos | 2:39 | 92 | Caminhada firme, volume estável. |
| Ruínas na Mata | 2:44 | 109 (?) | Mata, mistério, entra devagar. |
| Selva Misteriosa | 2:54 | 104 | Mata, mistério; termina em silêncio total. |
| Cume Estelar | 2:53 | 136 | Épica, com um vale no meio e clímax no fim (subida de montanha). |
| Vento Cortante | 2:28 | 80 | A mais **clara/áspera** de todas (vento), batida marcada. |
| Torres de Cristal | 2:32 | 117 (?) | Ambiente, quase sem batida, cristalina. |

### Sombra, noite e subterrâneo

| Faixa | Duração | BPM | Clima (leitura) |
|---|---|---|---|
| Selva Noturna | 2:53 | ~81 (?) | A **mais escura** de todas e a com menos batida: noite pura. |
| Noite das Lanternas | 2:32 | 79 | Noite calma, escura, lenta. |
| Câmara Profunda | 2:39 | 85 | Escura, estável, gruta. |
| Câmara Profunda (1) | 2:53 | 84 | Outra versão, mais dinâmica. |
| Túneis Esquecidos | 2:44 | 76 | Muito escura e lenta, com silêncios (a mais dinâmica). |
| Masmorra Subterrânea | 3:00 | 90 | Escura, baixa, batida regular. |
| Fronteira Sombria | 2:53 | 89 | Tensa, baixa. |
| Enigmas de Pedra | 2:36 | 104 | Mistério com batida leve: pensar. |

### Ação e combate

| Faixa | Duração | BPM | Clima (leitura) |
|---|---|---|---|
| Emboscada na Selva | 2:58 | 136 | **A mais percussiva de todas.** Rápida, tambores. |
| O Último Confronto | 3:00 | 151 | Rápida, batida forte do começo ao fim: luta final. |
| Duelo na Fronteira | 2:39 | 151 | Rápida, galope, volume constante: duelo. |
| Fúria de Aço | 3:01 | 80 (ou 160) | Pesada e muito clara (metal); BPM ambíguo. |
| Fuga das Sombras | 2:41 | 129 | Rápida e constante: perseguição. |
| O Despertar do Colosso | 2:51 | 93 | Pesada, grande, crescente: monstro gigante. |
| Golpe Final | 2:53 | 100 | Pesada, firme, média. |

### Sons de ambiente (não são música; do PacDV Sound Effects)

| Arquivo | Duração | O quê |
|---|---|---|
| `cachoeira-1.mp3` | 0:30 | Queda d'água, contínua (serve de laço). |
| `river-1.mp3` | 1:00 | Rio, contínuo. |
| `rain_3.wav` | 0:30 | Chuva forte, contínua. |
| `rain-6.mp3` | 1:10 | Chuva fraca (muito baixa: −40 dB). |

## 2. As situações do jogo

As fases jogáveis, pela ordem do `data/fases.json`: **1 Caminho de Viamão** (1771),
**2 Caminho dos Trilhos** (1901, chuva, steampunk), **3 Caminho de Peabiru** (1701, mata,
neblina, ruínas) e **4 Furnas do Espelho** (dimensão invertida, cristais violeta, gravidade
que oscila, cascata que sobe; o chefão ainda falta). As fases 5–10 ainda não existem.

As situações que pedem música (ou silêncio) numa fase: **tela de título → abertura (folha de
rota e carta) → exploração de dia → pouso / acampamento → noite → desafio na toca → perigo
(vigia, onça, salteador, marimbondos) → fenda e Dimensão dos Puzzles → chefão → vitória →
pista final e salto temporal**; e fora da fase: **desmaio** e **final**.

Hoje o jogo **não toca música nenhuma**: o `scripts/audio.gd` só sintetiza vento, grilos,
pássaros e efeitos (sino, apito, relógio acelerado do salto, fanfarra, esturro da onça).

## 3. A proposta

### Fora das fases

| Momento | Proposta | Por quê |
|---|---|---|
| Tela de título | **Extended escolhida** | O usuário já marcou como "escolhida"; entra baixo, o que combina com a tela parada. |
| Abertura (folha de rota, carta do Joaquim) | **Tema de Abertura** | O nome; tem entrada lenta para a leitura. |
| Vitória sobre um chefão (todas as fases) | **Vitória dos Tropeiros** (os primeiros ~15 s) | O tema triunfante; usar só o começo, como fanfarra. |
| Perigo / perseguição (todas as fases) | **Fuga das Sombras** | Rápida e constante; o nome é a situação. |
| Final do jogo / créditos | **Os Tropeiros de Aço** (a canção) ou **Extended Outro** | A canção fecha o jogo; o Outro tem final. |

### Por fase

| Momento | Fase 1 — Viamão | Fase 2 — Trilhos | Fase 3 — Peabiru | Fase 4 — Furnas |
|---|---|---|---|---|
| **Exploração (dia)** | **Trilha dos Tropeiros (Exploração)** + **Estrada Estelar** (pasta `via mao`) | **Cidade Encantada** (pasta `trilhos`) + **Heavy Metal Fusion** ("agora é ferro que canta") | **Ruínas na Mata** + **Selva Misteriosa** | **Travessia dos Picos** (pasta `furnas`) + **Torres de Cristal** |
| **Pouso / acampamento** | **Taverna do Tropeiro** ou **Subtle Sanfona Mix** | (a estação) **Marcha dos Tropeiros** | — (silêncio + ambiente) | — |
| **Noite** | **Noite das Lanternas** | **Fronteira Sombria** + `rain_3` | **Selva Noturna** | **Câmara Profunda** |
| **Desafio da era** | — | (o trem) **16-Bit Retro Mix**? | (achar objetos) a música da exploração | (a cascata) a da exploração + `cachoeira-1` |
| **Fenda / Dimensão dos Puzzles** | **Enigmas de Pedra** | (não tem fenda) | **Enigmas de Pedra** | (não tem fenda) |
| **Chefão** | Zé Espora: **Duelo na Fronteira** (galope) | Maquinista Caldeira: **Fúria de Aço** (metal) | Guardião de Pedra: **O Despertar do Colosso** | O Reflexo de Aço: **Dark & Ominous** (o tema do Chico, sombrio — é a cópia dele) |

**Sobre a pasta `puzzle/` (Emboscada na Selva):** pela medida, é a faixa **mais rápida e
percussiva** de todas, mais de ação do que de pensar. Ela serve bem para os **desafios das
tocas que correm contra o tempo** (e foi o que eu pus em "desafio" abaixo); para o enigma
calmo da **fenda**, a proposta é **Enigmas de Pedra**. Se a ideia do usuário era outra, vale
ouvir as duas lado a lado.

| Momento | Todas as fases |
|---|---|
| Desafio na toca (com tempo) | **Emboscada na Selva** (pasta `puzzle`) |
| Desafio na toca (sem tempo) | segue a música da exploração, mais baixa |

### Para as fases que ainda não existem (5–10)

| Fase | Exploração | Chefão |
|---|---|---|
| 5 — Corredeiras do Iapó (cheia, relâmpagos) | **Cume Estelar** + `river-1` / `rain-6` | A Balsa de Ferro: **Golpe Final** |
| 6 — Muros de Capão Alto (furtividade, madrugada, lampiões) | **Túneis Esquecidos** / **Masmorra Subterrânea** | Capataz Sombra: **Fronteira Sombria**? |
| 7 — Arenitos de Vila Velha (vento forte, weird west) | **Vento Cortante** | Corvo-de-Aço: **Heavy Metal Fusion** |
| 8 — Noite na Vila Nova de Castro (sinos, telhados) | **Noite das Lanternas** / **Taverna do Tropeiro** | Irmãos Gatilho: **Duelo na Fronteira** |
| 9 — Bosque da Geada Negra (gelo, cerração) | **(falta)** | O Lobo da Cerração: **(falta)** |
| 10 — Cânion Guartelá (clímax) | **Cume Estelar** | Comandante Corvo: **O Último Confronto** |

## 4. Lacunas e decisões para o usuário

**Faltam faixas:**
1. **O salto temporal** — dura segundos, e todas as faixas têm 2:30 ou mais. Ou fica só o
   som sintetizado que já existe (relógio acelerado + apito), ou se corta um trecho curto
   (o clímax do **Cume Estelar** é o candidato), ou se gera uma vinheta de ~8 s.
2. **O desmaio / derrota** — não há nada curto e triste. Pede uma vinheta.
3. **A Fase 2 (ferro e vapor)** — nenhuma faixa tem cara de trem ou de máquina pelo nome; a
   *Cidade Encantada* é a única da pasta `trilhos`. O *Heavy Metal Fusion* e o *16-Bit* são
   o tema, e não a era.
4. **A Fase 9 (inverno, gelo)** — não há nada de frio. Pede 2 faixas (exploração e o Lobo).
5. **Chefões** — há 7 faixas de combate para 10 chefões; algumas vão se repetir ou faltam 3.

**Conflitos (a mesma faixa serve em dois lugares):**
- **Duelo na Fronteira**: Zé Espora (Fase 1) ou os Irmãos Gatilho (Fase 8, que é literalmente
  um duelo)?
- **Noite das Lanternas**: a noite da Fase 1 ou a Fase 6/8 (lampiões, a vila de noite)?

**Antes de ligar no jogo:**
- **Quase todas terminam em fade** (de −30 a −60 dB no último trecho) e começam com uma
  entrada: são canções, e não laços. Para a exploração tocar sem parar é preciso **marcar o
  ponto de laço** (ou trocar de faixa com cross-fade ao fim de cada uma). *Extended Outro* e
  *Subtle Sanfona Mix* terminam **alto**, como se tivessem sido cortadas.
- **Voz cantada**: ouvir, principalmente *Os Tropeiros de Aço*.
- **Tamanho**: são ~190 MB em MP3/WAV. No jogo (e no APK) vale converter para OGG e levar
  só as escolhidas.
- **Licença**: se o jogo for publicado ou vendido, conferir os termos do serviço que gerou as
  faixas (o artista nas etiquetas é *ArtfulJasmine44*) e os do **PacDV** para os 4 sons de
  ambiente (pedem crédito).
- **A música e o som sintetizado**: o vento, os grilos e os bichos continuam; a música entra
  por baixo, mais baixa, e some (ou baixa) quando chega um perigo ou um diálogo.
