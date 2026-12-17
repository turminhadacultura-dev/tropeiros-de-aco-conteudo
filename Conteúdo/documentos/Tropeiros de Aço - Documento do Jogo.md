# Tropeiros de Aço — Documento do Jogo

*Especificação do jogo. Versão de 6 de dezembro de 2026.*

Este documento é o **guia de construção** do jogo: o que ele é, o que já está pronto,
o que falta e em que ordem fazer. O código segue este documento; quando o código e o
documento discordarem, o documento ganha (e a gente arruma o código).

**Documentos irmãos:**
- `Caminho das Tropas - Documento do Jogo.md` — a versão anterior do jogo (o que está
  construído hoje, em detalhe). Serve de referência técnica do que já funciona.
- `Caminho das Tropas - Analise Critica de Game Design.md` — a lista de problemas e
  melhorias apontadas na análise. Boa parte já foi resolvida; o resto está absorvida
  aqui, na seção *Reservas* e no *Plano*.
- `roteiro_tropeiros_de_aço.md` — o roteiro original do usuário. Este documento é a
  versão dele transformada em especificação (mesma história, com o que já existe
  encaixado e o que falta marcado).

---

## 1. Ficha do jogo

| | |
|---|---|
| **Nome** | Tropeiros de Aço |
| **Gênero** | Aventura e exploração em primeira pessoa, com mistério, viagem no tempo e puzzles |
| **Público** | Jovens e adolescentes (12+) |
| **Contexto** | Os Campos Gerais do Paraná, do Pré-colonial ao século XX — e outras eras e dimensões |
| **Plataformas** | Windows (PC) e Android (celular) |
| **Motor** | Godot 4.7 (GDScript + shaders), quase tudo gerado por código |
| **Duração de um dia no jogo** | 40 minutos reais (1 hora do jogo = 100 segundos) |
| **Ilustrações** | 10 pinturas da viagem dos tropeiros (Turminha da Cultura), hoje usadas nas 10 páginas de todas as fases. **Cada fase terá as suas próprias imagens** (10 por fase) — feito depois, na Etapa 22 |

**Resumo em uma frase:** o Bando do Corvo sequestra o velho tropeiro Joaquim e usa a
**Máquina do Tempo de Dunkfield Jones** para reescrever a linha do tempo; Chico Léguas
segue os rastros do mestre fase após fase, atravessando dez épocas até a luta final no
Cânion Guartelá.

**Diferença em relação ao jogo anterior:** o jogo deixou de ser "uma jornada em 1871" e
virou "uma jornada por dez épochas". O motor procedural que já existe — o mesmo que
gera o vale do Iapó — passa a gerar **um mundo por fase**, cada um com a sua semente,
a sua paleta e o seu clima.

---

## 2. A mudança de DNA (o que muda e o que fica)

O jogo anterior é a **Fase 1** do novo ("Caminho de Viamão — Era dos Tropeiros"). Nada
do que foi construído é jogado fora. A tabela abaixo é o mapa da herança:

| O que já existe | Onde vive no jogo novo |
|---|---|
| O vale de 2,5 km, a estrada, o vau do Iapó, os 4 pousos | **Fase 1** (o mundo atual, íntegro) |
| As 10 tocas do bando e os 10 desafios | **Em todas as fases**: cada fase tem as suas 10 tocas e os seus 10 desafios ao longo da trilha de 2,5 km |
| A carta do Joaquim e as 10 páginas do diário | A **trilha de pistas** que atravessa as fases |
| As 10 pinturas | A **ilustração de cada página** do diário (por enquanto em todas as fases; cada fase ganha as suas imagens na Etapa 22) |
| Os bichos, a onça, os vigias, os salteadores | Os **habitantes de cada fase** (a onça vira fera de uma fase; os vigias, guarda do Corvo) |
| A mula, as tropas do Seu Bento e da Dona Firmina, a cheia do Iapó | As **três Eras dos Tropeiros** (fases 1, 5 e 6) |
| O corvo de sabiá, a curucaca, o quero-quero, a jararaca, o marimbondo | O **caderno de campo**, que agora acompanha o jogador entre as eras |
| A resolução do Joaquim amarrado e a escolta | A **Fase 1** termina com o resgate de Joaquim — o que dá à Fase 2 o motivo de ela existir |

**O que é novo:**

1. **O protagonista com nome:** Chico Léguas.
2. **O motor de saltos:** a Máquina do Tempo de Dunkfield Jones.
3. **Dez mundos:** cada fase é uma época/dimensão diferente.
4. **Chefões:** um por fase.
5. **Fendas ocultas:** 5 fases escondem uma fenda que leva à Dimensão dos Puzzles.
6. **Final secreto** e Modo Novo Jogo+.

---

## 3. O elenco

### 3.1 Chico Léguas (o jogador)

**Rastreador incansável dos Tropeiros de Aço.** Conhece cada pedra e atalho dos Campos
Gerais, mas precisa levar esse faro para eras e dimensões onde nunca pisou. É o que o
jogador é: **nunca vemos o rosto dele**. O jogo nunca mostra o jogador de frente.

- Fala pouco, mas fala: as **frases de reação** são o único "diálogo" do jogador, e
  mudam conforme a fase e o progresso.
- Carrega o **caderno de tropeiro** (onde ficam as pistas, as páginas e as pains).

### 3.2 Velho Joaquim (o alvo)

Mestre tropeiro, o melhor conhecedor das rotas secretas dos Campos Gerais. Cativo do
Bando do Corvo, usa a astúcia para deixar marcas, objetos e recados escondidos pelo
caminho — é a **voz de toda a história**, pela carta e pelas páginas do diário.

- **O que já está pronto:** a carta, as 10 páginas, os sinais de propósito (a fita na
  cuia, o recado riscado no marco), a mentira ao Corvo ("Jaguariaíva") que protege as
  tropas, e a cena do resgate.
- **O que é novo:** no final secreto, revela que escondeu a máquina de Dunkfield Jones
  anos antes — é ele quem faz a ponte entre a aventura de tropeiro e a de viagem no tempo.

### 3.3 Bando do Corvo (os antagonistas)

Cruéis e ambiciosos. Pegaram a máquina e estão rasgando a linha do tempo para executar
um plano que o jogo não revela logo. Joaquim é a chave: só ele decifra as rotas de
energia dos Campos Gerais.

- **O Corvo (chefe do bando)**, de poncho preto: o motivo de tudo. No jogo atual ele é
  a sombra que está sempre um passo à frente. Na Fase 10, ele é o **Comandante Corvo**,
  de pé ao lado da máquina.
- **O moço do bando**: o mais novo, que olha Joaquim com pena. Continua sendo uma
  semente: pode ser o aliado do final secreto.
- **Os homens do Corvo**: vigias e salteadores (já prontos) viram **guardas de cada
  fase**, com a mesma lógica de cone de visão e barulho.

### 3.4 Dunkfield Jones (o dono da máquina)

Só aparece no final secreto: um homem alto, de sobretudo empoeirado, óculos de latão e
um relógio de bolso no colete. A máquina é **dele** — caiu na região num teste de salto e
foi Joachim que a escondeu para que não caísse em mãos erradas.

### 3.5 Quem fica do jogo antigo

**Os tropeiros** (Seu Bento, Dona Firmina, a madrinha, as rodas de espera na cheia) e
**os bichos** (garça, curucaca, quero-quero, jararaca, marimbondo, onça-pintada)
continuam — mas em **três fases de época dos tropeiros** diferentes. É a mesma classe
de código, comendo parâmetros de fase.

---

## 4. As dez fases

Cada fase tem: cenário, época, clima, o que é preciso fazer, a pista de Joaquim, o
chefão e (em 5 delas) uma fenda oculta.

**O tamanho de uma fase (decisão do usuário, 07/12/2026):** cada fase é um mundo inteiro
de **2,5 km**, com a sua trilha e as suas **10 tocas, uma com um desafio cada**. O
jogador percorre a trilha toda vencendo os 10 desafios; ao vencer os 10, chega ao fim da
fase e salta para a próxima, onde recomeça com **mais 10 desafios** em outros 2,5 km.
São 10 fases × 10 desafios = **100 desafios** no jogo inteiro. Uma toca **não** é uma
fase: é um dos 10 passos de uma fase.

| # | Cenário | Época / Dimensão | Clima & desafio | Pista de Joaquim | Chefão |
|---|---|---|---|---|---|
| 1 | **Caminho de Viamão** | Era dos tropeiros (XVIII–XIX) | Poeira vermelha, pousos, estradas de terra, emboscadas | Ferradura marcada a ferro + bilhete rabiscado | Zé Espora (batedor montado em mula blindada) |
| 2 | **Caminho dos Trilhos** | Era ferroviária / steampunk (virada do XX) | Vapor, ferro, pontes metálicas, locomotivas, sucata a vapor | Relógio de bolso quebrado, parado na hora do próximo salto | Maquinista Caldeira (engenheiro rebelde) |
| 3 | **Caminho de Peabiru** | Passado ancestral (pré-colonial) | Mata fechada, trilhas de grama baixa, neblina densa, ruínas antigas | Lenço rasgado num galho de araucária | Guardião de Pedra do Peabiru (golem) |
| 4 | **Furnas do Espelho** | Dimensão alternativa (reflexo invertido) | Gravidade oscila, cachoeiras sobem, cristais refletem ecos | Cantil de metal amassado flutuando | O Reflexo de Aço (cópia sombria de Chico) |
| 5 | **Corredeiras do Rio Iapó** | Retorno / convergência fluvial | Águas revoltas, pedras escorregadias, relâmpagos temporais | Berrante de Joaquim | A Balsa de Ferro (embarcação armada) |
| 6 | **Muros de Capão Alto** | Era das grandes fazendas (XVIII) | Taipa de pilão, mangueiras de pedra, lampiões a querosene, madrugada | Estribo de ferro marcado com o sinal da tropa | Capataz Sombra (tenente com chicote de correntes) |
| 7 | **Arenitos de Vila Velha** | Passado geológico / weird west | Formações rochosas gigantes, céu alaranjado, vento forte | Croqui a carvão na base de um arenito | Corvo-de-Aço (autômato voador) |
| 8 | **Noite na Vila Nova de Castro** | Virada do XIX para XX | Paralelepípedo, casarões, neblina de várzea, sinos fora de hora | Folha de jornal antigo com letras circuladas | Os Irmãos Gatilho (pistoleiros em sincronia) |
| 9 | **Bosque da Geada Negra** | Inverno dos Campos Gerais (anomalia) | Araucárias com gelo, chão escorregadio, pinhas caindo, cerração | Poncho de lã rasgado em galhos altos | O Lobo da Cerração (fera corrompida) |
| 10 | **Paredões do Cânion Guartelá** | Clímax — convergência de eras | Cânion rasgado por raios temporais, pinturas rupestres, pontes suspensas | O próprio Joaquim, refém | Comandante Corvo |

### 4.1 A anatomia de uma fase

Em todas as dez fases há dois tipos de lugar. Os **pousos** são pontos de parada da trilha, com descanso e retorno após desmaio. Cada pouso deve ter identidade própria, baseada no lugar e na época da fase. Na era ferroviária, as estações cumprem essa função. As **tocas do Corvo** são esconderijos do bando, acessados pela picada. Nelas, Chico Léguas cumpre desafios e segue as pistas de Joaquim para encontrar a próxima toca. A última leva ao confronto e à pista final da fase.

Toda fase tem **a mesma espinha dorsal**, para o motor não ter 10 casos especiais:

1. **Chegada** — o jogador entra na fase num ponto de entrada; a máquina dispara.
2. **Trilha** — os 2,5 km da fase. A pista de Joaquim (a mesma gramática de marcos,
   fitas, passos) leva de uma toca à seguinte.
3. **As 10 tocas e os 10 desafios** — cada toca tem um desafio; vencer um libera a
   pista da próxima. Os desafios reaproveitam os tipos que já existem (achar objetos,
   pegadas, animais, sons, marcos, céu, ordenar) com o tema da época, e o **desafio da
   era** (ver §5.4) entra no meio deles.
4. **Fenda (opcional)** — em 5 fases, escondida no cenário (§6).
5. **Chefão** — o combate (§7).
6. **Pista final** — o objeto que Joaquim deixou, que dispara o salto (§5).
7. **Salto temporal** — a transição para a fase seguinte (§5.2).

### 4.2 O que é reaproveitado, fase a fase

| Fase | O que já existe que entra nela |
|---|---|
| 1 | **O jogo inteiro, como está** |
| 2 | O trilho do caminho (marcos), o céu sintético do `day_cycle`, o ferro e o metal (novos materiais) |
| 3 | O motor de mundo (nova semente), as araucárias, a neblina, o mato fechado, a toca com fita e marcas de facão |
| 4 | O `worldgen` com gravidade alterada (novo parâmetro), os cristais (novos props) |
| 5 | **A cheia do Iapó** (o ciclo já existe!), as corredeiras, o vau |
| 6 | **Os pousos de pau a pique** (passeio já modelado), o lampião a querosene |
| 7 | O arenito (novo prop), o vento forte (novo shader), o céu alaranjado (nova paleta) |
| 8 | A vila (novo cenário urbano), os sinos (novo som), a noite (já existe) |
| 9 | A neve e o gelo (novos materiais), a araucária de copa congelada, a cerração |
| 10 | O cânion (novo relevo), as pinturas rupestres (as 10 pinturas na pedra!) |

---

## 5. O salto temporal (o motor do jogo)

### 5.1 A máquina

A **Máquina do Tempo de Dunkfield Jones** é um artefato instável. O Bando do Corvo a
usa; ela abre **fendas** que mudam o tempo e o espaço. O jogador vai atrás do bando, e
no fim de cada fase é arrastado pelo rastro energético da máquina para a próxima época.

### 5.2 A transição (o que o jogador vê)

1. **Coleta da pista final** — o jogador acha o objeto que Joaquim deixou.
2. **O pulso** — a tela vibra, o som distorce (relógio acelerado + apito de trem), um
   clarão azul/dourado engole o cenário.
3. **Tela de transição** — uma frase curta do Chico reagindo + o contador temporal
   girando até travar na próxima época.
4. **A fase se monta** — o mundo é gerado de novo (nova semente) e o jogador entra.

**Exemplos de frase** (do roteiro):
- Fim da Fase 1: *"O tempo apertou o passo e o ar mudou de gosto... agora é ferro que canta. Vem, Joaquim!"*
- Fim da Fase 2: *"A água tá subindo pro teto... essa máquina do Dunkfield Jones virou os Campos Gerais do avesso!"*
- Fim da Fase 3: *"Essa fenda tá quente... o velho passou por aqui faz pouco. Segura o chapéu, Chico!"*
- Fim da Fase 6: *"O vento aqui corta até aço... mas eu conheço essas pedras de longe. Segura firme, Joaquim!"*
- Fim da Fase 9: *"O céu rasgou em cima do Guartelá. Acabou a corrida, Bando do Corvo — dessa vez ninguém foge!"*

### 5.3 Como o salto é feito no código

- `data/fases.json` passa a ser a fonte da verdade: id, título, época, **semente do
  mundo**, paleta (céu, chão, vegetação), clima (neblina, chuva, neve), props, chefão,
  pista, fenda.
- O `worldgen.gd` passa a aceitar uma **configuração de era** (paleta + densidade +
  props). Hoje ele recebe só uma semente; amanhã recebe a era.
- A transição é uma cena (`transicao.gd`) que faz o fade, o distorção de som, o texto e
  a troca de fase. **Não há carregamento de cena**: o mundo é gerado no mesmo lugar
  (o jogo já regenera o mundo ao reiniciar).

### 5.4 O que cada fase tem de desafio

Toda fase tem os seus **10 desafios, um por toca** (§4). O que muda de fase para fase é
o **desafio da era**: uma mecânica própria da época que tempera os 10 — aparece em uma ou
mais tocas e no caminho entre elas. Quantas tocas usam o desafio da era é decisão de
design de cada fase (passa pelo usuário).

- **Fase 1 (Viamão)**: os 10 desafios já prontos, um por toca (não tem desafio da era à parte).
- **Fase 2 (Trilhos)**: o desafio é **tempo** — achar o momento em que a locomotiva
  passa (um desafio de "observar e agir", como o de olhar o céu).
- **Fase 3 (Peabiru)**: os objetos do mundo pré-colonial (marcas de mão na pedra, o
  caminho de pedras) — reaproveita o desafio "achar objetos".
- **Fase 4 (Furnas)**: o desafio é **orientação com gravidade mudando**.
- **Fase 5 (Iapó)**: o desafio é **nadar/atravessiar na cheia** — a cheia do Iapó já
  existe e pode virar o obstáculo principal da fase.
- **Fase 6 (Capão Alto)**: o desafio é **furtividade em área construída** (os muros).
- **Fase 7 (Arenitos)**: o desafio é **escalar/trepar** (as formações gigantes).
- **Fase 8 (Vila Nova)**: o desafio é **andar de telhado em telhado**.
- **Fase 9 (Geada Negra)**: o desafio é **não escorregar** (o gelo).
- **Fase 10 (Guartelá)**: o desafio é **a luta final**.

**Regra de ouro:** o desafio da era de cada fase é **um** mecanismo que já existe no jogo, tweakado. Nenhuma
fase inventa uma mecânica nova do zero — só reaproveita e combina.

---

## 6. As fendas ocultas e a Dimensão dos Puzzles

### 6.1 Como funciona

Como a máquina está instável, cada salto do Corvo deixa **microfendas temporais**
escondidas na mata. Em **5 das 10 fases**, o jogador pode explorar o cenário para
encontrar uma fenda, que surge em **1 de 3 esconderijos possíveis**.

**Os sinais (decisão de 17/12/2026: a descoberta tem de ser intuitiva, para quase todo
jogador perceber que há algo escondido):**

- **Nos 3 esconderijos** aparecem os **vaga-lumes voando de ré**, visíveis de **longe**
  (60 m ou mais), para o jogador ver "ali tem alguma coisa" e ir olhar. Só **um** dos três
  tem a fenda de verdade; nos outros dois é só o cenário (a clareira e a peça do esconderijo).
- **Só onde está a fenda** há o **tique-taque abafado** e as **faíscas azuladas**. É o
  que separa o lugar certo dos falsos quando o jogador chega perto.
- Quando a fenda é **resolvida**, os vaga-lumes dos 3 lugares se apagam (senão o jogador
  acharia que ainda falta algo).
- **O jogador fica sabendo que são cinco:** ao resolver cada fenda, o Bordo do diário
  anota "Engrenagem N de 5".

Ao atravessar a fenda, o tempo da fase congela e Chico vai para a **Dimensão dos
Puzzles**: um espaço suspenso entre eras, com engrenagens flutuantes, neblina dourada e
fragmentos de mapas antigos. Resolver o enigma devolve Chico à fase com:

- **uma Dica Extra de Gameplay** (atalho, fraqueza do chefão ou segredo do cenário);
- **um Cartão de Curiosidade Histórica**, salvo no *Diário de Tropeiro*.

### 6.2 As cinco fendas

| Fase | 3 possíveis esconderijos | Enigma | Dica | Curiosidade histórica |
|---|---|---|---|---|
| 1 | Capão de mato atrás de fogueira apagada; carroça quebrada na picada; cocho de sal abandonado | **Equilíbrio da Bruaca** — distribuir sal, charque e ferramentas igualmente na cangalha | Momento exato de esquivar do Zé Espora | O Caminho de Viamão: rota de tropas entre o Sul e Sorocaba |
| 3 | Atrás de uma imbuia oca; sob cortina de cipós; círculo de pedras na clareira | **Trilha das Pedras** — girar peças de rocha para reconectar um caminho ancestral | Atalho seguro antes do primeiro confronto | O Peabiru: rede de caminhos indígenas pré-colombianos do litoral aos Andes |
| 5 | Atrás de queda d'água na mata ciliar; sob raízes de figueira; gruta atrás de juncos | **Pedras da Correnteza** — sequência de sons e brilhos para acalmar o redemoinho | Plataformas que não afundam | A travessia do Iapó e o nascimento de Castro |
| 7 | Fresta entre dois arenitos; sob pinheiro solitário; atrás de moita de caraguatá | **Sombras de Pedra** — posicionar espelhos para projetar a silhueta na parede | Ponto fraco das armas a vapor | Os arenitos de Vila Velha, esculpidos por milhões de anos |
| 9 | Tronco de araucária caído; monte de pinhas congeladas; toca de pedra na cerração | **O Relógio Congelado** — engrenagens de latão na ordem certa | Padrão secreto da batalha final | As geadas moldaram a araucária, o pinhão e o modo de vida tropeiro |

### 6.3 Como o código faz isso

- O **gerador de fase** sorteia 3 pontos candidatos por fase (pela semente da fase, para
  o lugar ser sempre o mesmo entre partidas) e esconde a fenda em um deles.
- A **Dimensão dos Puzzles** é uma cena própria (`puzzles.tscn`) com um esquema
  genérico: um tabuleiro, peças manipuláveis pelo mouse/toque e uma condição de vitória.
  Cada um dos 5 enigmas é uma variação desse esquema (girar, equilibrar, sequenciar,
  alinhar, encaixar).
- Recompensa: `dica` (uma linha que entra no diário e no painel) + `cartao` (uma página
  do *Diário de Tropeiro*, que é o "diário" que já existe, com mais um tipo de entrada).

---

## 7. Chefões e combate

Esta é a parte **mais cara** do projeto: hoje o jogo não tem combate (ser pego só custa
um coração e um tombo).

### 7.1 O que precisa ser construído

| Sistema | Descrição |
|---|---|
| **Ataque do jogador** | **Clique esquerdo ou `Q`** (decidido em 07/12/2026; o `F` é a lanterna): o rebenque golpeia à frente num raio curto e **sempre tira vida** do chefe; o ponto fraco de cada chefe tira mais. (Etapa 19) |
| **Vida de chefe** | Barra de vida na tela, com nome do chefe. |
| **Ataques de chefe** | Cada chefe tem 2–3 padrões, com tempo de recarga visível (para o jogador aprender). |
| **Acerto e esquiva** | O jogador leva −1 coração por golpe e tem **2–3 s de invulnerabilidade** (pisca), como nos jogos de aventura. |
| **Arremesso de objeto** | O jogador pode pegar (já tem `E`) um objeto do cenário e arremessar — o que permite resolver lutas sem atacar. |

### 7.2 A lista de chefões

| Fase | Chefão | Forma | Como se vence |
|---|---|---|---|
| 1 | Zé Espora | Batedo montado em mula blindada | Achar o ponto fraco (a fita da sela) e usar a mula contra ele |
| 2 | Maquinista Caldeira | Engenheiro numa locomotiva armada | Fechar a válvula de vapor / desviar do trilho |
| 3 | Guardião de Pedra do Peabiru | Golem de pedra que protege as ruínas | Usar as ruínas: pular os pilares e derrubá-lo com a fenda |
| 4 | O Reflexo de Aço | Cópia sombria do jogador, com os movimentos do jogador | Usar a gravidade invertida contra ele |
| 5 | A Balsa de Ferro | Barco armado do Corvo | A cheia: cortar a amarra e deixar a correnteza levar |
| 6 | Capataz Sombra | Tenente com chicote de correntes | Furtividade: abrir o portão e deixá-lo passar |
| 7 | Corvo-de-Aço | Autômato voador | A fenda: os cristais o douram e ele cai |
| 8 | Os Irmãos Gatilho | Dupla de pistoleiros sincronizados | Separá-los: um por vez, com a neblina |
| 9 | O Lobo da Cerração | Fera corrompida | A fenda: o gelo o trava; e a foca da cabana |
| 10 | Comandante Corvo | O chefe, com a máquina | O duelo final, com o Joaquim livre no meio |

### 7.3 O que **não** muda

O combate **não** substitui o jogo de exploração: ser pego por um vigia continua custando
só um coração. O combate é um **segundo jogo** dentro do jogo, que só aparece nas fases
com chefão.

---

## 8. Os sistemas que permanecem (e como evoluem)

| Sistema | Hoje | No jogo novo |
|---|---|---|
| **Pistas** | Marcos, fitas, marcas de facão, bússola, Sol, Cruzeiro do Sul | O mesmo, **em todas as fases** (com marcos de pedra que mudam de aparência por época) |
| **Diário** | Páginas, pinturas, conquistas, caderno de campo | Páginas + pinturas + **cartões de curiosidade** das fendas + **dicas** |
| **Desafios** | 10 tipos (achar objetos, pegadas, animais, observar, sons, marcos, céu, ordenar) | Reaproveitados: 10 por fase (um por toca), com o tema da época, mais o desafio da era |
| **Vida** | 5 corações, desmaio → pouso mais próximo | Igual, e ganha **vida de chefe** separada |
| **Furtividade** | Agachar, lanterna, correr (barulho) | Igual, e vira a mecânica principal da Fase 6 |
| **Bichos** | 6 no caderno de campo | Os mesmos + **bichos de cada época** (o lobo da cerração, o corvo-de-aço) |
| **Tropas** | Duas na estrada, pousos, cheia | As três fases de época dos tropeiros |
| **Mula** | Montar, galopar, assobiar | A **Fase 1** e a **Fase 2** (steampunk: uma locomotiva no lugar da mula?) |
| **Salvar** | A cada descoberta e a cada 30 s | Igual, mais a fase atual e as fendas abertas |

---

## 9. Final, final secreto e Novo Jogo+

### 9.1 O final normal (Fase 10)

O **Comandante Corvo** cai; o Joaquim é libertado; a máquina se estabiliza — mas não
para. Ela está chamando alguém.

### 9.2 O final secreto

**Condição:** ter resolvido **as 5 fendas**, antes de derrotar o Comandante Corvo **ou
depois, voltando às eras** (§9.3). O final secreto toca assim que a quinta engrenagem é
encaixada; o Corvo não precisa ser vencido de novo.

> *Após a queda do Comandante Corvo e o resgate de Joaquim nos paredões do Guartelá, a
> Máquina começa a emitir um zumbido calmo — não mais de sobrecarga, mas de sintonia.
> As cinco engrenagens coletadas nas fendas brilham no alforje de Chico e flutuam até
> se encaixarem no núcleo da máquina.*
>
> *Uma fenda dourada e estável se abre. Dela sai um homem alto, de sobretudo empoeirado,
> óculos de latão e um relógio de bolso no colete: **Dunkfield Jones**.*
>
> **Dunkfield Jones:** *"Impressionante... achei que ninguém jamais juntaria os cinco
> fragmentos do meu calibrador. Ainda mais no meio dos Campos Gerais."*
>
> **Joaquim:** *(ajeitando o chapéu, com um meio sorriso)* *"Eu disse pro senhor, seu
> Jones... tropeiro velho nunca esquece uma trilha, nem quando ela rasga o tempo."*
>
> **Chico Léguas:** *"Espera aí, Joaquim... você já conhecia esse sujeito?!"*
>
> **Dunkfield Jones:** *"Há muitos anos, minha máquina caiu nesta região durante um teste
> de salto. Foi Joaquim quem me ajudou a escondê-la para que não caísse em mãos erradas
> — e por isso o Bando do Corvo precisava dele para decifrar as rotas de energia dos
> Campos Gerais. Estas terras são um ponto natural de convergência do tempo."*
>
> *Jones estende um pequeno relógio de aço gravado com o símbolo dos Tropeiros.*
>
> **Dunkfield Jones:** *"Você provou que sabe andar entre eras sem perder o rumo, Chico.
> Guarde isso. Se o tempo voltar a sair dos trilhos... os Campos Gerais vão precisar de
> um Tropeiro de Aço."*
>
> *A tela escurece com o som de um relógio batendo em compasso firme.*

### 9.3 Quando o jogador termina sem as 5 fendas: o Mapa das Eras (decisão de 17/12/2026)

**O problema:** o salto de fase é de mão única, não há seleção de fase e o Novo Jogo+ só
vem *do* final secreto. Quem perdeu uma fenda não tinha como saber nem como voltar.

**A solução:** no **certificado** (fim normal), se faltam engrenagens, o jogo diz quais:

> *A máquina zumbe fora de compasso, como quem espera peças que ficaram pelo caminho.*
> *Faltam 2 engrenagens: ( ) Peabiru  ( ) Vila Velha.*

(O aviso não fala do relógio de aço: ele só existe depois que o Jones o entrega.)
> `[Voltar às eras]`  `[Continuar]`

- **Voltar às eras** abre o **Mapa das Eras**: lista só as **fases já vencidas**, cada uma
  com a engrenagem que falta. Ao escolher uma, o jogo monta o mundo dela (mesma semente) e
  o jogador procura a fenda que ficou para trás, com os mesmos sinais do §6.1.
- O que já foi resolvido em cada fase **fica salvo**: a fenda resolvida não reaparece
  aberta e o progresso da fase (tocas, páginas, chefão) não é refeito.
- **Ao encaixar a quinta engrenagem, o final secreto toca ali mesmo.**
- Quem já tem as 5 fendas não vê o Mapa; o fluxo é o de hoje.
- **Fora do escopo:** a trilha de cartões animados com curiosidades sobre os Tropeiros de
  Aço e o tropeirismo nos Campos Gerais (ideia do usuário, para depois).

### 9.4 O que o final destrava

- **Modo Novo Jogo+**: a recompensa é a **carta do Joaquim**, guardada no diário
  (decisão de 09/12/2026: sem o Traje Tropeiro Temporal).
- **Galeria completa do Diário de Tropeiro**: o diário da fase atual aparece completo,
  sem mudar as páginas que o jogador coletou de verdade naquela partida.

---

## 10. O conteúdo educativo (o que o jogo ensina)

O jogo continua misturando aventura e conteúdo educativo, sempre dentro da história.

**Páginas educativas** (uma por fase, como hoje) — as 10 que já existem na Fase 1
(Caminho de Viamão, leitura de rastro, Santana do Iapó, pinhão, orientação pelo Sol,
janta tropeira, alarme da floresta, marcos de pedra, Cruzeiro do Sul, pousos que viraram
cidades) e **10 novas**, uma por fase nova.

**Cartões de curiosidade histórica** (5, um por fenda): Peabiru, Caminho de Viamão,
travessia do Iapó, arenitos de Vila Velha, geadas e araucária.

**Caderno de campo**: os 6 bichos de hoje + os de cada fase.

**Poderiam entrar depois:** o sistema métrico (1862), aibrada de mulas, a bruaca, o
chimarrão, a feira de Sorocaba.

---

## 11. A estrutura dos dados

```
data/
  fases.json      # as 10 fases: época, semente, paleta, clima, props, chefão, fenda
  historia.json   # o conteúdo de cada fase: narração, desafio, recompensa, página
  obras.json      # as 10 pinturas (título + texto) — a ilustração de cada página
  pistas.json     # (previsto) a gramática das pistas por fase
```

**Regra:** o `main.gd` lê a fase atual e monta o mundo a partir dela. Nenhum `if` de
nome de fase espalhado pelo código: quem decide "como é a fase 4" é o `fases.json` e o
gerador de fase.

---

## 12. Plano por etapas

Cada etapa é um **commit + uma tag** no repositório do jogo (ver `CLAUDE.md`).

| Etapa | O quê | Tamanho | Por que nessa ordem |
|---|---|---|---|
| **12** | **Re-branding**: nome do jogo, protagonista (Chico Léguas), carta do Joaquim, texto da abertura, HUD, diário. | pequeno | Muda o nome em todo lugar; é o que o jogador vê primeiro |
| **13** | **Estrutura de fase**: `data/fases.json`, o gerador de fase, a **Fase 1 vira a Fase 1 de verdade** (o mundo atual ganha semente, paleta e clima por dados). | médio | É o alicerce: sem isso, nada de era nova |
| **14** | **O salto temporal**: a cena de transição, o pulso, as frases, o contador. | pequeno | É o **coração do conceito**; visível e barato |
| **15** | **A renomeação das fases**: o jogo começa no Caminho de Viamão (que era a Fase 2), a Fase 2 passa a ser o Caminho dos Trilhos e o Peabiru desce para a Fase 3. | pequeno | A ordem das fases é decisão do jogador; o motor de fase já aguentava a troca |
| **16** | **A Fase 2 (Trilhos)** como a segunda era de verdade: o trilho de ferro, a locomotiva, a chuva, a sucata. | médio | Prova que o motor de era funciona numa era nova |
| **16b** | **O desafio do trem** em 3 das 10 tocas da Fase 2 (as tocas 2, 6 e 9): o relógio de bolso, o quadro de horários das estações e a travessia na janela certa entre dois trens. | médio | Decisões do usuário (07/12/2026): o trem é fatal, o trilho fica no lugar da estrada e os pousos viram estações (feito na 16); a travessia entra em **3 tocas**; se o jogador errar o momento, **o trem o pega e ele desmaia** (perde 3 h de relógio e acorda na estação mais próxima); e o **relógio de bolso é um item que o jogador acha na estação** (não é o do HUD) |
| **17** | **A Fase 3 (Peabiru)**: as ruínas e a imbuia oca, a gramática da pista da era (a marca da mão e o caminho de pedras), os vestígios dos antigos em 5 tocas, os 10 acampamentos com as páginas educativas e o salto encadeado (1 → 2 → 3). | médio | Feita em 08/12/2026, antes das fendas: a terceira era prova que o motor aguenta uma era sem trilho |
| **18** | **As fendas + a Dimensão dos Puzzles** (5 enigmas). | grande | É o sistema de segredo; dá o motivo de voltar ao cenário |
| **19** | **Combate**: ataque do jogador, vida de chefe, 3 padrões de golpe, o primeiro chefão (Zé Espora, na Fase 1). | grande | A parte mais cara; melhor ter o sistema antes das 10 fases |
| **20** | **As fases 4 a 10**, uma por etapa, cada uma com sua época e seu chefão. | muito grande | Agora é repetição: o motor já existe |
| **21** | **Final secreto + Novo Jogo+**. | pequeno | Fecha o arco |
| **22** | **As imagens de cada fase**: cada fase ganha as suas próprias 10 ilustrações para as páginas do diário (hoje as 10 pinturas da Fase 1 se repetem em todas). | grande | Decisão do usuário (07/12/2026): só depois de todas as fases e os seus desafios estarem jogáveis |

**Ordem alternativa possível:** se o usuário preferir ver o jogo novo logo, a Etapa 13+14
podem ser puladas adiante e a Fase 2 (nova, impressionante) vir antes. Mas o
recomendado é construir o alicerce primeiro.

**A numeração aqui e a numeração das tags do jogo não são as mesmas** (o `CLAUDE.md` do
jogo é a verdade). O combate — que aqui é a Etapa 19 — foi feito na **Etapa 18** do jogo
(as 18, 18b, 18c e 18d). A **Fase 4 (Furnas do Espelho)**, que aqui entra na Etapa 20, foi
a **Etapa 19** do jogo (08/12/2026): a gravidade que oscila, a cachoeira que sobe, os
cristais e os 10 acampamentos — **sem o chefão**, que ficou para a Etapa 19b.

**O espelho Android é sincronizado só no fim**, quando as 10 fases estiverem jogáveis
(decisão do usuário, 07/12/2026).

---

## 13. Reservas (o que fica para depois)

Da análise crítica de game design, o que **ainda** não foi resolvido e não entra no
plano acima:

- **Treinar com jogadores reais** — o teste mais importante que falta.
- **O moço do bando como personagem de verdade** (não só citado no diário).
- **Ferramenta de furtividade** que imite a gralha (disfarce de bicho).
- **Tatu, seriema, veado-campeiro** no caderno de campo.
- **Pegadas de onça** na trilha como aviso.
- **A cheia roteirizada** na toca 3.

---

## 14. Ficha técnica (resumo)

- **Godot 4.7** (GDScript e shaders). O mundo é gerado por código a partir de uma
  semente — **e a partir de uma configuração de era**.
- **Relevo, araucárias, arbustos, pedras e capim**: o capim é desenhado na placa de
  vídeo, com vento e marcas de pisadas.
- **Céu dinâmico**: crepúsculo, nuvens, estrelas e lua, com o sol do hemisfério sul.
- **Sons sintetizados**: vento, grilos, passos, cascos, cincerro, assobio, fogueira, os
  cantos das aves, e (novo) relógio, apito de trem e o zumbido da máquina.
- **Personagens e bichos** montados por peças, com animação procedural; os modelos do
  Blender entram por peça.
- **Autoteste automático** a cada mudança: o mundo, as pistas, os desafios, as tropas,
  a cheia, os bichos, os perigos — **e (novo) as fases, os saltos e as fendas**.
- **Textos editáveis**: `data/fases.json`, `data/historia.json`, `data/obras.json`.
