# Caminho das Tropas — versão Android

Esta pasta é uma **cópia** do jogo da pasta `..\caminho-das-tropas`, mais uma camada só do Android.
**Não edite o jogo aqui**: mude na pasta principal (em qualquer PC) e sincronize.
Tudo o que for copiado da principal é sobrescrito na próxima sincronização.

## O que é só desta pasta

| Arquivo | Para quê |
|---|---|
| `mobile/mobile.gd` | Autoload "Mobile": joystick, arrasto para olhar, botões (Pular, Ação, Correr, Diário, Lanterna, Assobio, pausa, Voltar; Golpe só durante a luta com um chefão), botão "voltar" do Android e qualidade gráfica menor no celular. Não altera nenhum script do jogo: aperta as mesmas ações do teclado. |
| `mobile/projeto_extra.godot` | Configurações juntadas ao `project.godot` (renderizador Mobile, texturas ETC2/ASTC, paisagem, sombras menores). |
| `mobile/sincronizar.py` | Copia a pasta principal para cá e refaz o `project.godot`. Com `--apk`, roda o autoteste e gera o APK. Avisa se o jogo ganhou uma ação nova sem botão de toque. |
| `mobile/vigiar.py` | Avisa quando a pasta principal muda e fica 3 min parada. |
| `export_presets.cfg` | Preset "Android" (arm64, APK de debug assinado). |
| `Sincronizar.bat`, `GerarAPK.bat` | Atalhos de dois cliques. |
| `build/CaminhoDasTropas.apk` | O APK gerado. |

## Gerar o APK

Dois cliques em `GerarAPK.bat` (sincroniza, roda o autoteste e gera `build\CaminhoDasTropas.apk`).

Ferramentas, já instaladas **neste PC**:
- JDK 17: `C:\Program Files\Microsoft\jdk-17.0.21.103-hotspot`
- Android SDK: `C:\Users\eabri\AndroidTools\sdk`
- modelos do Godot 4.7.2 e chave de debug: `%APPDATA%\Godot`

No **notebook** (RTX 3050), instalado em 08/12/2026:
- JDK 21: `C:\Program Files\Eclipse Adoptium\jdk-21.0.13.10002-hotspot`
- Android SDK: `C:\Users\E.Brizola\AndroidTools\sdk` (platform-tools, build-tools 35.0.1, android-35)
- modelos do Godot 4.7.2 e chave de debug: `%APPDATA%\Godot`

## Instalar no celular

1. Copie o `.apk` para o celular (cabo, Google Drive, WhatsApp para você mesmo...).
2. Abra o arquivo no celular e permita "instalar apps desconhecidos" quando ele pedir.

Ou, com o celular no cabo e a depuração USB ligada:
`C:\Users\eabri\AndroidTools\sdk\platform-tools\adb install -r build\CaminhoDasTropas.apk`

## Testar os controles de toque no PC

`Godot_v4.7.2-stable_win64_console.exe --path . --rendering-method mobile -- --touch --mobile-quality`
(o mouse faz o papel do dedo).

## Ainda falta
- Testar em celular de verdade: desempenho (FPS), tamanho dos botões, sensibilidade do arrasto.
- Se ficar pesado: menos grama e vegetação, distância de visão menor (em `mobile.gd`, `_apply_quality`).
- APK de release para a Play Store (precisa de chave própria e do formato AAB).
