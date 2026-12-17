# Lay Lay (Jogo Android - Godot 4)

Jogo 2D com a **Lay Lay** (avatar estilo série), comandos de voz **offline** (PT-BR), missões e desbloqueio de cenários.

## 📲 Baixar o APK (Android)

👉 **[Clique aqui para baixar o LayLay-android.apk](https://github.com/oldenleicy/Lay-Lay/releases/download/v1.0.0/LayLay-android.apk)**

Instale no celular Android (arm64, Android 5.0+). Se pedir, permita "Instalar apps desconhecidos".

> Uso pessoal. As artes vetoriais da Lay Lay foram feitas para este projeto, inspiradas nas fotos de referência.

## O que já vem pronto

- Projeto Godot 4 (2D) pronto para abrir/exportar
- Cena inicial: **Quarto da Lay Lay**
- Cenário desbloqueável: **Quadra de Basquete**
- Sistema de comandos por texto (funciona no PC) + integração para voz offline no Android (plugin Vosk)
- Respostas prontas em português (`data/responses_pt.json`)
- Missões com desbloqueio de comandos/cenários (`data/missions.json`)
- Salvamento local do progresso (`user://save.json`)
- Workflow do GitHub Actions para gerar APK (artifact para download)

## Como jogar (MVP)

1. Comece no quarto.
2. Fale ou digite comandos começando com **"Lay Lay..."**.
3. Complete missões para desbloquear ações e a quadra.

### Comandos iniciais / desbloqueáveis
- `Lay Lay, oi` (inicial)
- `Lay Lay, pula` (desbloqueia na missão 1)
- `Lay Lay, pega a bola` (desbloqueia na missão 2)
- `Lay Lay, dança` (desbloqueia na missão 3)
- `Lay Lay, faz um dunk` (desbloqueia na missão 3; objetivo da missão 4)
- `Lay Lay, vai pra quadra` / `Lay Lay, volta pro quarto` (desbloqueia após missão 4)

Também funciona digitar no campo de texto (útil para testes no PC).

## Visual da Lay Lay

O jogo já vem com a Lay Lay em **arte vetorial (SVG)** inspirada nas fotos de referência:

- `assets/characters/laylay/laylay_idle.svg` — pose parada (jaqueta amarela, mangas de onça, calça preta, polainas vermelhas e tênis de onça)
- `assets/characters/laylay/laylay_dynamic.svg` — pose dinâmica (usada ao pular, dançar, andar e fazer a enterrada)
- `assets/characters/laylay/laylay_portrait.svg` — busto com jaqueta rosa e brincos rosas (também é o ícone do app em `icon.svg`)

Para trocar pelas suas imagens originais, substitua os arquivos em `assets/characters/laylay/` (veja `assets/characters/laylay/README.md`).

Dica: para mais profundidade 2D, use PNG com fundo transparente e/ou separe em camadas (corpo, cabelo, braço).

## Como baixar o APK pelo GitHub Actions

1. Faça push deste projeto para o GitHub (branch `main`).
2. Abra a aba **Actions** do repositório.
3. Rode o workflow **Build Android APK** (ou aguarde o push disparar).
4. Ao terminar, baixe o artifact **laylay-android-debug-apk**.
5. Instale o APK no celular (pode ser necessário permitir instalação de apps desconhecidos).

## Rodar no PC (teste rápido)

1. Instale o [Godot 4.3](https://godotengine.org/download).
2. Abra o projeto (`project.godot`).
3. Execute a cena principal.
4. Use o campo de texto para testar os comandos.

## Voz offline (Android)

O projeto está preparado para reconhecimento offline em PT-BR com **Vosk**:
- O workflow baixa o modelo `vosk-model-small-pt-0.3` para `assets/vosk-model/pt`.
- O código do jogo chama um plugin Android (`LayLayVoice`) quando disponível.
- O código-fonte base do plugin fica em `android/plugins/` (para evolução).

> Observação: a integração de voz no Android depende do plugin Vosk compilado para Godot 4. No MVP, o jogo já funciona 100% com comandos por texto e com a estrutura pronta para voz.

## Estrutura

```text
.
├── actors/                 # Avatar e objetos
├── assets/                 # Imagens (substitua pelos seus assets da Lay Lay)
├── data/                   # Respostas e missões (JSON)
├── docs/                   # Documentação
├── scenes/                 # Cenas (Main, Quarto, Quadra, UI)
├── scripts/                # Lógica (voz, comandos, missões, save)
├── android/plugins/        # Base do plugin de voz Android (Vosk)
└── .github/workflows/      # Build do APK no GitHub Actions
```

## Personalização rápida

- Respostas da Lay Lay: `data/responses_pt.json`
- Missões/desbloqueios: `data/missions.json`
- Comandos e parsing: `scripts/CommandRouter.gd`

## Próximos passos (futuro)

- Completar plugin Vosk Android (voz offline 100% no APK)
- Mais cenários e mini-jogos
- Comandos do dispositivo (volume/brilho) com permissões
- Mais animações e camadas da personagem
