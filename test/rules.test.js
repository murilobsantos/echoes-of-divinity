import test from 'node:test';
import assert from 'node:assert/strict';
import { advanceTypewriter, affinityReward, chargePercent, cooldownPercent, meterPercent, overlaps } from '../data/rules.js';
import { playerFrameFor } from '../data/playerFrames.js';
import { enemyFrameFor } from '../data/enemyFrames.js';
import { createInitialGameState } from '../data/gameState.js';

test('AABB detecta toque sem considerar caixas separadas', () => {
  assert.equal(overlaps({ x: 0, y: 0, w: 10, h: 10 }, { x: 9, y: 9, w: 10, h: 10 }), true);
  assert.equal(overlaps({ x: 0, y: 0, w: 10, h: 10 }, { x: 10, y: 0, w: 10, h: 10 }), false);
});

test('typewriter respeita a cadência e conclui sem extrapolar o texto', () => {
  const initial = { text: 'Eco', index: 0, visibleText: '', complete: false };
  assert.equal(advanceTypewriter(initial, 19), initial);
  const partial = advanceTypewriter(initial, 40);
  assert.deepEqual(partial, { text: 'Eco', index: 2, visibleText: 'Ec', complete: false });
  assert.equal(advanceTypewriter(partial, 80).visibleText, 'Eco');
  assert.equal(advanceTypewriter(partial, 80).complete, true);
});

test('medidores e cooldowns permanecem no intervalo de 0 a 100', () => {
  assert.equal(meterPercent(80, 40), 100);
  assert.equal(meterPercent(-2, 40), 0);
  assert.equal(cooldownPercent(400, 1000, 600), 100);
  assert.equal(cooldownPercent(1200, 1000, 600), 0);
});

test('cada afinidade entrega uma habilidade imediata e exclusiva', () => {
  assert.equal(affinityReward('order').ability, 'ordem_ruptura');
  assert.equal(affinityReward('memory').ability, 'revelar_segredos');
  assert.equal(affinityReward('freedom').ability, 'eco_dash');
  assert.equal(affinityReward('inexistente'), null);
});

test('carga de ataque só fica completa após o limiar configurado', () => {
  assert.equal(chargePercent(1_000, 1_180), 50);
  assert.equal(chargePercent(1_000, 1_360), 100);
  assert.equal(chargePercent(0, 1_360), 0);
});

test('frames ritualísticos respeitam estado e duração da ação', () => {
  const attack = { action: 'attack', actionStartedAt: 1_000, actionDuration: 520 };
  assert.match(playerFrameFor(attack, 1_000), /ritual\/attack\/0\.png$/);
  assert.match(playerFrameFor(attack, 1_300), /ritual\/attack\/4\.png$/);
  assert.doesNotMatch(playerFrameFor(attack, 1_300), /ritual\/attack\/6\.png$/);
  assert.match(playerFrameFor({ action: 'dash', actionStartedAt: 1_000, actionDuration: 180 }, 1_160), /ritual\/dash\/5\.png$/);
  assert.match(playerFrameFor({ action: 'jump' }, 1_000), /ritual\/idle\//);
});

test('Ecos não trocam a silhueta do protagonista durante o combate', () => {
  const order = { action: 'idle', affinity: { order: 1, memory: 0, freedom: 0 } };
  assert.match(playerFrameFor(order, 1_000), /ritual\/idle\/\d+\.png$/);
  assert.match(playerFrameFor({ ...order, action: 'walk' }, 1_000), /ritual\/walk\/\d+\.png$/);
  assert.match(playerFrameFor({ ...order, action: 'attack', actionStartedAt: 900, actionDuration: 620 }, 1_000), /ritual\/attack\/\d+\.png$/);
});

test('o Vaso começa sem marcas e aceita cicatrizes persistentes', () => {
  const state = createInitialGameState();
  assert.equal(state.player.divineMarks instanceof Set, true);
  assert.equal(state.player.divineMarks.size, 0);
  state.player.divineMarks.add('arauto');
  assert.equal(state.player.divineMarks.has('arauto'), true);
});

test('minotauro usa frames distintos para repouso, caminhada e golpe', () => {
  const idle = enemyFrameFor({ type: 'minotaur', action: 'idle', actionStartedAt: 0 }, 120);
  const walk = enemyFrameFor({ type: 'minotaur', action: 'walk', actionStartedAt: 0 }, 120);
  const attack = enemyFrameFor({ type: 'minotaur', action: 'telegraph', attack: { startedAt: 0 } }, 620);
  assert.match(idle, /minotaur\/idle\/idle_\d+\.png$/);
  assert.match(walk, /minotaur\/walk\/walk_\d+\.png$/);
  assert.match(attack, /minotaur\/atk_1\/atk_1_\d+\.png$/);
});

test('sentinela fragmentada usa sprite próprio para passo e soco', () => {
  const idle = enemyFrameFor({ type: 'sentinel', action: 'idle', actionStartedAt: 0 }, 100);
  const walk = enemyFrameFor({ type: 'sentinel', action: 'walk', actionStartedAt: 0 }, 420);
  const attack = enemyFrameFor({ type: 'sentinel', action: 'telegraph', attack: { startedAt: 0 } }, 420);
  assert.match(idle, /sentinel\/idle\/00\.png$/);
  assert.match(walk, /sentinel\/walk\/0\d\.png$/);
  assert.match(attack, /sentinel\/attack\/0\d\.png$/);
});

test('hoplita corrompido sincroniza patrulha, lança e reação de dano', () => {
  const idle = enemyFrameFor({ type: 'hoplite', action: 'idle', actionStartedAt: 0 }, 100);
  const walk = enemyFrameFor({ type: 'hoplite', action: 'walk', actionStartedAt: 0 }, 390);
  const strike = enemyFrameFor({ type: 'hoplite', action: 'telegraph', attack: { startedAt: 0 } }, 390);
  const hurt = enemyFrameFor({ type: 'hoplite', action: 'hurt', actionStartedAt: 0 }, 80);
  const death = enemyFrameFor({ type: 'hoplite', action: 'death', dying: { startedAt: 0 } }, 700);
  assert.match(idle, /hoplite\/idle\/00\.png$/);
  assert.match(walk, /hoplite\/walk\/0\d\.png$/);
  assert.match(strike, /hoplite\/attack\/0\d\.png$/);
  assert.match(hurt, /hoplite\/hurt\/0\d\.png$/);
  assert.match(death, /hoplite\/death\/0\d\.png$/);
});
