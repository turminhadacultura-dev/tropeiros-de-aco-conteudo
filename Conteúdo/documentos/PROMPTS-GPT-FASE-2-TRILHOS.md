# Prompts para o GPT gerar os modelos 3D da Fase 2 no Blender (scripts `bpy`)

A Fase 2 é o **Caminho dos Trilhos (1901)**. O GPT **escreve um script Python para o Blender 5.3** por item, e você roda o script no Blender (ou me entrega o `.blend` para eu exportar `.glb` e ligar no jogo).

## Como usar
1. Abra uma conversa nova no GPT (de preferência um modelo com "code interpreter"/análise de código).
2. Cole o bloco **REGRAS TÉCNICAS DO JOGO** (abaixo) **uma vez** e diga: *"Guarde estas regras; vou pedir um objeto por vez."*
3. Para cada item, cole só o bloco do objeto. No fim de cada bloco o GPT devolve um script `.py`.
4. No Blender: **Scripting → Open →** o `.py` → **Run Script**, ou pela linha de comando:
   `"C:\Program Files\Blender Foundation\Blender 5.3\blender.exe" -b --python meu_script.py`
5. Confira o objeto (tamanho, frente para -Y, base no chão, sem chão de estúdio) e guarde o `.blend` em `Conteúdo/arte/Design/` (ou me avise onde está). A exportação para o jogo e a ligação no código são feitas por mim.
6. Se o script falhar, cole o erro de volta no GPT e peça a correção.

> **Já existem no jogo** (não precisa gerar): locomotiva, tênder, vagão de carga, vagão de passageiros, estação grande, estação pequena, estação de trilhos, relógio, fita vermelha, marca de facão, marco da trilha, poste de sinal, bilhete de faca, lampião, ferradura, cuia, panela, pegada, pedras empilhadas, marco antigo, sapo, libélula, peixe, grilo, pássaro, vaga-lume, barraca, caldeirão, bandeira do Corvo. Os itens abaixo são os que **faltam**.

---

## REGRAS TÉCNICAS DO JOGO (cole uma vez)

```
Você é um modelador 3D técnico. Escreva UM script Python para o Blender 5.3 (`bpy`, rodando com `blender -b --python script.py`) que constrói, do zero, o objeto descrito abaixo e o salva em `.blend`. Não use arquivos externos nem imagens; só malhas, materiais simples e (se pedido) um esqueleto/animação.

REGRAS TÉCNICAS DO JOGO (obrigatórias):
1. Comece com `bpy.ops.wm.read_factory_settings(use_empty=True)`. A cena final tem só o objeto: SEM câmera, luz, chão, "Plane" ou piso de estúdio. Pode haver um boneco de escala chamado `REF_Pessoa_1.75m` (objetos `REF_*` não vão para o jogo).
2. Unidades: 1 unidade = 1 metro. Z para cima. A FRENTE do objeto aponta para -Y (vista Frontal do Blender). A origem fica no chão, no centro da peça (z = 0).
3. Pouco polígono: objeto pequeno até ~800 triângulos, construção/veículo até ~4.000, personagem até ~6.000. Sem subdivisão pesada; faces planas ou levemente arredondadas (estilo low-poly pintado à mão). Aplique os modificadores no fim.
4. Materiais: só Principled BSDF com `Base Color` sólido (sem textura/rampa), roughness 0.6–0.9, metallic 0 (use 0.4 só em ferro/latão). Dê nome claro a cada material (ex.: "ferro_enferrujado", "latao", "madeira_escura", "fuligem").
5. Nomes: cada peça com nome em português, descritivo. Peças que se mexem no jogo têm nome fixo, dado na ficha (ex.: `corpo`, `roda_1`, `Luz`). Junte (join) peças rígidas do mesmo material em um objeto só, para reduzir objetos (máx. ~40 objetos no total).
6. Escala de cada objeto: respeite as medidas da ficha. Tudo centralizado e com a base em z = 0.
7. Se a ficha pedir ANIMAÇÃO: esqueleto simples (ossos nomeados), uma ação chamada "Animation", quadros 1–33, 24 fps, em laço. Antes de entregar, garanta que a ação existe e que ela está ligada à armadura (`armature.animation_data.action`).
8. No fim do script: salve em `./<nome_do_arquivo>.blend`, imprima no console `TRIANGULOS=<n>` e `OBJETOS=<n>`, e imprima o tamanho `LARGURA x PROFUNDIDADE x ALTURA` em metros. Faça um render de conferência de 4 vistas só se pedido.
9. NÃO exporte .glb (o projeto exporta depois). Nunca apague nada fora da cena que você mesmo criou.

ESTILO VISUAL: 3D de animação estilizado, formas arredondadas e legíveis, aspecto pintado à mão com desgaste leve. Época: 1901, ferrovia chegando aos Campos Gerais (Paraná, Brasil), clima chuvoso. Paleta: cinza-ardósia, ferro enferrujado (#6b4a3a), fuligem (#2a2a2c), latão (#b08d3c), verde-sálvia (#9fb08c), barro vermelho (#9a4a2c), madeira escura (#4a3626).
PERSONAGENS: sapos antropomórficos (pele verde lisa com pintas, olhos grandes, boca larga e fina, sem beiço grosso), roupa de tropeiro/ferroviário de 1901.
```

---

## B. FALTAM — a linha e a estação (cenário)

### Trilho e dormentes (trecho de 6 m)
*Arquivo: `trilho_reto` · Onde entra: trilho no lugar da estrada · Medidas: 6 m (eixo Y) x 1,5 m x 0,3 m*

```
{REGRAS TÉCNICAS DO JOGO acima}

OBJETO: Trilho e dormentes (trecho de 6 m)
NOME DO ARQUIVO: trilho_reto.blend
MEDIDAS: 6 m (eixo Y) x 1,5 m x 0,3 m
DESCRIÇÃO: Dois trilhos de ferro (perfil em I simplificado, bitola estreita de 1,0 m) sobre 10 dormentes de madeira creosotada, leito de brita (cubos achatados irregulares) com leve declive nas bordas, ferrugem nos trilhos, tufos de mato entre dormentes.
Peças: `trilhos`, `dormentes`, `brita`. Tri máx. 900.
```
### Desvio (agulha de linha)
*Arquivo: `trilho_desvio` · Onde entra: cruzamentos e estações · Medidas: 6 m x 2 m x 0,5 m*

```
{REGRAS TÉCNICAS DO JOGO acima}

OBJETO: Desvio (agulha de linha)
NOME DO ARQUIVO: trilho_desvio.blend
MEDIDAS: 6 m x 2 m x 0,5 m
DESCRIÇÃO: Dois trilhos que se abrem em Y (um reto, um curvo de 10 graus), alavanca de ferro com contrapeso e uma pequena placa-alvo vermelha e branca na ponta.
Peça `alavanca` separada.
```
### Ponte de ferro
*Arquivo: `ponte_ferro` · Onde entra: travessia sobre o rio · Medidas: 12 m (eixo Y) x 3 m x 4,5 m*

```
{REGRAS TÉCNICAS DO JOGO acima}

OBJETO: Ponte de ferro
NOME DO ARQUIVO: ponte_ferro.blend
MEDIDAS: 12 m (eixo Y) x 3 m x 4,5 m
DESCRIÇÃO: Ponte ferroviária de treliça rebitada sobre dois pilares de pedra, vigas em X, tabuleiro de dormentes e trilhos, rebites como discos pequenos, ferrugem.
Tri máx. 3.500. Peças: `treliça`, `tabuleiro`, `pilares`.
```
### Boca de túnel
*Arquivo: `tunel_boca` · Onde entra: túneis da linha · Medidas: 6 m x 2 m x 5,5 m*

```
{REGRAS TÉCNICAS DO JOGO acima}

OBJETO: Boca de túnel
NOME DO ARQUIVO: tunel_boca.blend
MEDIDAS: 6 m x 2 m x 5,5 m
DESCRIÇÃO: Portal de pedra em arco com pedra-chave, abertura escura (face interna preta), trilhos entrando, musgo e fuligem sobre o arco, barranco de terra em cima.
Peça `abertura_escura` com material preto fosco.
```
### Poste de sinal ferroviário
*Arquivo: `sinal_ferroviario` · Onde entra: cruzamentos e estações · Medidas: 0,5 m x 0,5 m x 4,5 m*

```
{REGRAS TÉCNICAS DO JOGO acima}

OBJETO: Poste de sinal ferroviário
NOME DO ARQUIVO: sinal_ferroviario.blend
MEDIDAS: 0,5 m x 0,5 m x 4,5 m
DESCRIÇÃO: Mastro de madeira com braço articulado vermelho e branco, lanterna de latão com vidro colorido, escada de ferro.
Peças com nome: `braco` (origem no pivô do braço, para o jogo girar), `Luz` (a lanterna, emissiva fraca).
```
### Cancela e cruz de cruzamento
*Arquivo: `cancela_cruzamento` · Onde entra: travessia segura entre dois trens · Medidas: 4 m x 0,6 m x 2,2 m*

```
{REGRAS TÉCNICAS DO JOGO acima}

OBJETO: Cancela e cruz de cruzamento
NOME DO ARQUIVO: cancela_cruzamento.blend
MEDIDAS: 4 m x 0,6 m x 2,2 m
DESCRIÇÃO: Placa em X de madeira branca com borda preta e uma cancela de madeira listrada em vermelho e branco, baixada.
Peça `cancela` com origem no pivô.
```
### Quadro de horários
*Arquivo: `quadro_horarios` · Onde entra: parede da estação (desafio do trem) · Medidas: 1,2 m x 0,1 m x 1,6 m*

```
{REGRAS TÉCNICAS DO JOGO acima}

OBJETO: Quadro de horários
NOME DO ARQUIVO: quadro_horarios.blend
MEDIDAS: 1,2 m x 0,1 m x 1,6 m
DESCRIÇÃO: Quadro de madeira com moldura de ferro e porta de vidro; no interior, faixa preta com 4 linhas de risquinhos brancos que representam os horários 6:00, 8:00, 14:00 e 16:00 (o jogo escreve o texto, então deixe a face lisa e preta).
Peça `Placa` (face plana a 1,0 m do chão, 1,0 x 0,7 m) para o jogo escrever o texto.
```
### Torre d'água
*Arquivo: `torre_agua` · Onde entra: estação grande · Medidas: 3 m x 3 m x 7 m*

```
{REGRAS TÉCNICAS DO JOGO acima}

OBJETO: Torre d'água
NOME DO ARQUIVO: torre_agua.blend
MEDIDAS: 3 m x 3 m x 7 m
DESCRIÇÃO: Caixa-d'água cilíndrica de madeira com cintas de ferro sobre quatro pernas de madeira em X, escada, bico de enchimento dobrado de ferro.

```
### Relógio de parede da estação
*Arquivo: `relogio_estacao` · Onde entra: fachada da estação · Medidas: 0,6 m x 0,15 m x 0,6 m*

```
{REGRAS TÉCNICAS DO JOGO acima}

OBJETO: Relógio de parede da estação
NOME DO ARQUIVO: relogio_estacao.blend
MEDIDAS: 0,6 m x 0,15 m x 0,6 m
DESCRIÇÃO: Relógio redondo de ferro com mostrador branco, algarismos romanos em baixo-relevo, suporte de parede em L.
Peças `ponteiro_hora` e `ponteiro_minuto` separadas, com origem no centro.
```

---

## C. FALTAM — sucata e itens das tocas

### Sucata a vapor (monte)
*Arquivo: `sucata_vapor` · Onde entra: props da fase · Medidas: 2,5 m x 2 m x 1,2 m*

```
{REGRAS TÉCNICAS DO JOGO acima}

OBJETO: Sucata a vapor (monte)
NOME DO ARQUIVO: sucata_vapor.blend
MEDIDAS: 2,5 m x 2 m x 1,2 m
DESCRIÇÃO: Pilha de peças de locomotiva velha: chapa de caldeira dobrada, engrenagens, biela torta, roda enferrujada meio enterrada, canos com válvulas de latão, parafusos, mato crescendo.
Tri máx. 1.200.
```
### Engrenagem de latão
*Arquivo: `engrenagem_latao` · Onde entra: detalhe steampunk · Medidas: 0,6 m x 0,12 m x 0,6 m*

```
{REGRAS TÉCNICAS DO JOGO acima}

OBJETO: Engrenagem de latão
NOME DO ARQUIVO: engrenagem_latao.blend
MEDIDAS: 0,6 m x 0,12 m x 0,6 m
DESCRIÇÃO: Engrenagem de 14 dentes grossos, furo central, anel gravado, patina verde.
Origem no centro do furo; o jogo a gira no eixo Y.
```
### Chave torta
*Arquivo: `chave_torta` · Onde entra: toca 6 · Medidas: 0,22 m x 0,03 m x 0,06 m*

```
{REGRAS TÉCNICAS DO JOGO acima}

OBJETO: Chave torta
NOME DO ARQUIVO: chave_torta.blend
MEDIDAS: 0,22 m x 0,03 m x 0,06 m
DESCRIÇÃO: Chave de ferro antiga, haste torta e argola, amarrada com barbante.

```
### Lenha em feixe
*Arquivo: `lenha_feixe` · Onde entra: toca 4 · Medidas: 0,8 m x 0,4 m x 0,3 m*

```
{REGRAS TÉCNICAS DO JOGO acima}

OBJETO: Lenha em feixe
NOME DO ARQUIVO: lenha_feixe.blend
MEDIDAS: 0,8 m x 0,4 m x 0,3 m
DESCRIÇÃO: Feixe de 7 toras cortadas amarradas com corda de couro cru.
Peças: `toras`, `corda`.
```

---

## D. FALTAM — veículo do chefão e personagens

### Locomotiva blindada (chefão)
*Arquivo: `locomotiva_blindada` · Onde entra: toca 10, arena do Maquinista Caldeira · Medidas: 11 m (eixo Y) x 2,8 m x 4,2 m*

```
{REGRAS TÉCNICAS DO JOGO acima}

OBJETO: Locomotiva blindada (chefão)
NOME DO ARQUIVO: locomotiva_blindada.blend
MEDIDAS: 11 m (eixo Y) x 2,8 m x 4,2 m
DESCRIÇÃO: Variante da locomotiva a vapor 4-6-0: chapas de ferro rebitadas sobre a caldeira, grande aríete de ferro na frente, cabine com fendas de blindagem, três válvulas de latão no topo da caldeira (peças `valvula_1..3`, emissivas fracas), chaminé alta, rodas vermelhas.
Peças que giram no jogo: `roda_1..N` (origem no eixo, eixo das rodas = X) e `biela_1..N`. Frente para -Y. Tri máx. 4.500.
```
### Maquinista Caldeira (chefão)
*Arquivo: `maquinista_caldeira` · Onde entra: toca 10 · Medidas: 1,05 m de altura*

```
{REGRAS TÉCNICAS DO JOGO acima}

OBJETO: Maquinista Caldeira (chefão)
NOME DO ARQUIVO: maquinista_caldeira.blend
MEDIDAS: 1,05 m de altura
DESCRIÇÃO: Sapo antropomórfico, atarracado e sujo de fuligem, óculos de solda, macacão azul manchado de graxa, avental de couro, luvas grossas, chave inglesa na mão, boca larga gritando. Pose neutra em pé, braços um pouco afastados.
Esqueleto simples: `Raiz`, `Quadril`, `Tronco`, `Cabeca`, `Braco_E/D`, `Antebraco_E/D`, `Perna_E/D`, `Canela_E/D`. Ação "Animation" (parado respirando, 33 quadros). Tri máx. 6.000.
```
### Mestre da estação
*Arquivo: `mestre_estacao` · Onde entra: pouso/estação (NPC) · Medidas: 1,0 m de altura*

```
{REGRAS TÉCNICAS DO JOGO acima}

OBJETO: Mestre da estação
NOME DO ARQUIVO: mestre_estacao.blend
MEDIDAS: 1,0 m de altura
DESCRIÇÃO: Sapo antropomórfico mais velho, uniforme azul-marinho com botões de latão, quepe com pala, luvas brancas, segurando uma bandeirinha de sinal e um relógio de bolso. Pose neutra em pé.
Mesmo esqueleto do Maquinista. Tri máx. 5.500.
```

---

## E. Itens de uso no jogo

### Relógio de bolso quebrado (item da pista final)
*Arquivo: `relogio_bolso_quebrado` · Onde entra: item que o jogador acha · Medidas: 0,07 m x 0,02 m x 0,1 m (com corrente 0,25 m)*

```
{REGRAS TÉCNICAS DO JOGO acima}

OBJETO: Relógio de bolso quebrado (item da pista final)
NOME DO ARQUIVO: relogio_bolso_quebrado.blend
MEDIDAS: 0,07 m x 0,02 m x 0,1 m (com corrente 0,25 m)
DESCRIÇÃO: Relógio de bolso de latão com tampa aberta, vidro trincado (faixas escuras), ponteiros parados, corrente curta.
Peça `corrente` separada. Tri máx. 600.
```

---

## F. Acréscimo (item compartilhado com as Fases 5, 6 e 7)

### Corda de tropeiro
*Arquivo: `corda_tropeiro` · Onde entra: toca 1 da Fase 2 e tocas das Fases 5, 6, 7 · Medidas: 0,35 m x 0,35 m x 0,12 m*

```
{REGRAS TÉCNICAS DO JOGO acima}

OBJETO: Corda de tropeiro
NOME DO ARQUIVO: corda_tropeiro.blend
MEDIDAS: rolo de 0,35 m de diâmetro x 0,12 m
DESCRIÇÃO: Rolo de corda de couro cru trançado, ponta solta com nó de tropeiro, cor de couro claro e escuro.
Peças: `rolo`, `ponta`. Tri máx. 500.
```

---

## Ordem sugerida
1. Trilho reto, desvio, sinal, cancela (a linha). 2. Ponte de ferro e boca de túnel. 3. Quadro de horários, relógio de parede, torre d'água. 4. Sucata, engrenagem, chave, lenha. 5. Locomotiva blindada e Maquinista Caldeira. 6. Mestre da estação e relógio de bolso quebrado.

## Conferência antes de me entregar (checklist de .glb)
- Sem chão de estúdio, câmera ou luz (nada de "Piso", "Plane").
- Nenhuma malha maior que o previsto; frente para -Y; base em z = 0.
- Se há animação: a ação "Animation" existe e está ligada à armadura.
- Quantos triângulos (o script imprime `TRIANGULOS=`).
