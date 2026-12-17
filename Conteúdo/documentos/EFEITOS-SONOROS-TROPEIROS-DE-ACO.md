# Tropeiros de Aço — lista dos efeitos sonoros para buscar na web

*09/12/2026. O jogo hoje **sintetiza** quase todo o som em tempo real
(`scripts/audio.gd`, classe `Ambience`) e **não tem** som nenhum em várias mecânicas e
chefões novos. Esta lista diz o que falta, o que hoje é sintetizado (e por isso soa
"de videogame"), e o que procurar na web.*

**Como usar:** baixe o efeito, ponha o arquivo em `Conteúdo\_tools\audio\baixados\` com o
**nome exato** da tabela (ex.: `passos_grama.wav`, `correnteza.mp3`) e rode
`python efeito_para_ogg.py` (de dentro de `Conteúdo\_tools\audio\`). O script corta no
comprimento indicado, converte para **OGG Vorbis mono, 22050 Hz** (a taxa que o
`Ambience.RATE` já usa) e grava em `Tropeiros de Aço\audio\efeitos\`. Ele também avisa
**quais dos 64 ainda faltam**. Depois é só ligar o arquivo no lugar do sintetizado.

## Onde procurar

| Site | Licença | Observação |
|---|---|---|
| **freesound.org** | CC0 / CC-BY (com credit) | O melhor para efeitos pontuais. Filtre por `license:Creative Commons 0` para não dar crédito. |
| **pixabay.com/sound-effects** | Pixabay (grátis, sem credit) | Menos, mas resolve o grosso do ambiente — o que falta de qualidade aqui é o ambiente mesmo. |
| **zapsplat.com** | grátis com credit | Tem bons sons de ferro, trem e animal. |
| **sonniss.com/gameaudiogdc** | grátis (bundle anual) | Qualidade alta, são **pacotes inteiros** — o "GDC Bundle" tem trilhas de ambiente gratuitas. |
| **opengameart.org** | varies | Tem efeitos de 8/16 bits, útil para o "faroeste". |

**Dica de busca:** escreva o termo **em inglês** e acrescente o que você quer: *"wet footstep
grass"*, *"steam locomotive chuff loop"*, *"ice cracking footsteps"*.

**Formato que o Godot prefere:** OGG Vorbis (o jogo já usa isso na trilha). **Mono**, porque
o som é posicional (`AudioStreamPlayer3D`) e estéreo gasta dobro no APK.

---

## A. Os sons que hoje são SINTETIZADOS (os que mais soam "de videogame")

Estão todos em `scripts/audio.gd`. O jogo chama `Ambience.make_X()` e o som é gerado por
código — dá para trocar por um arquivo gravado sem mudar o resto.

| # | Nome do arquivo | O que é | Onde é usado | Duração |
|---|---|---|---|---|
| A1 | `passos_grama.ogg` | Passos na grama / capim | `player.gd` — todo passo no capim | 0,2 s ×4 |
| A2 | `passos_terra.ogg` | Passos na terra batida / cascalho | `player.gd`; também os cascos da mula | 0,2 s ×4 |
| A3 | `passos_agua.ogg` | Passos na água rasa | `player.gd`; também o desafio "água" da Fase 5 | 0,35 s ×4 |
| A4 | `passos_gelo.ogg` | Passo no gelo, com o estalo da casca | o desafio da Fase 9 (hoje usa os **mesmos passos da terra**) | 0,3 s ×4 |
| A5 | `passos_telhado.ogg` | Passo em telhado de barro / zinco | **falta** — a Fase 8 é andar de telhado em telhado | 0,3 s ×4 |
| A6 | `fogueira.ogg` | Chiado e estalos de fogueira | todos os acampamentos (`make_crackle`) | loop de 4 s |
| A7 | `sino_madrinha.ogg` | Sino de metal da madrinha | o sino do rancho, o sino fora da hora | 0,9 s |
| A8 | `assobio_tropeiro.ogg` | Assobio do tropeiro chamando a mula | `caravan.gd`, `npc/mule.gd` | 0,8 s |
| A9 | `achado.ogg` | O "plim" de quando se acha um objeto | todo objeto de desafio | 1,1 s |
| A10 | `vento_capim.ogg` | Vento no capim, com chiado e assobio | o desafio "vento" das tocas | loop de 6 s |
| A11 | `grilo.ogg` | Grilo cantando | o desafio "grilo" das tocas | loop de 3 s |
| A12 | `passaro.ogg` | Pássaro cantando (a gralha-azul) | o desafio "passaro" das tocas | loop de 5 s |
| A13 | `engrenagem.ogg` | Engrenagem / tique-tique rápido | o desafio "engrenagem" da Fase 10 (hoje usa o **mesmo som do relógio**, A24) | 2 s |
| A14 | `fissura.ogg` | Fissura abrindo no chão | o desafio "fissura" da Fase 10 | 2 s |
| A15 | `maquina_pulso.ogg` | A máquina pulsando (o zumbido grave) | o desafio "pulso_maquina" da Fase 10 | loop de 2 s |
| A16 | `gralha.ogg` | Chamado da garça ("graaak") | `fauna.gd` — as garças da beira do lago | 0,6 s |
| A17 | `curucaca.ogg` | "cu-ru-ca-CÁ" da curucaca | `fauna.gd` — os bandos no campo | 1,9 s |
| A18 | `quero_quero.ogg` | "quéro-quéro" agudo | `fauna.gd` — os casais no capim | 1 s |
| A19 | `jararaca.ogg` | Chiado da jararaca + o rabo no capim seco | `perigos.gd` — o perigo da mata | 1,4 s |
| A20 | `marimbondo.ogg` | Zumbido grave de marimbondos | `perigos.gd` — o enxame | loop de 2 s |
| A21 | `esturro_onca.ogg` | O esturro da onça-pintada | `perigos.gd` — a onça na espreita | 2,5 s |
| A22 | `pancada.ogg` | O baque de quando o jogador se machuca | `main.gd` | 0,4 s |
| A23 | `assobio_corvo.ogg` | O assobio grave e descendente do Corvo | `main.gd` — o bando do Corvo | 1,9 s |
| A24 | `relogio.ogg` | O relógio acelerado (o tempo se espremendo) | o salto temporal; também a engrenagem | 3,2 s |
| A25 | `apito_trem.ogg` | Apito de trem a vapor | `locomotiva.gd`; o chefão Maquinista Caldeira | 1,9 s |
| A26 | `resfolegar.ogg` | O resfolegar da locomotiva (baforadas + tac-tac) | `locomotiva.gd` — o trem | loop de 1 s |
| A27 | `chuva.ogg` | Chuva forte, contínua | `chuva.gd` — as fases 2, 5 e 8. **Já há uma gravação no acervo** (`rain-6.mp3`, convertida e pronta) | loop de 5 s |
| A28 | `vapor.ogg` | Sopro de vapor | o chefe Maquinista Caldeira | 1,4 s |
| A29 | `zunido_rebenque.ogg` | O zunido do rebenque cortando o ar | `combate.gd` — o golpe do Chico | 0,2 s |
| A30 | `ferro.ogg` | Golpe no ferro (a mula blindada) | `combate.gd` | 0,4 s |
| A31 | `fita.ogg` | A fita da sela estourando | `combate.gd` — o ponto fraco | 0,3 s |
| A32 | `tronco.ogg` | A mula batendo num mourão | `combate.gd` | 0,5 s |
| A33 | `estronco.ogg` | O estrondo do Guardião de Pedra | `chefe_guardiao.gd` | 1,1 s |
| A34 | `aco.ogg` | O som do aço do Reflexo de Aço | `chefe_reflexo.gd` | 0,8 s |
| A35 | `medalha.ogg` | A fanfarra da medalha | `main.gd` — a vitória no desafio | 1,8 s |
| A36 | `sino_cristal.ogg` | O sino de cristal (o ar ficou leve) | `main.gd` — a Fase 4 | 1,6 s |
| A37 | `baque.ogg` | O baque fundo (o ar ficou pesado) | `main.gd` — a Fase 4 | 0,9 s |

## B. Os sons que NÃO EXISTEM (as mecânicas e chefões novos, sem som nenhum)

Estas são as lacunas de verdade: o jogo está **mudo** onde devia falar.

**Quatro já estão no acervo** — não precisa buscar na web, o conversor pega sozinho:
o **rio** (`river-1.mp3` → `correnteza.ogg`), a **cascata** (`cachoeira-1.mp3` →
`cascata.ogg`), a **chuva forte** (`rain-6.mp3` → `chuva.ogg`) e a **chuva fina**
(`rain_3.wav` → `moncao.ogg`). Os quatro são do **PacDV**, que pede crédito.
**Já convertidos** (estão em `Tropeiros de Aço/audio/efeitos/`), faltam só **ligar no jogo**.

| # | Nome do arquivo | O que é | Onde entra | Duração |
|---|---|---|---|---|
| B1 | `correnteza.ogg` | A água do Iapó correndo, forte | a Fase 5 (a corredeira que se atravessa nadando) | loop de 6 s |
| B2 | `moncao.ogg` | A chuva da monção, com o rio subindo | a Fase 5 — a enchente que bloqueia a travessia | loop de 8 s |
| B3 | `torrente.ogg` | A água batendo na pedra, na cheia | a Fase 5 | 2 s |
| B4 | `madeira_rio.ogg` | A madeira descendo a correnteza | a Fase 5 (as madeiras que somem na ponta) | 1 s |
| B5 | `fornalha.ogg` | A fornalha acesa, com o fogo e o sopro | **falta** — a Balsa de Ferro (o chefe da Fase 5) | loop de 4 s |
| B6 | `correntes.ogg` | Correntes arrastando no chão | **falta** — o Capataz Sombra (chefe da Fase 6) | 2 s |
| B7 | `chicote.ogg` | O chicote de correntes estalando | **falta** — o Capataz Sombra | 0,5 s |
| B8 | `corvo_aco.ogg` | O autômato voador: peças de metal e asas batendo | **falta** — o Corvo-de-Aço (chefe da Fase 7) | 1,5 s |
| B9 | `asa_metal.ogg` | Asas de metal batendo | **falta** — o Corvo-de-Aço | loop de 2 s |
| B10 | `tiro.ogg` | Tiro de pistola | **falta** — os Irmãos Gatilho (chefe da Fase 8, pistoleiros em sincronia!) | 0,3 s |
| B11 | `tiro_duplo.ogg` | Os **dois** tiros juntos, em sincronia | **falta** — os Irmãos Gatilho (é a assinatura deles) | 0,4 s |
| B12 | `sino_vila.ogg` | O sino da vila, Hour, Hour | **falta** — a Fase 8 (o desafio já tem `sino_fora_hora`, que hoje é o sino da madrinha) | 2 s |
| B13 | `lobo.ogg` | O uivo do Lobo da Cerração | **falta** — o chefe da Fase 9 | 3 s |
| B14 | `gelo_estalando.ogg` | O gelo estalando sob o pé | **falta** — a Fase 9 (o desafio de não escorregar) | 0,5 s |
| B15 | `neve_caindo.ogg` | Neve fina caindo | **falta** — a Fase 9 | loop de 6 s |
| B16 | `vento_gelado.ogg` | Vento gelado, com assobio | **falta** — a Fase 9 | loop de 8 s |
| B17 | `comando_corvo.ogg` | A voz (ou o assobio de comando) do Comandante Corvo | **falta** — o chefe da Fase 10 | 1,5 s |
| B18 | `espada.ogg` | A espada do Commander sendo sacada | **falta** — o chefe da Fase 10 | 1 s |
| B19 | `pedra_arenito.ogg` | Pedras de arenito se soltando ao trepar | **falta** — o desafio de escalar da Fase 7 | 1 s |
| B20 | `telhado_balançando.ogg` | Telhado de barro / zinco rangendo | **falta** — a Fase 8 (andar de telhado em telhado) | 1,5 s |
| B21 | `muro_taipa.ogg` | A taipa do muro (o som de quem constrói em taipa) | **falta** — a Fase 6 (os muros de Capão Alto) | 1 s |
| B22 | `cascata.ogg` | A cascata que sobe, na Fase 4 | **falta** — a Fase 4 (a cascata é o desafio da era). **Já convertida** do acervo (`cachoeira-1.mp3`) | loop de 8 s |
| B23 | `eco_cristal.ogg` | O eco do cristal da Fase 4 | **falta** — a Fase 4 | 2 s |
| B24 | `engrenagem_roda.ogg` | A roda de engrenagem girando (a máquina de Jones) | **falta** — a Dimensão dos Puzzles | loop de 4 s |
| B25 | `desmaio.ogg` | O tropeiro desmaiando / o corpo caindo | **falta** — o desmaio (a `_desmaio()` do `main.gd`) | 2 s |
| B26 | `morte.ogg` | A derrota (o tropeiro morre) | **falta** — não há som de derrota | 3 s |
| B27 | `tique_relogio.ogg` | O tique do relógio de Jones | **falta** — o relógio que o Joaquim deixa (o objeto do diário) | loop de 2 s |
| B28 | `relincho_mula.ogg` | Relincho da mula (a madrinha chama o Chico) | **falta** — `montaria.gd` (`_relinchar`): quando ele se afasta demais ou ela recusa um perigo. **O jogo já carrega o arquivo se ele estiver em `audio/efeitos/`** | 1,5 a 2 s |
| B29 | `mula_bufo.ogg` | Bufo / respiração curta da mula (o afago, o milho) | **falta** — `montaria.gd` (`afagar`), tecla [G] | 0,8 s |
| B30 | `mula_bebendo.ogg` | A mula bebendo água (goles e focinho na água) | **falta** — `montaria.gd`, quando ela vai beber no riacho | 3 a 4 s |

## C. As faixas de música que ainda faltam

Não são efeitos, mas faltam do mesmo jeito (o `--import` do Godot e o conversor da trilha
servem igual). Detalhe em `Tropeiros de Aço\audio\musica\LEIAME.md`.

| # | O que falta | Por quê | Tamanho |
|---|---|---|---|
| C1 | **Vinheta do salto temporal** | O salto dura segundos e hoje fica só o relógio sintetizado | ~8 s |
| C2 | **Vinheta do desmaio / derrota** | Não há nada curto e triste | ~5 s |
| C3 | **Faixa de inverno (Fase 9)** | Não há nada de frio no acervo — hoje a fase usa faixas de gruta | 2–3 min |
| C4 | **Faixa de trem (Fase 2)** | Nenhuma faixa tem cara de máquina pelo nome | 2–3 min |

---

## O que **não** precisa de efeito novo (já está bom)

- O **vento contínuo** do `Ambience` (o sopro que muda com o dia) — sintetizado, e funciona.
- O **relógio acelerado** do salto — sintetizado, e é um momento curto.
- Os **tons do enigma** (`enigma_pedras_correnteza.gd`) — sintetizados, e têm de ser
  *sintéticos* mesmo (o enigma é o jogador ouvir e repetir a sequência).

## Licença: o que já está no jogo hoje

As **39 faixas de música** que estão no jogo são do **ArtfulJasmine44** (o mesmo caso das
37 que já estavam): pedem crédito. O jogo hoje é particular ("Todos os direitos reservados"),
então isso não é problema nenhum — mas se um dia virar público, ou se sair da fase
"particular", o crédito é obrigatório.

**No acervo mas fora do jogo**: os 4 sons de ambiente do **PacDV Sound Effects**
(`cachoeira-1.mp3`, `river-1.mp3`, `rain_3.wav`, `rain-6.mp3`) — a **cascata da Fase 4**,
o **rio** e a **chuva** que já estão baixados e prontos, e que pedem crédito. Vale a pena
usá-los: são sons de verdade, e a cascata e a chuva da Fase 5 e da Fase 8 estão na
seção B (o que falta) justamente porque não havia nada gravado.

**Para o que vier da web:** pegue de preferência **CC0** (freesound tem o filtro
`license:Creative Commons 0`) ou, no mínimo, CC-BY, e anote a fonte e o autor de cada
arquivo — o jeito é deixar uma tabela como esta, na pasta `audio/efeitos/`, com uma coluna
a mais para a licença e o crédito.
