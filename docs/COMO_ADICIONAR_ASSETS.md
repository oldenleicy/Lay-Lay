# Como adicionar suas ilustrações da Lay Lay

## Onde colocar
Pasta: `assets/characters/laylay/`

## Opção mais simples (recomendada)
1. Coloque sua imagem como `assets/characters/laylay/placeholder_avatar.svg` (substituindo), ou
2. Salve como `assets/characters/laylay/laylay.png` e altere a textura na cena `actors/LayLay.tscn`.

## Para dar profundidade (2D em camadas)
Você pode separar a personagem em partes:
- corpo
- cabeça
- cabelo
- braço da frente
- braço de trás

Isso permite animar melhor e dar sensação de profundidade.

Sugestão de estrutura:
```text
assets/characters/laylay/
  laylay_body.png
  laylay_head.png
  laylay_arm_front.png
  laylay_arm_back.png
  laylay_hair.png
```

Depois, abra `actors/LayLay.tscn` no Godot e troque o `Sprite2D` por vários sprites em camadas.

## Cenários
- Quarto: `assets/backgrounds/bedroom_far.svg`, `bedroom_mid.svg`
- Quadra: `assets/backgrounds/court_far.svg`, `court_mid.svg`

Você pode substituir por PNGs/JPGs/SVGs mais detalhados (mantenha os nomes ou atualize as cenas).

## Observação
Como você quer usar o nome/visual da série para uso pessoal, mantenha o repositório como **privado** se ele conter materiais protegidos.
