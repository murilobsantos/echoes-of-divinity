import { ROOMS } from './data/rooms.js';
import { createInitialGameState } from './data/gameState.js';
import { initRenderer, render } from './renderer.js';
import { advanceTypewriter, affinityReward, chargePercent, clamp, overlaps } from './data/rules.js';
import { initAudio, playSfx, setMusicMood } from './audio.js';

const STATE = createInitialGameState();
const now = () => performance.now();
const MARK_BY_AFFINITY = Object.freeze({ order: 'athena', memory: 'hades', freedom: 'hermes' });

if (typeof document !== 'undefined') initRenderer();

function room() { return ROOMS[STATE.roomId]; }
function spawnEnemy(template) {
  if (STATE.world.defeatedEnemies.has(template.id)) return null;
  let enemy = STATE.world.enemies.get(template.id);
  if (!enemy) {
    enemy = {
      ...template, maxHp: template.hp, spawnX: template.x, facing: 'left', action: 'idle',
      nextAttackAt: 0, attack: null, invulnerableUntil: 0, patrolDirection: -1, actionStartedAt: now(),
    };
    STATE.world.enemies.set(template.id, enemy);
  }
  return enemy;
}
function activeEnemies() {
  return (room().enemies || []).map(spawnEnemy).filter((enemy) => enemy
    && !enemy.dying
    && (!enemy.boss || STATE.world.bossAwake));
}
function playerBox() {
  const p = STATE.player;
  // A transparência abaixo das botas não participa da física. A base real
  // sobe 8px, aproximando o contato visual do topo da plataforma.
  return { x: p.x, y: p.y, w: p.w, h: p.h - p.spriteOffsetY };
}
function effect(type, x, y, duration = 420, meta = {}) { STATE.effects.push({ type, x, y, until: now() + duration, ...meta }); }

function setAction(action, duration) {
  const p = STATE.player;
  p.action = action;
  p.actionStartedAt = now();
  p.actionDuration = duration;
  p.actionUntil = now() + duration;
  p.isMoving = false;
}

function setEnemyAction(enemy, action) {
  if (enemy.action === action) return;
  enemy.action = action;
  enemy.actionStartedAt = now();
}

function resolveAxis(axis, amount) {
  const p = STATE.player;
  const level = room();
  p[axis] += amount;
  const box = playerBox();
  for (const solid of level.solids) {
    if (!overlaps(box, solid)) continue;
    if (axis === 'x') {
      p.x = amount > 0 ? solid.x - p.w : solid.x + solid.w;
      p.vx = 0;
    } else {
      if (amount > 0) { p.y = solid.y - (p.h - p.spriteOffsetY); p.isGrounded = true; }
      else p.y = solid.y + solid.h;
      p.vy = 0;
    }
    box.x = p.x; box.y = p.y;
  }
}

function updatePhysics(deltaMs) {
  const p = STATE.player;
  const dt = Math.min(deltaMs, 34) / 1000;
  const wasGrounded = p.isGrounded;
  const locked = p.actionUntil > now();
  const direction = (STATE.input.right ? 1 : 0) - (STATE.input.left ? 1 : 0);
  const dashing = p.dashUntil > now();
  if (dashing) {
    p.vx = p.dashDirection * 620;
    p.isMoving = true;
  } else if (!locked) {
    p.vx = direction * p.speed;
    p.isMoving = direction !== 0;
    if (direction) {
      p.facing = direction < 0 ? 'left' : 'right';
      STATE.world.tutorial.moved = true;
    }
    if (STATE.input.jumpPressed && p.isGrounded) {
      p.vy = -p.jumpForce;
      p.isGrounded = false;
      setAction('jump', 260);
      STATE.world.tutorial.jumped = true;
      effect('dust', p.x + p.w / 2, p.y + p.h, 260);
    }
  } else {
    p.vx = p.attackDriftUntil > now() ? p.attackDrift : 0;
  }
  STATE.input.jumpPressed = false;
  p.isGrounded = false;
  // Pulo variável: ao soltar o botão durante a subida, a gravidade aumenta e
  // produz arcos curtos; segurando, o arco alcança a altura máxima.
  const releasedEarly = !STATE.input.jump && p.vy < 0;
  p.vy += p.gravity * (releasedEarly ? 2.35 : 1) * dt;
  resolveAxis('x', p.vx * dt);
  resolveAxis('y', p.vy * dt);
  if (p.isGrounded && !wasGrounded) effect('dust', p.x + p.w / 2 - 24, p.y + p.h - 26, 260);
  if (p.actionUntil <= now()) p.action = p.isGrounded ? (p.isMoving ? 'walk' : 'idle') : 'jump';
  p.energy = clamp(p.energy + 2.5 * dt, 0, p.maxEnergy);
}

function nearbyEco() {
  const p = STATE.player;
  return room().ecos.find((eco) => !STATE.world.absorbed.has(eco.id) && Math.hypot(eco.x - p.x, eco.y - p.y) < 105);
}
function nearbyPortal() {
  const p = playerBox();
  return [room().portal, room().returnPortal].filter(Boolean).find((portal) => overlaps(p, { x: portal.x - 28, y: portal.y, w: portal.w + 56, h: portal.h }));
}
function updateContextPrompt() {
  if (STATE.dialogue || STATE.choice || STATE.phase !== 'playing') return STATE.prompt = null;
  const eco = nearbyEco();
  if (eco) return STATE.prompt = { key: 'E', text: 'Tocar o Altar de Eco' };
  const portal = nearbyPortal();
  if (portal) {
    const ready = (portal.requires || []).every((id) => STATE.player.abilities.has(id));
    return STATE.prompt = ready ? { key: 'E', text: 'Cruzar o portal' } : { key: '—', text: 'O portal exige um Eco ou uma vitória' };
  }
  STATE.prompt = null;
}
function enterRoom(id) {
  const level = ROOMS[id];
  STATE.roomId = id;
  Object.assign(STATE.player, { x: level.spawn.x, y: level.spawn.y, vx: 0, vy: 0, isGrounded: false, action: 'idle', actionUntil: 0 });
  STATE.cameraX = 0;
  STATE.bossIntro = null;
  STATE.world.bossAwake = id !== 'sanctum';
  setMusicMood(id === 'sanctum' ? 'silence' : 'ambient');
  const lines = {
    guerra: ['A Voz das Ruínas', 'A pedra aprendeu a guerrear quando os deuses esqueceram de morrer.'],
    memoria: ['A Voz das Ruínas', 'Memória não é passado. É a ferida que o mundo se recusa a fechar.'],
    liberdade: ['A Voz das Ruínas', 'Nenhuma corrente é eterna quando um Eco decide não obedecer.'],
    sanctum: ['A Voz das Ruínas', 'O último altar não pede fé. Ele pede uma forma para o vazio.'],
  };
  if (lines[id] && !STATE.world.seenDialogues.has(id)) {
    STATE.world.seenDialogues.add(id);
    startDialogue(...lines[id]);
  }
}

function updateBossIntro() {
  if (STATE.roomId !== 'sanctum' || STATE.world.bossAwake || STATE.bossIntro) return;
  if (STATE.player.x < 1080) return;
  const startedAt = now();
  STATE.bossIntro = { startedAt, revealAt: startedAt + 900, endAt: startedAt + 2150 };
  STATE.player.vx = 0;
  STATE.cameraShakeUntil = startedAt + 280;
  effect('enemyTell', 1790, 420, 800);
}

function finishBossIntro() {
  if (!STATE.bossIntro || now() < STATE.bossIntro.endAt) return;
  STATE.world.bossAwake = true;
  STATE.bossIntro = null;
  STATE.cameraShakeUntil = now() + 180;
  effect('enemyTell', 1790, 404, 460);
  setMusicMood('confrontation');
}
function startDialogue(speaker, text) {
  STATE.dialogue = { speaker, text, visibleText: '', index: 0, lastTick: now(), complete: false };
}
function updateDialogue() {
  const dialogue = STATE.dialogue;
  if (!dialogue || dialogue.complete) return;
  const elapsed = now() - dialogue.lastTick;
  const updated = advanceTypewriter(dialogue, elapsed);
  if (updated === dialogue) return;
  Object.assign(dialogue, updated);
  dialogue.lastTick = now();
}
function advanceDialogue() {
  const dialogue = STATE.dialogue;
  if (!dialogue) return;
  if (!dialogue.complete) {
    dialogue.index = dialogue.text.length;
    dialogue.visibleText = dialogue.text;
    dialogue.complete = true;
  } else STATE.dialogue = null;
}
function interact() {
  const eco = nearbyEco();
  if (eco) {
    STATE.choice = eco;
    return;
  }
  const portal = nearbyPortal();
  if (portal && (portal.requires || []).every((id) => STATE.player.abilities.has(id))) {
    playSfx('discovery', 0.18);
    enterRoom(portal.toRoom);
  } else if (portal) playSfx('locked', 0.16);
}
function chooseEcho(affinity) {
  const eco = STATE.choice;
  if (!eco) return;
  const p = STATE.player;
  STATE.world.absorbed.add(eco.id);
  p.affinity[affinity] += 1;
  const mark = MARK_BY_AFFINITY[affinity];
  if (mark) p.divineMarks.add(mark);
  p.abilities.add('eco_escolhido');
  const reward = affinityReward(affinity);
  if (!reward) return;
  p.abilities.add(reward.ability);
  STATE.world.tutorial.choseEcho = true;
  p.energy = clamp(p.energy + 7, 0, p.maxEnergy);
  effect('absorb', eco.x, eco.y, 700, { affinity });
  playSfx('absorb', 0.22);
  if (affinity === 'memory') STATE.world.revealed.add(STATE.roomId);
  startDialogue('O Eco responde', reward.line);
  STATE.choice = null;
}
function startAttack(combo = 1, aerial = false) {
  const p = STATE.player;
  const startedAt = now();
  const duration = aerial ? 380 : 520;
  setAction(aerial ? 'airAttack' : 'attack', duration);
  p.attack = { phase: 'prepare', combo, aerial, queued: false, hitAt: startedAt + (aerial ? 170 : 250), endAt: startedAt + duration, didHit: false };
  effect('preSwing', p.x + p.w / 2, p.y + 34, 130, { facing: p.facing });
  playSfx('swing', aerial ? 0.18 : 0.16);
}

function startChargedAttack() {
  const p = STATE.player;
  const startedAt = now();
  p.charging = false;
  p.attackInputStarted = 0;
  p.chargeEffectPlayed = false;
  setAction('chargedAttack', 760);
  p.attack = { phase: 'prepare', combo: 0, charged: true, queued: false, hitAt: startedAt + 430, endAt: startedAt + 760, didHit: false };
  effect('preSwing', p.x + p.w / 2, p.y + 26, 340, { facing: p.facing });
  playSfx('swing', 0.24);
}

function attack() {
  const p = STATE.player;
  if (p.attack && p.action === 'attack' && now() >= p.attack.hitAt) {
    p.attack.queued = true;
    return;
  }
  if (p.actionUntil > now()) return;
  STATE.world.tutorial.attacked = true;
  if (!p.isGrounded) return startAttack(1, true);
  const combo = now() <= (p.comboWindowUntil || 0) ? Math.min((p.lastCombo || 0) + 1, 3) : 1;
  startAttack(combo);
}

function beginAttackInput() {
  const p = STATE.player;
  if (p.actionUntil > now() || p.attackInputStarted) return;
  p.attackInputStarted = now();
}

function releaseAttackInput() {
  const p = STATE.player;
  if (!p.attackInputStarted) return;
  const charged = p.charging && chargePercent(p.attackInputStarted, now()) >= 100;
  p.attackInputStarted = 0;
  p.charging = false;
  p.chargeEffectPlayed = false;
  if (charged) startChargedAttack();
  else attack();
}

function updateAttackCharge() {
  const p = STATE.player;
  if (!p.attackInputStarted || p.attack || p.actionUntil > now()) return;
  if (chargePercent(p.attackInputStarted, now()) < 100) return;
  p.charging = true;
  setAction('charge', 70);
  if (!p.chargeEffectPlayed) {
    p.chargeEffectPlayed = true;
    effect('skill', p.x + p.w / 2, p.y + 26, 360);
  }
}

function defeatEnemy(enemy) {
  if (STATE.world.defeatedEnemies.has(enemy.id) || enemy.dying) return;
  // O Hoplita possui uma queda aprovada e precisa existir durante a animação.
  // Os demais inimigos preservam a dissipação imediata até terem morte própria.
  if (enemy.type === 'hoplite') {
    enemy.attack = null;
    enemy.dying = { startedAt: now(), endAt: now() + 760 };
    setEnemyAction(enemy, 'death');
    STATE.cameraShakeUntil = now() + 100;
    effect('hit', enemy.x + enemy.w / 2, enemy.y + 68, 160);
    return;
  }
  finalizeEnemyDefeat(enemy);
}

function finalizeEnemyDefeat(enemy) {
  if (STATE.world.defeatedEnemies.has(enemy.id)) return;
  STATE.world.defeatedEnemies.add(enemy.id);
  effect('enemyBreak', enemy.x + enemy.w / 2, enemy.y + 38, 720);
  if (enemy.id === 'inimigo-mordaz') {
    STATE.player.abilities.add('sentinela_vencida');
    startDialogue('A Sentinela cai', 'A pedra enfim se cala. O portal adiante reconhece a vitória.');
  }
  if (enemy.id === 'ultimo-arauto') {
    // A primeira vitória não troca roupa nem arma: deixa uma cicatriz no mesmo Vaso.
    STATE.player.divineMarks.add('arauto');
    playSfx('absorb', .3);
    STATE.phase = 'victory';
    STATE.effects = [];
  }
}

function updateDyingEnemies() {
  for (const enemy of STATE.world.enemies.values()) {
    if (enemy.dying && now() >= enemy.dying.endAt) finalizeEnemyDefeat(enemy);
  }
}

function updateAttack() {
  const p = STATE.player;
  const attackState = p.attack;
  if (!attackState) return;
  const t = now();
  if (t >= attackState.endAt) {
    if (attackState.queued && !attackState.aerial && attackState.combo < 3) return startAttack(attackState.combo + 1);
    p.attack = null;
    p.action = 'idle';
    p.actionUntil = 0;
    p.attackDrift = 0;
    p.lastCombo = attackState.combo;
    p.comboWindowUntil = t + 380;
    return;
  }
  attackState.phase = t >= attackState.hitAt ? 'swing' : 'prepare';
  if (attackState.didHit || t < attackState.hitAt) return;
  attackState.didHit = true;
  const comboDamage = attackState.charged ? 18 : [0, 6, 7, 10][attackState.combo];
  const drift = attackState.charged ? 250 : 120 + attackState.combo * 20;
  p.attackDrift = p.facing === 'right' ? drift : -drift;
  p.attackDriftUntil = t + 95;
  effect('slash', p.x + (p.facing === 'right' ? p.w - 4 : -60), p.y + 28, 150, { facing: p.facing });
  const range = attackState.aerial
    ? { x: p.x - 10, y: p.y + p.h - 32, w: p.w + 20, h: 72 }
    : { x: p.facing === 'right' ? p.x + p.w : p.x - (76 + attackState.combo * 8 + (attackState.charged ? 38 : 0)), y: p.y + 12, w: 76 + attackState.combo * 8 + (attackState.charged ? 38 : 0), h: attackState.charged ? 72 : 58 };
  const enemy = activeEnemies().find((candidate) => now() >= candidate.invulnerableUntil && overlaps(range, candidate));
  if (enemy) {
    enemy.hp -= attackState.aerial ? 8 : comboDamage;
    enemy.x += p.facing === 'right' ? 20 : -20;
    setEnemyAction(enemy, 'hurt');
    enemy.invulnerableUntil = now() + 120;
    STATE.hitStopUntil = now() + 65;
    STATE.cameraShakeUntil = now() + 150;
    playSfx('impact', attackState.charged ? 0.36 : 0.24);
    effect('hit', enemy.x + 22, enemy.y + 34);
    if (enemy.hp <= 0) defeatEnemy(enemy);
  }
}

function updateEnemy(enemy, deltaMs) {
  const p = STATE.player;
  const dt = Math.min(deltaMs, 34) / 1000;
  const distance = p.x - enemy.x;
  const gap = Math.abs(distance);
  const t = now();
  enemy.facing = distance < 0 ? 'left' : 'right';

  // Ataque com três fases: sinal visual legível, investida curta e recuperação.
  if (enemy.attack) {
    const attack = enemy.attack;
    if (t >= attack.endAt) {
      enemy.attack = null;
      setEnemyAction(enemy, 'idle');
      enemy.nextAttackAt = t + 420;
      return;
    }
    if (t < attack.strikeAt) {
      setEnemyAction(enemy, 'telegraph');
      return;
    }
    setEnemyAction(enemy, 'strike');
    enemy.x += attack.direction * (enemy.boss ? 150 : 210) * dt;
    if (!attack.didHit && t >= attack.hitAt) {
      attack.didHit = true;
      effect('enemySlash', enemy.x + (attack.direction > 0 ? enemy.w : -36), enemy.y + 26, 180, { facing: enemy.facing });
      const hitbox = { x: attack.direction > 0 ? enemy.x + enemy.w - 6 : enemy.x - 72, y: enemy.y + 16, w: 78, h: 66 };
      if (overlaps(playerBox(), hitbox)) damagePlayer(enemy, distance);
    }
    return;
  }
  if (t < enemy.invulnerableUntil) {
    setEnemyAction(enemy, 'hurt');
    return;
  }
  const reach = enemy.boss ? 150 : 104;
  if (gap < reach && t >= enemy.nextAttackAt) {
    const windup = enemy.boss ? 540 : 380;
    const recovery = enemy.boss ? 980 : 690;
    enemy.attack = { direction: enemy.facing === 'right' ? 1 : -1, startedAt: t, strikeAt: t + windup, hitAt: t + windup + 56, endAt: t + recovery, didHit: false };
    setEnemyAction(enemy, 'telegraph');
    effect('enemyTell', enemy.x + enemy.w / 2, enemy.y + 34, 390, { facing: enemy.facing });
    return;
  }
  if (gap < 360) {
    setEnemyAction(enemy, 'walk');
    // O Arauto preserva distância de combate. Sem isso, seu collider amplo
    // atravessa o jogador visualmente e dá a impressão de que ele desliza.
    const desiredDistance = enemy.boss ? 126 : 0;
    const direction = gap < desiredDistance ? -Math.sign(distance) : Math.sign(distance);
    enemy.x += direction * (enemy.boss ? 52 : 76) * dt;
  } else {
    setEnemyAction(enemy, 'idle');
    const offset = enemy.x - enemy.spawnX;
    if (Math.abs(offset) > 92) enemy.patrolDirection = offset > 0 ? -1 : 1;
    enemy.x += enemy.patrolDirection * 26 * dt;
  }
  enemy.x = clamp(enemy.x, 80, room().width - enemy.w - 80);
}

function damagePlayer(enemy, distance) {
  const p = STATE.player;
  if (p.damageUntil > now()) return;
  p.damageUntil = now() + 720;
  p.hp = Math.max(0, p.hp - enemy.dmg);
  p.vx = distance < 0 ? 240 : -240;
  setAction('hit', 180);
  STATE.hitStopUntil = now() + 45;
  STATE.cameraShakeUntil = now() + 140;
  playSfx('impact', 0.18);
  playSfx('hurt', 0.2);
  effect('hit', p.x + p.w / 2, p.y + 36);
  if (p.hp <= 0) {
    STATE.phase = 'defeat';
    STATE.effects = [];
  }
}

function resetRun() {
  const initial = createInitialGameState();
  Object.assign(STATE, initial, { phase: 'playing' });
  setMusicMood('ambient');
}

function skill() {
  const p = STATE.player;
  const hasOrder = p.abilities.has('ordem_ruptura');
  const hasMemory = p.abilities.has('revelar_segredos');
  if ((!hasOrder && !hasMemory) || p.energy < 5 || p.actionUntil > now() || p.cooldown.skill > now()) return;
  p.energy -= 5;
  p.cooldown.skill = now() + 900;
  setAction('skill', 430);
  if (hasOrder) effect('athenaRupture', p.x + p.w / 2 - 48, p.y + 12, 520, { facing: p.facing });
  if (hasMemory) effect('hadesRevelation', p.x + p.w / 2 - 44, p.y + 4, 520, { facing: p.facing });
  if (hasOrder) {
    const range = { x: p.x - 88, y: p.y - 4, w: p.w + 176, h: p.h + 12 };
    for (const enemy of activeEnemies()) if (now() >= enemy.invulnerableUntil && overlaps(range, enemy)) {
      enemy.hp -= 12;
      enemy.invulnerableUntil = now() + 180;
      setEnemyAction(enemy, 'hurt');
      effect('hit', enemy.x + enemy.w / 2, enemy.y + 30);
      if (enemy.hp <= 0) defeatEnemy(enemy);
    }
  }
  if (hasMemory) {
    STATE.world.revealed.add(STATE.roomId);
    effect('absorb', p.x + p.w / 2, p.y + 18, 500);
  }
}

function echoDash() {
  const p = STATE.player;
  if (!p.abilities.has('eco_dash') || p.energy < 4 || p.dashUntil > now() || p.cooldown.dash > now()) return;
  p.energy -= 4;
  p.cooldown.dash = now() + 600;
  p.dashDirection = p.facing === 'right' ? 1 : -1;
  p.dashUntil = now() + 180;
  setAction('dash', 180);
  effect('hermesDash', p.x + (p.dashDirection > 0 ? -54 : p.w - 18), p.y + 26, 220, { facing: p.facing });
}

function handleKey(event, down) {
  const key = event.key.toLowerCase();
  if (STATE.phase !== 'playing') {
    if (down && key === 'enter') {
      if (STATE.phase === 'defeat' || STATE.phase === 'victory') resetRun();
      else STATE.phase = 'playing';
    }
    return;
  }
  if (STATE.dialogue) {
    if (down && ['e', 'enter', ' '].includes(key)) advanceDialogue();
    return;
  }
  if (STATE.choice) {
    if (down && ['1', '2', '3'].includes(key)) chooseEcho({ 1: 'order', 2: 'memory', 3: 'freedom' }[key]);
    return;
  }
  if (['arrowleft', 'arrowright', 'arrowup', ' ', 'a', 'd', 'w'].includes(key)) event.preventDefault();
  if (key === 'a' || key === 'arrowleft') STATE.input.left = down;
  if (key === 'd' || key === 'arrowright') STATE.input.right = down;
  if ((key === 'w' || key === 'arrowup' || key === ' ') && down && !STATE.input.jump) STATE.input.jumpPressed = true;
  if (key === 'w' || key === 'arrowup' || key === ' ') STATE.input.jump = down;
  if (down && key === 'e') interact();
  if (key === 'f') {
    event.preventDefault();
    if (down && !event.repeat) beginAttackInput();
    if (!down) releaseAttackInput();
  }
  if (down && (key === 'shift' || key === 'c')) echoDash();
  if (down && (key === 'q' || key === 'r')) skill();
}

let last = now();
function loop() {
  const t = now();
  if (STATE.phase === 'playing' && !STATE.choice && !STATE.bossIntro && t >= STATE.hitStopUntil) {
    updatePhysics(t - last);
    updateAttackCharge();
    updateAttack();
    activeEnemies().forEach((enemy) => updateEnemy(enemy, t - last));
  }
  updateBossIntro();
  finishBossIntro();
  updateDyingEnemies();
  updateDialogue();
  updateContextPrompt();
  last = t;
  STATE.effects = STATE.effects.filter((item) => item.until > t);
  render(STATE, ROOMS);
  requestAnimationFrame(loop);
}
if (typeof document !== 'undefined') {
  initAudio();
  document.addEventListener('keydown', (event) => handleKey(event, true));
  document.addEventListener('keyup', (event) => handleKey(event, false));
  window.addEventListener('echo-choice', (event) => chooseEcho(event.detail));
  requestAnimationFrame(loop);
}
