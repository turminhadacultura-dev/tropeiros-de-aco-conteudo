# Tropeiros de Aço: O Caminho das Tropas

Exploração 3D em primeira pessoa por uma floresta de araucárias nos Campos Gerais.
**Caminho de Viamão**, 1871: a estrada das tropas que ia dos campos de Viamão (RS) à
feira de Sorocaba (SP), passando pelos pousos dos Campos Gerais. O bando do **Corvo**
levou o velho tropeiro **Joaquim** e o arrasta de toca em toca no meio da mata. Em cada
uma das dez tocas, Joaquim deixa escondidas uma página do diário e uma pintura da viagem
(ilustrações da Turminha da Cultura). O jogador começa com uma carta dele e segue as
pistas: cada página diz onde está a toca seguinte. Em cada toca cumpre um desafio,
descobre a pintura e recupera uma página. Na Toca do Corvo, monta a rota do Joaquim e o
liberta. Pensado para jovens e adolescentes (12+).

Feito em **Godot 4.7** (GDScript + shaders). Quase tudo é gerado por código: relevo,
árvores, grama, céu e sons.

## A abertura: a folha de rota

A tela de título é o **nome do jogo** (TROPEIROS / DE AÇO) e nada mais. O clique em
"Começar" **acende a folha de rota** — a capa de rota impressa que acompanha a tropa
(`folha_rota` em `data/historia.json`): portador, tropa, carga, destino (Jaguariaíva,
nove léguas), as instruções ao portador e as observações do capitão. É um formulário
burocrático de 1871, não uma narração: é a primeira coisa que o jogador lê, e o
começo do jogo.

## Como jogar

- **Jogar.bat**: abre o jogo.
- **Editar.bat**: abre o projeto no editor do Godot (dentro dele, F5 roda o jogo).

| Tecla | Ação |
|---|---|
| WASD / setas | andar |
| Shift | correr |
| Espaço | pular |
| C ou Ctrl | agachar / levantar (anda devagar e os vigias quase não veem) |
| E | pegar, olhar, escutar, descobrir a obra, descansar junto ao fogo |
| F | lanterna |
| R | assobiar para a mula vir (depois do 3º acampamento) |
| Tab ou J | diário do tropeiro: bordo, cartas, pistas, campo e pinturas |
| Esc | pausa (sensibilidade, volume, sair) |

O progresso é salvo sozinho a cada descoberta e a cada 30 s. A narração em voz alta
(voz do Windows em português) pode ser desligada na pausa.

## A mula

Ao completar o desafio do **3º acampamento** (O Riacho), os tropeiros emprestam uma mula
para a viagem. Ela aparece ao lado do jogador:

- olhar para ela e apertar **E** monta; montado, **E** desce;
- em cima dela: **W** anda, **A/D** viram (mula não anda de lado), **Shift** galopa (~11 m/s), **S** dá ré devagar;
- atravessa o riacho quase sem perder velocidade e acompanha a ladeira;
- quando fica para trás, **R** assobia e ela vem trotando até o jogador;
- onde ela ficou, e se o jogador estava montado, também é salvo.

Antes disso, **R** só avisa que ainda não há mula.

## O Caminho de Viamão

- Placas no começo e no fim do caminho (rumo a Itararé e Sorocaba).
- **Ranchos de pouso** de pau a pique com telhado de sapé, rancho aberto para as cargas,
  palanque e placa com o nome: Ponta Grossa, **Santana do Iapó** (na margem, antes do vau),
  Piraí e Jaguariaíva. Ficam em `POUSOS` no `scripts/main.gd` e são montados em
  `scripts/rancho.gd`. À noite acendem a lamparina.
- **Enchente do Iapó** (`scripts/enchente.gd`): de tempos em tempos (5 a 10 min de calmaria)
  o rio sobe barrento em ~40 s e fica cheio de 2,5 a 4 min. Cheio, a correnteza não deixa
  ninguém atravessar o vau. O pouso de Santana do Iapó fica ~50 m antes do vau: as tropas que
  sobem pousam no terreiro dele até a água baixar, e juntam-se duas **rodas de tropeiros**
  (`scripts/npc/espera.gd`) ao lado da casa e do galpão.
- **Notícias**: todo tropeiro que fala com o jogador traz uma notícia: história do
  caminho, a cheia do Iapó, ou boatos sobre o bando que às vezes contêm parte da pista.

## Encontrando as tocas do bando

As tocas ficam fundo na mata, a 55–95 m da trilha (a do rio, 38–58 m), cercadas de mato
fechado, sem picada aberta. Até serem achadas têm só brasa: sem chama, sem fumaça, sem
luz, e nada delas aparece a mais de 34 m. O jogo não aponta o caminho: quem acha a toca
é o jogador, lendo a pista. Mas ninguém fica perdido: só precisa andar mais.

- **carta e páginas do diário**: a carta (no começo) dá a pista do 1º pouso; a página
  achada com a pintura de cada pouso dá a pista do seguinte. A pista é calculada a partir
  do mundo (`_clue_long` em `scripts/main.gd`): trecho entre dois marcos, lado da trilha
  (nascente/leste ou poente/oeste), antes ou depois do vau, o rumo a seguir da fita e
  quantos passos. O rumo evolui com o que o jogador aprende: pela **bússola** nas tocas
  1–5, pelo **sol** (sol do meio-dia ao norte, nascente a leste) nas tocas 6–9, depois do
  desafio "Ler o Céu", e pelo **Cruzeiro do Sul** na toca 10, depois do "Céu do Sul". O
  painel do HUD volta a mostrar a sigla da bússola depois de 5 min de busca;
- **painel no canto da tela**: mostra o objetivo em uma linha, no formato da nota do
  tropeiro (a origem entre parênteses e o verbo primeiro); a pista inteira fica na aba
  **Pistas** do diário [Tab];
- **marcos de pedra**: numerados, a cada 100 m de trilha, do lado direito de quem vai para o norte;
- **fita vermelha**: marca a entrada do rastro. Mas há **14 fitas falsas** do Corvo, iguais,
  nunca no mesmo trecho e lado de uma verdadeira. Só a pista decide;
- **marcas de facão**: mourões com um X claro, a cada 7–12 m, da fita até a toca. Só
  aparecem a menos de 22 m. Das fitas falsas saem 2–3 marcas que não levam a nada;
- **bússola**: em cima, o destino e a distância em léguas ("Jaguariaíva — 9 léguas",
  contado pela trilha); embaixo, a tira de pontos cardeais do instrumento (N, L, S, O).
  Nunca marca a toca;
- **fumaça alta**: só sobe das tocas já encontradas (serve de referência na volta);
- **notícias**: quanto mais tempo o jogador procura a mesma toca, mais certeiras ficam
  (depois de 3 min, o lado e o marco; depois de 7 min, o marco, o lado e o rumo). Aos
  10 min aparece um lembrete de como ler a pista.

## O diário do tropeiro

O diário [Tab] é o caderno de bordo do **Chico**, e não mais a lista de páginas do
Joaquim. São cinco abas, cada uma com a sua voz:

| Aba | O que tem |
|---|---|
| **Bordo** | as anotações do Chico, datadas (uma entrada a cada avanço na caminhada) |
| **Cartas** | as páginas do Joaquim: papel dobrado, tinta antiga, com a pintura da viagem |
| **Pistas** | as direções que o Chico recebeu, com a fonte entre parênteses |
| **Campo** | o caderno de campo (os bichos) |
| **Pinturas** | as dez obras do Joaquim |

"**Novo**" é ícone e cor, nunca palavra: **!** verde na página que o jogador ainda não
abriu, **\*** laranja na página que dá a pista do esconderijo seguinte (e, no
visualizador, a frase em laranja *"Tem mais pra descer aqui."*).

## A história e os desafios

A história fica em `data/historia.json`: a `folha_rota` (a capa de rota da abertura),
a `carta` do começo, um capítulo por pouso
(narração, desafio, texto de conclusão, conquista, página educativa e a página do
`diario` do Joaquim), as anotações do `bordo` do Chico, o `resgate` e o final
(`final_completion`). No texto da carta e das páginas,
`{pista}` é trocado pela pista do pouso seguinte. O pouso *n* usa a obra *n* de `data/obras.json`.

| # | Toca | Desafio | Como funciona no jogo |
|---|---|---|---|
| 1 | A Partida | Rastro do Saque | achar sela, ferradura e saco de mantimentos |
| 2 | Terra Vermelha | Rastro de Bota | 5 pegadas de bota na trilha, perto da entrada do pouso |
| 3 | O Riacho | Água Boa | sapo na margem, libélula e peixe pulando no riacho |
| 4 | As Araucárias | Comida da Mata | 5 pinhões em volta do pouso |
| 5 | O Entardecer | Ler o Céu | olhar fixo para uma nuvem, o Sol e a araucária gigante |
| 6 | A Fogueira | Objetos Esquecidos | achar cuia, lampião e panela |
| 7 | Mata Fechada | Ouvido de Tropeiro | seguir o som do vento, do grilo e da gralha-azul |
| 8 | Sinais de Pedra | Sinais de Pedra | 2 pilhas de pedras e um marco antigo |
| 9 | A Noite Chegou | O Céu do Sul | olhar a Lua e o Cruzeiro do Sul (ao sul) e pegar 5 vaga-lumes |
| 10 | A Toca do Corvo | A Rota do Joaquim | pôr as 10 pinturas na ordem da viagem |

Os objetos não brilham: é preciso observar. Só depois de 2,5 min procurando sem achar
nada (`Challenge.SPARKLE_DELAY`) os que faltam ganham um brilho dourado, como dica. Se o desafio precisa da noite
(ou do Sol) e não é a hora certa, dá para **descansar junto ao fogo** e passar o tempo.
A obra do cavalete só pode ser descoberta depois do desafio. Os tipos de desafio
reconhecidos estão em `scripts/challenge.gd`; um objeto desconhecido vira um caixote.

## Bichos e perigos

**Vida**: 5 corações (canto superior direito). Voltam devagar sozinhos, depressa perto de
um rancho de pouso e de uma vez ao descansar junto ao fogo. Sem vida, o jogador desmaia e
acorda no rancho mais perto, umas horas depois (nunca perde o progresso).

| Bicho / perigo | Onde | O que faz |
|---|---|---|
| Garça-branca | beira das lagoas e do riacho, no raso | voa para outra margem quando alguém chega perto (agachado dá para chegar mais) |
| Curucaca | bandos de 3 no campo aberto | o bando todo levanta voo gritando "curucacá" |
| Quero-quero | casais com ninho no capim, perto da estrada | grita quando alguém se aproxima; perto do ninho dá rasantes: o 1º só raspa, os outros bicam (−1) |
| Jararaca | capim e beira da mata; algumas no rastro das tocas | levanta a cabeça e chia a 6 m; a menos de 1,7 m dá o bote (−1 e fica lento 25 s). Não ataca quem está montado |
| Marimbondo | casas de papel em galhos secos, na mata | chegando perto (ou passando correndo) o enxame persegue e ferroa (−1 a cada 1,8 s). Desiste depois de 14 s, longe da casa ou se o jogador pular na água |
| Salteador do Corvo (poncho vermelho) | 4 na beira da estrada, o primeiro logo depois do vau do Iapó; nenhum antes | vigia a estrada a ~12 m dela; como o vigia, mas desconfia mais devagar. Quem é pego leva um empurrão (−1), sem voltar pela estrada; se estava montado, cai e a mula foge uns 30 m para trás. Agachado na estrada, passa. Some quando a toca seguinte a ele é achada |
| Onça-pintada | 4 na mata fechada, longe do começo | de dia dorme no mato e foge de gente. De noite esturra e segue o jogador por trás, chegando mais perto (mais devagar com a lanterna acesa). Encarada por 1,2 s, desiste e foge; se chegar a 3 m pelas costas, dá o bote (−2). Não chega perto de quem está montado nem dos pousos |
| Vigia do Corvo | rondando as tocas 4 a 10 ainda não achadas | vê num cone de ~53°: 19 m de dia, 9 m de noite, 28 m se a lanterna estiver acesa; agachado, metade. Troncos e moitas tapam a visão. Se a desconfiança (👁) enche, pega o jogador (−1) e o larga na fita da estrada. Quando a toca é achada, ele foge |

**Caderno de campo**: olhar fixo por 1,5 s para cada um dos 6 bichos (garça, curucaca,
quero-quero, jararaca, marimbondo, onça-pintada) anota no caderno, com um texto sobre ele. Completo, dá a
conquista **Naturalista** 🪶. O caderno aparece no diário [Tab]. Arquivos: `scripts/fauna.gd`
(aves) e `scripts/perigos.gd` (cobras, marimbondos, vigias, salteadores, onças).

**Ciclo do dia**: 1 hora do jogo = 100 s reais, então um dia inteiro dura 40 min
(`SECONDS_PER_HOUR` em `scripts/day_cycle.gd`).

## O final

Na toca 10, as pinturas são montadas na ordem da viagem só pelas imagens, sem os títulos.
Depois da última pintura, o jogador acha o **Joaquim amarrado** (texto `resgate`) e precisa
**levá-lo até o Pouso de Jaguariaíva**, ~320 m de volta para o sul pela estrada, antes do
Corvo (`_start_escort`, `_update_escort` em `scripts/main.gd`). O Joaquim segue o jogador e
comenta o caminho; se ficar a mais de 35 m, alcança por um atalho. Os salteadores da estrada
voltam a vigiar durante a escolta. No pouso há uma roda da tropa da Dona Firmina; ao chegar,
o Joaquim avisa e vem o certificado com o desfecho (o bando cai na armadilha, e o moço do bando
vira tropeiro aprendiz). Um jogo salvo no meio da escolta volta com o Joaquim ao lado.

## A fenda oculta

Em cinco fases o Corvo deixa para trás um **rasgo no tempo**: uma fenda que só se
vê de perto (`scripts/fenda.gd`). Ela fica escondida em **um de três lugares
possíveis** — sorteado pela semente da fase, então é sempre o mesmo entre
partidas — e só aparece quando o jogador chega perto e olha. De longe ela se
denuncia por pistas sutis: um **tique-taque abafado** (um relógio que não está
ali), faíscas azuladas na folhagem e vaga-lumes voando de ré.

A fenda só existe na fase se o **enigma** dela já estiver pronto
(`data/fendas.json`, campo "pronto"): hoje é a **Fase 1 (Caminho de Viamão)**,
com o *Equilíbrio da Bruaca*.

O **[E]** na fenda leva à **Dimensão dos Puzzles** (`scripts/dimensao.gd`): um
espaço suspenso entre eras, com engrenagens de latão flutuando, neblina dourada
e fragmentos de mapas antigos. **O tempo da fase fica parado** lá dentro, e a
volta é no mesmo lugar e na mesma hora.

O enigma da Fase 1 é o **Equilíbrio da Bruaca** (`scripts/enigma_bruaca.gd`): a
cangalha está num cavalete e funciona como balança, com uma bruaca de couro de
cada lado. No couro estendido estão as cargas (sal, charque, ferramentas, a
panela, a rapadura). Toque numa carga para pegar e toque numa bruaca para pôr.
O peso **não aparece**: a cangalha pende para o lado mais pesado, e é olhando
para ela que se acerta — a carga tem de ir **igual dos dois lados**, senão a
mula manca.

Resolvido, o rasgo se fecha e o jogador ganha um **cartão de curiosidade** (que
vai para o Bordo do diário) e uma **dica extra** (que vai para as Pistas).

## O Corvo

O chefe do bando se faz sentir sem aparecer:
- **bilhetes pregados com faca** num mourão perto das tocas 4, 6 e 8 (`BILHETES` em
  `scripts/main.gd`), cada vez mais ameaçadores; lidos ao chegar perto, depois de achar a toca;
- **assobio do Corvo** (`Ambience.make_corvo_whistle`) ecoando na mata de noite, depois da
  4ª toca, longe dos pousos;
- os tropeiros **comentam o progresso** do jogador (`_fala_progresso`): o Corvo está
  nervoso, perguntou por você, um moço do bando pediu água...

A página educativa de cada toca não aparece mais no painel da recompensa: fica guardada
com a pintura, no diário [Tab].

## Tropas

Duas tropas percorrem a trilha em sentidos opostos: a do Seu Bento (guia a pé, madrinha, quatro cargueiras
e um cavaleiro na retaguarda) e a da Dona Firmina (guia montado na frente). A composição, o ponto de
partida e o sentido ficam em `_build_caravans()` no `scripts/main.gd`. As falas ficam em `FALAS` no
`scripts/npc/caravan.gd`.

### Pouso noturno das tropas

Quando a noite cai, cada tropa faz um **pouso curto** (uma vez por noite):

1. se há um rancho de pouso a até ~32 m à frente, vai até ele e pousa no terreiro; se não há nenhum adiante, procura um lugar plano, seco e aberto a ~10 m da trilha (longe das tocas);
2. sai da fila: as mulas vão para a corda de amarrar, dos dois lados; quem vinha montado desce;
3. acende o fogo (chamas, faíscas, fumaça, luz tremulando, estalos) e os tropeiros sentam em troncos em volta, de frente para a trilha;
4. ali eles têm falas próprias ("Senta aí, vivente! O café já está passando.");
5. depois de ~75 s (≈ 45 min do relógio do jogo), ou se amanhecer, apagam o fogo (fica a brasa), montam, voltam à fila e seguem viagem.

## Editar as obras

Os textos ficam em `data/obras.json`: título, texto e, se quiser, uma `placa` de madeira
no acampamento. A ordem do arquivo é a ordem em que os pousos aparecem na trilha.
As imagens ficam em `art/`. Para trocar uma obra, substitua o `.jpg` (de preferência
com no máximo ~1280 px) ou aponte `arquivo` para outro. Com mais ou menos itens no JSON,
o jogo cria a mesma quantidade de pousos.

## Trocar o visual com modelos do Blender

As peças do jogo podem ser trocadas, uma de cada vez, por modelos feitos no Blender.
Veja `art/modelos/LISTA.md`: nomes dos arquivos, tamanhos e regras. Os desenhos de referência ficam em
`art/desenhos/`. Os arquivos `.blend` ficam em `art/blender/`: comece pelo `MODELO-BASE.blend` e exporte
com o script `exportar_para_o_jogo.py` que vem dentro dele.

Todas as peças já estão ligadas no jogo (as que faltavam foram ligadas em 05/12/2026). A única exceção
é o **capim do campo**: ele continua com o tufo fino feito por código, porque o modelo
(`art/modelos/vegetacao/capim.glb`) é um tufo de lâminas largas, que no campo inteiro (26 mil
instâncias) fica pesado. O modelo é usado no objeto "vento" e no capim dourado.

## Como funciona

| Arquivo | O que faz |
|---|---|
| `scripts/worldgen.gd` | Vale estreito e comprido (384 × 2560 m) de sul a norte: encostas de mata, lagoas, riacho com vau, trilha em spline Catmull-Rom (~2,5 km) com terreno aplainado, tocas do bando fundo na mata, ranchos de pouso |
| `scripts/terrain_builder.gd` | Malha em 6 × 40 blocos, colisão HeightMapShape3D, água |
| `scripts/flora.gd` + `mesh_buf.gd` | Geração procedural das araucárias (candelabro e jovem), arbustos, pedras, capim |
| `scripts/vegetation.gd` | Distribui ~milhares de instâncias em MultiMesh por célula, com LOD por distância e colisão nos troncos; guarda as moitas para tapar a visão dos vigias |
| `scripts/qualidade.gd` | Perfis de qualidade (baixa/média/alta): quem escolhe, o que cada um muda e os ajustes para o OpenGL |
| `scripts/fauna.gd` | Garças, curucacas e quero-queros (modelos, voo, ninhos, rasantes) |
| `scripts/perigos.gd` | Jararacas, marimbondos e vigias do bando do Corvo |
| `shaders/grass.gdshader` | Grama 100% na GPU: lê altura e máscaras de texturas, vento em rajadas, o jogador amassa o capim |
| `shaders/sky.gdshader` | Céu dinâmico: crepúsculo, nuvens, estrelas cintilantes, lua |
| `shaders/water.gdshader` | Água com cor por profundidade e espuma na margem |
| `shaders/water_simples.gdshader` | Versão da água sem textura de profundidade (para o OpenGL, que não tem) |
| `scripts/day_cycle.gd` | Sol e lua (hemisfério sul), neblina volumétrica, luz ambiente (1 h de jogo = 100 s) |
| `scripts/challenge.gd` | Desafio de cada acampamento: cria e posiciona os alvos, foco, olhar fixo, progresso |
| `scripts/props.gd` | Objetos dos desafios gerados por código (sela, pinhão, sapo, gralha-azul, marco...) |
| `scripts/modelos.gd` | Encaixe dos modelos do Blender: se `art/modelos/<grupo>/<nome>.glb` existe, o jogo usa o modelo; senão, a peça feita por código. Lista das peças em `art/modelos/LISTA.md` |
| `scripts/camp_site.gd` | Pouso: fogueira com partículas e luz tremulando, barraca, cavalete com pano que cai |
| `scripts/npc/caravan.gd` | Tropas na trilha (e o pouso noturno curto): o guia segue um alvo que corre pela trilha (pela "mão" direita, para tropas que se cruzam passarem lado a lado), a fila segue o rastro dele, para diante do jogador, descansa e volta nas pontas |
| `scripts/montaria.gd` | A mula do jogador: parada, vindo ao assobio ou montada (presa ao jogador, inclinando na ladeira) |
| `scripts/npc/mule.gd`, `tropeiro.gd`, `rig.gd` | Mulas e tropeiros sapo montados por peças, com passada procedural, cabeça que acompanha o jogador, lampião à noite e balões de fala |
| `scripts/audio.gd` | Vento e grilos sintetizados em tempo real; passos, cascos, cincerro, assobio e fogueira gerados por código |
| `scripts/game_ui.gd`, `compass.gd` | Título, folha de rota, HUD com bússola em léguas e painel de objetivo, diário de tropeiro em cinco abas, narração, medalha, visualizador, montagem das memórias, pausa, certificado |
| `scripts/main.gd` | Orquestra tudo, estados do jogo, salvamento, autoteste e capturas |

## Gerar o EXE (para compartilhar e testar)

Dois cliques em **`GerarEXE.bat`** e o jogo vira um arquivo só:
`build\TropeirosDeAco.exe` — dá para mandar por e-mail, pendrive ou Google Drive
e rodar em qualquer Windows.

O que o script faz (`gerar_exe.py`, se quiser chamar na mão):

1. acha o Godot 4.7;
2. instala os **export templates** do Windows, se faltarem (baixa do GitHub, 1,3 GB
   **só na primeira vez**; depois fica instalado e o EXE sai em menos de um minuto);
3. importa o projeto (para os modelos do Blender virarem recurso de verdade);
4. roda o autoteste (só avisa se algum teste falhar);
5. exporta o EXE com o jogo inteiro dentro (`embed_pck`).

```
GerarEXE.bat             # gera o EXE
GerarEXE.bat --testar    # gera e ainda abre o EXE numa captura de tela
GerarEXE.bat --basico    # gera também a versão "PC básico" (OpenGL)
python gerar_exe.py --sem_teste   # pula o autoteste
```

O preset fica em `export_presets.cfg` (platforma "Windows Desktop", 64 bits).

## PC mais fraco: os perfis de qualidade

O jogo tem três perfis de qualidade e **escolhe sozinho**, sem o jogador ter que
adivinhar nada:

| Perfil | Quando entra | O que muda |
|---|---|---|
| **baixa** | o PC não tem Vulkan (o Godot cai no OpenGL) | capim mais ralo, menos árvores, sem sombra, sem brilho, sem SSAO, 72% da resolução, água simples |
| **media** | renderizador "mobile" (celular) | capim médio, 85% da resolução |
| **alta** | PC com Vulkan (Forward+) | tudo ligado, 100% da resolução |

Como o perfil é escolhido:

- **O renderizador manda.** Se o Windows não conseguir rodar o Vulkan, o Godot
  cai sozinho no OpenGL 3.3 e o jogo entra no perfil "baixa". Não precisa
  instalar nada.
- **O jogador pode escolher** na pausa (Esc): Auto / Baixa / Média / Alta. A
  escolha fica guardada e vale para as próximas vezes.
- **O jogo se corrige sozinho:** se o PC não chegar a 24 quadros por segundo,
  a qualidade baixa um degrau (e avisa com um aviso na tela).

No OpenGL o perfil "baixa" é o teto: mesmo pedindo "alta" na pausa, o jogo fica
no leve e avisa, porque o renderizador não dá conta do resto (a água e o
capim também usam versões simplificadas do shader, porque o OpenGL não tem
textura de profundidade).

O código de tudo isso está em `scripts/qualidade.gd`.

## Ferramentas de desenvolvimento

O console do Godot fica em `%LOCALAPPDATA%\Microsoft\WinGet\Packages\GodotEngine...\Godot_v4.7.2-stable_win64_console.exe`.

```
# Autoteste (anda, colide, descobre obra, salva) – sem janela
godot_console --headless --path . -- --selftest
godot_console --headless --path . -- --selftest --so=chefe   # só o teste do combate (Etapa 18)
godot_console --headless --path . -- --selftest --so=caldeira [--fase=2]   # só o teste do Maquinista Caldeira (Etapa 18b)
godot_console --headless --path . -- --selftest --so=guardiao [--fase=3]   # só o teste do Guardião de Pedra (Etapa 18c)
godot_console --headless --path . -- --selftest --so=furnas --fase=4   # só o teste das Furnas do Espelho (Etapa 19)
godot_console --headless --path . -- --selftest --so=balsa --fase=5      # só o teste da Balsa de Ferro (Etapa 20)
godot_console --headless --path . -- --selftest --so=correnteza --fase=5  # só o teste da corredeira (a natação e a correnteza)
godot_console --headless --path . -- --selftest --so=capao --fase=6      # só o teste da Fase 6 (Etapa 21)
godot_console --headless --path . -- --selftest --so=capataz --fase=6     # só o teste do Capataz Sombra
godot_console --headless --path . -- --selftest --so=arenitos --fase=7    # só o teste dos Arenitos
godot_console --headless --path . -- --selftest --so=corvoaco --fase=7     # só o teste do Corvo-de-Aço
godot_console --headless --path . -- --selftest --so=vila_nova --fase=8    # só o teste da Fase 8
godot_console --headless --path . -- --selftest --so=irmaos_gatilho --fase=8 # só o teste dos Gatilhos
godot_console --headless --path . -- --selftest --so=geada --fase=9        # só o teste da Geada Negra
godot_console --headless --path . -- --selftest --so=lobo_cerracao --fase=9 # só o teste do Lobo
godot_console --headless --path . -- --selftest --so=guartela --fase=10    # só o teste do Guartelá
godot_console --headless --path . -- --selftest --so=comandante_corvo --fase=10 # só o teste final

# Captura de tela de qualquer situação
godot_console --path . -- --shot=C:/temp/foto.png --hour=18.5 --site=3 [--reveal] [--lantern]
godot_console --path . -- --shot=C:/temp/aerea.png --pos=0,800 --height=120 --pitch=-30
godot_console --path . -- --shot=C:/temp/pagina.png --pagina=2      # a página do diário (pintura + legenda + pista)
godot_console --path . -- --shot=C:/temp/diario.png --journal      # o diário aberto, com as páginas ilustradas
godot_console --path . -- --shot=C:/temp/trilha.png --trail=0.5      # fração da viagem
godot_console --path . -- --shot=C:/temp/vau.png --stream            # travessia do riacho
godot_console --path . -- --shot=C:/temp/tropa.png --hour=16.5 --tropa=0 --member=1 --dist=5
godot_console --path . -- --shot=C:/temp/sapo.png --target=2,0       # alvo 0 do desafio 3
godot_console --path . -- --shot=C:/temp/chefe.png --chefe=tonto --ang=80 --dist=4   # o Zé Espora (guarda|luta|investida|laco|coice|tonto|vitoria|arena)
godot_console --path . -- --fase=2 --shot=C:/temp/caldeira.png --chefe=arrancada --chave   # o Caldeira (arena|luta|arrancada|vapor|sucata|travado|vitoria)
godot_console --path . -- --chefe_fase=3 --shot=C:/temp/guardiao.png --chefe=atordoado --dist=9 --alto=2.5   # o Guardião (arena|luta|tremor|raizes|pedra|soco|atordoado|vitoria)
godot_console --path . -- --fase=4 --shot=C:/temp/reflexo.png --chefe=aberto --dist=4.5 --alto=1.2   # o Reflexo de Aço (arena|luta|copia|estilhaco|flutuacao|aberto|vitoria)
godot_console --path . -- --fase=5 --shot=C:/temp/balsa.png --chefe=travado --dist=5.0   # a Balsa de Ferro (arena|luta|correnteza|rede|redemoinho|travado|vitoria)
godot_console --path . -- --fase=6 --shot=C:/temp/capataz.png --chefe=travado --dist=5.0   # o Capataz Sombra (arena|luta|chicote|luz|vigia|travado|vitoria)
godot_console --path . -- --fase=7 --shot=C:/temp/corvoaco.png --chefe=travado --dist=5.0   # o Corvo-de-Aço (arena|luta|mergulho|plumas|turbina|travado|vitoria)
godot_console --path . -- --shot=C:/temp/narr.png --site=2 --story=2 # também --reward=i, --sorter, --cert
godot_console --path . -- --shot=C:/temp/fita.png --gate=3 --back=8   # da trilha, olhando a entrada
godot_console --path . -- --shot=C:/temp/rastro.png --picada=1       # da fita, rastro adentro (marcas de facão)
godot_console --path . -- --shot=C:/temp/rancho.png --rancho=1 --hour=16   # rancho de pouso (--dist, --side)
godot_console --path . -- --shot=C:/temp/cheia.png --stream --cheio    # vau com o Iapó cheio
godot_console --path . -- --shot=C:/temp/mula.png --trail=0.3 --mula     # a mula parada à frente
godot_console --path . -- --shot=C:/temp/pouso.png --hour=21 --pouso=0  # tropa 0 acampada (--frac, --cx, --cz)
godot_console --path . -- --shot=C:/temp/montado.png --trail=0.3 --montado --walk=150   # montado, andando
godot_console --path . -- --shot=C:/temp/carta.png --carta              # carta do Joaquim (1ª pista)
godot_console --path . -- --shot=C:/temp/pagina.png --page=3            # página do diário do pouso 4
godot_console --path . -- --shot=C:/temp/marco.png --marco=14 --hour=10 # marco de pedra 14, visto da trilha
godot_console --path . -- --shot=C:/temp/pista.png --pista=4 --trail=0.42  # painel com a pista do pouso 5
godot_console --path . -- --shot=C:/temp/garca.png --bicho=garca --dist=5  godot_console --path . -- --shot=C:/temp/toca.png --toca=0 --lado=1.5 --dist=7.5   # a toca inteira, vista da trilha
godot_console --path . -- --shot=C:/temp/placa.png --placa=1   # placa da trilha (1 = começo, 2 = fim)
godot_console --path . -- --shot=C:/temp/escolta.png --escolta   # o Joaquim solto, na toca do Corvo
godot_console --path . -- --shot=C:/temp/bilhete.png --bilhete=3 --dist=1.4  # bilhete do Corvo (3, 5 ou 7)
godot_console --path . -- --shot=C:/temp/salto.png --salto --espera=2.4  # a tela do salto temporal (--espera = segundos até a foto)
godot_console --path . -- --shot=C:/temp/salto_era.png --salto --saltoera --espera=3  # a era nova que o salto deixou (a cena se refaz)
godot_console --path . -- --fase=2 --shot=C:/temp/trem.png --trail=0.4 --trem --longe=35 --lado=7   # Fase 2: o trem chegando (--partida=0..7)
godot_console --path . -- --fase=2 --shot=C:/temp/ponte.png --ponte --hour=11     # Fase 2: a ponte de ferro sobre o vau
godot_console --path . -- --fase=2 --shot=C:/temp/tunel.png --tunel=0 --hour=11   # Fase 2: a boca do túnel (0 = sul, 1 = norte)
godot_console --path . -- --fase=2 --shot=C:/temp/quadro.png --quadro=1 --hour=11 # Fase 2: o quadro de horários da estação 2
godot_console --path . -- --fase=2 --shot=C:/temp/cruzamento.png --cruzamento=0 --hour=11 --dist=5  # Fase 2: o cruzamento da linha (0, 1 ou 2); --lado desloca a câmera na diagonal
godot_console --path . -- --fase=2 --shot=C:/temp/relogio.png --relogio --hour=11   # Fase 2: o relógio de bolso na mesa do mestre de estação
godot_console --path . -- --fase=3 --shot=C:/temp/peabiru.png --peabiru=entrada --hour=11  # Fase 3: as peças do Peabiru (ruina, imbuia, entrada, rastro, vestigio, lenco; --dist, --ang)
godot_console --path . -- --fase=4 --shot=C:/temp/furnas.png --furnas=cascata --hour=11   # Fase 4: as Furnas do Espelho (cascata, cascata_alta, plato, cristal, cantil; --dist, --alto)
godot_console --path . -- --fase=5 --shot=C:/temp/corredeira.png --corredeira=1 --hour=11   # Fase 5: a corredeira do Iapó (o canal e a correnteza; --dist, --alto)
godot_console --path . -- --shot=C:/temp/fenda.png --fenda --hour=11   # a fenda oculta, vista de perto (--dist, --lado)
godot_console --path . -- --shot=C:/temp/escond.png --esconderijo=0 --hour=11  # um dos esconderijos possíveis da fenda (0, 1 ou 2)
godot_console --path . -- --shot=C:/temp/bruaca.png --bruaca=meio  # a Dimensão dos Puzzles: o Equilíbrio da Bruaca (meio, torta, ok)
# também curucaca, queroquero, ninho, jararaca, marimbondo, vigia, salteador, onca (--onca=dorme|espreita, --lantern, --n=i, --ang, --hud=vida, --perigo liga os perigos)
godot_console --path . -- --bench --sem=fauna,perigos,obs   # desempenho sem os sistemas novos (para comparar)
```

Para exportar um `.exe`: no editor, Projeto → Exportar → Windows. Em *Recursos*, inclua
`data/*.json` no filtro de arquivos que não são recursos.
