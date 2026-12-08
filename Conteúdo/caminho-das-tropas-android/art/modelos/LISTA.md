# Peças do jogo para fazer no Blender

Cada peça é um arquivo `art/modelos/<grupo>/<nome>.glb`.
**Se o arquivo existe, o jogo usa o seu modelo; se não existe, usa o feito por código.**
Dá para trocar uma peça de cada vez: o jogo nunca quebra no meio.

- ✅ **encaixe pronto**: é só exportar com o nome certo que o jogo já usa.
- 🔧 **encaixe a fazer**: quando o modelo existir, peça ao Claude para ligar.
  (Personagens e bichos precisam também de esqueleto e animações; ver no fim.)

## Jeito mais fácil: a oficina do Claude

Ponha as imagens de referência em `art/desenhos/<grupo>/` com o nome da peça
(ex.: `art/desenhos/cenario/rancho_casa_frente.png`) e peça ao Claude. Ele escreve uma "receita" e
abre o Blender (`art/blender/Oficina.bat <grupo>/<nome>`) montando a peça passo a passo, na sua frente.
Depois você pode mexer à vontade no `.blend` salvo e exportar de novo.

## Como fazer uma peça (à mão)

1. Ponha o seu desenho em `art/desenhos/<grupo>/` (o jogo ignora essa pasta).
2. Abra `art/blender/MODELO-BASE.blend` e **salve como** `art/blender/<grupo>/<nome>.blend`
   (ex.: `art/blender/cenario/rancho_casa.blend`).
3. Arraste o seu desenho para a vista 3D (vira imagem de referência) e modele por cima.
4. Aba **Scripting** → escolha `exportar_para_o_jogo.py` → **Run Script** (▶).
   Ele grava em `art/modelos/<grupo>/<nome>.glb` e mostra quantos triângulos tem.
5. Abra o jogo (`Jogar.bat`) e veja. O `Jogar.bat` importa os modelos novos antes de abrir
   (leva uns segundos); se abrir o jogo de outro jeito, o modelo novo pode não aparecer.

## Regras do Blender

- **1 unidade = 1 metro.** O boneco cinza `REF_Pessoa_1.75m` do MODELO-BASE mostra o tamanho de uma pessoa.
- **Base no chão**: o ponto de origem (bolinha laranja) fica no chão, no centro da peça (z = 0).
- **A frente é o que se vê na vista Frontal (tecla 1 do teclado numérico)**, onde está a seta `REF_seta_frente`.
- Objetos com nome começando em `REF_` **não** vão para o jogo (use para referências).
- Objeto com nome terminado em `-col` vira só parede invisível (colisão). Se não houver
  nenhum `-col`, nas peças marcadas "sólida" o próprio modelo vira parede.
- **Pouco polígono** (o jogo roda no celular): objeto pequeno até ~800 triângulos,
  construção até ~4.000, personagem até ~6.000. Textura até 1024×1024.
- Cores: pode pintar com materiais simples (Base Color) ou com textura (os seus desenhos).

## Cenário — `art/modelos/cenario/`

| Arquivo | Estado | O que é / tamanho |
|---|---|---|
| `rancho_casa` | ✅ **feita** (oficina, sem desenho: descrição histórica) | Casinha de pau a pique **caiada de branco** (referência `casa de pau a pique.png`): paredes de 2,45 m com esteios de madeira escura, chaminé, duas janelas, degraus de pedra, trama de varas aparecendo onde a cal caiu, esteios roliços, telhado de sapé em fileiras (cumeeira ~3,7 m), porta de tábuas aberta e janela de tramela na frente, banco, pote d'água e lenha. 5 × 3,6 m, 2.758 triângulos. Aparece nos 4 pousos. |
| `rancho_galpao` | ✅ **feita** (oficina) | Rancho aberto: 6 esteios com forquilha, caibros e sapé; debaixo, cavalete com 2 cangalhas, bruacas de couro e fardos de lona. ~4,8 × 4 m, beiral a ~2 m. 2.948 triângulos. |
| `rancho_palanque` | ✅ **feita** (oficina) | 2 moirões e trave de ~4,8 m (de frente para trás), argolas com cordas, cocho d'água de tábuas e capim cortado. 560 triângulos. |
| `placa_rancho` | ✅ **feita** (oficina) | Dois postes nas pontas (fora do texto), tábua fina de 2,1 × 0,6 m com o centro a 1,65 m (o jogo escreve o nome dos dois lados), telhadinho de tábuas e pedras no pé. 436 triângulos. |
| `placa_trilha` | ✅ **feita** (oficina) | Placa do Caminho de Viamão: poste de ~1,8 m e tábua de ~1,7 × 0,56 m **com o centro a 1,6 m**. Tábua lisa, até 8 cm de espessura; o texto é escrito na frente. |
| `toca_barraca` | ✅ **feita** (oficina, desenho `toca-frente.jpg`) | Barraca de lona do esconderijo: 2,4 × 3,0 m, 1,6 m de altura, porta na frente (virada para a fogueira no jogo). |
| `fogueira` | ✅ **feita** (oficina) | Roda de pedras (~0,75 m de raio), cinza e tições. O fogo, a brasa, a fumaça e a luz continuam sendo do jogo. Centro no (0, 0, 0). |
| `toca_suprimentos` | ✅ **feita** (oficina) | Caixote com lampião e livro, saco "PROVISÕES PARANÁ" e lenha, ~1,7 m de largura. No jogo fica do lado da fogueira, com a frente virada para ela. |
| `poste_sinal` | ✅ **ligada** | Poste com tábua lisa na frente: é a placa da boca da toca; o jogo escreve o nome do pouso na tábua, a 1,55 m (`camp_site.gd`). |
| `cerca` | ✅ **ligada** | Lance de cerca de 3 m (3 moirões tortos, 2 varas), da referência `estrada.png`: no pouso, fechando o fundo do terreiro (`rancho.gd`). |
| `bandeira_corvo` | ✅ **ligada** | Pano vermelho rasgado com um corvo pintado, numa corda entre dois paus (peça `Pano`), da referência `acampamentos.png`: na boca da toca do Corvo. |
| `trempe_caldeirao` | ✅ **ligada** | Caldeirão pendurado numa trave de forquilhas: ao lado do fogo da toca. |
| `ponte` | ✅ **ligada** | Ponte de tábuas de 8 m (eixo Y) com corrimão de corda, tabuleiro a 0,9 m. Fica **ao lado do vau do Iapó**, como paisagem (sem colisão): a travessia continua pelo vau e, na cheia, a ponte some debaixo d'água. |
| `placa_seta` | ✅ **ligada** | Poste com duas setas pintadas de vermelho, virado para as duas pontas do caminho: no começo da trilha (`main.gd`). |
| `gruta` | ✅ **ligada** | Gruta no barranco com raízes na boca e um sol pintado (~5 × 3 m), referências `Designer (1)` e `(2)`: no barranco, perto do vau, com a boca virada para o caminho. |
| `bandeirolas` | ✅ **ligada** | Cordão de bandeirolas vermelhas entre dois moirões (4 m), referência `Designer (6).png`: no pouso. |
| `toca_rede` | ✅ **ligada** | Rede listrada entre dois paus com escora e cobertor (~3 m): no pouso e na toca do Corvo. |
| `marco_trilha`, `fita`, `marca_facao`, `bilhete_faca` | ✅ **ligadas** | Marco de pedra com as faces lisas (o jogo escreve o número nas duas faces), estaca com fita (a fita é a peça `Fita`, que balança), mourão com X de facão, mourão com faca e bilhete (o papel é a peça `Papel`, que some quando o jogador arranca). |
| `cavalete` | ⚪ **guardada** | Cavalete com moldura de 1,3 × 1,0 m. Não entra no jogo: o jogador deixou de achar obras nos acampamentos (04/12/2026), então o cavalete com pano não tem onde ficar. |

## Objetos dos desafios — `art/modelos/objetos/`

Todos ✅ **feitos pela oficina** (04/12/2026) e já ligados (`props.gd`, `Props.make`). Base no chão; os que o jogo
mostra aumentados (sapo, libélula, pinhão, pegada) já vêm no tamanho final. `lampiao` tem o vidro aceso à parte
(peça `Luz`) e `libelula` as asas à parte (peça `Asas`): falta o jogo pôr a luz e bater as asas.

`sela`, `ferradura`, `saco_de_mantimentos`, `cuia`, `lampiao`, `panela`, `pegada`, `pinhao`,
`sapo`, `libelula` (se as asas forem um objeto chamado `Asas`, elas batem), `passaro`, `grilo`,
`vento` (tufo de capim que balança), `marco_antigo`, `nuvem`, `pedras_empilhadas`, `caixote`.

✅ `peixe` e `vaga_lume`: **ligados**. A animação deles (`challenge.gd`) mudou para achar a peça pelo
tipo (`Props.malha`, `Props.luz`) em vez de contar os filhos, então o modelo serve igual.

## Vegetação — `art/modelos/vegetacao/`

✅ **Feitas pela oficina** (refeitas em 04/12/2026 pela referência `araucaria.png`: tronco grosso com raízes,
copa em guarda-chuva de **pompons redondos**; a jovem é um candelabro pequeno; a seca tem poucos galhos grossos), cada uma com a versão
de longe `<nome>_longe.glb`: `araucaria_adulta` (~19 m, 3.043 tri.), `araucaria_gigante` (~25 m, 3.676),
`araucaria_jovem` (~4,8 m, 488), `araucaria_seca` (~17 m, 1.552; aparece em ~5% dos lugares de adulta).
No jogo, o material com nome "folha" vira a copa com vento; o resto, a casca (`Flora.de_modelo`).

✅ **Do desenho `caminho.jpg`** (capão no outono): `arbusto_verde`, `arbusto_outono`, `arbusto_dourado`
(~670 tri. cada; no lugar das 3 moitas por código), `samambaia` (214; ~30% dos lugares de moita, não tapa
a vista dos vigias), `jeriva` (783; ~6% dos lugares de araucária adulta), `arvore_capao` (1.189; ~8%,
metade com copa de outono e metade verde: o mesmo modelo com dois materiais do jogo).

✅ **Ligadas**: `pedra_1`, `pedra_2`, `pedra_3` (com `_longe`; no lugar das três pedras por código),
`chao_pinhoes` (grimpas, pinhões e falhas no chão, ~2 m, com `_longe`; no chão da mata),
`taboa` (planta da beira d'água, ~1,8 m, com `_longe`), `gravata` (bromélia do chão da mata, com `_longe`),
`rochedo` (pedrão de granito com líquen, ~3 m, com `_longe`) e `capim_dourado` (touceira de ~1 m, 80 tri.).

⚠️ `capim` (21 tri., material "capim"): o **tufo do capim do campo continua sendo o de código** (lâminas
finas, em 26 mil instâncias). O modelo do Blender é um tufo de lâminas largas: bonito de perto (é o que
o jogo usa no objeto "vento" e no capim dourado), mas no campo inteiro fica pesado. Se quiser o campo com
o seu desenho, precisa de um modelo de **lâminas finas** (ou o jogo aceita o de lâminas largas, é só trocar).
Referências do usuário em `art/desenhos/vegetacao/` (Designer.png = guia visual de todos os cenários).

Ideias antigas:

São milhares de cópias, com vento e versão "de longe" mais simples. Modelos bem leves:
`araucaria` (~20–28 m, copa em candelabro), `pinheirinho` (jovem, cônico, 3–6 m),
`arbusto`, `pedra`, `capim` (um tufo; ~0,5 m). Cada uma até ~1.500 triângulos (capim: ~30).

## Personagens — `art/modelos/personagens/` (todos ligados)

Hoje são montados por peças e animados por código (`npc/rig.gd`, `npc/tropeiro.gd`).
Com modelo, precisam de **esqueleto (Armature) e estas animações** (nomes exatos, em inglês ou português,
como combinar com o Claude): `parado`, `andando`, `correndo`, `sentado`, `montado`, `falando`.

- ✅ `tropeiro` — **sapo tropeiro** do desenho `art/desenhos/personagens/tropeiro.webp` (4.918 tri.), feito pela
  oficina SEM esqueleto: em 9 peças, uma por junta do `npc/tropeiro.gd` (corpo, cabeca, coxa_e/d,
  canela_e/d, braco_e/d), e o jogo prende cada peça na sua junta (a animação por código continua).
  Materiais "pele*", "poncho*", "chapeu*" recebem as cores de cada tropeiro (bando = preto). Vale para
  todos os tropeiros, o Joaquim e o bando do Corvo.
- ✅ `joaquim` — **ligado**: o sapo tropeiro (a receita lê `tropeiro.py`) com bigodão e barba brancos,
  sobrancelhas brancas, curativo na testa e bengala na mão direita (peça `braco_d`). Mesmas peças por junta.
- ✅ `bando_corvo` — **ligado**: o sapo tropeiro com lenço vinho tapando a boca, olhos desconfiados,
  pena de corvo no chapéu, cartucheira no peito e facão. O jogo pinta poncho e chapéu de preto.
- ✅ `mula` — do desenho `art/desenhos/personagens/mula.webp` (~2.600 tri.), em peças por junta do `npc/mule.gd`
  (corpo, pescoco, cabeca, cauda, perna_de/dd/te/td, canela_de/dd/te/td), na pose de descanso do jogo.
  Materiais "pelo", "pelo_escuro", "focinho" recebem a cor de cada mula. A mula de sela e a madrinha usam
  este modelo com a sela/cincerro do código.
- ✅ `mula_carga` — a mesma mula (a receita lê `mula.py`) + manta, cangalha de madeira, bruacas de lona com
  correias e fivelas, fardo de lona e pelego azul enrolado (~4.000 tri.). Todas as mulas de carga usam este
  modelo (no lugar de balaios/bruacas/barris do código); "manta" recebe a cor da manta de cada mula.

## Bichos — `art/modelos/bichos/` (todos **ligados**)

Feitos sem esqueleto, em peças como o jogo já anima cada um (`fauna.gd`, `perigos.gd`), nas mesmas medidas.
Ligados no jogo:
- `garca`, `curucaca`, `quero_quero`: peças `corpo` e `asa` (a asa DIREITA aberta, no lugar do ombro; o jogo
  espelha para a esquerda e bate). `ninho`: ninho de palha com 3 ovos pintados.
- `jararaca`: `corpo` (enrolado) e `cabeca` (pescoço e cabeça; junta a 8 cm do chão, no meio).
- `casa_marimbondo`: galho com a casa (boca embaixo em x 0,62, altura 1,88).
- `onca`: `corpo`, `perna_fd`, `perna_fe`, `perna_td`, `perna_te` (juntas em x ±0,15, altura 0,58, z −0,4 / 0,42)
  e `olhos` (para brilhar no escuro). 5.828 triângulos.

## O que continua sendo do jogo (não precisa modelar)

Relevo do chão, rio e água, céu e nuvens do céu, fogo, fumaça e brilhos, textos das placas,
interface. As **cores e texturas** do chão, da água e do céu dá para trocar por desenhos seus
(em `art/texturas/`): peça ao Claude.
As **pinturas do diário** são `art/obra_01.jpg` … `obra_10.jpg`: é só trocar os arquivos (mesmo nome).
