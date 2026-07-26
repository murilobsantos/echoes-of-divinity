# TODO - Refactor Echoes of Divinity (Sprint 5+)

## Estado real — 26/07/2026

- [x] Estado inicial, camadas de renderer e entidades visuais já existem.
- [x] Corrigido o contrato mínimo: `roomId`, retorno da intro para o mundo,
  absorção de eco em `E` e destruição opcional em `X`.
- [x] Criada a primeira direção de arte: cenário ilustrado original, ruínas,
  HUD, entidades e telas narrativas substituem o grid sem identidade.
- [ ] Validar manualmente a rota completa até o Santuário antes de adicionar
  novos sistemas.

## Próxima sprint — vertical slice confiável

- [x] Partículas e feedback de absorção, dissipação, ataque, dano e ruptura
  usando `state.effects`.
- [ ] Feedback de combate, dano e ruptura sem depender de logs.
- [ ] Tela inicial com objetivo, controles e botão jogável; finais e derrota
  com reinício explícito.
- [ ] Balancear energia, dano e portais para uma sessão de 10–15 minutos.
- [ ] Criar `README.md` com execução local e checklist de teste.

## Histórico de refatoração

### Dia 3 — Player como entidade visual (“alma”)
- [ ] Atualizar `style.css` com `.entity.player` (gradiente radial + box-shadow)
- [ ] Ajustar `renderer.js` para usar classes já emitidas: `entity-player`

## Dia 4 — Ecos como entidades (`pulse`)
- [ ] Atualizar `style.css` com `.entity-echo` e `@keyframes pulse`
- [ ] Usar `data-eco-type` pra dar cor por afinidade (guerra/memoria/liberdade)

## Dia 5 — Inimigos como entidade
- [ ] Atualizar `style.css` com `.entity-enemy` (gradiente vermelho sem texto)

## Dia 6 — Câmera (já existe, validar)
- [ ] Confirmar que `world.style.transform` usa TILE e room map correta

## Dia 7 — Partículas (absorção)
- [ ] Adicionar em `gameState.js` uma estrutura de efeitos/partículas
- [ ] Em `game.js`, ao absorver/destroy eco, adicionar evento para spawn de partículas
- [ ] Em `renderer.js`, desenhar/anima-las em `layer-effects`

## Testes finais
- [ ] Rodar `node serve.js` e testar: W/A/S/D, E, F, Q, R, transições

