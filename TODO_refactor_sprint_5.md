# TODO - Refactor Echoes of Divinity (Sprint 5+)

## Estado real — 26/07/2026

- [x] Estado inicial, camadas de renderer e entidades visuais já existem.
- [x] Corrigido o contrato mínimo: `roomId`, retorno da intro para o mundo,
  absorção de eco em `E` e destruição opcional em `X`.
- [x] Criada a primeira direção de arte: cenário ilustrado original, ruínas,
  HUD, personagens humanoides próprios e telas narrativas substituem o grid
  sem identidade.
- [ ] Validar manualmente a rota completa até o Santuário antes de adicionar
  novos sistemas.

## Próxima sprint — vertical slice confiável

- [x] Partículas e feedback de absorção, dissipação, ataque, dano e ruptura
  usando `state.effects`.
- [x] Feedback de combate, dano e ruptura sem depender de logs.
- [x] Tela inicial com objetivo, controles e reinício explícito em derrota/final.
- [ ] Balancear energia, dano e portais para uma sessão de 10–15 minutos.
- [ ] Criar `README.md` com execução local e checklist de teste.

## Histórico de refatoração

### Dia 3 — Personagens jogáveis e inimigos
- [x] Integrado o sprite original do Viajante do Eco em `renderer.js`.
- [x] Integrado o sprite original do Guardião do Eco em `renderer.js`.
- [x] Removida a representação de orbe para jogador e inimigo; ecos mantêm a
  forma abstrata porque são recursos/fragmentos do cenário.

## Dia 4 — Ecos como entidades (`pulse`)
- [ ] Atualizar `style.css` com `.entity-echo` e `@keyframes pulse`
- [ ] Usar `data-eco-type` pra dar cor por afinidade (guerra/memoria/liberdade)

## Dia 6 — Câmera (já existe, validar)
- [ ] Confirmar que `world.style.transform` usa TILE e room map correta

## Dia 7 — Partículas (absorção)
- [ ] Adicionar em `gameState.js` uma estrutura de efeitos/partículas
- [ ] Em `game.js`, ao absorver/destroy eco, adicionar evento para spawn de partículas
- [ ] Em `renderer.js`, desenhar/anima-las em `layer-effects`

## Testes finais
- [ ] Rodar `node serve.js` e testar: W/A/S/D, E, F, Q, R, transições

