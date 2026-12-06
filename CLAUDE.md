# Caminho das Tropas — mapa do workspace

Este arquivo é a porta de entrada. Ele diz **onde está cada coisa** e **como se trabalha**.
O detalhe técnico do jogo está em `caminho-das-tropas/CLAUDE.md` — **leia esse arquivo
também** antes de mexer em código (ele tem as decisões de design, os testes e o estado
de cada etapa).

## Onde está cada coisa

| Pasta / arquivo | O que é |
|---|---|
| `caminho-das-tropas/` | **O jogo.** Projeto Godot 4.7 (GDScript). Repositório git próprio, com remoto no GitHub. É a **fonte única da verdade**: todo o trabalho de código acontece aqui. |
| `caminho-das-tropas-android/` | Espelho para Android. **Não se edita à mão** — é gerado por `mobile/sincronizar.py` (que fica na pasta `-android`). Se precisar mudar algo, muda no jogo e sincroniza. |
| `Tropeiros de Aço - Documento do Jogo.md` | **A especificação do jogo novo** (06/12/2026). O que o jogo é, o que já existe, o que falta e em que ordem fazer. O código segue este documento. |
| `roteiro_tropeiros_de_aço.md` | O roteiro original do usuário (10 fases, saltos temporais, fendas, chefões, final secreto). A especificação acima é a versão dele transformada em plano de construção. |
| `backups/` | Cópias antigas de pasta, das etapas 0–10. **Substituídas pelas tags do git** — são arquivo morto e podem ser apagadas (foram reconstruídas no git em 06/12/2026). |

| `Caminho das Tropas - Documento do Jogo.md` | O documento de design do jogo: enredo, personagens, direção. **É o coração do projeto** — leia antes de propor qualquer mudança de conteúdo. |
| `Caminho das Tropas - Analise Critica de Game Design.md` | A lista de problemas e melhorias apontadas na análise crítica. Várias já foram resolvidas (etapas 8 e 9); o resto é a fila de trabalho. |
| `imagens/` | Material visual solto. |
| `_tools/` | Ferramentas e capturas soltas. |

## Git: a memória do projeto

O jogo está no repositório `https://github.com/turminhadacultura-dev/caminho-das-tropas.git`.

- **Uma etapa = um commit + uma tag.** Não se copia a pasta para `backups\`.
- Histórico reconstruído: `etapa0` … `etapa10b` (13 etapas) + `etapa10` (estado atual).
  Para ver uma etapa antiga: `git checkout etapa7` (dentro de `caminho-das-tropas/`).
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
2. **Antes de mudar:** ler `caminho-das-tropas/CLAUDE.md` (estado da etapa) e, se a
   mudança for de conteúdo, o `Documento do Jogo.md`.
3. **Depois de mudar, sempre:** rodar o autoteste (`--selftest`), o bench (`--bench`) e
   as capturas, como manda o `caminho-das-tropas/CLAUDE.md`. Comparar com o baseline
   (neste notebook o autoteste **já falhava em 7 testes** antes de qualquer coisa).
4. **Fechar a etapa:** atualizar `caminho-das-tropas/CLAUDE.md` com o que mudou,
   commitar e taguear.
5. **Não mexer** no `caminho-das-tropas-android/` na mão; e **não mexer** em
   `backups\` (é arquivo morto, só para consulta).

## Automação do Claude Code (`.claude/` nesta pasta)

- **`hooks/checar-sintaxe.ps1`** — depois de cada edição de um `.gd`, o Godot faz o parse
  do arquivo (0,2 s). Se não compilar, o Claude é avisado na hora.
- **`hooks/rodar-teste.ps1`** — no fim do trabalho, roda o autoteste do jogo (se algum
  `.gd` mudou) e compara com o baseline de **7 falhas**. Acima disso, barra e manda
  consertar. Pula sozinho se nada mudou.
- **`skills/etapa/SKILL.md`** — o ritual de fechar uma etapa: testar, conferir capturas,
  atualizar o `CLAUDE.md`, sincronizar o Android e **entregar ao usuário os comandos do
  git para ele digitar** (o Claude não commita nem publica sozinho).
- **`agents/revisor.md`** — revisor de GDScript: código morto, duplicação, funções
  grandes e problemas de Godot.

**Para instalar os hooks** (o Claude não pode escrever `settings.json` — proteção do
próprio Claude Code):

```powershell
cd "C:\Users\E.Brizola\OneDrive\Desktop\PROJETO"
Copy-Item .claude\hooks\ajustes-hooks.json .claude\settings.json
```

Depois, abra `/hooks` uma vez (recarrega a configuração) ou reinicie a sessão.

---

## Estado do repositório (06/12/2026)

- `caminho-das-tropas/` tem 16 commits e 15 tags (`etapa0`…`etapa10b` + `etapa10`),
  506 arquivos. **O push ainda não foi feito**: o `origin` está só em `6a34fed`.
  Para publicar: `git push origin main --tags` (de dentro de `caminho-das-tropas/`).
  Atenção: isso publica também os desenhos do usuário e os `.blend` — se o repositório
  for público, a arte original fica pública.
- Este repositório (`PROJETO/`) guarda o **workspace**: documentos, espelho Android e a
  pasta `.claude/`. A pasta do jogo é versionada no repositório dela (é um repositório
  aninhado, e o `.gitignore` da raiz a exclui).
- O autoteste roda com as mesmas **7 falhas do baseline** (vigia 2, salteador 1, onça 3,
  desmaio 1): nenhuma regressão depois da reconstrução do histórico.
- **Este notebook fica lento quando o OneDrive sincroniza** (o autoteste foi de 40 s
  para 394 s durante uma sincronização do `.git`). Se o jogo parecer travado, olhe o
  OneDrive antes de caçar bug no código.

## O que a máquina faz e o que o usuário faz

A máquina (Claude) cuida de código, modelos, testes, capturas e empacotamento.
O usuário cuida do que é **jogo**: o que é divertido, o que é crível em 1871, o que um
jovem de 12+ acha tedioso, e o visual dos desenhos. Nenhuma mudança de design entra no
jogo sem passar por ele.
