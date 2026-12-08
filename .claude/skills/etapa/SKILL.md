---
name: etapa
description: Fecha uma etapa do jogo Caminho das Tropas / Tropeiros de Aço — roda o autoteste e o bench, confere as capturas, atualiza o CLAUDE.md e entrega ao usuário os comandos do git (commit + tag) para ele digitar. Use quando o usuário disser "fecha a etapa", "commita", "termina essa parte" ou pedir para fechar o trabalho.
---

# Fechar uma etapa

O ritual de fechar uma etapa do jogo. **Não copie a pasta para `backups\`**: o histórico
são as tags do git.

## 1. Conferir o que mudou

```powershell
cd "C:\Users\E.Brizola\OneDrive\Desktop\PROJETO\Tropeiros de Aço"
git status
git diff --stat
```

## 2. Testar (sempre)

```powershell
godot_console --headless --path . -- --selftest     # precisa terminar em "RESULTADO: TUDO OK"
godot_console --path . -- --bench                    # FPS medio e 1% pior
```

O **baseline deste notebook é 7 falhas** (vigia 2, salteador 1, onça 3, desmaio 1).
Sete falhas = sem regressão. Mais que isso = consertar antes de fechar. Menos que isso
= alguma coisa parou de ser testada; investigate.

## 3. Conferir as capturas

Rode as capturas do que mudou (ver `LEIAME.md`) e **olhe** as imagens. Texto que não
aparece na tela não existe.

## 4. Atualizar o CLAUDE.md do jogo

Em `Tropeiros de Aço/CLAUDE.md`, acrescente a seção da etapa: o que mudou, em quais
arquivos, o resultado do teste e do bench, e o que ficou para a próxima.

## 5. Sincronizar o espelho Android — **NÃO FAZER AGORA**

**Decisão do usuário (07/12/2026): o espelho Android só é sincronizado no fim do
projeto, quando o jogo estiver pronto com as 10 fases jogáveis.** Até lá, **não rode**
`mobile/sincronizar.py` e não gere APK.

Enquanto isso, o espelho Android fica parado na Etapa 14 (ele já tem a Etapa 14, de
07/12/2026). Se o usuário pedir a sincronia, ou quando as 10 fases estiverem jogáveis,
aí sim:

```powershell
cd "C:\Users\E.Brizola\OneDrive\Desktop\PROJETO\Conteúdo\caminho-das-tropas-android"
python mobile/sincronizar.py
```

(Só copia. O APK é gerado pelo usuário depois, com `GerarAPK.bat`.)

## 6. O git — o usuário digita

**Não commite nem publique sozinho.** Mostre os comandos e explique o que cada um faz:

```powershell
cd "C:\Users\E.Brizola\OneDrive\Desktop\PROJETO\Tropeiros de Aço"
git status                                   # 1. ver o que mudou
git diff --stat                              # 2. ver o tamanho
git add -A                                   # 3. pôr tudo na caixa
git status                                   # 4. conferir a caixa
git commit -m "Etapa N: o que mudou" -m "detalhe"   # 5. gravar
git tag -a etapaN -m "Etapa N: o que mudou"  # 6. marcar a etapa
git log --oneline -3                         # 7. ver o histórico
```

O `git push origin main --tags` só quando o usuário disser que quer publicar.

## 7. Fechar

Diga ao usuário: o que a etapa entregou, o resultado do teste, a tag criada e o que
ficou para a próxima etapa. Se a etapa seguinte já estiver clara no `CLAUDE.md`,
recomende-a em uma linha.
