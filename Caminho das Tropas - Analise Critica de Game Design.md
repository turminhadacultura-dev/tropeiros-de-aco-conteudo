# Caminho das Tropas — Análise Crítica de Game Design

*4 de dezembro de 2026. Baseada no "Documento do Jogo" e no código atual (etapa 7b).*

> **Aviso de honestidade.** Quem escreve esta análise também construiu boa parte do código.
> Isso tem dois lados: conheço problemas que o documento não mostra (citados abaixo), mas
> posso ser brando com as minhas próprias escolhas. E o fato mais importante de todos:
> **ninguém jogou o jogo inteiro ainda.** Tudo foi verificado por autoteste e capturas de
> tela. Muitas conclusões aqui são hipóteses que só um teste com jogadores reais confirma.

---

# 1. Visão Geral

**O conceito é forte?** Sim. "Seguir o diário de alguém sequestrado, de esconderijo em
esconderijo, por uma estrada histórica" dá ao jogador um motivo para andar, para ler e para
olhar a paisagem. Os três verbos centrais de um jogo de exploração estão amarrados pela
mesma premissa. Isso é raro e é a maior força do projeto.

**O tema é interessante?** Muito. O tropeirismo praticamente não existe em jogos. Ele tem
estética própria (araucária, sapé, poncho, cincerro, cerração), conflito natural (rios que
enchem, bandidos, distância, noite) e ligação direta com a origem de cidades reais. Para o
público do Sul é identidade; para o resto do Brasil é novidade.

**O diferencial é claro?** Ainda não. Hoje o jogo pode ser descrito como "exploração com
coleta, desafios e um pouco de furtividade": isso cabe em centenas de jogos. O que ele tem
de único está diluído:
- encontrar lugares **lendo o caminho** (marcos, rumo, passos), sem marcador no mapa;
- um mundo tropeiro que funciona sozinho (tropas, pousos, cheia do rio);
- o mistério contado por um diário e por pinturas.

Proposta de frase-identidade: **"Você encontra o que procura lendo o caminho como um
tropeiro: pelos marcos, pelo sol, pelas estrelas, pelos rastros e pelo que os outros
contam."** Tudo o que reforça essa frase deveria crescer; o que não reforça deveria
encolher.

**Tem identidade própria?** Tem uma base forte (o período, a região, os pousos), mas há uma
tensão não resolvida: os **tropeiros com cabeça de sapo**. Eles dão personalidade e afastam
o jogo do "educativo genérico", mas o tom da história é sério (sequestro, ameaça,
emboscadas). Não é preciso mudar, mas é preciso decidir: se o sapo fica, o texto pode ter
mais humor e calor; se o tom sério manda, o sapo destoa. Hoje os dois convivem por acaso.

---

# 2. Narrativa

**Premissa.** Funciona: urgência (alguém em perigo), uma estrutura que justifica as pistas
(cada página aponta a próxima toca) e um segredo (o que o Joaquim carrega). Sem reparos.

**Joaquim.** É o melhor personagem do jogo. Tem voz (a carta e o diário), inteligência
(deixa sinais, mente ao Corvo), afeto (é o mestre do jogador) e arte (as pinturas). O
problema é que ele só existe em **texto lido**. O jogador nunca o ouve, nunca vê um rastro
que só ele deixaria (um desenho na casca, um nó de corda tropeiro), e no final ele aparece
em um parágrafo. Um personagem tão bom merece mais "presença física" no mundo.

**O Corvo — problema principal da narrativa.** O antagonista **não tem presença
suficiente**. Ele nunca aparece, nunca fala, nunca reage ao jogador, e o final diz que ele
foi embora. O jogador enfrenta só capangas anônimos (vigias de poncho preto, salteadores
de poncho vermelho) que repetem 3 falas. O resultado: não há medo, não há rivalidade, e a
vitória final não tem peso porque ninguém foi vencido. Falta:
- o jogador **sentir** o Corvo: um assobio característico à noite, um bilhete pregado com
  faca ("Pare de me seguir, xereta"), uma toca onde ele claramente esteve minutos antes;
- o Corvo **reagir** ao progresso do jogador (a partir da toca 5 ele sabe que está sendo
  seguido; as fitas falsas aumentam; os vigias ficam mais atentos);
- **um encontro** antes do final, mesmo que de longe: vê-lo passar a cavalo na estrada à
  noite enquanto o jogador se esconde agachado no mato. Uma cena de 20 segundos vale mais
  que dez páginas falando dele.

**O moço do bando.** É a melhor semente da história e está desperdiçada. Ele aparece em
duas frases do diário e some. Num jogo sobre ler sinais, ele poderia ser **quem deixa
pistas a mais** (uma fita verdadeira a mais, um pinhão deixado no lugar certo) e ter um
momento de decisão no final: solta o Joaquim, foge, ou ajuda o jogador. Isso dá um arco
completo de redenção com custo pequeno (um personagem, três cenas curtas).

**Ritmo.** O ritmo é **uniforme demais**: 10 capítulos com a mesma estrutura e mais ou
menos o mesmo peso. Não há virada no meio. Os melhores ganchos já estão no texto, mas não
viram eventos:
- toca 3: o rio enche e o bando fica preso — poderia acontecer **com o jogador** (a cheia
  do Iapó é justamente o sistema para isso);
- toca 5: o Joaquim mente sobre Jaguariaíva — poderia ter consequência visível;
- toca 8: "o Corvo já desconfia da minha mentira" — é o ponto perfeito para a virada
  (o bando muda de comportamento, a busca fica mais tensa).

**Progressão da investigação.** É uma corrente linear: página leva a toca, toca leva a
página. Não há **dedução**: o jogador segue instruções, não descobre nada sozinho. As
revelações (iniciais J.A., a fita na cuia, o recado no marco) são entregues prontas no
texto de conclusão em vez de serem percebidas pelo jogador.

**Final.** É o ponto mais fraco da narrativa:
- o desafio final (**ordenar as pinturas**) é trivial: o jogador as encontrou exatamente
  na ordem da viagem, então basta colocá-las na ordem em que as achou;
- a revelação "as pinturas formam um mapa" é boa, mas é **contada**, não mostrada;
- o resgate do Joaquim acontece em um parágrafo de texto;
- o Corvo não é confrontado nem derrotado.

Um final memorável não precisa de combate: precisa de **um momento que o jogador faz**.
Por exemplo: soltar o Joaquim e guiá-lo de volta, à noite, até o pouso, desviando dos
vigias, enquanto ele comenta o caminho. Ou usar o mapa (as pinturas) para **avisar as
tropas** de onde o Corvo vai emboscar — a mentira de Jaguariaíva fecha o círculo: o
jogador avisa a tropa da Dona Firmina e o Corvo encontra o pouso vazio.

---

# 3. Gameplay

**Exploração.** O mundo é bonito e coerente, mas é um **corredor de 384 × 2560 m**. A
estrada guia tudo; o jogador sai dela só para ir a uma toca e volta. Isso é ótimo para
nunca se perder, mas reduz a curiosidade: há pouco motivo para olhar além da próxima pista.
Faltam **pequenas descobertas opcionais** no caminho (uma cruz de beira de estrada com uma
história, um tropeiro perdido, uma pinguela quebrada, uma vista do alto da coxilha).

**Busca das tocas — o melhor sistema do jogo.** Ler "entre os marcos 12 e 13, lado poente,
depois do vau, siga para noroeste uns 40 passos", achar a fita certa entre as falsas e
seguir as marcas de facão é **exatamente** o diferencial. Problemas:
- **a pista tem sempre a mesma fórmula.** Na terceira toca o jogador entendeu o sistema;
  da quarta à décima ele só executa. A habilidade não evolui;
- as **fitas falsas** são o único obstáculo à leitura, e são resolvidas por conferir o
  marco: não há armadilha mais esperta;
- as dicas que melhoram com o tempo (3, 7, 10 min) são uma boa rede de segurança.

**Desafios das tocas.** Fazendo a conta: **5 dos 10 desafios são "ache N objetos"** (1, 2,
4, 6, 8), e **4 são "olhe fixo para N coisas"** (3, 5, 7, 9). E, o que é pior, **os
objetos brilham em dourado** enquanto não são achados. Isso anula a observação: o jogador
não observa, ele procura brilho. Num jogo cuja proposta é ler a natureza, o brilho trabalha
contra a proposta.

- **Mais fracos:** 1 (Rastro do Saque), 4 (Comida da Mata) e 6 (Objetos Esquecidos). São
  coleta pura, sem raciocínio, sem relação entre os objetos e o mundo. O 8 (Sinais de
  Pedra) também é coleta, mas tem tema para ser melhor.
- **Mais memoráveis (em potencial):** 7 (Ouvido de Tropeiro: guiar-se pelo som é raro e
  combina com o tema), 9 (Céu do Sul: achar o Cruzeiro é bonito e verdadeiro), 5 (Ler o
  Céu) e 2 (Rastro de Bota). Eles ensinam **um jeito de perceber o mundo**.
- O problema dos memoráveis: eles ensinam uma habilidade que **nunca mais é usada**. O
  jogador aprende a achar o sul pelo Cruzeiro na toca 9... e a toca 10 não pede isso.

**Furtividade.** Funciona tecnicamente (cone de visão, moitas e troncos tapam, agachar,
lanterna denuncia) mas é **rasa e punitiva**:
- não há ferramenta além de agachar e esperar; não há como distrair (jogar pedra, imitar
  a gralha, esperar a tropa passar e ir junto);
- o jogador não vê o que o vigia vê, só o olho 👁 enchendo;
- ser pego **devolve o jogador** (à fita ou 45 m na estrada): isso vira caminhada repetida,
  que é a punição mais irritante em jogos de exploração;
- os 4 salteadores **na estrada** atingem o trecho mais percorrido do jogo — e o jogador
  passa por eles de novo toda vez que volta. Risco alto de irritação.

**Ciclo principal:** ler pista → achar fita → seguir marcas → toca → desafio → pintura →
página. É um bom ciclo, **mas idêntico dez vezes**.

**O gameplay continua interessante do início ao fim?** Provavelmente não. As tocas 1–3 são
descoberta; a mula na 3 dá um respiro; entre a 4 e a 8 o risco de monotonia é o maior do
jogo; a 9 é bonita; a 10 é anticlimática.

**Existem repetições excessivas?** Sim: a estrutura das tocas, a fórmula das pistas, a
coleta de objetos brilhantes e a ida-e-volta pela mesma estrada.

---

# 4. Progressão do Jogador

**Conquistas.** Uma por toca, **automática**. Se toda toca dá uma medalha garantida, a
medalha não significa nada — é um carimbo de "capítulo concluído". A única conquista que
pede algo a mais é a **Naturalista** (caderno de campo), e ela é a mais interessante por
isso.

**Diário.** Funciona bem como memória da história e da pista atual. Falta ele ser **um
objeto do jogador**: anotar os marcos já vistos, as fitas falsas descartadas, um
"mapa rascunhado" do que foi percorrido.

**Pinturas.** São o melhor ativo artístico e estão **subutilizadas**: aparecem num
cavalete, ficam numa galeria e voltam no puzzle final trivial. Elas poderiam **ser
pistas** ("a próxima toca fica onde se vê esta paisagem").

**Desbloqueios.** Só existe **um** desbloqueio que muda o jogo: a **mula** (toca 3). Ela
é ótima, e mostra que o jogo precisa de mais disso: coisas que mudam **como** o jogador
explora, não só o que ele lê.

**O jogador recebe recompensas suficientes?** Em quantidade sim (página, pintura, medalha,
texto educativo por toca). Em **qualidade**, não: quase todas são textos para ler. São
recompensas de "leitura", e um adolescente que gostou da exploração recebe como prêmio...
mais leitura.

**Existe motivação para continuar?** Sim, pela curiosidade sobre o Joaquim — enquanto o
mistério se renova. Como o diário repete "ele está vivo, falta pouco" por várias páginas,
a motivação cai no meio.

**O progresso parece significativo?** Parcialmente. O mundo **não muda** à medida que o
jogador avança (fora a fumaça das tocas achadas e os vigias que fogem). Progresso visível
no mundo — tropeiros que reconhecem o jogador, um pouso que passa a ajudá-lo, o bando ficando
mais nervoso — faria muita diferença.

---

# 5. Mundo e Imersão

**Tropas.** É o sistema que mais dá vida: duas tropas que se cruzam, param para o jogador,
pousam à noite, acendem fogo e trazem notícias. Funciona. Limite: **só duas tropas** e
poucas falas — numa partida longa as mesmas pessoas e frases se repetem.

**Pousos.** Lindos e historicamente corretos. Hoje servem para regenerar vida e acordar
após o desmaio. Poderiam ser **hubs**: o lugar onde se ouve a história, se compra/troca
algo simples, se descansa até a noite, onde personagens fixos (o dono do pouso) evoluem.

**Ciclo dia/noite (40 min).** Bom tamanho. A noite muda o jogo de verdade (vigias veem
menos, onça aparece, desafio 9). O descanso junto ao fogo resolve a espera. Oportunidade:
a cerração da manhã nos Campos Gerais é marcante e poderia esconder o jogador (ou a toca).

**Cheia do Iapó.** É o sistema mais **original** e o mais **desconectado**. O rio enche
ao acaso, bloqueia o vau, o pouso lota... e nada disso se relaciona com a história,
exceto pelo texto. Deveria ser **um evento roteirizado** pelo menos uma vez (a página 3
fala exatamente disso) e um momento social: o pouso cheio é onde o jogador ouve as melhores
histórias e descobre algo sobre o Corvo.

**Animais.** Garça, curucaca e quero-quero reagem ao jogador: é **narrativa ambiental
de verdade** e combina com o tom contemplativo. A curucaca que denuncia o jogador poderia
avisar os vigias também — isso amarraria fauna e furtividade.

**Perigos.** Jararaca e marimbondo são dano aleatório; servem para "olhe por onde anda",
mas não criam decisões. A **onça** é a exceção boa: encarar para ela desistir é um
mecânica contemplativa (observar em vez de lutar) e está alinhada com a identidade.

**O mundo parece vivo?** Sim, mais do que a maioria dos jogos desse porte. **Funcionam
bem:** tropas, pousos, aves, céu/noite, sons. **Para aprofundar:** a cheia, os pousos como
hubs, o bando reagindo ao jogador.

---

# 6. Educação e História

**Integração.** Mista. Os desafios 2, 3, 5, 7 e 9 ensinam **fazendo** (rastro, bioindicador,
orientação solar, sons, Cruzeiro do Sul) — isso é o melhor do projeto. Já as **páginas
educativas** são texto entregue depois do desafio, com informação enciclopédica.

**Existe risco de parecer aula?** Sim, médio. Toda toca termina com: texto de conclusão +
página educativa + página do diário + narração. É muita leitura de uma vez, sempre no
mesmo momento. Um jogador de 12 anos vai pular.

**Ensinar mais pela mecânica:**
- usar o sol e o Cruzeiro **nas pistas** depois de aprendidos ("siga para onde o sol se
  põe", "à noite, ande com o Cruzeiro às costas");
- rastros com **direção e tempo** (frescos/antigos) para decidir qual trilha seguir;
- a madrinha e o cincerro: seguir o som de uma tropa no nevoeiro;
- a cheia: ler o rio (água barrenta, nível subindo) para decidir atravessar ou esperar;
- trocas no pouso (charque, erva-mate, pinhão) ensinam economia tropeira sem texto.

**Potencial para escolas.** Alto, especialmente no Paraná (Castro, Ponta Grossa, Lapa).
Para isso faltam: sessões de **30–45 min** com ponto de parada natural (cada 2–3 tocas),
um **guia do professor** e **precisão histórica revisada** (datas e afirmações das páginas
educativas devem ser checadas por um historiador antes de ir para a sala de aula).

**Potencial cultural.** Muito alto. É um jogo que um museu do tropeirismo (Castro tem
um), uma secretaria de cultura ou um edital de incentivo apoiariam.

---

# 7. Escopo

**O escopo está adequado?** O **conteúdo** (10 tocas, 4 pousos, ~2,5 km) está adequado.
O **número de sistemas**, não: para uma equipe pequena há sistemas demais competindo:
navegação por pistas, 10 desafios, mula, tropas com IA, pouso noturno, cheia, 3 aves, 5
perigos, furtividade com 2 tipos de inimigo, vida/desmaio, caderno de campo, diário,
narração, versão Android com controles de toque. Cada um está "bom o bastante"; poucos
estão **profundos**.

**O mapa está adequado?** Sim em tamanho. Em forma, o corredor é seguro, mas monótono.
Melhor do que aumentar: **dar marcos visuais** (um morro característico, uma capela em
ruínas, um paredão de pedra, uma cachoeira) para que cada trecho tenha cara própria.

**Sistemas caros que poderiam ser simplificados:**
- **Vida/desmaio**: num jogo contemplativo, corações criam ansiedade sem criar decisões.
  Considere trocar por "cansaço" leve ou remover o dano de jararaca/marimbondo (ficam como
  susto/atraso);
- **Furtividade com 2 tipos de inimigo**: os salteadores na estrada custam muito em
  irritação; vigias só nas tocas já bastam;
- **Versão Android**: dobra o custo de cada mudança (controles, desempenho, testes).
  Congelar até a versão de PC estar fechada.

**Sistemas baratos que agregariam muito:**
- variar a **forma** das pistas (custo de texto, não de código);
- **pinturas como pistas**;
- **sinais do Corvo** (bilhetes, assobio, rastros recentes);
- **tirar o brilho dourado** dos objetos (ou só ativá-lo como dica tardia);
- **evento roteirizado da cheia** na toca 3;
- **falas que mudam** com o progresso.

---

# 8. Principais Riscos

| # | Risco | Por que pode ocorrer | Gravidade |
|---|---|---|---|
| 1 | **Nenhum teste com jogadores** | Todo o equilíbrio (dificuldade das pistas, alcance dos vigias, tempo de busca) foi calibrado por autoteste. Não se sabe quanto tempo leva, onde as pessoas travam ou desistem. | **Crítica** |
| 2 | **Monotonia no meio do jogo (tocas 4–8)** | Mesmo ciclo, mesma fórmula de pista, desafios de coleta, nenhuma virada narrativa. | **Alta** |
| 3 | **Antagonista ausente** | O Corvo nunca aparece; capangas são genéricos; o final não o confronta. Sem tensão, a história vira lista de tarefas. | **Alta** |
| 4 | **Final anticlimático** | Puzzle de ordenação trivial (pinturas já vêm em ordem) e resgate em texto. O fim é o que o jogador lembra. | **Alta** |
| 5 | **Punição por caminhada** | Ser pego por vigia ou salteador devolve o jogador para trás; com 4 salteadores na estrada principal, a ida e volta repetida irrita. | **Alta** |
| 6 | **Excesso de leitura** | Carta, diário, conclusão, página educativa, notícias, caderno. Adolescentes pulam texto; a história se perde junto. | **Média-alta** |
| 7 | **Frustração na busca das tocas** | A leitura de marcos/rumo/passos é exigente para 12 anos; fitas falsas podem parecer injustas; jogadores podem abandonar antes da 1ª dica (3 min). | **Média** |
| 8 | **Brilho dourado anula a observação** | Os objetos dos desafios brilham até serem achados: o jogador procura brilho em vez de observar. Contradiz a proposta. | **Média** |
| 9 | **Sistemas rasos demais** | Muitos sistemas, poucos aprofundados (cheia, pousos, caderno, furtividade). O jogo parece "lista de recursos" em vez de uma experiência coesa. | **Média** |
| 10 | **Tom visual vs. tom narrativo** | Personagens-sapo vs. sequestro em 1871. Pode confundir o público (é infantil? é sério?) e prejudicar a aceitação em escolas/editais. | **Baixa-média** |

Risco extra fora do top 10: **precisão histórica** das páginas educativas, sem revisão de
especialista (gravidade média se o alvo for escolas).

---

# 9. Melhorias Recomendadas

### Alto impacto / baixo custo

1. **Teste com 3 a 5 jogadores reais (12–16 anos)**, observando sem ajudar. Anotar onde
   travam, o que pulam, quanto tempo leva cada toca. *Motivo:* resolve o risco crítico e
   decide quase todas as outras prioridades.
2. **Tirar o brilho dourado** dos objetos; ele só aparece depois de X minutos, como dica.
   *Motivo:* devolve o sentido de "observar" ao jogo, de graça.
3. **Variar a forma das pistas**: depois da toca 5, pistas que usam o sol ("de manhã,
   ande com o sol na cara"); depois da 9, o Cruzeiro; uma pista por som ("onde o rio canta
   alto"); uma por pintura. *Motivo:* o sistema central evolui e as habilidades
   aprendidas passam a ser usadas.
4. **Presença do Corvo**: bilhetes pregados com faca nas tocas 4, 6 e 8 (provocações
   escritas na voz dele), um assobio próprio ouvido à noite, fogueira "ainda quente demais"
   na toca 7. *Motivo:* o antagonista passa a existir sem custo de animação.
5. **Tirar os salteadores da estrada** ou trocar a punição: ser pego por eles só faz o
   jogador "perder um item / ouvir uma ameaça" em vez de voltar 45 m. *Motivo:* evita a
   irritação no trecho mais percorrido.
6. **Dividir a leitura**: página educativa vira opcional no diário (com aviso "nova página
   no caderno"), e não mais um painel automático depois de cada toca. *Motivo:* reduz a
   sensação de aula sem perder conteúdo.
7. **Falas que mudam com o progresso** (tropeiros comentam "você é quem anda atrás do
   Joaquim?" e, mais tarde, "o Corvo anda perguntando por você"). *Motivo:* o mundo reage
   ao jogador.

### Alto impacto / médio custo

1. **Novo final jogável**: soltar o Joaquim e escoltá-lo à noite até o pouso, com ele
   comentando o caminho, ou usar o mapa para avisar a tropa da Dona Firmina e frustrar a
   emboscada em Jaguariaíva. *Motivo:* o fim é o que fica na memória; hoje é o ponto mais
   fraco.
2. **Puzzle final de verdade**: as pinturas não vêm em ordem (o jogador as acha embaralhadas
   ou com pistas de ordem nas próprias paisagens: o rio, a vila, a noite), e a ordem certa
   **revela no mapa onde o Corvo vai atacar**. *Motivo:* transforma a revelação contada em
   descoberta do jogador.
3. **Cheia do Iapó roteirizada na toca 3**: o rio enche quando o jogador precisa atravessar;
   ele espera no pouso lotado, onde ouve uma conversa decisiva sobre o Corvo. *Motivo:* o
   sistema mais original passa a ter peso narrativo.
4. **O moço do bando como personagem**: aparece de longe na toca 4, deixa uma ajuda na 6,
   é encontrado na 8 e decide algo no final. *Motivo:* arco de redenção curto, que dá
   emoção à história e conversa bem com o público jovem.
5. **Refazer os desafios 1, 4 e 6** com um raciocínio em vez de coleta: no 1, descobrir
   para onde o bando foi pelos objetos largados (direção do rastro); no 4, achar pinhões
   seguindo a gralha-azul; no 6, deduzir pelos objetos quantos estavam ali e quanto tempo
   faz. *Motivo:* elimina os pontos mais fracos sem mudar o tom.
6. **Furtividade com uma ferramenta**: imitar a gralha (distrai o vigia) ou esperar uma
   tropa passar e ir junto dela. *Motivo:* transforma "agachar e esperar" em escolha.

### Alto impacto / alto custo

1. **Uma cena com o Corvo em pessoa** (não um combate): à noite, ele passa a cavalo pela
   estrada com dois capangas, para no pouso, conversa com o dono; o jogador ouve escondido.
   *Motivo:* o antagonista ganha rosto e voz; é a cena que as pessoas vão contar.
2. **Pousos como hubs vivos**: dono do pouso com quem se conversa entre as tocas, troca
   simples (pinhão por charque, ajuda por informação), personagens que voltam. *Motivo:*
   dá um lugar emocional para o jogador "voltar para casa".
3. **Marcos visuais únicos por trecho** (capela, pedreira, cachoeira, morro com cruz).
   *Motivo:* cada trecho do corredor ganha identidade e a navegação fica mais rica.
4. **Narração com voz humana** (ator) no lugar da voz do Windows, para carta e diário.
   *Motivo:* o Joaquim é o coração do jogo; a voz certa multiplica a emoção. Caro, mas
   transformador.

---

# 10. Roadmap Recomendado

**Implementar primeiro (próximas 2–3 semanas):**
1. Teste com jogadores reais; medir tempo e pontos de abandono.
2. Tirar o brilho dourado; variar a forma das pistas; bilhetes e assobio do Corvo.
3. Ajustar ou remover os salteadores da estrada.
4. Reescrever o final (puzzle com pinturas fora de ordem + cena jogável curta).

**Pode esperar:**
- versão Android (congelar até o PC estar fechado);
- novos bichos (tatu, seriema, veado);
- pousos como hubs;
- voz humana.

**Deveria ser removido ou reduzido:**
- **conquistas automáticas por toca** (deixar só as que pedem algo: Naturalista, "achou
  sem nenhuma dica", "passou pelos vigias sem ser visto", "nunca acendeu a lanterna à
  noite");
- **dano de jararaca e marimbondo** (manter o susto e o atraso, tirar os corações) — ou
  remover os corações de vez se o teste mostrar que só irritam;
- **salteadores na estrada** (ou mudar a punição).

**Deveria ser expandido:**
- sistema de pistas (o diferencial);
- presença do Corvo e do moço do bando;
- cheia do Iapó como evento de história;
- a onça (mecânica de "encarar" é a melhor ideia de perigo do jogo, alinhada com a
  contemplação);
- desafios de percepção (som, céu, rastro) — mais desses, menos coleta.

---

# Resultado Final

| Critério | Nota | Por quê |
|---|---|---|
| Conceito | **8** | Premissa forte, tema raro, verbos de exploração amarrados à história. |
| Narrativa | **6** | Joaquim excelente; Corvo ausente; moço desperdiçado; final fraco. |
| Gameplay | **6** | Navegação por pistas é ótima; desafios repetitivos; furtividade rasa e punitiva. |
| Progressão | **5** | Recompensas quase só de texto; um único desbloqueio real (a mula). |
| Imersão | **8** | Tropas, pousos, aves, céu e sons fazem o mundo parecer vivo. |
| Valor educativo | **7** | Desafios de percepção ensinam fazendo; páginas são texto demais. |
| Viabilidade do escopo | **6** | Conteúdo cabe; sistemas demais para aprofundar com equipe pequena. |
| Potencial comercial | **4** | Nicho regional/educativo; precisa de identidade mais nítida para vender fora disso. |
| Potencial cultural | **9** | Tema inédito, ligação com cidades reais, ótimo para escolas, museus e editais. |

## Conclusão franca

Hoje o **Caminho das Tropas** é um jogo **interessante**: bonito, original no tema, com um
mundo que funciona sozinho e um sistema de navegação que nenhum outro jogo tem. Mas ele
ainda é uma **coleção de boas ideias executadas no mesmo nível de profundidade**, com uma
história contada em texto e um vilão que nunca aparece.

O que o tornaria **memorável** não é adicionar mais sistemas. São três coisas:

1. **Fazer o jogador se sentir um tropeiro de verdade.** A habilidade de ler o caminho
   tem de **crescer** ao longo do jogo: marcos no começo, sol no meio, estrelas e rastros
   no fim. Cada coisa aprendida tem de ser usada de novo, e a última toca tem de exigir
   tudo junto.
2. **Dar rosto ao medo.** O Corvo precisa ser sentido — um assobio na noite, um bilhete
   com faca, um vulto a cavalo passando pela estrada enquanto o jogador prende a respiração
   no mato. O jovem do bando precisa ter uma escolha. Sem vilão, não há vitória.
3. **Um final que o jogador faz, não que ele lê.** Montar o mapa de verdade, descobrir a
   emboscada, salvar a tropa e trazer o Joaquim de volta ao pouso, à luz da lanterna,
   ouvindo ele contar o caminho.

Com isso, o jogo mantém tudo o que tem de mais valioso — o ritmo contemplativo, a
história dos tropeiros, a ausência de combate — e ganha o que falta para não ser
enjoativo: **evolução, ameaça e um clímax**. É o tipo de jogo que uma criança de Castro ou
Ponta Grossa jogaria e depois iria à rua procurar o marco de pedra.
