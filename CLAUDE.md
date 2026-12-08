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

Dentro de `Conteúdo/`:

| Pasta / arquivo | O que é |
|---|---|
| `Tropeiros de Aço - Documento do Jogo.md` | **A especificação do jogo** (06/12/2026). O que o jogo é, o que já existe, o que falta e em que ordem fazer. O código segue este documento. |
| `roteiro_tropeiros_de_aço.md` | **O roteiro de produção** (reescrito em 06/12/2026, Etapa 12). A fonte do *texto*: marca, protagonista, carta, abertura, HUD, diário, as 10 fases, o conteúdo educativo e o checklist de registro pt-BR. A especificação é o plano de construção; este é o que o jogador lê. |
| `caminho-das-tropas-android/` | Espelho para Android. **Não se edita à mão** — é gerado por `mobile/sincronizar.py`, que lê de `../../Tropeiros de Aço`. **Está congelado**: decisão do usuário (07/12/2026) — o espelho só é sincronizado **no fim do projeto**, quando o jogo tiver as 10 fases jogáveis. |
| `musicas/`, `Fontes/` | Trilhas e fontes candidatas para o jogo (ainda não escolhidas). |
| `pagina-do-projeto.html` | A página de apresentação do projeto. |
| `Caminho das Tropas - …` (Documento, Análise Crítica) e `Criei o Caminho das Tropas, um.md` | Documentos do jogo **antigo**, só para consulta. Quem manda é a especificação do Tropeiros de Aço. |
| `_tools/` | Scripts e capturas soltas. |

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
3. **Depois de mudar, sempre:** rodar o autoteste (`--selftest`), o bench (`--bench`) e
   as capturas, como manda o `Tropeiros de Aço/CLAUDE.md`. Comparar com o baseline
   (neste notebook o autoteste **já falhava em 7 testes** antes de qualquer coisa).
4. **Fechar a etapa:** atualizar `Tropeiros de Aço/CLAUDE.md` com o que mudou,
   commitar e taguear.
5. **Não mexer** no `Conteúdo/caminho-das-tropas-android/` na mão.

## Automação do Claude Code (`.claude/` nesta pasta)

- **`hooks/checar-sintaxe.ps1`** — depois de cada edição de um `.gd`, o Godot faz o parse
  do arquivo (0,2 s). Se não compilar, o Claude é avisado na hora.
- **`hooks/rodar-teste.ps1`** — no fim do trabalho, roda o autoteste do jogo (se algum
  `.gd` mudou) e compara com o baseline de **7 falhas**. Acima disso, barra e manda
  consertar. Pula sozinho se nada mudou. **Os testes rodam no PC de teste** (o desktop
  RTX 3060), não no notebook — ver "PC de teste" abaixo.
- **`skills/etapa/SKILL.md`** — o ritual de fechar uma etapa: testar, conferir capturas,
  atualizar o `CLAUDE.md` e **entregar ao usuário os comandos do git para ele digitar**
  (o Claude não commita nem publica sozinho). **O passo de sincronizar o Android está
  desligado** — o espelho só é sincronizado no fim do projeto (10 fases jogáveis).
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

**Testado de ponta a ponta entre as duas máquinas (07/12/2026):** pedido criado no
notebook (`origem=DESKTOP-H09BTAR`) → respondido pela 3060 (`pc=PC_QUARTO`) →
**113 OK, 7 falhas** (vigia 2, salteador 1, onça 3, desmaio 1) — o baseline. No
notebook, com a máquina livre, o mesmo código deu **119 OK, 1 falha** (a da onça):
o número de falhas depende da carga da máquina, como está anotado na Etapa 14.

**O número de falhas do autoteste depende da máquina:** no notebook deu **1 falha**
com a máquina livre e **7 falhas** (vigia 2, salteador 1, onça 3, desmaio 1) com o
OneDrive sincronizando e a GPU ocupada — são os testes que dependem do ritmo do laço
headless (ver a Etapa 14 no `CLAUDE.md` do jogo). Por isso o limite do hook é **7** (o
pior caso) e o número que vale é o da **3060**, onde é estável: lá deu **7 falhas**
(vigia 2, salteador 1, onça 3, desmaio 1), exatamente o baseline.

Depois de reinstalar os hooks, abra `/hooks` uma vez (recarrega a configuração) ou
reinicie a sessão.

---

## Estado do repositório (07/12/2026)

- `Tropeiros de Aço/` tem 21 commits e 17 tags (`etapa0`…`etapa13`, `etapa15`, `etapa16`),
  no HEAD `751f602` (Etapa 16: a Fase 2, Caminho dos Trilhos). A **Etapa 16b** (o desafio
  da era da Fase 2 — a travessia da linha em 3 das 10 tocas, com o relógio de bolso achado
  na estação) está **no código, ainda sem commit**: o usuário é quem commita e tagueia.
  **O push está em dia** (07/12/2026): o `origin` está em `751f602`, com as 19 tags.
  Para publicar o que vier depois: `git push origin main --tags` (de dentro de `Tropeiros de Aço/`).
  Atenção: isso publica também os desenhos do usuário e os `.blend` — se o repositório
  for público, a arte original fica pública.
- Este repositório (`PROJETO/`) guarda o **workspace**: documentos, espelho Android e a
  pasta `.claude/`. A pasta do jogo é versionada no repositório dela (é um repositório
  aninhado, e o `.gitignore` da raiz a exclui).
- O autoteste roda com as mesmas **7 falhas do baseline** (vigia 2, salteador 1, onça 3,
  desmaio 1): nenhuma regressão depois da reconstrução do histórico. No notebook com a
  máquina livre são **1–5 falhas** (o número depende da carga: ver a Etapa 14 no
  `CLAUDE.md` do jogo). **O número que vale é o da RTX 3060.**
- **Este notebook fica lento quando o OneDrive sincroniza** (o autoteste foi de 40 s
  para 394 s durante uma sincronização do `.git`). Se o jogo parecer travado, olhe o
  OneDrive antes de caçar bug no código.

## O que a máquina faz e o que o usuário faz

A máquina (Claude) cuida de código, modelos, testes, capturas e empacotamento.
O usuário cuida do que é **jogo**: o que é divertido, o que é crível em 1871, o que um
jovem de 12+ acha tedioso, e o visual dos desenhos. Nenhuma mudança de design entra no
jogo sem passar por ele.
