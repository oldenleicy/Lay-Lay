# Comandos (PT-BR)

Todos os comandos devem começar com **"Lay Lay"** (o jogo também aceita variações como "lei lei" dependendo do reconhecimento).

## Disponíveis no início
- **Lay Lay, oi** / **olá** → a Lay Lay responde

## Desbloqueáveis por missão
- **Lay Lay, pula** / **salta** → pula
- **Lay Lay, pega a bola** → anda até a bola e pega
- **Lay Lay, dança** → faz uma dança
- **Lay Lay, faz um dunk** / **enterra** → vai até a cesta e faz enterrada
  (os dois são desbloqueados juntos na missão 3)
- **Lay Lay, vai pra quadra** → troca para o cenário Quadra (desbloqueado ao completar a missão 4)
- **Lay Lay, volta pro quarto** → troca para o cenário Quarto

## Exemplos de frases naturais
- "Lay Lay, pega na bola e faz um dunk" (o parser detecta a intenção de dunk)
- "Lay Lay, salta"
- "Lay Lay, vamos pra quadra"

## Como adicionar um novo comando

1. Adicione o desbloqueio inicial em `scripts/SaveManager.gd` (ou em uma missão no `data/missions.json`).
2. Adicione a detecção da frase em `scripts/CommandRouter.gd` (`_match_action`).
3. Trate a ação em `scripts/GameManager.gd` (`_execute_action`).
4. (Opcional) adicione respostas em `data/responses_pt.json`.

## Ideias para o futuro (dispositivo)
- "Lay Lay, aumenta o volume"
- "Lay Lay, diminui o volume"
- "Lay Lay, aumenta o brilho"
- "Lay Lay, diminui o brilho"

Esses comandos vão exigir permissões/configurações específicas no Android.
