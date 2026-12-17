# Tropeiros de Aço — Roteiro de Produção

**Etapa 12 · Re-branding.** Este documento é a fonte da verdade do texto do jogo.
O código segue este documento; quando o código e ele discordarem, ele ganha.

*Versão de 6 de dezembro de 2026. Pesquisa de nome, história e ofício narrativo feita
em 06/12/2026 — as fontes estão no fim, por seção.*

**Documentos irmãos:**
- `Tropeiros de Aço - Documento do Jogo.md` — a especificação (o que existe, o que falta, em que ordem).
- `Caminho das Tropas - Documento do Jogo.md` — o design do jogo anterior (referência técnica).
- `Caminho das Tropas - Analise Critica de Game Design.md` — a lista de problemas herdados.

---

## 1. A marca

### 1.1 Decisão

| | |
|---|---|
| **Nome do jogo** | **Tropeiros de Aço** |
| **Subtítulo** | **O Caminho das Tropas** |
| **Título completo** | *Tropeiros de Aço: O Caminho das Tropas* |
| **Plataformas** | Windows (Steam) e Android (itch.io / Play) |
| **Público** | 12+ |

O título fica assim porque resolve dois problemas de uma vez:

1. **"Tropeiros de Aço" é livre.** Verificado por API oficial da Steam (`storesearch`): **0 resultados**
   para "Tropeiros de Aço" e "Steel Troopers"; **0 resultados** no itch.io, no Google Play e na App Store;
   **nenhum registro no INPI** com esse nome. A única colisão real é o filme do Doraemon
   *"Doraemon e os Tropeiros de Aço"* (1986, dublado no Brasil com esse título; o remake de 2011 saiu
   como *"Nobita e a Revolução dos Robôs"*) — colisão de **atenção**, não de registro, e entre
   públicos que não se sobrepõem. O jogo nunca aparece sozinho: o subtítulo sempre vem junto.
2. **"Caminho das Tropas" não serve como nome principal.** É o **nome da rota real** — aberta em 1731
   por Cristóvão Pereira de Abreu, dos Campos de Viamão até Sorocaba — e já tem **marca registrada no
   INPI** (processo 826.781.306/2006, classe 400, publicada na RPI de 30/10/2007) e um **jogo
   didático homônimo** ("JOGO CAMINHO DAS TROPAS", Santo André/SP, registrado no DOESP em 2021).
   Como subtítulo, esse nome vira **vantagem**: é o que as pessoas já digitam no Google, e quem
   pesquisa "caminho das tropas" quer exatamente história de tropeiro.

A fórmula é o padrão que o mercado brasileiro já usa: **nome curto e memorável + subtítulo que
diz o período e o lugar** (*Fobia - St. Dinfna Hotel*, *Dandara: Trials of Fear Edition*,
*Momodora: Reverie Under the Moonlight*, *Estrada Real - Caminho das Almas*). "Tropeiros de Aço"
tem 17 caracteres e "O Caminho das Tropas" tem 21 — ambos passam com folga nos limites de 30 do
Google Play e do App Store.

### 1.2 O que o nome significa dentro da ficção

**"Tropeiros de Aço" não é o jogo: é a irmandade.** É uma companhia de tropeiros do Caminho de
Viamão, marcada pela **ferradura de aço** — o sinal que o Joaquim bate a ferro no mourão e que o
Bando do Corvo persegue. É essa hermandad que o Corvo quer romper, porque só ela decifra as
rotas do ferro da região.

Isso resolve, de uma vez, três coisas:

- **Dá referente ao título.** O jogo é sobre *eles*. O jogador é o último deles.
- **Anuncia as fases seguintes.** "Aço" é o trilho da Fase 2, o cânion de ferro da Fase 10, a
  máquina de Dunkfield Jones. O nome é a promessa de que a história vai lá.
- **Cria o simbolo.** A ferradura é o brasão do jogador, o objeto de prova da Fase 1 e a moeda
  de troca no final. O "fio de aço" que liga o jogo.

### 1.3 A troca de nome no código

O nome aparece hoje em `project.godot`, `export_presets.cfg`, `gerar_exe.py`, `scripts/main.gd`
(2×), `scripts/game_ui.gd` (3×), `data/historia.json` e `LEIAME.md`. O espelho Android é gerado
por `mobile/sincronizar.py` — **não se edita à mão**.

---

## 2. Logline

> O **Bando do Corvo** leva o velho tropeiro **Joaquim** e a **Máquina do Tempo de Dunkfield Jones**
> — e rasga o tempo dos Campos Gerais em dez pedaços. **Chico Léguas**, o último dos Tropeiros de
> Aço, segue os sinais que o mestre deixou pelo caminho, de era em era, até o Cânion Guartelá.

**A frase-manifesto** (a que fica na página da loja e no trailer, e que define o tom):

> *"Tropeiro bom não é o que conhece o caminho. É o que sabe o que fazer quando o caminho muda."*

---

## 3. O protagonista: Chico Léguas

Em todas as dez fases há dois tipos de lugar. Os **pousos** são pontos de parada da trilha, com descanso e retorno após desmaio. Cada pouso deve ter identidade própria, baseada no lugar e na época da fase. Na era ferroviária, as estações cumprem essa função. As **tocas do Corvo** são esconderijos do bando, acessados pela picada. Nelas, Chico Léguas cumpre desafios e segue as pistas de Joaquim para encontrar a próxima toca. A última leva ao confronto e à pista final da fase.

### 3.1 O nome

**Chico** é o diminutivo de **Sebastião** em todo o Brasil — o apelido que o
pai dá, o que o registro anota, o que outro tropeiro usa no caminho. É o nome mais comum do interior
e o mais difícil de fingir.

**Léguas** é uma **unidade de distância** — a légua de 5.570 metros, com que se media estrada.
O apelido vem do ofício, não do acaso: o Chico mede o mundo em léguas. "Faltam duas léguas até
o vau." "A última légua é sempre a pior." Quem pergunta por que ele se chama assim recebe a
resposta que o personagem dá: *"Porque eu conto tudo em légua. Inclusive o tempo."*

> Verificação de colisão: "Chico" não tem conflito de nome próprio. "Léguas" aparece hoje como
> codinome de família no folclore do Maranhão (tamborim de Codó), o que é **próximo tematicamente**
> (codinome de família para quem trabalha na estrada) e **distante** do público-alvo. Nenhuma
> marca registrada relevante.

### 3.2 Quem ele é

- **Idade:** 19. **Aparência:** nunca vemos o rosto dele. O jogador nunca vê o jogador.
- **Ofício:** tropeiro de segunda geração. Pai foi peão de tropa; avô foi tropeiro. Ele já
  rodou Viamão–Sorocaba duas vezes e conhece o caminho de cor — **o que torna tudo pior**, porque
  o caminho que ele conhece vai deixar de existir.
- **Habilidade:** lê rastro. É o que o Joaquim ensinou. Antes de qualquer arma, ele tem um olho.
- **Defeito:** conhece o caminho **tão bem** que no primeiro capítulo ele duvida do próprio
  conhecimento. A viagem no tempo é, literalmente, a prova de que ele não sabe tudo.
- **O que ele quer:** achar o Joaquim. **O que ele tem:** o caderno de tropeiro, uma ferradura
  de aço e a coragem teimosa de quem é teimoso por herança.
- **Ele não sabe:** o que a máquina é, o que o Corvo quer, e que a companhia de tropeiros vai
  deixar de existir.

### 3.3 A voz

Regra dura: **o Chico fala pouco e fala curto.** O jogo inteiro é sobre um homem que sabe o
caminho — o que torna tudo pior, porque o caminho que ele conhece vai deixar de existir.

| | |
|---|---|
| **Comprimento** | 1 a 8 palavras. Raramente uma frase inteira. |
| **Grau** | Registro de tropeiro do interior: "você", mas "tu" com os mais velhos. Nunca gíria de cidade. |
| **Pronome** | **Um pronome fixo por personagem.** É a régua de registro: o Chico diz "você"; a mula (se falar) não diz nada; o Corvo usa "tu" com desenho de intimidade que ele não tem; Joaquim, que escrevia para o Chico, escreve em "você". |
| **Tom** | Prático, seco, meio irônico. Ele não se emociona em voz alta — ele anota. |
| **O que ele nunca faz** | Não explica o que está sentindo. Não faz discurso. Não diz "preciso fazer algo". |
| **O que ele faz** | Constata. Corrige o interlocutor. Regra. |

**Reaction lines** — o banco que roda o jogo inteiro. Escritas no registro acima:

> "Já vi." · "Não vi." · "Falta muito." · "Volta." · "Isso é o mato. Não é o caminho." ·
> "Achei." · "Aqui é o ferro." · "Arre." · "Não era esse." · "Era esse." · "Segue." ·
> "Espera." · "Cuidado." · "Vem cá." · "Mudo." · "Melhor assim." · "Não deu." · "Deu." ·
> "Fica aí." · "Já passou."

**As duas regras de ouro da voz:**

1. **A reaction line nunca explica a mecânica.** Ela é o humor do personagem, não o tutorial.
   A mecânica se ensina no item (ver §6.3) e no diário (§6.4).
2. **Ele nunca é irônico sozinho.** O humor dele é **contra alguém** — o Corvo, a mula, a
   estrada. Ironia sem alvo vira sarcasmo, e sarcasmo cansa.

**Monólogo interno** — no padrão do *Kentucky Route Zero*, partitura de ação interna, presente,
5 a 8 palavras, sem adjetivo:

> *(Chico suspira, e imagina uma caneca de água.)*
> *(Chico conta as pernas da mula, e perde a conta.)*
> *(Chico escuta o mato, e o mato escuta de volta.)*

### 3.4 Joaquim

**O mestre. A voz de toda a história.** Cativeiro do Bando do Corvo, usa a astúcia para deixar
marcas, objetos e recados escondidos pelo caminho — a carta, as páginas do diário, os sinais de
propósito.

- **Idade:** 62. **Rosto:** o do jogo — cacheado, chapéu desabado. Ele é o único que o jogador vê.
- **O que ele sabe:** as rotas secretas dos Campos Gerais, as rotas de ferro, e — no final
  secreto — que escondeu a máquina de Dunkfield Jones anos antes.
- **A mentira:** diz ao Corvo que as tropas que carregam dinheiro da feira dormem em **Jaguariaíva**.
  Ganha tempo e salva as tropas. Isso fecha o círculo do final.
- **A voz dele:** frases longas, densas, cheias de instrução. Ele é **professor**; o Chico é
  **aluno**. A diferença de registro entre os dois é metade do charm do jogo.

### 3.5 O Bando do Corvo

O antagonista nunca aparece no jogo inteiro — e é por isso que ele é o pior vilão possível.

- **O Corvo** (chefe): o motivo de tudo. Na Fase 10 é o **Comandante Corvo**, de pé ao lado da
  máquina, de poncho preto. Antes disso é um vulto, um assobio noturno, um bilhete pregado a faca,
  um barraca onde ele esteve minutos antes.
- **Os homens do Corvo:** vigias e salteadores (já prontos) viram guardas de cada fase, com a
  mesma lógica de cone de visão e barulho.
- **O moço do bando:** o mais novo, que olha o Joaquim com pena. Continua sendo uma semente: pode
  ser o aliado do final secreto.

### 3.6 Dunkfield Jones

Só aparece no final secreto: um homem alto, de sobretudo empoeirado, óculos de latão e um
relógio de bolso no coleto. A máquina é **dele** — caiu na região num teste de salto e foi o
Joaquim quem a escondeu para que não caísse em mãos erradas.

O nome é **inglês deliberado**: uma peça importada num mundo que não tem fábrica. Não há
colisão registrada; a Steam retorna 0 resultados para "Dunkfield Jones".

---

## 4. A abertura

### 4.1 Tela de título

```
        TROPEIROS
        DE AÇO

    O Caminho das Tropas
```

Sem parágrafo. Sem resumo de história. O fundo é uma **folha de rota impressa**, apagada pela
escuridão, e o clique em "Começar" **acende a folha** — que é a primeira coisa que o jogador lê.

### 4.2 A folha de rota — a abertura de verdade

> É uma **capa de rota** de tropeiro: o formulário impresso que acompanha a tropa. Documento
> burocrático, não narração. Define o mundo, o ofício, a economia e o mistério **em uma tela**,
> sem uma linha de exposição.

> ---
>
> **COMPANHIA DE TROPAS DO CAMINHO DE VIAMÃO**
> *Capa de Rota nº 14 — Início da Temporada*
>
> **Portador:** Chico Léguas
> **Tropa:** sete muares e uma mula de carga
> **Carga:** charque, feijão, fumo, sal
> **Destino:** Jaguariaíva — **nove léguas** *(e daí, até Sorocaba)*
> **Per intermediary:** pousos de Ponta Grossa, Santana do Iapó, Piraí
>
> *(caminho: Itararé → Ponta Grossa → Santana do Iapó → Piraí → Jaguariaíva)*
>
> **Instruções ao portador:**
> 1. A carga não se abre. A carga é a confiança de quem pagou.
> 2. O ferro da ferradura se marca a ferro, e não a lápis. Fica para o outro achar.
> 3. Quem não conhece o caminho, para no pouso e espera. Não se inventa caminho na mata.
> 4. Se a água subir, **espere**. A monção passa. Sempre passa.
> 5. A **muda** do tempo não é asunto de tropeiro. Não é assunto de ninguém. Siga a marca.
>
> **Observações do capitão:**
> *"Se encontrar um homem alto, de sobretudo empoeirado e óculos de latão, não converse.
> Ele não é desta estrada. Ninguém nesta estrada fala inglês."*
>
> *Castro, 14 de março — o capitão não assinou.*

**A última linha é o gancho.** Um formulário de 1871 que fala inglês, e o homem que fala inglês
não é desta estrada. É a **Máquina** e é o **Dunkfield Jones**, ditos por um documento
burocrático, sem uma palavra de ficção científica.

**Por que funciona:** a técnica é a do *Kentucky Route Zero* — o jogo abre com um regulamento de
posto de gasolina, prosa burocrática que define o tom. E a do *Firewatch* — o tutorial chega
**disfarçado de conversa mundana** ("so what's wrong with you?"), não de pop-up.

> *O regulamento do KRZ, literal:* "1. No open flames near the gasoline. 2. No consumption of beer
> or spirits on the premises. 3. In case of sudden darkness, do not panic. Relax. Count backwards
> from five. 4. Strictly limit time spent in the basement to fewer than three minutes of every
> hour." — e logo depois, uma única linha de stage direction: "An old hound in a straw hat. Both
> have seen better days." É assim que o jogo apresenta o protagonista: **sem nome**.

**O que a folha ensina, sem uma linha de tutorial:**

| A folha ensina | Como |
|---|---|
| Que o jogo é sobre tropeirismo real | A capa de rota existe |
| Como se lê o rastro | Instrução 2 (ferradura marcada a ferro) |
| Que a paisagem muda e por quê | Instrução 5 (a monção) |
| Que existe um forasteiro | "Observações do capitão" |
| O vocabulário (tropa, portador, carga, monção, pouso) | Todo o formulário |
| O objetivo | "Destino: Jaguariaíva — nove léguas" |

**O formato da folha não é o de um formulário qualquer** — é o formato de um documento de
companhia real, e cada rota tem a sua. Os quatro modelos que a pesquisa leu em jogos que fazem
isso, e que valem para as outras nove capas (uma por fase):

| Modelo | Quem usa | Como é por dentro |
|---|---|---|
| **Regulamento** | *Kentucky Route Zero* | Lista numerada de proibições, com humor seco |
| **Catálogo de museu** | *KRZ* ("A Lula Chamberlain Retrospective") | Parágrafo curatorial em prosa, com nome dapiecesa e a curadora |
| **Programa de teatro** | *KRZ* (The Entertainment) | Elenco com pontos, direção, e um papel marcado "Uncredited" |
| **Ficha de boarding** | *Outer Wilds* | Recado do guia + instrução de sintonia ("tune into 102.3") |

O **"capa de rota" é o modelo do jogo** — e ele é único: um documento que é ao mesmo tempo
**ordem de serviço, contrato de risco e mapa**. O Corvo vai deixar capas de rota também, com a
letra mudada e a assinatura do capitão que o jogador reconhece. **A cada fase, a capa envelhece
um pouco mais** — o papel amarelece, a tinta muda, e a assinatura some.

### 4.3 O texto de abertura (a versão em prosa, para a página da loja e o trailer)

> *Nos Campos Gerais, o tempo nunca correu em linha reta. Mas agora, alguém quebrou o relógio.*
>
> O velho **Joaquim**, o último grande conhecedor das rotas secretas dos Campos Gerais, foi
> capturado pelo infame **Bando do Corvo** — inimigos jurados dos Tropeiros de Aço.
>
> Eles descobriram a **Máquina do Tempo de Dunkfield Jones** e estão rasgando a linha do tempo para
> executar um plano que o jogo não revela logo. Ninguém sabe exatamente o que querem alterar. Mas
> uma coisa é certa: **Joaquim é a chave para tudo**.
>
> Você assume o comando de **Chico Léguas**. De bota firme e olhar afiado, sua missão é seguir o
> rastro dos bandidos e recolher as pistas que Joaquim, mesmo cativo, consegue deixar para trás.
>
> Mas há um problema: a máquina está descontrolada. Ao fim de cada trecho, o pulso temporal
> dispara — e arrasta você para outra época... ou para outra dimensão.

### 4.4 As técnicas de abertura — com o literal de cada uma

A pesquisa leu 16 aberturas em dumps de string, não em resenhas. As que valem copiar, com o
texto exato de cada uma:

| Técnica | Jogo | Literal | O que o Tropeiros de Aço faz |
|---|---|---|---|
| **Documento burocrático como abertura** | KR0 | "THESE ARE THE RULES: 1. No open flames near the gasoline…" | A **folha de rota** (§4.2) |
| **Prólogo em prosa datada** | Firewatch | "1980 — It's a Thursday night and Julia is four hours late. She doesn't call." | O **diário do Joaquim**, com a data da fase |
| **Dois registros simultâneos** | Life Is Strange | Narração seca do pesadelo + diário em caps de adolescente ("I GOT ACCEPTED INTO BLACKWELL ACADEMY.") | A folha de rota (1871) + a voz do Chico (hoje) |
| **O objeto fala em 1ª pessoa** | Sable | "The mask leaves me with a cold, lonely feeling." | A **ferradura** e o **livro de contas** descrevem o que o Chico sente |
| **Wordmark de 3 palavras como tutorial** | Oxenfree | "Tuning in…" | O verbete do diário que abre a fase |
| **Regra em duas linhas simétricas** | Disco Elysium | "This is a White Check.\nYou may retry it." / "This is a Red Check.\nIt can not be retried." | A regra do HUD: **dourado** (dá para repetir) / **vermelho** (não dá) |
| **O manual é a interface** | Tunic | "Missing 1 page. Return to seek another path." | A **página que falta** do diário é uma página que falta |
| **O vazio é diegético** | Tunic | Slots não preenchidos aparecem como "???" | As fendas não descobertas são "???" no diário |
| **Cartão imitando formato institucional** | KR0 / Heaven's Vault | Catálogo de museu, programa de teatro, ficha de embarque | A capa de rota, uma por fase (§4.2) |
| **A linha de abertura nomeia a resistência** | Dandara | "Dandara's actions will not be forgotten," | "As ferraduras de aço não se perdem." |
| **O tagline fecha com o nome do jogo** | Brothers | "…they must be… Brothers." | "…isso é o que faz um Tropeiro de Aço." |
| **Tutorial disfarçado de conversa** | Firewatch / Disco | "so what's wrong with you?" / "The Tutorial Agent gives new players unsolicited advice." | O **peão** que dá dica sem ser tutorial |
| **Abertura como uma frase truncada** | Outer Wilds | "…Aaand we're recording! Ahem." | A folha de rota **começa no meio**, como se fosse a 14ª de uma pilha |
| **A nota do HUD dá a direção** | KR0 | "(From Márquez Farm) Get back on sixty-five heading north, then take the first right after the artificial limb factory." | O **objetivo** (§6.3) |
| **O jogo sem fala escreve a prosa na loja** | INSIDE | "Hunted and alone, a boy finds himself drawn into the center of a dark project." | O §4.3 é esse texto |

**E o que a pesquisa provou que NÃO existe** (para ninguém planejar em cima de memória):

- O *Firewatch* **não expõe o texto dos cartazes de segurança** — é imagem, não string.
- O *Journey* **não tem prosa de abertura**: o tutorial é um desenho de controle, e o único texto
  longo é a letra dos créditos (em línguas mortas). **Zero texto é técnica.**
- O *INSIDE* tem **um único `TextMesh`** em todo o jogo, e é cifrado. O cenário é o texto.
- O *Disco Elysium* **não tem** "WHO ARE YOU?", nem "A Lone Wolf" como tela, nem botões
  "Persuade"/"Try Again". A tela real é **arquetipo + "criar o seu"**.
- O *Dandara*, o *Rime*, o *Oxenfree*, o *Sable* e o *Heaven's Vault* **não têm** a prosa de
  abertura que se costuma lembrar. O que se lembra é sempre o **cartão de área** — a legenda de
  quadro que abre cada região.

**O card de área é a lição.** O *Dandara* abre cada região com uma legenda pintada: *"The Salt was
once in a beautiful peace… but like cancer, a golden idea grew."* O jogo **não tem tela de
título** — ele abre no **cartão da primeira região**. Para o Tropeiros de Aço, o equivalente é
exato: **a folha de rota É a tela de título.** Não há "tela de título" e depois "abertura" — há
uma folha de papel com o nome do jogo em cima, e o clique em "Começar" **acende a folha**.

---

## 5. A carta do Joaquim

A carta é a **primeira coisa que o jogador lê de verdade** e faz três jobs ao mesmo tempo:
(1) estabelece a situação, (2) ensina as regras do mundo **pela voz do mestre**, (3) entrega a
primeira pista. O formato é o do *Firewatch*: prosa de uma voz, sem legenda, sem tutorial.

> **Carta** · *sem remetente*
>
> *Caminho de Viamão, 14 de março de 1871.*
>
> *Se esta carta chegou até você, é porque eu não voltei. Sou eu, Joaquim, o velho tropeiro que
> te ensinou a ler o caminho.*
>
> *O bando do Corvo me levou na descida da coxilha. São quatro, e o chefe usa poncho preto. O
> Corvo. Eles se escondem em tocas no meio da mata, longe da estrada, e mudam de toca toda noite.
> Se me pegarem — e já me pegaram — vou deixar em cada toca uma página deste diário. Cada página
> vai dizer onde fica a toca seguinte.*
>
> *Usa o que eu te ensinei, que é o que ninguém te vai ensinar de novo:*
>
> *Os **marcos de pedra** da beira do caminho contam a estrada de cem em cem metros. Use-os.*
> *O bando marca a entrada das tocas com **fita vermelha** e o caminho com **marcas de facão** nos
> mourões. Mas também amarra **fitas falsas** para enganar quem vem atrás. **Só a pista certa
> separa uma da outra.** Não confie no que se vê. Confie no que a página diz.*
>
> *E uma coisa que eu nunca disse a ninguém, e digo a ti porque é a tua vez: se a **ferradura**
> aparecer marcada a ferro, não é o bando. É a nossa ferradura, é a companhia. Se a marca estiver
> do lado errado do mourão, é o Corvo — e ele está mais perto de ti do que parece.*
>
> *Vai, Chico. Conta as léguas.*
>
> *— Joaquim*

**Mudanças em relação à carta atual, e por quê:**

| Mudança | Motivo |
|---|---|
| A assinatura passa a "— Joaquim" | A voz do mestre é a espinha dorsal do jogo |
| Some o "Caminho de Viamão, outono de 1871" genérico | A data **específica** (14 de março) é a estrutura — como no diário do *Firewatch* e no do *Dredge* |
| Entra "Se a ferradura aparecer marcada a ferro, não é o bando. É nós." | **Estabelece a hermandad "Tropeiros de Aço"** e dá ao jogador a ferramenta que vai usar o jogo inteiro |
| Entra "Confie no que a página diz" | Transforma a pista em contrato de leitura — o tutorial vira relationship |
| Entra "Conta as léguas." | Fecha com o apelido do protagonista |
| some o "Sou eu, Joaquim, o velho tropeiro que te ensinou a ler o caminho" → "que te ensinei a ler o caminho" | A frase "de quem te ensinou" é o que faz o **segundo-persona** funcionar: a carta é dirigida **a você** |

---

## 6. O HUD

### 6.1 A regra

O HUD do jogo é **diegético** e **contextual**: ele mostra **o que o tropeiro carrega**, não
"informação de jogo". Cada elemento tem um referente no mundo:

| Elemento | Referente | Regra |
|---|---|---|
| ♥ ×5 | o corpo do tropeiro | Só aparece quando você está ferido. Some quando cheio. |
| Fôlego (barra) | o fôlego do tropeiro | **Só aparece quando está acabando.** |
| Bússola | o rumo que o tropeiro lê | Mostra **destino e distância em léguas**, não N/S. |
| Relógio | o sol | mostrador. |
| Olho 👁 | o vigia que está te olhando | Contexto, não status. |
| Contador de páginas | o caderno | "Páginas 3 / 10". |

**Técnica de origem:** o HUD do *Outer Wilds* morre quando você olha para o céu; o do *Firewatch*
é só o prompt do botão e some quando o objeto não está no mundo. Aqui: **cada elemento aparece
só quando é necessário e some quando deixa de ser.**

### 6.2 A bússola

Hoje: `N / NE / L / SE / S / SO / O / NO`. **Muda para:**

```
        Jaguariaíva — 9 léguas
```

E, quando a fase muda (da Etapa 13 em diante), a bússola passa a apontar **para a próxima era**,
não para o norte:

```
        Caminho dos Trilhos — o trilho de ferro
```

**Por quê:** a técnica é a do *Firewatch* — a bússola como **texto diegético**, nunca "bússola:
norte". E a unidade em **léguas** amarra o HUD ao ofício do personagem. Quando o rumo fica
claro, o jogador não precisa de letra nenhuma.

### 6.3 O painel de objetivo

Hoje: `Pista: esconderijo 3` + 5 linhas. **Muda para uma linha, verbo + objeto**, no padrão do
*Firewatch* (`Find the source of the smoke`):

```
  Procurar a ferradura marcada
```

> **Encontre a fita verdadeira.** · **Siga as marcas de facão.** · **Sobe o ribeirão.**

Três regras:
1. **Verbo + objeto**, uma linha. Nunca "Objetivo".
2. **O objetivo é o que o jogador faz agora**, não o nome de um lugar.
3. A pista completa vive no **diário** ([Tab]), como no *Outer Wilds*: o log dá contexto, não instrução.

**O formato da nota do KRZ, que é o melhor modelo para isso** — a direção vem com a origem, entre
parênteses, e é uma instrução de navegação falada:

> *(From Márquez Farm) Get back on sixty-five heading north, then take the first right after the
> artificial limb factory.*

Em português, o mesmo formato:

```
  (Da casa do Zé Espora) Volte pela estrada de cima,
  e vire na ferradura partida.
```

O "Pista: esconderijo 3" sai. Entra isso: **uma linha, entre parênteses a origem, e o verbo
primeiro.**

### 6.4 O diário — *Diário de Tropeiro*

O diário deixa de ser "o diário do Joaquim" (uma lista de páginas ilustradas) e vira **o caderno
de bordo do Chico**, com o diário do Joaquim dentro dele. São **cinco abas**, cada uma com autor
e voz próprios:

| Aba | O que é | Formato |
|---|---|---|
| **Bordo** | as anotações do Chico, datadas | `TÍTULO — DATA` + 1 parágrafo em 1ª pessoa |
| **Cartas** | as páginas do Joaquim | papel dobrado, tinta antiga |
| **Pistas** | direções que alguém deu ao Chico | `(Do Posto do Capataz) Sobe a ladeira, vira na pedra que cai, e desce até o ribeirão.` |
| **Campo** | o caderno de campo (os bichos) | já existe, mantém |
| **Pinturas** | as 10 obras do Joaquim | já existe, mantém |

**As entradas de "Bordo" seguem o formato do *Dredge*** — cabeçalho com a data, corpo em 1ª
pessoa, parágrafo curto:

> **Bordo — 14 de março de 1871**
>
> Peguei a folha de rota com o capataz. Nove léguas até Jaguariaíva, e o tempo fechou de manhã.
> O Joaquim sumiu na coxilha. Vou contar os marcos e ver onde param as fitas.

**As entradas de "Pistas" seguem o padrão do *Kentucky Route Zero*** — a fonte entre parênteses
no começo. É o tutorial mais barato que existe: uma linha de texto, zero UI nova, zero pop-up.

> **Da Capataz de Ponta Grossa**
>
> *Desce pro ribeirão e não segue a estrada; a estrada tem olho. A mata é que tem memória.*

**Por que cinco abas e não uma:** a pesquisa foi clara sobre a armadilha — **nenhum** dos jogos
analisados (Outer Wilds, Firewatch, Dredge, Hades, KRZ) usa "sidebar de categorias" do tipo
*Locações / Personagens / Tecnologia*. Isso vira índice morto. O que funciona é **o fio de pistas
entre entradas**, e cada documento com **a sua voz**. O *Hades* resolve do mesmo jeito: o Codex
não é enciclopédia, é o caderno do **Charon**, que tem opinião e ironia.

### 6.5 O que "novo" significa

Do *Outer Wilds*: **"novo" é ícone + cor, nunca palavra.**
- **Exclamação verde** na entrada = tem texto novo que você não leu.
- **Asterisco laranja** no cartão = tem mais a descobrir ali.
- E, **dentro** do cartão, uma frase gentil em laranja: *"Tem mais pra descer aqui."*

Do *Death Stranding*: o marcador de "importante" é **animado e diegético** — fios dourados
atrás da linha. **Aqui:** a página do Joaquim que dá a pista do capítulo seguinte tem **a tinta
mais fresca**. Sem escrever "OBRIGATÓRIO".

Do *Outer Wilds* também: **os estados negativos são ditos, não escondidos.**
`Já está na mochila.` · `Não cabe na sela.` — em vez de o item sumir.

### 6.6 O menu de acessibilidade

Sem "sem HUD". **Por escopo, com interruptores separados** (o padrão do *Outer Wilds* e do
*Death Stranding 2*):

| Interruptor | O que faz |
|---|---|
| **Tamanho do texto** | Auto / Normal / Grande |
| **Notificações do diário** | Liga/desliga o aviso de página nova |
| **Dicas no diário** | Liga/desliga as conexões entre entradas (o "fio de pistas") |
| **Prompts de botão** | Liga/desliga os "[E] para…" |
| **Voz da narração** | Liga/desliga a narração em voz alta |

O botão de dica é **desligável** — o jogo dá o controle de quanto guidance o jogador quer.

---

## 7. O salto temporal

### 7.1 A transição (o que o jogador vê)

1. **Coleta da pista final.**
2. **O pulso** — a tela vibra, o som distorce (relógio acelerado + apito de trem), um clarão
   azul/dourado engole o cenário.
3. **Tela de transição** — uma frase curta do Chico reagindo + o contador temporal girando até
   travar na próxima época.
4. **A fase se monta** — o mundo é gerado de novo (nova semente) e o jogador entra.

**As frases do Chico** (as cinco do roteiro atual, revisadas):

> Fim da Fase 1: *"O tempo apertou o passo e o ar mudou de gosto... agora é ferro que canta. Vem, Joaquim!"*
> Fim da Fase 2: *"A água tá subindo pro teto... essa máquina do Dunkfield Jones virou os Campos Gerais do avesso!"*
> Fim da Fase 3: *"Essa fenda tá quente... o velho passou por aqui faz pouco. Segura o chapéu, Chico!"*
> Fim da Fase 6: *"O vento aqui corta até aço... mas eu conheço essas pedras de longe. Segura firme, Joaquim!"*
> Fim da Fase 9: *"O céu rasgou em cima do Guartelá. Acabou a corrida, Bando do Corvo — dessa vez ninguém foge!"*

**Regra de escrita:** cada frase tem **três tempos** — a constatação (o que mudou), a leitura
(tropeiro: o que isso significa), e o **chamado ao mestre** (o nome do Joaquim no fim). É a
mesma estrutura em todas, e por isso soam como a mesma boca.

### 7.2 A máquina

A **Máquina do Tempo de Dunkfield Jones** é um artefato instável. O Bando do Corvo a usa; ela
abre **fendas** que mudam o tempo e o espaço. O jogador vai atrás do bando, e no fim de cada fase
é arrastado pelo rastro energético da máquina para a próxima época.

**As regras do salto, como o jogador as aprende:**

- A máquina **abre fendas** que mudam o tempo e o espaço.
- Cada salto do Corvo deixa **microfendas** escondidas na mata (§8).
- A máquina precisa de **calibração** — as cinco engrenagens das fendas são os fragmentos do
  calibrador de Dunkfield Jones (é a condição do final secreto).
- O Joaquim **mentiu para o Corvo** sobre Jaguariaíva. Isso é o que fecha o arco.

---

## 8. As dez fases

Cada fase tem: cenário, época, clima, o que é preciso fazer, a pista de Joaquim, o chefão e (em
5 delas) uma fenda oculta.

**Cada fase é um mundo de 2,5 km com 10 tocas e 10 desafios.** Chico percorre a trilha inteira
vencendo os 10; só então chega ao fim da fase e salta para a próxima, que recomeça com mais 10
desafios. São 100 desafios no jogo todo.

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

### 8.1 A espinha dorsal de uma fase

1. **Chegada** — o jogador entra na fase num ponto de entrada; a máquina dispara.
2. **Trilha** — os 2,5 km da fase; a pista de Joaquim (a mesma gramática de marcos, fitas, passos) leva de toca em toca.
3. **As 10 tocas e os 10 desafios** — um desafio por toca, com o tema da época; o desafio da era (§8.3) entra no meio deles.
4. **Fenda (opcional)** — em 5 fases, escondida no cenário (§8.2).
5. **Chefão** — o combate.
6. **Pista final** — o objeto que Joaquim deixou, que dispara o salto.
7. **Salto temporal** — a transição para a fase seguinte.

### 8.2 As cinco fendas ocultas

Como a máquina está instável, cada salto do Corvo deixa **microfendas temporais** escondidas na
mata. Em **5 das 10 fases**, o jogador pode explorar o cenário para encontrar uma fenda, que
surge em **1 de 3 esconderijos possíveis**.

**Os sinais (decisão de 17/12/2026):** os **vaga-lumes voando de ré** aparecem **nos 3
esconderijos**, visíveis de longe (60 m ou mais), para o jogador perceber que há algo ali. Só
**um** tem a fenda de verdade. O **tique-taque abafado** e as **faíscas azuladas** aparecem
**só onde a fenda está**: é o que separa o lugar certo dos falsos. Resolvida a fenda, os
vaga-lumes dos 3 lugares se apagam. Cada fenda resolvida anota no Bordo: *"Engrenagem N de 5."*

Ao atravessar a fenda, o tempo da fase congela e Chico vai para a **Dimensão dos Puzzles**: um
espaço suspenso entre eras, com engrenagens flutuantes, neblina dourada e fragmentos de mapas
antigos. Resolver o enigma devolve Chico à fase com:
- **uma Dica Extra de Gameplay** (atalho, fraqueza do chefão ou segredo do cenário);
- **um Cartão de Curiosidade Histórica**, salvo no *Diário de Tropeiro*.

| Fase | 3 possíveis esconderijos | Enigma | Dica | Curiosidade histórica |
|---|---|---|---|---|
| 1 | Capão de mato atrás de fogueira apagada; carroça quebrada na picada; cocho de sal abandonado | **Equilíbrio da Bruaca** — distribuir sal, charque e ferramentas igualmente na cangalha | Momento exato de esquivar do Zé Espora | O Caminho de Viamão: 442 km, sete seções, o trecho de Itararé a Jaguariaíva tinha 9 léguas |
| 3 | Atrás de uma imbuia oca; sob cortina de cipós; círculo de pedras na clareira | **Trilha das Pedras** — girar peças de rocha para reconectar um caminho ancestral | Atalho seguro antes do primeiro confronto | O Peabiru: uma rede de caminhos de mais de 3.000 km ligando o Atlântico aos Andes |
| 5 | Atrás de queda d'água na mata ciliar; sob raízes de figueira; gruta atrás de juncos | **Pedras da Correnteza** — sequência de sons e brilhos para acalmar o redemoinho | Plataformas que não afundam | A travessia do Iapó e o nascimento de Castro |
| 7 | Fresta entre dois arenitos; sob pinheiro solitário; atrás de moita de caraguatá | **Sombras de Pedra** — posicionar espelhos para projetar a silhueta na parede | Ponto fraco das armas a vapor | Os arenitos de Vila Velha, esculpidos por milhões de anos |
| 9 | Tronco de araucária caído; monte de pinhas congeladas; toca de pedra na cerração | **O Relógio Congelado** — engrenagens de latão na ordem certa | Padrão secreto da batalha final | As geadas moldaram a araucária, o pinhão e o modo de vida tropeiro |

### 8.3 O desafio da era de cada fase

Toda fase tem **10 desafios, um por toca**. A tabela abaixo é o **desafio da era**: a mecânica
própria da época, que tempera os 10 (aparece em uma ou mais tocas e no caminho entre elas).

| Fase | Desafio da era |
|---|---|
| 1 | Os 10 desafios já prontos, um por toca |
| 2 | **Tempo** — achar o momento em que a locomotiva passa |
| 3 | Reaproveita o desafio "achar objetos" |
| 4 | **Orientação com gravidade mudando** |
| 5 | **Atravessiar na cheia** — a cheia do Iapó já existe |
| 6 | **Furtividade em área construída** |
| 7 | **Escalar/trepar** |
| 8 | **Andar de telhado em telhado** |
| 9 | **Não escorregar** |
| 10 | **A luta final** |

**Regra de ouro:** o desafio da era de cada fase é **um** mecanismo que já existe no jogo, tweakado.
Nenhuma fase inventa uma mecânica nova do zero.

---

## 9. O conteúdo educativo

O jogo mistura aventura e conteúdo educativo, **sempre dentro da história**. O material abaixo
está verificado — é o que entra nas páginas educativas, nos cartões de curiosidade e nas fichas
de campo. É o que o jogo ensina **por ter o que ensinar**.

### 9.1 Fatos para as páginas educativas

**A rota (§ Fase 1).** O Caminho das Tropas foi aberto em **1731** por Cristóvão Pereira de Abreu,
dos Campos de Viamão (RS) até Sorocaba (SP), passando por Lapa, Palmeira, Ponta Grossa e Castro.
Tinha **67 léguas, cerca de 442 km**, divididas em sete seções — e a seção de Castro a Ponta
Grossa era a pior: no **Passo do Taboão** era preciso construir ponte. Entre **1830 e 1869**
passaram pela rede **1.608.189 animais**, média de **49.235 por ano**, em **2.929 tropas** registradas.
No fim da década de 1870, cerca de **5% do capital circulante do Brasil** estava aplicado em
negócios de carga e gado. A **Feira de Sorocaba** — onde o *Largo das Tropas* virou a Praça 9 de
Julho — foi parada obrigatória até **abril de 1897**.

**O rio (§ Fase 5).** "Iapó" vem do tupi *yapó* ("rio de raízes") ou do tupi-guarani *igapó*
("rio que alaga"), em referência às suas enchentes — a maior registrada foi em **1937**. Saint-Hilaire
registrou "rio do vale ou do pântano". Foi no **vau do Iapó** que as tropas atravessavam; a rua
que se formou em Castro em volta do vau ficou conhecida como **"Rua das Tropas"**.

**A cidade (§ Fase 8).** Castro nasceu por volta de **1704** como pouso de tropeiros. Virou
freguesia de **Sant'Ana do Iapó** em **1774** e vila em **1789**. O nome é homenagem a
**Martinho de Melo e Castro** (1716–1795), ministro dos Negócios Ultramarinos. É a "Cidade Mãe"
do Paraná.

**O cânion (§ Fase 10).** O Cânion Guartelá fica entre **Castro e Tibagi**, tem cerca de **30 km**
de extensão e **450 metros** de desnível, e foi esculpido pelo **Rio Iapó** na Escarpa Devoniana.
A lenda mais aceita da origem do nome: um morador avisou o vizinho — *"Guartelá"* — de um ataque
imminente ("guarda-te-lá"). O **Parque Estadual do Guartelá** foi criado em **1992**.

**A araucária (§ Fase 9).** A *Araucaria angustifolia* está criticamente ameaçada: restam menos
de **2%** da mata original, e os Campos de Cima da Serra estão entre as áreas mais degradadas.
A **gralha-azul** enterra pinhões para comer depois e esquece a maioria — é a principal agente
da regeneração da floresta, e virou lenda: **a plantadora de araucárias**.

**O ferro (§ Fase 2).** A **Estrada de Ferro Paranaguá–Curitiba** foi construída entre **1880 e
1885** e cruzou a Serra do Mar com túneis e engenharia **belga** — a inauguração foi
em **2 de fevereiro de 1885**, cf. o centenário das RFF. A **Companhia Ferroviária São
Paulo–Paraná** (bitola métrica) foi a responsável pelo avanço até Castro, e a **Ponte do Iapó**
— estrutura metálica sobre treli — é de **1932**.

**A fazenda (§ Fase 6).** A **Fazenda Capão Alto**, em Castro, teve suas sesmarias doadas em
**1704** a Pedro Taques de Almeida e seus filhos, e é registrada como uma das **paragens do
movimento tropeirista** — tombada pelo Patrimônio Cultural do Paraná. "Capão" é mata fechada
preservada no meio dos campos: topônimo típico dos Campos Gerais.

**O tempo do rio (§ Fase 5).** **Monção** era o período do ano em que os rios estavam cheios e a
navegação fluvial era possível — as expedições fluviais dos bandeirantes percorriam mais de
3.500 km do Paraná e do Paraguai. Daí a regra da folha de rota: *"Se a água subir, espere. A
monção passa."*

### 9.2 O vocabulário (fonte: Priberam, Aulete, Dicio, Wikipédia)

Tudo abaixo é **literalmente** o que o jogo deve usar:

| Palavra | O que é |
|---|---|
| **tropeiro** | Condutor de tropas de carga ou de gado. Also **arrieiro**, **bruaqueiro**, **recoveiro**, **almocreve**. |
| **tropa** | Caravana de bestas de carga ou manada de gado. Also **comitiva**, **cavalhada**. |
| **peão** | Condutor de tropa ou serviçal de estância; amansador de cavalos e burros. |
| **récua** | Fileira de bestas de carga umas atrás das outras. E, por extensão, **a água que vai à frente da récua, servindo de guia** — por isso o primeiro animal da fila é quem "acha" o caminho. |
| **cangalha** | Armação de madeira para a besta levar carga dos dois lados. |
| **bruaca** | Saco de couro que vai no lombo da mula. Daí "bruaqueiro". |
| **bocó** | Bolsa ou saco levado a tiracolo, de boca aberta e sem tampa. É o inventário do Chico no jogo (tecla [I]); a bruaca fica para a carga da mula. |
| **azémola / azémela** | Besta de carga. (Figurado) cavalgadura velha e estropiada. |
| **baia** | Divisória para o cavalo na cavalariça. |
| **arrieiro** | De "arre", a interjeição que se usa para instigar os animais a andar. |
| **monção** | Período em que os rios estão cheios e se pode navegar. |

> ⚠️ **Não usar "troia" como cavalo.** Confirmado em Priberam, Aulete e Dicio: "troia" é a cidade
> grega ou o "cavalo de Troia" (infiltrado) — **nunca um animal de carga**. Para cavalo de carga:
> **azémola** ou "besta de carga".

**A palavra-chave é "tropa", não "comitiva".** "Tropas" no dicionário é "caravana de bestas de
carga"; "comitiva" é "pessoas que acompanham alguém em viagem". O jogo usa **tropas** para os
animais e **cavalhada** quando precisa desempatar no leitor. *(Cuidado: em Portugal, "os meus
tropas" são amigos — em pt-BR o calco não existe, mas a ambiguidade existe para quem lê.)*

**A hierarquia de cena que o dicionário já entrega** (e que preenche cada cenário):

| Papel | Quem é | O que faz |
|---|---|---|
| **Tropeiro** | O Chico | Manda. Decide o pouso. Responde pelo caminho. |
| **Peão** | O peão do tropeiro | **Lida com os cavalos.** Não decide nada — amansa, monta, guia no descampado. |
| **Capataz** | O capataz do pouso | Carrega a carga. Não pega no lombo. |
| **Tropa alheia** | Quem passa na estrada | Não é de ninguém aqui. Fala pouco, some. |

> O **"arre!"** é a reaction line do tropeiro — literal, porque "arrieiro" vem da interjeição
> "arre". Vale mais que "vamos!". E o **"uai"** é mineiro, não paranaense: o Chico não fala "uai".
> O repertório dele é **"arre"**, **"eia"**, **"oxe"** (só no Rio), **"tô indo"**, **"deixa"**.

**O que a mula faz e o que o peão faz é a mesma coisa — e é por isso que a mula é a personagem
que o Chico respeita.** O dicionário diz: peão é "condutor de tropa ou serviçal de estância".
Se o Chico confia em alguém na estrada, é o peão — não o capataz, não a tropa alheia.

### 9.3 Registro pt-BR — o checklist de QA

**Regra 1 — "tu" é geograficamente correto no Paraná.** O paranaense está na zona do "tu": no
Sul (sudoeste e oeste do Paraná, RS, SC) o "tu" culto pode ser mais frequente que o "você". Mas
se usar "tu", os oblíquos vão **antes** do verbo: *"eu te digo"*, nunca "digo-te". E **"cê/ocê" é
oralidade — não entra em texto escrito**.

**Regra 2 — "-te" é sempre erro, não regionalismo.** A *Fobia* (que é brasileira e escrita por
brasileiros) tem "esforça-te" e "esconde-te" na página de loja: em pt-BR é "esforça-se" e
"esconde-se". Erro de clítico é sintoma de texto traduzido.

**Regra 3 — tradução de referência cultural, não de sentido.** Do dump pt-BR do *Firewatch*:
"DUI checkpoint" → **"blitz"**; "blow a .10" → **"estoura o bafômetro"**. É a regra para todo
vocabulário estrangeiro que entrar no jogo.

**Regra 4 — menus em imperativo informal, substantivo curto.** Do mesmo dump:
"Escolhe um espaço de save para começar", "Novo Jogo", "Continuar", "Configurações". E **"salvar"**
em pt-BR de jogo — nunca "guardar" (em Portugal "guardar" é o save; no Brasil "guardar" é
prender).

**Regra 5 — "recado", não "nota".** Do mesmo dump: *"Note from Teens"* → **"Recado das
adolescentes"** em pt-BR, "Nota" em pt-PT.

**Regra 6 — um personagem regionalizado por vez.** A pesquisa de localização documenta o erro
clássico: gíria forçada. No jogo do Chico, o **registro de tropeiro é o dele**; os tropeiros da
estrada têm o registro de tropeiro; o Corvo tem o registro dele. Um personagem por registro.

**Regra 7 — o degrau certo de coloquialidade.** Do *ARIDA*: "e de quebra", "equipamentos cegos de
nada servem!". Nem "além disso", nem gíria pesada.

**Regra 8 — 30% de caracteres a mais que o inglês.** O truque da Steam: traduções em pt-BR saem
~30% mais longas. Todo painel de HUD precisa de folga.

**Regra 9 — a voz da direita é a voz da esquerda.** O HUD do *Outer Wilds* usa duas cores: laranja
= o objeto da linguagem, vermelho = erro. Aqui: **dourado = o que é do tropeiro, vermelho = o que
é do Corvo.** Nunca outro.

**Regra 10 — "apagar" no pt-BR coloquial é mais forte que "kill".** A pesquisa de localização do
*Max Payne* registra o caso: em pt-BR, **"apagar" pode significar matar**. Se o jogo usar
"apagar" no sentido de apagar uma luz, um rastro ou uma conta, o jogador vai ler errado. **No
jogo, "apagar" é sempre luz.** Para matar, o jogo diz **"matar"**, **"derrubar"**, ou — no
registro do Chico — **"não deu"**.

**Regra 11 — "você" não tem gênero, e isso é ferramenta, não problema.** A monografia do
*Monster Prom* mostra que a solução do jogo foi **neutralizar**: quando o original obriga a
escolher entre masculino e feminino, o pt-BR reescreve sem gênero. No jogo: **"você é o melhor
tropeiro do caminho"** (nunca "o melhor tropeiro" para um NPC de gênero incerto). O **HUD
inteiro é neutro** — "Pagina %d / %d" não "Página", "Salvar" não "Salvo".

**Regra 12 — a voz de 1870 não é pt-BR de hoje nem pt-PT.** É uma **terceira coisa**, e ela tem
precedente brasileiro: *A Investigação Póstuma* (Mother Gaia Studio) é um jogo brasileiro
escrito num **português propositalmente rebuscado**, interpretado por Rodrigo Lombardi — não
é pt-BR de jogo traduzido, é **diálogo literário escolhido**. O Tropeiro de Aço faz o mesmo com
1870: **"me conceda", "o caminho graueja", "faz-se assim"** — mas sempre legível, e **só nas
páginas do diário e nas cartas**, nunca na fala do Chico, que é de agora e é seco.

**Regra 13 — a legenda tem orçamento de tela.** A análise das legendas de *Batman: Arkham City*
lembra que cada bloco tem limite de caracteres por segundo e de tempo na tela; por isso a
tradução literal quebra. Toda reescrita de legenda precisa **caber na UI**. E **verifique se a
palavra existe em pt-BR antes de calcar** — "instalação" (de "install") não é o que o brasileiro
chama de prédio.

**Regra 14 — dublagem é prazo, não polimento.** Se o jogo um dia for falado: as vozes são
gravadas **antes** do jogo fechar (só com o diálogo, sem imagem), e **o mercado é um só** — o
brasileiro não aceita voz de Portugal (é por isso que jogo não-brasileiro, como *Nutri Ventures*,
é dublado no Brasil). **O texto do jogo precisa estar fechado antes de gravar.**

### 9.4 Caderno de campo

O jogo já tem 6 bichos no caderno (garça, curucaca, quero-quero, jararaca, marimbondo, onça-
pintada) e ganha os de cada fase. **Tatu, seriema e veado-campeiro** entram na fila.

### 9.5 O que o jogo brasileiro já fez — e o espaço vazio

O jogo já tem predecessores no Brasil. Vale saber quais, porque cada um já resolveu uma parte
do que o Tropeiro de Aço resolve — e um deles deixou **exatamente o buraco que este jogo preenche**.

| Jogo | O que já resolve | O que falta |
|---|---|---|
| **ARIDA / ARIDA 2** | Sertão do séc. XIX, o sol como metrônomo do capítulo, humor sobre o sistema ("equipamentos cegos de nada servem!") | É **3ª pessoa** |
| **Brasil Assombrado: Arquivo 01** | **1ª pessoa**, fazenda brasileira, "mais de cem anos", dublado em pt-BR | Não tem tropa, não tem estrada |
| **South America Gold Rush** (ex-*Bandeirantes*, Argo Games) | **Liderar um grupo com profissões** — o bandeirante como gerente de gente | É o séc. XVII, é sobrevivência, não é estrada |
| **Pedro of Brazil** | A janela histórica exata (1822–1870), dublado | Não é 1ª pessoa |
| **Visagens** | Brasil de 1915, sertão, vaqueiro | É 3ª pessoa |
| **A Investigação Póstuma** | **Português rebuscado de propósito**, falado, brasileiro | Não tem o ofício |
| **The Great River Trail** (itch, 1855) | Rio como estrada, troca de carga, **"mantém a tripulação alimentada"** | É o Mississipi, não o Paraná |

**O espaço vazio, escrito assim:** *nenhum jogo brasileiro colocou o **tropeiro como gerente de
tropa em 1ª pessoa**, com a tropa como economia — comprar e contratar animais e carroças — e
com o caminho como o adversário.* Isso é o Tropeiro de Aço.

**As duas regras que saem dos vizinhos:**

1. **O NPC tem estado, não frase.** A crítica mais dura ao *Dandara* foi "os personagens sempre
   falam a mesma coisa". O NPC do jogo — o peão, o capataz, o pouso — **muda o que diz conforme
   o que aconteceu**: se a mula mancou, se a carga chegou, se o Corvo passou.
2. **O objeto diegético é a âncora da história.** O diário do *Distortions*, a câmera da *Fobia*,
   os documentos do *Brasil Assombrado*. Para o tropeiro, os objetos são: **o livro de contas**,
   **a procuração**, **o bilhete de troca** — e a **ferradura**, que é o item que carrega a lição.

**E o lugar onde olhar antes de publicar:** o **itch.io** é o berçário do jogo brasileiro de nicho
(e o lugar onde o *século XIX* aparece: a tag "19th-century" tem o *The Great River Trail* — 1855,
rio Mississippi, "troca carga, embarca passageiros e mantém a tripulação alimentada" — e o
*Peaks of Yore*, aventura de escalada em 1887). A Steam não é o lugar onde o jogo de nicho
aparece primeiro.

---

## 10. Final, final secreto e Novo Jogo+

### 10.1 O final normal (Fase 10)

O **Comandante Corvo** cai; o Joaquim é libertado; a máquina se estabiliza — mas não para. Ela
está chamando alguém.

### 10.2 O final secreto

**Condição:** ter resolvido **as 5 fendas**, antes de derrotar o Comandante Corvo **ou depois,
voltando às eras** (§10.2.2). Ao encaixar a quinta engrenagem, a cena abaixo toca; o Corvo não
precisa ser vencido de novo.

> *O zumbido da Máquina baixa até virar um tique-taque calmo. As cinco engrenagens flutuam do alforje do Chico, giram uma vez no ar e se encaixam no núcleo. Uma fenda dourada, firme como porta de casa, se abre.*
>
> *Sai dela um homem alto, de sobretudo empoeirado, óculos de latão e um relógio de bolso no coleto.*
>
> **Dunkfield Jones:** *"Cinco fragmentos. Achei que a trilha ia engolir todos."*
>
> **Joaquim:** *(ajeitando o chapéu)* *"Eu avisei o senhor, seu Jones. Tropeiro velho não esquece caminho, nem quando ele rasga o tempo."*
>
> **Chico:** *"Joaquim... o senhor conhecia esse homem esse tempo todo?"*
>
> **Dunkfield Jones:** *"Minha máquina caiu aqui num teste de salto, muito antes de você nascer. Seu amigo me ajudou a escondê-la. Esta terra dobra o tempo: os caminhos das tropas se cruzam aqui desde antes de haver estrada."*
>
> **Dunkfield Jones:** *(olhando o Corvo caído)* *"O Comandante não queria roubar nada. Queria **desfazer**. Sem tropa e sem feira, a ferrovia nunca teria o dinheiro para chegar. Sem ferrovia, o mundo dele não acabaria."*
>
> **Joaquim:** *"Por isso eu menti pra ele sobre Jaguariaíva, menino. Um tropeiro que engana o ladrão salva mais gente que um que luta com ele."*
>
> **Chico:** *"Então a máquina me chamou por causa disso?"*
>
> **Dunkfield Jones:** *"Chamou, por causa disto."* *(Aponta a ferradura no peito do Chico. Ela brilha fraco.)* *"A máquina reconhece a trilha de quem a carrega. Não fui eu quem escolheu você, rapaz. Ela escolheu."*
>
> *Jones estende um relógio de aço gravado com o símbolo dos Tropeiros.*
>
> **Dunkfield Jones:** *"Ela costuma chamar uma vez por geração. Se o tempo sair dos trilhos de novo, o relógio vai bater diferente. Aí você saberá que chegou a hora."*
>
> *A fenda se fecha. O relógio dá uma batida firme. A tela escurece.*

**O gancho:** a última linha deixa a máquina aberta. No Novo Jogo+ o relógio de aço bate em momentos aleatórios nas fases, o que pode virar pista para uma continuação.

**O plano do Corvo (decisão de 16/12/2026):** impedir que a ferrovia chegue aos Campos Gerais, porque o Bando só vive enquanto existirem tropas e estradas de mula. O dinheiro das tropas da feira paga o ferro dos trilhos; a mentira do Joaquim sobre Jaguariaíva salvou essas tropas. A ferradura é o "fio de aço" que a máquina reconhece, e é por isso que ela chama o Chico.

#### 10.2.1 As pistas do final secreto, plantadas nas Cartas

O plano e o Jones não são revelados do nada: cada Carta do Joaquim (`carta.texto` de cada fase) ganhou um parágrafo curto, antes do caminho. Na primeira jogada parecem tempero; depois do final secreto, o jogador percebe que estavam todas lá. O Joaquim nunca diz o plano inteiro (o Corvo poderia ler as páginas).

| Fase | Pista na Carta (voz do Joaquim) |
|---|---|
| 1. Caminho de Viamão, 1871 | *Uma coisa me incomoda, rapaz: ele não quer o dinheiro das tropas para gastar. Quer que ele não chegue aonde vai. Ainda não entendi por quê.* |
| 2. Caminho dos Trilhos, 1901 | *Vi um mapa dobrado no bolso do Corvo, com uma linha de ferro desenhada de Ponta Grossa para baixo. Estava riscada a carvão, de ponta a ponta.* |
| 3. Caminho de Peabiru, 1701 | *Este chão é mais velho que tropa, que estrada, que tudo. Esta terra dobra o tempo, e a máquina sabe disso. Não foi por acaso que ela nos trouxe justo para cá.* |
| 4. Furnas do Espelho, 1884 | *Vi o Corvo num espelho, e o reflexo dele sorria. Dizia baixinho: "Sem tropa que pague, não tem trilho. Sem trilho, não tem fim para nós."* |
| 5. Corredeiras do Iapó, 1935 | *Vi as tropas paradas na outra margem, esperando a água baixar. O dinheiro que elas levam um dia vira trilho de ferro. Que não passe na mão errada.* |
| 6. Muros de Capão Alto, 1760 | *Os fazendeiros daqui vendem muita mula para a feira. Se a feira some, some o ferro que ainda nem nasceu. O Corvo pensa no tempo como quem corta uma corda.* |
| 7. Arenitos de Vila Velha, 1820 | *Escutei na pedra um tique-taque que não é do Corvo: um relógio de bolso, velho, batendo calmo. Conheço esse som. Foi com ele que tudo começou.* |
| 8. Vila Nova de Castro, 1899 | *Num jornal, a data da inauguração da linha estava circulada a tinta. Ele quer chegar antes dessa data. Quer que a ferrovia nunca saia do papel.* |
| 9. Bosque da Geada Negra, 1953 | *A geada parou um relógio velho preso numa araucária. Mesmo parado, ele aponta o rumo. Tem coisa que o tempo não consegue apagar.* |
| 10. Paredões do Guartelá, 1871 | *Se juntaste as cinco peças do calibrador, a máquina vai te escutar. Há um homem do outro lado dela, e ele não é teu inimigo.* |

A Fase 7 é a única que aponta para o Jones (o tique-taque que volta no final). A Fase 10 só faz sentido pleno para quem resolveu as 5 fendas.

**No jogo (16/12/2026):** a cena acima está na lista `CENAS_FINAL_SECRETO` do `main.gd` (11 cenas, a última é a carta do Joaquim) e as pistas estão nos `historia*.json`. Falta ouvir/jogar e aprovar os textos, e decidir se o moço do bando aparece atrás do Jones, sem falas.

#### 10.2.2 O aviso no certificado e o Mapa das Eras (decisão de 17/12/2026)

Quem termina a Fase 10 sem as 5 fendas vê, no certificado, uma linha que mostra o que ficou
para trás e abre o caminho de volta. **Texto-rascunho** (o usuário precisa aprovar):

> *A máquina zumbe fora de compasso, como quem espera peças que ficaram pelo caminho.*
> *Faltam {N} engrenagens: {lista de fases}.*
> `[Voltar às eras]`  `[Continuar]`

- O aviso **não** fala do "relógio de aço": esse relógio só existe depois que o Jones o entrega.
  Quem fala é a máquina, que o jogador já conhece.
- Com **uma** engrenagem faltando: *"Falta uma engrenagem: {fase}."*
- Quem tem as 5 não vê o aviso.
- **Mapa das Eras:** lista as fases vencidas, cada uma com a engrenagem que falta (acesa ou
  apagada). Escolher uma fase monta o mundo dela, com os mesmos sinais de longe do §8.2. A
  quinta engrenagem encaixada toca o final secreto ali mesmo.

### 10.3 O que o final destrava

- **Modo Novo Jogo+ (Traje Tropeiro Temporal)**
- **Galeria completa do Diário de Tropeiro**

---

## 11. A estrutura dos dados

```
data/
  fases.json      # as 10 fases: época, semente, paleta, clima, props, chefão, fenda
  historia.json   # o conteúdo de cada fase: narração, desafio, recompensa, página
  obras.json      # as 10 pinturas (título + texto) — a ilustração de cada página
  pistas.json     # a gramática das pistas por fase
```

**Regra:** o `main.gd` lê a fase atual e monta o mundo a partir dela. Nenhum `if` de nome de fase
espalhado pelo código: quem decide "como é a fase 4" é o `fases.json` e o gerador de fase.

---

## 12. O que a etapa 12 mexe no código

| Onde | O quê |
|---|---|
| `project.godot` | `config/name` → "Tropeiros de Aço"; `config/description` |
| `export_presets.cfg` | `product_name`, `company_name`, `file_description`, `export_path` |
| `gerar_exe.py` | nome do EXE: `TropeirosDeAco.exe` / `TropeirosDeAcoBasico.exe` |
| `scripts/game_ui.gd` | tela de título (logo, subtítulo), **folha de rota**, HUD (bússola, objetivo, diário), certificado final |
| `scripts/main.gd` | alerta de segunda janela, `_journal_clue`, `_clue_lines`, `_journal_cards`, `_caderno_text` |
| `data/historia.json` | `title`, `carta` (nova), `diario.titulo` (as 10 páginas), `resgate`, `final_completion` |
| `mobile/sincronizar.py` | nome do APK (o espelho Android é **gerado**, não editado) |
| `LEIAME.md` | nome, título da janela, caminho do EXE |

**Depois de mudar, sempre:** rodar o autoteste (`--selftest`), o bench (`--bench`) e as capturas,
como manda o `caminho-das-tropas/CLAUDE.md`. Comparar com o baseline (neste notebook o autoteste
**já falhava em 7 testes** antes de qualquer coisa).

---

## 13. Fontes

### Nome e branding
- [pt.wikipedia — Doraemon (tabela de filmes)](https://pt.wikipedia.org/wiki/Doraemon) · [en.wikipedia — Nobita and the Steel Troops](https://en.wikipedia.org/wiki/Doraemon:_Nobita_and_the_Steel_Troops) · [TMDB 88625 pt-BR](https://www.themoviedb.org/movie/88625?language=pt-br) · [en.wikipedia — New Steel Troops (2011)](https://en.wikipedia.org/wiki/Doraemon:_Nobita_and_the_New_Steel_Troops_~Winged_Angels~) · [TMDB 137227 pt-BR](https://www.themoviedb.org/movie/137227?language=pt-br)
- Steam Store Search API (0 resultados para "Tropeiros de Aço", "Steel Troopers", "Dunkfield Jones", "tropeiro") · [itch.io search](https://itch.io/search?q=Tropeiros+de+A%C3%A7o) · [OpenLibrary](https://openlibrary.org/search.json?q=%22Tropeiros+de+A%C3%A7o%22) · [INPI — busca de marcas](https://busca.inpi.gov.br/pePI/) · [RPI de marcas (pdf)](https://revistas.inpi.gov.br/pdf/marcas1921.pdf) · [DOESP 16/07/2021](https://www.escavador.com/diarios/5220255/DOESP/suplementos/2021-07-16?page=6)
- [pt.wikipedia — Caminho das Tropas](https://pt.wikipedia.org/wiki/Caminho_das_Tropas) · [Atlas Digital da América Lusitana (UnB)](https://lhs.unb.br/atlas/index.php?title=Caminho_das_Tropas) · [Memória do Transporte](https://memoriadotransporte.org.br/galeria/caminho-das-tropas/) · [CIPA/Dias de Oliveira — "O Caminho das Tropas" (pdf)](https://www.cipaheritagedocumentation.org/wp-content/uploads/2018/11/Dias-de-Oliveira-O-Caminho-das-Tropas.pdf)
- Naming: [Game Developer — "How to name a video game in 5 steps"](https://www.gamedeveloper.com/business/how-to-name-a-video-game-in-5-steps) · [Game Developer — "Naming your game"](https://www.gamedeveloper.com/business/naming-your-game) · [Steam — Dandara](https://store.steampowered.com/app/612390/Dandara_Trials_of_Fear_Edition/) · [Fobia](https://store.steampowered.com/app/1298140/Fobia_St_Dinfna_Hotel/) · [Momodora](https://store.steampowered.com/app/428550/Momodora_Reverie_Under_the_Moonlight/) · [Estrada Real - Caminho das Almas](https://store.steampowered.com/app/4278530/Estrada_Real__Caminho_das_Almas/) · [Google Play — limite de nome](https://support.google.com/googleplay/android-developer/answer/9859152) · [App Store — App Name](https://developer.apple.com/help/app-store-connect/reference/app-information/app-name/)

### História (fatos do §9.1)
- [UEPG — Dicionário Histórico dos Campos Gerais: "Caminhos de Tropas no Paraná – século XIX"](https://www2.uepg.br/dicion/caminhos-de-tropas-no-parana-seculo-xix/) · [pt.wikipedia — Tropeiro](https://pt.wikipedia.org/wiki/Tropeiro) · [pt.wikipedia — Caminho das Tropas](https://pt.wikipedia.org/wiki/Caminho_das_Tropas) · [pt.wikipedia — Feira de Sorocaba](https://pt.wikipedia.org/wiki/Feira_de_Sorocaba)
- [pt.wikipedia — Peabiru](https://pt.wikipedia.org/wiki/Peabiru) · [Caminhos do Peabiru (Governo do Paraná)](https://www.caminhosdopeabiru.pr.gov.br/Pagina/Conheca) · [BBC Brasil — traçado do Peabiru](https://www.bbc.com/portuguese/articles/cy5qlk75k4no)
- [pt.wikipedia — Rio Iapó](https://pt.wikipedia.org/wiki/Rio_Iap%C3%B3) · [IBGE — Histórico de Castro](https://cidades.ibge.gov.br/brasil/pr/castro/historico) · [UEPG — Rio Iapó e Rio Tibagi na narrativa de Saint-Hilaire](https://www2.uepg.br/dicion/saint-hilaire-e-os-rios-iapo-e-tibagi/) · [P1News — a "Rua das Tropas" e o vau do Iapó](https://p1news.com.br/local/a-historia-da-principal-rua-da-cidade-dr-jorge-xavier-da-silva/) · [Romaguera Netto — *O vau do Iapó*](http://www.caminhodosul.blogspot.com/2011/12/normal-0-21-false-false-false-pt-br-x.html)
- [pt.wikipedia — Castro (Paraná)](https://pt.wikipedia.org/wiki/Castro_(Paran%C3%A1)) · [Portal do Cidadão de Castro — Curiosidades](https://castro.atende.net/cidadao/pagina/curiosidades) · [Patrimônio Cultural do PR — Centro Histórico de Castro](https://www.patrimoniocultural.pr.gov.br/Pagina/181-II-Centro-Historico-de-Castro)
- [pt.wikipedia — Cânion Guartelá](https://pt.wikipedia.org/wiki/C%C3%A2nion_Guartel%C3%A1) · [SIGEP — Canyon do Guartelá (origem do nome)](https://sigep.eco.br/sitio094/sitio094.htm) · [IAT — Parque Estadual do Guartelá](https://www.iat.pr.gov.br/Pagina/Parque-Estadual-do-Guartela-PEG)
- [Patrimônio Cultural do PR — Fazenda Capão Alto (pdf)](https://www.patrimoniocultural.pr.gov.br/sites/patrimonio-cultural/arquivos_restritos/files/documento/2023-02/fazenda_capao_alto.pdf) · [Guia das Artes — Fazenda Capão Alto](https://www.guiadasartes.com.br/parana/castro/fazenda-capao-alto-/)
- [pt.wikipedia — Estrada de Ferro Curitiba Paranaguá](https://pt.wikipedia.org/wiki/Estrada_de_Ferro_Curitiba_Paranagu%C3%A1) · [Memórias Belgas — engenharia na Paranaguá-Curitiba](https://www.memoriasbelgas.com.br/pt-br/efpc/obras-de-engenharia-belga-na-estrada-de-ferro-paranagu%C3%A1-curitiba) · [IHGSC — ponte ferroviária sobre o rio Iapó](https://ihgsc.org/acervo-fotografico/ponte-ferroviaria-sobre-o-rio-iapo-situada-no-municipio-de-castro-estado-do-parana/) · [pt.wikipedia — Companhia Ferroviária São Paulo-Paraná](https://pt.wikipedia.org/wiki/Companhia_Ferrovi%C3%A1ria_S%C3%A3o_Paulo-Paran%C3%A1)
- [The Conversation — o que resta das araucárias](https://theconversation.com/estudo-internacional-destaca-o-que-ainda-resta-das-araucarias-no-sul-do-brasil-234617) · [GSS Eco — a importância ecológica do pinhão](https://www.gss.eco/post/a-importancia-ecologica-do-pinhao) · [Sesc PR — Lenda da Gralha-Azul (pdf)](https://www.sescpr.com.br/wp-content/uploads/2019/03/EntrelendasPR_2edi%C3%A7%C3%A3o_postais_web-2.pdf) · [Governo do Paraná — 50 anos da Geada Negra](https://www.parana.pr.gov.br/aen/Noticia/Ha-50-anos-geada-negra-marcava-fim-de-um-ciclo-e-diversificacao-da-economia-do-Parana)
- [pt.wikipedia — Monções](https://pt.wikipedia.org/wiki/Mon%C3%A7%C3%B5es_(expedi%C3%A7%C3%B5es_fluviais)) · [IHGMS — o cotidiano das monções](https://ihgms.org.br/vc-sabia/como-era-o-cotidiano-das-moncoes-e-dos-moncoeiros-173)
- Dicionários: [Priberam — tropeiro](https://dicionario.priberam.org/tropeiro) · [tropas](https://dicionario.priberam.org/tropas) · [peão](https://dicionario.priberam.org/pe%C3%A3o) · [récua](https://dicionario.priberam.org/r%C3%A9cua) · [cangalha](https://dicionario.priberam.org/cangalha) · [azémola](https://dicionario.priberam.org/az%C3%A9mola) · [almocreve](https://dicionario.priberam.org/almocreve) · [Aulete — tropa](https://www.aulete.com.br/tropa) · [Aulete — tropeiro](https://www.aulete.com.br/tropeiro) · [Dicio — tropeiro](https://www.dicio.com.br/tropeiro/)

### Ofício narrativo
- [Firewatch — dump de localização (Campo Santo)](https://github.com/camposantogames/firewatch_localization) (inclui a tradução pt-BR de fã) · [Outer Wilds — dump de strings](https://hushbugger.github.io/outerwilds/text/lang_en.json) · [Outer Wilds — Ship's Log (wiki)](https://www.outer-wilds.wiki/exploration/outer-wilds-ship-log) · [Kentucky Route Zero — roteiro](https://consolidatedpower.co/~eli/ActI.html) e [notes.xml](https://raw.githubusercontent.com/KostblLb/KRZ_translation/master/sharedassets0/notes.xml) · [KRZ — Ephemera](https://consolidatedpower.co/~donald/zero/Ephemera) · [Tunic — manual decodificado](https://tunic.wiki/books/instruction-booklet) · [Tunic — dump de strings (ru)](https://raw.githubusercontent.com/Lekken/tunic-localization-ru/master/mod/data.unity3d/TextAsset/en-CA_RU.txt) · [Dredge — Journal](https://dredge.wiki.gg/wiki/Journal) · [Sable — Clothing](https://sable.fandom.com/wiki/Clothing) · [Hades — Codex](https://hades.fandom.com/wiki/Codex) · [Death Stranding — Signs](https://deathstranding.fandom.com/wiki/Signs) e [Cuff Links](https://deathstranding.fandom.com/wiki/Cuff_Links) · [Disco Elysium — variáveis de tasks](https://raw.githubusercontent.com/ig4e/disco-elysium-editor/main/game_assets/variables_tasks.json) · [Disco Elysium — tabela de strings (bel)](https://raw.githubusercontent.com/AngryRalef/disco-bel-translation/main/text/original/general-english.json) · [Oxenfree — transcrição](https://oxenfree.fandom.com/wiki/Oxenfree_Transcript) · [Dandara — a escolha da linha de abertura](https://dandara.fandom.com/wiki/Dandara_(Character)) · [Dandara — The Salt](https://dandara.fandom.com/wiki/The_Salt) · [Life Is Strange — roteiro do Ep. 1](https://life-is-strange.fandom.com/wiki/Episode_1:_Chrysalis) · [Brothers — Prologue](https://brothersataleoftwosons.fandom.com/wiki/Prologue) · [RiME — Denial](https://rime.fandom.com/wiki/Denial) · [Heaven's Vault — Strings](https://store.steampowered.com/api/appdetails?appids=774201) · [INSIDE — a placa cifrada](https://inside.fandom.com/wiki/The_Facility) · [ARIDA — página de loja](https://store.steampowered.com/app/907760/ARIDA_Backlands_Awakening/?l=brazilian) · [Distortions](https://store.steampowered.com/app/772500/Distortions/) · [Brasil Assombrado](https://store.steampowered.com/app/4599130/Haunted_Brazil_File_01/?l=brazilian) · [South America Gold Rush (ex-Bandeirantes, Argo Games)](https://store.steampowered.com/app/3233630/) · [Pedro of Brazil](https://store.steampowered.com/app/2558940/Pedro_of_Brazil/) · [itch.io — tag brazil](https://itch.io/games/tag-brazil) · [itch.io — tag 19th-century](https://itch.io/games/tag-19th-century) · [The Great River Trail (nate7312)](https://nate7312.itch.io/the-great-river-trail) · [Peaks of Yore (andosdev)](https://andosdev.itch.io/peaks-of-yore)
- Localização pt-BR: [Malta & Barcelos — *A tradução/localização de videogames* (Tradterm 32, 2018)](https://revistas.usp.br/tradterm/pt_BR/article/view/147040) · [Barcelos & Malta — mapeamento das pesquisa (Belas Infiéis 2020)](https://periodicos.unb.br/index.php/belasinfieis/article/view/27155) · [Silva (UFC) — estado da arte da localização](http://repositorio.ufc.br/bitstream/riufc/36165/5/2018_dis_hmssilva.pdf) · [Cunha (UFJF) — Cyberpunk 2077, monografia](https://www2.ufjf.br/bachareladotraducao/wp-content/uploads/sites/166/2024/04/TCC-Davi-Cunha.pdf) · [Radin (UFU) — Monster Prom, monografia](https://repositorio.ufu.br/bitstreams/6f711a87-8a7f-4493-a029-93ca2714d64c/download) · [Camargo (Tradterm 21, 2013)](https://revistas.usp.br/tradterm/pt_BR/article/view/59363) · [pt.wikipedia — Português brasileiro ("tu" no Sul)](https://pt.wikipedia.org/wiki/Portugu%C3%AAs_brasileiro) · [pt.wikipedia — Dublagem](https://pt.wikipedia.org/wiki/Dublagem) · [OneSky — *Brazilian Portuguese* (não usar português neutro)](https://www.oneskyapp.com/blog/video-game-localization-brazil/)
- Vocabulário e registro (dicionários primários): [Priberam — tropeiro](https://dicionario.priberam.org/tropeiro) · [tropas](https://dicionario.priberam.org/tropas) · [récua](https://dicionario.priberam.org/r%C3%A9cua) · [almocreve](https://dicionario.priberam.org/almocreve) · [arrieiro](https://dicionario.priberam.org/arrieiro) · [recoveiro](https://dicionario.priberam.org/recoveiro) · [peão](https://dicionario.priberam.org/pe%C3%A3o) · [mula](https://dicionario.priberam.org/mula) · [donzel](https://dicionario.priberam.org/donzel) · [comitiva](https://dicionario.priberam.org/comitiva) · [bandeira](https://dicionario.priberam.org/bandeira) · [Aulete — tropa](https://www.aulete.com.br/tropa) · [Aulete — tropeiro](https://www.aulete.com.br/tropeiro) · [Dicio — tropeiro](https://www.dicio.com.br/tropeiro/) · [pt.wikipedia — Tropeiro](https://pt.wikipedia.org/wiki/Tropeiro) · [pt.wikipedia — Feira de Sorocaba](https://pt.wikipedia.org/wiki/Feira_de_Sorocaba)
- Precedente de voz em português: [pt.wikipedia — A Investigação Póstuma](https://pt.wikipedia.org/wiki/A_Investiga%C3%A7%C3%A3o_P%C3%B3stuma) (português rebuscado de propósito, Mother Gaia Studio) · [pt.wikipedia — Enigma do Medo](https://pt.wikipedia.org/wiki/Enigma_do_Medo) · [pt.wikipedia — Nutri Ventures](https://pt.wikipedia.org/wiki/Nutri_Ventures) (dublado no Brasil, não em Portugal)
- Mercado de dublagem: [Folhapress/TConline — demanda por tradução de games](https://tconline.com.br/brasileiros-pedem-traducao-de-games-e-impulsionam-mercado-de-dublagem/) · [Overloadr — 20 anos de localização brasileira](https://www.overloadr.com.br/especiais/reportagens/2015/05/como-brasoft-desbravou-localizacao-de-games-brasileira-ha-quase-20-anos) · [Local Heroes — catálogo de dublagem](https://www.local-heroes.com/games/) · [Locpick — naturalidade do pt-BR em jogos](https://locpick.com/blog/brazilian-portuguese-game-localization-tone-naturalness-player-engagement) · [Iguana — naturalidade pt-BR](https://iguanalocalize.com/brazilian-portuguese-game-localization/)

---

*Documento reescrito em 06/12/2026 para a Etapa 12. Substitui o roteiro de 06/12/2026.*
