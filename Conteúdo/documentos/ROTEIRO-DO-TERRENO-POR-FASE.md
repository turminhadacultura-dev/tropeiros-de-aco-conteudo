# Roteiro do terreno por fase — Tropeiros de Aço

Rascunho do Claude (16/12/2026), **para o usuário revisar** antes de qualquer código.

## Como funciona hoje
`scripts/worldgen.gd` monta o mapa (384 × 2560 m) com **uma forma só**: a trilha serpenteia (spline) dentro de um vale, as encostas sobem 48–66 m dos dois lados e 4 serras cruzam o vale. A fase só muda: `vale` (largura), `mata` (densidade) e `agua` (nível).
Resultado: as 10 fases têm a mesma silhueta, só repintada.

## Como mudar (proposta técnica)
Novo campo em `data/fases.json` → `"terreno": { "forma": "...", ... }`. `raw_height()` passa a escolher a fórmula pela `forma`. A Fase 1 usa `"vale"` (o que existe hoje) e **não muda nada**.

Formas novas a implementar: `canion`, `corredeira`, `planalto_muros`, `arenito`, `vila`, `bosque_gelo`, `furnas`, `ferrovia`.

**Regras que valem para todas** (para não quebrar o jogo):
- A trilha continua sendo a spline de sul a norte; ela nunca passa de ~35° de inclinação (o corpo não sobe mais de 50°).
- As 10 tocas ficam em terra plana e escondidas (mata, rocha ou construção), a 55–95 m da trilha.
- As pontas do mapa continuam fechadas (sem "fim do mundo" visível).
- Os pousos/estações, a fenda (3 esconderijos) e a arena do chefão (clareira de ~18 m na última toca) precisam de chão plano: o gerador já abre clareira (`_stamp_clearing`), isso se mantém.
- Cada forma precisa passar no autoteste da fase (`--fase=N`) e no bench (meta: sem perda de FPS).

---

## Fase 1 — Caminho de Viamão (1871) · forma `vale` (atual)
Coxilhas suaves de campo sulino, capões de araucária, riacho e vau do Iapó. Encostas baixas e arborizadas. **Não muda.**

## Fase 2 — Caminho dos Trilhos (1901) · forma `ferrovia`
- **Silhueta:** vale mais aberto e **plano**, com a linha reta do trem cortando a trilha. Cortes de terra (barrancos) nos dois lados onde a linha passa, aterros nas travessias.
- **Marcas:** 2 cortes de rocha com a ponte de ferro; boca de túnel em cada ponta (já existe); pátios de manobra nas estações.
- **Altura:** encostas médias (25–35 m), sem serras isoladas; platôs pequenos nas estações.
- **Clima de lugar:** chuva, neblina baixa, sucata espalhada.

## Fase 3 — Caminho de Peabiru (1701) · forma `mata_ruinas`
- **Silhueta:** vale **fechado e úmido**, mata fechada de araucária; trilha de grama pisada.
- **Marcas:** morros arredondados, clareiras circulares com ruínas de pedra (muro, círculo, altar), uma imbuia oca.
- **Altura:** encostas médias, cobertas; sem rocha exposta.
- **Clima de lugar:** neblina espessa (2,2), pouca visibilidade — a trilha é a única referência.

## Fase 4 — Furnas do Espelho (1884) · forma `furnas`
- **Silhueta:** terreno **de dolinas**: buracos redondos profundos (furnas) com paredões de arenito e fundo com água espelhada, cercados por platôs.
- **Marcas:** 4 paredões de cascata (já existem) encaixados nas bordas das furnas; cristais nas paredes; platôs a ~3 m para o eco.
- **Altura:** chão irregular, degraus; o ar leve/pesado (gravidade) deve ser perceptível nos desníveis.
- **Clima de lugar:** céu violeta, névoa colorida.

## Fase 5 — Corredeiras do Rio Iapó (1935) · forma `corredeira`
- **Silhueta:** **o rio é a forma**: um vale largo e baixo com o Iapó cortando em S, margens de barranco, ilhotas e bancos de pedra.
- **Marcas:** 4 canais de corredeira (já cavados no vau), pedras meio submersas, correnteza visível; margens em rampa suave (~49°) onde se entra/sai nadando.
- **Altura:** encostas baixas (15–25 m) para o rio dominar; água alta (`agua` +0,5).
- **Clima de lugar:** chuva e monção.

## Fase 6 — Muros de Capão Alto (1760) · forma `planalto_muros`
- **Silhueta:** **campo aberto e ondulado** (coxilhas largas) em vez de vale encaixado; poucas árvores, capões isolados.
- **Marcas:** muros de pedra seca e taipa cortando o campo, portões, currais, lampiões; a fazenda no alto de uma coxilha. A furtividade pede **corredores entre muros**.
- **Altura:** relevo manso (8–15 m), sem paredões; horizonte longo.
- **Clima de lugar:** vento, céu claro, grama alta.

## Fase 7 — Arenitos de Vila Velha (1820) · forma `arenito`
- **Silhueta:** **campo seco com torres de arenito** isoladas (como as formações reais): colunas, taças, "camelo", "bota" de 15–40 m de altura.
- **Marcas:** esculturas de pedra como pontos de escalada (o desafio é trepar); a Taça, o Camelo e a Bota para o enigma de sombras; cânions rasos entre as torres.
- **Altura:** chão plano com agulhas verticais; vegetação rala (`arvores` 0,5).
- **Clima de lugar:** vento forte (1,8), luz laranja de poente.

## Fase 8 — Vila Nova de Castro (1899) · forma `vila`
- **Silhueta:** **uma cidade de verdade**: terreno quase plano num platô, com ruas de paralelepípedo em grade irregular, casas coladas, praça com igreja e sinos, becos.
- **Marcas:** casas de 1–2 andares com telhados (rota de telhado em telhado), sobrado, estação, chafariz; muros baixos. Fora da vila, só um anel de campo e mata baixa.
- **Altura:** chão plano com ligeiro declive; **a "altura" vem dos edifícios**, não do terreno.
- **Clima de lugar:** noite, chuva fina, lampiões acesos.
- **Atenção técnica:** é a forma mais diferente (precisa de gerador de quarteirões, não de ruído). Fazer por último, e mostrar no `--shot` antes de ligar.

## Fase 9 — Bosque da Geada Negra (1953) · forma `bosque_gelo`
- **Silhueta:** floresta densa sobre **placas de gelo**: planícies congeladas entremeadas de bosques, lagos congelados, tocos e troncos caídos.
- **Marcas:** gelo liso (escorrega — o desafio), poças rachadas, pinheiros pretos; clareiras para a luta do Lobo.
- **Altura:** relevo suave (10–20 m), encostas cobertas de neve.
- **Clima de lugar:** neve, cerração (2,0).

## Fase 10 — Paredões do Cânion Guartelá (1871) · forma `canion`
- **Silhueta:** **o cânion**: dois paredões verticais de 80–120 m, um de cada lado, com o fundo estreito (30–50 m de largura) onde a trilha corre; o rio no fundo.
- **Marcas:** paredões de rocha nua com cornijas e pinturas rupestres; desabamentos de blocos no fundo; cachoeira numa das pontas; a máquina do Comandante Corvo na boca do cânion.
- **Altura:** o fundo é plano; as paredes são **quase verticais** (usar `smoothstep` curto, ~12 m em vez de 75 m) — só visual e colisão, nunca para andar.
- **Clima de lugar:** chuva, vento forte, céu fechado.
- **Atenção técnica:** parede vertical gera "esticamento" de textura no shader do terreno; usar mapeamento triplanar ou uma malha de rocha à parte.

---

## Ordem sugerida (do mais barato ao mais caro)
1. **Fase 10 (cânion)** e **Fase 7 (arenito)** — só mexem na fórmula de altura + peças de rocha. Dão o maior efeito visual.
2. **Fase 5 (rio)** e **Fase 9 (gelo)** — ajustam largura/curvas do vale e a água.
3. **Fase 6 (campo com muros)** e **Fase 2 (ferrovia)** — relevo mais manso + props.
4. **Fase 4 (furnas)** e **Fase 3 (mata/ruínas)**.
5. **Fase 8 (vila)** — gerador próprio, maior risco.

Uma forma por sessão, cada uma com `--shot`, autoteste e bench antes de commitar.
