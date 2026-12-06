# Caminho das Tropas — notas para o Claude Code

Jogo em Godot 4.7.2 (GDScript), tudo gerado por código. O `LEIAME.md` descreve os arquivos.
A pasta fica no OneDrive e é aberta em dois PCs (notebook RTX 3050 e desktop RTX 3060).

## Rodar e testar (sempre depois de mudar código)

O Godot vem do winget (`winget install GodotEngine.GodotEngine`). O console fica em
`%LOCALAPPDATA%\Microsoft\WinGet\Packages\GodotEngine...\Godot_v4.7.2-stable_win64_console.exe`.

- Autoteste (sem janela): `godot_console --headless --path . -- --selftest` → precisa terminar em `RESULTADO: TUDO OK`.
- Desempenho: `godot_console --path . -- --bench` → FPS médio e 1% pior percorrendo a trilha.
  Referência (notebook RTX 3050, 1600×900): 68.7 médio / 52 no 1% pior antes da etapa 6; 68.5 / 52.5 depois dela.
- Capturas: ver `LEIAME.md` (`--shot=...`). Rode com Start-Process e tempo limite; o pipe direto pode travar.
- Antes de cada etapa grande: copiar o projeto (sem `.godot`) para `..\backups\etapaN-...`.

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
- Atenção: na versão Android (`..\caminho-das-tropas-android`) falta um botão de toque para
  "crouch" (agachar); o `sincronizar.py` de lá avisa.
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

## Próximas ideias (não pedidas ainda)
- Testar jogando se achar as tocas e passar pelos vigias ficou difícil ou fácil demais
  (`HIDDEN_RANGE` em `camp_site.gd`, `VIGIA_RANGE_*` em `perigos.gd`, distâncias em `gen_sites`).
- Tatu, seriema, veado-campeiro. Pegadas de onça na trilha como aviso.
