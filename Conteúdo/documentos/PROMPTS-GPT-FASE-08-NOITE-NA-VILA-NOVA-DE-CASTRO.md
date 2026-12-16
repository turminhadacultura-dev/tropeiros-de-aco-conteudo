# Prompts para o GPT gerar os modelos 3D da Fase 8: Noite na Vila Nova de Castro (1899)

**Era:** Virada do XIX para XX · **Chefão:** Os Irmãos Gatilho (pistoleiros em sincronia) · **Mecânica:** Andar de telhado em telhado numa vila chuvosa à noite. · **Clima:** chuva e neblina leve, noite

Mesmo método da Fase 2: o GPT escreve **um script Python do Blender 5.3 (`bpy`) por item**. Antes de começar, abra **`PROMPTS-GPT-00-REGRAS-E-CATALOGO.md`** e cole o bloco *REGRAS TÉCNICAS DO JOGO* no GPT **uma vez** (use a mesma conversa nas fases seguintes). Depois cole só o bloco de cada item abaixo.

## As 10 tocas da fase
- 1 Lacre da Praça (lacre preto, marca de telha)
- 2 Primeiro Telhado (2 telhados)
- 3 Sino Errado (sino fora de hora)
- 4 Loja Sem Luz (3 marcas de telha)
- 5 Relógio do Casarão (relógio, janela)
- 6 Rua Molhada (4 pegadas)
- 7 Beco da Chaminé (3 marcas)
- 8 Janela Azul (janela, telhado, sino)
- 9 Oficina do Ferreiro (cartucho)
- 10 Telhados dos Gatilho (chefão)

## Reaproveitados (NÃO gerar de novo)

| Item | Onde se usa nesta fase | Origem |
|---|---|---|
| `relogio_estacao` | toca 5: relógio da vila (mesma peça, na fachada do casarão) | Fase 2 |
| `pegada` | toca 6 | já existe no jogo |
| `grilo` | toca 3 | já existe no jogo |
| `vento` | toca 3 | já existe no jogo |

## Itens NOVOS desta fase

### Rua de paralelepípedos (trecho de 4 m)
*Arquivo: `paralelepipedo_rua` · Onde entra: chão da vila e pista de entrada · Medidas: 4 x 3 x 0,12 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Rua de paralelepípedos (trecho de 4 m)
NOME DO ARQUIVO: paralelepipedo_rua.blend
MEDIDAS: 4 x 3 x 0,12 m
DESCRIÇÃO: Piso de paralelepípedos cinza irregulares com junta de terra e poças, meio-fio de pedra, canaleta no meio.
Tri máx. 500.
```

### Lacre preto
*Arquivo: `lacre_preto` · Onde entra: pista de entrada e toca 1 · Medidas: 0,07 x 0,07 x 0,02 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Lacre preto
NOME DO ARQUIVO: lacre_preto.blend
MEDIDAS: 0,07 x 0,07 x 0,02 m
DESCRIÇÃO: Disco de cera preta com um corvo estampado, tira de barbante preso.

```

### Marca de telha
*Arquivo: `marca_telha` · Onde entra: rastro e tocas 1, 4, 7 · Medidas: 0,4 x 0,3 x 0,05 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Marca de telha
NOME DO ARQUIVO: marca_telha.blend
MEDIDAS: 0,4 x 0,3 x 0,05 m
DESCRIÇÃO: Duas telhas de barro com marcas de raspão e uma pegada de bota em cima, terracota escura molhada.

```

### Casarão colonial de dois andares
*Arquivo: `casarao_colonial` · Onde entra: props da fase: vila · Medidas: 8 x 6 x 9 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Casarão colonial de dois andares
NOME DO ARQUIVO: casarao_colonial.blend
MEDIDAS: 8 x 6 x 9 m
DESCRIÇÃO: Casarão de fachada reta, paredes de cores pastel descascadas, 5 janelas de balcão no andar de cima, porta grande, telhado de duas águas com beiral e telhas, chaminé.
Tri máx. 3.500.
```

### Telhado de telhas (plataforma de pulo)
*Arquivo: `telhado_plano` · Onde entra: tocas 2, 8 e arena · Medidas: 3 x 3 x 1,0 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Telhado de telhas (plataforma de pulo)
NOME DO ARQUIVO: telhado_plano.blend
MEDIDAS: 3 x 3 x 1,0 m
DESCRIÇÃO: Trecho de telhado inclinado de telhas coloniais com cumeeira, beiral, calha de zinco e parapeito baixo.
Tri máx. 600. Dois tamanhos: `telhado_1` e `telhado_2`.
```

### Torre de sino
*Arquivo: `torre_sineira` · Onde entra: toca 3 e 8 · Medidas: 3 x 3 x 12 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Torre de sino
NOME DO ARQUIVO: torre_sineira.blend
MEDIDAS: 3 x 3 x 12 m
DESCRIÇÃO: Torre quadrada da igreja com 4 arcos no alto, sino de bronze pendurado no centro (peça `sino`, origem no pivô de balanço), telhado piramidal, cruz de ferro.
Tri máx. 2.000.
```

### Loja sem luz (fachada com vitrine)
*Arquivo: `vitrine_loja` · Onde entra: toca 4 · Medidas: 6 x 4 x 5 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Loja sem luz (fachada com vitrine)
NOME DO ARQUIVO: vitrine_loja.blend
MEDIDAS: 6 x 4 x 5 m
DESCRIÇÃO: Fachada de loja com vitrine grande, letreiro de madeira em branco, porta de vidro, toldo rasgado, janela do andar de cima.
Peça `Placa` plana para o jogo escrever.
```

### Janela azul
*Arquivo: `janela_azul` · Onde entra: toca 5 e 8 · Medidas: 1,2 x 0,3 x 2,2 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Janela azul
NOME DO ARQUIVO: janela_azul.blend
MEDIDAS: 1,2 x 0,3 x 2,2 m
DESCRIÇÃO: Janela alta com folhas de madeira pintadas de azul, batente de pedra, peitoril com vaso de flor.

```

### Poste de iluminação a gás
*Arquivo: `poste_gas` · Onde entra: ruas da vila · Medidas: 0,5 x 0,5 x 4 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Poste de iluminação a gás
NOME DO ARQUIVO: poste_gas.blend
MEDIDAS: 0,5 x 0,5 x 4 m
DESCRIÇÃO: Poste de ferro fundido com lanterna de vidro de quatro faces (peça `Luz`, emissiva), escadinha na lateral.

```

### Oficina do ferreiro
*Arquivo: `oficina_ferreiro` · Onde entra: toca 9 · Medidas: 5 x 4 x 3,5 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Oficina do ferreiro
NOME DO ARQUIVO: oficina_ferreiro.blend
MEDIDAS: 5 x 4 x 3,5 m
DESCRIÇÃO: Galpão de pedra aberto na frente com forja de tijolo, fole, bigorna sobre toco, bancada de ferramentas, barris d'água, brasa na forja (material emissivo).

```

### Cartucho do Gatilho (realista)
*Arquivo: `cartucho_gatilho` · Onde entra: toca 9 e ponto fraco · Medidas: 0,013 x 0,013 x 0,04 m (tamanho real) — ampliar a 3x só para o ícone*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Cartucho do Gatilho (realista)
NOME DO ARQUIVO: cartucho_gatilho.blend
MEDIDAS: 0,013 x 0,013 x 0,04 m (tamanho real) — ampliar a 3x só para o ícone
DESCRIÇÃO: Cartucho de revólver de 1899 realista: estojo de latão cilíndrico levemente cônico com aro na base, projétil de chumbo cinza arredondado na ponta, marca de fabricante gravada na base (relevo simples, sem texto). Versão dos Gatilhos: mesma malha, com um fio vermelho amarrado no estojo (peça `fio`). Latão com roughness 0,35 e metallic 0,6.
Tri máx. 250. Peças: `estojo`, `projetil`, `fio`.
```

### Jornal circulado
*Arquivo: `jornal_circulado` · Onde entra: pista da vila · Medidas: 0,3 x 0,2 x 0,02 m*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Jornal circulado
NOME DO ARQUIVO: jornal_circulado.blend
MEDIDAS: 0,3 x 0,2 x 0,02 m
DESCRIÇÃO: Jornal dobrado com uma anotação circulada em vermelho, papel amarelado, cantos amassados.

```

### Revólver de 1899 (realista, peça do saque)
*Arquivo: `revolver_1899` · Onde entra: saque dos Irmãos Gatilho e do Capanga (substitui a peça `revolver` atual) · Medidas: 0,27 x 0,04 x 0,16 m (tamanho real)*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Revólver de 1899 (realista, peça do saque)
NOME DO ARQUIVO: revolver_1899.blend
MEDIDAS: 0,27 x 0,04 x 0,16 m (tamanho real)
DESCRIÇÃO: Revólver de ação simples de 1899, proporções reais: cano longo de 7,5 polegadas com mira de alça e massa, tambor de 6 câmaras (as câmaras em baixo-relevo), cão (martelo) curvo, guarda-mato oval, gatilho fino, cabo de madeira escura levemente curvo com placas e um parafuso. Aço azulado (roughness 0,4, metallic 0,6), latão apenas no guarda-mato e madeira no cabo. Sem textos nem marcas de empresa reais.
Peças com nome e origem no pivô: `corpo`, `cano`, `tambor` (origem no eixo, gira), `cao` (origem no pino, balança), `gatilho`, `cabo`. Frente para -Y. Tri máx. 900.
```

### Refinar o saque do Capanga para os Irmãos Gatilho (animação natural)
*Arquivo: `saque_natural` · Onde entra: animação `data/saque_capanga.json`: 45 quadros, 24 fps, peças `braco_d`, `cotovelo`, `punho`, `revolver` · Medidas: — (animação)*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Refinar o saque do Capanga para os Irmãos Gatilho (animação natural)
NOME DO ARQUIVO: saque_natural.blend
MEDIDAS: — (animação)
DESCRIÇÃO: NÃO criar um personagem novo. Abra o `Capanga-Saque-V2.blend` (a base do saque já existente: 45 quadros, 24 fps, peças `braco_d`, `cotovelo`, `punho`, `revolver`). Escreva um script que REFAZ só as curvas dessas 4 peças para um saque realista e natural, nesta sequência (ajuste os quadros): quadros 1-6 peso muda para a perna de trás, ombro e tronco giram 8 graus para trás, olhar fixo no alvo (antecipação); 7-13 a mão desce em arco curto ao coldre, cotovelo dobrado, dedos abertos, sem movimento duro; 14-16 breve pausa com a mão fechando no cabo (aperto); 17-24 o revólver sai do coldre com leve arrasto, punho gira para cima, o cotovelo estende em uma curva suave (ease in/out), o cão é armado com o polegar no quadro 22; 25-34 o braço estende e a mira estabiliza com microtremor de ±0,3 graus; 35-38 o recuo (cano sobe 6 graus e volta, ombro recua 2 cm, cão cai); 39-45 recolhe e devolve ao coldre com a mesma curva suave. Use interpolação Bezier com easing, nunca linear. Mantenha a mesma estrutura de peças e quadros para o jogo continuar lendo o JSON. Ao final, EXPORTE um JSON com o mesmo formato do atual: `{"fps":24,"quadros":45,"pecas":{"braco_d":[[12 números por quadro: matriz 3x3 + posição]], ...}}`.
A saída principal é o JSON `saque_capanga.json`. Se possível, devolva também um render de 6 quadros de conferência (1, 8, 14, 22, 30, 36).
```

### Irmãos Gatilho (chefão): variante do Capanga
*Arquivo: `irmao_gatilho` · Onde entra: toca 10 · Medidas: 1,05 m de altura cada*

```
{REGRAS TÉCNICAS DO JOGO (arquivo 00)}

OBJETO: Irmãos Gatilho (chefão): variante do Capanga
NOME DO ARQUIVO: irmao_gatilho.blend
MEDIDAS: 1,05 m de altura cada
DESCRIÇÃO: NÃO modelar do zero: parta do corpo do `corvo_capanga` (Capanga-Saque-V2) e faça duas variantes de roupa e material: `irmao_vermelho` (poncho vermelho-escuro) e `irmao_azul` (poncho azul-escuro). Cada um com chapéu preto de aba larga, cinturão de cartucheira, coldre de couro no quadril direito (para o `revolver_1899`), botas, lenço no pescoço, olhos estreitos e cara de poucos amigos (sapo antropomórfico). Mesmas peças e mesmo esqueleto do Capanga, para reaproveitar a animação de saque.
Peças que o saque move: `braco_d`, `cotovelo`, `punho`, `revolver`. Tri máx. 5.500 cada.
```

---

## Ordem sugerida
1. Paralelepípedo, marca de telha, lacre. 2. Casarão, telhado, torre sineira. 3. Vitrine, janela, poste a gás. 4. Oficina e cartucho. 5. Revólver realista, depois o saque natural, depois as variantes dos Irmãos Gatilho.

## Conferência antes de entregar
Sem chão/câmera/luz, frente para -Y, base em z=0, ação "Animation" ligada à armadura nos personagens, `TRIANGULOS=` dentro do limite.
