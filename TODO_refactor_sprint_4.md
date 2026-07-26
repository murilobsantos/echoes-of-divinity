# Arquivo histórico — Refactor Echoes of Divinity

> O estado central, layers e entidades visuais foram implementados e a lista
> ativa está em `TODO_refactor_sprint_5.md`. Este arquivo permanece apenas como
> registro da intenção inicial da refatoração. Itens concluídos foram marcados
> para não contradizer a sprint ativa.

## Dia 1 — Estado central + remover DOM da lógica
- [x] Criar `echoes-of-divinity/data/gameState.js` com `createInitialGameState()` e estrutura central (`currentRoom`, `player`, `world`, `combat`, `interaction`, `phase`, `messages`).
- [ ] Atualizar `game.js` para:
  - [x] importar `createInitialGameState`
  - [x] remover qualquer acesso a DOM (`document.getElementById`, `textContent`, `innerHTML`, botões)
  - [x] trocar chamadas `renderPlaying/renderDeath/renderFinal/renderIntro` por atualização do `state.phase` e `state.messages`.
  - [x] centralizar troca de fase e limpar/reativar `state` via `resetGame`.
- [x] Ajustar `renderer.js` para consumir o `state` sem precisar de chamadas vindas da lógica (render único por frame).

## Dia 2 — Layers (terrain vs entities vs effects)
- [ ] Ajustar `renderer.js` para desenhar:
  - [x] terreno em `layer-terrain`
  - [x] player/echo/enemy em `layer-entities`
  - [x] efeitos em `layer-effects`

## Dia 3 — Personagem como entidade visual
- [x] Implementar o Viajante do Eco como sprite humanoide e renderizá-lo.

## Dia 4 — Ecos como entidades com pulse
- [x] Implementar `.entity.echo` com animação pulse e renderização por estado.

## Dia 5 — Inimigos como entidade
- [x] Implementar o Guardião como sprite humanoide e remover texto/token de inimigo.

## Dia 6 — Câmera seguindo jogador
- [x] Ajustar câmera e garantir que mundo segue o player.

## Dia 7 — Partículas ao absorver eco
- [x] Criar spawn de partículas em `state.effects`/evento.
- [x] Renderer consome e anima partículas.

## Testes finais (sempre)
- [ ] Rodar `node serve.js` e testar manualmente fluxo completo.

