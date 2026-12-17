# Como adicionar suas ilustrações da Lay Lay

## Onde colocar
Pasta: `assets/characters/laylay/`

## Arquivos atuais (artes vetoriais inspiradas nas fotos)
- `laylay_idle.svg` — pose parada (usada em repouso)
- `laylay_dynamic.svg` — pose dinâmica (usada em pular, dançar, andar e enterrada)
- `laylay_portrait.svg` — busto com jaqueta rosa (também é o ícone do app)
- `placeholder_avatar.svg` — cópia da pose parada (compatibilidade)

## Opção mais simples para trocar pelas suas imagens
1. Substitua os arquivos mantendo os mesmos nomes (SVG), ou
2. Salve suas imagens como PNG e ajuste os caminhos em `actors/LayLay.tscn` e `scripts/LayLay.gd`.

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

## Ícone do app
- `icon.svg` (na raiz do projeto — hoje é o busto da Lay Lay de jaqueta rosa)

Você pode substituir por PNGs/JPGs/SVGs mais detalhados (mantenha os nomes ou atualize as cenas).

## Observação
Como você quer usar o nome/visual da série para uso pessoal, mantenha o repositório como **privado** se ele conter materiais protegidos.
