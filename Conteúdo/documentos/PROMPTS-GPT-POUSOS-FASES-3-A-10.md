# Os "pousos" de cada era: Fases 3 a 10 (proposta + prompts para o GPT)

Na **Fase 1** a parada do jogador é o **pouso** (rancho de taipa/madeira dos tropeiros). Na **Fase 2** virou a **estação** (o trem acabando com o ofício). Este documento propõe o equivalente das **Fases 3 a 10** e traz os prompts para o GPT gerar, no Blender, **3 versões de cada** (24 conjuntos).

> **Isto é proposta de design, ainda não entra no jogo.** Quem decide o que é jogo é o usuário: ajuste os nomes e as ideias antes de gerar os modelos. Os pontos de história/arqueologia (Fase 3 em especial) merecem a sua conferência.

## Como o jogo usa um pouso (para o modelo encaixar)

O `rancho.gd` monta 4 paradas por fase (`POUSOS` / `ESTACOES` no `main.gd`). Cada uma é o lugar onde o jogador **dorme ([E])**, **volta quando desmaia**, onde as **tropas pousam** e onde o **nome da parada** fica numa placa. O modelo precisa de: um **terreiro livre na origem** (fogueira e mulas), a **porta de dormir** e só. Na Fase 1 são 4 paradas com 4 modelos (`pouso_viamao`, `pouso_iapo`, `pouso_madeira`, `pouso_mista`); na Fase 2, 3 modelos (`estacao_grande`, `estacao_pequena`, `estacao_trilhos`, esta usada duas vezes). Há três bases de modelo em várias fases. A quarta parada pode reutilizar uma base, com composição, cores ou elementos próprios da localidade. A identidade visual dos quatro pousos deve ser conferida no mapa da fase.

## A proposta: um "pouso" por era

| Fase | Era | O "pouso" | Por quê (a ideia) | As 3 versões |
|---|---|---|---|---|
| 1 | Viamão, 1871 | **Pouso** de tropeiros | Já existe | taipa, madeira, mista |
| 2 | Trilhos, 1901 | **Estação** de trem | Já existe | grande, pequena, de trilhos |
| 3 | Peabiru, 1701 | **Aldeia-pouso** (oca) | Quem andava o Peabiru parava em aldeias; no planalto paranaense havia também as **casas subterrâneas** (tradição jê) | oca comprida, casa subterrânea, abrigo de laje e imbuia |
| 4 | Furnas, 1884 | **Abrigo do Reflexo** | O mundo do avesso pede um refúgio que é cristal e espelho | cúpula de cristal, cabana com gêmea invertida, boca de furna |
| 5 | Iapó, 1935 | **Trapiche** (porto de balsa) | O rio manda; quem espera a cheia espera num trapiche | palafita com cais, casa do barqueiro, galpão da balsa |
| 6 | Capão Alto, 1760 | **Capela / paiol da fazenda** | Nos muros da fazenda, o refúgio é a capela e o paiol, onde nem o capataz entra de chicote | capela de taipa, paiol, casa de agregado |
| 7 | Vila Velha, 1820 | **Lapa do arenito** | Nas torres de pedra, o abrigo é a própria pedra (tipo "oeste esquisito") | acampamento sob a lapa, rancho encostado, abrigo no alto da torre |
| 8 | Vila Nova de Castro, 1899 | **Hospedaria** | A cidade de noite tem pensão, casa de pasto e estalagem | sobrado de sacada, casa de pasto, estalagem com pátio |
| 9 | Geada Negra, 1953 | **Refúgio do lenhador** | A era da madeira e da araucária: cabana, serraria, rancho | cabana de toras, abrigo da serraria, rancho do pinhão |
| 10 | Guartelá, 1871 | **Abrigo do Paredão** | O clímax: abrigo no próprio cânion, e um que junta as quatro eras | gruta com fachada, plataforma na cornija, abrigo das quatro eras |

**Reaproveitar:** `fogueira`, `lampiao`, `cuia`, `panela`, `cerca`, `toca_rede`, `caixote`, `saco_de_mantimentos`, `araucaria_*` já existem no jogo e entram por cima do conjunto, no jogo. Não peça ao GPT.

## Como usar

1. Em uma conversa nova do GPT, cole o **REGRAS TÉCNICAS DO JOGO** de `PROMPTS-GPT-00-REGRAS-E-CATALOGO.md` (uma vez).
2. Cole o **bloco "REGRAS DO POUSO"** abaixo (uma vez).
3. Cole o **"ESTILO DA FASE"** da fase que vai gerar (ele **substitui** o parágrafo ESTILO VISUAL das regras técnicas).
4. Cole um bloco de variante por vez. Rode o script no Blender, confira, guarde o `.blend` em `Conteúdo/arte/Design/` (sugestão: `Design/09-pousos-das-fases/faseNN_nome/`) e me avise: eu exporto o `.glb` e ligo no `rancho.gd`.

---

## REGRAS DO POUSO (cole uma vez, vale para as 24 variantes)

```
REGRAS DO POUSO (valem além das REGRAS TÉCNICAS DO JOGO):
1. O pouso é um CONJUNTO já montado na posição final: uma construção principal + 2 a 4 peças de apoio (cerca, palanque, fogão, caixas, escada...). Nada de pessoas nem animais.
2. O ponto (0,0,0) é o TERREIRO: um círculo de 3 m de raio LIVRE (sem nenhum objeto e sem o chão levantado), onde o jogo acende a fogueira e amarra as mulas. A construção principal fica atrás, com o centro a 4–6 m da origem, no lado +Y, com a fachada e a porta voltadas para -Y (para o terreiro).
3. Crie um Empty chamado `PORTA_DORMIR` na posição da porta, a 1,2 m de altura. (O jogo lê essa posição para o [E] de dormir. Ele não é exportado.)
4. NÃO modele placa com o nome do lugar nem poste para ela (o jogo põe a placa).
5. Tamanho total do conjunto: no máximo 16 m (X) x 14 m (Y) x 8 m (Z). Triângulos: conjunto de até ~5.500 no total (esta é a exceção à regra de 4.000). Máx. ~40 objetos.
6. Peças com nome em português: `casa`, `telhado`, `piso`, `apoio_<nome>` etc. Junte peças rígidas do mesmo material.
7. Sem chão de estúdio: pode haver uma base fina (até 0,15 m) só sob a construção, nunca sob o terreiro.
```

---

## FASE 3 — Peabiru, 1701: a aldeia-pouso

**ESTILO DA FASE 3 (cole uma vez; substitui o ESTILO VISUAL):**

```
ESTILO VISUAL DESTA FASE: 3D de animação estilizado, formas arredondadas, aspecto pintado à mão. Época: 1701, o caminho do Peabiru, antes da colonização: planalto paranaense, mata de araucária e imbuia, nevoeiro. Sem ferro, sem tijolo, sem vidro: só palha, cipó, madeira sem pregos, pedra lascada, barro, couro. Paleta: verde-musgo, palha dourada (#c9a85a), madeira clara acinzentada, barro ocre (#9a6a3c), pedra cinza-clara, cipó marrom-escuro. Desgaste leve, musgo nas pedras.
```

### 3A — Oca comprida
*Arquivo: `peabiru_oca_comprida` · Medidas: 14 m x 11 m x 5 m*
```
{REGRAS TÉCNICAS DO JOGO} {REGRAS DO POUSO} {ESTILO DA FASE 3}

OBJETO: Oca comprida (casa coletiva)
NOME DO ARQUIVO: peabiru_oca_comprida.blend
DESCRIÇÃO: Casa longa de 9 m com telhado em abóbada baixa até o chão, coberto de palha em fiadas amarradas com cipó, estrutura de varas curvas visível nas pontas, duas entradas baixas em arco (a de frente é a porta de dormir). Ao lado: um girau (plataforma de varas) para secar milho, um fogo de pedras apagado fora do terreiro (anel de pedras), uma cerca baixa de estacas trançadas e uma grande panela de barro virada.
Peças: `casa`, `palha`, `apoio_girau`, `apoio_fogo_pedras`, `apoio_cerca`, `apoio_panela`. Tri máx. 5.000.
```

### 3B — Casa subterrânea
*Arquivo: `peabiru_casa_subterranea` · Medidas: 12 m x 10 m x 4 m*
```
{REGRAS TÉCNICAS DO JOGO} {REGRAS DO POUSO} {ESTILO DA FASE 3}

OBJETO: Casa subterrânea (semienterrada) do planalto
NOME DO ARQUIVO: peabiru_casa_subterranea.blend
DESCRIÇÃO: Uma cova circular de 5 m de diâmetro e 1,2 m de fundura, com bordas de terra, coberta por um teto cônico de palha baixo (a ponta a 3,2 m), apoiado em esteios de madeira; entrada por uma rampa curta de terra com degraus de tora; uma segunda cova menor ao lado, descoberta, como depósito. Em volta, 3 pedras grandes arredondadas e um monte de lenha de pinhão. O telhado é de palha em fiadas, sem pregos.
Peças: `casa`, `telhado`, `rampa`, `apoio_cova_pequena`, `apoio_pedras`, `apoio_lenha`. Tri máx. 4.000.
```

### 3C — Abrigo de laje e imbuia
*Arquivo: `peabiru_abrigo_laje` · Medidas: 10 m x 9 m x 5 m*
```
{REGRAS TÉCNICAS DO JOGO} {REGRAS DO POUSO} {ESTILO DA FASE 3}

OBJETO: Abrigo de laje apoiada numa imbuia
NOME DO ARQUIVO: peabiru_abrigo_laje.blend
DESCRIÇÃO: Uma imbuia grossa e baixa (tronco de 1,2 m de diâmetro, raízes aparentes) com três lajes de pedra inclinadas apoiadas nela, formando um abrigo aberto; dentro, uma cama de folhas e peles; na frente, um altar pequeno de pedra com a "marca da mão" pintada em ocre; ao lado, um muro baixo de pedras encaixadas sem barro e um círculo de pedras pequeno.
Peças: `imbuia`, `lajes`, `apoio_marca_mao`, `apoio_muro`, `apoio_circulo_pedras`. Tri máx. 4.500.
```

---

## FASE 4 — Furnas do Espelho, 1884: o Abrigo do Reflexo

**ESTILO DA FASE 4:**

```
ESTILO VISUAL DESTA FASE: 3D de animação estilizado, formas facetadas e luminosas. Época: 1884, uma dimensão alternativa dos Campos Gerais onde tudo está do lado errado (reflexo, gravidade que oscila). Paleta: violeta-escuro (#3b2a5c), azul-cristal (#5aa0d8), lilás-névoa, prata-espelho (#c8d0e0), ouro velho nas molduras (#b08d3c), pedra preta vulcânica. Cristais com cor sólida (sem transparência real); espelhos como superfície prata clara, metallic 0.4.
```

### 4A — Cúpula de cristal
*Arquivo: `furnas_cupula_cristal` · Medidas: 11 m x 11 m x 6 m*
```
{REGRAS TÉCNICAS DO JOGO} {REGRAS DO POUSO} {ESTILO DA FASE 4}

OBJETO: Cúpula de cristal
NOME DO ARQUIVO: furnas_cupula_cristal.blend
DESCRIÇÃO: Uma cúpula baixa feita de grandes cristais azuis e violeta inclinados uns contra os outros, sobre uma base circular de pedra preta; a porta é um vão em arco entre dois cristais; dentro, só um piso liso; fora, aglomerados menores de cristal crescendo do chão, uma bancada de pedra e um banco de tronco.
Peças: `cristais_cupula`, `base_pedra`, `apoio_aglomerados`, `apoio_bancada`. Tri máx. 4.000.
```

### 4B — Cabana e sua gêmea invertida
*Arquivo: `furnas_cabana_reflexo` · Medidas: 10 m x 9 m x 9 m*
```
{REGRAS TÉCNICAS DO JOGO} {REGRAS DO POUSO} {ESTILO DA FASE 4}

OBJETO: Cabana com a gêmea invertida
NOME DO ARQUIVO: furnas_cabana_reflexo.blend
DESCRIÇÃO: Uma cabana de madeira escura de 5 m, com telhado de duas águas e uma porta de tábuas. Pairando a 4,5 m acima dela, de cabeça para baixo e menor, uma cópia da cabana em prata-espelho (o reflexo), ligada à de baixo por três correntes finas de ouro velho. Ao lado: um poste com uma moldura de ouro vazia (sem espelho) e um cristal azul grande.
Peças: `cabana`, `reflexo_flutuante` (separada, para eu poder animar), `apoio_correntes`, `apoio_moldura`, `apoio_cristal`. Tri máx. 4.500.
```

### 4C — Boca de furna
*Arquivo: `furnas_boca_furna` · Medidas: 13 m x 10 m x 7 m*
```
{REGRAS TÉCNICAS DO JOGO} {REGRAS DO POUSO} {ESTILO DA FASE 4}

OBJETO: Boca de furna com fachada de madeira
NOME DO ARQUIVO: furnas_boca_furna.blend
DESCRIÇÃO: Um paredão de pedra preta com um grande buraco em arco (a furna, 4 m de altura), tapado pela metade por uma fachada de tábuas e uma porta pequena; dentro do arco, uma luz lilás suave (só uma esfera/disco emissivo simples, cor sólida); no chão, fendas de onde sobem "vapores" feitos de 3 nuvens achatadas de névoa lilás (malha, sem partículas) e cristais pequenos nas bordas. Duas tochas de ferro nas laterais da porta.
Peças: `paredao`, `fachada`, `apoio_fendas_vapor`, `apoio_tochas`. Tri máx. 4.500.
```

---

## FASE 5 — Corredeiras do Rio Iapó, 1935: o trapiche

**ESTILO DA FASE 5:**

```
ESTILO VISUAL DESTA FASE: 3D de animação estilizado, pintado à mão. Época: 1935, o rio Iapó na cheia, monção, chuva fina, interior do Paraná. Madeira molhada, zinco, corda, ferro de balsa. Paleta: marrom-rio (#6a5a44), madeira molhada escura (#3a2c20), zinco azulado (#8a9aa8), verde-lodo, corda amarelada (#b8a070), vermelho desbotado (#8a3a2c) nos detalhes. Desgaste de umidade (manchas escuras na base).
```

### 5A — Palafita com cais
*Arquivo: `iapo_trapiche_palafita` · Medidas: 14 m x 10 m x 6 m*
```
{REGRAS TÉCNICAS DO JOGO} {REGRAS DO POUSO} {ESTILO DA FASE 5}

OBJETO: Casa de palafita com cais
NOME DO ARQUIVO: iapo_trapiche_palafita.blend
DESCRIÇÃO: Uma casinha de tábuas sobre 8 estacas de 1,6 m, telhado de zinco de uma água, uma escadinha de 5 degraus até a porta; um cais de tábuas de 6 m que sai da lateral, com 4 pilares e uma corda enrolada num cunho; um bote de madeira emborcado sobre cavaletes; um lampião pendurado num gancho (só o suporte, sem o lampião).
Peças: `casa`, `estacas`, `cais`, `apoio_bote`, `apoio_cunho_corda`. Tri máx. 5.000.
```

### 5B — Casa do barqueiro
*Arquivo: `iapo_casa_barqueiro` · Medidas: 12 m x 10 m x 5,5 m*
```
{REGRAS TÉCNICAS DO JOGO} {REGRAS DO POUSO} {ESTILO DA FASE 5}

OBJETO: Casa do barqueiro com guincho
NOME DO ARQUIVO: iapo_casa_barqueiro.blend
DESCRIÇÃO: Casa de tábuas pintadas de vermelho desbotado, varanda coberta na frente, telhado de zinco; ao lado, um guincho de madeira com manivela e corda (para puxar o bote); um varal de rede de pesca esticado entre dois postes, boias de cortiça penduradas; uma pilha de remos encostada na parede e um barril de chuva.
Peças: `casa`, `varanda`, `apoio_guincho`, `apoio_rede_varal`, `apoio_remos`, `apoio_barril`. Tri máx. 4.800.
```

### 5C — Galpão da balsa
*Arquivo: `iapo_galpao_balsa` · Medidas: 15 m x 11 m x 6,5 m*
```
{REGRAS TÉCNICAS DO JOGO} {REGRAS DO POUSO} {ESTILO DA FASE 5}

OBJETO: Galpão da balsa
NOME DO ARQUIVO: iapo_galpao_balsa.blend
DESCRIÇÃO: Um galpão aberto de um lado, de estrutura de madeira e telhado de zinco, abrigando um pedaço de balsa em seco sobre calços (convés de tábuas e uma hélice de ferro presa); uma pequena sala fechada no fundo (a porta de dormir) com um beliche visível pela janela; corrente grossa de ferro pendurada numa viga; âncora de ferro encostada na parede; barris e um monte de cordas.
Peças: `galpao`, `balsa_seco`, `sala_fundo`, `apoio_ancora`, `apoio_corrente`, `apoio_barris`. Tri máx. 5.500.
```

---

## FASE 6 — Muros de Capão Alto, 1760: a capela e o paiol

**ESTILO DA FASE 6:**

```
ESTILO VISUAL DESTA FASE: 3D de animação estilizado, pintado à mão. Época: 1760, fazenda dos Campos Gerais, noite de lampiões a querosene (aqui só os suportes, sem luz). Taipa de pilão, telha de barro, madeira lavrada a machado, ferro de forja. Paleta: taipa ocre-claro (#b89a6a), telha vermelha (#9a4a2c), madeira escura (#4a3626), cal branca suja, ferro preto (#2a2a2c), verde-musgo nas bases. Muros baixos e largos, quinas arredondadas.
```

### 6A — Capela de taipa
*Arquivo: `capao_capela_taipa` · Medidas: 12 m x 11 m x 7 m*
```
{REGRAS TÉCNICAS DO JOGO} {REGRAS DO POUSO} {ESTILO DA FASE 6}

OBJETO: Capela de taipa da fazenda
NOME DO ARQUIVO: capao_capela_taipa.blend
DESCRIÇÃO: Capelinha de taipa caiada, telhado de telha de barro de duas águas, empena frontal com um campanário vazado de um vão e um sino de bronze; porta de madeira em arco; adro (pátio) à frente delimitado por um muro baixo de taipa com portão aberto; uma cruz de madeira num pedestal e dois bancos de tora no adro.
Peças: `capela`, `telhado`, `campanario`, `sino`, `apoio_muro_adro`, `apoio_cruz`, `apoio_bancos`. Tri máx. 4.500.
```

### 6B — Paiol
*Arquivo: `capao_paiol` · Medidas: 12 m x 10 m x 6 m*
```
{REGRAS TÉCNICAS DO JOGO} {REGRAS DO POUSO} {ESTILO DA FASE 6}

OBJETO: Paiol de fazenda
NOME DO ARQUIVO: capao_paiol.blend
DESCRIÇÃO: Paiol de tábuas sobre esteios de pedra (60 cm de altura, contra rato), telhado de telha de barro de beiral largo cobrindo um alpendre, uma escadinha de madeira até a porta (a de dormir); no alpendre, sacos de mantimentos empilhados e uma balança de braço; em volta, um curral baixo de estacas e uma carroça de duas rodas sem os bois.
Peças: `paiol`, `esteios`, `telhado`, `apoio_escada`, `apoio_balanca`, `apoio_curral`, `apoio_carroca`. Tri máx. 5.000.
```

### 6C — Casa de agregado
*Arquivo: `capao_casa_agregado` · Medidas: 11 m x 10 m x 5 m*
```
{REGRAS TÉCNICAS DO JOGO} {REGRAS DO POUSO} {ESTILO DA FASE 6}

OBJETO: Casa de agregado com mangueira
NOME DO ARQUIVO: capao_casa_agregado.blend
DESCRIÇÃO: Casa pequena de taipa, telhado de telha de barro de duas águas com beiral largo, varanda de chão batido com um banco, uma porta e uma janela de madeira; um muro baixo de taipa em L em volta de um quintal, uma mangueira (árvore) frondosa de tronco grosso à esquerda, um forno de barro redondo e uma pilha de lenha.
Peças: `casa`, `telhado`, `apoio_muro_l`, `apoio_mangueira`, `apoio_forno`, `apoio_lenha`. Tri máx. 5.000 (a mangueira pode ser low-poly, 800 tri).
```

---

## FASE 7 — Arenitos de Vila Velha, 1820: a lapa

**ESTILO DA FASE 7:**

```
ESTILO VISUAL DESTA FASE: 3D de animação estilizado, pintado à mão, com um toque de "oeste esquisito". Época: 1820, as torres de arenito de Vila Velha, céu alaranjado, vento forte, chuva abrindo figuras na pedra. Arenito em camadas, couro, lona, corda. Paleta: arenito laranja-ferrugem (#b8643a), ocre-claro (#d8a868), sombra roxa-marrom, lona suja (#c9b890), madeira seca cinza, ferro enferrujado. Pedras com camadas horizontais e buracos de erosão.
```

### 7A — Acampamento sob a lapa
*Arquivo: `arenito_lapa_acampamento` · Medidas: 14 m x 10 m x 7 m*
```
{REGRAS TÉCNICAS DO JOGO} {REGRAS DO POUSO} {ESTILO DA FASE 7}

OBJETO: Acampamento sob a lapa
NOME DO ARQUIVO: arenito_lapa_acampamento.blend
DESCRIÇÃO: Um grande bloco de arenito em camadas formando um beiral/lapa de 6 m de vão; sob ele, uma barraca de lona armada contra a parede de pedra (a entrada é a porta de dormir), um jirau de varas para couros, dois barris, uma trempe de ferro (suporte vazio, sem caldeirão) e um fardo de carga; a lapa é rugosa, com camadas e buracos.
Peças: `lapa`, `barraca_lona`, `apoio_jirau`, `apoio_barris`, `apoio_trempe`, `apoio_fardo`. Tri máx. 5.000.
```

### 7B — Rancho encostado no arenito
*Arquivo: `arenito_rancho_encostado` · Medidas: 12 m x 10 m x 6 m*
```
{REGRAS TÉCNICAS DO JOGO} {REGRAS DO POUSO} {ESTILO DA FASE 7}

OBJETO: Rancho de tábuas encostado no arenito
NOME DO ARQUIVO: arenito_rancho_encostado.blend
DESCRIÇÃO: Uma parede de arenito de 5 m de altura servindo de fundo; encostado nela, um rancho de tábuas de madeira seca com telhado de uma água de lona e palha, porta de couro; uma cerca de varas para animais, um poço de pedra com uma roldana de madeira e uma pilha de lenha.
Peças: `parede_arenito`, `rancho`, `telhado`, `apoio_cerca`, `apoio_poco`, `apoio_lenha`. Tri máx. 4.800.
```

### 7C — Abrigo no alto da torre
*Arquivo: `arenito_abrigo_torre` · Medidas: 11 m x 10 m x 9 m*
```
{REGRAS TÉCNICAS DO JOGO} {REGRAS DO POUSO} {ESTILO DA FASE 7}

OBJETO: Abrigo no alto de uma torre de arenito
NOME DO ARQUIVO: arenito_abrigo_torre.blend
DESCRIÇÃO: Uma torre de arenito baixa (4 m, laterais verticais com camadas) e achatada em cima, com um pequeno abrigo de lona e varas no topo; uma escada de corda com degraus de madeira pendurada de um lado (a que a porta de dormir fica no pé da escada) e uma escada de troncos grossos do outro; um grande ninho de varas e uma pena de metal (peça simples, só uma pena grande de ferro enferrujado) cravada na pedra.
Peças: `torre`, `abrigo_lona`, `apoio_escada_corda`, `apoio_escada_troncos`, `apoio_pena_metal`. Tri máx. 4.500.
```

---

## FASE 8 — Vila Nova de Castro, 1899: a hospedaria

**ESTILO DA FASE 8:**

```
ESTILO VISUAL DESTA FASE: 3D de animação estilizado, pintado à mão. Época: 1899, vila do Paraná na virada do século, noite de chuva fina, calçamento de paralelepípedo molhado, lampiões a gás. Casario colonial com beirais, janelas de madeira e vidro, ferro fundido. Paleta: reboco ocre-pálido (#c9b48a), telha vermelha escura (#7a3a2a), azul-janela (#3a5a7a), madeira escura, ferro preto (#2a2a2c), latão (#b08d3c), pedra cinza molhada. Janelas com cor sólida (sem transparência).
```

### 8A — Sobrado de sacada
*Arquivo: `vila_sobrado_sacada` · Medidas: 12 m x 10 m x 9 m*
```
{REGRAS TÉCNICAS DO JOGO} {REGRAS DO POUSO} {ESTILO DA FASE 8}

OBJETO: Sobrado de sacada (hospedaria)
NOME DO ARQUIVO: vila_sobrado_sacada.blend
DESCRIÇÃO: Sobrado colonial de dois andares, reboco ocre, telhado de quatro águas de telha vermelha com beiral largo; no andar de cima uma sacada de ferro fundido com guarda-corpo; janelas azuis com bandeira de vidro; porta dupla de madeira no térreo; um poste de lampião a gás ao lado (só o poste e o suporte, sem a chama) e um banco de pedra na entrada; uma calçada de paralelepípedos de 2 m na frente, que não invade o terreiro.
Peças: `sobrado`, `telhado`, `sacada`, `apoio_poste_gas`, `apoio_banco`, `apoio_calcada`. Tri máx. 5.200.
```

### 8B — Casa de pasto
*Arquivo: `vila_casa_pasto` · Medidas: 11 m x 9 m x 5,5 m*
```
{REGRAS TÉCNICAS DO JOGO} {REGRAS DO POUSO} {ESTILO DA FASE 8}

OBJETO: Casa de pasto (botequim e pensão)
NOME DO ARQUIVO: vila_casa_pasto.blend
DESCRIÇÃO: Casa térrea comprida de reboco ocre, telhado de duas águas com beiral de telha vermelha avançado sobre uma calçada; duas portas largas, uma janela de balcão; uma tabuleta vazia pendurada em uma haste de ferro (sem texto); mesas e bancos de madeira no beiral, um barril de cachaça na porta e uma chaminé de tijolo com fumaça modelada (3 nuvens achatadas cinza).
Peças: `casa`, `telhado`, `apoio_mesas_bancos`, `apoio_barril`, `apoio_chamine_fumaca`, `apoio_tabuleta`. Tri máx. 4.500.
```

### 8C — Estalagem com pátio
*Arquivo: `vila_estalagem_patio` · Medidas: 16 m x 13 m x 7 m*
```
{REGRAS TÉCNICAS DO JOGO} {REGRAS DO POUSO} {ESTILO DA FASE 8}

OBJETO: Estalagem com pátio e cocheira
NOME DO ARQUIVO: vila_estalagem_patio.blend
DESCRIÇÃO: Um prédio em L: o corpo principal de um andar com varanda de colunas de madeira e a porta de dormir; a ala menor é a cocheira, aberta, com baias de madeira e cocho; no meio, o pátio de paralelepípedo (fora do círculo do terreiro) com um poço de pedra e um poste de lampião a gás; um portão de ferro fundido aberto no muro baixo.
Peças: `corpo_principal`, `cocheira`, `apoio_patio`, `apoio_poco`, `apoio_poste_gas`, `apoio_portao`. Tri máx. 5.500.
```

---

## FASE 9 — Bosque da Geada Negra, 1953: o refúgio do lenhador

**ESTILO DA FASE 9:**

```
ESTILO VISUAL DESTA FASE: 3D de animação estilizado, pintado à mão. Época: 1953, inverno dos Campos Gerais que não acaba, geada negra, cerração, araucárias cobertas de gelo; a era das serrarias de pinho. Madeira escura molhada, geada branca nas bordas, ferro frio. Paleta: madeira escura (#3a2c20), geada branco-azulado (#dce8f0), cinza-ardósia, verde-escuro de pinho, ferro enferrujado, âmbar fraco nas janelas. A geada é uma camada branca sobre os topos (cor sólida, sem transparência). NÃO é a "cabana gelada" do cenário (aquela é uma armadilha de cristal abandonada): estes são abrigos vivos.
```

### 9A — Cabana de toras
*Arquivo: `geada_cabana_toras` · Medidas: 11 m x 9 m x 5,5 m*
```
{REGRAS TÉCNICAS DO JOGO} {REGRAS DO POUSO} {ESTILO DA FASE 9}

OBJETO: Cabana de toras de pinho
NOME DO ARQUIVO: geada_cabana_toras.blend
DESCRIÇÃO: Cabana de toras horizontais de pinho encaixadas nos cantos, telhado de duas águas de tábuas de pinho com uma camada de geada branca em cima; chaminé de pedra fumegando (fumaça modelada com 3 nuvens achatadas cinza); janelinha com luz âmbar; varanda coberta com uma pilha de lenha até o beiral; um machado cravado num cepo e um monte de pinhas.
Peças: `cabana`, `telhado_geada`, `chamine`, `apoio_lenha`, `apoio_cepo_machado`, `apoio_pinhas`. Tri máx. 4.500.
```

### 9B — Abrigo da serraria
*Arquivo: `geada_abrigo_serraria` · Medidas: 15 m x 12 m x 6,5 m*
```
{REGRAS TÉCNICAS DO JOGO} {REGRAS DO POUSO} {ESTILO DA FASE 9}

OBJETO: Abrigo da serraria
NOME DO ARQUIVO: geada_abrigo_serraria.blend
DESCRIÇÃO: Um galpão aberto de serraria, estrutura de vigas de pinho, telhado de zinco com geada; dentro, uma serra circular grande de ferro num carro de trilhos curtos com uma tora sobre ele; um barracão fechado ao lado (a porta de dormir) com chaminé; pilhas de tábuas empilhadas, toras grossas empilhadas em forma de pirâmide e uma roda d'água pequena parada (peça simples).
Peças: `galpao`, `serra_circular`, `barracao`, `apoio_tabuas`, `apoio_toras`, `apoio_roda_agua`. Tri máx. 5.500.
```

### 9C — Rancho do pinhão
*Arquivo: `geada_rancho_pinhao` · Medidas: 11 m x 10 m x 5 m*
```
{REGRAS TÉCNICAS DO JOGO} {REGRAS DO POUSO} {ESTILO DA FASE 9}

OBJETO: Rancho do pinhão
NOME DO ARQUIVO: geada_rancho_pinhao.blend
DESCRIÇÃO: Rancho baixo e largo de tábuas e palha, telhado de uma água com beiral longo e pingentes de gelo modelados (cones brancos pequenos); uma grande fogueira de brasa apagada em uma cova de pedra sob o beiral (fora do terreiro), um jirau de varas com pinhões secando, um monte de pinhas e um tronco de araucária caído usado como banco.
Peças: `rancho`, `telhado_gelo`, `apoio_cova_fogo`, `apoio_jirau_pinhao`, `apoio_pinhas`, `apoio_tronco_banco`. Tri máx. 4.500.
```

---

## FASE 10 — Cânion Guartelá, 1871: o abrigo do paredão

**ESTILO DA FASE 10:**

```
ESTILO VISUAL DESTA FASE: 3D de animação estilizado, pintado à mão. Época: o clímax, convergência de eras: o cânion Guartelá com paredões altos, raios temporais cruzando o ar. Paleta: arenito laranja-escuro (#a8542c), cinza-pedra, madeira de várias eras, detalhes de azul-pulso (#4a90e0) e dourado (#c8a030) só em pequenas peças emissivas simples (cor sólida). Mistura de materiais de outras eras permitida na variante C.
```

### 10A — Gruta com fachada
*Arquivo: `guartela_gruta_fachada` · Medidas: 14 m x 10 m x 8 m*
```
{REGRAS TÉCNICAS DO JOGO} {REGRAS DO POUSO} {ESTILO DA FASE 10}

OBJETO: Gruta com fachada de madeira no paredão
NOME DO ARQUIVO: guartela_gruta_fachada.blend
DESCRIÇÃO: Um trecho do paredão do cânion (7 m de altura) com uma gruta funda em arco; a boca da gruta tapada por uma fachada de tábuas escuras com uma porta e um janelão; uma pintura rupestre simples (5 figuras de ocre em relevo raso, só cor) ao lado da boca; um pequeno cocho de pedra, uma pilha de lenha e um poste de ferro com um braço vazio para o lampião.
Peças: `paredao_gruta`, `fachada`, `apoio_pintura`, `apoio_cocho`, `apoio_lenha`, `apoio_poste`. Tri máx. 5.000.
```

### 10B — Plataforma na cornija
*Arquivo: `guartela_plataforma_cornija` · Medidas: 12 m x 10 m x 9 m*
```
{REGRAS TÉCNICAS DO JOGO} {REGRAS DO POUSO} {ESTILO DA FASE 10}

OBJETO: Plataforma de tábuas sobre a cornija
NOME DO ARQUIVO: guartela_plataforma_cornija.blend
DESCRIÇÃO: Uma saliência (cornija) de 8 x 5 m do paredão a 2 m do chão, sobre a qual há uma plataforma de tábuas com corrimão de corda, uma barraca de lona pequena (a porta de dormir) e um guincho de cesto; duas escadas de madeira sobem à cornija (uma de cada lado); embaixo, vigas de pau-a-pique sustentam a plataforma como um balcão; uma bandeira de pano rasgado num mastro.
Peças: `cornija`, `plataforma`, `barraca`, `apoio_escadas`, `apoio_guincho`, `apoio_bandeira`. Tri máx. 5.000.
```

### 10C — Abrigo das quatro eras
*Arquivo: `guartela_abrigo_quatro_eras` · Medidas: 13 m x 11 m x 6,5 m*
```
{REGRAS TÉCNICAS DO JOGO} {REGRAS DO POUSO} {ESTILO DA FASE 10}

OBJETO: Abrigo das quatro eras (colcha de retalhos)
NOME DO ARQUIVO: guartela_abrigo_quatro_eras.blend
DESCRIÇÃO: Uma casa que é uma colcha de retalhos de épocas: a parede da frente é de taipa ocre (1760), o lado direito é feito de dormentes e trilhos de ferro enferrujado (1901), o fundo é um muro de pedras encaixadas sem barro (1701) e o lado esquerdo é um paredão de cristal azul (1884); o telhado é de telha vermelha com um cano de latão saindo. Uma pequena peça brilhante azul-pulso e dourada (cor sólida) sobre a porta, como emblema do tempo.
Peças: `parede_taipa`, `parede_trilhos`, `parede_pedra`, `parede_cristal`, `telhado`, `apoio_emblema`. Tri máx. 5.000.
```

---

## Depois de gerar

- Nome dos 4 lugares de cada fase (ex.: "Oca de ___", "Trapiche de ___"): proponho que a gente escolha **depois** dos modelos, como foi na Fase 2.
- Para ligar no jogo: uma entrada nova em `Rancho.POUSOS_MODELADOS` (modelo + posição da porta) por variante; e as listas de nomes (`POUSOS`/`ESTACOES`) viram uma lista por fase no `main.gd`.
- Itens "apoio_*" mais genéricos (`cerca`, `fogueira`, `lampiao`) já existem no jogo: se o GPT gerar versões próprias, elas só valem para o conjunto.
