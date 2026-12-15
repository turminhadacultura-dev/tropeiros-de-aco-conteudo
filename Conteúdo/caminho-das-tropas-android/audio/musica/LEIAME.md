# A trilha sonora do jogo

As faixas que o jogo toca (`scripts/musica.gd`). São **OGG Vorbis** convertidas das MP3 de
`..\..\..\Conteúdo\musicas\` (09/12/2026), em 44100 Hz estéreo. A música da jornada agora
vem de um sorteio global sem relação com a fase ou o momento do dia. As faixas mudam em
intervalos aleatórios de 35 a 115 segundos, com fade cruzado de dois segundos. A tela inicial,
a fanfarra de vitória e os momentos de abertura/final mantêm suas faixas próprias.

`FAIXAS_JOGO` em `scripts/musica.gd` reúne os nomes convertidos e evita repetir a última faixa.
O jogo embaralha as versões existentes sem duplicatas encontradas no inventário. Os novos
arquivos ficam com prefixo `tropeiros_de_aco_` para conviver com os nomes legados.

**O nome do arquivo é o da música, e não o da fase.** A mesma faixa serve à jornada sem ser
copiada. `POR_FASE` preserva o mapeamento antigo para compatibilidade com os autotestes, mas
a trilha normal do jogo usa `FAIXAS_JOGO`.

Para adicionar uma faixa: cadastrar sua origem em `CONVERSOES` no conversor e seu nome OGG
em `FAIXAS_JOGO`, depois rodar `--import` (ou `Jogar.bat`).

O conversor está em `..\..\..\Conteúdo\_tools\audio\mp3_para_ogg.py` (Python: `soundfile`
decodifica, `libsndfile` grava o OGG — **escrevendo em pedaços**: gravar o arquivo de uma
vez derruba o libsndfile).

## Acervo embaralhado

As 39 faixas que já estavam no jogo continuam disponíveis, junto com as novas conversões
listadas como `tropeiros_de_aco_*.ogg`. Versões duplicadas detectadas pelo inventário não
entram novamente na lista aleatória. Cada faixa escolhida repete até a próxima troca aleatória.

## Os momentos (referência do sistema antigo)

| Momento | Quando |
|---|---|
| `titulo` | a tela de título |
| `abertura` | a folha de rota e a carta do Joaquim |
| `exploracao` | o jogo, de dia, andando |
| `pouso` | perto de um rancho de pouso (a 22 m) |
| `noite` | de noite (o ciclo do dia) |
| `chefe` | a luta do chefão |
| `perigo` | o vigia desconfiado, a onça na espreita, o enxame |
| `fenda` | a Dimensão dos Puzzles |
| `vitoria` | a fanfarra da vitória sobre o chefão (15 s) |
| `final` | o certificado / o fim do jogo |
| `silencio` | o salto temporal (o relógio e o apito ficam sozinhos) |

## As faixas

### Os momentos gerais (valem em qualquer fase)

| Arquivo | Momento | Faixa original |
|---|---|---|
| `titulo.ogg` | tela de título | Tropeiros de Aço - Extended escolhida |
| `abertura.ogg` | folha de rota e carta do Joaquim | Tropeiros de Aço - Tema de Abertura |
| `perigo.ogg` | vigia desconfiado, enxame, onça | Tropeiros de Aço - Fuga das Sombras |
| `vitoria.ogg` | vitória sobre o chefão | Tropeiros de Aço - Vitória dos Tropeiros |
| `final.ogg` | certificado / final | Os Tropeiros de Aço |
| `fenda.ogg` | Dimensão dos Puzzles | Tropeiros de Aço - Enigmas de Pedra |

### Fase 1 — Caminho de Viamão (1771, a era dos tropeiros)

| Momento | Arquivo | Faixa original |
|---|---|---|
| exploração | `trilha_exploracao_2.ogg` | via mao/Trilha dos Tropeiros (Exploração) (1) |
| exploração | `estrada_estelar.ogg` | via mao/Tropeiros de Aço - Estrada Estelar |
| pouso | `taverna_tropeiro.ogg` | Tropeiros de Aço - Taverna do Tropeiro |
| noite | `noite_lanternas.ogg` | Tropeiros de Aço - Noite das Lanternas |
| chefe (Zé Espora) | `duelo_fronteira.ogg` | Tropeiros de Aço - Duelo na Fronteira |

### Fase 2 — Caminho dos Trilhos (1901, a era do ferro)

| Momento | Arquivo | Faixa original |
|---|---|---|
| exploração | `cidade_encantada.ogg` | trilhos/Tropeiros de Aço - Cidade Encantada |
| exploração | `heavy_metal.ogg` | Tropeiros de Aço (Heavy Metal Fusion) |
| pouso | `marcha_tropeiros.ogg` | Tropeiros de Aço - Marcha dos Tropeiros |
| noite | `fronteira_sombria.ogg` | Tropeiros de Aço - Fronteira Sombria |
| chefe (Maquinista Caldeira) | `furia_de_aco.ogg` | Tropeiros de Aço - Fúria de Aço |

### Fase 3 — Caminho de Peabiru (1701, o passado ancestral)

| Momento | Arquivo | Faixa original |
|---|---|---|
| exploração | `ruinas_mata.ogg` | Tropeiros de Aço - Ruínas na Mata |
| exploração | `selva_misteriosa.ogg` | Tropeiros de Aço - Selva Misteriosa |
| noite | `selva_noturna.ogg` | Tropeiros de Aço - Selva Noturna |
| chefe (Guardião de Pedra) | `despertar_colosso.ogg` | Tropeiros de Aço - O Despertar do Colosso |

### Fase 4 — Furnas do Espelho (1884, a dimensão do reflexo)

| Momento | Arquivo | Faixa original |
|---|---|---|
| exploração | `travessia_picos.ogg` | furnas/Tropeiros de Aço - Travessia dos Picos |
| exploração | `torres_cristal.ogg` | Tropeiros de Aço - Torres de Cristal |
| noite | `camara_profunda.ogg` | Tropeiros de Aço - Câmara Profunda |
| chefe (O Reflexo de Aço) | `dark_ominous.ogg` | Tropeiros de Aço (Dark & Ominous) |

### Fase 5 — Corredeiras do Rio Iapó (1935, o rio na cheia)

| Momento | Arquivo | Faixa original |
|---|---|---|
| exploração | `cume_estelar.ogg` | Tropeiros de Aço - Cume Estelar |
| exploração | `tema_principal.ogg` | Tropeiros de Aço (Tema Principal) |
| pouso | `sanfona.ogg` | Tropeiros de Aço - Subtle Sanfona Mix |
| noite | `camara_profunda_1.ogg` | Tropeiros de Aço - Câmara Profunda (1) |
| chefe (A Balsa de Ferro) | `golpe_final.ogg` | Tropeiros de Aço - Golpe Final |

### Fase 6 — Muros de Capão Alto (1760, a fazenda e o muro)

| Momento | Arquivo | Faixa original |
|---|---|---|
| exploração | `tuneis_esquecidos.ogg` | Tropeiros de Aço - Túneis Esquecidos |
| exploração | `masmorra_subterranea.ogg` | Tropeiros de Aço - Masmorra Subterrânea |
| pouso | `taverna_tropeiro.ogg` | Tropeiros de Aço - Taverna do Tropeiro |
| noite | `noite_lanternas.ogg` | Tropeiros de Aço - Noite das Lanternas |
| chefe (Capataz Sombra) | `furia_de_aco.ogg` | Tropeiros de Aço - Fúria de Aço |

### Fase 7 — Arenitos de Vila Velha (1820, o faroeste do vento)

| Momento | Arquivo | Faixa original |
|---|---|---|
| exploração | `vento_cortante.ogg` | Tropeiros de Aço - Vento Cortante |
| exploração | `trilha_exploracao.ogg` | Trilha dos Tropeiros (Exploração) |
| pouso | `tema_abertura_1.ogg` | Tropeiros de Aço - Tema de Abertura (1) |
| noite | `selva_noturna.ogg` | Tropeiros de Aço - Selva Noturna |
| chefe (Corvo-de-Aço) | `heavy_metal.ogg` | Tropeiros de Aço (Heavy Metal Fusion) |

### Fase 8 — Noite na Vila Nova de Castro (1899, a vila e os telhados)

| Momento | Arquivo | Faixa original |
|---|---|---|
| exploração | `mercado_feiticeiros.ogg` | via mao/Tropeiros de Aço - Mercado dos Feiticeiros |
| exploração | `extended_outro.ogg` | Tropeiros de Aço - Extended Outro |
| pouso | `tema_principal.ogg` | Tropeiros de Aço (Tema Principal) |
| noite | `cidade_encantada.ogg` | trilhos/Tropeiros de Aço - Cidade Encantada |
| chefe (Irmãos Gatilho) | `duelo_fronteira.ogg` | Tropeiros de Aço - Duelo na Fronteira |

### Fase 9 — Bosque da Geada Negra (1953, o inverno dos Campos Gerais)

| Momento | Arquivo | Faixa original |
|---|---|---|
| exploração | `camara_profunda_1.ogg` | Tropeiros de Aço - Câmara Profunda (1) |
| exploração | `tuneis_esquecidos.ogg` | Tropeiros de Aço - Túneis Esquecidos |
| pouso | `extended.ogg` | Tropeiros de Aço - Extended |
| noite | `camara_profunda.ogg` | Tropeiros de Aço - Câmara Profunda |
| chefe (O Lobo da Cerração) | `despertar_colosso.ogg` | Tropeiros de Aço - O Despertar do Colosso |

### Fase 10 — Paredões do Cânion Guartelá (1871, o clímax)

| Momento | Arquivo | Faixa original |
|---|---|---|
| exploração | `cume_estelar.ogg` | Tropeiros de Aço - Cume Estelar |
| exploração | `extended_outro.ogg` | Tropeiros de Aço - Extended Outro |
| pouso | `marcha_tropeiros.ogg` | Tropeiros de Aço - Marcha dos Tropeiros |
| noite | `tuneis_esquecidos.ogg` | Tropeiros de Aço - Túneis Esquecidos |
| chefe (Comandante Corvo) | `ultimo_confronto.ogg` | Tropeiros de Aço - O Último Confronto |

## Faixa reservada

| Arquivo | Faixa original | Para quê |
|---|---|---|
| `emboscada_selva.ogg` | puzzle/Tropeiros de Aço - Emboscada na Selva | A mais percussiva de todas: fica guardada para o **desafio na toca com tempo** (as tocas que correm contra o relógio), que ainda não tem faixa própria |

## O que ainda falta (a lista de compras)

- **O salto temporal** — dura segundos, e todas as faixas têm 2:30 ou mais. Hoje fica só o
  som sintetizado (o relógio acelerado e o apito). Se quiser uma faixa, precisa de uma
  vinheta de uns 8 s.
- **O desmaio / a derrota** — não há nada curto e triste. Precisa de uma vinheta.
- **A Fase 9 (inverno, gelo)** — não há nenhuma faixa de frio no acervo: a fase usa
  faixas de gruta e de túnel, que são escuras e lentas, e é o mais perto que há.
- **A Fase 2 (ferro e vapor)** — nenhuma faixa tem cara de trem pelo nome; a
  *Cidade Encantada* é a única da pasta `trilhos`.
- **Chefões** — são 10 lutas e há 8 faixas de combate distintas no acervo
  (*Duelo na Fronteira*, *Fúria de Aço*, *O Despertar do Colosso*, *Dark & Ominous*,
  *Golpe Final*, *Heavy Metal Fusion*, *O Último Confronto* e *Emboscada na Selva*):
  algumas se repetem de propósito, outras estão guardadas.
