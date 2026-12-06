# Caminho das Tropas

Exploração 3D em primeira pessoa por uma floresta de araucárias nos Campos Gerais.
O jogador segue a antiga trilha dos tropeiros, encontra pousos abandonados e descobre,
em cada um, uma ilustração da Turminha da Cultura. Enquanto isso o dia vira noite.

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
| E | descobrir / ver obra |
| F | lanterna |
| Tab ou J | caderno de viagem |
| Esc | pausa (sensibilidade, volume, sair) |

O progresso é salvo sozinho a cada descoberta e a cada 30 s.

## Tropas

Duas tropas percorrem a trilha em sentidos opostos: a do Seu Bento (guia a pé, madrinha, quatro cargueiras
e um cavaleiro na retaguarda) e a da Dona Firmina (guia montado na frente). A composição, o ponto de
partida e o sentido ficam em `_build_caravans()` no `scripts/main.gd`. As falas ficam em `FALAS` no
`scripts/npc/caravan.gd`.

## Editar as obras

Os textos ficam em `data/obras.json`: título, texto e, se quiser, uma `placa` de madeira
no acampamento. A ordem do arquivo é a ordem em que os pousos aparecem na trilha.
As imagens ficam em `art/`. Para trocar uma obra, substitua o `.jpg` (de preferência
com no máximo ~1280 px) ou aponte `arquivo` para outro. Com mais ou menos itens no JSON,
o jogo cria a mesma quantidade de pousos.

## Como funciona

| Arquivo | O que faz |
|---|---|
| `scripts/worldgen.gd` | Relevo com ruído fractal + ridged, lagos rasos, capões de mata, trilha em spline Catmull-Rom com terreno aplainado, clareiras |
| `scripts/terrain_builder.gd` | Malha em 256 blocos, colisão HeightMapShape3D, água |
| `scripts/flora.gd` + `mesh_buf.gd` | Geração procedural das araucárias (candelabro e jovem), arbustos, pedras, capim |
| `scripts/vegetation.gd` | Distribui ~milhares de instâncias em MultiMesh por célula, com LOD por distância e colisão nos troncos |
| `shaders/grass.gdshader` | Grama 100% na GPU: lê altura e máscaras de texturas, vento em rajadas, o jogador amassa o capim |
| `shaders/sky.gdshader` | Céu dinâmico: crepúsculo, nuvens, estrelas cintilantes, lua |
| `shaders/water.gdshader` | Água com cor por profundidade e espuma na margem |
| `scripts/day_cycle.gd` | Sol e lua (hemisfério sul), neblina volumétrica, luz ambiente (1 h de jogo = 100 s) |
| `scripts/camp_site.gd` | Pouso: fogueira com partículas e luz tremulando, barraca, cavalete com pano que cai |
| `scripts/npc/caravan.gd` | Tropas na trilha: o guia segue um alvo que corre pela trilha (pela "mão" direita, para tropas que se cruzam passarem lado a lado), a fila segue o rastro dele, para diante do jogador, descansa e volta nas pontas |
| `scripts/npc/mule.gd`, `tropeiro.gd`, `rig.gd` | Mulas e tropeiros sapo montados por peças, com passada procedural, cabeça que acompanha o jogador, lampião à noite e balões de fala |
| `scripts/audio.gd` | Vento e grilos sintetizados em tempo real; passos, cascos, cincerro, assobio e fogueira gerados por código |
| `scripts/game_ui.gd`, `compass.gd` | Título, HUD com bússola, visualizador, caderno, pausa, final |
| `scripts/main.gd` | Orquestra tudo, estados do jogo, salvamento, autoteste e capturas |

## Ferramentas de desenvolvimento

O console do Godot fica em `%LOCALAPPDATA%\Microsoft\WinGet\Packages\GodotEngine...\Godot_v4.7.2-stable_win64_console.exe`.

```
# Autoteste (anda, colide, descobre obra, salva) – sem janela
godot_console --headless --path . -- --selftest

# Captura de tela de qualquer situação
godot_console --path . -- --shot=C:/temp/foto.png --hour=18.5 --site=3 [--reveal] [--lantern]
godot_console --path . -- --shot=C:/temp/aerea.png --pos=0,300 --height=160 --pitch=-35
godot_console --path . -- --shot=C:/temp/tropa.png --hour=16.5 --tropa=0 --member=1 --dist=5
```

Para exportar um `.exe`: no editor, Projeto → Exportar → Windows. Em *Recursos*, inclua
`data/*.json` no filtro de arquivos que não são recursos.
