import test from 'node:test';
import assert from 'node:assert/strict';
import { advanceTypewriter, affinityReward, chargePercent, cooldownPercent, meterPercent, overlaps } from '../data/rules.js';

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
