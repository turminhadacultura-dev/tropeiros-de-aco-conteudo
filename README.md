<div align="center">

# Tropeiros de Aço — *O Caminho das Tropas*

**Workspace do projeto: os documentos, o roteiro, as ferramentas e o espelho Android do
jogo de exploração 3D em primeira pessoa pelos Campos Gerais.**

[![Godot](https://img.shields.io/badge/Godot-4.7-478cbf?logo=godot&logoColor=white)](https://godotengine.org)
![Idioma](https://img.shields.io/badge/idioma-portugu%C3%AAs-b5764a)
![Documentos](https://img.shields.io/badge/documentos-markdown-3f6f4e)

</div>

---

<div align="center">
<img src="Conteúdo/imagens/capa-titulo.jpg" alt="Tela de título de Tropeiros de Aço" width="880">
</div>

> **O Bando do Corvo sequestra o velho tropeiro Joaquim e usa a Máquina do Tempo de Dunkfield
> Jones para reescrever a linha do tempo.** Chico Léguas segue os rastros do mestre fase
> após fase, atravessando dez épocas até a luta final no Cânion Guartelá.

Este repositório é o **workspace**: ele **não** guarda o código do jogo. O jogo vive no
repositório ao lado — [`tropeiros-de-aco`](https://github.com/turminhadacultura-dev/tropeiros-de-aco) —
e é a fonte única da verdade do trabalho de código. Aqui ficam o que é *conteúdo*, as
ferramentas e a memória escrita do projeto.

<div align="center">
<table>
<tr>
<td width="33%"><img src="Conteúdo/imagens/vale-aereo.jpg" alt="Vista aérea do vale"></td>
<td width="33%"><img src="Conteúdo/imagens/tropa.jpg" alt="A tropa de tropeiros"></td>
<td width="33%"><img src="Conteúdo/imagens/caminho-de-viamao.jpg" alt="O caminho de terra batida"></td>
</tr>
<tr>
<td align="center"><em>O vale de araucárias</em></td>
<td align="center"><em>A tropa na estrada de Viamão</em></td>
<td align="center"><em>O caminho</em></td>
</tr>
<tr>
<td><img src="Conteúdo/imagens/combate.jpg" alt="A luta contra o Zé Espora"></td>
<td><img src="Conteúdo/imagens/caminho-dos-trilhos.jpg" alt="A locomotiva na linha de ferro"></td>
<td><img src="Conteúdo/imagens/folha-de-rota.jpg" alt="A folha de rota impressa"></td>
</tr>
<tr>
<td align="center"><em>O combate</em></td>
<td align="center"><em>O Caminho dos Trilhos, 1901</em></td>
<td align="center"><em>A folha de rota</em></td>
</tr>
</table>
</div>

---

## 📂 O que tem aqui

| Pasta / arquivo | O que é |
|---|---|
| [`Conteúdo/documentos/Tropeiros de Aço - Documento do Jogo.md`](Conteúdo/documentos/Tropeiros%20de%20Aço%20-%20Documento%20do%20Jogo.md) | **A especificação do jogo.** O que ele é, o que já existe, o que falta e em que ordem fazer. O código segue este documento — quando o código e o documento discordarem, o documento ganha. |
| [`Conteúdo/documentos/roteiro_tropeiros_de_aço.md`](Conteúdo/documentos/roteiro_tropeiros_de_aço.md) | **O roteiro de produção.** A fonte do *texto*: marca, protagonista, carta, abertura, HUD, diário, as 10 fases, o conteúdo educativo e o checklist de registro pt-BR. A especificação é o plano de construção; este é o que o jogador lê. |
| [`Conteúdo/documentos/Tropeiros de Aço - Manual do Jogo.html`](Conteúdo/documentos/Tropeiros%20de%20Aço%20-%20Manual%20do%20Jogo.html) | O manual do jogo em HTML — para quem quiser ler as regras sem abrir o editor. |
| `Conteúdo/documentos/Caminho das Tropas - …` | Documentos do jogo **anterior**, só para consulta. Quem manda é a especificação do Tropeiros de Aço. |
| [`Conteúdo/caminho-das-tropas-android/`](Conteúdo/caminho-das-tropas-android/) | **Espelho para Android.** Não se edita à mão: é gerado por `mobile/sincronizar.py`, que lê de `../../Tropeiros de Aço`. |
| `Conteúdo/musicas/`, `Conteúdo/Fontes/` | Trilhas e fontes candidatas para o jogo. |
| `Conteúdo/documentos/pagina-do-projeto.html` | A página de apresentação do projeto. |
| `Conteúdo/_tools/` | Scripts e capturas soltas: a *oficina* do Blender, o gerador do manual, as prévias dos modelos. |
| [`CLAUDE.md`](CLAUDE.md) | **O mapa do workspace.** Onde está cada coisa, como se trabalha aqui, o estado das etapas e os números oficiais de teste. Comece por aqui. |
| `.claude/` | Hooks, skill de fechamento de etapa e o revisor de GDScript do Claude Code. |

---

## 🧭 Os dois repositórios

| Repositório | O que tem | Onde o trabalho acontece |
|---|---|---|
| [`tropeiros-de-aco`](https://github.com/turminhadacultura-dev/tropeiros-de-aco) | **o jogo** — código, dados, modelos `.glb`, desenhos e fontes do Blender | todo o trabalho de código |
| `tropeiros-de-aco-conteudo` *(este)* | **o workspace** — documentos, roteiro, ferramentas e o espelho Android | conteúdo e memória do projeto |

São dois repositórios git porque são coisas de naturas diferentes: o jogo é o produto, o
workspace é o ateliê. O histórico do jogo é **uma etapa por commit e uma tag**
(`etapa0` … `etapa29`): `git checkout etapa27` volta o jogo para aquele estado, e
`git diff etapa27 etapa28` mostra exatamente o que mudou.

O jogo é aberto em **dois PCs** (notebook RTX 3050 e desktop RTX 3060), os dois com OneDrive.
O `.gitattributes` normaliza as quebras de linha para não dar conflito.

---

## 🧪 Como se trabalha aqui

1. **Um objetivo por sessão.** O usuário pede uma coisa ("ligar as animações dos bichos",
   "gerar o APK com os modelos novos"), não uma lista.
2. **Antes de mudar:** ler o `CLAUDE.md` do jogo (estado da etapa) e, se a mudança for de
   conteúdo, o *Documento do Jogo*.
3. **Depois de mudar, sempre:** rodar o autoteste, o bench e as capturas. O baseline oficial
   (medido na RTX 3060) é **0 falhas**.
4. **Fechar a etapa:** atualizar o `CLAUDE.md`, commitar e taguear.
5. **Não mexer** no espelho Android à mão.

A automação do Claude Code mora em [`.claude/`](.claude/):

| Arquivo | O que faz |
|---|---|
| `hooks/checar-sintaxe.ps1` | depois de cada edição de um `.gd`, o Godot faz o parse do arquivo (0,2 s) — se não compilar, o aviso é imediato |
| `hooks/rodar-teste.ps1` | no fim do trabalho, pede o autoteste ao **PC de teste** e compara com o baseline |
| `skills/etapa/SKILL.md` | o ritual de fechar uma etapa: testar, conferir capturas, atualizar o `CLAUDE.md` e entregar os comandos do git |
| `agents/revisor.md` | revisor de GDScript: código morto, duplicação, funções grandes e problemas de Godot |

### O PC de teste

O autoteste e o bench rodam **no desktop (RTX 3060)**, não no notebook — é lá que a
máquina está livre e o número é estável. O pedido e a resposta viajam pelo OneDrive, em
arquivos, porque os dois PCs não se enxergam na rede.

| Onde | O quê |
|---|---|
| `TESTES-3060.bat` | roda no desktop; de duplo clique, fica de guarda atendendo pedidos |
| `.claude/testes/trabalhador.ps1` | o guarda: roda o Godot e grava a resposta |
| `.claude/testes/pedir.ps1` | o cliente: escreve o pedido e espera a resposta (roda em qualquer das duas máquinas) |

---

## 📱 O espelho Android

O Android é um **espelho gerado** da pasta do jogo, com o botão de agachar e o resto do
controle de toque adaptados:

```
python Conteúdo/caminho-das-tropas-android/mobile/sincronizar.py --apk
```

O script lê de `../../Tropeiros de Aço`, escreve o espelho e pode gerar o APK. As últimas
versões sincronizadas trouxeram as Fases 5 a 10 — com o autoteste **TUDO OK** e um APK de
111 MB.

> O espelho é sincronizado **quando o usuário pede**, não a cada etapa.

---

## 🎨 O jogo, em uma página

| | |
|---|---|
| **Nome** | Tropeiros de Aço: O Caminho das Tropas |
| **Gênero** | Aventura e exploração em primeira pessoa, com mistério, viagem no tempo e puzzles |
| **Público** | Jovens e adolescentes (12+) |
| **Contexto** | Os Campos Gerais do Paraná, do Pré-colonial ao século XX — e outras eras e dimensões |
| **Plataformas** | Windows (PC) e Android (celular) |
| **Motor** | Godot 4.7 (GDScript + shaders), quase tudo gerado por código |
| **Duração de um dia no jogo** | 40 minutos reais (1 hora do jogo = 100 segundos) |

As **dez fases**, cada uma com a sua semente, a sua paleta, o seu clima e o seu chefão:

| # | Fase | Ano | Época | O chefão |
|---|---|---|---|---|
| 1 | Caminho de Viamão | 1771 | Era dos tropeiros | Zé Espora |
| 2 | Caminho dos Trilhos | 1901 | Era ferroviária | Maquinista Caldeira |
| 3 | Caminho de Peabiru | 1701 | Passado ancestral | Guardião de Pedra |
| 4 | Furnas do Espelho | 1884 | Dimensão alternativa | O Reflexo de Aço |
| 5 | Corredeiras do Rio Iapó | 1935 | Convergência fluvial | A Balsa de Ferro |
| 6 | Muros de Capão Alto | 1760 | Eras das grandes fazendas | Capataz Sombra |
| 7 | Arenitos de Vila Velha | 1820 | Passado geológico | Corvo-de-Aço |
| 8 | Noite na Vila Nova de Castro | 1899 | Virada do XIX para o XX | Os Irmãos Gatilho |
| 9 | Bosque da Geada Negra | 1953 | Inverno dos Campos Gerais | O Lobo da Cerração |
| 10 | Paredões do Cânion Guartelá | 1871 | Clímax | Comandante Corvo |

---

## ✍️ Créditos

**Turminha da Cultura** — conceito, roteiro, desenhos e modelos 3D.

Feito com [Godot Engine](https://godotengine.org) 4.7.

---

## 🔒 Licença

© 2026 [turminhadacultura.com.br](https://turminhadacultura.com.br) — todos os direitos reservados. Criado por **Elton Brizola**.

**Todos os direitos reservados** — este repositório está no GitHub para consulta e para
mostrar o progresso, **não há licença de uso**. Os documentos, os textos do jogo, as
imagens e o espelho Android não podem ser copiados, modificados ou republicados sem
autorização do autor. O código do jogo tem a mesma licença, no repositório do jogo.

Jogar o jogo é livre. Para usar qualquer parte em outro trabalho, peça permissão — as
instruções estão no [`LICENSE.md`](LICENSE.md).
