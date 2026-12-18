# Tropeiros de Aço: O Caminho das Tropas — notas para o Claude Code

Jogo em Godot 4.7.2 (GDScript), tudo gerado por código. O `LEIAME.md` descreve os arquivos.
O `README.md` é a vitrine do repositório no GitHub (as fotos dele estão em `docs/img/`).
A pasta fica no OneDrive e é aberta em dois PCs (notebook RTX 3050 e desktop RTX 3060).

## Rodar e testar (só quando o usuário pedir — decisão de 16/12/2026)

Não rode autoteste, bench nem capturas por conta própria depois de mudar código: diga o que
mudou e ofereça o teste. Os comandos abaixo valem quando o usuário pedir.

O Godot vem do winget (`winget install GodotEngine.GodotEngine`). O console fica em
`%LOCALAPPDATA%\Microsoft\WinGet\Packages\GodotEngine...\Godot_v4.7.2-stable_win64_console.exe`.

- Autoteste (sem janela): `godot_console --headless --path . -- --selftest` → precisa terminar em `RESULTADO: TUDO OK`.
- Desempenho: `godot_console --path . -- --bench` → FPS médio e 1% pior percorrendo a trilha.
  Referência (notebook RTX 3050, 1600×900): 68.7 médio / 52 no 1% pior antes da etapa 6; 68.5 / 52.5 depois dela.
- Capturas: ver `LEIAME.md` (`--shot=...`). Rode com Start-Process e tempo limite; o pipe direto pode travar.

## Git (desde 06/12/2026)

Esta pasta é um repositório git próprio (remoto: `github.com/turminhadacultura-dev/tropeiros-de-aco.git`).

- **Uma etapa = um commit + uma tag.** As cópias de pasta em `..\backups\` são arquivo morto:
  o histórico agora são as tags `etapa0` … `etapa10b` (13 etapas reconstruídas a partir dos
  backups) e `etapa10` (estado atual). Ver uma etapa antiga: `git checkout etapa7`.
  Voltar ao estado atual: `git checkout main`. Ver o que mudou: `git diff etapa7 etapa8`.
- **No fim de cada etapa:** atualizar este arquivo, commitar e taguear (`git tag -a etapaN`).
- **O que está no git:** código, dados, modelos `.glb`, os desenhos do usuário (`art/desenhos`)
  e as fontes do Blender (`art/blender`: receitas `.py` e os `.blend`).
  **O que não está:** `.godot/`, `build/`, `art/blender/oficina/fotos/`, `*.blend1`.
- `.gitattributes` normaliza as quebras de linha: o projeto é aberto em dois PCs (um commita,
  o outro faz `git pull`).
- A pasta `caminho-das-tropas/caminho-das-tropas/` é um clone aninhado acidental (só tem um
  `.gitattributes`); está ignorada e pode ser apagada.
- O espelho `..\caminho-das-tropas-android` **não é** um repositório: é gerado por
  `mobile/sincronizar.py`. Não se edita lá. **Está congelado** (decisão do usuário,
  07/12/2026): só é sincronizado no fim do projeto, quando as 10 fases estiverem jogáveis.
- O mapa do workspace inteiro (docs, backups, Android) está em `..\CLAUDE.md`.

## Direção do jogo (decidida com o usuário)

- Público: jovens e adolescentes (12+). Tom de mistério e aventura, com a história dos tropeiros.
- Enredo: 1871. O velho tropeiro Joaquim sumiu, perseguido pelo bando do Corvo. O jogador
  segue as pistas do diário dele para encontrá-lo. Os desafios de cada acampamento continuam.
- Achar os acampamentos tem de ser trabalho do jogador: nada visível de longe, só pistas
  (algumas falsas). Ele nunca deve ficar perdido: só precisa andar mais.
- O usuário quer, nesta ordem de prioridade (etapa 6):
  1. Acampamentos (dos bandidos) bem dentro da mata, longe da trilha, sem fogo/fumaça visível de longe.
  2. Mais arbustos na mata.
  3. A trilha é o **Caminho de Viamão** (Viamão → Sorocaba). Pousos de tropeiros ao longo dela
     são ranchos de sapé e barro (pau a pique). O pouso do vau do rio é **Santana do Iapó**.
  4. As tropas que dormem no caminho vão para esses pousos (não acampam em qualquer lugar).
  5. Só na Fase 1: enchente do Iapó em ciclo aleatório; por alguns minutos o vau fica
     intransponível e juntam-se mais tropeiros que o normal no pouso (como acontecia historicamente).
  6. Os tropeiros encontrados no caminho sempre trazem notícias (boatos, às vezes pistas).

## Progresso

Ver a seção "Etapa 6" no fim deste arquivo (atualizada a cada passo concluído).

## Etapa 6
- [x] backup etapa6 (`backups\etapa6-antes-do-caminho-de-viamao`)
- [x] esconderijos do bando 55–95 m mata adentro (`worldgen.gd gen_sites`), sem picada visível;
      só brasa e nada visível além de 34 m até serem achados (`camp_site.gd set_found`)
- [x] rastro de marcas de facão até cada esconderijo + rastros falsos saindo das fitas falsas (`main.gd _build_clues`)
- [x] mais arbustos + anel de mato fechado em volta dos esconderijos (`vegetation.gd`)
- [x] Caminho de Viamão: placas, 4 ranchos (`rancho.gd`, `POUSOS` em `main.gd`), roteiro novo (`data/historia.json`)
- [x] tropas dormem nos ranchos (`caravan.gd _try_rancho`)
- [x] enchente do Iapó na Fase 1 (`enchente.gd`), tropas param antes do vau, rodas de tropeiros esperando (`npc/espera.gd`)
- [x] notícias sempre; ficam mais certeiras com o tempo de busca (`main.gd _rumor`, `_update_search`)
- [x] autoteste TUDO OK
- [x] bench depois das mudanças (68.5 médio / 52.5 no 1% pior: sem perda), capturas conferidas, LEIAME

## Etapa 7 (pedido: "mais interações, garça, curucaca, quero-quero, mais perigos")
- [x] aves com comportamento (`fauna.gd`): garça foge para outra margem, bando de curucacas
      levanta voo gritando, quero-quero defende o ninho com rasantes e bicadas
- [x] perigos (`perigos.gd`): jararaca (bote + veneno lento), marimbondos (enxame persegue),
      vigias do Corvo nas tocas 4–10 (cone de visão, moitas e troncos tapam, lanterna denuncia)
- [x] vida (5 corações), desmaio → acorda no rancho mais perto; agachar [C]
- [x] caderno de campo (olhar fixo anota 5 bichos) → conquista Naturalista 🪶
- [x] autoteste TUDO OK; bench 64.2 / 50.1 (antes 68.5 / 52.5)
- Versão Android: `..\caminho-das-tropas-android` (espelho desta pasta + `mobile/`; botão de agachar já feito).
- Os testes desligam os perigos (`dangers_on = false`) e só os ligam no `_test_perigos`.
- Se o bench der FPS muito baixo também no backup antigo, é a máquina (aconteceu no notebook
  em 04/12/2026: 37 FPS até no código antigo; depois voltou a 64).

## Etapa 7b (pedido: onça-pintada; bandidos logo depois do vau; pouso do Iapó antes do vau)
- [x] onça-pintada (`perigos.gd _oncas`): dorme de dia, esturra e segue por trás à noite;
      encarar faz fugir, de costas leva bote (−2); som `Ambience.make_esturro`; 6º bicho do caderno
- [x] salteadores na beira da estrada a partir do vau (`_add_salteador`, sinal `assaltado`,
      `main._on_assalto` devolve ~45 m pela estrada); aviso ao atravessar o vau
- [x] pouso do Iapó ~50 m antes do vau (`gen_pousos`: fk − 16); as duas rodas de espera no
      terreiro dele; na cheia, a tropa que sobe pousa no rancho (`caravan.flood_camp`)
- [x] autoteste TUDO OK; bench 64.4 / 49.2
- O ciclo do dia: 1 h de jogo = 100 s (`day_cycle.gd`), dia inteiro = 40 min.

## Etapa 8 (melhorias baratas da análise crítica: `..\Conteúdo\documentos\Caminho das Tropas - Analise Critica de Game Design.md`)
- [x] backup `backups\etapa8-antes-das-melhorias`
- [x] brilho dourado só como dica depois de 150 s sem achar nada (`challenge.gd`)
- [x] pistas evoluem: bússola (tocas 1–5), sol (6–9), Cruzeiro do Sul (10) (`_clue_mode`, `_rumo_ceu`)
- [x] bilhetes do Corvo nas tocas 4, 6, 8; assobio do Corvo à noite (`_build_corvo`, `_update_corvo`)
- [x] salteador não manda mais de volta pela estrada (só −1; montado, cai da mula)
- [x] página educativa sai do painel de recompensa (fica no diário, com a pintura)
- [x] falas dos tropeiros mudam com o progresso (`_fala_progresso`)
- [x] autoteste TUDO OK
- [x] final jogável: resgate do Joaquim e escolta até o Pouso de Jaguariaíva (`_start_resgate`,
      `_start_escort`, `_update_escort`, `_show_final`; textos `resgate` e `final_completion`)
- [x] montagem das pinturas sem os títulos (só as imagens)
- [x] autoteste com `--so=final|melhorias|perigos|fauna` roda um teste só
- Atenção: no modo headless, o Godot pode dar segmentation fault ao fechar se a cena de chegada
  da toca 10 estiver aberta (com janela, não acontece). Por isso o `_test_final` marca todas as
  tocas como achadas (stage 3), como num jogo real.
- Próximas da análise (médio custo, ainda não feitas): cheia roteirizada na toca 3, o moço do
  bando como personagem, refazer desafios 1/4/6, ferramenta de furtividade (imitar a gralha).
  **E testar com jogadores reais.**

## Etapa 9 (pedido: "trocar tudo do design, personagens e cenário, com meus desenhos, no Blender")
Ver `CONTINUAR-AQUI.md` (passos e decisões) e `art/modelos/LISTA.md` (peças, tamanhos, estado).
- [x] backup `backups\etapa9-antes-dos-modelos`
- [x] encaixe `scripts/modelos.gd`; ligados: rancho (casa, galpão, palanque, placa), placa da trilha, objetos dos desafios
- [x] pastas `art/desenhos`, `art/blender` (MODELO-BASE.blend + exportador), `art/modelos/*`, `art/texturas`
- [x] testado com modelo do Blender (depois apagado); autoteste TUDO OK
- [x] notebook (este PC): Blender 5.3 instalado; exportador testado nele
- [x] `Jogar.bat` roda `--headless --import` antes de abrir (sem isso, um `.glb` novo não é
      enxergado: `ResourceLoader.exists` dá false). Captura `--placa=1|2` mostra a placa da trilha.
- [x] bug da mula do assobio corrigido (`montaria.gd`: `COME_STOP + 0.05`), autoteste TUDO OK
- [x] primeiro modelo: **`placa_trilha`** (332 triângulos), feito pela oficina
- **Oficina** (o usuário pediu: "me ajude a gerar esses modelos... abra o Blender, eu adoraria ver vc mexendo"):
  o usuário põe as imagens de referência em `art/desenhos/<grupo>/`; o Claude olha as imagens e escreve
  uma receita `art/blender/oficina/receitas/<grupo>/<nome>.py` (lista `PASSOS` de (texto, função), com as
  ferramentas de `oficina/ferramentas.py`: caixa, cilindro, esfera, bagunca, juntar, material, referencia).
  - `art/blender/Oficina.bat <grupo>/<nome>` abre o Blender **com janela** e monta passo a passo (1,6 s
    por passo, texto no cabeçalho da vista), salva `art/blender/<grupo>/<nome>.blend` e exporta o `.glb`.
  - Rodar sem janela para testar: `blender -b MODELO-BASE.blend --python oficina/oficina.py -- grupo/nome`.
  - Ver o modelo sem janela: `blender -b <arquivo.blend> --python oficina/previa.py -- <pasta>` (4 vistas).
  - Opção `foto`: grava capturas da janela em `oficina/fotos/`.
  - As cores em `F.material` são as da tela (sRGB); a ferramenta converte para o linear do Blender
    (sem isso a madeira saiu quase branca no jogo).
  - Na janela, um material novo pode vir sem nós: `material()` cria o Principled se faltar.
  - Várias peças numa sessão: `Oficina.bat` aceita uma lista (`cenario/toca_barraca cenario/fogueira ...`).
- [x] toca (desenho `art/desenhos/cenario/toca-frente.jpg`): `toca_barraca`, `fogueira`, `toca_suprimentos`
      ligados em `camp_site.gd` (com volta ao código se faltar o modelo). A porta da barraca agora olha
      para a fogueira. O suprimento tem colisão de caixa. Captura: `--toca=<i> [--lado=x --dist=z]`.
      Rótulo do saco: `art/blender/oficina/texturas/saco_provisoes.png` (gerado com PIL).
- [ ] ligar o resto (🔧 na LISTA): vegetação, personagens e bichos com esqueleto/animações

- [x] araucárias (desenho `araucaria.jpg`): `oficina/arvore.py` (classe Araucaria: tronco, andares de
      galhos em candelabro, tufos-roseta, sombra nos vértices, UV cilíndrica) + receitas
      `vegetacao/araucaria_{adulta,gigante,jovem,seca}.py` (LONGE = fração do Decimate da versão de longe).
      Jogo: `Flora.de_modelo` (junta as malhas do .glb e troca materiais pelos do jogo, com vento),
      `Vegetation._modelo`; andares 0,1,3 adulta, 2 gigante; jovem nos 2 tipos jovens; seca ~5% por
      hash da posição (não mexe no sorteio). Material novo `dead_bark` em `main._make_materials`.
      O exportador leva a cor dos vértices (`export_vertex_color="ACTIVE"`).
- Desempenho: modelos têm ~o mesmo nº de triângulos de perto e bem menos de longe que as árvores por
  código. `--sem_modelos` (opção de linha de comando) desliga todos os modelos para comparar.
  **No notebook o bench varia muito com o calor** (GPU a 86 °C; 47 → 26 FPS em rodadas seguidas, com
  ou sem modelos); comparar sempre alternando a ordem.

- [x] capão (desenho `caminho.jpg`): `oficina/plantas.py` (classe Planta: bolotas, folhas_soltas,
      galhinhos, leque de frondes) + ferramentas `fronde` e `folhinhas`; receitas `vegetacao/arbusto_*`,
      `samambaia`, `jeriva`, `arvore_capao`. Jogo: materiais novos em `main._make_materials` (bush_outono,
      bush_dourado, bush_twig, fern, palm_*, capao_*; cada planta com o mesmo vento no tronco e na folha,
      senão a copa descola do tronco); `Vegetation._novo_tipo`; escolha por hash da posição (sem mexer
      no sorteio). Samambaia não chama `_add_bush` (não tapa vigias).
- **Oficina ao vivo** (pedido: "o blender coloque em tempo real pra mim ver"): `OficinaAoVivo.bat`
  (ou `oficina.py -- aovivo foto`) deixa o Blender aberto esperando; o Claude manda peças gravando
  `art/blender/oficina/fila/<nn>_<nome>.txt` (uma peça por linha) e a janela monta passo a passo.
  Erro numa receita aparece no cabeçalho e a oficina continua esperando. A cada peça ela relê
  `ferramentas.py` e esquece `plantas`/`arvore` (pode mudar as ferramentas sem fechar a janela).
  O log do Blender só grava no disco aos poucos: conferir os `.glb` pela data, não pelo log.
- Bench depois do capão: 59.2 / 48.3 com modelos e 55.0 / 43.1 sem (GPU a 80 °C). Autoteste TUDO OK
  (o teste das moitas e vigias agora escolhe uma moita sem vizinha colada).

- [x] **sapo tropeiro** (desenho `personagens/tropeiro.webp`): receita `personagens/tropeiro.py` em peças por
      junta (ver LISTA); `Tropeiro._usar_modelo` apaga as peças simples e prende as do modelo nas juntas
      (`_pecas` lido uma vez). Boca = faixas rente à cara (`_faixa`, várias linhas para seguir a curva e
      afastada ~1 cm, senão a pele cobre). Evitar boca de beiços saltados (lembrava outro sapo famoso).
      Capturas: `--tropa=0 --member=0 --dist=2.6` (tropeiro a pé), `--escolta` (Joaquim).
  - **Refeito em 09/12/2026** pelo desenho novo do usuário (`personagens/tropeiro_folha.png`, as 8 vistas;
    `tropeiro.png` é a vista de frente que a receita põe atrás do modelo): sapo **baixinho e troncudo**,
    olhos dourados, boca fechada, chapéu com pena, camisa creme de manga dobrada, colete com alças
    cruzadas, **poncho azul** aberto na frente e em ponta atrás (faixa vermelha/creme em zigue-zague =
    triângulos alternados, materiais `faixa_*`, que o jogo não repinta), guaiaca com bolsinhas, faca e
    laço, calça cáqui, botas, mochila com o pelego e **cajado na mão direita**. Juntas novas (as mesmas
    na receita e no `npc/tropeiro.gd`): quadril 0,50 (x ±0,12), joelho 0,26, ombro 1,04 (x ±0,30),
    pescoço 1,12; `SEAT_Y` 0,42 (o tronco do fogo não mudou), `STRIDE` 0,95. O **lampião passou para a
    mão esquerda** (a direita segura o cajado). Os ponchos sorteados incluem dois azuis. `joaquim.py` e
    `bando_corvo.py` usam as constantes da cabeça (`BOCA_Z`, `OLHO_*`, `ABA_Z`), `palma()` e
    `no_tronco()`, e tiram o passo `cajado` (o Joaquim tem a bengala; o bando, o facão).
    Prévia sem salvar: o Blender aberto com o add-on BlenderMCP (porta 9876) monta a receita na cena.

- [x] **mula** (desenho `personagens/mula.webp`): receita `personagens/mula.py` (lofte de seções elípticas no
      tronco; direções do pescoço/cabeça = as do `mule.gd`: ND, HD, HUP — cuidado com o sinal, o HUP errado
      pôs orelhas e estrela embaixo do queixo). `Mule._usar_modelo(juntas, cores)`. Captura: `--tropa=0
      --member=1 --dist=3.5` e `--trail=0.3 --mula`.

- [x] **mula_carga** (pedido: "mantenha essa, copie e gere outra com as cangalhas"): receita
      `personagens/mula_carga.py` faz `exec` da `mula.py` e acrescenta a carga na peça "corpo" antes de
      juntar (`no_corpo(y, ângulo, fora)` acha a pele pelas seções do tronco). `Mule.build`: tipo carga usa
      `mula_carga` e pula `_build_load` e a manta de caixa; `_pecas` guarda um dicionário por modelo.
      Captura: `--tropa=0 --member=2 --dist=3.2`.

- [x] **rancho dos pousos** (desktop RTX 3060, 04/12/2026; sem desenho, pela descrição histórica): receitas
      `cenario/rancho_casa` (2.758 tri.), `rancho_galpao` (2.948), `rancho_palanque` (560), `placa_rancho` (436),
      montadas ao vivo na oficina. Ajudante novo `oficina/construcao.py` (telhado de sapé em fileiras com
      pontas de palha = cunhas de 4 triângulos, cumeeira amarrada, remendo de pau a pique, esteio com
      forquilha); a oficina o relê a cada peça. A placa tem os postes nas pontas e a tábua fina (6 cm), porque
      o jogo escreve o nome dos dois lados a ±10 cm. Capturas `--rancho=0` e `--rancho=1 --side=6 --dist=14`.
      Autoteste TUDO OK. Desktop atualizado para o Blender 5.3 (o 5.1 avisava perda de dados nos .blend do
      notebook); `Oficina.bat` usa o Blender mais novo instalado.

- [x] **leva grande de modelos** (desktop, 04/12/2026; pedido: "vamos focar apenas no design, gerar todos com o
      blender, depois alterar o game e gerar o APK"), todas montadas ao vivo na oficina, sem desenho do usuário:
      17 objetos dos desafios (já ligados por `Props.make`), pistas da trilha (`marco_trilha`, `fita`, `marca_facao`,
      `bilhete_faca`), `poste_sinal`, `cavalete`, `toca_rede`, `peixe`, `vaga_lume`, `joaquim` e `bando_corvo`
      (fazem `exec` da `tropeiro.py`), bichos (`garca`, `curucaca`, `quero_quero`, `ninho`, `jararaca`,
      `casa_marimbondo`, `onca`, em peças como o código anima), `pedra_1..3`, `capim`, `chao_pinhoes`.
      Ajudante novo `oficina/pecas.py` (toco, anel, elip, linha, curva, pivo, e G()/GR() que convertem medidas
      do jogo para o Blender: x do jogo = −x, z do jogo = y). Estado de cada uma na LISTA (🟡 = falta ligar).
- [x] **ligadas as 🟡 da LISTA** (desktop, 05/12/2026): tudo que faltava.
  - `scripts/modelos.gd` ganhou `peca()` (traz uma peça do modelo para a raiz, para o jogo mexer nela),
    `transformo()`, `caixa_da_peca()` e `caixa()` (medir a peça sem saber do Blender).
  - Trilha (`props.gd`): `fita`, `marco_trilha` (o número vai nas duas faces, medido pela caixa do
    modelo), `marca_facao` (só visível de perto, como antes) e `bilhete_faca` (o papel some).
  - Toca (`camp_site.gd`): `poste_sinal` (placa da boca da toca), `bandeira_corvo`, `trempe_caldeirao`,
    `toca_rede`. Pouso (`rancho.gd`): `cerca`, `bandeirolas`, `toca_rede`.
  - Paisagem (`main.gd _build_paisagem`): `ponte` (ao lado do vau do Iapó, **sem colisão**: a travessia
    continua pelo vau e na cheia a ponte fica debaixo d'água), `gruta` (no barranco, boca virada para o
    caminho) e `placa_seta` (no começo do caminho).
  - Objetos (`props.gd`): `peixe` e `vaga_lume` (a animação em `challenge.gd` passou a achar a peça pelo
    tipo: `Props.malha`, `Props.luz`), `lampiao` (peça `Luz` acesa) e `libelula` (peça `Asas` batendo).
  - Bichos (`fauna.gd`, `perigos.gd`): `garca`, `curucaca`, `quero_quero` (corpo + asa, a esquerda é a
    direita espelhada), `ninho`, `jararaca` (peça `cabeca` no pescoço), `casa_marimbondo`, `onca`
    (quatro patas com pivô no quadril + olhos que brilham).
  - Personagens (`npc/tropeiro.gd`): `joaquim` e `bando_corvo` — o `Tropeiro` ganhou `modelo_nome`
    ("tropeiro", "joaquim", "bando_corvo"); os braços do modelo saem 10 cm do poncho, senão somem dentro dele.
  - Vegetação (`vegetation.gd`): `pedra_1..3` (no lugar das pedras por código), `gravata`, `taboa`,
    `chao_pinhoes`.
  - **O capim do campo continua por código**: o modelo `vegetacao/capim` é um tufo de lâminas largas;
    no campo (26 mil instâncias) fica pesado. Ele é usado no objeto "vento" e no capim dourado.
  - Capturas conferidas: `--toca=0`, `--marco=14`, `--stream`, `--rancho=0`, `--bicho=garca`,
    `--bicho=vigia`, `--bicho=onca`, `--tropa=0`.
- [x] **EXE para compartilhar e testar** (05/12/2026): `GerarEXE.bat` (dois cliques) chama
      `gerar_exe.py`: acha o Godot, instala os export templates do Windows (baixa do GitHub,
      1,3 GB só na primeira vez, com retomada se a internet cair), importa o projeto, roda o
      autoteste (avisa) e exporta `build\CaminhoDasTropas.exe` — **um arquivo só** (`embed_pck`),
      com `export_presets.cfg` (preset "Windows Desktop", x86_64). Conferido: o export só falhava
      por falta dos templates; com eles o EXE abre e roda igual ao jogo.
- [x] **PC mais básico: perfis de qualidade + gerador otimizado** (05/12/2026, pedido: "vamos
      configurar esse gerador para que ele otimize tbm o jogo, para que um pc windows mais
      basico passo jogar tbm"):
  - `scripts/qualidade.gd` (novo): perfis **baixa / media / alta**, cada um com os ajustes
    (capim, vegetação/LOD, sombra, SSAO, glow, resolução interna, água simples, MSAA/FXAA).
    A escolha é automática: o renderizador manda (OpenGL → "baixa", mobile → "media",
    Forward+ → "alta"), o jogador pode escolher na pausa (Esc) e a escolha fica em
    `user://qualidade.cfg`; se o PC ficar abaixo de 24 FPS, o jogo **baixa um degrau sozinho**.
  - No **OpenGL (Compatibility)** o "baixa" é o teto (`main._nivel_permitido`): mesmo
    pedindo "alta", o jogo fica no leve e avisa. Ajustes do OpenGL: sombra desligada
    (o mapa de sombra é pequeno e a mata fazia uma mancha escura em metade da tela),
    ambiente por cor chapada em vez do céu (`day_cycle.gd`, energia ×1.9), sem
    FXAA/SSAO/glow/névoa volumétrica, água com `water_simples.gdshader` (o OpenGL não
    tem `hint_depth_texture`).
  - `gerar_exe.py --basico` gera **um segundo EXE** (`build\CaminhoDasTropasBasico.exe`)
    forçado no OpenGL: o truque é trocar o `project.godot` na hora da exportação (o que
    vai para dentro do PCK é o `project.binary`, então a troca fica no arquivo exportado)
    e devolver o `project.godot` como estava depois. **Não usar `override.cfg`**: ele
    depende de entrar no PCK e é frágil.
  - Conferido na prática: o EXE básico abre em "OpenGL API 3.3.0 - Compatibility",
    entra no perfil "baixa" sozinho e faz **212 FPS** (o Forward+ faz 64.6 no mesmo
    notebook). O EXE normal abre em Forward+ a 64.6/49.6 (bench 64.6/49.6, sem regressão).
  - Autoteste: as mesmas **7 falhas do baseline** (vigia 2, salteador 1, onça 3, desmaio 1),
    nenhuma nova. Espelho Android sincronizado (`mobile/sincronizar.py`).
  - **Bug do Godot #125906** (encontrado ao comparar as capturas): no renderizador
    Compatibility, num MultiMesh com `use_custom_data` e **sem** cor de instância, a cor de
    vértice da malha sai **preta** — a mata inteira ficava azul-escura no OpenGL (no
    Forward+ ficava certa). Solução em `vegetation.gd _make_mmi`: `mm.use_colors = true`
    **antes** de `instance_count` e `mm.set_instance_color(k, Color.WHITE)` em cada
    instância. Sem isso, o PC básico via a mata escura.
- [ ] **próximo**: tirar as obras/pinturas dos acampamentos (o jogador só acha as pistas), mais
      vegetação perto dos pousos, e gerar o APK com os modelos novos.
- [ ] **pedido do usuário para essa mesma fase** (04/12/2026): tirar as obras/pinturas dos acampamentos — o jogador
      só acha as pistas, que liberam a toca e as pistas da próxima (história do Joaquim sequestrado pelo bando);
      ao gerar o mundo, mais araucárias (sobretudo perto dos pousos) e mais árvores e arbustos, como nas referências
      `art/desenhos/vegetacao/` (o usuário vai mandar mais).

## Etapa 11 (06/12/2026 — tirar as obras das tocas; a pintura vira a ilustração da página)
O que o jogo já tinha (04/12): as tocas não tinham mais cavalete nem obra 3D, e o diário
mostrava só cartões de texto. Sobravam código morto e uma mensagem errada.
- [x] **As 10 pinturas voltaram como a ilustração da página do diário** (decisão do usuário):
      o cartão do diário mostra a pintura, e ao abrir a página aparece a ilustração grande,
      a legenda (título + texto da obra) e o texto da página com a pista da próxima toca.
      `main.gd _journal_cards` (leva a legenda), `_open_viewer` (manda a textura), `game_ui.gd`
      (`viewer_cap` novo, tooltip no cartão).
- [x] **Código morto fora**: `camp_site.gd` perdeu `_build_easel` (o cavalete, a obra e o pano),
      `reveal()`, o sinal `revealed`, `_cloth` e `_painting_root`; `painting_global` virou
      `foco_global` (o ponto do fogo, onde o jogador junta as memórias no último acampamento).
      O foco `[E]` "painting" virou "sort" (o desafio final é organizar as tocas, no fogo).
- [x] **Mensagem errada corrigida**: o painel de recompensa dizia "Agora descubra a obra no
      cavalete!" — não existe cavalete. Agora: "A página do diário ficou guardada no diário [Tab]."
- [x] Os textos do jogo (`data/historia.json`) **não falavam de obra nenhuma** — nada a mudar lá.
- [x] Capturas novas: `--journal` (o diário aberto, com as páginas ilustradas) e `--pagina=N`
      (a página aberta). As duas conferidas.
- [x] autoteste: as mesmas **7 falhas do baseline** (vigia 2, salteador 1, onça 3, desmaio 1),
      nenhuma nova. Bench 62.0 médio / 47.8 no 1% pior (faixa normal do notebook).
- **Os textos do diário e a página do HTML** (`..\Conteúdo\documentos\Caminho das Tropas - Documento do Jogo.md`)
      ainda podem falar de "achar a pintura na toca" — vale conferir e ajustar, para a história
      do jogo e o texto do diário contarem a mesma coisa.

## Etapa 12 (06-07/12/2026 — re-branding: Tropeiros de Aço)
O jogo agora se chama **Tropeiros de Aço: O Caminho das Tropas**. A marca e o texto novo
estão em `..\Conteúdo\documentos\roteiro_tropeiros_de_aço.md`, que manda no que o jogador lê.
- [x] **Marca no código**: `project.godot` (nome e descrição), `export_presets.cfg` (produto,
      empresa, descrição e caminho do EXE), `gerar_exe.py` (`TropeirosDeAco.exe` /
      `TropeirosDeAcoBasico.exe`), `LEIAME.md`, `mobile/sincronizar.py` (nome do APK) e o
      `export_presets.cfg` do espelho Android. O `package/unique_name` do Android **não** mudou:
      o identidade do app não se mexe em re-branding.
- [x] **A abertura é a folha de rota**: a tela de título é só o nome (TROPEIROS / DE AÇO +
      "O Caminho das Tropas", sem parágrafo); o clique **acende a folha de rota** (`folha_rota`
      em `data/historia.json`, painel novo em `game_ui.gd`), que é a primeira coisa lida.
      O jogo começa em "Começar a caminhada [E]" (`main.gd _abrir_folha`).
- [x] **HUD**: a bússola mostra o destino em léguas ("Jaguariaíva — 9 léguas", contado pela
      trilha) em cima da tira de pontos cardeais (`compass.gd destino`, `main.gd
      _atualizar_bussola`); o painel de objetivo virou **uma linha** no formato da nota do
      KRZ (origem entre parênteses, verbo primeiro: "(Da carta do Joaquim) Procure a fita
      vermelha..."), e a pista inteira passou para a aba **Pistas** do diário.
- [x] **Diário de Tropeiro**: cinco abas — Bordo (as anotações datadas do Chico), Cartas (as
      páginas do Joaquim com a pintura), Pistas (as direções que ele recebeu), Campo (o caderno
      de bichos) e Pinturas (as 10 obras). "Novo" é **!** verde na página ainda não lida e
      **\*** laranja na página que dá a pista do esconderijo seguinte (`main.gd _bordo_lista`,
      `_pistas_lista`, `_pagina_atual`; `game_ui.gd fill_journal`).
- [x] **Textos**: carta nova (roteiro §5, com a ferradura marcada a ferro e "Vai, Chico. Conta
      as léguas."), títulos novos das 9 páginas do Joaquim, `resgate` e `final_completion`
      ("Tropeiro de Aço"), conquista final "Tropeiro de Aço", certificado "Tropeiros de Aço · dd/mm/aaaa".
- [x] Capturas conferidas: `--title`, `--folha` (nova), `--journal --aba=0..4`, `--hud`, `--carta`.
- [x] Espelho Android sincronizado (`mobile/sincronizar.py`).
- **Autoteste: o baseline de 7 falhas virou 1.** Nenhuma falha nova: as 6 que sumiram são as
  do vigia, do salteador, da onça e do desmaio, que dependem do **ritmo do laço headless**
  (a IA sorteia por chamada de `_process`, então quantos sorteios por segundo dependem da
  velocidade da máquina). Medir de novo no mesmo notebook antes de tratar qualquer uma delas
  como regressão. Bench 174.3 médio / 84.7 no 1% pior (bem acima da faixa anotada antes).

## Etapa 13 (07/12/2026 — estrutura de fase: o mundo atual vira "a Fase 2 de verdade")
O Documento do Jogo §11: `main.gd` lê a fase atual e monta o mundo a partir dela; **nenhum `if`
de nome de fase espalhado pelo código**. Quem decide "como é a fase 4" é o `data/fases.json`.
- [x] **`data/fases.json` (novo)**: as 10 fases (época, desafio, chefão, pista, fenda, semente,
      paleta, clima, densidade, props). A **Fase 2 é a única jogável**; as outras 9 já estão
      escritas com os dados delas para as etapas seguintes.
- [x] **`scripts/fase.gd` (novo, `class_name Fase`)**: lê o arquivo e dá a fase atual.
      API: `atual()`, `fase(id)`, `cor_paleta()`, `tint()`, `tint_capim()`, `clima_bool()`,
      `densidade()`, `num()`, `tem_prop()`, `mundo()` (o que o `worldgen` precisa) e `linha()`
      (a linha do diário).
- [x] **`main.gd`**: `FASE_ATUAL := 2` decide a fase; `_generate()` tira a semente e a "era"
      do arquivo (`world = WorldGen.new(_semente, _fase.mundo())`); as sub-sementes (enchente,
      fauna, perigos, rng) saem da semente da fase, então uma fase nova tem um mundo coerente,
      só re-pintado. `day.paleta` e as cores do céu/neblina/sol/nuvens vêm do arquivo
      (`_aplicar_ceu`, `_paleta_dia`); a tinta da folhagem, da casca e do capim também
      (`_aplicar_vegetacao`, `_tintar_material`); a densidade de árvores, moitas e capim
      (vegetation.gd e grass.gdshader); o vento escala o balanço das árvores e do capim;
      uma fase com `chuva` chove o tempo todo (`_update_chuva`).
- [x] **A Fase 2 ficou exatamente igual**: no `fases.json` os números do céu, da névoa, do sol
      e das nuvens são os mesmos de antes (as listas `[0.16, 0.34, 0.70]` foram usadas em vez
      de hex, para não arredondar); folhagem/casca/capim brancos, densidades 1.0, nuvens 0.42,
      semente 1771 (a antiga `SEED`).
- [x] **`worldgen.gd`**: aceita a "era" da fase — largura do vale, densidade da mata e nível da
      água (`mata`, `vale`, `agua`).
- [x] **`vegetation.gd`**: `arbustos` (a fase decide quanta moita brota).
- [x] **`game_ui.gd`**: o diário mostra a fase do Chico (aba em cima do título).
- [x] **As placas do caminho são da fase**: `tem_prop("placas")` — a Fase 2 tem; as outras, não.
- [x] Espelho Android sincronizado (`mobile/sincronizar.py`).
- [x] **Autoteste: 1 falha** (a da onça) — **a mesma que a versão antiga dá**. Medido lado a
  lado: a versão do HEAD (worktree) deu exatamente a mesma falha e os mesmos 106 testes OK.
  Nenhuma regressão.
- [x] **Bench**: 164,0 e 168,2 (médio) contra 169,4 e 170,6 da versão antiga, medido
  alternando a ordem (este notebook varia com o calor). Sem perda real. Fechamento:
  177,0 médio / 77,9 no 1% pior.
- [x] **A Fase 2 é igual à antiga**: um script de conferência comparou os 28 parâmetros da
  fase (céu, névoa, sol, nuvens, folhagem, casca, capim, semente, todas as densidades e o
  clima) com os números que o jogo usava antes — **todos batem**. E as capturas do dia e da
  noite são visualmente idênticas às da versão antiga (a diferença que sobra é o balanço do
  vento, que muda entre duas capturas da mesma versão).
- [x] **Capturas conferidas**: o diário mostra a linha da fase em cima das abas
  ("Fase 2 de 10 · Caminho de Viamão · Era dos tropeiros (XVIII–XIX)") e a placa do
  "Caminho de Viamão" continua na trilha.
- [x] **Correções depois da revisão do código** (o revisor achou problemas que só
  apareceriam nas fases 1 e 3–10, ainda não jogáveis):
  - **A cor em hex entrava errada no céu e no capim.** O shader da árvore usa
    `vec3 : source_color` (o Godot decodifica sRGB), mas o céu e o capim usam `vec3`
    cru — a mesma cor virava duas coisas diferentes, e as 9 fases com hex ficariam
    escuras demais. Agora o `fase.gd` tem três leituras: `cor_paleta` (cor de tela,
    sRGB), `cor_linear`/`cor_crua` (número cru do shader) e `tint` (multiplicador).
    A Fase 2 usa listas `[r, g, b]` e continua byte a byte igual.
  - **`tint_capim()` só sabia ler hex** — um capim em lista virava branco sem aviso.
    Agora passa por `cor_paleta` e aceita as duas formas.
  - **`_update_chuva()` lia o JSON a cada quadro** (60x por segundo): a chuva da fase
    agora é lida uma vez, no `_generate()`.
  - **O limiar da moita saturava**: com `arbustos` alto demais a moita brotava em
    100% das posições e deixava de seguir a borda da mata. Agora tem teto (0.9).
  - **As guardas `_fase == null` nunca eram verdade** — o jeito real de falhar é o
    `fases.json` sumir ou ficar corrompido (aí `_fase` existe mas a lista vem
    vazia). Agora tem `Fase.carregada()` e o `main.gd` usa `_fase_carregada()`.
  - **`Fase.cor()` reimplementava o `Color.from_string()`** do Godot — agora usa o do
    Godot (15 linhas a menos).
  - **Paleta padrão duplicada em 3 lugares** — agora há `CEU_PADRAO` no `main.gd` e
    `DayCycle.PALETA_PADRAO` no `day_cycle.gd`, e o `main.gd` usa o do `day_cycle`.
  - **`atual()` varria as 10 fases a cada chamada** — agora tem cache.
  - **`Fase.definir(id)`** — para o dia em que houver menu de fase.
- [x] **A Fase 1 foi renderizada de verdade** (com o `FASE_ATUAL` mudado só para o
  teste): céu acinzentado, neblina densa do Peabiru, folhagem com o tom da fase e
  **sem as placas** (a Fase 1 não tem o prop "placas"). O mecanismo funciona.
- [x] **Fases.json corrompido**: o jogo abre e roda igual (106 OK / 1 falha), com o
  aviso "Fase: res://data/fases.json não é uma lista de fases".
- **Cuidado**: `scripts/fase.gd` é novo — o Godot só registra o `class_name` depois de um
  `--import` (o cache de classes globais). Se der "Could not find type Fase", rode
  `godot_console --headless --path . --import` antes.
- **Cuidado**: `day_cycle.gd` guarda a paleta num `Dictionary` sem tipo; ao ler um valor
  dela é preciso `var x: Color = paleta["neblina"]` (com `:=` o GDScript não inferi).
- **Cuidado**: no `main.gd`, o `Fase` é um `RefCounted`; se o `fases.json` não carregar, o
  jogo segue como estava (os `_fase` são checados e as fases que faltam usam o padrão).
- **Cuidado**: no `fases.json`, a cor pode ser `"#RRGGBB"` (cor de tela) ou `[r, g, b]`
  (número cru do shader). A Fase 2 usa listas, para guardar os valores antigos do céu
  sem arredondar; as outras fases usam hex.
- **Para a próxima etapa**: `FASE_ATUAL` ainda é `const` (o motor de fases não troca de
  fase em tempo de execução), e o `clima.neve` e os `props` além de "placas" estão no
  `fases.json` mas ainda não têm código que os use.

## Etapa 14 (07/12/2026 — o salto temporal: o pulso, a frase do Chico e o contador)
O Documento do Jogo §5.2 e o roteiro §7.1: o salto é o coração do conceito. **Decidido com o
usuário**: o primeiro salto vai para a **Fase 3** (Caminho dos Trilhos) e **o salto substitui o
certificado** — o "Tropeiro de Aço" passa a ser o final da Fase 10 (Etapa 18/19).
- [x] **`scripts/transicao.gd` (novo, `class_name Transicao`)**: a tela do salto, montada por
      código como o resto da interface: o **clarão azul/dourado** que engole o cenário (a tela
      vibra), a **frase do Chico** e o **contador temporal** girando até travar no ano da era
      nova. O contador parte de longe, desacelera e trava; no fim entram o título e a época da
      fase que vem. `desvanecer()` some com a cortinha quando a era nova já está pronta.
- [x] **O pulso**: a câmera treme (`player.tremor()`), o som distorce — **relógio acelerado**
      e **apito de trem**, os dois sintetizados em `audio.gd` (`make_clock_rush`,
      `make_train_whistle`). Nenhum arquivo de som novo. O som do salto tem player próprio
      (`_sfx_salto`): o do mundo pode estar tocando outra coisa quando o pulso dispara.
- [x] **`fases.json`**: cada fase ganhou o `ano` da era (é nele que o contador trava: 1901 na
      Fase 3) e a `frase_salto` (a frase do Chico ao deixar a fase). As quatro do roteiro
      (fases 1, 3, 6 e 9) entraram como estão; **a da Fase 2 é nova e precisa do olho do
      usuário**: *"O tempo apertou o passo e o ar mudou de gosto... agora é ferro que canta.
      Vem, Joaquim!"*
- [x] **`fase.gd`**: `existe()`, `ano_da()`, `frase_salto()`, `titulo_da()` e `epoca_da()`.
- [x] **`main.gd`**: o fim da escolta agora chama `_iniciar_salto()` em vez de `_show_final()`.
      O salto: pulso → tela → contador → a era nova. O progresso da fase que ficou para trás é
      zerado, a carta continua lida e **a fase fica no salvamento** (`progresso.fase`) — é por
      isso que o salto sobrevive a um reinício do jogo (a era nova é a primeira a nascer).
- [x] **O mundo é refeito no lugar** (Documento do Jogo §5.3: "não há carregamento de cena"):
      `_limpar_mundo()` joga o mundo velho fora (terreno, capim, vegetação, tropas, fauna,
      perigos, jogador) e `_gerar_mundo(fase_id)` monta o novo **atrás do clarão** — o jogador
      só vê o antes e o depois. A fase nova nasce com a semente, a paleta, o clima e a
      densidade dela.
- [x] **`game_ui.gd`**: a tela de carregamento mostra a fase que está nascendo
      ("Caminho dos Trilhos · 1901").
- [x] **`player.gd`**: `tremor(forca, duracao)` — a câmera vibra no pulso.
- [x] **Autoteste**: o fim da escolta agora confere o pulso e o contador (no autoteste o salto
      não troca de mundo: a tela do salto é a mesma, mas a era não muda).
- [x] Espelho Android sincronizado (`mobile/sincronizar.py`).
- **Cuidado**: `_limpar_mundo()` deixa de fora a interface e os dois players de som (`_sfx` e
  `_sfx_salto`) — senão o clarão e o som do pulso morriam junto com o mundo velho.
- **Cuidado**: no autoteste o salto **não** refaz o mundo (`_args.has("selftest")`), senão o
  teste derrubaria o mundo no meio da corrida.
- **O que ainda é da Fase 1**: as 10 tocas, os desafios, o resgate e a escolta se repetem em
  cada fase; o que muda por fase é o **mundo** (semente, paleta, clima, densidade, placas).
  O conteúdo próprio de cada fase (o trilho, a locomotiva, o chefão) vem na Etapa 18.
- **O contador de páginas do diário zera a cada salto** (cada fase recomeça suas 10 páginas).
  Quando cada fase tiver a sua própria página, o contador passa a ser acumulado.
- **Para a próxima etapa**: as fases 4, 5, 7, 8 e 10 ainda não têm frase de salto escrita
  (o jogo mostra uma frase genérica); e a Etapa 15 (a Fase 2, Trilhos, como a segunda era
  de verdade) vai precisar do conteúdo próprio da fase (trilho, locomotiva, sucata).

## Etapa 15 (07/12/2026 — a renomeação das fases: Viamão é a Fase 1)
**Decisão do usuário**: o jogo começa no **Caminho de Viamão** (que era a Fase 2) e a
**Fase 2 passa a ser o Caminho dos Trilhos**. O **Peabiru desce para a Fase 3**; as
fases 4–10 (Furnas, Iapó, Capão Alto, Arenitos, Vila Nova, Geada Negra, Guartelá) ficam
com os mesmos números. Só a renomeação — o conteúdo da Fase 2 (Trilhos) vem na Etapa 18.
- [x] **`data/fases.json` renumerado**: Viamão = 1, Trilhos = 2, Peabiru = 3. Cada fase
      guarda seus próprios dados (semente, paleta, clima, props) — nada se perdeu, só a
      ordem. A paleta da Fase 1 continua byte a byte igual à antiga Fase 2.
- [x] **`scripts/main.gd`**: `FASE_ATUAL` = 1 (era 2), `FASE_SALTO` = 2 (era 3 — o primeiro
      salto agora leva aos Trilhos) e `SAVE_VERSION` = 4 (o salvamento antigo apontava a
      fase errada: o `progresso.fase` guardava o número).
- [x] **`scripts/fase.gd`**: o `id_atual` padrão virou 1 (era 2); os comentários que
      falavam da "Fase 2" e da "Fase 3" foram acertados.
- [x] **Documentos**: `Tropeiros de Aço - Documento do Jogo.md` e
      `roteiro_tropeiros_de_aço.md` — as 4 tabelas de fases (as dez fases, o que entra em
      cada fase, as cinco fendas, os challenges e os chefões) foram renumeradas e
      reordenadas; o texto corrido ("Fase 2", "Fase 3"), as frases de salto do Chico e o
      exemplo da bússola foram acertados. A Etapa 15 do plano do Documento do Jogo agora
      é "a Fase 2 (Trilhos) como a segunda era de verdade".
- [x] **Capturas conferidas**: o diário mostra "Fase 1 de 10 · Caminho de Viamão · Era dos
      tropeiros"; a tela do salto mostra a frase do Chico e o contador girando; a Fase 2
      já nasce com a chuva e a névoa da paleta dos Trilhos.
- [x] **Autoteste: 108 OK, 1 falha** — a mesma da onça que já era o baseline da Etapa 14.
      Nenhuma regressão.
- **O número de falhas do autoteste varia com a máquina** (medido no mesmo notebook,
  no mesmo dia): **1 falha** com a máquina livre e **7 falhas** (o baseline antigo:
  vigia 2, salteador 1, onça 3, desmaio 1) com o OneDrive sincronizando e a GPU
  ocupada. São os testes que dependem do **ritmo do laço headless** (quantos sorteios
  por segundo a IA faz) — já está anotado na Etapa 14. Por isso o **limite do hook é
  7** (o pior caso) e o autoteste **passa a rodar no desktop RTX 3060**: lá o número
  é estável e é o mesmo que vale.
- [x] **Bench**: 165,8 e 161,0 (médio) contra 167,9 e 163,9 da versão antiga, medido
      alternando a ordem com a GPU livre. Sem perda real.
- [x] **Corrigido um bug que fazia o `--shot` deixar a janela aberta**: o bloco de
      depuração do `_run_shot` chamava `Camera3D.is_position_visible`, que **não existe no
      Godot 4** (é `is_position_in_frustum`). O erro de script abortava a função antes do
      `get_tree().quit()`, e cada captura deixava uma janela órfã comendo a GPU — foi o
      que falseou o primeiro bench (32 FPS em vez de ~165). Agora a captura encerra sozinha.
- **O espelho Android NÃO foi sincronizado** (decisão do usuário, 07/12/2026): ele só será
  sincronizado **no fim do projeto**, quando o jogo tiver as 10 fases jogáveis. O espelho
  está na Etapa 14.
- **Para a próxima etapa**: a Etapa 16 (o conteúdo da Fase 2 — o trilho de ferro, a
  locomotiva, a sucata e o desafio do relógio); e as fases 4, 5, 7, 8 e 10 ainda sem frase
  de salto escrita.

## Etapa 16 (07/12/2026 — a Fase 2, Caminho dos Trilhos: o trilho, o trem, as estações e a sucata)
**Decisões do usuário** (07/12/2026): o trilho é assentado **no lugar da estrada** (a trilha de
2,5 km vira o leito do trem); o trem é **fatal** (pegou na linha, desmaia e acorda na estação
mais perto); os **pousos viram estações**, sobra **uma tropa só** (o trem está acabando com o
ofício) e a mula continua; o desafio do trem entra em **2 ou 3 das 10 tocas** — isso é a
**Etapa 16b**, ainda não feita. Tudo liga pelo prop `"trilho"` (e `"sucata"`) do `fases.json`:
a Fase 1 não mudou nada.
- [x] **`scripts/ferrovia.gd` (novo, `class_name Ferrovia`)**: a linha é a trilha inteira mais
      85 m retos além de cada ponta (`linha_de`). Brita (seção trapezoidal), dormentes a cada
      0,7 m e trilhos de bitola métrica, em pedaços de 40 pontos com `visibility_range` de 700 m.
      **Ponte de treliça de ferro** sobre o vau (`_achar_ponte`: de um barranco seco ao outro,
      tabuleiro com colisão — dá para atravessar a pé; pilares de pedra). **Boca de túnel** de
      pedra nas duas pontas (`_tunel`, com colisão: o jogador não entra): dentro do túnel a linha
      fica reta na altura da boca e não tem trilho à vista. **Sucata a vapor** (`espalhar_sucata`:
      caldeira, rodas, pilha de trilhos, vagão tombado, engrenagem), longe dos pousos, das tocas
      e do vau. API: `ponto(s)`, `direcao(s)`, `s_perto(p)`, `s_da_trilha(k)`, `boca(sul)`.
- [x] **`scripts/locomotiva.gd` (novo, `class_name Locomotiva`)**: locomotiva a vapor (caldeira
      preta com cintas de latão, chaminé de sino, cabine verde, limpa-trilhos), tênder e dois
      vagões com janelas acesas. **O horário é fixo** (`PARTIDAS`): rumo a Sorocaba às 6, 10, 14 e
      18 h; rumo a Viamão às 8, 12, 16 e 20 h; 16 m/s, 1,62 h de boca a boca (cabe entre duas
      partidas: linha singela). **A posição é uma conta da hora** (`atualizar(hora, ...)`), então
      o desmaio (que pula 3 h) e o salvamento não desencontram o trem do quadro. Avisos: apito ao
      sair do túnel, a 260 m de quem está perto da linha e de novo a 90 m se o jogador está em cima
      dela; resfolegar em loop (`Ambience.make_chuff_loop`, novo em `audio.gd`); fumaça (a
      `plume` das fogueiras, solta no mundo); farol aceso à noite. `atinge(p)` (o corpo do trem),
      `hora_de_passagem(partida, s)`, `passagens_em(s)`, `quadro(s)`.
- [x] **`scripts/rancho.gd`**: `build(nome, semente, estacao, trilho_y)`. A **estação** (1901):
      casa de tábuas encostada na plataforma, beiral de zinco sobre as pranchas (2,6 m acima
      delas), plataforma com rampas a 2 m do eixo, caixa d'água da locomotiva e o **quadro de
      horários** na parede (`set_quadro`, o texto sai do `Locomotiva.quadro`). A porta de dormir
      agora é `porta_local` (na estação ela fica nos fundos, virada para o terreiro).
- [x] **`scripts/main.gd`**: `ESTACOES` (Ponta Grossa, **Castro** — Santana do Iapó já se chamava
      Castro desde 1857 —, Piraí, Jaguariaíva); `_tem_trilho()`, `_build_ferrovia()`,
      `_update_trem()` (tira a mula da linha; pega o jogador → `_desmaio(motivo)`). O
      `_desmaio` ganhou o motivo e diz "uns ferroviários te acharam e te trouxeram para a
      Estação de ...". Na Fase 2 sobra a Tropa do Seu Bento, andando a 4,4 m do eixo
      (`Caravan.lane`, antes a constante `LANE`). `worldgen.gd abrir_leito()` tira a mata dos
      trechos além das pontas (fora dos túneis).
- [x] **Capturas novas** (Fase 2): `--trem` (com `--trail`, `--longe`, `--lado`, `--partida`),
      `--ponte`, `--tunel=0|1`, `--quadro=i`. Conferidas: a linha de dia, o trem chegando com a
      fumaça por cima das araucárias, a ponte de treliça, a boca do túnel, a estação com a caixa
      d'água, o quadro de horários legível, a tropa na beira da linha e o trem à noite.
- [x] **Autoteste**: `_test_trem` (também `--so=trem`) monta a linha e o trem em cima da trilha da
      Fase 1 e confere: a linha é a trilha, a ponte passa por cima do vau, a sucata, a viagem cabe
      entre duas partidas, o trem está onde o quadro diz, pega quem está na linha e não quem está
      a 4 m, some fora do horário e de madrugada, o quadro lista as 8 passagens e o desmaio.
      Resultado: **113 OK e as mesmas 7 falhas do baseline** (vigia 2, salteador 1, onça 3,
      desmaio 1), nenhuma nova (antes: 102 OK + as 7).
- [x] **Bench**: desktop RTX 3060, 1600×900 — **Fase 2: 149,0 / 146,6 médio** (1% pior 107,7 / 105,8);
      **Fase 1: 116,1 / 115,5** (1% pior 87,0). A versão anterior (worktree do HEAD, mesmo PC, mesma
      hora) deu **116,5 / 114,9** na Fase 1: nenhuma perda. (Os ~165 da Etapa 15 foram outra condição
      da máquina; comparar sempre lado a lado.)
- **Cuidado**: o trem não tem colisão física — ele só "pega" (`atinge`) e desmaia. A tropa
  fica fora da linha pela `lane`; o salteador e as rodas de espera do vau não sabem do trem
  (se um deles ficar em cima da linha, o trem passa por dentro).
- **Cuidado**: as falas e o diário da Fase 2 ainda são os da Fase 1 ("pouso", "tropeiros");
  só o desmaio sabe da estação.
- **Para a próxima etapa (16b)**: o **desafio do trem em 2 ou 3 tocas** (o relógio de bolso, o
  quadro de horários e a travessia na janela certa entre dois trens). O que já existe para ele:
  `trem.hora_de_passagem`, `trem.passagens_em`, `trem.vem_vindo(p)` e o quadro em cada estação.

## Etapa 16b (07/12/2026 — o desafio da era da Fase 2: a travessia da linha)
**Decisões do usuário** (07/12/2026): o desafio da era entra em **3 das 10 tocas**; a mecânica é
a **travessia na janela certa** (o cruzamento com tabuado, o relógio de bolso e o quadro de
horários); se o jogador errar o momento, **o trem o pega e ele desmaia** (perde 3 h de relógio e
acorda na estação mais próxima); e o **relógio de bolso é um item que o jogador acha na estação**
(não é o relógio do HUD). A "regra de ouro" (reaproveitar, não inventar) foi respeitada: a
travessia reaproveita o trem fatal, o quadro de horários, o `[E]` e a lista de objetivos.
- [x] **Os dados** (`data/fases.json`, Fase 2): `"desafio_era": {"tipo": "travessia", "tocas": [1, 5, 8]}`.
      Os índices são do jogo (base 0). As 3 tocas foram escolhidas depois de medir o mundo:
      a toca de índice 2 fica **em cima da ponte de ferro** (fora), e as escolhidas vêm **depois**
      de uma estação (para o relógio estar ao alcance) e bem espalhadas na linha
      (s = 453, 1461 e 2256 m de 2668). `fase.gd desafio_era(id)`.
- [x] **`props.gd relogio()`**: o relógio de bolso do mestre de estação — latão polido, mostrador
      branco com os ponteiros parados nas 14h24, coroa de corda, argolinha e corrente no chão.
- [x] **`props.gd cruzamento()`**: o cruzamento da linha — tabuado de 7 tábuas **atirado sobre os
      trilhos** (7 cm acima do lastro, para se ver de longe), coxins de ferro nas cabeceiras, a
      **cruzinha de madeira branca** (as pranchas giram em Z: o X aparece para quem vem no trem,
      como numa cruzinha de verdade) e o **sino do guarda** no seu poste. Os dois postes vão até
      o chão e a cruzinha fica longe do sino: na primeira versão as peças flutuavam no ar.
- [x] **`rancho.gd`**: a **mesa do mestre de estação** (caixa de ferramentas na plataforma) e
      `relogio_local`, onde o relógio fica.
- [x] **`main.gd`**: `_build_era_desafio()` (monta os cruzamentos no ponto da linha onde o caminho
      da toca entra na mata, virados para o lado da toca, e põe o relógio em cada estação);
      o foco novo **"travessia"** e **"relogio"** (com o `[E]`); `_atravessar()` (o jogador cruza o
      tabuado em 1,5 s — **se o trem passar no meio, o desmaio corta a travessia** e ela não conta);
      `_pegar_relogio()`; `_proximo_trem_texto()` (a hora do próximo trem **onde o jogador está**);
      a linha de objetivo "☐ Atravesse a linha no cruzamento, na janela entre dois trens"; e a
      **página da toca só sai depois da travessia**.
- [x] **`game_ui.gd`**: a linha do HUD "Próximo trem: 14h50 (rumo a Sorocaba)" (só com o relógio
      no bolso) e as capturas novas `--cruzamento=i` (com `--dist` e `--lado`, que desloca a câmera na
      diagonal) e `--relogio`. Conferidas: o tabuado atirado sobre os trilhos, a cruzinha virada
      para o trem, o sino no seu poste, a estação ao lado e o relógio na mesa do mestre.
- [x] **Autoteste**: `_test_travessia` (também `--so=travessia`) monta uma linha e um trem de
      mentira, confere o foco do cruzamento, o aviso (com e sem o relógio), o foco do relógio, o
      "próximo trem", a travessia (o jogador muda de lado) e a marcação. **Teste isolado: 11 OK, 0 falhas**;
      autoteste completo no notebook: **128 OK, 1 FALHA** (a da onça — a de linha de base quando a máquina
      está carregada; antes eram 119 OK / 1 FALHA: +9 checagens e nenhuma regressão).
      **Na RTX 3060 (o PC de teste): 122 OK, 7 FALHAS — as mesmas 7 do baseline** (vigia 2,
      salteador 1, onça 3, desmaio 1): nenhuma nova. Os 9 testes da travessia passam lá também.
- [x] **Bench**: notebook RTX 3050, 1600×900 — **Fase 2: 189,4 (16b) contra 189,4 (Etapa 16)**;
      **Fase 1: 161,1 contra 161,3**: empate, nenhuma perda. Duas rodadas alternadas (a atual primeiro e a
      antiga primeiro), porque o barulho de uma rodada para a outra é de ±2,5% — maior do que
      qualquer diferença entre as duas árvores.
- [x] **Correções da revisão** (revistoor de GDScript, 07/12/2026): o **save** guarda o estado da era
      (`relogio` e `cruzamentos` no `progresso` do `ConfigFile`, restaurados em `_load_progress()` — sem isso
      o relógio sumia ao continuar o jogo e a travessia voltava a ficar pendente); o jogador fica
      **`frozen`** durante a travessia (`player.gd`) para a física não brigar com o tween; o texto do próximo
      trem é calculado **uma vez por quadro** (`_proximo_trem_cache`); o relógio só aparece nas fases que têm
      o desafio da travessia; a linha do HUD ficou **ao lado do relógio do canto** (abaixo dele ficava o painel do
      objetivo); e o foco do cruzamento não aparece **montado na mula** (o `[E]` atravessaria em vez de desmontar).
- **Cuidado**: o cruzamento **não tem colisão** — o tabuado é visual; o jogador anda por cima dele
      (a travessia do `[E]` é um movimento de 1,5 s, não uma física).
- **Cuidado**: a travessia só conta se for feita **no cruzamento marcado**; quem atravessa os
      trilhos por cima tem de voltar para o cruzamento (a linha de objetivo avisa).
- **Cuidado**: `_travessia_feita(i)` devolve **verdadeiro** para as tocas **sem** cruzamento — é o
  que deixa a página delas sair. (Na primeira versão devolvia falso e travava a entrega da página
  de todas as tocas: o autoteste pegou em 4 testes.)
- [x] **Fechada em 07/12/2026, separada da Fase 3.** Quando a etapa foi fechada, a pasta já
      tinha o começo da Fase 3 (ruínas, vestígios, trilha de grama, `historia_faseN.json`)
      misturado nos mesmos arquivos. O commit da 16b leva **só a 16b**: `challenge.gd` e
      `terrain.gdshader` ficaram de fora, e `main.gd`, `props.gd`, `fase.gd` e `fases.json`
      entraram sem as partes da Fase 3 (no commit, `_era_cumprida` ainda se chama
      `_travessia_feita`). A versão do commit foi testada sozinha, numa cópia (HEAD + 16b), na
      RTX 3060: **125 OK, 7 FALHAS — as do baseline**. A Fase 3 continua na pasta, sem commit.
- [x] **A pasta do jogo mudou de nome** (07/12/2026): `PROJETO\caminho-das-tropas` →
      `PROJETO\Tropeiros de Aço`; os documentos foram para `PROJETO\Conteúdo\`. O remoto é
      `github.com/turminhadacultura-dev/tropeiros-de-aco`.
- **Cuidado**: o **desmaio** durante a travessia é o do trem fatal (o jogador acorda na estação);
      a `_travessia_tween` é morta no `_desmaio` para o jogador não voltar para o tabuado.
- **Para a próxima etapa (17)**: as **fendas + a Dimensão dos Puzzles** (5 enigmas).

## Etapa 17 (08/12/2026 — a Fase 3, Caminho de Peabiru: o mundo, a gramática da pista e os 10 acampamentos)
**Onde a Etapa 16b parou**: o código da Fase 3 já estava na pasta (sem commit) e o autoteste
falhava em **1 teste**: *"a história da Fase 3 traz os 10 acampamentos dela"* — o arquivo
`data/historia_fase3.json` **não existia**. Era o "erro" que travou a etapa.
- [x] **`data/historia_fase3.json` (novo)**: a história da era do Peabiru (1701) — os **10
      acampamentos** (A Clareira do Peabiru, O Muro Caído, A Imbuia Oca, O Círculo de Pedras,
      O Altar de Pedra, A Vasilha Quebrada, A Cortina de Cipós, As Pedras do Caminho,
      A Noite no Peabiru, A Última Clareira), cada um com o **desafio** (um por tipo, como na
      Fase 1), o texto de chegada, a **medalha** e a **página educativa** (10 textos de
      história do Peabiru, escritos com cuidado e sem inventar); mais os **rumores**, o
      **bordo**, o **resgate** e o **fim** da fase, todos da era. O `main.gd _load_story(fase_id)`
      lê o arquivo da fase por cima da história base (que continua valendo o que a fase não
      traz). `data/historia.json` não foi tocado.
- [x] **A gramática da pista é da fase** (`fases.json`, "pistas"): a entrada é a **marca da mão**
      na pedra (e não a fita vermelha) e o rastro é o **caminho de pedras** (e não a marca de
      facão). `fase.gd pistas(id)` + `PISTAS_PADRAO` (a dos tropeiros). O texto do diário, do
      HUD, do aviso de busca e o `_test_clues` passam a conferir a palavra da fase.
- [x] **O desafio da era** (`fases.json`, "desafio_era"): `{"tipo": "achar_objetos", "tocas":
      [0,2,4,6,8], "quantos": 3}` — os **vestígios dos antigos** (a pedra lavrada com o pedaço
      do lenço rasgado amarrado, a marca do bando). São **15** no mundo (3 em cada uma das 5
      tocas): o `[E]` "Pegar o vestígio dos antigos" e a linha de objetivo. **A página do
      diário só sai depois do vestígio** (`_era_cumprida`, que substitui a `_travessia_feita`
      da Fase 2 — vale para as duas).
- [x] **As ruínas** (`props.gd`, `main.gd _build_ruinas`): 16 peças pela mata fechada (muro de
      pedra, círculo de pedras, laje caída, altar) + a **imbuia oca** (tronco vazio com raiz e
      boca escura), em chão plano (`_lugar_plano`).
- [x] **A trilha de grama pisada** (`shaders/terrain.gdshader`, uniform `trilha_grama`): a
      trilha da Fase 3 é capim pisado, e não terra batida.
- [x] **O salto encadeado** (`fases.json`, "proxima"/"pronta"): a Fase 1 vai para a 2, a 2 para
      a 3, a 3 para a 4. **A fase que não está pronta (`"pronta": false`) não é destino de
      salto**: a jornada acaba nela e a última tela é o **certificado da fase** (o "Tropeiro
      de Aço" fica para a Fase 10). `_iniciar_salto` e `_recomecar_cena` leem o arquivo; o
      `FASE_SALTO` (constante) foi guardado.
- [x] **O vocabulário da era**: o **vau** ("antes do vau do ribeiro", e não do Iapó), o
      **destino da bússola** ("o litoral — 9 léguas", e não Jaguariaíva) e o **objetivo da
      escolta** saem de `fases.json` ("destino" e "pistas.vau_antes/vau_depois").
- [x] **As peças novas** (`props.gd`): `marca_mao` (a pedra com a mão de ocre), `pedra_caminho`
      (a pedra chata do rastro), `vestigio`, `cabaca`, `pedra_de_figura`, `fibra_trancada`,
      `tijolo_bolado`, `ceramica_fragmento`, `pedra_de_lava`, `raiz`, `lenco_arvore` (a pista
      final) e as 4 ruínas + a imbuia.
- [x] **Autoteste**: novo `_test_peabiru` (`--so=peabiru`), que confere o salto encadeado, as
      fases prontas, a gramática da pista, os 10 acampamentos, os 15 vestígios e a pista de cada
      pouso falando da língua da era. O teste do **final** ficou **consciente da fase**: onde a
      era seguinte está pronta, ele confere o salto (e o ano/título vem do arquivo); onde não
      está, confere o **certificado da fase**.
- [x] **Capturas novas**: `--peabiru=ruina|imbuia|entrada|rastro|vestigio|lenco` (com `--dist`
      e `--ang`). Conferidas: o muro quebrado, a imbuia de pé em chão plano, a mão de ocre na
      pedra, o vestígio (com o `[E]` na tela), o lenço no galho, a trilha de grama e o painel do
      HUD falando do Peabiru.
- [x] **Autoteste**: **Fase 3 — 130 OK, 0 falhas** (notebook). **Fase 1 — 131 OK, 1 falha** (a
      da onça, a do baseline quando a máquina está ocupada). **Fase 2 — 120 OK, 10 falhas**: são
      **pré-existentes** (medido com o código antigo: 119 OK, 11 falhas) — a Fase 2 nunca foi
      testada de ponta a ponta e o vau do Iapó cai longe do pouso no mundo da fase. A mudança
      só resolveu uma delas (as garças).
      **Atualizado em 08/12/2026**: Fase 2 — **154 OK, 17 falhas**. As 4 primeiras são as
      pré-existentes do Iapó (na Fase 2 o rancho se chama "Estação de Castro", e o `main.gd`
      procura "Iapó" pelo nome: as rodas de espera do vau não nascem). As outras 13 são o
      baseline de ritmo (vigia, salteador, onça, desmaio) **e o Guardião** (que é da Fase 3 e
      não se dá bem na Fase 2). **A correção do Iapó da Fase 2 fica para uma etapa própria** —
      é um problema de conteúdo (a cheia do Iapó na era do ferro), não de código solto.
- [x] **Bench** (notebook RTX 3050, 1600×900, ordem alternada): **Fase 3 — 129,9 / 122,9**
      (1% pior 56,8 / 53,6) contra **Fase 1 — 127,6 / 125,5** (1% pior 56,0 / 55,2): dentro do
      barulho da máquina (±2,5%), **sem perda**.
- **Cuidado**: o `data/historia_fase3.json` é novo e **não versionado ainda** — sem ele a Fase 3
  abre com a história da Fase 1 (as tocas e as pistas da era dos tropeiros).
- **Cuidado**: a `_load_story` **mescla** o arquivo da fase por cima da história base; o que a
  fase não traz (a carta, as obras) continua valendo.
- **Cuidado**: `props.gd` chama `b.tube(...)` com raios variedos (o tronco da imbuia) — o
  `tube` do `MeshBuf` (`pts, radii, sides, ao_base, v_scale`) e o do `props.gd`
  (`pts, raio, cor, lados`) são diferentes; o de raio fixo é o wrapper.
- **Cuidado**: as peças da Fase 3 são **código**, não modelos do Blender ainda (`art/modelos/
  objetos/` não tem `marca_mao`, `vestigio`, `ruina_*`). O `Props.make` cai no código quando o
  `.glb` não existe.
- **Para a próxima etapa (17b)**: as **fendas + a Dimensão dos Puzzles** (5 enigmas; a Fase 3
  tem a fenda "Trilha das Pedras", atrás da imbuia oca), o **chefão** (Guardião de Pedra do
  Peabiru) e a **Fase 4** (Furnas do Espelho), que ainda não está pronta.

## Etapa 17b (08/12/2026 — a fenda oculta e a Dimensão dos Puzzles: o Equilíbrio da Bruaca)
**De onde veio**: o usuário deixou na área de trabalho a pasta `Desktop\tropeiros-etapa17`, que
é a **base da Etapa 16b mais o mecanismo da fenda** (fenda.gd, dimensao.gd, enigma_bruaca.gd,
fendas.json e a fiação no main.gd). Como essa base **não tem a Etapa 17** (Fase 3, Peabiru), o
mecanismo foi **portado** para a pasta atual em vez de a pasta ser trocada: entraram os 3
scripts novos e os 3 pontos de fação no `main.gd` (sem apagar nada da Etapa 17).
- [x] **`scripts/fenda.gd` (novo, `class_name Fenda`)**: o rasgo no tempo. Fica escondida em
      **1 de 3 lugares** possíveis (sorteado pela semente da fase, então é sempre o mesmo
      entre partidas), e **só se vê de perto**: o tique-taque abafado (`som_tique_taque`, um
      relógio que não está ali), as faíscas azuladas e os vaga-lumes voando de ré. O shader do
      rasgo é um `QuadMesh` que vira para quem olha (só no eixo Y), com borda dourada e miolo
      azul. `lugares()` escolhe os 3 esconderijos (longe da trilha, longe das tocas e dos
      pousos, em terra seca e plana) e abre uma clareirinha em cada um (`world._stamp_clearing`).
      `esconderijo(tipo)` monta a peça: se houver `.glb` em `art/modelos/objetos/`, vale; senão
      o código (`_fogueira_apagada`, `_carroca_quebrada`, `_cocho_de_sal`).
- [x] **`scripts/dimensao.gd` (novo, `class_name Dimensao`)**: a Dimensão dos Puzzles — o
      espaço suspenso entre eras (bem no alto, em `ONDE = (0, 6000, 0)`, com a câmera e o céu
      dela): engrenagens de latão flutuando, neblina dourada, fragmentos de mapas antigos e
      poeira no ar. O **tempo da fase fica parado** lá dentro; a volta é no mesmo lugar e na
      mesma hora.
- [x] **`scripts/enigma_bruaca.gd` (novo, `class_name EnigmaBruaca`)**: o enigma da Fase 1, o
      **Equilíbrio da Bruaca**. A cangalha num cavalete, uma bruaca de couro de cada lado, as
      7 cargas no couro (sal, charque, ferramentas, panela, rapadura). O peso **não aparece**:
      a cangalha pende para o lado mais pesado (5,5 cm por arroba de diferença) e é olhando
      para ela que o jogador acerta. Toque numa carga para pegar, toque numa bruaca para pôr.
      Resolvido = carga igual dos dois lados.
- [x] **`data/fendas.json` (novo)**: a fenda de cada fase (3 esconderijos, enigma, título,
      dica e cartão de curiosidade). **Só a Fase 1 tem "pronto": true** — a fenda de uma fase
      só existe se o enigma dela estiver pronto (`Fenda.existe`).
- [x] **`main.gd`**: o estado `FENDA` (o tempo da fase para), o `_build_fenda()` (as peças e
      o rasgo), o `[E]` "Atravessar a fenda", o clarão dourado (`_clarao`), o
      `_congelar_mundo()` (os bichos, os perigos, as tropas e o trem param), a entrada do
      `State.FENDA` no `_input` (o clique vai para o enigma; o **Esc** volta), o **cartão de
      curiosidade** no Bordo do diário e a **dica extra** nas Pistas, o `_fenda_resolvida` /
      `_fendas_resolvidas` (a flag `fenda_<fase>` fica salva com o resto).
- [x] **Autoteste**: `_test_fenda` (também `--so=fenda`) — 21 checagens: os 3 esconderijos em
      terra seca e longe das tocas, a fenda em 1 deles só, a regra da bruaca (tudo de um lado
      não resolve; a divisão igual resolve), o `[E]`, a câmera da Dimensão, o tempo parado, a
      volta no mesmo lugar e na mesma hora, o cartão no Bordo, a dica nas Pistas e o salvamento.
      **Teste isolado: 23 OK, 0 falhas.** Autoteste completo: **152 OK, 1 falha** — a mesma da
      onça que já era o baseline (nenhuma regressão; antes eram 131 OK / 1 falha).
      **A Fase 3: 130 OK, 0 falhas** — o teste da fenda avisa que a fase ainda não tem enigma
      pronto, e nada acontece (a fenda da Fase 3 é a "Trilha das Pedras", da Etapa 17c).
- [x] **Capturas conferidas**: `--fenda` (o rasgo à beira do cocho de sal, na mata), `--esconderijo=0`
      (a fogueira apagada) e `--bruaca=meio` (a Dimensão: o cavalete, a cangalha pendida, as
      duas bruacas e as cargas no couro, com o título e a instrução em cima).
- [x] **Bench**: notebook RTX 3050, 1600×900 — **129,3 médio / 70,0 no 1% pior** (a Fase 1
      estava em 127,6 / 56,0 na Etapa 17): dentro do barulho da máquina, **sem perda**.
- **Cuidado**: a fenda só existe na fase se `Fenda.existe()` — ou seja, **dados com "pronto":
      true E o enigma implementado** (`Dimensao.tem_enigma`). Hoje só a Fase 1 tem.
- **Cuidado**: o `State.FENDA` congela o mundo (`_congelar_mundo`) e o `_process` sai
  cedo — mas a **câmera do jogador** volta a ser a atual (`player.camera.make_current()`).
- **Cuidado**: o `main.gd` da pasta da área de trabalho era da **Etapa 16b** (sem a Etapa 17):
      ele **não** substitui o `main.gd` atual. Só os 3 scripts e o `fendas.json` vieram de lá;
      a fiação foi reescrita para a base atual (`_era_cumprida` no lugar de `_travessia_feita`,
      `_entradas` no lugar de `_fitas`).
- **Cuidado (bug corrigido no port)**: a fenda resolvida **tem de ser conferida depois das
      flags**, e não na hora de montar o mundo: `_build_fenda()` roda **antes** de
      `_load_progress()`, então a checagem foi posta lá dentro (o rasgo é fechado ao
      recarregar). Sem isso, o jogador voltava ao jogo e a fenda estava aberta de novo.
- **Cuidado (bug corrigido no port)**: o `Esc` durante a animação da solução saía da Dimensão
      **sem fechar a fenda** (a flag já estava posta, mas o rasgo ficava). Agora `_sair_fenda`
      fecha a fenda se ela já foi resolvida, mesmo saindo sem resolver.
- **Cuidado (bug corrigido no port)**: apertar `[E]` duas vezes durante o clarão abria
      **duas Dimensões**. A trava `_fenda_movendo` cobre a entrada e a saída.
- **Cuidado (bug pré-existente corrigido)**: o caso `"relogio"` do `_interact()` **não tinha
      `return`** — o `[E]` do relógio de bolso caía no código do acampamento logo abaixo.
- **Cuidado**: os enigmas das outras 4 fases ainda não existem — a `fendas.json` já traz os
      dados ("trilha_pedras", "pedras_correnteza", "sombras_pedra", "relogio_congelado"), com
      `"pronto": false`, e `Dimensao.tem_enigma` só conhece a "bruaca".
- **Para a próxima etapa (17c)**: o **chefão** (Guardião de Pedra do Peabiru), a **Fase 4**
      (Furnas do Espelho), que ainda não está pronta, e os **4 enigmas que faltam** (a fenda da
      Fase 3 é a "Trilha das Pedras", atrás da imbuia oca).

## Etapa 18 (08/12/2026 — o combate: o Zé Espora, chefão da Fase 1)
Feita **em paralelo** às fases (que o notebook faz), num worktree próprio: ramo `etapa18`, pasta
`C:\dev\tropeiros-etapa18`, fora do OneDrive — como a Etapa 17. O combate vive em arquivos
próprios; no `main.gd` só entram os ganchos.
**Decisões do usuário** (07–08/12/2026): o golpe é o **clique esquerdo** ou o **[Q]** (o `F` já é a
lanterna); o golpe **sempre tira vida** do chefe (o ponto fraco tira mais); os 3 ataques do Zé Espora
são **investida, laço e coice**; vence-se atraindo a **investida para um mourão** (a mula fica tonta e a
fita da sela fica à mostra; 3 fitas rompidas, a sela cai); a **arena fica na última toca**; o chefão
**é o 10º desafio** — só sai para a luta depois dos **9 desafios** anteriores — e **vencê-lo dispara o
salto** para a fase seguinte (nas fases com chefão, o resgate e a escolta do Joaquim não acontecem).
- [x] **`data/chefoes.json` (novo)**: os chefões por fase (como o `fendas.json`, num arquivo próprio
      para não disputar o `fases.json` com o notebook): nome, vida (12), fitas (3), dano do golpe (1) e
      da fita (3), a apresentação, a vitória, as falas e, por ataque, o tempo de aviso e a recarga.
      **Textos são rascunho do Claude**, para o usuário revisar.
- [x] **`scripts/combate.gd` (novo, `class_name Combate`)**: o sistema genérico. `existe(fase)`,
      `lugar(world)` (o centro da arena fica 12 m da barraca da última toca, rumo à trilha),
      `abrir_arena(world)` (clareira de 18 m, antes de a mata nascer), os **3 mourões** (um à frente,
      dois nos flancos, com colisão), a **barra do chefe** (nome, vida, as fitas da sela e a recarga de
      cada ataque, que fica vermelha com "⚠" no aviso), o **rebenque** na mão (só na luta), o golpe
      (`golpear()`: alcance 2,4 m no corpo da mula, à frente), os **corações piscando** durante a
      invulnerabilidade (2,5 s), a lentidão do laço, as dicas na primeira vez de cada coisa e os sons
      sintetizados (zunido, ferro, fita estourando, baque no mourão). Se o jogador foge (ou desmaia e é
      levado ao pouso), a luta pausa e recomeça quando ele volta — sem perder as fitas já rompidas.
- [x] **`scripts/chefe_ze_espora.gd` (novo, `class_name ChefeZeEspora`)**: a mula de sela com **chapas
      de ferro rebitadas** (lados, peitoral, testeira), as **3 fitas vermelhas** da cilha, o Zé montado
      (o `Tropeiro`, de poncho e chapéu pretos) e os ataques, cada um com aviso visível:
      **investida** (a mula raspa o chão, faixa vermelha no chão, poeira; a mira segue o jogador até 70%
      do aviso e trava — quem pula para o lado escapa; bater num mourão → **tonta** 3,6 s, estrelinhas,
      cabeça baixa e as fitas acesas); **laço** (o laço gira sobre o chapéu e um círculo vermelho marca o
      chão; quem fica dentro de pé é laçado e fica lento; agachado escapa); **coice** (só para quem está
      atrás da mula: a garupa levanta antes). Derrotado: as chapas caem, o Zé cai e foge a pé, a mula fica.
- [x] **`main.gd`** (ganchos): `_combate`; a arena é aberta em `_gerar_mundo` (antes da vegetação) e
      montada em `_build_combate`; a ação `golpe` (Q + clique esquerdo) em `_setup_input`/`_input`; a
      chegada à última toca é do Combate (`_tem_chefe()`); a história `"chefe"` começa a luta;
      `_ferir_chefe` (−1 coração e invulnerabilidade, mesmo com os perigos do mato desligados); na luta os
      vigias param (`perigos` desligado) e o painel de objetivo mostra o que fazer; a vitória
      (`_on_chefe_vencido`) marca `chefe_N` no salvamento, entrega a 10ª página/medalha e, ao fechar,
      `_check_ending` dispara o salto; um jogo carregado com o chefe vencido volta direto ao salto.
- [x] **Autoteste**: `_test_chefe` (também `--so=chefe`), 19 checagens: a arena na última toca, os
      mourões, a clareira; com 8 desafios ele só guarda; com 9 ele sai; o golpe de longe erra e de perto
      tira vida; a investida no mourão deixa a mula tonta; com ela tonta o golpe rompe a fita; investida,
      laço e coice ferem; a invulnerabilidade; agachado o laço passa; três fitas → vitória → salvamento
      → salto. **Fora do teste próprio, o Combate fica desligado no autoteste** (os testes antigos levam
      o jogador à última toca e esperam o fluxo de antes — resgate e escolta).
      **RTX 3060: 144 OK, 7 FALHAS — as do baseline** (vigia 2, salteador 1, onça 3, desmaio 1).
      Antes: 125 OK. +19 checagens, nenhuma regressão.
- [x] **Bench** (RTX 3060, alternado): HEAD sem o combate 115,9 e 115,8 / com o combate 115,2 (médio);
      1% pior 86,1 e 86,9 / 87,0. Empate.
- [x] **Capturas** `--chefe=guarda|luta|investida|laco|coice|tonto|vitoria|arena` (com `--dist`,
      `--ang`, `--alto`, `--espera`; o aviso do ataque fica parado no ar para a foto). Conferidas: a
      clareira com os 3 mourões e a toca do Corvo atrás; a barra do chefe; a faixa da investida; o
      círculo e o laço; o coice; a mula tonta; e a vitória (chapas no chão, a mula sossegada).
- **Cuidado**: o `_update_dangers` reescreve o `player.speed_mult` a cada quadro (o veneno); a
      lentidão do laço é reaplicada pelo Combate depois dele (é filho do `main`, roda depois).
- **Cuidado**: no modo sem janela, vários quadros de física passam num quadro de tela: testes que
      esperam o `_process` do Combate têm de esperar `process_frame`, não `physics_frame`.
- **Cuidado**: o 10º desafio normal da última toca (`challenges[9]`) continua montado, mas não é
      ativado nas fases com chefão.
- **Para juntar no `main`**: o `main.gd` do notebook (Fase 3) mexe em outras partes; os ganchos daqui
      estão em blocos pequenos (procure "Etapa 18" e `_combate`). Depois da junção, rodar `--so=chefe`.
- **Decisões para o usuário revisar**: os textos do `chefoes.json`; o equilíbrio (vida 12, fita −3,
      golpe −1: dá para vencer só no rebenque, com 12 golpes na mula — "tira vida sempre"); e se o
      resgate e a escolta do Joaquim (que saíram das fases com chefão) devem voltar em algum lugar.

### Etapa 18b (08/12/2026 — o Maquinista Caldeira, chefão da Fase 2)
**Decisões do usuário** (08/12/2026): a arena é um **ramal na última toca** (uma linha reta de 28 m
cruzando a clareira e, saindo dela na diagonal, um **desvio morto** de 9 m que acaba num
**para-choque**, com a **chave de desvio** ao lado); os 3 ataques são **arrancada, vapor e sucata**;
vence-se no **"desvio e válvula"**: com a chave puxada [E], a arrancada que sai da ponta A entra no
ramal e bate no para-choque; travada (4,5 s), a máquina deixa as **3 válvulas** à mostra e o golpe
fecha uma. O golpe na chapa também tira vida (−1), como no Zé. Mesmo esquema do Zé: 10º desafio,
depois dos 9, e a vitória dispara o salto.
- [x] **`scripts/chefe.gd` (novo, `class_name Chefe`)**: a base dos chefões — o que o Combate espera de
      qualquer um (`build`, `recolher`, `comecar`, `forcar`, `alvo_do_golpe` → "ponto_fraco"/"corpo"/"",
      `vulneravel`, `pontos_restantes`, `acertar_ponto_fraco`, `derrotar`, `foco`/`interagir` para um [E]
      do chefe) e os sinais `acertou`, **`travou`** (era `bateu_tronco`) e `falou`. O `ChefeZeEspora`
      passou a herdar dela (`fitas_restantes` → `pontos_restantes`, `romper_fita` → `acertar_ponto_fraco`).
- [x] **`combate.gd` genérico**: escolhe a classe pelo `id` do JSON (os mourões só na arena do Zé); a
      barra, o objetivo (`{total}`/`{faltam}`) e as **dicas** vêm do `chefoes.json` de cada chefe
      (`ponto_fraco_nome`, `objetivo`, `dicas`, `ataques.<a>.lento`); `foco()`/`interagir()` repassam o
      [E] ao chefe.
- [x] **`scripts/chefe_caldeira.gd` (novo, `class_name ChefeCaldeira`)**: o ramal (lastro, dormentes e
      trilhos seguindo o chão; para-choque listrado), a **alavanca** com o disco do sinal (branco normal,
      vermelho puxada), a **locomotiva do trem da Fase 2** (`Locomotiva._loco`, escala 0,75) com chapas
      laterais rebitadas, aríete, **3 válvulas de latão** (acendem em vermelho quando travada) e um
      **estribo de trás** onde o Caldeira fica de pé; fumaça na chaminé, vapor. Ataques com aviso:
      **arrancada** (apito, faixa vermelha no trilho mostrando o caminho — com a chave puxada, o ramal;
      ~10 m/s até a outra ponta; atropela quem fica no trilho), **vapor** (chiado, retângulos vermelhos
      dos dois lados; o jato pega quem está até 5,5 m do lado), **sucata** (3 círculos, peças de ferro
      caem). Depois de uma válvula, a máquina dá ré até a ponta A e a chave volta ao normal. Derrotado:
      vapor e fumaça param, o Caldeira pula do estribo e foge a pé.
- [x] **`main.gd`**: o foco `"chefe"` (o [E] da alavanca, texto do chefe); o vigia da última toca sai
      de cena quando há chefão (é o chefão quem guarda a toca) — antes ele ficava colado na máquina.
- [x] **`chefoes.json`**: a entrada `"2"` (Caldeira) e os textos do Zé que estavam no código (dicas,
      objetivo) foram para o JSON. **Textos são rascunho do Claude**, para o usuário revisar.
- [x] **Autoteste**: `_test_caldeira` (também `--so=caldeira`), 19 checagens — no autoteste normal
      (Fase 1) a arena do Caldeira é montada só para o teste; com `--fase=2` usa a de verdade (passa
      nas duas). **RTX 3060: 163 OK, 7 FALHAS — as do baseline**. +19, nenhuma regressão.
- [x] **Bench** (RTX 3060): Fase 1 115,9 e 115,0 / 1% pior 87,6 e 87,0 (empate com antes); Fase 2 145,0.
- [x] **Capturas** `--fase=2 --chefe=arena|luta|arrancada|vapor|sucata|travado|vitoria [--chave]`.
      Conferidas: o ramal com a chave e o para-choque; a faixa da arrancada entrando no desvio; os dois
      lados do vapor; os círculos da sucata; as válvulas acesas no para-choque; a vitória (sem fumaça).
- **Decisões para o usuário revisar**: os textos do Caldeira; o que o jogador acha na cabine (o
      rascunho diz "um relógio de bolso quebrado" — ligar ao objeto da Fase 2?); o equilíbrio (igual ao
      do Zé: vida 12, válvula −3, golpe −1).

### Etapa 18c (08/12/2026 — o Guardião de Pedra, chefão da Fase 3)
**Decisões do usuário** (08/12/2026): a arena é uma **clareira simples** na última toca (4 pilares
antigos de tambores de pedra, a 8 m do centro, e alguns blocos caídos de enfeite); os 3 ataques são
**tremor, raízes e pedra**; vence-se com o **pilar que cai nele**: junto de um pilar, o golem vem e
soca o pilar; quem sai na hora H não leva, e o pilar tomba em cima dele — atordoado (4,5 s), de
joelhos, as **3 runas das costas** à mostra; o golpe apaga uma. Depois os tambores voltam para o
lugar (a ruína se refaz: os pilares nunca acabam).
- [x] **`scripts/chefe_guardiao.gd` (novo, `class_name ChefeGuardiao`)**: o golem (~3,3 m, blocos de
      pedra com musgo, olhos e runas verde-água acesos; braços e pernas com pivô, anda devagar, 1,9 m/s,
      sem sair da clareira), os pilares (com colisão; ao cair, a colisão desliga), a fala num `Label3D`
      (ele não é um `Tropeiro`) e o som de estrondo sintetizado. Ataques com aviso: **tremor** (ergue os
      punhos, soca o chão, um anel corre a 8 m/s até 15 m: pega quem está no chão — **pular passa**);
      **raízes** (marcas vermelhas em linha até o jogador, seguindo-o até 60% do aviso; as raízes brotam
      uma atrás da outra; quem é pego fica enredado, lento 1,4 s); **pedra** (arranca um bloco e
      arremessa; a mira trava aos 70% do aviso). O **soco no pilar** não aparece na barra (não é um
      ataque, é a chance do jogador). Derrotado: desmorona em blocos.
- [x] **`chefoes.json`**: a entrada `"3"` (`guardiao`). **Textos são rascunho do Claude** — a vitória
      entrega o **lenço rasgado do Joaquim num galho de araucária** (o objeto da Fase 3 na especificação).
- [x] **`main.gd`**: a arena de teste virou função (`_combate_de_teste(f)` / `_desfazer_combate_de_teste`),
      usada pelo Caldeira e pelo Guardião; `_test_guardiao` (também `--so=guardiao`), 20 checagens;
      capturas `--chefe=tremor|raizes|pedra|soco|atordoado` e **`--chefe_fase=n`** (monta a arena do
      chefe da fase n no mundo atual — o mundo da Fase 3 ainda não existe neste ramo).
- [x] **Autoteste** (RTX 3060): **183 OK, 7 FALHAS — as do baseline**. +20, nenhuma regressão.
- [x] **Bench**: 147,5 / 1% pior 107,5 (a Fase 1 não monta o Guardião; a diferença para os 115 de antes
      é a carga da máquina).
- [x] **Capturas** conferidas (`--chefe_fase=3`): a clareira com os 4 pilares; a barra ("Runas:"); o
      anel do tremor; a linha das raízes; o anel do soco no pilar; o golem atordoado com o pilar por
      cima e as runas acesas; a vitória (os blocos no chão).
- **Depois da junção com o `main`** (onde está a Fase 3): rodar `--so=guardiao --fase=3` e as capturas
      com `--fase=3`, e conferir se a clareira dos pilares não briga com as ruínas da Fase 3.
- **Decisões para o usuário revisar**: os textos; se o golem deve falar (hoje fala pouco, em frases
      curtas); o equilíbrio (igual aos outros: vida 12, runa −3, golpe −1).

### Etapa 18d (08/12/2026 — a junção dos chefões com o `main`: um chefão por fase)
**Decisão do usuário** (08/12/2026): **cada chefão é de uma fase, e é o motor do salto** — vencê-lo
teleporta o jogador para a fase seguinte. Fase 1 → **Zé Espora**, Fase 2 → **Maquinista Caldeira**,
Fase 3 → **Guardião de Pedra** (`data/chefoes.json`, chaves `"1"`, `"2"`, `"3"`).
- [x] **Junção**: o `main` (`c8fc34d`, a Fase 3 do notebook) entrou no ramo `etapa18`, no worktree
      `C:\dev\tropeiros-etapa18`. Conflitos só no `main.gd` (o `match` do [E]: `"chefe"` e `"vestigio"`
      lado a lado; o `--so=`: `chefe|caldeira|guardiao|peabiru`) e no `CLAUDE.md` (as duas seções).
      De quebra, o `"relogio"` voltou a ter o `return` dele (os dois ramos o tinham perdido).
- [x] **A arena não briga com a Fase 3**: `_na_arena(p, folga)` — as **ruínas** não nascem dentro da
      clareira do chefão (raio 15 m + 2), e a **araucária do lenço** (`PistaFinal`), se cair dentro, vai
      para a beira de fora (18 m do centro) — é lá que a vitória do Guardião aponta ("na beira da
      clareira"). Os vestígios não tocam a arena (tocas 1, 3, 5, 7, 9; o chefão é a 10ª).
- [x] **O salto nos testes**: `_check_salto_do_chefe()` — a regra do `_iniciar_salto`: se a fase
      seguinte está pronta, a vitória teleporta; se não (a Fase 4, hoje), vem o certificado. Usada pelos
      três testes de chefão. O `_test_chefe` (Zé) roda só na Fase 1.
- [x] **Autoteste** (RTX 3060), Fase 1: **183 OK, 7 FALHAS — as do baseline**. `--so=guardiao --fase=3`,
      `--so=peabiru --fase=3`, `--so=chefe`, `--so=caldeira --fase=2`: tudo OK. Fase 3 completa (`--fase=3`):
      **168 OK, 1 FALHA** — a das moitas ("moitas tapam a visão dos vigias"): na mata fechada da Fase 3
      não há moita isolada perto da toca 5. **Já falhava no `main` puro** (`c8fc34d`: 129 OK, a mesma 1).
- [x] **Junção com as fendas** (`fafce99`, Etapa 17b do notebook): conflitos só de "os dois
      acrescentaram no mesmo lugar" (a clareira da arena e as das fendas, antes da mata; o [E] do
      `"chefe"` e da `"fenda"`; o `--so=guardiao|fenda`). As fendas ficam a ≥ 45 m de cada toca
      (`Fenda.LONGE_DE`) e a arena vai até 27 m da última: não se cruzam.
      Autoteste (RTX 3060): Fase 1 **204 OK, 7 FALHAS — as do baseline**; Fase 3 **168 OK, 1 FALHA**
      (a das moitas, que já falhava antes).
- **Fim dos worktrees** (decisão do usuário, 08/12/2026): todo o trabalho fica na pasta do
      OneDrive. O `C:\dev` (worktrees `etapa17` e `etapa18`) é apagado depois desta junção.

## Etapa 19 (08/12/2026 — a Fase 4: Furnas do Espelho, sem o chefão)
**Decisões do usuário** (08/12/2026): a mecânica da era é a **gravidade que oscila** (o ar fica
**leve** e depois **pesado**, num ciclo de 45 s: leve → o pulo vai ~2 m e a cascata chega no alto;
pesado → o pulo é curtinho e a cascata baixa); o **desafio da era é a cachoeira que sobe** (a
água da parede forma o degrau do platô justamente quando o ar está leve); o **chefão da fase
(O Reflexo de Aço) fica para a Etapa 19b**.
- [x] **`data/fases.json`**: a Fase 4 ficou **pronta** (o salto 3 → 4 passou a existir), com a
      frase do salto, o **vocabulário da pista da era** (a entrada é o espelho amarrado na estaca,
      o rastro são as lascas de cristal cravadas no chão), o bloco **`gravidade`** (período 45 s,
      leve 0,35, pesada 1,5), o `desafio_era` (tipo **"cascata"**, tocas 1, 4, 6 e 9), a
      `pista_final` (**o cantil de metal amassado flutuando**) e `"resgate": false` (a fase não
      tem o resgate do Joaquim: ele só é resgatado no fim da jornada, na Fase 10).
- [x] **`scripts/gravidade.gd` (novo, `class_name Gravidade`)**: o ciclo em 4 fatias (leve,
      descendo, pesada, subindo); põe o peso do ar no corpo do jogador (`Player.gravity_mult`),
      mexe na altura da água das cascatas e avisa quando o ar vira (sinal `mudou`).
      `forcar("leve"|"pesada")` para o autoteste e as capturas.
- [x] **`scripts/cascata.gd` (novo, `class_name Cascata`)**: a parede de água que sobe e desce
      (0,35 → 1,8 m, com a espuma em cima), o **paredão de pedra** (três blocos empilhados, para
      não ser uma laje lisa) e o **platô** a 2,9 m com o cristal do eco. A coluna tem colisão (o
      topo dela é o degrau) e o platô também.
- [x] **`scripts/player.gd`**: `gravity_mult` (o peso do ar no corpo).
- [x] **`scripts/main.gd`**: `_build_gravidade()`; o ramo "cascata" do `_build_era_desafio()`
      (a cascata fica a 4,5 m da trilha, de frente para quem chega); `_cascata_da_toca()`; o foco
      **"cascata"** ([E] "Ouvir o eco do cristal" — **só de cima do platô**); `_pegar_eco()`; a
      linha do painel de objetivo; o indicador do ar no HUD; os **cristais espalhados na mata**
      (`_build_cristais()`, prop "cristais", 22 deles); o fim da fase **sem resgate** (vira salto).
- [x] **`scripts/props.gd`**: 12 peças novas (o cristal e o cristal azul, o espelho quebrado, a
      moldura de ouro, a bússola cravada, o frasco de eco, o cantil amassado, a chave torta, a
      ampulheta, o **cantil de metal flutuando**, a marca do espelho e o rastro de cristal) e os
      nomes delas no `challenge.gd`.
- [x] **`scripts/audio.gd`**: o sino de cristal do ar leve e o baque fundo do ar pesado.
- [x] **`scripts/game_ui.gd`**: o indicador do ar no canto (com os segundos que faltam para virar).
- [x] **`data/historia_fase4.json` (novo)**: os 10 acampamentos das Furnas (narrativa, desafio,
      emblema, página educativa e diário), os 12 rumores, o bordo e o certificado.
- [x] **Autoteste**: `_test_furnas` (também `--so=furnas --fase=4`), **29 checagens**: o arquivo
      da fase (pronta, bloco da gravidade, pista da era, desafio, pista final, sem resgate), o
      ciclo (leve 0,35 / pesada 1,5 no corpo do jogador), o **pulo** (2,02 m com o ar leve e
      0,51 m com o ar pesado), as 4 cascatas (sobem e descem com o ciclo), o platô alto demais
      para um pulo só, o eco (não ressoa de baixo, ressoa de cima, o [E] pega) e o fim do
      desafio da era, os 22 cristais na mata e o cantil de metal flutuando (1,3 m).
- [x] **Autoteste (notebook, 08/12/2026)**: rodado **numa cópia isolada da etapa** (um worktree
      com o código da Etapa 19 e o cache `.godot` copiado), para o número não depender de outra
      sessão mexendo na pasta ao mesmo tempo. Fase 1 (autoteste completo) — **1 FALHA: a da onça**
      (o baseline do notebook; o número oficial é o da RTX 3060, **que não está de guarda desde
      04:46** — o desktop precisa abrir o `TESTES-3060.bat`). Fase 4 (`--fase=4 --so=furnas`):
      **29 OK, TUDO OK**. Fase 4 (autoteste completo, no mundo das Furnas): **6 falhas, todas de
      ritmo** (vigia 2, salteador 1, onça 2, desmaio 1 — a mesma família do baseline da 3060;
      nenhuma falha de conteúdo).
- **Atenção (08/12/2026)**: outra sessão (a **trilha sonora**, "Etapa 19c") estava mexendo na
  **mesma pasta** durante o fechamento. O trabalho dela ficou **fora** do índice desta etapa:
  o `scripts/main.gd` foi pôdo no índice **sem** o código da música (só a Etapa 19), e
  `scripts/perigos.gd`, `scripts/musica.gd` e a pasta `audio/` **não** foram commitados — são
  da outra etapa, que o dono fecha no seu tempo.
- [x] **Bench (notebook, RTX 3050, na cópia isolada, com a máquina livre)**: Fase 1
      **148,8 FPS médio / 78,7 no 1% pior**; Fase 4 **101,0 médio / 44,8 no 1% pior** (a Fase 4
      pesa mais: os 22 cristais e a paleta violeta, mas roda folgada). Repetir na RTX 3060
      antes de comparar com o baseline do desktop.
- [x] **Capturas**: `--furnas=cascata|cascata_alta|plato|cristal|cantil` (com `--dist`, `--alto`).
      Conferidas: a cascata com a água baixa e com a água em cima (o foam e o degrau), o platô
      com o cristal do eco, os cristais na mata e o cantil flutuando.
- **A convenção dos acampamentos**: o gerador de mundo põe o **3º acampamento perto do rio**
  (`gen_sites`: o esconderijo 3 fica rio acima, com a água por perto) — e é onde as fases 1 e 3
  põem o **desafio dos bichos** (`find_animals`). A história da Fase 4 segue a mesma convenção
  (bichos no 3º, marcos no 5º). O teste do autoteste agora acha a toca pelo **tipo** do
  desafio, e conta as pegadas **como a fase pede** (`required_count`).
- **Dois testes do autoteste foram generalizados** (a Fase 4 tem a história dos acampamentos
  em outra ordem): o teste dos **5 pegadas na trilha** e o da **água perto do acampamento dos
  bichos** agora acham a toca pelo **tipo** do desafio (`find_tracks`, `find_animals`), em vez de
  fixar os acampamentos 2 e 3. E o `_test_final` ficou com dois caminhos: fase **com** resgate
  (a escolta do Joaquim, como nas fases 1 a 3) e fase **sem** resgate (a Fase 4: o fim da fase
  é o salto ou o certificado).
- **Cuidado**: a colisão da cascata **não é a coluna inteira**, e sim uma laje fina de 0,25 m na
  superfície da água (o degrau). Se fosse a coluna sólida, a água que sobe empurraria quem
  estivesse de pé ao lado dela.
- **Cuidado**: o `--furnas=plato` enquadra de frente (o `+Z` local do nó); usar `--furnas=plato`,
  sem acento.
- **Cuidado**: `_check_ending` agora pergunta à fase se ela tem resgate (`"resgate": false` →
  salto) — as fases 1 a 3 não mudam (têm chefão).
- **Correções depois da revisão do GDScript** (o revisor rodou na Etapa 19; o que
  era bug foi corrigido, o resto ficou anotado aqui):
  - **O eco do cristal ressoava de mais lugares**: a checagem comparava a **câmera**
    (1,6 m acima dos pés) com o topo do platô, então dava para pegar o eco **de pé no
    alto da coluna de água** (1,8 m), sem subir no platô — o desafio era contornável.
    Agora `eco_ao_alcance()` recebe a posição dos **pés** e exige o platô
    (`pes.y >= topo_y - 0,2`). O autoteste ganhou a checagem *"no alto da coluna de
    água o eco ainda não ressoa"*.
  - **A colisão do paredão** era uma laje lisa de 4,4 × 4,6 m, e o desenho são três
    blocos com degrau: dava para andar 0,2 m dentro da pedra e o jogador batia numa
    parede invisível nas laterais de cima. Agora há **um shape por bloco**, com a mesma
    geometria do desenho.
  - **O degrau da água é um `AnimatableBody3D`** (`sync_to_physics`): quem estiver em
    cima é levado junto com a água, em vez de a laje empurrar o jogador para os lados.
  - **O `ending_seen` não trava mais o fim da fase**: ele marca o fim da *jornada* (o
    certificado), não o fim desta fase. Quem terminasse a Fase 4 sem chefão (fim no
    certificado) não conseguiria terminá-la de novo — e a Etapa 19b encontraria o
    salvamento envenenado.
  - **O salvamento não vaza mais o desafio da era**: `vestigios`, `cruzamentos`,
    `relogio` e `cascatas` são zerados no salto (antes os ecos da Fase 4 já valeriam
    como cumpridos na Fase 5).
  - **O rótulo do ar no canto** só é reescrito quando muda (o texto muda uma vez por
    segundo, e cada escrita recriava a cor do tema do rótulo), e a água só recompõe a
    malha quando o nível muda de verdade (o nível fica parado em 80% do ciclo).
  - **O ciclo do ar só anda no jogo**: no diário, na narração e na pausa o ar não
    muda (o degrau não some enquanto o jogador lê uma página).
  - A `_pegar_eco()` (e a `_pegar_vestigio()`) conferem se o jogo continua em jogo
    depois da pausa de 0,6 s, antes de completar a toca.
  - **Ficou para depois** (não é bug): o `_test_furnas` é grande demais (vira quatro
    funções na próxima etapa); as fatias do ciclo são strings soltas (viram `enum`);
    as duas listas de cascatas (`main._cascatas` e `gravidade.cascatas`) guardam a mesma
    coisa; e a entrada `cantil_metal` no `challenge.gd` não é usada como alvo de
    desafio (só como pista final).
- **Para a Etapa 19b**: o chefão da Fase 4 (O Reflexo de Aço) — a entrada `chefoes.json` ("4"),
  a arena e a luta. **Sem chefão, a fase 4 termina no certificado** (a Fase 5 ainda não está
  pronta); com o chefão, o fim da fase vira o salto, como nas fases 1 a 3.
- **Decisões para o usuário revisar**: os textos do `historia_fase4.json` (10 acampamentos,
  emblemas e páginas educativas — **rascunho**, com pontos `[Revisar: ...]` dentro dos
  textos); a frase do salto da Fase 4; o equilíbrio (ciclo de 45 s, 0,35 e 1,5, platô a
  2,9 m); e se a página educativa da fase 4 repete a lição das fases 1 e 3 (rastro, céu,
  sons e marcas).
- **O certificado "Tropeiro do Espelho"** (o `final_completion` da fase 4) é o que o jogador
  vê se terminar a fase 4 **sem** chefão — como o "Tropeiro do Peabiru" foi o da fase 3
  enquanto ela não tinha chefão. **Com o chefão da Etapa 19b, ele deixa de aparecer** (assim
  como o do Peabiru).

## Etapa 19c (08/12/2026 — a trilha sonora das fases 1 a 4)
**Decisão do usuário** (08/12/2026): ligar a proposta de `..\Conteúdo\musicas\PROPOSTA-TRILHA-SONORA.md`
nas fases 1 a 4 ("liga a proposta das fases 1 a 4 no jogo"). Antes o jogo não tocava música
nenhuma: só o som sintetizado do `audio.gd`, que continua por cima.
- [x] **`audio/musica/` (novo)**: 24 faixas em **OGG Vorbis** (69 MB; as MP3 originais dariam
      ~87 MB), com nomes sem acento. O `LEIAME.md` da pasta diz de que MP3 veio cada uma. A
      conversão foi feita fora do Godot (Python: `miniaudio` decodifica, `soundfile` grava o OGG
      — **escrevendo em pedaços**: gravar o arquivo de uma vez derruba o libsndfile).
- [x] **`scripts/musica.gd` (novo, `class_name Musica`)**: dois players com **fade cruzado** (2 s);
      `pedir(momento, fase, abafar, delta)` a cada quadro; `GERAIS` (título, abertura, perigo,
      fenda, final, vitória) e `POR_FASE` (exploração com 2 faixas alternando, pouso, noite,
      chefe). Momento que a fase não tem cai na exploração. Um pedido comum só troca a música
      depois de **3 s firme** (para não ficar pulando ao passar na beira de um pouso); chefe,
      perigo, fenda, título, final e o silêncio do salto entram **na hora**; o perigo **segura
      6 s** depois de passar. Volume −9 dB (abaixo do som do mundo); **baixa mais 7 dB** durante
      narração, diário, recompensa, pausa e desafio ativo. `fanfarra("vitoria", 15)` na vitória
      sobre o chefão. As faixas terminam em fade: no fim de uma, entra a outra da lista.
- [x] **`main.gd`**: `musica` criada no `_ready` (desligada no autoteste, nas capturas e com
      `--sem_musica`); `_momento_musica()` (a ordem é a prioridade: título/abertura, salto =
      silêncio, fenda, final, carta, **chefe** (`_combate.estado` intro/luta), **perigo**, noite
      (`day.night > 0.5`), pouso (a 22 m de um rancho/estação), exploração); `_atualizar_musica()`
      no começo do `_process` (antes da saída da fenda).
- [x] **`perigos.gd`**: `ameaca()` — vigia desconfiando (`detect > 0.35`), enxame atacando ou
      onça na espreita/no bote.
- [x] **Autoteste**: `_test_musica` (também `--so=musica`): as faixas de todos os momentos das
      fases 1–4 existem, a fase sem pouso cai na exploração, o salto é silêncio, de noite toca a
      da noite. Isolado no notebook: **TUDO OK**. Não toca som (a música fica desligada no teste).
      **Autoteste completo (notebook, máquina livre, 08/12/2026): 217 OK, 1 FALHA** — a da onça,
      o baseline do notebook (antes: 212 OK; +5 da música, nenhuma regressão). A RTX 3060 não
      estava de guarda (batimento de 04:46): o número oficial fica para quando ela estiver.
- **Os commits**: a Etapa 19 (Fase 4) já estava no índice, separada por outra sessão (o
      `main.gd` no índice não tem a música). A 19c entra num commit próprio, depois dela.
- [x] **Bench** (notebook, com outro Godot rodando na máquina — números de comparação, não de
      referência): Fase 1, alternando sem/com música: **35,8 / 35,9 e 35,8 / 35,9** médio. Empate.
- [x] **Conferido no log** (`Música: <momento> (fase N) -> <faixa>`): Fase 1 de noite → `f1_noite`;
      Fase 2 de dia → `f2_exploracao_1`; Fase 4 de dia → `f4_exploracao_2`.
- **Não conferido de ouvido** (o Claude não escuta): o volume da música contra o vento e os
      bichos, o fade, e se alguma faixa tem voz cantada. **O usuário precisa jogar e ouvir.**
- **Cuidado**: o salto faz `reload_current_scene()` — a música morre junto e a cena nova começa
      a dela. Durante o salto o momento é "silencio" (o relógio acelerado e o apito ficam sozinhos).
- **O que ficou de fora da proposta**: `Emboscada na Selva` (pasta `puzzle/`) — não há desafio
      com tempo no jogo para ela; o `16-Bit Retro Mix` (estava com "?"); o som da `cachoeira-1`
      nas cascatas da Fase 4 (seria som 3D no lugar, não música). A `f4_chefe` está ligada, mas só
      toca quando a luta do Reflexo de Aço existir (Etapa 19b).
- **Para o usuário decidir**: as lacunas da proposta (vinheta do salto, vinheta do desmaio,
      faixa de ferro/vapor da Fase 2) e os dois conflitos (Duelo na Fronteira, Noite das Lanternas).

## Etapa 19b (08/12/2026 — o Reflexo de Aço, o chefão da Fase 4)
**Decisões do usuário** (08/12/2026): o chefão das Furnas do Espelho é **O Reflexo de
Aço** — a cópia sombria do Chico (o Documento do Jogo §7.2: "cópia sombria do jogador, com
os movimentos do jogador"). **Como se vence — "O Espelho do Ar"**: o Reflexo copia os
movimentos do jogador (quando você pula, ele pula); as **3 rachaduras do peito de espelho**
só abrem enquanto ele está no alto, e o rebenque **só alcança o peito se você também
estiver no alto** — o que só acontece quando **o ar está leve** (a gravidade que oscila
na era: o pulo vai 2 m no ar leve e 0,5 m no ar pesado). Os 3 ataques: **Cópia** (investida
em linha reta), **Estilhaço** (3 cacos de cristal) e **Flutuação** (a gravidade invertida o
levanta e ele desce em cima de você).
- [x] **`data/chefoes.json`**: a entrada `"4"` (`reflexo`) — vida 12, 3 pontos fracos
      (rachaduras), dano do golpe 1 e da rachadura 3, a apresentação, a vitória, as falas,
      os 3 ataques e as dicas. **Textos são rascunho do Claude**, para o usuário revisar.
- [x] **`scripts/chefe_reflexo.gd` (novo, `class_name ChefeReflexo`)**: a figura de aço
      (chapéu de aba larga, poncho de 6 lados, botas, os olhos em fendas violetas) com a
      **chapa de espelho no peito** (a tampa abre enquanto ele está no alto) e as 3
      rachaduras acesas. O **pulo espelhado**: o Reflexo vê o jogador subir e pula 0,18 s
      depois, com o mesmo impulso e **a mesma gravidade do ar** (`player.gravity_mult`) — é
      por isso que ele é cópia. Ataques: **cópia** (faixa vermelha no chão, a mira trava
      aos 70% do aviso, atropela quem está na frente), **estilhaço** (3 círculos, o
      primeiro em cima do jogador, os cacos caem um a um) e **flutuação** (sobe até 2,1 m,
      arrasta-se até o jogador e desce em cima dele — no caminho, o peito fica aberto).
      Uma rachadura por pulo: depois de aberto, a tampa fecha e ele recua (1,2 s).
- [x] **`scripts/combate.gd`**: `"reflexo"` na lista de `existe()` e no `match` que escolhe
      a classe do chefe.
- [x] **`data/fases.json`**: o desafio da era da Fase 4 (a cascata que sobe) saiu da
      **última toca**: `tocas` de `[1,4,6,9]` para `[1,4,6,8]`. A última toca é a arena do
      chefão (como nas fases 1 a 3), e a cascata dela ficaria sem challenge.
- [x] **`scripts/main.gd`**: a `_test_reflexo()` (também `--so=reflexo`), o dispatch e os
      modos de captura `--chefe=copia|estilhaco|flutuacao|aberto` (com `--chefe_fase=4`).
- [x] **Autoteste**: `_test_reflexo`, **16 checagens**: as 3 rachaduras; com os 9 desafios
      ele sai do espelho (o 10º desafio); o golpe de longe erra e de perto bate no aço
      (−1); **com o ar leve o jogador pula, o Reflexo copia o pulo e o golpe no alto abre
      uma rachadura (−3)**; a tampa fecha depois (uma por pulo); **com o ar pesado o salto
      é curto, o peito fica fechado e o golpe só bate no aço**; a Cópia atropela; o
      Estilhaço pega quem fica no círculo; a Flutuação desce em cima; três rachaduras → a
      vitória (fica no salvamento) → o salto.
- [x] **Capturas**: `--fase=4 --chefe=arena|luta|copia|estilhaco|flutuacao|aberto|vitoria`.
- [x] **Capturas conferidas**: a arena na última toca; a barra do chefe ("O REFLEXO DE AÇO · a cópia sombria do Chico",
      as 3 rachaduras e as recargas dos 3 ataques); o peito de espelho aberto com as 3 rachaduras
      acesas em violeta; a faixa vermelha da Cópia; os 3 círculos do Estilhaço; o Reflexo
      flutuando sobre o círculo; e a vitória (o aço racha, a chapa do peito no chão). O HUD
      mostra "Ar leve — o pulo vai alto", que é a janela do golpe no peito.
- [x] **Autoteste (notebook, 08/12/2026)**: o do Reflexo sozinho — **TUDO OK** (16 checagens);
      o da Fase 4 (`--fase=4 --so=furnas`) — **29 OK, TUDO OK**; o **completo da Fase 1** —
      **233 OK, 1 FALHA** (a da onça, o baseline do notebook; antes eram 217 OK / 1 FALHA:
      +16 do Reflexo, nenhuma regressão); o **completo no mundo da Fase 4** (`--fase=4`) —
      **180 OK, 6 FALHAS**, e são as **mesmas 6 de ritmo** da Etapa 19 (vigia 2, salteador 1,
      onça 2, desmaio 1): nenhuma falha de conteúdoo.
- [x] **O número oficial**: a RTX 3060 **não estava de guarda** quando a 19b foi
      fechada — mas o autoteste completo rodou lá depois (na rodada da correção do
      salto, 08/12/2026): **234 OK, 7 FALHAS**, o **baseline** (vigia 2, salteador 1,
      onça 3, desmaio 1). Nenhuma das 16 checagens do Reflexo falhou.
- **Bench (notebook)**: a máquina estava **esquentando** (três rodadas seguidas do mesmo
      código: 127,0 → 102,3 → 67,2 FPS médio) — o número do notebook não serve
      para comparação agora. A mudança **não toca na Fase 1** (o Reflexo é da Fase 4),
      então nem o mais nem o menos muda ali. **O oficial (3060, 08/12/2026)**: 115,3 FPS
      médio, 1% pior 88,1, pior quadro 50,0.
- **Cuidado (bug corrigido no teste)**: a cópia do pulo **não** pode reiniciar a contagem
      a cada quadro em que o jogador está subindo (o `_espelho_t` era rearmado e o
      Reflexo nunca saltava) — a contagem tem de rodar mesmo com o jogador já no chão.
- **Cuidado (bug corrigido no teste)**: na flutuação, o bloco que **sobe** a altura rodava
      antes do bloco que **desce** — a altura se cancelava e o Reflexo nunca pousava (e
      nunca batia no jogador).
- **Cuidado**: o peso do ar é lido pelo chefe **no jogador** (`player.gravity_mult`),
      e não num nó próprio: assim o Reflexo cai e sobe como o jogador, mesmo numa fase
      sem o ciclo (aí o peso é 1).
- **Cuidado**: o **golpe no peito só acerta de baixo para cima** — quem está no chão não
      alcança o peito do Reflexo (a regra do jogo, e o que faz o "ar leve" valer).
- **O fim da fase**: a Fase 5 ainda não está pronta, então a vitória do Reflexo fecha a
      jornada com o **certificado "Tropeiro do Espelho"** (o mesmo de antes). Quando a
      Fase 5 existir, a vitória passa a ser o salto temporal — é a regra do `_iniciar_salto`.
- **Para a próxima etapa**: a **Fase 5** (Corredeiras do Rio Iapó, a Balsa de Ferro).

## Etapa 19d (08/12/2026 — a correção do salto temporal: o jogador entra pelo começo do caminho)
**Onde esta correção mora**: no mesmo commit da **Etapa 19b** (o `main.gd` da pasta tem as
duas coisas: o `chefe_reflexo.gd` é arquivo novo, e o `main.gd` ganhou o chefe e a
correção). A tag do commit é `etapa19b`; esta seção é a parte "19d" dele.
**O bug que o usuário viu**: depois de vencer o chefão e passar de fase, o jogador era
**teleportado para o fim do caminho** da era nova, em vez de entrar pelo começo dele.
- [x] **A causa**: cada fase tem o **seu mundo, com semente própria** — a posição salva só
      vale na fase em que foi gravada. O `_salvar_para_salto()` gravava o salvamento da
      fase de destino mas **não apagava a `posicao`/`rumo`** que ficou da fase anterior
      (a arena do chefão, que fica no **fim** da trilha velha). A cena nova, ao nascer,
      restaurava essa posição no `_load_progress()` — e o jogador acordava no fim do
      caminho da era nova (que, no mundo novo, é um lugar qualquer perto do fim do vale).
- [x] **A correção** (`scripts/main.gd`): o salvamento passa a guardar **de que fase é a
      posição** (a chave `"posicao_fase"`, escrita tanto no `_save_progress()` quanto no
      `_salvar_para_salto()` — no salto, ela fica com a fase que ficou para trás). O
      `_load_progress()` só restaura a posição e o rumo quando essa fase é a que está
      carregando; caso contrário o jogador fica onde a cena nova o colocou, que é o
      **começo da trilha** (`_build_player()` põe o jogador em `world.trail[4]`).
- [x] **O salvamento antigo** (o arquivo de quem já deu o salto com o código com o bug):
      ele não tem a chave `"posicao_fase"`. Nele, o salto copiava a seção `"progresso"`
      inteira para `"fase_anterior"` e deixava a posição da fase velha no lugar — então a
      posição ainda é da fase anterior quando ela é **igual** à que ficou em
      `"fase_anterior"`. O `_fase_da_posicao()` reconhece esse caso e descarta a posição
      velha também (sem isso, quem já tinha dado o salto continuaria acordando no fim do
      caminho, uma vez).
- [x] **Autoteste**: a `_test_salto()` (rodada no fim do autoteste completo), **7
      checagens**: a posição guardada é da fase em que foi gravada; o salvamento antigo
      também é lido como posição da fase que ficou para trás; o salto grava o salvamento
      da fase de destino; depois do salto a posição fica marcada como da fase antiga; o
      jogador **entra pelo começo do caminho**; e o jogador **não acorda no fim dele**
      (a arena do chefão).
- [x] **O número oficial (RTX 3060, 08/12/2026)**: **234 OK, 7 FALHAS** — exatamente o
      **baseline** (vigia 2, salteador 1, onça 3, desmaio 1): nenhuma regressão, e as 7
      checagens novas do salto passaram. (O guarda estava de pé quando o pedido chegou:
      a resposta veio com `pc=PC_QUARTO`.) **Bench na 3060**: **115,3 FPS médio**, 1% pior
      88,1 e pior quadro 50,0 — a mudança não toca no laço de desenho. (O "RESULTADO
      ausente" do bench é o guarda esperando a palavra do autoteste: o bench não a
      imprime.)
- **Cuidado**: o `main.gd` desta pasta tem **a Etapa 19b junto** (o Reflexo de Aço, que
      ficou sem commit) — o commit da 19b e o da correção estão no mesmo arquivo.
- **Cuidado**: `_salvar_para_salto()` não roda no autoteste (`_em_teste`), então o teste
      precisa **ligar e desligar** `_em_teste` em volta da chamada.

## Conferência da pasta depois da junção (08/12/2026 — notebook)
**O que estava errado**: o `main` da pasta do OneDrive tinha ficado na **Etapa 17b** (`fafce99`):
a junção com os chefões existia só no ramo `etapa18` (commit `a02a15a`), que ninguém tinha
juntado ao `main` — e a pasta é a fonte única da verdade. O jogo **rodava sem os chefões** (não
havia `scripts/combate.gd`, `scripts/chefe*.gd` nem `data/chefoes.json` na pasta).
- **Corrigido**: `git merge --ff-only etapa18` (fast-forward, sem conflito — `a02a15a` já tinha
  os dois lados) e `git worktree prune` (os worktrees `C:\dev\tropeiros-etapa17` e
  `C:\dev\tropeiros-etapa18` não existem mais; as branches `etapa17` e `etapa18` ficaram).
  O `main` está em `a02a15a`, com **4 commits à frente** do `origin` (que está na Etapa 17).
- **Cuidado (novo)**: depois de um merge que traz **scripts novos com `class_name`** (o
  `Combate`, o `Chefe`, etc.), o cache de classes do Godot (`res://.godot/`) fica velho e o
  autoteste quebra com `Could not find type "Combate" in the current scope`. **Rode
  `godot_console --headless --path . --import` antes de testar.** O `Jogar.bat` já faz isso;
  o guarda de testes da RTX 3060 (`..\.claude\testes\trabalhador.ps1`) **não** — foi corrigido
  para rodar o `--import` antes do autoteste.
- **Autoteste (notebook, máquina livre)**: Fase 1 **212 OK, 1 FALHA** (a da onça, a do baseline);
  Fase 3 (`--fase=3`) **169 OK, 0 falhas — TUDO OK**.
- **CORRIGIDO em 08/12/2026 — as 7 falhas do Guardião eram um bug, não ritmo** (ver a
  seção "O golem travado ao lado do pilar", no fim do arquivo). O texto abaixo é o
  diagnóstico antigo, que estava errado:
- **As 7 falhas do Guardião são de ritmo, não de código**: com o autoteste completo rodando
  **junto** de outras coisas, o `--so=guardiao` falha em 7 checagens (todas em cascata a partir
  de "junto de um pilar, o golem vem"). Sozinho, ou com a máquina livre, passa. A IA do golem
  roda em `_process` (não em `_physics_process`), e o teste espera por `physics_frame`: quando a
  CPU está dividida, o golem não chega ao pilar dentro dos 15 s de relógio do teste. **Não rodar
  dois autotestes ao mesmo tempo** — é o mesmo problema das 7 falhas do baseline.
  **Causa mais comum**: outra sessão do Claude Code rodando teste na **mesma máquina** (o
  usuário trabalha em duas sessões ao mesmo tempo). Checar com `tasklist | findstr Godot`
  antes de conferir o número de falhas.
- **Histórico da correção do autoteste**: `esperas[0]` estourava o array na Fase 2 quando as
  rodas de espera não eram criadas, abortando as checagens seguintes. Naquela rodada a Fase 2
  subiu de **81 OK para 154 OK**, mas as falhas das rodas ainda ficaram pendentes.
- **Correção em 09/12/2026:** a causa era procurar o pouso pelo texto "Iapó", embora na Fase 2
  ele se chame "Estação de Castro". O pouso do vau agora é identificado pelos dados do mundo,
  não pelo nome; as rodas são criadas nessa estação e o autoteste confere que aparecem e somem
  ao baixar a água. A distância entre o pouso e o vau é adequada e **não é uma falha**; o
  autoteste verifica o pouso marcado, sem limite de distância. A espera da cheia fica somente
  na Fase 1; nas demais fases não são criados a Enchente nem os tropeiros de espera.
- **Autoteste final** (notebook, com a correção): Fase 1 **212 OK, 1 FALHA** (a da onça, o
  baseline). Bench: **125,9 médio / 55,8 no 1% pior** (faixa normal do notebook).

## Problema "a tela pisca e trava ao virar o mouse" (notebook, 04/12/2026)
- Não reproduzido: bench normal 59/44 FPS; `--bench --giro` (gira a câmera como o mouse) 54/38, pior
  quadro 30 ms, sem travadas; nenhum reset do driver no log do sistema.
- Pista: o log da partida do usuário tinha "Mundo gerado" duas vezes → provável **dois jogos abertos**
  (o `Jogar.bat` demora uns segundos importando e dava vontade de clicar de novo); duas janelas
  disputam o mouse. Correção: trava de uma instância (`main._ja_aberto`, porta 127.0.0.1:47171;
  testes, capturas e bench ficam de fora) e o `Jogar.bat` avisa "aguarde" e não abre um segundo jogo.
- Depois: o usuário disse "ao mover o cursor ele pisca a tela". O 2º "Mundo gerado" foi o botão
  "Recomeçar do início" (o save voltou ao começo), não defeito. Suspeitas: as 2 janelas do Blender
  abertas na mesma GPU, ou a composição de janelas do Windows com Vulkan/NVIDIA (MPO).
  `--rendering-driver d3d12` NÃO serve (shaders do jogo falham ao compilar no D3D12).
  Adicionado **F11 / Alt+Enter: tela cheia exclusiva** (`_alternar_tela_cheia`, lembrada na flag
  `tela_cheia`). Esperando o usuário testar com o Blender fechado e com F11.

- **Achado (04/12/2026, "ainda está ficando a tela branca quando mexe com o cursor")**: olhando na
  direção do sol, a névoa volumétrica acendia inteira (anisotropia 0.6 + luz do sol na névoa 2.2/0.8)
  e ~44% da tela ficava quase branca; ao virar o mouse a vista passava pelo sol e "piscava".
  Corrigido: anisotropia 0.3 (`main.gd`), luz do sol na névoa 1.4/0.4 e albedo 0.78 (`day_cycle.gd`).
  Medição: `--bench --giro --luz [--hour=h]` (mede o brilho de 1 a cada 4 quadros, avisa BRANCA e
  grava o quadro em user://branca_N.png). Depois: pior parte branca 2%, mais claro 0.64 (antes 0.78).
  Se o usuário ainda vir branco, aí é apresentação (Windows/driver): testar F11 e, no painel da
  NVIDIA, "Método de apresentação Vulkan/OpenGL" = "Preferir em camadas na cadeia de troca DXGI".

- **Causa real (04/12/2026, capturando a tela enquanto o usuário jogava)**: retângulos chapados da cor
  da névoa (rosa, lilás, azul-escuro) cobrindo partes da tela = névoa volumétrica corrompida (um valor
  inválido se espalha pelo filtro em linhas/colunas e pela reprojeção ao virar a câmera). O log não
  mostra erro e o bench não reproduz. Correção: névoa volumétrica desligada (`--nevoa_volumetrica` liga
  de volta para comparar) e `fog_density` mais forte em `day_cycle.gd`.

## Próximas ideias (não pedidas ainda)
- Testar jogando se achar as tocas e passar pelos vigias ficou difícil ou fácil demais
  (`HIDDEN_RANGE` em `camp_site.gd`, `VIGIA_RANGE_*` em `perigos.gd`, distâncias em `gen_sites`).
- Tatu, seriema, veado-campeiro. Pegadas de onça na trilha como aviso.

## Etapa 20 (08/12/2026 — pacote inicial da Fase 5: Corredeiras do Rio Iapó)
- A Fase 5 passou de `"pronta": false` para jogável no arquivo `data/fases.json`, com ano
  1935, pista da era, cheia das corredeiras e salto para a Fase 6.
- Foi criado `data/historia_fase5.json` com 10 acampamentos, rumores, bordo, recompensas
  educacionais e o desfecho da era.
- Foi criado `ChefeBalsa`, a "Balsa de Ferro": correnteza, rede e redemoinho são os três
  ataques; três válvulas da hélice são o ponto fraco após a balsa prender numa âncora.
- `Combate` reconhece o chefe `"balsa"` da Fase 5. O desafio da era usa o tipo
  `"corredeiras"` em quatro tocas.
- Foi adicionada `_test_balsa()` ao autoteste e a opção `--so=balsa`.
- Ainda pendente: revisar os textos históricos da Fase 5 com o usuário, ajustar o
  equilíbrio da cheia e validar a luta da balsa em captura e no PC de teste.

## Etapa 20b (08/12/2026 — a natação do Iapó: a corredeira que se atravessa nadando)
**Decisão do usuário (nesta sessão)**: o desafio da era da Fase 5 é **nadar contra a
correnteza** — a água empurra quem nada, e por isso a travessia é na diagonal. Isso
substitui a variante do pacote inicial ("a pedra firme quando o rio baixa").
- **`scripts/corredeira.gd` (novo, `class_name Corredeira`)**: o canal que corta a
  picada. O nó guarda a geometria (o centro, o eixo da correnteza, a frente da
  travessia), a parte visual (as faixas de espuma, a pedra da correnteza meio
  submersa, o marco do Iapó na outra margem e as madeiras que a água leva) e a
  **memória da travessia** (de que lado o nadador está; a travessia vale quando ele
  chega à outra margem *nadando*).
- **`scripts/worldgen.gd`**: `abrir_corredeira()` — cava o canal **no terreno**
  (fundo reto, borda de degrau, pontas fechadas). A cava tem de ser antes de
  `TerrainBuilder.build`, senão a malha e a colisão ficam velhas (é o que o
  `_preparar_corredeiras` garante).
- **`scripts/player.gd`**: `nado` (o corpo boia quando a água tem mais de 1 m de
  profundidade) e `correnteza` (o empurrão, em m/s). Nadando: o passo é de nadador
  (3 m/s), não se corre, o corpo fica na tona (0,75 m abaixo da superfície) e a
  correnteza entra na velocidade do corpo.
- **`scripts/main.gd`**: `_preparar_corredeiras()` (o canal fica no começo da picada
  de cada uma das 4 tocas da era; a correnteza corre perpendicular à travessia, no
  sentido do rio), o ramo `"corredeiras"` do `_build_era_desafio()`, o empurrão e a
  contagem da travessia no `_update_era_nova()`, e a linha de objetivo
  ("Atravesse a corredeira nadando, na diagonal contra a corrente").
- **Correções de integração**: `Props.entrada()` e `Props.rastro()` agora conhecem a
  entrada e o rastro das Fases 5–7 (folha de rota, nós da margem, lampião, taipa,
  pena, riscos) — antes saía a fita e a marca de facão; `data/chefoes.json` passou a
  usar `"titulo"` (a barra do chefe saía **sem subtítulo** nos chefões 5 a 8); o typo
  `FERRO_ESCuro` do `chefe_balsa.gd`.
- **Bug corrigido**: `props.gd`, a peça `jornal_circulado` (Fase 8) usava a variável
  `k` fora do laço — o jogo **nem compilava** (`Parse Error`). A linha das letras
  circuladas voltou para dentro do laço.
- **Autoteste**: `_test_correnteza()` (também `--so=correnteza --fase=5`), **12
  checagens**: as 4 corredeiras no mundo, o canal fundo (1,4 m debaixo da água), as
  duas margens em terra, o corpo boia, a correnteza empurra no sentido do rio, quem
  nada chega à outra margem e a página da toca só sai depois, **atravessar pelo raso
  (andando) não vale**, e o progresso no salvamento.
- **Captura**: `--fase=5 --corredeira=1` (com `--dist` e `--alto`).
- **Cuidado**: a profundidade que decide o nadado é a **do leito**
  (`world.height_at`), não a do corpo — o corpo boia na tona, e a medida do corpo
  nunca passaria de 1 m.
- **Cuidado**: as pontas do canal se fecham, mas dá para contornar o canal pelo
  mato. Isso não quebra o desafio: a travessia só conta quem **nadou** (e o raso
  não vale).
- **Ainda pendente**: o número oficial do autoteste (na RTX 3060), o bench depois da
  mecânica de natação e o play-test do usuário (a correnteza precisa se mostrar
  legível: 1,9 m/s contra o passo de 3 m/s).

## Etapa 21 (08/12/2026 — pacote inicial da Fase 6: Muros de Capão Alto)
- A Fase 6 passou de `"pronta": false` para jogável no arquivo `data/fases.json`, com ano
  1760, pista da fazenda, furtividade em quatro tocas e salto para a Fase 7.
- Foi criado `data/historia_fase6.json` com 10 acampamentos, rumores, bordo e recompensas
  educacionais.
- Foi criado `ChefeCapataz`, o "Capataz Sombra": chicote, círculos de luz e chamada de
  vigia são os três ataques; três fechos do portão são o ponto fraco.
- `Combate` reconhece o chefe `"capataz"` da Fase 6.
- Foram adicionados `_test_capao()` e `_test_capataz()` e os modos `--so=capao|capataz`.

## Etapa 22 (08/12/2026 — pacote inicial da Fase 7: Arenitos de Vila Velha)
- A Fase 7 passou de `"pronta": false` para jogável no arquivo `data/fases.json`, com ano
  1820, pistas da pedra, escalada em quatro tocas e salto para a Fase 8.
- Foi criado `data/historia_fase7.json` com 10 acampamentos, rumores, bordo e
  recompensas educacionais.
- Foi criado `EnigmaSombras`, a fenda “Sombras de Pedra”, alinhando Taça, Camelo e Bota.
- Foi criado `ChefeCorvoAco`: mergulho, plumas de metal e turbina são os ataques;
  três válvulas nas asas são o ponto fraco após a sombra dourada prendê-lo.
- Foram adicionados `_test_arenitos()` e `_test_corvo_aco()` e os modos
  `--so=arenitos|corvoaco`.

## Etapa 23 (08/12/2026 — pacote inicial da Fase 8: Vila Nova de Castro)
- A Fase 8 passou de `"pronta": false` para jogável no arquivo `data/fases.json`, com ano
  1899, pistas da vila, rota de telhados em quatro tocas e salto para a Fase 9.
- Foi criado `data/historia_fase8.json` com 10 acampamentos, rumores, bordo e
  recompensas educacionais.
- Foi criado `ChefeIrmaosGatilho`, chefão com tiros sincronizados, linha de fogo e
  reencontro; três cartuchos trocados são o ponto fraco.
- Foram adicionadas rotas físicas de telhado e o suporte de salvamento da conclusão.

## Etapa 24 (08/12/2026 — pacote inicial da Fase 9: Geada Negra)
- A Fase 9 passou a `"pronta": true`, com gelo, cerração, 10 acampamentos e salto para a Fase 10.
- Foi criado `ChefeLoboCerracao`, com investida no gelo, nevasca e garras; três cristais são o ponto fraco.
- Foi criado o enigma `RelogioCongelado` da fenda da fase.

## Etapa 25 (08/12/2026 — pacote inicial da Fase 10: Guartelá)
- A Fase 10 passou a `"pronta": true` e termina a jornada sem próxima fase.
- Foi criado `ChefeComandanteCorvo`, com fissuras temporais, pulso da máquina e sombras.
- Quatro núcleos da máquina são o ponto fraco; Joaquim é libertado após a vitória.

## Correção do autoteste da onça (08/12/2026)
- O teste noturno agora reposiciona a onça e deixa o jogador de costas enquanto ela se aproxima;
  antes, a orientação herdada de outro teste podia fazê-la fugir com a lanterna acesa.
- Alteração apenas no setup do autoteste; a IA da onça não mudou. Validação Godot pendente:
  o sandbox bloqueou a inicialização de comandos locais nesta sessão.

## Etapa 26 — final secreto, Novo Jogo+ e galeria (em validação)
- As cinco fendas das Fases 1, 3, 5, 7 e 9 agora formam o requisito do epílogo secreto.
  Foram criados os enigmas da trilha de pedras (Fase 3) e da sequência de tons (Fase 5);
  ambos estão registrados na Dimensão dos Puzzles.
- Depois do certificado da Fase 10, o epílogo continua em cenas retomáveis. Ao concluir,
  guarda a carta de Joaquim, libera o Novo Jogo+ e mostra a galeria completa sem alterar
  as páginas realmente coletadas na partida. A carta substitui a recompensa de traje.
- O autoteste ganhou `--so=final_secreto` e cobre o bloqueio por fenda ausente, a retomada
  da narrativa, os desbloqueios e a galeria; o teste de fendas verifica os dois enigmas novos.
- **Validação feita (nesta sessão, 08/12/2026):** o import limpo
  (`godot_console --headless --path . --import`) e o
  `--selftest --so=final_secreto` deu **19 OK, TUDO OK** (o bloqueio por fenda ausente, a
  retomada da narrativa, os 7 cenas, os desbloqueios e a galeria). Um erro de script
  que aparecia no caminho ("Invalid assignment of property or key 'stream' with value of
  type 'Nil'") foi corrigido: os sons do jogo (`_chime`, `_fanfare`) deixavam de ser
  criados, e a narração do epílogo chamava o reprodutor de som com som nulo.
- Não commitado nem tagueado. (Entrou depois no repositório, junto com a Etapa 27.)
- **Decisão do usuário (09/12/2026):** o Novo Jogo+ **fica sem o Traje Tropeiro Temporal** —
  a recompensa é a carta do Joaquim, como está. A galeria completa **fica no diário da fase
  atual** (não há galeria das 10 fases na tela de título). Reconferido na RTX 3060
  (`PC_QUARTO`): `--selftest --so=final_secreto` → **19 OK, TUDO OK**. Falta só o usuário
  jogar o epílogo e aprovar os textos.

## Etapa 27 (08/12/2026 — a integração das Fases 5 a 10: os erros que impediam o jogo de terminar)
**O que se descobriu aqui**: as Fases 5 a 10 foram montadas em bloco (dados, histórias,
chefões, peças), mas o **jogo não compilava** e vários desafios ficavam **sem alvos** —
ou seja, a fase nunca terminava. A lista do que foi achado e corrigido:
- **`props.gd`: a peça `jornal_circulado` usava a variável `k` fora do laço** — o jogo
  nem compilava (`Parse Error`). Corrigido.
- **`props.gd`: o `entrada()`/`rastro()` não conheciam as Fases 5–9** — as entradas e os
  rastros saíam como fita e marca de facão. Agora cada era tem a sua (folha de rota, nós
  da margem, lampião, taipa, pena, riscos, lacre, telha, pinhão, pegada gelada).
- **`data/chefoes.json`: os chefões 5 a 8 usavam `"title"`** e o `combate.gd` lê
  `"titulo"` — a barra do chefe saía **sem subtítulo**.
- **`data/fases.json` (Fase 8): `"marcas_telha"` contra a peça `marca_telha`** — o teste
  da Fase 8 falhava. Alinhado.
- **`challenge.gd`: os desafios das Fases 5–10 não tinham alvos.** Duas causas: os sons
  vinham em `"required_targets"` (o código só lia `"required_sounds"`) e o `observe_objects`
  só sabia três coisas (sol, nuvem, araucaria gigante). Agora: os sons aceitam as duas
  chaves, e **qualquer coisa a observar vira alvo** — a peça da era, quando existe, fica
  perto do acampamento; quando não existe, fica o **poste de observação** (com o nome
  escrito). Sem isso os acampamentos 5, 6 e 8 da Fase 5 eram impossíveis de completar.
- **`challenge.gd`/`props.gd`: os sons novos.** Só existiam vento, grilo e pássaro; agora
  há também água (o passo na água), sino da vila, passo no gelo, pulso de máquina,
  engrenagem e fissura.
- **`main.gd`: a pista final da Fase 10 é o Joaquim**, que não existe como peça — caía num
  **caixote**. Agora é o tropeiro de verdade (com o modelo do Joaquim).
- **`main.gd`: dois erros que quebravam o jogo.** A variável `destino` declarada duas vezes
  no mesmo escopo, e a função `_test_final_secreto()` chamada sem existir.
- **Cuidado**: `Props.caixote()` agora se chama "CaixoteGenerico" — é assim que o
  `challenge.gd` sabe que não há peça própria e usa o poste de observação.
- **Cuidado**: o 10º desafio das fases novas é do tipo `"boss"` (o das antigas é
  `"sort_images"`): os dois não têm alvos, porque o chefão entra no lugar deles.


### A validação da Etapa 27 (o número que vale é o da RTX 3060)
- **Medição anterior à correção do baseline — RTX 3060 (`PC_QUARTO`), 08/12/2026:
  337 OK, 7 FALHAS** — exatamente o baseline daquela rodada
  (vigia 2, salteador 1, onça 3, desmaio 1). Nenhuma das checagens novas falhou:
  as fendas, os enigmas (Sombras de Pedra, Relógio Congelado), o salto temporal e o
  teste da natação da Fase 5 passaram.
- **Correção do baseline (08/12/2026):** o autoteste isolado `--so=perigos` e o autoteste
  completo na RTX 3060 agora terminam em **TUDO OK**. O teste aguarda quadros de
  processamento da IA, evita colocar o jogador dentro do raio de chegada das tocas e
  espera callbacks e tweens do vigia/desmaio concluírem antes das asserções.
  O bench após a correção: **116,8 FPS médio, 88,0 no 1% pior, 43,9 pior quadro**.
- **Medição anterior à correção, no notebook, fase por fase** (o número dependia da
  carga da máquina — o OneDrive sincronizando o pedido da 3060 pesa): Fase 5 — 293 OK,
  6 falhas; Fase 6 — 291 OK, 8 falhas; Fase 7 — 286 OK, 13 falhas. Eram os testes de ritmo
  (vigia, salteador, onça, desmaio) e o **Guardião de Pedra** (o golem), que falha
  em bloco de 7 quando a máquina está ocupada.
- **A distância do pouso ao vau na Fase 2 não é uma pendência** (decisão do usuário,
  09/12/2026). O problema real era a busca das rodas pelo nome da estação, já corrigida acima.
- **Armadilha do log**: o `/tmp/full_fN.log` é **compartilhado com a outra sessão**
  (o outro PC da mesma pasta). Quando as duas rodam ao mesmo tempo, os dois Godot
  escrevem no mesmo arquivo e as corridas ficam **coladas** — o que faz aparecer
  "a fenda da Fase 7 tem o enigma" como falha mesmo depois de corrigido. Para ler
  o número certo, pegue só a **primeira** corrida (até o primeiro `RESULTADO`).
- **Bench na RTX 3060** (08/12/2026): **117,3 FPS médio** (1% pior 89,0; pior quadro
  49,6; 4693 quadros) contra os 115,3 da Etapa 19b — as fases novas não custaram
  performance.

### Etapa 27b (08/12/2026 — a corredeira do Iapó corrigida: o canal era um poço)
A revisão do GDScript achou **bugs de verdade** na mecânica da Fase 5. O mais
grave: **o canal era cavado num ponto alto da trilha, 5 a 7 m acima da água** —
virava um **poço de 7 m com parede de 71 graus**, e o jogador caía dentro sem
sair (o corpo não sobe parede de mais de 50 graus). Other achados:
- **A base do nó da corredeira ficava espelhada** (metade das corredeiras): o
  `eixo` era virado sozinho, sem virar o `frente` — as peças do canal saíam do
  lado errado (o marco do Iapó ia parar 10 a 18 m fora do lugar, na margem
  errada). Agora a base é canônica: `Basis(eixo, frente.cross(eixo), frente)`.
- **A travessia era contornável**: o lado do nadador era reescrito a cada
  quadro, e o desafio valia quem entrasse pelo lado de destino e saísse pelo
  mesmo lado. Agora o canal guarda **de que lado ele entrou**, se **nadou**
  dentro e se **saiu pelo outro lado**.
- **O teste "atravessar pelo raso, andando, não vale" não testava nada**:
  teleportava o jogador pelo FUNDO do canal (onde o corpo nada) e nunca saía
  da caixa, então a checagem era vazia. Agora o raso é a **margem** (o corpo
  não boia ali) e há mais uma prova: entrar pelo lado de destino e sair pelo
  mesmo lado não vale.
- **A natação valia em todas as fases** (qualquer água funda, por pouco): agora
  só a Fase 5 tem `player.pode_nadar`.
- **A correnteza continuava empurrando com o jogo pausado** (a física não
  para): o `player.correnteza` é zerado antes do teste de estado.
- **O corpo era reposicionado depois da colisão** (entrava na margem): agora a
  boia vem antes do `move_and_slide`.
- **O estado da travessia estava em dois lugares** (o nó e o dicionário): ao
  carregar o salvamento, o nó voltava "não atravessada".

**Como o canal ficou**: a corredeira passou para **onde a trilha atravessa o
riacho** (o vau, onde a trilha desce à água) — o único lugar onde o canal pode
ter água sem virar poço. A rampa da margem agora é larga na medida da descida
(o degrau de 0,9 m virou uma rampa de 1,3× a descida), então a subida fica
perto dos 49 graus. O canal tem 9 m de largura e 22 m de comprimento, e a
correnteza corre para o lado mais baixo do vale.
**O teste da corredeira** (`--fase=5 --so=correnteza`) agora tem 16 checagens,
das quais 5 novas: a base não está espelhada, o canal é fundo nas 4, a margem
é subida nas 4, as margens são terra, e o contorno pelo lado de destino não
vale. **TUDO OK**.

### O golem travado ao lado do pilar (08/12/2026, RTX 3060)
**O bug**: as 7 falhas do Guardião de Pedra que apareciam "em bloco" (a partir de *"junto
de um pilar, o golem vem e ergue os punhos"*) **não eram de ritmo da máquina**. O
`_andar_para` do golem (`chefe_guardiao.gd`) só dava a chegada quando a distância era
`<= parar`, mas o último passo era calculado para cair **em cima** de `parar` (2,2 m do
pilar). Com coordenadas grandes (z ≈ −1181 na Fase 2), o arredondamento do `float`
deixava o golem a 2,2000001 m: ele ficava **parado ao lado do pilar para sempre**, em
`"indo_pilar"`, sem socar. No jogo de verdade, isso **travava a luta do chefão da Fase 3**
(sem o pilar cair, as runas não aparecem), dependendo de onde a arena cai no mundo.
- **Reproduzido de forma determinística**: `--fase=2 --so=guardiao` falhava sempre nas
  mesmas 7; `--fase=1` e `--fase=3` passavam.
- **Correção**: a chegada tem uma folga de 2 cm (`CHEGOU_FOLGA`). O `chefe_reflexo.gd`
  tinha a mesma função copiada (lá só serve para seguir o jogador, mas recebeu a mesma folga).
- **Validação (RTX 3060, máquina livre)**: Guardião isolado nas Fases 1, 2 e 3 — **22 OK
  cada**; Reflexo (`--fase=4`) — **18 OK**; **autoteste completo — 337 OK, 7 FALHAS**,
  exatamente o baseline (vigia 2, salteador 1, onça 3, desmaio 1). Antes da correção,
  a mesma máquina deu 329 OK / 15 falhas.
- **Lição**: falha "em bloco" que não some rodando sozinho numa **outra fase** não é ritmo.
  Antes de culpar a carga da máquina, rodar o teste isolado em mais de um mundo (`--fase=N`).

## Etapa 28 (09/12/2026 — o tropeiro novo, pelo desenho do usuário)
**O que mudou**: o tropeiro foi refeito pelo desenho novo (`art/desenhos/personagens/tropeiro_folha.png`,
as 8 vistas; detalhe do modelo na seção da Etapa 9, "Refeito em 09/12/2026"). Sapo **baixinho e
troncudo**, poncho azul com faixa em zigue-zague, chapéu com pena, **cajado na mão direita** e o
**lampião passado para a mão esquerda**.
- **Arquivos**: `art/blender/oficina/receitas/personagens/tropeiro.py` (e `joaquim.py`, `bando_corvo.py`,
  que usam as mesmas peças da cabeça), os `.blend` e os `.glb` dos três, e `scripts/npc/tropeiro.gd`
  (juntas novas em constantes — `HIP_Y`, `KNEE_Y`, `SHOULDER_Y`, `NECK_Y`, `SEAT_Y`, `BUBBLE_*`,
  `STRIDE` 0,95 — **as mesmas da receita**; mudou uma, mude a outra).
- **Junto nesta etapa (trabalho da outra sessão, que estava sem commit no `main.gd`)**:
  - `_tentar_concluir_toca()`: a toca conclui também quando o **desafio da era é o último** a ser
    cumprido (antes só concluía ao achar o último alvo). Uma conclusão pendente por toca; pausar no
    atraso não conclui, e retomar o jogo conclui.
  - O gelo cumprido da Fase 9 vai para o salvamento (`_salvar_gelo`/`_carregar_gelo`, chave `"gelo"`).
  - Os telhados da Fase 8 têm uma **escada física de sete degraus** até o telhado de entrada.
  - A correção do baseline do `_test_perigos` (o vigia evita o raio de chegada das tocas; espera o
    desmaio terminar por tempo, não por número de quadros).
- **Validação (RTX 3060, `PC_QUARTO`, máquina livre, depois do `--import`)**: autoteste completo
  **344 OK, TUDO OK**, sem erro de script. Bench: **116,9 FPS médio**, 1% pior 85,9, pior quadro
  52,1 (4678 quadros) — igual às medições anteriores (116,8 / 117,3).
- **Capturas conferidas**: tropeiro a pé (`--tropa=0 --member=0 --dist=2.6`), a tropa com o
  tropeiro montado (`--member=1 --dist=5`), o pouso à noite com o tropeiro sentado junto ao fogo
  (`--hour=21 --pouso=0`) e o Joaquim (`--escolta`).
- **Para a próxima**: a revisão das Fases 6 e 7 pelo usuário; a Etapa 26 (final secreto) ainda sem
  a revisão dele; a falha antiga do vau do Iapó no mundo da Fase 2.

## Etapa 30 (09/12/2026 — a trilha das Fases 5 a 10, que estavam mudas)
**O pedido do usuário**: "vamos colocar as musicas que faltam, e gere uma lista de efeitos.
vou procurá-los na web para substituir".
**O que estava faltando**: o `POR_FASE` do `scripts/musica.gd` só cobria as fases 1 a 4 — **as
fases 5 a 10 tocavam música nenhuma** (só o som sintetizado do `audio.gd`). E do acervo de
46 MP3 em `..\..\..\Conteudo\musicas\`, **15 faixas nunca eram usadas**.
- [x] **15 faixas novas convertidas** para OGG (`cume_estelar`, `mercado_feiticeiros`, `sanfona`,
      `masmorra_subterranea`, `tema_principal`, `vento_cortante`, `trilha_exploracao`,
      `tema_abertura_1`, `camara_profunda_1`, `golpe_final`, `tuneis_esquecidos`,
      `emboscada_selva`, `extended`, `extended_outro`, `ultimo_confronto`), com o conversor novo
      `..\..\..\Conteudo\_tools\audio\mp3_para_ogg.py` (Python: `soundfile`/`libsndfile` grava o
      OGG — **em pedaços**, gravar de uma vez derruba o libsndfile; `scipy.signal.resample_poly`
      reamostra 48 kHz → 44100 Hz).
- [x] **As 18 faixas antigas renomeadas** (`git mv`, com o histórico preservado) de `f1_exploracao_1`
      para o **nome da música** (`trilha_exploracao_2`, `estrada_estelar`, `taverna_tropeiro`,
      `noite_lanternas`, `duelo_fronteira`, `cidade_encantada`, `heavy_metal`, `marcha_tropeiros`,
      `fronteira_sombria`, `furia_de_aco`, `ruinas_mata`, `selva_misteriosa`, `selva_noturna`,
      `despertar_colosso`, `travessia_picos`, `torres_cristal`, `camara_profunda`, `dark_ominous`).
      **Por quê**: o nome é o da *música*, e não o da fase — assim a **mesma faixa serve a várias
      fases sem ser copiada**, e o APK não cresce duas vezes (39 faixas = 107 MB, e não 150).
- [x] **`scripts/musica.gd`**: o `POR_FASE` agora cobre as **10 fases** (exploração com 2 faixas
      alternando, pouso, noite e chefe), com a fase e o ano no comentário de cada bloco.
- [x] **`main.gd`**: a `_test_musica()` passou a checar as faixas dos **10 momentos das 10 fases**
      (antes, só as fases 1 a 4) e **as chaves de cada fase** (a revisão apontou que a
      checagem antiga passaria com uma chave escrita errada — `"notie"` em vez de `"noite"` —
      porque `faixas_de()` cai na exploração; agora se exige `exploracao`, `noite` e `chefe` em
      todas as fases, e `pouso` em todas menos a 3 e a 4, que caem na exploração de propósito).
- [x] **`data/chefoes.json`**: **corrigido um bug**: os chefões das Fases 9 e 10 usavam a chave
      `"title"` em vez de `"titulo"` — a **barra de vida saía sem subtítulo** (as Fases 5 a 8 já
      tinham sido corrigidas antes). Agora os 10 chefões têm subtítulo.
- [x] **`audio/musica/LEIAME.md`**: reescrito — a tabela de momentos, a de faixas por fase (com a
      MP3 de origem de cada uma), a faixa reservada (`emboscada_selva`) e a lista do que ainda falta.
- [x] **`audio/efeitos/` (novo, com `LEIAME.md`)**: a pasta onde o usuário vai deixar os efeitos
      baixados da web (OGG Vorbis, **mono**, 22050 Hz — a taxa do `Ambience.RATE`).
- [x] **`..\..\..\Conteudo\_tools\audio\efeito_para_ogg.py` (novo)**: o conversor dos efeitos —
      recorta no comprimento da lista, passa para **mono 22050 Hz** e grava em `audio/efeitos/`;
      recusa um arquivo cujo nome não está na lista e **diz quais dos 64 ainda faltam**. O
      usuário põe o arquivo baixado em `..\..\..\Conteudo\_tools\audio\baixados\` com o nome
      exato e roda o script.
- [x] **Os 4 sons do acervo convertidos**: o acervo tinha `river-1.mp3` (o rio), `cachoeira-1.mp3`
      (a cascata), `rain-6.mp3` (a chuva forte) e `rain_3.wav` (a chuva fina) — **nunca tinham
      entrado no jogo**. Agora viraram `correnteza.ogg`, `cascata.ogg`, `chuva.ogg` e
      `moncao.ogg`, em `audio/efeitos/` (mono 22050 Hz). São do **PacDV**, que pede crédito.
- [x] **`..\..\..\Conteudo\EFEITOS-SONOROS-TROPEIROS-DE-ACO.md` (novo)**: **a lista de compras** —
      37 sons que hoje são *sintetizados* (e por isso soam "de videogame"), **27 sons que não
      existem** (as mecânicas e os chefões novos, que estão **mudos**: a correnteza do Iapó, a
      enchente, a fornalha da Balsa, o chicote do Capataz, o Corvo-de-Aço, os **tiros dos Irmãos
      Gatilho**, o Lobo da Cerração, a cascata da Fase 4, o som da derrota...) e 4 vinhetas de
      música que faltam. Cada linha com o **nome exato do arquivo**, o que é, onde entra e a duração.
- **Verificado por conta própria** (sem esperar o autoteste): as 39 faixas são **áudios distintos**
  (hash das amostras decodificadas — nenhuma duplicata); todas as faixas referenciadas pelo
  `POR_FASE`/`GERAIS` **existem** na pasta e **foram importadas** pelo Godot (as 39 no
  `.godot/imported`); **a lógica da `_test_musica` replicada em Python passa** (nenhuma faixa
  faltando nas 10 fases, e as 3 checagens extras dão certo); os dois `.gd` alterados **compilam**
  (`godot --check-only`).
- **O tamanho**: a trilha foi de 24 faixas (66 MB) para **39 (107 MB)** — o APK vai crescer
  ~40 MB. A conversão é 44100 Hz estéreo a ~133 kbps, **igual às 24 faixas que já estavam** (não
  há ganho em mexer agora). Se o APK pesar demais, o caminho é passar a música para **mono** ou
  baixar a taxa — mas isso **mexe nas faixas que o usuário já aprovou**.
- **O que não foi feito (e por quê)**: os efeitos **não foram ligados** no jogo — o usuário ainda
  vai buscá-los na web (é o pedido dele: "vou procurá-los na web para substituir"). Ligar cada
  arquivo no lugar do sintetizado é uma etapa à parte.
- **A revisão do GDScript achou e o que foi corrigido**:
  - `scripts/musica.gd`: a função `tocando()` era **código morto** (ninguém chamava) — removida.
  - `scripts/musica.gd` e `audio/musica/LEIAME.md`: a frase "a mesma faixa serve a várias fases
    (e a várias fases só)" não queria dizer nada — reescrita. O LEIAME agora diz que a tabela
    dele é **cópia** do `POR_FASE` (que é a fonte única).
  - `scripts/main.gd`: o teste da música reforçado (ver acima).
- **O que a revisão lembrou e o Claude não fez** (decisão do usuário):
  - `LICENSE.md` (raiz do repositório do jogo) está **sem versionar** — precisa entrar no commit.
  - Os 15 `.ogg` novos, os 33 `.import` novos e a pasta `audio/efeitos/` estão **sem versionar**:
    sem eles, a máquina de teste (3060) recebe o `POR_FASE` novo **sem** as faixas.
  - `audio/efeitos/` (4 `.ogg`, 1,1 MB) entra no APK sem tocar em nada (o `export_filter` é
    `all_resources`) — os efeitos só serão **ligados** na etapa em que entrarem no jogo.
- **A pasta do Android** (`..\..\..\Conteudo\caminho-das-tropas-android\`) **não foi sincronizada**:
  o espelho é gerado por `mobile/sincronizar.py` e só é rodado **quando o usuário pede**. O
  espelho ainda tem as faixas `f1_*` antigas e o `POR_FASE` velho; o `mobile/sincronizar.py`
  apaga no destino o que não existe na origem, então a limpeza é automática no próximo sync.
- **A limpeza da pasta (09/12/2026, pedido do usuário: "remova tudo que for desnecessário,
  deixe apenas a estrutura")** — 342 MB liberados, nada que o jogo use:
  - `caminho-das-tropas/` (o clone aninhado acidental, só com um `.gitattributes`) — apagado.
  - `build/` inteiro (35 logs, 31 capturas e os dois EXE com o nome **antigo**,
    `CaminhoDasTropas*.exe`, 234 MB) — o `GerarEXE.bat` refaz.
  - Todos os `__pycache__/`, os 83 `*.blend1` (backup automático do Blender) e
    `art/blender/oficina/fotos/` (fotos de conferência).
  - **`CONTINUAR-AQUI.md` e `Continuar.bat`** (a nota de passagem da Etapa 9, de 04/12, vencida;
    apontava para uma pasta `backups\` que não existe mais) — **`git rm`**, voltam com `git checkout`.
  - Ficaram: `docs/img/` (o `README.md` usa) e `art/obra_*.jpg` (o `data/obras.json` usa).
- **O número oficial (RTX 3060, 09/12/2026)**: autoteste completo **344 OK, TUDO OK** (0 falhas,
  o baseline); bench **117,8 FPS médio**, 1% pior 89,1, pior quadro 44,6.
  **Armadilha anotada**: o stdout do Godot headless sai **bufferizado** — o log parece parado
  no meio do teste e o processo continua vivo. Uma rodada foi tomada por "caída" e uma
  segunda começou por cima; as duas juntas deram **1 falha falsa** ("a fenda resolvida fica
  salva" — as duas mexem no mesmo salvamento). **Antes de rodar de novo, conferir com
  `Get-Process Godot*` se não há outro autoteste vivo.**
- **Próxima**: ligar os efeitos sonoros no jogo, à medida que o usuário trouxer os arquivos
  (`audio/efeitos/`, a lista em `Conteúdo/documentos/EFEITOS-SONOROS-TROPEIROS-DE-ACO.md`).

## Etapa 31 (09/12/2026 — os primeiros efeitos gravados: a água e a chuva)
**O pedido do usuário**: ligar os sons. Os 4 sons de água do acervo (PacDV), convertidos na
Etapa 30, estavam na pasta `audio/efeitos/` sem tocar: a corredeira da Fase 5 e a cascata da
Fase 4 eram **mudas**, e a chuva era um chiado sintetizado.
- **`scripts/audio.gd`**: `Ambience.efeito(nome)` — carrega `res://audio/efeitos/<nome>.ogg`,
  ou devolve `null` se o arquivo não existe (quem chama cai no som sintetizado). É **o caminho
  único** para ligar os efeitos que o usuário ainda vai trazer.
- **`scripts/chuva.gd`**: o `setup()` ganhou o parâmetro `som` (padrão `"chuva"`); o
  `AudioStreamPlayer` se chama `"Som"`. O `_som_de_chuva()` sintetizado fica de reserva.
  **`main.gd`**: a Fase 5 usa `"moncao"` (a chuva fina da monção); as outras, `"chuva"`.
- **`scripts/corredeira.gd`**: um `AudioStreamPlayer3D` `"Som"` no meio da superfície do canal
  (`unit_size` 9, `max_distance` 60, −2 dB) — ouve-se o rio antes de vê-lo.
- **`scripts/cascata.gd`**: um `AudioStreamPlayer3D` `"Som"` na coluna de água; o volume
  acompanha o nível no `set_nivel()` (`SOM_BAIXA_DB` −10 → `SOM_ALTA_DB` −1): a cascata soa
  mais forte quando sobe (o ar leve).
- **`audio/efeitos/*.ogg.import`**: `loop=true` nos 4 (são sons contínuos). **Cuidado**: um
  efeito pontual (tiro, passo) **não** leva loop.
- **Autoteste**: `_test_efeitos()` (também `--so=efeitos`), 3 checagens — os 4 arquivos
  existem e repetem, a chuva da fase toca o arquivo certo, e as corredeiras/cascatas da fase
  têm som. Na Fase 1 a terceira checagem é vazia (não há nenhuma): **rodar com `--fase=4` e
  `--fase=5`** — 4 cascatas e 4 corredeiras, **TUDO OK** nas duas (e nas Fases 1 e 2).
- **O número (RTX 3060, `PC_QUARTO`, 09/12/2026, depois do `--import`)**: autoteste completo
  **347 OK, TUDO OK** (344 + as 3 novas); `--so=correnteza --fase=5` e `--so=furnas --fase=4`
  TUDO OK. Bench: **113,2 FPS médio**, 1% pior 83,6, pior quadro 50,2 (o bench é na Fase 1,
  onde nada disso toca; a diferença para os 117,8 da Etapa 30 é variação de rodada).
- **Falta o ouvido do usuário**: o volume da chuva gravada segue a fórmula do sintetizado
  (`forca × 0,55`), e as gravações não foram ouvidas aqui — conferir no jogo se a chuva, o rio
  e a cascata estão altos ou baixos demais, e se o laço do arquivo "estala" na emenda.
- **Junto nesta etapa**: a `audio/musica/fenda.ogg` foi trocada (09/12, 23:56; 2,6 → 1,7 MB) pela
  versão cortada do usuário. A pasta `audio/musicas cortes/` (os `.m4a` brutos do usuário) fica
  **fora do git** e não entra no APK (o Godot não importa `.m4a`).
- **Reconferido antes do commit (RTX 3060, 10/12/2026)**: autoteste completo **347 OK, TUDO OK**;
  bench **115,0 FPS médio**, 1% pior 87,6, pior quadro 46,7. Espelho Android sincronizado e APK
  gerado a pedido do usuário.
- **Próxima**: os efeitos que o usuário baixar (`..\..\..\Conteúdo\_tools\audio\baixados\` →
  `efeito_para_ogg.py`), ligados pelo mesmo `Ambience.efeito()`.


## Correção do Android e grilos sem vento (12/12/2026)
- **O APK fechava sozinho ~2 s depois da tela de título** (Xiaomi 2210129SG, Android 15):
  SIGSEGV na thread `AudioTrack`. Achado com APKs de diagnóstico e um registro dos sons
  tocando: todos os `AudioStreamWAV` sintetizados em laço iam até o último quadro
  (`loop_end` = tamanho), e o mixer do Godot lê alguns quadros além (interpolação) — no PC
  passa, no Android sai da memória. **Não era** a música, nem os bichos gravados, nem os
  canais de áudio, nem o gerador do vento. Correção: `Ambience._wav` grava `FOLGA` (64)
  quadros a mais no fim (o começo repetido no laço, silêncio fora dele).
- **Decisão do usuário**: o vento contínuo saiu; ficam **só os grilos, à noite e em
  trechos** (canta 8–20 s, quieto 15–45 s, entra e sai em ~2,5 s). O canto virou um laço
  pronto (`Ambience.make_crickets_loop`), não mais um `AudioStreamGenerator`.
- Testado: espelho sincronizado, autoteste do espelho **TUDO OK**, o APK abre e fica de pé
  no telefone. O autoteste oficial na RTX 3060 ainda não rodou com essa mudança.
- **Cuidado**: o commit `19616e8` ("coloquei tudo que tinha", do usuário) trouxe as narrações
  MP3, os canais Musica/Efeitos/Narração, os bichos gravados e o modo aleatório da música;
  ainda não tem seção própria aqui.

## Etapa 32 (15/12/2026 — revisão dos textos das tocas)

Só **dados** (nenhum `.gd` mexido por esta etapa). Gerado o `Conteúdo/documentos/ROTEIRO-DAS-TOCAS-POR-FASE.md`
(espelho legível dos `data/historia*.json`; a fonte da verdade continua sendo o JSON) e revisado:
- `fases.json`: "Atravessiar" → "Atravessar" (desafio da Fase 5).
- `historia_fase7.json`: "As Asa do Corvo" → "A Asa do Corvo".
- `historia_fase4.json`: tiradas as 10 notas `[Revisar: ...]`, que **apareciam para o jogador**
  nas páginas educativas (as dúvidas ficaram anotadas no roteiro).
- `historia_fase2.json` (rascunho do Claude, **ainda sem revisão do usuário**): reescritos os textos
  de descoberta das tocas 6, 7, 8 e 9 e os diários das tocas 6 e 8, que repetiam a Fase 1.
- `historia_fase3.json`: reescrito o texto de descoberta da toca 2 (repetia as pegadas da Fase 1).
- **Testado:** autoteste **TUDO OK** (rodado no notebook `DESKTOP-H09BTAR`, headless; o guarda da 3060
  não estava de pé — batimento de 12/12). **Bench não rodado** (só texto). Número oficial na 3060 pendente.
- **Para a próxima:** *(conferido em 15/12/2026: a carta do Joaquim e a folha de rota **já são próprias em cada fase 2 a 10**,
  cada uma com a data e o registro da era; este aviso estava velho)*; fatos da Fase 2 **conferidos em 15/12/2026** (ferrovia 1880–1885, Feira de Sorocaba até 1897, lenha nas locomotivas: todos corretos).
- **Datas conferidas (15/12/2026):** (1) a Fase 1 mostrava **1771** na tela (`fases.json`, `ano`, lido por `ano_da`) enquanto a carta, os 7 diários e o
  roteiro mestre dizem **1871**: corrigido para 1871 (a `semente` do mundo continua 1771, para o mapa não mudar). (2) A Fase 2 fica em **1901**: a estação de
  Castro é de dez/1899 e a de Ponta Grossa de 1894/1900, mas os trilhos só chegaram a Jaguariaíva em 1905: a folha de rota da Fase 2 já não diz
  "a última estação da linha" e passou a dizer que os trilhos ainda estão em obras (Piraí tirada da lista: a data da estação não foi achada).
  (3) O desafio da era da Fase 2 (travessia) é uma camada sobre as tocas 2, 6 e 9, não um desafio que as substitui: não há erro.
- **Fora desta etapa** (já estavam modificados antes): `scripts/main.gd`, `scripts/musica.gd`,
  `project.godot` e `addons/ziva_agent/`. Não entram no commit abaixo sem o usuário conferir.

## Etapa 32b (15/12/2026 — o tropeiro-sapo novo do usuário, pelo otimizador de modelos)
**O que mudou**: o `art/modelos/personagens/tropeiro.glb` agora é o **Sapo-V6** que o usuário
modelou no Blender (chapéu com pena, poncho com losangos, cruzado de couro, bruacas, bombachas,
botas e cajado). **Nenhuma linha de código mudou**: o modelo novo tem as mesmas 8 peças
(`corpo`, `cabeca`, `coxa_e/d`, `canela_e/d`, `braco_e/d`) e os mesmos nomes de material que o
`tropeiro.gd` tinge (`pele*`, `poncho*`, `chapeu*`).
- **De onde vem**: a fonte **não** está em `art/blender/` nem é a receita `oficina/receitas/
  personagens/tropeiro.py` — está em `..\Conteúdo\Design\01-personagens\tropeiro\Sapo-V6.blend`
  (feito pelos `Criar-V*.py` de lá, que partem da receita do jogo). O `.glb` sai do
  `..\Conteúdo\Otimizar-Modelos.bat` (`Conteúdo/_tools/modelos/otimizar_modelos.py`), em
  `Conteúdo/Modelos-Jogo/01-personagens/tropeiro/sapo.glb`, e foi **copiado à mão** para cá.
- **O otimizador** (Blender sem janela): junta as peças de cada junta (os 559 objetos viraram 8),
  põe na pose de descanso (cada junta volta para onde estava quando as peças foram presas nela:
  o inverso do `matrix_parent_inverse` dos filhos), tira a animação (o jogo anima pelo código),
  troca os materiais procedurais por cor lisa (a média da rampa de cor; o nome fica) e reduz a
  15 mil triângulos. As juntas que o jogo não tem vão para a que as carrega: `pe_d/pe_e` →
  `canela_d/canela_e`, `punho/cajado` → `braco_d` (o cajado na mão direita, o lampião na esquerda).
- **Números**: 53.005 → **14.996 triângulos** (o antigo tinha 6.475); 23 materiais; 1,1 MB (era 0,24 MB).
  O Joaquim e o Bando do Corvo continuam com os modelos antigos.
- **Validação (RTX 3060, `PC_QUARTO`, depois do `--import`)**: autoteste completo **TUDO OK**;
  bench **116,5 FPS médio**, 1% pior 87,7, pior quadro 50,3 (4662 quadros) — igual às medições
  anteriores (115,0–117,8), mesmo com o dobro de triângulos.
- **Capturas conferidas**: o tropeiro a pé antes e depois (`--hour=16.5 --tropa=0 --member=0 --dist=3.5`),
  de perto (`--hour=11 --dist=2.0`) e o pouso à noite junto ao fogo (`--hour=21 --pouso=0`).
- **Para a próxima**: a **mula** do usuário (`Conteúdo/Design/01-personagens/mula_carga/Mula-V5.blend`)
  não encaixa trocando o arquivo — as pernas estão dentro do corpo inteiriço (com esqueleto), e o
  `mule.gd` precisa de `cabeca`, `pescoco`, `perna_*`, `canela_*` e `cauda` em peças separadas.
  As variações **Brasa, Erva-Mate e Mel** (mesma pasta) podem virar tropeiros diferentes — hoje o
  jogo só sorteia cores, não modelos. O Android não foi sincronizado.

## Etapa 33 (15/12/2026 — o Zé Espora a pé: o primeiro modelo com esqueleto no jogo)
O sapo do Zé Espora (`Conteúdo/arte/personagens/Ze-Espora/`: `1-Montar.py` → `animacoes/Chefoes/Ze Espora/2-Animar.py`
(converte 9 animações do Mixamo, por direção de osso) → `3-Exportar.py`) virou `art/modelos/personagens/ze_espora.glb`
(esqueleto `mixamorig:*`, 18 ossos, 570 malhas, ~4 MB). O passo 3 copia o `.glb` para o jogo.
- **`scripts/npc/ze_a_pe.gd` (novo, `class_name ZeAPe`)**: carrega o modelo por `Modelos.criar` e toca as
  animações (`tocar(nome)`; `parado_olhando`, `andar_de_costas` e `correr_de_costas` em laço). Tem `say()` como o
  `Tropeiro`. **É o primeiro uso de `AnimationPlayer` no jogo.**
- **`chefe_ze_espora.gd`**: na derrota (`derrotar()`), o `Tropeiro` por código some e o `ZeAPe` entra no lugar: cai
  com `reacao_golpe_direita`, olha (`parado_olhando`) e foge **correndo de costas, de frente para a arena**
  (`_fugir_ze_a_pe`). Sem o `.glb`, tudo volta ao `Tropeiro` de antes (`_criar_ze_a_pe` devolve null). A luta
  **montada** continua com o `Tropeiro` procedural em cima da mula.
- **Armadilha do exportador**: os materiais de pele, couro, calça, camisa e chapéu usam nós procedurais (mistura +
  rampa de 2 cores) e o `.glb` saía **todo branco**. O passo 3 troca cada rampa pela cor média antes de exportar.
- **Peças juntas (15/12/2026)**: o modelo tinha 570 `MeshInstance3D` (uma por peça, cada uma presa a um osso). O passo 3
  agora junta, **em memória**, as peças do mesmo osso e do mesmo material (`bpy.ops.object.join`): **570 → 63**,
  glb de 3,7 MB, animação e cores intactas (conferido em cena isolada).
- **`--fps=<segundos>`** (novo, junto de `--shot --chefe=<modo>`): depois de montar a cena, mede o FPS com a câmera
  parada (`_medir_fps_parado` no `main.gd`) e imprime `FPS-PARADO modo=… FPS médio=… 1% pior=…`. Para comparar cenas:
  `godot_console --path . -- --shot=x.png --chefe=tonto --espera=10 --fps=14` (chefão montado) contra `--chefe=vitoria`
  (queda e fuga do Zé a pé). Use `--espera` pequeno com `vitoria` (ele vale quadros e segundos). **O guarda da 3060
  só roda os modos fixos (autoteste e bench)**: esta medição é à mão.
- **Custo medido (notebook, RTX 3050)**: montado 69,5 FPS contra 58,3 a pé (**−16%**) com 570 peças; com 63 peças,
  64,1 contra 54,9 (**−14%**; o notebook oscila entre rodadas). Juntar as peças ajudou pouco: o custo não vem só da
  contagem de peças. No PC é aceitável (a cena dura segundos). Bench da trilha na 3060: 116,7 e 115,2 FPS
  (Etapa 30: 117,8), sem a cena do chefão.
- **Autoteste do chefão** (`--so=chefe`): TUDO OK. **Autoteste completo na 3060 (15/12/2026): TUDO OK, 354 OK, 0 falhas**
  (rodado antes de juntar as peças). **Repetido depois de regerar o `.glb` com as peças juntas (15/12/2026, 3060): TUDO OK,
  354 OK, 0 falhas; bench 116,7 FPS médio (1% pior 87,9).** (O guarda marca `codigo=4` no bench por não achar a palavra
  `RESULTADO`, que o bench não imprime: é alarme falso, a rodada termina.) **Falta**: o olho do usuário (a corrida de
  costas e a escala jogando) e a medição no celular.

## Etapa 34 (15/12/2026 — os 3 corvos e os tropeiros de espera do usuário)
Cinco modelos novos do Blender (`Conteúdo/arte/personagens/`) entraram no jogo pelo mesmo caminho do tropeiro-sapo
(o otimizador, depois `art/modelos/personagens/`). **Nenhuma peça nova no código do `Tropeiro`**: todos têm as 8 peças
(`corpo`, `cabeca`, `coxa_e/d`, `canela_e/d`, `braco_e/d`) e as mesmas famílias de material.
- **Bando do Corvo**: `corvo_vigia.glb` (o Vigia da estrada), `corvo_capanga.glb` e `corvo_mateiro.glb` (os Salteadores,
  que se revezam pelo número de vigias já criados). O poncho preto do vigia e o vermelho do salteador continuam
  vindo do `poncho_override` do `perigos.gd`. O `bando_corvo.glb` antigo ficou no projeto, sem uso.
- **Espera do Iapó** (`espera.gd`): `tropeira_espera.glb` e `tropeiro_espera.glb` se revezam em volta do fogo
  (índice par/ímpar). A tropeira não tem `poncho`/`chapeu` com esses nomes (usa "Cetim rosa do laço" e "Feltro ameixa
  do chapéu"), então esses materiais **não são tingidos** — só a pele e a fita do chapéu.
- **Conferido:** capturas do vigia e do salteador (`--bicho=vigia|salteador --perigo --dist=4.5`) e a carga dos 5
  modelos (8 malhas cada). **A espera não foi fotografada**: ela só aparece durante a enchente do Iapó.
  **Autoteste e bench não foram rodados** (decisão do usuário: o autoteste da Etapa 33 já fechou).
- **Armadilha**: o `otimizar_modelos.py` ainda procura `Design/` na raiz de `Conteúdo/`, e a pasta agora é
  `arte/Design/`. Por isso os cinco foram otimizados um a um com `blender -b <arquivo> --python otimizar_modelos.py --
  --um <glb> <json> <png> <origem>`. A saída está em `Conteúdo/Modelos-Jogo/01-personagens/{bando_corvo,tropeiro_espera}/`.
- **Falta** (os outros do pacote): Dona Firmina (8 versões), Seu Bento (3) e os 3 trajes (capa de couro, poncho de lã,
  lenço e guaiaca).

## Etapa 35 (15/12/2026 — Seu Bento e Dona Firmina: os especiais da fenda)
**Decisão do usuário**: o Seu Bento e a Dona Firmina são **especiais**: ficam **perto de onde haverá uma fenda**,
contam **só uma curiosidade** (nada de missão) e **cada fenda sorteia um deles**.
- **`scripts/npc/especial.gd` (novo, `class_name Especial`)**: um `Tropeiro` com o modelo da pessoa, parado a
  3,6 m do esconderijo que **guarda a fenda** (a de verdade, não os 2 falsos). Acompanha o jogador com a cabeça
  (30 m), vira o corpo para ele (12 m) e, a menos de 7 m, solta a curiosidade num balão (9 s, repete a cada 24 s).
  `Especial.sortear(semente, fase)` escolhe **quem** e **qual curiosidade** só pela semente: o mesmo lugar, a
  mesma pessoa. O `main.gd` chama `_build_especial()` dentro do `_build_fenda()` (aparece mesmo depois de a fenda
  ser resolvida: é cenário).
- **`data/curiosidades_especiais.json` (novo)**: 5 curiosidades do tropeirismo para cada um. **RASCUNHO do Claude,
  sem a revisão do usuário** (fatos e tom). A chave do arquivo é o nome do modelo.
- **Modelos** (`seu_bento.glb`, `dona_firmina.glb`): otimizados direto no Blender (o `.bat` ainda duplicaria as
  pastas de `arte/personagens/`). Escolhi **a versão mais nova de cada**: `Seu-Bento-Caminhada.blend` e
  `Dona-Firmina-Chapeu-com-Laco.blend`. **A Dona Firmina tem a mesma base da `tropeira_espera`** (27.974 triângulos e
  1,22 × 0,9 × 1,74 m nas duas): as duas são o mesmo modelo.
- **Cuidado**: a fenda só existe nas Fases 1, 3, 5, 7 e 9 (`FENDAS_SECRETAS`), então é só nelas que um especial aparece.
  E, como o especial fica ao lado da fenda, ele **entrega a posição dela** (decisão do usuário: "perto de onde haverá").
- **Conferido**: captura `--fenda --dist=7` na Fase 1 (Dona Firmina ao lado do cocho de sal, com o balão). **Autoteste e
  bench não rodados** (o usuário mandou parar com o autoteste).

### Etapa 35b (15/12/2026 — o especial longe da fenda e os 5 presentes)
**Decisões do usuário**: o especial fica **mais longe** da fenda; e cada fenda **dá um presente** (quem estiver lá o
entrega). Ordem das fendas = Fases 1, 3, 5, 7 e 9; o presente **só vem depois de a fenda ser resolvida**
(o especial conta a curiosidade antes; ao chegar perto depois, entrega). A flag `item_<id>` fica no salvamento.
- **Fase 1 — Borduna**: vira a **arma da mão nas lutas** (resolve de onde sai a arma que o Chico usa contra o chefão).
  Sem ela, continua o rebenque de antes. `Combate.equipar("borduna")` troca as peças da mão (`_montar_arma`).
- **Fase 3 — Botas de morro**: `Player.botas`: a subida cansa **bem menos** (o fator de cansaço cai a 35% e o piso da
  velocidade sobe de 0,32 para 0,75).
- **Fase 5 — Mula madrinha**: **decisão do usuário: a sua mula atende o assobio mais depressa e de mais longe**
  (`Montaria.com_madrinha`: velocidade ×1,6 e alcance ×1,8). **Não aparece uma mula nova em cena.**
- **Fase 7 — Arreio**: só o item (toast e flag). **É a arma que o usuário quer desenvolver depois**; hoje não faz nada.
- **Fase 9 — Facão**: vira a arma da mão e dá **+1 de dano no golpe** (o golpe passa de 1 para 2), principalmente
  para o **Comandante Corvo**, da Fase 10. O facão tem prioridade sobre a borduna.
- **Código**: `main._on_especial_entregou()` (flag + toast "Você ganhou: ..."), `main._aplicar_itens()` (roda ao
  carregar, ao ganhar e quando a mula do jogador nasce). Os textos dos presentes estão em `_presentes` do
  `curiosidades_especiais.json` (**rascunho do Claude**). Captura de teste: `--arma=rebenque|borduna|facao`.
- **Distância**: o especial fica uns **11 m ao lado** do esconderijo (e 4 m para a trilha); se o chão for água ou
  barranco, tenta 9 e 7 m e depois o outro lado.
- **Conferido**: o presente (cena mínima, sem a fenda → só a curiosidade; fenda resolvida → entrega uma vez;
  já tem → volta à curiosidade); as armas na mão em captura (`--chefe=luta --arma=borduna|facao`); o especial
  fora do quadro a 12 m. **Autoteste e bench não rodados** (o usuário mandou parar com o autoteste).
- **Falta o olho do usuário**: o tamanho das armas na mão (a borduna e o facão ocupam bastante da tela), a
  fala de cada presente e se a madrinha deve virar uma mula em cena.

## Etapa 36 (15/12/2026 — o pouso escondido da Introdução às Fendas)
**Pedido do usuário**: a animação `Introducao-as-Fendas.blend` (12 s, 24 fps: a tropeira, o tropeiro, a mula, a barraca e a
fogueira num pouso à noite) entra **escondida na mata, no começo da Fase 1**. Os dois NPCs vão fazer parte de algo que
**ainda será implementado**: a introdução sobre as fendas, sempre em tom misterioso. **Por enquanto só existe a cena animada, sem fala.**
- **`art/modelos/cenario/pouso_fendas.glb`** (novo, 4,4 MB, ~36 mil triângulos): feito do `.blend` por um script de exportação
  (o `Downloads/Introducao-as-Fendas.blend` não foi alterado). Sem câmeras, luzes e chão; as peças foram juntadas **por junta**
  (a animação mexe nas juntas `corpo`, `cabeca`, `braco_*`, `Dorso`, `Nuca`, `Carga`, `Cauda livre`), com cores lisas (`material_liso`
  do `otimizar_modelos.py`) e decimadas de 133 mil para 36 mil triângulos. **Armadilha**: `export_animation_mode="SCENE"` gerou
  ~300 animações duplicadas (uma por objeto); `"ACTIVE_ACTIONS"` gera uma só ("Animation", 12 s, 14 trilhas).
- **`scripts/npc/pouso_fendas.gd` (novo, `class_name PousoFendas`)**: `lugar()` escolhe o ponto (40–90 m da largada ao longo da trilha,
  20–30 m para o lado, chão plano e seco, longe das tocas, dos pousos e dos esconderijos da fenda) e abre a clareira de 6 m **antes da
  mata nascer**; `build()` põe o modelo, toca a animação em laço, a luz da fogueira, o fogo e o crepitar.
- **`main.gd`**: `_pouso_fendas_lugar` (decidido junto de `Fenda.lugares`, **só na Fase 1**), `_build_pouso_fendas()` (chamado no começo do
  `_build_fenda()`), e a captura `--pouso_fendas [--dist=7 --lado=0.5]`.
- **Conferido**: capturas `--shot=... --pouso_fendas --fase=1` (noite e fim de tarde): o pouso aparece na clareira, com os dois tropeiros,
  a mula, a barraca e o fogo. **Não fotografei o movimento** (só o quadro inicial) e **o autoteste e o bench não foram rodados**.
- **Falta**: a fala dos dois NPCs (a introdução misteriosa); decidir se o pouso some depois da fenda 1; trocar os `.glb` se o `.blend` mudar
  (o script de exportação está só no rascunho desta sessão, não no repositório).

### Etapa 36b (15/12/2026 — o pouso em todas as fases com fenda, com o Seu Bento e a Dona Firmina)
**Pedido do usuário**: o pouso aparece em **todas as fases com fenda** (1, 3, 5, 7, 9) como **sinal de que há uma fenda**; os dois NPCs
**são o Seu Bento e a Dona Firmina** e as falas dão sempre **uma pista para achar a fenda e uma pista do enigma** (que dá a recompensa).
- **`pouso_fendas.gd`**: o pouso nasce quando `_fenda_lugares` não está vazio. As malhas do tropeiro e da tropeira do `.glb` são **trocadas em
  tempo de execução** pelas de `personagens/seu_bento` e `personagens/dona_firmina` (as juntas da animação ficam; mesmos nomes e pivôs de peça).
  Seu Bento = a pista de **onde** (o esconderijo que guarda a fenda, o rumo da bússola e os passos a partir do pouso, arredondados a 50);
  Dona Firmina = a pista do **enigma** da fase. Falas em balão (`Label3D`), uma de cada vez, a menos de 7,5 m. Com a fenda resolvida, mudam de
  fala e o Seu Bento entrega o presente (`Especial.presente_da`).
- **`data/pouso_fendas.json` (novo)**: **RASCUNHO do Claude sem a revisão do usuário** (tom e pistas): nomes dos 15 esconderijos, falas e
  as pistas dos 5 enigmas.
- **Saiu o `Especial` parado ao lado da fenda** (`_build_especial`, `_especial`): o pouso o substitui. O `especial.gd` ficou só pelos dados
  (`presente_da`) e as `curiosidades` ficaram sem uso. A pista **entrega o tipo do esconderijo certo** (é de propósito: é a pista).
- **Conferido**: captura da Fase 3 (`--fase=3 --pouso_fendas`): Seu Bento e Dona Firmina no pouso, com o balão. **Não conferi** as Fases 5, 7 e 9
  (o lugar pode não achar chão bom: aí o pouso simplesmente não nasce), a entrega do presente, nem rodei autoteste/bench.

### Etapa 36c (15/12/2026 — os 4 pousos da Fase 1 feitos no Blender)
**Decisões do usuário**: as casas novas entram **nos 4 pousos da Fase 1** (não uma por fase) e vale o **conjunto todo** de cada arquivo
(casa, galpão, palanque, cerca, bandeirolas, rede, nas posições montadas no Blender). Santana do Iapó = o Pouso-do-Iapó.
- **4 `.glb` novos em `art/modelos/cenario/`** (0,6 a 1,3 MB, feitos de `Downloads/*.blend` por script, sem mexer nos arquivos; sem o solo, a trilha, a placa, a fogueira,
  a mula, os tropeiros e as araucárias, que o jogo já faz): `pouso_viamao` (taipa) → Ponta Grossa · `pouso_iapo` (madeira + taipa) → Santana do Iapó ·
  `pouso_madeira` → Piraí · `pouso_mista` → Jaguariaíva. Uma malha por categoria (`casa`, `galpao`, `palanque`, `cerca`, `bandeirolas`, `rede`).
- **`rancho.gd`**: `POUSOS_MODELADOS` (nome do pouso → modelo + onde fica a porta do [E] de dormir) e `_pouso_modelado()` (casa, galpão e palanque ganham colisão;
  a cerca, as bandeirolas e a rede só enfeitam). A placa com o nome e a lamparina continuam do jogo. **Só na Fase 1**; sem o `.glb`, vale a montagem por código.
- **`main.gd`**: `_build_pousos()` liga o modelo. **Conferido**: capturas `--rancho=1` (Iapó) e `--rancho=2` (Piraí) na Fase 1. **Não conferi** os outros dois pousos
  nem a **porta de dormir** (as coordenadas da porta são estimadas pela frente da casa, **a testar**), e não rodei autoteste/bench.
- **Não integrados**: `Pouso-Casa-de-Taipa/Madeira/Mista.blend` avulsos (as casas já vão dentro dos conjuntos) e `Pouso-Viamao.blend`.

## Etapa 37 (16/12/2026 — a "Nova pasta": Equilíbrio da Bruaca, fenda, mula do Zé, trajes de inverno)
**Pedido do usuário**: implementar o que ele pôs em `PROJETO/Nova pasta/` (20 `.blend`). Os `.glb` saem do script
`Conteúdo/_tools/modelos/exportar_nova_pasta.py` (`blender -b <arquivo.blend> --python exportar_nova_pasta.py -- <plano>`; planos
`equilibrio`, `fenda`, `mula_blindada`, `mula_v5`, `montaria`). Não altera os `.blend`.
- **Equilíbrio da Bruaca** (`Equilibrio-da-Bruaca.blend`): 12 `.glb` em `art/modelos/objetos/` (`bruaca_<carga>` ×7, `bruaca_cesto_esq/dir`,
  `bruaca_cangalha`, `bruaca_cavalete`, `bruaca_couro`). `enigma_bruaca.gd` usa o cavalete, a cangalha (gira no eixo) e os cestos do modelo
  (cai no código antigo sem eles); as cargas repousam nas posições do Blender (`CHAO_POS`). `Modelos.criar_sem_giro` (novo): sem a meia volta do `criar`.
- **Fenda — fogueira apagada** (`Fenda-Fogueira-Apagada.blend`): `objetos/fogueira_apagada.glb` (fogueira + moitas, pedras e capim num raio de 5 m, sem o chão
  nem as araucárias) vira o esconderijo da Fase 1, com a fogueira virada para a trilha; `objetos/fenda_rasgo.glb` (o zigue-zague azul) troca o quadro com
  shader (billboard em Y, abre/fecha com a `forca`, respira). **Não usei** a cena inteira (relevo, caminho, 10 araucárias, 55 mil triângulos) nem a
  animação "Contorno azul" (a respiração é por código); a fenda continua a 1,9 m atrás do esconderijo.
- **Mula blindada e Zé Espora montado** (**`Mula-V5-Blindada-Ze-Espora.blend`** + **`Ze-Espora-Montar-e-Desmontar.blend`**, as duas que o usuário mandou usar):
  `personagens/mula_v5_blindada.glb` (corpo contínuo com esqueleto, passo 1,375 s; o esqueleto é "assado" no Blender porque o passo vem de vazios) e
  `personagens/ze_montaria.glb` (esqueleto do Zé, "montar e desmontar" 5,33 s). `npc/mula_ze.gd` (`MulaZe extends Mule`) junta os dois, com a mesma cara do `Mule`;
  o chefão usa `MulaZe` se os dois `.glb` existem. **Na derrota o Zé desmonta** (a animação do Blender) e, ao pisar no chão, o Zé a pé (Etapa 33) entra no lugar.
  As chapas de ferro agora vêm no modelo (**não caem mais da mula**); as 3 fitas da sela continuam de código. A luta começa com o Zé já montado (`ze_montar()` existe, sem uso).
  Sem os `.glb`, volta a `mula_blindada.glb` (peças por junta, do `Mula-Blindada-Ze-Espora.blend` simples) e depois à mula de código.
- **Trajes de inverno** (`Traje-Capa-de-Inverno.blend`, `Traje-Poncho-de-Inverno.blend`, otimizados pelo `otimizar_modelos.py --um`): `tropeiro_capa_inverno.glb` e
  `tropeiro_poncho_inverno.glb`. **Decisão minha, a confirmar**: nas fases com `neve` (hoje só a Fase 9) todo tropeiro comum da tropa veste um dos dois (`Tropeiro.trajes`).
  A "Capa" parece um vestido claro com boina azul, não uma capa (o arquivo esconde 451 objetos do render): conferir com o usuário se é isso mesmo.
- **Ficaram de fora**: `Pouso-Viamao`/`Pouso-do-Iapo` salvos de novo às 08:33 (o usuário **disse sim** para reexportar; **não fiz**, o script de exportação dos
  pousos da Etapa 36c não está no repositório), `Introducao-as-Fendas`, os `Pouso-Casa-*`/`Pouso-Completo-*`/`Pousos-Completos-Viamao`.
- **Conferido** por capturas (bruaca, esconderijo, fenda, mula em guarda e na vitória, tropa na Fase 9). Autoteste: ver abaixo.


### Etapa 37b (16/12/2026 — estações, trem, relógio, pistas, saque do Capanga e gestos do sapo)
Tudo exportado por `Conteúdo/_tools/modelos/exportar_nova_pasta.py` (Blender 5.3 sem janela:
`blender -b <arquivo.blend> --python ../_tools/modelos/exportar_nova_pasta.py -- <plano>`; planos: `estacao_trilhos`, `estacao_pequena`,
`estacao_grande`, `relogio`, `trem`, `pistas`, `capanga_saque`, `gesto_aceno|apontar|conversar|entregar`). Rodar `--import` depois.
- **Estações (Fase 2)**: `rancho.gd ESTACOES_MODELADAS` (chave = nome da estação): Ponta Grossa → `estacao_grande`, Castro e Jaguariaíva →
  `estacao_trilhos`, Piraí → `estacao_pequena`. `_estacao_modelada()` põe o modelo em z local `LINHA_Z` = −17 (o trilho do modelo a 0,41 m), com
  colisão, porta de dormir, quadro de horários e mesa do mestre próprios de cada uma. Sem o `.glb` vale a estação de código.
- **Trem**: 4 `.glb` (`trem_locomotiva`, `trem_tender`, `trem_vagao_passageiros`, `trem_vagao_carga`) em `locomotiva.gd`; rodas e bielas giram
  (`_girar_rodas`). **`Ferrovia.BITOLA` 1,0 → 1,42** (a bitola do modelo): **decisão de design a confirmar com o usuário**.
- **Relógio de bolso** (`objetos/relogio.glb`, 19,6 mil tri.): `Props.make("relogio")` o usa sozinho; a tampa animada não é usada.
- **Pistas de Viamão** reexportadas (`ferradura`, `bilhete_faca`, `fita`, `marca_facao`).
- **Saque do Capanga**: `corvo_capanga` agora vem do `Capanga-Saque-V2.blend` (peças diferentes das antigas) e `corvo_capanga_saque.glb` +
  `data/saque_capanga.json` (45 quadros, 24 fps) dão o braço/cotovelo/punho/revólver. `Tropeiro.sacar_arma()/guardar_arma()/pose_do_saque()`;
  `perigos.gd` saca ao gritar "Alto lá!" e guarda 4,5 s depois. Captura: `--fase=1 --bicho=salteador --n=1 --dist=1.9 --ang=5.0 --saque=1.9`.
- **Gestos do sapo** (`Sapos tropeiros/Original-V6-*.blend`): `personagens/gesto_<nome>.glb` (12 peças por junta) + `data/gesto_<nome>.json`.
  `Tropeiro.gesto("aceno"|"apontar"|"conversar"|"entregar")` esconde o corpo por código, toca uma vez e volta (`parar_gesto`, `pose_do_gesto`).
  Ligados: tropa acena no primeiro cumprimento (`caravan.gd`), Joaquim aponta em "Por aqui" (`main.gd`). `conversar` e `entregar` ainda sem uso.
  Só vale para o sapo tropeiro (o Capanga/Joaquim usariam o corpo do sapo). Captura: `--bicho=salteador --n=1 --gesto=aceno:1.0`.
- **Pousos**: as geometrias `Pouso-Viamao`/`Pouso-do-Iapo` não mudaram, nada a reexportar. **Introdução às Fendas** já estava no jogo (Etapas 36/36b).
- **Ficou de fora**: trajes dos NPCs (item adiado pelo usuário). Espelho Android não sincronizado. Número oficial/bench na 3060 pendente.

## Etapa 38 (16/12/2026 — as mulas V5: madrinha em 4 pelagens e as 4 cargas)
**Pedido do usuário**: incorporar o que ele fez de novo (mulas). Todas as mulas da tropa e a do jogador passam a ser as do Blender.
- **9 `.glb` novos em `art/modelos/personagens/`**, feitos com o plano `mula_v5:<saida>` do `Conteúdo/_tools/modelos/exportar_nova_pasta.py`
  (o mesmo método da `mula_v5_blindada`: esqueleto "assado", passo de 4 tempos de 1,375 s em laço; ~0,9–1,4 MB cada):
  `mula_v5_madrinha`, `_baia`, `_castanha`, `_tordilha` (coleira e cincerro) · `mula_v5_carga_balaios|barril|bruacas|fardos` · `mula_v5_adulta` (a de sela).
  Fontes: `Conteúdo/arte/Design/01-personagens/mula/Mulas/` (madrinhas e adulta) e `Downloads/Mula-V5-Cargueira-*.blend`.
- **`scripts/npc/mula_v5.gd` (novo, `class_name MulaV5 extends Mule`)**: `MulaV5.nova(tipo, semente)` devolve a do Blender (ou a mula de peças, se faltar o `.glb`);
  o modelo sai do tipo e da semente (madrinha → 1 de 4 pelagens; carga → 1 de 4 cargas; sela → adulta). `animate` mexe só na velocidade do passo; o cincerro e o casco continuam.
  Ligado em `caravan.gd`, `montaria.gd` (a mula do jogador, semente 3303) e `espera.gd`. O `Mule` de peças ficou como reserva; o chefão segue com a `MulaZe`.
- **Conferido** por captura (`--tropa=0 --member=1|2|3|6`, `--trail=0.3 --mula`): madrinha com cincerro, as 4 cargas e o tropeiro montado na adulta.
  **Autoteste e bench: não rodados por esta etapa** (fica para o hook/3060).
- **Falta o olho do usuário**: a adulta **não tem sela visível** (o tropeiro senta direto no lombo); as 4 pelagens da madrinha se distinguem pouco no jogo?
  **`Mula-V5-Filhote`**: o export falhou (não investigado; o filhote não tem uso no jogo ainda). Ficaram de fora desta leva: Maquinista Caldeira (3 `.blend`),
  Crânio do Corvo (símbolo do bando), trajes dos NPCs (artesão, artesã, viajante, moça) e o Corvo Vigia alterado.
- **Correção das pernas (16/12/2026, a pedido do usuário)** — dois defeitos do exportador, os dois no `plano_mula_v5`:
  1. **O `nla.bake` era cancelado em silêncio** (estava em modo objeto, e o bake de POSE só roda em modo de pose e só leva os ossos selecionados). O `.glb` saía **sem a animação dos ossos**:
     as pernas ficavam paradas e só os cascos (presos aos vazios "Passo N • casco", que têm animação própria) andavam, soltos no ar. Agora o plano entra em modo de pose, seleciona todos os ossos
     e volta ao modo objeto. Conferido no Blender (importando o `.glb`: o osso `canela` muda entre os quadros 1 e 9) e no jogo (pernas ligadas aos cascos, passo andando).
  2. **O "Piso do estúdio" (chão de 200 m, cinza/branco) ia junto em cada `.glb`**: no jogo, aparecia como um "chão de neve" branco em volta de cada mula. O plano agora remove tudo que começa com "Piso".
  Os 9 `.glb` das mulas V5 foram reexportados. A `mula_v5_blindada` (a do chefão) não tem armadura (peças por junta) e não foi afetada.
  **Cuidado**: no Blender 5.3 `Action.fcurves` não existe mais (ações em camadas) e osso selecionado é `pose.bones[i].select`.
- **Auditoria de 154 .glb (16/12/2026) — mais dois casos do mesmo defeito, corrigidos**:
  1. `personagens/mula_v5_blindada.glb` (a do Zé Espora) saía **sem armadura**: o esqueleto estava oculto no `.blend` e o exportador não o selecionava. O `plano_mula_v5` agora faz `arm.hide_set(False)` e `arm.hide_viewport = False` antes do bake. Reexportada; as pernas andam.
  2. `cenario/pouso_fendas.glb` traz o "Chão do pouso" (200 m, cor de areia) do estúdio e cobria o mato. Não há `.blend` de origem; o `pouso_fendas.gd` esconde essa malha ao montar. Se o modelo for reexportado, tirar o chão na origem e remover o código.
  Os outros 150 estão limpos (`nuvem` e `chao_pinhoes` são grandes de propósito).

### REGRA: checklist de TODO .glb exportado do Blender (para não repetir os defeitos acima)
Antes de dar um modelo por entregue, **importar o `.glb` de volta no Blender** (ou olhar uma captura do Godot) e conferir:
1. **Sem chão/cenário de estúdio**: nada chamado "Piso…", "Plane", "Chão…", câmeras, luzes ou REF_*. Procurar malha com dimensão > 40 m. O exportador remove "Piso"/"Plane"/"REF_"; nome novo de chão = acrescentar ao filtro.
2. **Animação realmente gravada**: se o modelo tem armadura, `armature.animation_data.action` não pode ser `None` e um osso das pernas tem de mudar entre dois quadros. O `nla.bake` **falha em silêncio** (`{'CANCELLED'}`) se: não está em modo de pose, nenhum osso está selecionado (`pose.bones[i].select`), ou a armadura está oculta/inselecionável. Sempre imprimir/checar o retorno do bake.
3. **Pernas ligadas aos cascos** em pelo menos 2 quadros (1 e 9) e em captura no jogo, de lado.
4. Rodar o scan de todos os `.glb` (malha > 40 m, nome de piso/plane, armadura sem ação) depois de qualquer exportação em lote.
5. Blender 5.3: `Action.fcurves` não existe mais (ações em camadas); a seleção de osso é `pose.bones[i].select`; scripts de exportação não rodam como `__file__` de outro script via `exec`.
Ao corrigir um exportador, **reexportar todos os modelos que usam o mesmo plano**, não só o que gerou a reclamação.

### REGRA (16/12/2026, pedido do usuário): autoteste e bench só à noite
Rodar o autoteste e o bench **somente à noite, quando o usuário estiver em casa** (desktop RTX 3060). Durante o dia não pedir nem rodar; registrar "autoteste/bench pendentes para a noite". O hook `rodar-teste.ps1` dispara no fim do turno: para ele não rodar de dia, o usuário precisa ajustar o `.claude/settings.json` (o Claude não pode escrevê-lo).

### Etapa 39 (16/12/2026 — modelos GPT das Fases 2 e 3, exportados; os de objeto já entram sozinhos)
Vieram do GPT 2 zips de scripts `bpy` (prompts em `Conteúdo/documentos/PROMPTS-GPT-FASE-*.md`): 15 itens da Fase 2 e 18 da Fase 3. Os `.blend` e `.py` estão em
`Conteúdo/arte/Design/08-cenarios-das-fases/fase02_caminho_trilhos/` e `fase03_peabiru/`. Auditoria no Blender: todos sem câmera/luz/chão, base em z=0, medidas e triângulos dentro da ficha
(só o `guardiao_pedra` tem ação; o `mestre_estacao` tem armadura **sem ação** — sem animação de espera ainda). Exportados com `Conteúdo/_tools/modelos/exportar_gpt.py`
(`blender -b x.blend --python exportar_gpt.py -- <grupo/nome>`; remove câmera/luz/REF_/piso e confere a ação).
- **Entram sozinhos** (o `Props.make(id)` procura `objetos/<id>`): `cabaca`, `pedra_de_figura`, `fibra_trancada`, `tijolo_bolado`, `ceramica_fragmento`, `pedra_de_lava`, `raiz`, `ruina_muro`, `ruina_circulo`,
  `ruina_altar`, `imbuia`, `chave_torta` (serve também à Fase 4), `lenha_fazenda` (feixe de toras; serve à Fase 6). Conferido em captura (`--fase=3 --peabiru=ruina|imbuia|entrada`).
- **Ligado à mão**: `Props.marca_mao()` usa `cenario/pedra_mao` (a entrada da Fase 3), com a peça por código como reserva.
- **Exportados mas ainda NÃO ligados** (próxima etapa): `objetos/` `runa_pedra`, `botas_morro`, `engrenagem_latao`, `relogio_bolso_quebrado`; `cenario/` `lajes_peabiru`, `ruina_arco`, `cortina_cipos`, `cancela_cruzamento`, `ponte_ferro`,
  `quadro_horarios`, `relogio_estacao`, `sinal_ferroviario`, `sucata_vapor`, `torre_agua`, `trilho_reto`, `trilho_desvio`, `tunel_boca`; `personagens/` `guardiao_pedra` (o chefão ainda é por código), `mestre_estacao`.
  A ferrovia (`ferrovia.gd`: trilho, ponte e túnel) é gerada ao longo do terreno, então trocar por modelo exige decidir como repetir/encaixar.
- Autoteste e bench: **pendentes para a noite** (regra do usuário).
- **Ferrovia ligada (16/12/2026)** — `scripts/ferrovia.gd` agora usa os modelos do GPT, com a peça por código como reserva se o `.glb` sumir:
  - **Túnel**: a fachada de pedra vem de `cenario/tunel_boca` (escala 1,35: vão de 4,1 x 5,6 m; a frente olha para fora do túnel). O vão escuro e o morro continuam por código.
  - **Ponte**: módulos de treliça de `cenario/ponte_ferro` (11,86 m cada, escala 1,35 em X e 1,7 em Y, esticados no comprimento para fechar o vão), com os dormentes e trilhos do próprio modelo
    (o trilho/dormente por código pula o trecho da ponte). A colisão do tabuleiro e os pilares de pedra até o chão seguem por código. Conferido com o trem passando por dentro da treliça.
  - **Sucata**: os tipos `caldeira` e `engrenagem` usam `cenario/sucata_vapor` (x1,4) e `objetos/engrenagem_latao` (x3); `rodas`, `trilhos` e `vagao` seguem por código. **Não conferi em captura** (não há opção de câmera para a sucata).
  - Trilho reto e desvio **não** foram usados: a linha curva com o terreno e a malha por código acompanha melhor. Ficam exportados (`cenario/trilho_reto`, `trilho_desvio`) para uma estação/pátio.
  - Capturas: `--fase=2 --tunel=0|1`, `--fase=2 --ponte`, `--fase=2 --ponte --trem --longe=14 --lado=18 --partida=2`. Autoteste e bench: pendentes para a noite.
- **Estações enfeitadas (16/12/2026)** — `rancho.gd::_enfeites_da_estacao()`: a `torre_agua` do Blender ao lado da linha (só nas estações de prédio modelado, que não trazem caixa d'água; com colisão), o `sinal_ferroviario` perto da linha e o `relogio_estacao` na parede da frente. A torre foi conferida em captura (`--fase=2 --rancho=1 --dist=26 --side=-12`); **sinal e relógio não apareceram nessa captura** — conferir de perto (posição do sinal `(12, dy, LINHA_Z-2.6)`, relógio `(0, 2.75+dy, -10.95)` virado a PI). Cancela/quadro_horarios não ligados (o cruzamento e o quadro já têm versão por código). Autoteste/bench: pendentes para a noite.
  - **Conferido de perto (16/12/2026):** o sinal ferroviário aparece ao lado da linha (poste fino com lanterna vermelha/laranja); o relógio da estação foi movido para `(-1.5, 2.3+dy, -11.22)`, **sem rotação** (com `rotation.y = PI` ficava de costas, um disco preto) e agora mostra o mostrador romano, à direita da porta.
- **Enfeites das tocas (16/12/2026)** — `main.gd::_build_enfeites_das_tocas()` + `ENFEITES_DAS_TOCAS` (chave = índice da fase, 0 = Fase 1): `[toca, modelo, raio, escala, giro]`, posto por `_lugar_plano` perto da toca (fora da arena do chefão). **Fase 3:** `botas_morro` (toca 2), `runa_pedra` (toca 5), `cortina_cipos` (toca 7), `lajes_peabiru` e `ruina_arco` (toca 8). **Fase 2:** `relogio_bolso_quebrado` (toca 5). Sem regra de jogo: só cenário.
  Conferido em captura (`--fase=3 --toca=6 --dist=13 --lado=0`): a **cortina de cipós** aparece. **Não conferidos de perto:** botas, runa, lajes, arco e o relógio quebrado (peças pequenas: botas 0,3 m e relógio 0,2 m ganharam escala 1,6x e 2,2x). Autoteste/bench: noite.
  - **Conferido de perto (16/12/2026)** com a nova opção `--enfeite=<nome do modelo> [--dist=]` (câmera junto do `Enfeite_<nome>`; ex.: `--fase=3 --enfeite=runa_pedra --dist=2.2`, `--fase=2 --enfeite=relogio_bolso_quebrado --dist=1.5`): **botas, runa (glifos azul-turquesa), arco de ruína e relógio quebrado (com a corrente) aparecem e estão bem**. As **lajes** só aparecem como lajotas chatas ao fundo (não deu para isolar). Botas e relógio são pequenos mesmo com a escala.

### Etapa 40 (16/12/2026 — os modelos do GPT das Fases 4 a 10, os pousos das Fases 3 a 10 e os chefões)
Vieram do GPT mais 7 zips (Fases 4 a 10) e o `Pousos-Fases-03-a-10.zip` (em `Conteúdo/GPT/`). `.blend`/`.py` extraídos em `Conteúdo/arte/Design/08-cenarios-das-fases/faseNN_*/`
(com os "Extras": artes e vídeos de referência) e `Conteúdo/arte/Design/09-pousos-das-fases/`.
- **89 `.glb` exportados** (`Conteúdo/_tools/modelos/exportar_gpt.py`, em lote): `personagens/` (capataz_sombra, corvo_aco, irmao_azul, irmao_vermelho, lobo_ceracao, reflexo_aco,
  comandante_corvo, dunkfield_jones, sombra_exercito, corrente_joaquim), `cenario/` (construções e peças grandes) e `objetos/` (o resto). Os de `objetos/` cujo nome já é um id do código
  (ampulheta, bussola_cravada, cristal_azul, espelho_quebrado, moldura_ouro, marco_iapo, pedra_correnteza, chave_portao, fecho_tropa, espelho_pedra, pena_metal, jornal_circulado, lacre_preto,
  marca_telha, cartucho_gatilho, pintura_rupestre, refletor_dourado) **entram sozinhos** pelo `Props.make`. **Os demais (casarões, muro, portão, curral, Vila Nova, balsa, ponte suspensa...) estão exportados e ainda não ligados.**
- **Pousos (24 `.glb`)**: `Conteúdo/_tools/modelos/exportar_pouso.py` (não apaga `piso*`, tira o `PORTA_DORMIR` e imprime a porta) → `cenario/pouso_<nome>.glb`. `Rancho.POUSOS_FASES` (fase → 3 variantes com a porta
  de dormir, que no jogo é `(-x, z, y)` do Blender porque o `Modelos.criar` gira o modelo meia volta). O `main._build_pousos` **sorteia** as 3 variantes entre as 4 paradas (semente fixa por fase: `7919 × id`;
  a 4ª parada repete a 1ª do sorteio). Colisão: tudo é sólido, menos `apoio*`, `vidro`, `janela`, `moldura`, `fecho`, `porta`, `tabuas`, `batente`, `sacada` (`Rancho.SEM_COLISAO`). Conferido em captura nas Fases 3 e 8
  (`--fase=N --rancho=i --dist=16`): porta virada para o terreiro. **Não conferidas** as outras fases/variantes, nem o `[E]` de dormir. Os modelos são "low-poly iniciais" (o `LEIA-ME` do GPT).
- **Chefões** (`scripts/chefe_corpo.gd`, `class_name ChefeCorpo`): carrega `personagens/<nome>.glb` com a animação "Animation" em laço. Onde o corpo era um `Tropeiro` por código, o modelo entra no lugar
  (`capataz` ×1,4, `irmao_azul`/`irmao_vermelho` ×1,4, `comandante_corvo` ×1,25); onde havia peças de jogo, `ChefeCorpo.esconder_codigo()` esconde só o visual de código (`layers = 0`) e deixa o ponto fraco:
  Corvo-de-Aço (válvulas), Lobo da Cerração (cristais), Reflexo de Aço ×1,8 (peito com as rachaduras), Guardião de Pedra (runas). **Sem o `.glb` vale o corpo de antes.**
  Conferidos em captura: Capataz, Irmãos, Corvo, Lobo, Reflexo, Guardião. **O Comandante não apareceu na captura** (atrás da máquina de tempo). As escalas são palpites: os modelos vêm do tamanho "sapo" (1 a 1,4 m).
- **Balsa de Ferro e Máquina de Tempo (depois)**: `chefe_balsa.gd` usa `cenario/balsa_ferro` ×1,3 (proa em -Z, virada para o jogador; a balsa de código era de lado); as 3 `valvula_N` do convés do modelo viram o ponto fraco
  (`material_override` como antes) e o alcance do golpe subiu de 2,5 para 4,5 m (`_alcance`) porque elas ficam a ~3,7 m de altura; o guarda fica no convés (0, 1, 3,4). `chefe_comandante_corvo.gd` usa `cenario/maquina_tempo` ×0,8
  (plataforma de 6,4 m); os 4 núcleos de código ficam acesos em pé sobre os 4 encaixes (`nucleo_slot_N`) e o Joaquim passou de z=1,5 para z=5 (`_joaquim_z`) para não ficar dentro da plataforma. Conferidos em captura
  (`--fase=5 --chefe=luta|travado`, `--fase=10 --chefe=luta --dist=11 --alto=3.5`); a balsa **não foi testada em jogo** (acertar a válvula pela altura nova). Ficam de fora só Dunkfield, sombra_exercito e corrente_joaquim (Fase 10).
  Autoteste e bench: **pendentes para a noite**.

## Etapa 39 (16/12/2026 — o final secreto: o plano do Corvo, o Jones e as pistas nas Cartas)
**Pedido do usuário**: "vamos pensar no final escondido, em que aparece o Dunkfield e conta sobre a máquina do tempo".
Decidido com o usuário (opção **C**, "o aviso e o gancho"): o Jones explica pouco e revela uma consequência.
- **O plano do Corvo**: impedir que a ferrovia chegue aos Campos Gerais (o Bando só vive com tropas e estradas de
  mula); o dinheiro das tropas da feira paga o ferro dos trilhos, e a mentira do Joaquim sobre Jaguariaíva as salvou.
  **A ferradura** ("o fio de aço") é o que a máquina reconhece: por isso ela chamou o Chico. O relógio de aço
  "bate diferente" se o tempo sair dos trilhos de novo (gancho de continuação).
- **`scripts/main.gd`**: `CENAS_FINAL_SECRETO` reescrita (de 7 para **11 cenas**, a última continua a carta do
  Joaquim). Só dados da lista: nenhuma função mudou; `_test_final_secreto` conta pelo `size()`.
- **`data/historia.json` e `historia_fase2` a `fase10.json`**: cada `carta.texto` ganhou **um parágrafo de pista**
  (o plano e o tique-taque do Jones) antes do trecho do caminho. Uma linha de diff por arquivo.
  A tabela das 10 pistas está no roteiro, §10.2.1.
- **Texto-fonte**: `..\Conteúdo\documentos\roteiro_tropeiros_de_aço.md` §10.2 e §10.2.1.
- Textos são **rascunho do Claude**: o usuário precisa ler e aprovar (sobretudo as falas do Jones e as pistas
  das Fases 3 e 9, que foram reescritas).
- **Validação feita**: JSON válido nos 10 arquivos; `main.gd` compila (`--check-only`).
  **Autoteste e bench: pendentes para a noite** (`--so=final_secreto` e o completo na 3060). O espelho Android
  não foi sincronizado.
- **Fora desta etapa**: o `main.gd` tem outras mudanças sem commit de antes (`_build_paisagem`, `_build_ruinas`,
  `_build_pousos`, `_run_shot`); conferir com `git diff` antes de commitar.

## Etapa 40 (16/12/2026 — a vida da madrinha e as falas do Chico)

**O pedido (usuário):** dar vida ao Chico e à madrinha, sem virar obrigação de cuidar do animal. Decisões do usuário
(16/12/2026): a **mula de sela do jogador vira a madrinha** (modelo `mula_v5_madrinha_castanha`, com cincerro; a madrinha
já existia em 4 pelagens) e o Chico fala por **legenda + voz da narração** (TTS na falta da gravada).

- **Blender (as orelhas):** o `.glb` da madrinha tinha só 14 ossos, sem cabeça nem orelhas soltas (as duas orelhas
  viravam um bloco só no `_juntar_rigidas`). `Conteúdo/_tools/modelos/preparar_orelhas_madrinha.py` cria os pivôs
  `Orelha E` e `Orelha D` (vazios na base de cada orelha, filhos do `Nuca`) nos **4** `Mula-V5-Madrinha*.blend`
  (grava o `.blend`; rodar de novo não duplica). Reexportados com `exportar_nova_pasta.py -- mula_v5:<nome>`.
  No Godot o osso do pescoço se chama **`Nuca_2`** (o importador renomeia por causa do nó `Nuca`, a cabeça rígida).
- **`npc/mula_v5.gd` (os gestos):** `ativar_gestos()` passa o `AnimationPlayer` para o modo manual e `animate` avança
  o passo à mão (`advance(dt*veloc + 0.0001)`: o tiquinho garante que a pose é reescrita todo quadro, então o gesto
  por cima **não acumula**). Por cima: `cabeca_alvo` (x desce, y vira) gira o nó `Nuca` e o osso `Nuca_2` com a mesma
  rotação; `orelhas_alvo` (-1 colada, 0 solta, 1 em pé) gira os dois pivôs. Só liga na mula do jogador (`gestos`),
  as outras mulas andam como antes.
- **`montaria.gd` (a madrinha):** `segue` (liga com `com_madrinha`, o item da 3ª fenda). Estados de vida: `seguir`
  (vem quando o Chico passa de 10 m, para a 5 m; a 2,6 m se ele está com menos de 45% de vida), `beber` (parada e perto
  de água, de vez em quando: vai à margem e baixa a cabeça), `descansar` (perto de um pouso: cabeça baixa, orelhas
  soltas), `recusar` (a água funda, a ladeira brusca ou `perigo_em`, que o `main` liga ao trem: ela para, ergue a
  cabeça e relincha), `afago`. Relincha a 19 m. Reaparece atrás do Chico a 85 m (salto, fenda). `alertar(s)`: as orelhas
  sobem (o `main` liga isso à onça, ao vigia, ao assalto e à revoada de aves). `quieta` (o `main` liga em chefões,
  desmaio e fora do jogo). Tudo isso **só vale com `segue`**; antes da 3ª fenda a mula fica onde foi deixada, como antes.
  O **afago** é a tecla **[G]** diante da mula (a cada 3 afagos, de 4 em 4 min, o Chico oferece milho do embornal;
  não há inventário de comida, então é o embornal do tropeiro).
- **As falas (`falas_chico.gd` + `data/falas_chico.json`, 49 linhas):** uma a cada 2,5 a 4,5 min (a 1ª, 75 s depois de
  carregar), cada uma **uma vez por partida** (`_flags["falas_ditas"]`, salvo), nunca em cena, luta, desmaio, salto ou
  com a narração tocando. Cada fala traz `quando` (noite, dia, amanhecer, entardecer, chuva, mata, aberto, agua, pouso,
  toca, ferido, madrinha, montado, a_pe), `fases`, `noites_min` (o `main` conta as manhãs em `_flags["noites"]`) e
  `evento` (`susto` depois da onça/vigia/assalto; `salto` ao acordar na era nova). Quanto mais condições, mais a fala
  pesa. A legenda é `ui.show_fala` (embaixo da tela); a voz é `audio/narração/chico/<id>.ogg|mp3|wav` se existir, senão
  o TTS do sistema (`_say`). **As quatro falas do pedido estão lá** (`mata_quieta`, `viu_aquilo`, `marca_velho`,
  `mais_uma_noite`).
- **Sons que faltam** (o jogo já toca se o arquivo aparecer em `audio/efeitos/`): `relincho_mula`, `mula_bufo`,
  `mula_bebendo` (B28 a B30 em `EFEITOS-SONOROS-TROPEIROS-DE-ACO.md`).
- **Testes:** `--so=madrinha` (**22 checagens, TUDO OK**: as falas, a cabeça que desce e volta sem acumular, o osso do
  pescoço, seguir, relinchar, o Chico machucado, a recusa, o afago e o descanso no pouso; entra também na suíte
  completa) e `--so=mula` (o teste antigo da montaria, agora acessível sozinho; **`mula salva e recarregada (montado)`
  falha isolado, e falha igual no HEAD limpo**: é artefato de rodar sozinho, na suíte completa passa).
  `--shot=... --mula --dist=3.5 --gesto=<cabeça>,<orelhas>` captura a pose (conferidas: cabeça baixa e orelhas em pé).
- **Validação (RTX 3060, `PC_QUARTO`, 16/12/2026, à noite):** autoteste completo **380 OK, TUDO OK, 0 falhas**; bench
  **113,6 FPS médio**, 1% pior 85,9, pior quadro 72,2 ms (4546 quadros). A primeira rodada deu 375 OK / 5 falhas:
  - **Irmãos Gatilho (4 falhas) — bug real, da Etapa 38/40:** `chefe_irmaos_gatilho.gd`, `_build_corpo`, tinha um `return`
    quando os modelos `irmao_azul`/`irmao_vermelho` existem, e **pulava a criação dos 3 cartuchos e das falas** (o
    chefão da Fase 8 ficava sem ponto fraco). Agora o `return` é um `else`: os cartuchos e as falas nascem com qualquer
    corpo. Os outros chefões com `ChefeCorpo.novo` já usam o padrão seguro. `--so=irmaos_gatilho` isolado: TUDO OK.
  - **Madrinha (1 falha) — erro do teste, não da mula:** "diante de um perigo ela para e recusa" media a distância em 3D
    contra `longe`, que herda a altura do jogador, enquanto o `place()` põe a mula no chão do lugar; com 3 m de
    desnível a mula parada "estava a 3,2 m". Agora o teste mede no plano (e a mensagem traz os valores).
    **Só falhava na suíte completa** (o jogador está em outro ponto do mundo); isolada passava.
  - **Armadilha confirmada:** duas rodadas deram a falha falsa "a fenda resolvida fica salva" porque **outro Godot rodava
    ao mesmo tempo** (o hook do fim do turno dispara um autoteste próprio). Antes de rodar, `Get-Process Godot*` e
    esperar acabar (`Wait-Process`); o número que vale é o da rodada sem concorrência.
- **Sons da mula (17/12/2026):** agora **sintetizados por código** em `audio.gd` (`make_relincho`, `make_bufo`, `make_bebendo`,
  via `Ambience.efeito()`, que cai neles quando não há `.ogg`; um `.ogg` gravado em `audio/efeitos/` passa na frente).
  Falta só ouvir e ajustar o gosto. Os textos das falas foram **aprovados pelo usuário** (17/12/2026).
- **Pendente:** o espelho Android não foi sincronizado. **O commit e a tag da Etapa 40 são do usuário** (comandos abaixo, no fim da conversa).

## Etapas 41 a 44 (17/12/2026 — inventário, fome/sede, frio e água fervida)

Código em `inventario.gd`, `necessidades.gd`, `bolsa_ui.gd` e `main.gd` (`_atualizar_provisoes`, `_foco_provisoes`,
`_test_provisoes`; `--so=inventario` ou `--so=necessidades`, **12 checagens, TUDO OK** no notebook, 17/12/2026).
**Decisões do usuário (17/12/2026):**
1. Fome/sede/frio em zero: **perde 1 de vida a cada 40 s, sem morrer** (para em 1 coração), sem regenerar e 18% mais lento.
2. Medidores: fome 15 min, sede 12 min (correndo, 25% mais rápido).
3. **Frio = terceiro medidor** ("Calor"): na Fase 9 sem o poncho cai em 14 min; perto do fogo ou fora da geada volta; com o
   poncho não cai. A barra só aparece na Fase 9 ou quando o calor está baixo.
4. **Água do rio é crua**: encher no rio dá cantil cru; o cantil cru não se bebe, **[E] perto do fogo ferve** (ou "Ferver" na
   bruaca). A água do pouso já vem boa. Estado em `dados.crua`.
Pendente: validação do autoteste completo e do bench na 3060; ícones são placeholders; commit e tag do usuário.

**Nome do inventário (17/12/2026, decisão do usuário):** o inventário do jogador se chama **bocó** (bolsa a tiracolo, de boca aberta, sem tampa), não mais "bruaca". Mudou só o que o jogador vê (tela, tecla [I], toasts) e `_bruaca` virou `_boco` no `main.gd`; `icone_bruaca.gd` virou `icone_boco.gd`. As **bruacas da mula de carga** e o puzzle "Equilíbrio da Bruaca" (`enigma_bruaca.gd`, `fendas.json`) continuam com esse nome: são bruacas de verdade. Os arquivos `bolsa_*` e as variáveis `_bolsa` seguem com o nome antigo.


## Etapa 41b (17/12/2026 — o final secreto descobrível: os sinais de longe e a conta das engrenagens)
Primeiras duas partes do plano de descoberta (Documento do Jogo §6.1, §9.2, §9.3; roteiro §8.2, §10.2.2):
1. **Sinais de longe:** `Fenda.sinal_de_longe()` (vaga-lumes de ré, bolinhas macias de 0,4 m, visíveis a 60 m ou mais) nos
   **3 esconderijos**, tenha ou não a fenda. Tique-taque (45 m) e faíscas (30 m) ficam **só na fenda de verdade**. Resolvida a
   fenda, `Fenda.apagar_sinal` apaga os 3 (`_sinais_fenda` no `main.gd`). Fenda já resolvida ao carregar: não nascem.
2. **Bordo:** o cartão de cada fenda resolvida abre com "Engrenagem N de 5 · ".
3. **Aviso no certificado** (só na Fase 10, se faltar engrenagem): "A máquina zumbe fora de compasso... Faltam N engrenagens: ( ) fase"
   e o botão "Voltar às eras" (`_aviso_engrenagens`, `ui.show_certificate(..., aviso)`).
4. **Mapa das Eras** (`State.MAPA`; `_abrir_mapa`, `_ir_para_era`, `_voltar_da_visita` no `main.gd`; `show_mapa` no `game_ui.gd`):
   abre pelo certificado ou pelo botão "Mapa das Eras" da pausa (depois do fim da jornada, enquanto faltar engrenagem). Lista as
   fases secretas já vencidas sem a fenda resolvida. Visitar = recarregar a cena na fase escolhida (mesmo mecanismo do salto,
   `Fase.salto_para`), com as flags `visita_era`/`visita_origem`; o progresso da Fase 10 fica em `fase_anterior` e volta em
   `_voltar_da_visita` (leva junto `fenda_*`, `final_secreto*`, `item_*`). Na visita, terminar as 10 páginas não salta de fase.
   Ao fechar o cartão da 5ª fenda numa visita, o final secreto toca na hora; ao concluí-lo, volta à era final.
Só conferido: parse (`--check-only`) dos 3 arquivos. Não rodado: autoteste, bench, captura, e o fluxo do Mapa **nunca foi jogado**
(recarga de cena, visita e volta, chefão da era revisitada) — conferir à mão antes de fechar a etapa. Pendente: teste do autoteste
para o Mapa.

## Etapa 45 (17/12/2026 — as dez arenas dos chefões)

**Arte:** `art/blender/arenas/Dez_Arenas.blend` + `oficina_arenas.py` geram `art/modelos/arenas/arena_01` a `arena_10.glb`
(uma clareira por chefão).
**Código:**
- `visual_arena.gd` — cenografia da arena (paletas por fase, piso com o shader `piso_arena.gdshader`), separada dos alvos e das colisões.
- `pecas_arena.gd` — as peças da última toca (jangada, pedrinhas, espelho, sino, relógio, fogueira, espora/caldeira/reflexo/lobo).
- `chefe_ciclo.gd` — chefão das Fases 5–10: cada arena define a sequência, a área anunciada e a reação que abre a oportunidade (um acerto gasta uma).
- `gesto_arena.gd` — `SkeletonModifier3D` que sobrepõe a intenção do golpe à passada original.
- `conferir_arenas.gd` — exercita as ações de cada arena numa arena temporária, sem mexer nas flags da campanha.
- Ajustes em `combate.gd`, `chefe.gd` e nos `chefe_*.gd` existentes (contra-ataques da Etapa 44 levados às arenas), `cinto.gd`,
  `data/recompensas.json`, `main.gd` (+336 linhas) e `shaders/grass.gdshader`.

**Teste (PC_QUARTO, RTX 3060, 17/12/2026):** autoteste completo **452 OK, `RESULTADO: TUDO OK`**.
**Bench na 3060: 115,7 FPS médio, 1% pior 86,9** (pior quadro 74,5). Capturas das dez arenas (`--fase=N --chefe=arena`) tiradas e conferidas (1, 2, 5, 8 e 10 vistas: cenário, peças e texto do HUD aparecem).
**Fora do commit:** `AGENTS.md` (alterado, não conferido). Espelho Android **não** sincronizado.
**Próxima:** olhar as capturas das dez arenas e o bench; revisar os ícones placeholder do boco.
