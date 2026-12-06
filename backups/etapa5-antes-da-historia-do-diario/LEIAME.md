# Caminho das Tropas

Exploração 3D em primeira pessoa por uma floresta de araucárias nos Campos Gerais.
O jogador segue a antiga trilha dos tropeiros por um vale comprido, procura os dez
acampamentos escondidos na mata e, em cada um, ouve um capítulo da história, cumpre
um desafio, ganha uma medalha e descobre uma ilustração da Turminha da Cultura.
No fim, monta as memórias da viagem e recebe o certificado de **Tropeiro Mirim dos
Campos Gerais**. Pensado para crianças de 5 a 8 anos.

Feito em **Godot 4.7** (GDScript + shaders). Quase tudo é gerado por código: relevo,
árvores, grama, céu e sons.

## Como jogar

- **Jogar.bat**: abre o jogo.
- **Editar.bat**: abre o projeto no editor do Godot (dentro dele, F5 roda o jogo).

| Tecla | Ação |
|---|---|
| WASD / setas | andar |
| Shift | correr |
| Espaço | pular |
| E | pegar, olhar, escutar, descobrir a obra, descansar junto ao fogo |
| F | lanterna |
| R | assobiar para a mula vir (depois do 3º acampamento) |
| Tab ou J | caderno de viagem |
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

## Encontrando os acampamentos

Os acampamentos ficam escondidos na mata, a 20–40 m da trilha. As pistas são:

- **fumaça**: cada acampamento solta uma coluna de fumaça que sobe acima das araucárias;
- **fita vermelha**: uma estaca com fita na beira da trilha marca a entrada;
- **picada**: da fita sai um caminho estreito e meio apagado, com uma curva, até o acampamento;
- **bússola**: o losango só aparece a menos de ~110 m e treme; fica certeiro bem perto;
- **aviso**: quem passa direto por um acampamento recebe uma dica para voltar.

## A história e os desafios

A história fica em `data/historia.json` (vinda do arquivo *Criei o Caminho das Tropas*).
Cada acampamento tem narração, desafio, texto de conclusão e recompensa (medalha e página
educativa). O acampamento *n* da história usa a obra *n* de `data/obras.json`.

| # | Acampamento | Desafio | Como funciona no jogo |
|---|---|---|---|
| 1 | A Partida | Preparando a Viagem | achar sela, ferradura e saco de mantimentos |
| 2 | Terra Vermelha | Seguindo Pegadas | 5 pegadas de bota na trilha, perto da entrada do acampamento |
| 3 | O Riacho | Amigos da Água | sapo na margem, libélula e peixe pulando no riacho |
| 4 | As Araucárias | Caça aos Pinhões | 5 pinhões em volta do acampamento |
| 5 | O Entardecer | Observador do Céu | olhar fixo para uma nuvem, o Sol e a araucária gigante |
| 6 | A Fogueira | Objetos da Fogueira | achar cuia, lampião e panela |
| 7 | Continuando a Jornada | Escutando a Floresta | seguir o som do vento, do grilo e da gralha-azul |
| 8 | Estamos Chegando | Seguindo os Sinais | 2 pilhas de pedras e um marco antigo |
| 9 | A Noite Chegou | Explorando o Céu Noturno | olhar a Lua e o Cruzeiro do Sul (ao sul) e pegar 5 vaga-lumes |
| 10 | Pouso do Iapó | Montando as Memórias | pôr as 10 imagens na ordem da viagem |

Os objetos brilham em dourado enquanto não são achados. Se o desafio precisa da noite
(ou do Sol) e não é a hora certa, dá para **descansar junto ao fogo** e passar o tempo.
A obra do cavalete só pode ser descoberta depois do desafio. Os tipos de desafio
reconhecidos estão em `scripts/challenge.gd`; um objeto desconhecido vira um caixote.

## Tropas

Duas tropas percorrem a trilha em sentidos opostos: a do Seu Bento (guia a pé, madrinha, quatro cargueiras
e um cavaleiro na retaguarda) e a da Dona Firmina (guia montado na frente). A composição, o ponto de
partida e o sentido ficam em `_build_caravans()` no `scripts/main.gd`. As falas ficam em `FALAS` no
`scripts/npc/caravan.gd`.

### Pouso noturno das tropas

Quando a noite cai, cada tropa faz um **pouso curto** (uma vez por noite):

1. procura, perto de onde está, um lugar plano, seco e aberto a ~10 m da trilha (longe dos acampamentos das obras);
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

## Como funciona

| Arquivo | O que faz |
|---|---|
| `scripts/worldgen.gd` | Vale estreito e comprido (384 × 2560 m) de sul a norte: encostas de mata, lagoas, riacho com vau, trilha em spline Catmull-Rom (~2,5 km) com terreno aplainado, acampamentos escondidos na mata com picadas |
| `scripts/terrain_builder.gd` | Malha em 6 × 40 blocos, colisão HeightMapShape3D, água |
| `scripts/flora.gd` + `mesh_buf.gd` | Geração procedural das araucárias (candelabro e jovem), arbustos, pedras, capim |
| `scripts/vegetation.gd` | Distribui ~milhares de instâncias em MultiMesh por célula, com LOD por distância e colisão nos troncos |
| `shaders/grass.gdshader` | Grama 100% na GPU: lê altura e máscaras de texturas, vento em rajadas, o jogador amassa o capim |
| `shaders/sky.gdshader` | Céu dinâmico: crepúsculo, nuvens, estrelas cintilantes, lua |
| `shaders/water.gdshader` | Água com cor por profundidade e espuma na margem |
| `scripts/day_cycle.gd` | Sol e lua (hemisfério sul), neblina volumétrica, luz ambiente (1 h de jogo = 100 s) |
| `scripts/challenge.gd` | Desafio de cada acampamento: cria e posiciona os alvos, foco, olhar fixo, progresso |
| `scripts/props.gd` | Objetos dos desafios gerados por código (sela, pinhão, sapo, gralha-azul, marco...) |
| `scripts/camp_site.gd` | Pouso: fogueira com partículas e luz tremulando, barraca, cavalete com pano que cai |
| `scripts/npc/caravan.gd` | Tropas na trilha (e o pouso noturno curto): o guia segue um alvo que corre pela trilha (pela "mão" direita, para tropas que se cruzam passarem lado a lado), a fila segue o rastro dele, para diante do jogador, descansa e volta nas pontas |
| `scripts/montaria.gd` | A mula do jogador: parada, vindo ao assobio ou montada (presa ao jogador, inclinando na ladeira) |
| `scripts/npc/mule.gd`, `tropeiro.gd`, `rig.gd` | Mulas e tropeiros sapo montados por peças, com passada procedural, cabeça que acompanha o jogador, lampião à noite e balões de fala |
| `scripts/audio.gd` | Vento e grilos sintetizados em tempo real; passos, cascos, cincerro, assobio e fogueira gerados por código |
| `scripts/game_ui.gd`, `compass.gd` | Título, HUD com bússola e lista do desafio, narração, medalha, visualizador, caderno com medalhas, montagem das memórias, pausa, certificado |
| `scripts/main.gd` | Orquestra tudo, estados do jogo, salvamento, autoteste e capturas |

## Ferramentas de desenvolvimento

O console do Godot fica em `%LOCALAPPDATA%\Microsoft\WinGet\Packages\GodotEngine...\Godot_v4.7.2-stable_win64_console.exe`.

```
# Autoteste (anda, colide, descobre obra, salva) – sem janela
godot_console --headless --path . -- --selftest

# Captura de tela de qualquer situação
godot_console --path . -- --shot=C:/temp/foto.png --hour=18.5 --site=3 [--reveal] [--lantern]
godot_console --path . -- --shot=C:/temp/aerea.png --pos=0,800 --height=120 --pitch=-30
godot_console --path . -- --shot=C:/temp/trilha.png --trail=0.5      # fração da viagem
godot_console --path . -- --shot=C:/temp/vau.png --stream            # travessia do riacho
godot_console --path . -- --shot=C:/temp/tropa.png --hour=16.5 --tropa=0 --member=1 --dist=5
godot_console --path . -- --shot=C:/temp/sapo.png --target=2,0       # alvo 0 do desafio 3
godot_console --path . -- --shot=C:/temp/narr.png --site=2 --story=2 # também --reward=i, --sorter, --cert
godot_console --path . -- --shot=C:/temp/fita.png --gate=3 --back=8   # da trilha, olhando a entrada
godot_console --path . -- --shot=C:/temp/picada.png --picada=1       # da fita, picada adentro
godot_console --path . -- --shot=C:/temp/mula.png --trail=0.3 --mula     # a mula parada à frente
godot_console --path . -- --shot=C:/temp/pouso.png --hour=21 --pouso=0  # tropa 0 acampada (--frac, --cx, --cz)
godot_console --path . -- --shot=C:/temp/montado.png --trail=0.3 --montado --walk=150   # montado, andando
```

Para exportar um `.exe`: no editor, Projeto → Exportar → Windows. Em *Recursos*, inclua
`data/*.json` no filtro de arquivos que não são recursos.
