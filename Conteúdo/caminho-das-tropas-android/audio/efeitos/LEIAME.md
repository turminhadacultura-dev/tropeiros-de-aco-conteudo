# Os efeitos sonoros

Os efeitos são os **sons pontuais** do jogo: os passos, o sino, o tiro, o esturro da onça.
Hoje quase todos são **sintetizados em tempo real** por `scripts/audio.gd` (a classe
`Ambience`) — o código gera as ondas, e por isso soa "de videogame". Vários sons das fases
novas (a correnteza do Iapó, os tiros dos Irmãos Gatilho, a cascata da Fase 4) **não existem
de todo**: essas partes do jogo estão mudas.

**A lista completa do que baixar está em
`..\..\..\Conteúdo\documentos\EFEITOS-SONOROS-TROPEIROS-DE-ACO.md`** — com o nome exato do arquivo, o
que é o som, onde ele entra no jogo e a duração.

## Como colocar um efeito aqui

1. Baixe o som (a lista diz onde procurar). Prefira licença **CC0** ou **CC-BY**.
2. Coloque o arquivo baixado em `..\..\..\Conteúdo\_tools\audio\baixados\`, com o
   **nome exato** da lista (`passos_grama.wav`, `correnteza.mp3`...). O nome do arquivo
   é o que o script reconhece.
3. Rode o conversor, da pasta `..\..\..\Conteúdo\_tools\audio\`:
   ```
   python efeito_para_ogg.py
   ```
   Ele corta o efeito no comprimento da lista, passa para mono 22050 Hz e grava o
   `.ogg` **aqui nesta pasta**. Ele também diz **quais dos 64 ainda faltam**.
4. O Godot importa sozinho na próxima vez que rodar (`--import`, ou o `Jogar.bat`).
5. **Anote a fonte e o autor** — acrescente uma linha na tabela de crédito abaixo.

## Formato

**OGG Vorbis, mono, 22050 Hz.** O mono porque o som é posicional (`AudioStreamPlayer3D`) e
estéreo dobra o tamanho do APK sem mudar nada; os 22050 Hz porque é a taxa que o
`Ambience.RATE` já usa.

O conversor é `..\..\..\Conteúdo\_tools\audio\efeito_para_ogg.py` (Python: `soundfile`
decodifica, `libsndfile` grava o OGG — **escrevendo em pedaços**: gravar o arquivo de uma
vez derruba o libsndfile). Ele recusa um arquivo cujo nome não está na lista, para não
entrar um efeito errado por acidente.

## O que já está aqui (e o que ainda não está ligado)

Já convertidos, do acervo do projeto (sons do **PacDV**, que pedem crédito):

| Arquivo | Veio de | Onde entra |
|---|---|---|
| `correnteza.ogg` | `musicas/river-1.mp3` | a Fase 5 (a corredeira que se atravessa nadando) |
| `cascata.ogg` | `musicas/cachoeira-1.mp3` | a Fase 4 (a cascata que sobe) |
| `chuva.ogg` | `musicas/rain-6.mp3` | `chuva.gd` — as fases 2, 5 e 8 |
| `moncao.ogg` | `musicas/rain_3.wav` | a Fase 5 (a chuva da monção) |

**Os 4 estão ligados (Etapa 31, 09/12/2026)**, com `loop=true` no `.import` de cada um:
- `chuva.ogg` e `moncao.ogg` — `scripts/chuva.gd` toca o arquivo no lugar do chiado
  sintetizado (a Fase 5 usa `moncao`, as outras `chuva`; sem o arquivo, volta o sintetizado).
- `correnteza.ogg` — um `AudioStreamPlayer3D` no meio de cada canal (`scripts/corredeira.gd`).
- `cascata.ogg` — um `AudioStreamPlayer3D` em cada cascata (`scripts/cascata.gd`); o volume
  sobe com a água (−10 dB com o ar pesado, −1 dB com o ar leve).

**Chamados reais de fauna** (convertidos em 10/12/2026): `garca.ogg`, `curucaca.ogg`,
`quero_quero.ogg` e `esturro_onca.ogg`. A fauna das aves usa os arquivos posicionais
quando presentes e mantém os chamados sintetizados como reserva. A onça substitui o
esturro sintetizado pelo arquivo real quando presente. `passos_gelo.ogg` também está
pronto; entra na lista de efeitos assim que a travessia de gelo tiver chamada própria.

Todos passam por `Ambience.efeito("nome")` (`scripts/audio.gd`), que devolve `null` quando
o arquivo não existe. **Para ligar um efeito novo**: o mesmo caminho — `Ambience.efeito(...)`
no lugar do `make_*()` sintetizado, com o sintetizado de reserva. Som contínuo pede
`loop=true` no `.import`. O teste é `--selftest --so=efeitos` (rodar com `--fase=4` e `--fase=5`).

## Crédito

| Arquivo | Fonte | Licença |
|---|---|---|
| `correnteza.ogg`, `cascata.ogg`, `chuva.ogg`, `moncao.ogg` | PacDV Sound Effects | pede crédito |
| `garca.ogg` | Mundo de Cores — “Canto da Garça Maria Faceira” | verificar licença |
| `curucaca.ogg` | Osvaldo Scalabrini — “Canto da Curicaca” | verificar licença |
| `quero_quero.ogg` | Ave Natureza — “Quero-Quero vocalizando” | verificar licença |
| `esturro_onca.ogg` | Mundo Animal — “Onça-pintada ruge na selva” | verificar licença |
| `passos_gelo.ogg` | The Girl of the Super Sounds — “Sonido de hielo quebrándose” | verificar licença |

_(preencher quando baixar os da web)_
