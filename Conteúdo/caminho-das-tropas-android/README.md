<h1 align="center"><img src="docs/img/tropeiros.svg" width="100%" alt="Tropeiros de Aço — O Caminho das Tropas"></h1>

<p align="center"><strong>Aventura em primeira pessoa nos Campos Gerais do Paraná</strong><br>
Windows &nbsp; · &nbsp; Português do Brasil &nbsp; · &nbsp; Godot 4.7</p>

<p align="center">
  <a href="#jogar"><strong>Como jogar</strong></a> &nbsp; ✦ &nbsp;
  <a href="#estrada">Na estrada</a> &nbsp; ✦ &nbsp;
  <a href="#eras">As dez eras</a> &nbsp; ✦ &nbsp;
  <a href="#controles">Controles</a> &nbsp; ✦ &nbsp;
  <a href="#oficina">Por dentro do jogo</a>
</p>

## A carta é de Joaquim. E a fita vermelha?

**Caminho de Viamão, 1871.** O bando do Corvo levou o velho tropeiro Joaquim. Você é **Chico Léguas** e tem nas mãos uma carta dele. Na primeira bifurcação, uma fita vermelha chama a atenção. Pode ser uma armadilha. Antes de entrar na mata, procure um corte de facão na madeira.

![Uma fita vermelha marca a entrada da picada entre as araucárias](docs/img/fita.png)

<p align="center"><em>O que você faria se, na volta, encontrasse uma linha de trem no lugar da trilha?</em></p>

<a name="jogar"></a>

## Como jogar no Windows

1. Instale o **Godot 4.7** pelo WinGet. O projeto foi testado com a versão **4.7.2**.
2. No GitHub, escolha **Code → Download ZIP** e extraia a pasta do jogo.
3. Abra **[Jogar.bat](Jogar.bat)** na pasta extraída. Na primeira vez, aguarde a importação dos modelos e da trilha sonora.

<details>
<summary><strong>Prefere usar Git e PowerShell?</strong></summary>

```powershell
winget install GodotEngine.GodotEngine
git clone https://github.com/turminhadacultura-dev/tropeiros-de-aco.git
cd tropeiros-de-aco
.\Jogar.bat
```

Se você instalou o Godot por outro caminho, abra o editor, importe [project.godot](project.godot) e pressione **F5**.

</details>

<a name="estrada"></a>

## Na estrada

| **O pouso** | **A toca do Corvo** |
| :--- | :--- |
| ![Chico encontra a tropa na estrada](docs/img/tropa.jpg) | ![Fogueira no esconderijo do bando](docs/img/acampamento.jpg) |
| Descanse junto à trilha. Se Chico desmaiar, é para cá que ele volta. | Siga a picada, resolva o desafio e recupere a página que aponta para a próxima toca. |

**Vale dividir o último pedaço de charque?** No pouso, abra a bruaca com **I**. Se repartir uma porção, Chico recebe um conselho. Na arena daquela fase, você ganha **meio segundo** de aviso antes do ataque do chefão.

![Zé Espora prepara a investida na arena, com a trajetória marcada no chão](docs/img/investida.png)

**Na arena de Zé Espora**, repare na faixa vermelha no chão. Saia da linha da investida e aproveite a brecha para revidar. Na mata, perder um vigia de vista também exige cuidado. Ele vai procurar Chico no último lugar em que o viu.

<a name="eras"></a>

## As dez eras

A viagem mistura a história do tropeirismo com uma aventura de ficção. A cada vitória, Chico atravessa o tempo. No Iapó, a água que dita o ritmo da tropa numa época corre sob os trilhos em outra. O que acontece com o ofício de tropeiro quando chega o trem?

| **1901 · Caminho dos Trilhos** | **Entre as eras · Fenda oculta** |
| :--- | :--- |
| ![Locomotiva se aproxima entre as encostas](docs/img/caminho-dos-trilhos.jpg) | ![Uma fenda luminosa surge entre as árvores](docs/img/fenda-oculta.jpg) |

Ouviu um relógio no meio da mata? Há **cinco fendas opcionais** na campanha. Resolva os cinco enigmas para abrir o **epílogo secreto**.

<details>
<summary><strong>Abrir o mapa da campanha</strong> · revela os dez chefões</summary>

| Etapa | Lugar | Ano no jogo | Desafio | Chefão |
| ---: | --- | ---: | --- | --- |
| 1 | Caminho de Viamão | 1871 | as pistas do diário | Zé Espora |
| 2 | Caminho dos Trilhos | 1901 | atravessar a linha entre dois trens | Maquinista Caldeira |
| 3 | Caminho de Peabiru | 1701 | achar os vestígios dos antigos | Guardião de Pedra |
| 4 | Furnas do Espelho | 1884 | a cascata que sobe com o ar leve | O Reflexo de Aço |
| 5 | Corredeiras do Rio Iapó | 1935 | nadar contra a correnteza | A Balsa de Ferro |
| 6 | Muros de Capão Alto | 1760 | furtividade em área construída | Capataz Sombra |
| 7 | Arenitos de Vila Velha | 1820 | escalada | Corvo-de-Aço |
| 8 | Noite na Vila Nova de Castro | 1899 | andar de telhado em telhado | Os Irmãos Gatilho |
| 9 | Bosque da Geada Negra | 1953 | o gelo | O Lobo da Cerração |
| 10 | Paredões do Cânion Guartelá | 1871 | a luta final | Comandante Corvo |

</details>

<a name="controles"></a>

## Controles

| Tecla | Ação | Tecla | Ação |
| --- | --- | --- | --- |
| **WASD** ou setas | Andar | **E** | Interagir |
| **Shift** | Correr | **F** | Lanterna |
| **Espaço** | Pular | **I** | Abrir a bruaca |
| **C** ou **Ctrl** | Agachar | **B** | Beber |
| **Q** ou clique esquerdo | Golpear | **R** | Chamar a mula |
| **Tab** ou **J** | Diário | **Esc** | Pausar e ajustar opções |
| **F11** | Tela cheia | | |

O progresso é salvo a cada descoberta e a cada 30 segundos. Você pode desligar a narração no menu de pausa.

<details>
<summary><strong>Conheça o diário de Chico</strong></summary>

![Diário aberto nas anotações de bordo](docs/img/diario.jpg)

| Aba | O que tem |
|---|---|
| **Bordo** | as anotações datadas do Chico, o caderno de bordo |
| **Cartas** | as páginas do Joaquim: papel dobrado, tinta antiga, com a pintura da viagem |
| **Pistas** | as direções que o Chico recebeu, com a fonte entre parênteses |
| **Campo** | o caderno de campo (os bichos) |
| **Pinturas** | as dez obras do Joaquim |

</details>

<a name="oficina"></a>

## Por dentro do jogo

O relevo, as picadas e a vegetação dos Campos Gerais nascem de código em **GDScript**. Os desenhos de Elton Brizola guiam a modelagem no **Blender**. No Godot, a luz, a água e o vento mudam o aspecto do caminho ao longo do dia.

![Vista aérea da trilha que serpenteia pelo vale](docs/img/vale-aereo.jpg)

[Manual técnico](LEIAME.md) · [Desenhos originais](art/desenhos/) · [Oficina do Blender](art/blender/) · [Roteiro e materiais de produção](https://github.com/turminhadacultura-dev/tropeiros-de-aco-conteudo)

<details>
<summary><strong>Arquitetura, arte e arquivos de dados</strong></summary>

| Arquivo | O que faz |
|---|---|
| `scripts/worldgen.gd` | O vale estreito e comprido (384 × 2560 m): encostas de mata, lagoas, riacho com vau, a trilha em spline Catmull-Rom (~2,5 km) e as tocas do bando |
| `scripts/terrain_builder.gd` | Malha do terreno em 6 × 40 blocos, colisão e água |
| `scripts/flora.gd`, `mesh_buf.gd` | Geração procedural das araucárias (candelabro e jovem), arbustos, pedras e capim |
| `scripts/vegetation.gd` | Espalha milhares de instâncias em MultiMesh por célula, com LOD por distância e colisão nos troncos |
| `scripts/fase.gd` + `data/fases.json` | A fase decide o mundo: semente, paleta, clima, densidade, pistas e desafio. |
| `scripts/challenge.gd` | O desafio de cada acampamento: cria e posiciona os alvos, o foco, o olhar fixo e o progresso |
| `scripts/combate.gd` + `scripts/chefe_*.gd` | O sistema de combate genérico e os dez chefões, cada um com a sua classe e os seus ataques |
| `scripts/game_ui.gd`, `compass.gd` | Título, folha de rota, HUD com bússola em léguas, diário de tropeiro em cinco abas, narração, medalha e certificado |
| `scripts/audio.gd` | Vento, grilos, passos, cascos e fogueira **sintetizados em tempo real** |
| `scripts/musica.gd` | A trilha sonora, com fade cruzado e momentos por contexto (exploração, pouso, noite, chefe, fenda, final) |
| `shaders/*.gdshader` | Grama 100 % na GPU (com o vento e o amassado do jogador), céu dinâmico, água e terreno |

### A arte

Os modelos vêm do **Blender**, feitos pela *oficina* do projeto: um conjunto de receitas em
Python (`art/blender/oficina/receitas/`) que montam cada peça a partir dos desenhos do
autor e exportam `.glb`. O `scripts/modelos.gd` encaixa o modelo no lugar da peça feita por
código — e, se o `.glb` não existe, o jogo continua funcionando com a peça procedural.

```
art/desenhos/     os desenhos de referência do autor
art/blender/      as receitas da oficina, os .blend e o exportador
art/modelos/      os .glb que o jogo usa
art/obra_*.jpg    as dez pinturas da viagem
```

### Os dados

Os arquivos em `data/` reúnem os textos e as configurações da campanha.

| Arquivo | O que tem |
|---|---|
| `data/fases.json` | as dez fases (mundo, paleta, clima, pistas, desafio da era) |
| `data/chefoes.json` | os dez chefões (vida, ataques, falas, dicas) |
| `data/fendas.json` | as cinco fendas e os cinco enigmas |
| `data/historia.json` | a folha de rota, a carta, os capítulos, o bordo e o final |
| `data/historia_faseN.json` | a história de cada era, por cima da base |
| `data/obras.json` | os textos das dez pinturas |
</details>

<details>
<summary><strong>Abrir o editor, gerar o executável e testar</strong></summary>

Use [Editar.bat](Editar.bat) para abrir o projeto. Para exportar no Windows, execute [GerarEXE.bat](GerarEXE.bat) na pasta do jogo.

```
GerarEXE.bat             # gera build\TropeirosDeAco.exe
GerarEXE.bat --testar    # gera e ainda abre o EXE numa captura de tela
GerarEXE.bat --basico    # gera também a versão "PC básico" (OpenGL)
```

O script acha o Godot 4.7, instala os export templates (1,3 GB **só na primeira vez**),
importa o projeto, roda o autoteste e exporta o EXE com o jogo inteiro dentro (`embed_pck`).

```bash
godot_console --headless --path . --import

# Autoteste completo (sem janela) — tem de terminar em "RESULTADO: TUDO OK"
godot_console --headless --path . -- --selftest

# Só um trecho
godot_console --headless --path . -- --selftest --so=chefe
godot_console --headless --path . -- --selftest --so=furnas --fase=4
godot_console --headless --path . -- --selftest --so=correnteza --fase=5

# Desempenho
godot_console --path . -- --bench

# Captura de tela de qualquer situação
godot_console --path . -- --shot=C:/temp/foto.png --hour=18.5 --site=3 --reveal
```

</details>

---

<p align="center"><strong>Uma criação de Elton Brizola</strong><br>
<a href="https://turminhadacultura.com.br">Turminha da Cultura</a> · Conceito, roteiro, desenhos e modelos 3D<br>
Feito com <a href="https://godotengine.org">Godot Engine</a></p>

**© 2026 · Todos os direitos reservados.** Jogar é livre. Para copiar, modificar, redistribuir ou usar o código, os modelos, os desenhos, as pinturas, os textos ou a trilha sonora em outro projeto, solicite autorização ao autor. Consulte os [termos de uso](LICENSE.md).
