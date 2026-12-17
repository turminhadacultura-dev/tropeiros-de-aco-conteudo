# Plano: inventário, fome, sede e roupa de inverno (Etapas 41 a 44)

Escrito em 16/12/2026, **só o plano — nada foi implementado**. Pedido do usuário: o jogador tem fome e sede, precisa comer e
beber; já vem com o cantil para encher no rio; o inventário serve para as armas e para a roupa de inverno.
Regra do usuário (vale para tudo): **não pode virar obrigação constante** (mesmo espírito da madrinha, Etapa 40).

## O que já existe e serve de base
- Itens como flags: `item_botas`, `item_borduna`, `item_facao`, `item_madrinha` (`main.gd`, `_aplicar_itens`).
- Salvamento: `_flags` (ConfigFile, seção `progresso`) — sobrevive ao salto entre fases.
- Vida: `vida`/`VIDA_MAX`, `_hurt`, `dangers_on` (desliga os perigos no autoteste).
- Interação por foco: `_focus_kind` + `_prompt_text()` + `_interact()` (fogo, mula, dormir). A mula já tem [G] (afago).
- Luta: `combate.gd` (a arma hoje é só a flag). Fase 9 (geada) já tem o visual de frio.
- Modelo de teste síncrono: `_test_madrinha()` (`--so=madrinha`).

## DECISÕES QUE FALTAM (do usuário) — responder antes da Etapa 42
1. **Fome/sede zeradas:** sugestão = nunca morrer: só lentidão, sem regenerar vida e tela "fraca".
2. **Duração dos medidores:** sugestão = 12 a 15 min de jogo, da barra cheia até zero.
3. **Frio da Fase 9:** terceiro medidor, ou só penalidade sem a roupa de inverno?
4. **Água do rio:** o cantil basta, ou precisa ferver no fogo?

## Etapa 41 — O inventário (sem fome ainda)
- `data/itens.json`: id, nome, tipo (comida, bebida, arma, roupa, chave), efeito, empilha, ícone.
- `scripts/inventario.gd` (`class_name Inventario`): adicionar, remover, contar, equipar; grava em `_flags["inventario"]`.
- Migrar `item_botas/borduna/facao` para itens equipáveis, **mantendo a leitura dos saves antigos**.
- Tela do inventário: estado `State.INVENTARIO`, tecla [I], grade, usar e equipar (mouse e toque).
- A arma equipada liga ao `combate.gd`. Ícones: placeholders até a arte do usuário.
- Teste `--so=inventario` (add/remove, equipar, salvar e carregar, migração do save antigo).

## Etapa 42 — Fome, sede e cantil
- `scripts/necessidades.gd`: fome e sede 0..1, descem com o tempo (mais correndo); **pausam** em cena, diálogo, luta, sono
  e quando `dangers_on` é falso (o autoteste não pode quebrar).
- Efeitos conforme a decisão 1 (sem matar). HUD: duas barras pequenas.
- Cantil: foco "água" ao olhar rio/lago → **[E] Encher cantil**; beber numa tecla (sugestão [B]), em goles.
- Dormir no pouso gasta um pouco de fome/sede. Teste `--so=necessidades`.

## Etapa 43 — Comida no mundo e cozinhar
- Pinhão coletável nas araucárias; mantimentos nos pousos; rapadura/charque como recompensa de toca.
- Cozinhar no fogo (reaproveita o foco "fire"); ferver a água se a decisão 4 pedir.
- Conferir que cada item cabe nas 10 eras (charque e rapadura servem de 1701 a 1953).

## Etapa 44 — Roupa de inverno e frio
- Item "roupa de inverno" equipável; Fase 9 com a penalidade/medidor da decisão 3; visual no Chico (se o usuário quiser).
- Teste da Fase 9 sem e com a roupa.

## Fechamento de cada etapa
Uma etapa = um commit + uma tag (`etapa41`...). Autoteste completo e bench **só à noite**, na 3060. Espelho Android só
quando o usuário pedir. Ícones: arte do usuário (Firefly) ou um conjunto simples montado depois.
