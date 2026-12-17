# Plugin Android - Voz Offline (Vosk)

Este diretório contém a base do plugin Android para reconhecimento de voz offline com Vosk.

## Status
- O jogo já funciona sem o plugin (modo texto).
- O plugin é carregado automaticamente no Android quando disponível (`LayLayVoice`).

## Como funciona (planejado)
1. O plugin carrega o modelo PT em `assets/vosk-model/pt`.
2. Inicia captura de áudio (RECORD_AUDIO).
3. Envia resultados parciais/finais para o GDScript via sinais:
   - `on_partial_result(text)`
   - `on_final_result(text)`
   - `on_error(message)`
   - `on_ready()`

## Build do plugin (avançado)
Compilar o AAR do plugin e colocar em `android/plugins/` com o mesmo nome do `.gdap`.
Este passo pode ser automatizado no CI em uma evolução do projeto.

## Observação
A integração final de voz depende do ambiente Android/Godot plugin v2. O projeto foi estruturado para aceitar esse plugin sem mudar a lógica do jogo.
