# Tropeiros de Aço: O Caminho das Tropas — notas para o Claude Code

Jogo em Godot 4.7.2 (GDScript), tudo gerado por código. O `LEIAME.md` descreve os arquivos.
A pasta fica no OneDrive e é aberta em dois PCs (notebook RTX 3050 e desktop RTX 3060).

## Rodar e testar (sempre depois de mudar código)

O Godot vem do winget (`winget install GodotEngine.GodotEngine`). O console fica em
`%LOCALAPPDATA%\Microsoft\WinGet\Packages\GodotEngine...\Godot_v4.7.2-stable_win64_console.exe`.

- Autoteste (sem janela): `godot_console --headless --path . -- --selftest` → precisa terminar em `RESULTADO: TUDO OK`.
- Desempenho: `godot_console --path . -- --bench` → FPS médio e 1% pior percorrendo a trilha.
  Referência (notebook RTX 3050, 1600×900): 68.7 médio / 52 no 1% pior antes da etapa 6; 68.5 / 52.5 depois dela.
- Capturas: ver `LEIAME.md` (`--shot=...`). Rode com Start-Process e tempo limite; o pipe direto pode travar.

## Git (desde 06/12/2026)

Esta pasta é um repositório git próprio (remoto: `github.com/turminhadacultura-dev/caminho-das-tropas.git`).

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
  `mobile/sincronizar.py`. Não se edita lá.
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
  5. Enchente do Iapó: ciclo aleatório; por alguns minutos o vau fica intransponível e
     juntam-se mais tropeiros que o normal no pouso (como acontecia historicamente).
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
- [x] enchente do Iapó (`enchente.gd`), tropas param antes do vau, rodas de tropeiros esperando (`npc/espera.gd`)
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

## Etapa 8 (melhorias baratas da análise crítica: `..\Caminho das Tropas - Analise Critica de Game Design.md`)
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
- **Os textos do diário e a página do HTML** (`..\Caminho das Tropas - Documento do Jogo.md`)
      ainda podem falar de "achar a pintura na toca" — vale conferir e ajustar, para a história
      do jogo e o texto do diário contarem a mesma coisa.

## Etapa 12 (06-07/12/2026 — re-branding: Tropeiros de Aço)
O jogo agora se chama **Tropeiros de Aço: O Caminho das Tropas**. A marca e o texto novo
estão em `..\roteiro_tropeiros_de_aço.md`, que manda no que o jogador lê.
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
- **O que ainda é da Fase 2**: as 10 tocas, os desafios, o resgate e a escolta se repetem em
  cada fase; o que muda por fase é o **mundo** (semente, paleta, clima, densidade, placas).
  O conteúdo próprio de cada fase (o trilho, a locomotiva, o chefão) vem na Etapa 18.
- **O contador de páginas do diário zera a cada salto** (cada fase recomeça suas 10 páginas).
  Quando cada fase tiver a sua própria página, o contador passa a ser acumulado.
- **Para a próxima etapa**: as fases 4, 5, 7, 8 e 10 ainda não têm frase de salto escrita
  (o jogo mostra uma frase genérica); e a Etapa 15 (a Fase 1, Peabiru, como primeira era de
  verdade) vai precisar do `FASE_ATUAL` virando "a primeira fase", não a 2.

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
