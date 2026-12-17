# Tropeiros de Aço — mapa do workspace

Este arquivo é a porta de entrada. Ele diz **onde está cada coisa** e **como se trabalha**.
O detalhe técnico do jogo está em `Tropeiros de Aço/CLAUDE.md` — **leia esse arquivo
também** antes de mexer em código (ele tem as decisões de design, os testes e o estado
de cada etapa).

## Onde está cada coisa

Reorganizado em 07/12/2026: na raiz ficam só **o jogo**, **o conteúdo** e as ferramentas
do Claude Code.

| Pasta / arquivo | O que é |
|---|---|
| `Tropeiros de Aço/` | **O jogo** (era `caminho-das-tropas/`). Projeto Godot 4.7 (GDScript). Repositório git próprio, com remoto no GitHub. É a **fonte única da verdade**: todo o trabalho de código acontece aqui. |
| `Conteúdo/` | **Todo o resto**: documentos, roteiro, músicas, fontes, ferramentas e o espelho Android (ver abaixo). |
| `.claude/`, `TESTES-3060.bat` | Hooks, skill, revisor e a fila de testes do PC de teste. Ficam na raiz porque o Claude Code e o `.bat` procuram por eles aqui. |
| `README.md` | A página de apresentação do workspace no GitHub (fotos do jogo em `Conteúdo/imagens/`). O do jogo fica em `Tropeiros de Aço/README.md`. |

Dentro de `Conteúdo/`:

| Pasta / arquivo | O que é |
|---|---|
| `documentos/Tropeiros de Aço - Documento do Jogo.md` | **A especificação do jogo** (06/12/2026). O que o jogo é, o que já existe, o que falta e em que ordem fazer. O código segue este documento. |
| `documentos/roteiro_tropeiros_de_aço.md` | **O roteiro de produção** (reescrito em 06/12/2026, Etapa 12). A fonte do *texto*: marca, protagonista, carta, abertura, HUD, diário, as 10 fases, o conteúdo educativo e o checklist de registro pt-BR. A especificação é o plano de construção; este é o que o jogador lê. |
| `caminho-das-tropas-android/` | Espelho para Android. **Não se edita à mão** — é gerado por `mobile/sincronizar.py`, que lê de `../../Tropeiros de Aço`. Era congelado (decisão de 07/12/2026: só no fim do projeto), mas **foi sincronizado a pedido do usuário em 09/12/2026**, com as Fases 5 a 10: `python mobile/sincronizar.py --apk` → autoteste **TUDO OK** (rodado no PC do Android, não na 3060) e `build/TropeirosDeAco.apk` (111 MB). O APK antigo (`CaminhoDasTropas.apk`) e os logs velhos foram apagados. Agora se sincroniza **quando o usuário pede**. **Última sincronização: 10/12/2026**, com as Etapas 30 e 31 (a trilha das 10 fases e os efeitos de água/chuva): autoteste do espelho **TUDO OK** e `build/TropeirosDeAco.apk` (147 MB). **Cuidado:** não rodar o autoteste do espelho junto com outro (o hook do fim do turno dispara um): os dois usam o mesmo salvamento e dá a falha falsa "a fenda resolvida fica salva". |
| `musicas/`, `Fontes/` | Trilhas e fontes candidatas para o jogo (ainda não escolhidas). |
| `documentos/EFEITOS-SONOROS-TROPEIROS-DE-ACO.md` | **A lista dos efeitos sonoros para buscar na web** (09/12/2026). O que o jogo hoje *sintetiza* (37 sons, que soam "de videogame"), o que **não existe** (27 sons — as mecânicas e os 6 chefões novos, que estão mudos) e as 4 vinhetas de música que faltam. Cada linha com o nome exato do arquivo, o que é, onde entra e a duração. O usuário vai baixá-los para `Tropeiros de Aço/audio/efeitos/`. |
| `documentos/pagina-do-projeto.html` | A página de apresentação do projeto. |
| `documentos/Caminho das Tropas - …` (Documento, Análise Crítica) e `Criei o Caminho das Tropas, um.md` | Documentos do jogo **antigo**, só para consulta. Quem manda é a especificação do Tropeiros de Aço. |
| `_tools/` | Scripts e capturas soltas (inclui `extrair_textos_narracao.py`, que gera o `Roteiro de narração`; movido da raiz em 15/12/2026). |
| `arte/Design/`, `arte/Mula-D/`, `arte/Tropeiro-Sapo/` | Fichas de modelo, scripts e GIFs de construção da mula e do tropeiro-sapo (fontes da arte 3D). `Design/` guarda o `Inventario-3D.md`. |
| `documentos/ROTEIRO-DAS-TOCAS-POR-FASE.md`, `Roteiro de narração - …md`, `prompts-firefly-personagens.md` | Material de apoio de texto e prompts de imagem. |
| `formulario-teste/` | Página do formulário de teste. |
| `_historico/` | Worktree temporário (ignorado pelo git). |
| `_tools/audio/` | Os scripts da trilha: `mp3_para_ogg.py` (converte as MP3 de `musicas/` para OGG, em pedaços — gravar o arquivo de uma vez derruba o libsndfile) e `inventario_faixas.py` (duração, taxa e grupos de faixas de áudio idêntico) e `efeito_para_ogg.py` (converte um efeito baixado em `baixados/` para OGG mono 22050 Hz em `Tropeiros de Aço/audio/efeitos/` e diz quais ainda faltam). **Rode de fora da pasta `_tools/`**: o `inspect.py` de lá atrapalha o `import` do numpy. |
| `arte/personagens/<Nome>/` | **Um personagem por pasta.** Todo personagem novo entra aqui: o **Zé Espora** está em `personagens/Ze-Espora/` (scripts 1-Montar e 3-Exportar, `Ze-Espora-base.blend`, `Ze-Espora.blend`, `.glb` e `.png`). |
| `arte/animacoes/<grupo>/<Nome>/` | **Todas as animações e os arquivos de construção de cada bicho/chefão**, por grupo: `Chefoes/` (um por chefão; o **Zé Espora** está em `Chefoes/Ze Espora/` só com o passo 2-Animar e as ferramentas de conferir `Ver`/`ver.sh`; o personagem em si fica em `arte/personagens/Ze-Espora/`), `mixamo/` (os FBX), `MULAS/`, `Sapos tropeiros/`. Toda animação nova entra aqui. |
| `imagens/` | As fotos do jogo usadas no `README.md` do workspace (tiradas com o `--shot` do Godot). |

## Git: a memória do projeto

São **dois** repositórios:
- **O jogo** (`Tropeiros de Aço/.git`) → `https://github.com/turminhadacultura-dev/tropeiros-de-aco.git` (era `caminhodastropas`, renomeado em 07/12/2026).
- **O workspace** (`PROJETO/.git`, sem a pasta do jogo) → `https://github.com/turminhadacultura-dev/tropeiros-de-aco-conteudo.git` (era `caminho-das-tropas`, renomeado em 07/12/2026).

- **Uma etapa = um commit + uma tag.** Não se copia a pasta para backups.
- Histórico reconstruído: `etapa0` … `etapa10b` (13 etapas) + `etapa10` (estado atual).
  Para ver uma etapa antiga: `git checkout etapa7` (dentro de `Tropeiros de Aço/`).
  Para voltar ao estado atual: `git checkout main`.
- Para ver o que mudou entre duas etapas: `git diff etapa7 etapa8`.
- **O que está no git:** código, dados, modelos `.glb`, **desenhos do usuário** (`art/desenhos`)
  e **fontes do Blender** (`art/blender`: receitas `.py` e os `.blend`).
- **O que não está:** `.godot/` (cache), `build/` (EXE e APK), fotos de conferência da
  oficina (`art/blender/oficina/fotos/`), `*.blend1`.
- O projeto é aberto em **dois PCs** (notebook RTX 3050 e desktop RTX 3060), os dois com
  OneDrive. `.gitattributes` normaliza as quebras de linha para não dar conflito.

## Como se trabalha aqui

1. **Um objetivo por sessão.** O usuário pede uma coisa ("ligar as animações dos bichos",
   "gerar o APK com os modelos novos"), não uma lista.
2. **Antes de mudar:** ler `Tropeiros de Aço/CLAUDE.md` (estado da etapa) e, se a
   mudança for de conteúdo, o `Documento do Jogo.md`.
3. **Testes só quando o usuário pedir** (decisão de 16/12/2026). Depois de mudar código,
   **não** rodar autoteste, bench nem capturas por iniciativa própria: dizer o que mudou e
   oferecer o teste. Quando pedido, seguir o `Tropeiros de Aço/CLAUDE.md`. O baseline
   oficial atual na RTX 3060 é **0 falhas**.
4. **Fechar a etapa:** atualizar `Tropeiros de Aço/CLAUDE.md` com o que mudou,
   commitar e taguear.
5. **Não mexer** no `Conteúdo/caminho-das-tropas-android/` na mão.

## Automação do Claude Code (`.claude/` nesta pasta)

- **`hooks/checar-sintaxe.ps1`** — depois de cada edição de um `.gd`, o Godot faz o parse
  do arquivo (0,2 s). Se não compilar, o Claude é avisado na hora.
- **`hooks/rodar-teste.ps1`** — no fim do trabalho, roda o autoteste do jogo (se algum
  `.gd` mudou) e compara com o baseline de **0 falhas**. Qualquer falha nova barra e manda
  consertar. Pula sozinho se nada mudou. **Os testes rodam no PC de teste** (o desktop
  RTX 3060), não no notebook — ver "PC de teste" abaixo.
- **`skills/etapa/SKILL.md`** — o ritual de fechar uma etapa: testar, conferir capturas,
  atualizar o `CLAUDE.md` e **entregar ao usuário os comandos do git para ele digitar**
  (o Claude não commita nem publica sozinho). **O passo de sincronizar o Android está
  desligado** no ritual — o espelho é sincronizado só quando o usuário pede (a última vez: 09/12/2026).
- **`agents/revisor.md`** — revisor de GDScript: código morto, duplicação, funções
  grandes e problemas de Godot.

## PC de teste: os testes rodam no desktop (RTX 3060)

**Decisão do usuário (07/12/2026): o autoteste e o bench rodam só no desktop RTX 3060.**
O desktop é o `PC_QUARTO` (RTX 3060) — é onde o usuário trabalha e onde roda a sessão
do Claude Code dele. O notebook é o `DESKTOP-H09BTAR` (RTX 3050), onde roda outra
sessão do Claude Code.

**As duas sessões dividem a mesma pasta** (via OneDrive): cada uma pede o teste pelo
hook, e o guarda na 3060 atende qualquer pedido que chegue na fila. No desktop o
guarda é **local** (resposta em segundos); no notebook ele é **remoto** — a fila vai
pelo OneDrive, e a ida pode demorar **minutos** (já levou 11).

Como os dois PCs **não se enxergam na rede** (o desktop não responde a ping, SMB nem
SSH), o transporte é o **OneDrive** — a pasta do projeto é a mesma nos dois, então o
pedido e a resposta vão por arquivo:

| Onde | O quê |
|---|---|
| `TESTES-3060.bat` (raiz do PROJETO) | **Roda no desktop.** De duplo clique e ele fica de guarda, atendendo pedidos. Com `uma-vez`, faz uma rodada e sai. |
| `.claude\testes\trabalhador.ps1` | O guarda: fica de olho em `pedidos\`, roda o Godot (autoteste headless + bench com janela) e grava a resposta em `respostas\`. Reescreve o batimento a cada ~2 s — é o sinal de vida. |
| `.claude\testes\pedir.ps1` | O **cliente**: escreve o pedido e espera a resposta. Roda em qualquer das duas máquinas. `-SoSelftest` / `-SoBench` para escolher. |
| `.claude\hooks\rodar-teste.ps1` | O hook do Claude: em vez de testar aqui, **pede ao PC de teste**. Se o 3060 não estiver de guarda (batimento velho), avisa e não trava esperando. |

**O batimento tem o nome da máquina** (`batimento-<NOME-DO-PC>.txt`): com um nome só,
os dois PCs escreviam no mesmo arquivo e o OneDrive criava cópia de conflito
("batimento (2).txt"). Quem lê (o cliente e o hook) **ignora o batimento da própria
máquina** — um trabalhador rodado no notebook não conta como PC de teste — e vale o
mais recente dos outros.

**Para pedir um teste na mão** (a partir do notebook):

```powershell
cd "C:\Users\E.Brizola\OneDrive\Desktop\PROJETO"
powershell -NoProfile -File ".claude\testes\pedir.ps1" -SoSelftest
```

**No desktop, uma vez por sessão:** duplo clique em `TESTES-3060.bat` e deixar a janela
aberta. Sem isso, o notebook avisa que o PC de teste não está de guarda.

> Se o guarda foi aberto **antes** da troca do nome do batimento, ele ainda escreve
> `batimento.txt` (sem o nome da máquina). Isso funciona, mas é melhor fechar e abrir
> o `TESTES-3060.bat` de novo para ele pegar a versão nova.

**Cuidado com dois `.ps1`:** o PowerShell 5.1 **não** aceita um `+` no começo da linha
para continuar uma expressão dentro de um argumento de comando (dá "')' de fechamento
ausente"). Ponha o `+` no fim da linha anterior, ou use uma variável.

**Tempo limite:** o hook espera **1500 s** pela resposta, e o `timeout` do hook em
`.claude/settings.json` precisa ser maior que isso (está em **1800 s**; esse arquivo
é do usuário — o Claude não pode escrevê-lo). Os limites são folgados por dois
motivos: o OneDrive pode levar **minutos** para levar o pedido até o outro PC (já
levou 11), e o próprio autoteste **demora ~5 min** desde a Etapa 16 (o teste do trem
monta a linha de ferro inteira). O guarda dá ao Godot 1800 s antes de desistir.
**Reinstale os hooks** para o tempo novo:

```powershell
cd "C:\Users\E.Brizola\OneDrive\Desktop\PROJETO"
Copy-Item .claude\hooks\ajustes-hooks.json .claude\settings.json
```

**O pedido vai em arquivo, e às vezes o OneDrive engole:** o cliente reenvia o
pedido (um arquivo novo, mesmo id) a cada 120 s, enquanto o pedido não tiver sido
consumido — quando o PC de teste apaga o pedido, o OneDrive traz a exclusão de volta
e o arquivo some aqui. O guarda **pula** pedido repetido (se já existe resposta para
aquele id).

**Medição histórica, antes da correção do baseline (07/12/2026):** pedido criado no
notebook (`origem=DESKTOP-H09BTAR`) → respondido pela 3060 (`pc=PC_QUARTO`) →
**113 OK, 7 falhas** (vigia 2, salteador 1, onça 3, desmaio 1). No
notebook, com a máquina livre, o mesmo código deu **119 OK, 1 falha** (a da onça):
na época, o número de falhas dependia da carga da máquina, como está anotado na Etapa 14.

**Medição histórica:** no notebook deu **1 falha**
com a máquina livre e **7 falhas** (vigia 2, salteador 1, onça 3, desmaio 1) com o
OneDrive sincronizando e a GPU ocupada — são os testes que dependem do ritmo do laço
headless (ver a Etapa 14 no `CLAUDE.md` do jogo). A correção de 08/12 removeu essas
falhas de ritmo; o limite atual do hook é **0**.

Depois de reinstalar os hooks, abra `/hooks` uma vez (recarrega a configuração) ou
reinicie a sessão.

---

## Estado do repositório (15/12/2026)

- **Jogo integrado e publicado em 15/12/2026** (`origin/main` = `6d7658e`, tag `etapa33`): o merge do
  tropeiro-sapo novo do usuário (**Etapa 32b**, tag `etapa32` = `1228b81`, a revisão dos textos das tocas) com a
  **Etapa 33** (o Zé Espora a pé, o primeiro modelo com esqueleto/`AnimationPlayer`). Resolvido o conflito no
  `CLAUDE.md` do jogo (as duas seções chamavam-se "Etapa 32"; a do sapo virou "32b").
  **Pendente:** autoteste completo e bench da Etapa 33 na 3060 (só o `--so=chefe` foi rodado, no notebook);
  o **espelho Android não foi sincronizado** com as Etapas 32 a 33 (só quando o usuário pedir).
  Ficaram **de fora** do commit, por não terem sido conferidos: `project.godot` (o editor reescreveu o arquivo e
  tirou `directional_shadow/size=4096`; está guardado no `git stash`), `addons/ziva_agent/` e `CLAUDE-PC_QUARTO.md`.
- **Aviso do OneDrive:** o git falhou duas vezes com "Invalid argument" (índice e `logs/`). Foi ligado
  `windows.appendAtomically=false` nos dois repositórios; se voltar, esperar o OneDrive terminar de sincronizar.

## Estado anterior do repositório (09/12/2026)

- **Etapa 30 (09/12/2026) — a trilha das Fases 5 a 10, que estavam mudas** (commit `92df189`,
  tag `etapa30`; o `main` está **2 commits à frente** do `origin/main` e a tag ainda **não foi
  publicada** — o `push` fica a cargo do usuário): o `POR_FASE` do `scripts/musica.gd` só cobria as fases 1 a 4, então
  **as Fases 5 a 10 tocavam música nenhuma**. Agora há **39 faixas** (as 24 de antes + **15
  novas** convertidas das MP3 de `Conteúdo/musicas/`): 107 MB (era 66 MB). As 18 faixas
  antigas foram **renomeadas com `git mv` para o nome da música** (`f1_exploracao_1` →
  `trilha_exploracao_2`, etc.), para que a mesma faixa sirva a várias fases sem ser copiada.
  O `POR_FASE` cobre as **10 fases**; a `_test_musica()` do `main.gd` passou a checar os
  **10 momentos das 10 fases**. **Acompanha um bug corrigido**: os chefões das Fases 9 e 10
  usavam a chave `"title"` em vez de `"titulo"` — a barra de vida saía sem subtítulo.
  A **lista de efeitos sonoros** para o usuário buscar na web está em
  `Conteúdo/documentos/EFEITOS-SONOROS-TROPEIROS-DE-ACO.md` (37 sons sintetizados a trocar + **27 sons
  que não existem** — as mecânicas e os 6 chefões novos estão **mudos** — + 4 vinhetas);
  os arquivos baixados vão para `Tropeiros de Aço/audio/efeitos/` (OGG Vorbis **mono**,
  22050 Hz). O **espelho do Android não foi sincronizado** (só quando o usuário pedir).
  **Junto com ela, a limpeza da pasta do jogo** (342 MB: o clone aninhado `caminho-das-tropas/`,
  `build/`, `__pycache__`, `*.blend1`, as fotos da oficina e a nota vencida `CONTINUAR-AQUI.md` +
  `Continuar.bat`). **Número oficial na 3060: 344 OK, TUDO OK; bench 117,8 FPS.** Tag: `etapa30`.

- *(Histórico, 08/12/2026)* `Tropeiros de Aço/` estava no HEAD `fba78a1`, com a tag `etapa19b`. **A Etapa 19
  (a Fase 4, as Furnas do Espelho) está fechada** no commit `1cafbae`, com a tag
  `etapa19`; a trilha sonora está no commit `729b319`, com a tag `etapa19c`.
- **GitHub:** no estado atual, o `main` local da pasta do jogo coincide com `origin/main`;
  não há novo `push` pendente desta Etapa 19b. O último commit publicado localmente é
  `fba78a1` (`Etapa 19b: o Reflexo de Aco e a correcao do salto temporal`). Atenção:
  o push publica também os desenhos do usuário e os `.blend`; se o repositório for público,
  a arte original fica pública.
- **Licença (decisão do usuário, 09/12/2026): "continuar particular".** Os dois repositórios
  **continuam públicos** no GitHub, mas **sem licença de uso**: há um `LICENSE.md` em cada
  um ("Todos os direitos reservados") e uma seção *Licença* no fim dos dois `README.md`.
  Cobre o código, os modelos `.glb`, os `.blend`, os desenhos, as pinturas, os textos e a
  trilha. Jogar é livre; usar em outro trabalho, não — para isso, pedir autorização ao autor.
  **Não abrir mão disso sem o usuário pedir** (nada de MIT/CC-BY sem conversa).
- **Etapa 19 (08/12/2026) — a Fase 4 "Furnas do Espelho", sem o chefão**: a gravidade que
  oscila (ar leve/pesado num ciclo de 45 s), a **cascata que sobe** (o desafio da era, em 4
  tocas), os cristais, os 12 objetos novos, os 10 acampamentos da fase
  (`data/historia_fase4.json`) e o fim da fase sem o resgate do Joaquim. A Fase 4 ficou
  **pronta**, então o salto 3 → 4 existe; o **chefão (O Reflexo de Aço) fica para a Etapa 19b**.
  Autoteste da fase 4 (`--fase=4 --so=furnas`): **29 OK, TUDO OK** (rodado numa cópia
  isolada da etapa, para o número não depender de outra sessão na mesma máquina).
- **Etapa 19b (08/12/2026) — o chefão da Fase 4, "O Reflexo de Aço"**: a cópia sombria do
  Chico, que **copia o pulo do jogador**; as 3 rachaduras do peito de espelho só abrem
  enquanto ele está no alto, e o rebenque só alcança o peito se o jogador também estiver
  no alto (o que só acontece quando **o ar está leve**, a gravidade que oscila na era).
  Os 3 ataques: **Cópia**, **Estilhaço** e **Flutuação**. O desafio da era da Fase 4 (a
  cascata) saiu da última toca (`[1,4,6,9]` → `[1,4,6,8]`), que agora é a arena do chefão.
  Como a Fase 5 ainda não está pronta, a vitória fecha a jornada com o certificado
  "Tropeiro do Espelho" (virará o salto temporal quando a Fase 5 existir).
  **Estado atual**: a Etapa 19b está concluída e commitada no commit `fba78a1`, com a
  tag `etapa19b`. O `main` está limpo e coincide com `origin/main`; não há arquivos
  pendentes desta etapa no repositório do jogo.
- **Etapa 19d (08/12/2026) — a correção do salto temporal**: o usuário viu que, **depois
  de vencer o chefão e passar de fase, o jogador era teleportado para o FIM do caminho**
  da era nova (deveria entrar pelo começo). A causa: cada fase tem o seu mundo (semente
  própria), e o `_salvar_para_salto()` deixava no salvamento a `posicao`/`rumo` da fase
  anterior (a arena do chefão, no fim da trilha velha), que o `_load_progress()` restaurava
  na cena nova. Agora o salvamento guarda **de que fase é a posição** (`"posicao_fase"`) e
  a posição só é restaurada quando essa fase é a que está carregando — inclusive nos
  salvamentos antigos (sem a chave), que são reconhecidos pela seção `"fase_anterior"`.
  O autoteste ganhou a `_test_salto()` (7 checagens).
- **O número oficial (RTX 3060, 08/12/2026)**: o autoteste completo rodou lá com a correção
  e com a Etapa 19b: **234 OK, 7 FALHAS** — exatamente o **baseline** (vigia 2, salteador 1,
  onça 3, desmaio 1), nenhuma das 7 checagens novas do salto falhando. **Bench na 3060**:
  115,3 FPS médio. (O guarda da 3060 **estava** de pé nessa hora.)
- **Etapas 20 a 23 (08/12/2026) — as Fases 5 a 8 em construção (pasta do jogo, ainda
  SEM commit)**: o usuário escreveu, em outra sessão, o pacote inicial de cada fase —
  a Fase 5 (Corredeiras do Rio Iapó, com a **Balsa de Ferro**), a Fase 6 (Muros de Capão
  Alto, com o **Capataz Sombra**), a Fase 7 (Arenitos de Vila Velha, com o **Corvo-de-Aço**)
  e a Fase 8 (Vila Nova de Castro, com os **Irmãos Gatilho**): `data/fases.json` com as
  fases prontas, `data/historia_faseN.json`, os chefões novos (`scripts/chefe_*.gd`) e os
  testes `--so=iapo|capao|arenitos|vila_nova|balsa|capataz|corvoaco|irmaos_gatilho`.
  **Esta sessão cuidou da integração** (08/12/2026): a entrada e o rastro das Fases 5–7 no
  `props.gd`, a chave `"titulo"` dos chefões 5–8 no `chefes.json` (a barra saía sem
  subtítulo), o typo `FERRO_ESCuro`, e um **erro que impedia o jogo de compilar**
  (`props.gd`: a peça `jornal_circulado` da Fase 8 usava a variável `k` fora do laço).
  **A mecânica da era da Fase 5 foi trocada** — decisão do usuário: **nadar contra a
  correnteza** (a variante do pacote inicial era "a pedra firme quando o rio baixa"):
  o canal é cavado no terreno (`worldgen.abrir_corredeira`), o corpo boia
  (`player.nado`), a correnteza empurra (`player.correnteza`) e a travessia só vale
  nadando (`scripts/corredeira.gd`, teste `--so=correnteza --fase=5`, 12 checagens).
  **As Fases 6 e 7 ainda não têm a revisão do usuário**.
  **O número oficial foi medido na RTX 3060** (08/12/2026): o autoteste completo deu
  **337 OK, 7 FALHAS** — exatamente o **baseline** (vigia 2, salteador 1, onça 3,
  desmaio 1), sem nenhuma falha nova. No notebook, fase por fase: Fase 5 — 293 OK /
  6 falhas, Fase 6 — 291 OK / 8, Fase 7 — 286 OK / 13; são sempre os testes que
  dependem do ritmo do laço (vigia, salteador, onça, desmaio) e o **Guardião de
  Pedra** (que falha em bloco de 7 com a máquina ocupada).
  **Correção do baseline (08/12/2026):** o autoteste completo na RTX 3060 agora termina
  em **TUDO OK**. O teste de perigos aguarda o ciclo de processamento da IA, evita pontos
  dentro do raio de chegada das tocas e espera callbacks/tweens; o hook agora exige
  **0 falhas**.
  **Armadilha**: o `/tmp/full_fN.log` é compartilhado com a outra sessão — quando os
  dois Godot rodam ao mesmo tempo, as corridas ficam coladas no mesmo arquivo e
  appears falhas que já foram corrigidas. Leia só a **primeira** corrida (até o
  primeiro `RESULTADO`).
- **A revisão do GDScript achou um bug sério na Etapa 19** (o eco do cristal ressoava de
  pé no alto da coluna de água, sem subir no platô: o desafio era contornável) e mais
  alguns; **corrigido antes de fechar a tag**. O detalhe está na seção da Etapa 19 do
  `CLAUDE.md` do jogo.
- **Duas sessões no mesmo dia**: a outra (a trilha sonora) commiteou a Etapa 19 e a 19c
  juntas, às 11:01 — os dois commits e as duas tags estão certainos (`etapa19` = a Fase 4,
  `etapa19c` = a música), e o `main.gd` da tag `etapa19` **não** tem o código da música.
- **A Etapa 18 (o combate) e a 18d (a junção) estavam no repositório, mas não na pasta**: o
  `main` da pasta do OneDrive tinha ficado na Etapa 17b e o jogo rodava **sem os chefões**.
  Corrigido em 08/12/2026 com `git merge --ff-only etapa18` (fast-forward, sem conflito).
  **Cuidado**: depois de um merge que traz scripts novos com `class_name`, o cache de classes
  do Godot fica velho e o autoteste quebra com `Could not find type "Combate"` — **rode
  `godot_console --headless --path . --import` antes de testar** (o `Jogar.bat` já faz; o
  guarda de testes da 3060 foi corrigido para fazer também).
- **Não rodar dois autotestes ao mesmo tempo**: os testes que dependem do ritmo do laço
  headless (o Guardião de Pedra entre eles) falham quando a CPU está dividida.
- Este repositório (`PROJETO/`) guarda o **workspace**: documentos, espelho Android e a
  pasta `.claude/`. A pasta do jogo é versionada no repositório dela (é um repositório
  aninhado, e o `.gitignore` da raiz a exclui).
- **Baseline atual (08/12/2026):** o autoteste completo na RTX 3060 termina em **TUDO OK,
  0 falhas**; os sete casos antigos de vigia, salteador, onça e desmaio foram corrigidos.
  Resultados anteriores do notebook variavam com a carga; **o número oficial continua
  sendo o da RTX 3060.**
  **Na medição da Etapa 19 (08/12/2026), o autoteste no notebook deu 1 falha (a da onça)**.
  **O guarda da RTX 3060 não estava de pé** (batimento de 04:46): para o
  número oficial, abrir o `TESTES-3060.bat` no desktop e pedir o teste.
- **Histórico dos autotestes por fase**: a Fase 3 tem teste próprio (`--so=peabiru`); no
  notebook, deu **130 OK, 0 falhas**. **Antes da correção do baseline**, a Fase 1 deu
  131 OK e 1 falha (a da onça), e a Fase 2 teve 10 falhas pré-existentes (11 com o
  código antigo) — o vau do Iapó cai longe do pouso no mundo da Fase 2, que nunca foi
  testada de ponta a ponta. A correção fica para uma etapa própria.
  **Medições de 08/12/2026, também anteriores à correção do baseline** (com os chefões):
  Fase 2 — **154 OK, 17 falhas** (4 do Iapó, que na Fase 2 se chama "Castro"; as demais
  eram do baseline de ritmo); Fase 3 (`--fase=3`) — **169 OK, 0 falhas**; Fase 1 —
  **212 OK, 1 falha** (a da onça).
- **Este notebook fica lento quando o OneDrive sincroniza** (o autoteste foi de 40 s
  para 394 s durante uma sincronização do `.git`). Se o jogo parecer travado, olhe o
  OneDrive antes de caçar bug no código.

## O que a máquina faz e o que o usuário faz

A máquina (Claude) cuida de código, modelos, testes, capturas e empacotamento.
O usuário cuida do que é **jogo**: o que é divertido, o que é crível em 1871, o que um
jovem de 12+ acha tedioso, e o visual dos desenhos. Nenhuma mudança de design entra no
jogo sem passar por ele.
