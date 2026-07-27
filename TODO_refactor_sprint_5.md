# TODO - Refactor Echoes of Divinity (Sprint 5+)

## Estado real — 26/07/2026

- [x] Estado inicial, camadas de renderer e entidades visuais já existem.
- [x] Corrigido o contrato mínimo: `roomId`, retorno da intro para o mundo,
  absorção de eco em `E` e destruição opcional em `X`.
- [x] Reconstruída a apresentação como mapa RPG top-down: piso contínuo,
  ruínas, obstáculos, HUD, personagens humanoides próprios e telas narrativas.
- [x] Integrado spritesheet próprio do jogador com matriz 5×12, animações de
  idle/caminhada/ataque/salto/dano, espelhamento e squash & stretch.
- [x] Criada pipeline local do Retro Diffusion com consulta de status, estimativa
  de custo e geração explícita em área de revisão ignorada pelo Git.
- [x] Migrada a sala para tiles de 64px com IDs de chão/parede/props, AABB,
  profundidade 2.5D por Y e ambiência roxa multiplicativa.
- [ ] Validar manualmente a rota completa até o Santuário antes de adicionar
  novos sistemas.

## Próxima sprint — vertical slice confiável

- [x] Partículas e feedback de absorção, dissipação, ataque, dano e ruptura
  usando `state.effects`.
- [x] Feedback de combate, dano e ruptura sem depender de logs.
- [x] Tela inicial com objetivo, controles e reinício explícito em derrota/final.
- [ ] Balancear energia, dano e portais para uma sessão de 10–15 minutos.
- [x] Criar `README.md` com execução local e checklist de teste.

## Histórico de refatoração

### Dia 3 — Personagens jogáveis e inimigos
- [x] Integrado o sprite original do Viajante do Eco em `renderer.js`.
- [x] Integrado o sprite original do Guardião do Eco em `renderer.js`.
- [x] Removida a representação de orbe para jogador e inimigo; ecos mantêm a
  forma abstrata porque são recursos/fragmentos do cenário.

## Dia 4 — Ecos como entidades (`pulse`)
- [x] Atualizar `style.css` com `.entity-echo` e `@keyframes pulse`
- [x] Usar `data-eco-type` pra dar cor por afinidade (guerra/memoria/liberdade)

## Dia 5 — Animação do Viajante
- [x] Normalizar a folha original de 256px para frames de 64px com nearest-neighbor.
- [x] Separar estado de ação (Y) e tempo de frame (X) em CSS com `steps(5)`.
- [x] Travar deslocamento durante ataque, aplicar hit-flash e usar RAF para a
  escrita de posição do ator no DOM.

## Dia 6 — Enquadramento top-down
- [x] Manter o mapa inteiro no enquadramento fixo do vertical slice; a câmera
  não desloca mais o terreno como uma grade.

## Dia 7 — Partículas (absorção)
- [x] Adicionar em `gameState.js` uma estrutura de efeitos/partículas
- [x] Em `game.js`, ao absorver/destroy eco, adicionar evento para spawn de partículas
- [x] Em `renderer.js`, desenhar/anima-las em `layer-effects`

## Testes finais
- [ ] Rodar `node serve.js` e testar: W/A/S/D, E, F, Q, R, transições

