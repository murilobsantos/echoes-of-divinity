# Arquivo histórico — Refactor Echoes of Divinity

> O estado central, layers e entidades visuais foram implementados e a lista
> ativa está em `TODO_refactor_sprint_5.md`. Este arquivo permanece apenas como
> registro da intenção inicial da refatoração.

## Dia 1 — Estado central + remover DOM da lógica
- [ ] Criar `echoes-of-divinity/data/gameState.js` com `createInitialGameState()` e estrutura central (`currentRoom`, `player`, `world`, `combat`, `interaction`, `phase`, `messages`).
- [ ] Atualizar `game.js` para:
  - [ ] importar `createInitialGameState`
  - [ ] remover qualquer acesso a DOM (`document.getElementById`, `textContent`, `innerHTML`, botões)
  - [ ] trocar chamadas `renderPlaying/renderDeath/renderFinal/renderIntro` por atualização do `state.phase` e `state.messages`.
  - [ ] centralizar troca de fase e limpar/reativar `state` via `resetGame`.
- [ ] Ajustar `renderer.js` para consumir o `state` sem precisar de chamadas vindas da lógica (render único por frame).

## Dia 2 — Layers (terrain vs entities vs effects)
- [ ] Ajustar `renderer.js` para desenhar:
  - [ ] terreno em `layer-terrain`
  - [ ] player/echo/enemy em `layer-entities`
  - [ ] efeitos em `layer-effects`

## Dia 3 — Player como entidade visual
- [ ] Implementar CSS `.entity.player` (alma) e renderizar.

## Dia 4 — Ecos como entidades com pulse
- [ ] Implementar `.entity.echo` com animação pulse e renderização por estado.

## Dia 5 — Inimigos como entidade
- [ ] Implementar `.entity.enemy` e remover texto/token de inimigo.

## Dia 6 — Câmera seguindo jogador
- [ ] Ajustar câmera e garantir que mundo segue o player.

## Dia 7 — Partículas ao absorver eco
- [ ] Criar spawn de partículas em `state.effects`/evento.
- [ ] Renderer consome e anima partículas.

## Testes finais (sempre)
- [ ] Rodar `node serve.js` e testar manualmente fluxo completo.

