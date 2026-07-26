import { GAME_DATA } from './data/gameData.js';
import { ROOMS } from './data/rooms.js';

import { initRenderer, render } from './renderer.js';

const ROOM_DATA = ROOMS;


import { createInitialGameState } from './data/gameState.js';

const STATE = createInitialGameState();

if (typeof document !== 'undefined') {
  initRenderer();
}




// --- Utilidades ---
function clamp(n, a, b) {
  return Math.max(a, Math.min(b, n));
}

function clampStats() {
  const af = STATE.player.affinity;
  af.order = clamp(af.order, -10, 20);
  af.memory = clamp(af.memory, -10, 20);
  af.freedom = clamp(af.freedom, -10, 20);
}

function nowMs() {
  return performance.now();
}


function tileAt(room, x, y) {
  const idx = y * room.map.w + x;
  return room.map.tiles[idx];
}

function isWalkable(room, x, y) {
  if (x < 0 || y < 0 || x >= room.map.w || y >= room.map.h) return false;
  return tileAt(room, x, y) === 0;
}

function findFocusedEco(room) {
  if (!room.ecos || room.ecos.length === 0) return null;
  const px = STATE.player.x;
  const py = STATE.player.y;

  // foco por proximidade Manhattan <=1
  for (const eco of room.ecos) {
    if (STATE.world.absorbed.has(eco.id)) continue;
    if (STATE.world.destroyed.has(eco.id)) continue;

    const d = Math.abs(eco.x - px) + Math.abs(eco.y - py);
    if (d <= 1) return eco.id;
  }
  return null;
}

function findFocusedPortal(room) {
  const px = STATE.player.x;
  const py = STATE.player.y;
  if (!room.map.portals) return null;
  for (const p of room.map.portals) {
    if (p.x === px && p.y === py) return p;
  }
  return null;
}

function hasAbilities(required = []) {
  for (const req of required) {
    if (!STATE.player.abilities.has(req)) return false;
  }
  return true;
}

function canUseAbility(abilityId) {
  const cdUntil = STATE.player.cooldown[abilityId] || 0;
  return nowMs() >= cdUntil;
}

function spendEnergy(cost) {
  if (STATE.player.energy < cost) return false;
  STATE.player.energy -= cost;
  return true;
}

function gainAffinity(affinityKey, amount) {
  const af = STATE.player.affinity;
  if (affinityKey === 'order') af.order += amount;
  if (affinityKey === 'memory') af.memory += amount;
  if (affinityKey === 'freedom') af.freedom += amount;
}

function unlockAbility(abilityId) {
  if (GAME_DATA.abilities[abilityId]) {
    STATE.player.abilities.add(abilityId);
  }
}

function getEnemyInRoom(room) {
  if (!room.enemy) return null;
  if (STATE.world.defeatedEnemies.has(room.enemy.id)) return null;
  return room.enemy;
}

function startCombatIfNeeded(enemy) {
  if (!enemy) return;
  STATE.combat.enemyId = enemy.id;
  STATE.combat.enemyHp = enemy.hp;
  STATE.combat.enemyAlive = true;
  STATE.combat.lastEnemyAttackAt = 0;
  STATE.combat.enemyWindupUntil = 0;
}

function ensureEnergyRegen(dtMs) {
  // Regenera energia bem pequena e constante para garantir ritmo sem ser trivial.
  const regenPerSec = 3;
  STATE.player.energy = clamp(STATE.player.energy + (regenPerSec * dtMs) / 1000, 0, STATE.player.maxEnergy);
}

// --- Renderização agora vive em renderer.js ---


function updateMessagesForRoom(room) {
  const enemy = getEnemyInRoom(room);
  if (enemy && STATE.player.hp > 0) {
    STATE.messages = [`Combate em andamento: inimigo (${STATE.combat.enemyHp} HP). Atire/Use habilidade.`];
  } else {
    STATE.messages = [room.lore || 'Explore. Toque um eco para absorver.'];
  }
}

function setPhase(phase) {
  STATE.phase = phase;
}


function resetGame(nextPhase = 'playing') {
  // recria o estado para garantir sets/cooldowns consistentes
  const fresh = createInitialGameState();
  Object.assign(STATE, fresh);
  STATE.phase = nextPhase;
}



  // --- Interações ---

function interactEcoAbsorbDestroy(mode) {
  const room = ROOMS[STATE.roomId];

  const ecoId = STATE.interaction.focusedEcoId;
  if (!room || !ecoId) return;

  const eco = (room.ecos || []).find((e) => e.id === ecoId);
  if (!eco) return;

  if (mode === 'absorb') {
    STATE.world.absorbed.add(eco.id);
    if (eco.actions?.absorb?.affinity) {
      const affinity = eco.actions.absorb.affinity;
      // ganho maior pra dar sensação de progresso
      if (affinity === 'guerra') gainAffinity('order', +2);
      if (affinity === 'memoria') gainAffinity('memory', +2);
      if (affinity === 'liberdade') gainAffinity('freedom', +2);
    }

    const abilityId = eco.actions?.absorb?.abilityUnlock;
    if (abilityId) unlockAbility(abilityId);

    // energia recompensa
    STATE.player.energy = clamp(STATE.player.energy + 6, 0, STATE.player.maxEnergy);
  }

  if (mode === 'destroy') {
    STATE.world.destroyed.add(eco.id);
    const delta = eco.actions?.destroy?.affinityDelta;
    if (delta) {
      if (typeof delta.order === 'number') gainAffinity('order', delta.order);
      if (typeof delta.memory === 'number') gainAffinity('memory', delta.memory);
      if (typeof delta.freedom === 'number') gainAffinity('freedom', delta.freedom);
    }

    // destruir cobra energia (impede “farm”)
    STATE.player.energy = clamp(STATE.player.energy - 4, 0, STATE.player.maxEnergy);
  }

  clampStats();
  STATE.currentRoom = STATE.roomId;
}


function interactPortal() {
  const room = ROOMS[STATE.roomId];
  const portal = STATE.interaction.focusedPortal;
  if (!room || !portal) return;

  const req = portal.requires || { abilities: [] };
  const requiredAbilities = req.abilities || [];
  if (!hasAbilities(requiredAbilities)) return;

  // transfer para nova sala
  STATE.roomId = portal.toRoom;
  STATE.player.x = portal.to.x;
  STATE.player.y = portal.to.y;
  // reset interação/batalha
  STATE.combat.enemyId = null;
  STATE.combat.enemyAlive = false;
  STATE.combat.enemyHp = 0;
  STATE.interaction.focusedEcoId = null;
  STATE.interaction.focusedPortal = null;

  STATE.currentRoom = STATE.roomId;
}


function attemptRupture() {
  // R — alto risco/alto impacto, com “glitch de tela”.
  const abilityId = 'ruptura';
  if (!STATE.player.abilities.has(abilityId)) return;

  const ability = GAME_DATA.abilities[abilityId];
  if (!ability) return;
  if (!canUseAbility(abilityId)) return;
  if (!spendEnergy(ability.costEnergy)) return;

  STATE.player.cooldown[abilityId] = nowMs() + ability.cooldownMs;

  // HUD/efeitos: glitch por alguns frames
  STATE.world.glitchUntil = nowMs() + 600;

  const effect = ability.effect || {};
  const chaosChance = typeof effect.chaosChance === 'number' ? effect.chaosChance : 0.35;

  // “Drenar eco do ambiente”: se houver ecos na sala ainda não processados, cura um pouco mais.
  const room = ROOMS[STATE.roomId];
  const remainingEcos = (room.ecos || []).filter((eco) => !STATE.world.absorbed.has(eco.id) && !STATE.world.destroyed.has(eco.id));
  const ecoCount = remainingEcos.length;

  const baseHeal = typeof effect.heal === 'number' ? effect.heal : 9;
  const heal = clamp(baseHeal + ecoCount * 2, 0, STATE.player.maxHp);
  STATE.player.hp = clamp(STATE.player.hp + heal, 0, STATE.player.maxHp);

  // caos controlado (chance): se falhar, causa dano em si e reposiciona (sem atravessar paredes)
  if (Math.random() <= chaosChance) {
    STATE.player.hp = clamp(STATE.player.hp - (effect.selfDamage || 4), 0, STATE.player.maxHp);
    const maxDist = effect.chaosMaxTileDistance || 3;

    const candidates = [
      { dx: 1, dy: 0 }, { dx: -1, dy: 0 }, { dx: 0, dy: 1 }, { dx: 0, dy: -1 },
      { dx: 2, dy: 0 }, { dx: -2, dy: 0 }, { dx: 0, dy: 2 }, { dx: 0, dy: -2 },
      { dx: 3, dy: 0 }, { dx: -3, dy: 0 }, { dx: 0, dy: 3 }, { dx: 0, dy: -3 }
    ];

    for (const c of candidates) {
      const d = Math.abs(c.dx) + Math.abs(c.dy);
      if (d > maxDist) continue;
      const nx = STATE.player.x + c.dx;
      const ny = STATE.player.y + c.dy;
      if (isWalkable(room, nx, ny)) {
        // evita colidir com inimigo (muda de prioridade, mas mantemos simples)
        const enemy = getEnemyInRoom(room);
        if (!(enemy && enemy.x === nx && enemy.y === ny)) {
          STATE.player.x = nx;
          STATE.player.y = ny;
        }
        break;
      }
    }
  }

  clampStats();

  if (STATE.player.hp <= 0) {
    STATE.phase = 'dead';
    setPhase('dead');
    return;
  }

  STATE.currentRoom = STATE.roomId;
}


function attemptAttack() {

  const room = ROOMS[STATE.roomId];
  const enemy = getEnemyInRoom(room);
  if (!enemy) {
    // ataque sem inimigo: dá feedback mas sem efeito.
    return;
  }

  // iniciar combate somente se inimigo está próximo (manhattan <=1)
  const d = Math.abs(enemy.x - STATE.player.x) + Math.abs(enemy.y - STATE.player.y);
  if (d > 1) return;

  if (!STATE.combat.enemyAlive || STATE.combat.enemyId !== enemy.id) {
    startCombatIfNeeded(enemy);
  }

  // ataque básico
  const baseDmg = 6;
  const attackCd = 260;
  const t = nowMs();
  if (t - STATE.combat.lastAttackAt < attackCd) return;
  STATE.combat.lastAttackAt = t;

  STATE.combat.enemyHp = Math.max(0, STATE.combat.enemyHp - baseDmg);
  STATE.player.energy = clamp(STATE.player.energy + 1.5, 0, STATE.player.maxEnergy);

  if (STATE.combat.enemyHp <= 0) {
    STATE.world.defeatedEnemies.add(enemy.id);
    STATE.combat.enemyAlive = false;
    if (STATE.roomId === 'sanctum') {
      STATE.phase = 'final';
      setPhase('final');
    }
  }

  STATE.currentRoom = STATE.roomId;
}


function attemptAbility() {
  // Q — habilidade: usa primeira habilidade disponível (MVP) EXCETO R.
  const abilityOrder = ['investida', 'revelar_segredos', 'teleporte_curto'];

  const unlocked = abilityOrder.find((id) => STATE.player.abilities.has(id));
  if (!unlocked) return;

  const ability = GAME_DATA.abilities[unlocked];
  if (!ability) return;
  if (!canUseAbility(unlocked)) return;
  if (!spendEnergy(ability.costEnergy)) return;

  STATE.player.cooldown[unlocked] = nowMs() + ability.cooldownMs;

  if (unlocked === 'investida') {

    // só funciona perto do inimigo
    const room = ROOMS[STATE.roomId];
    const enemy = getEnemyInRoom(room);
    if (enemy) {
      const d = Math.abs(enemy.x - STATE.player.x) + Math.abs(enemy.y - STATE.player.y);
      if (d <= 2) {
        // aplica dano
        STATE.combat.enemyHp = Math.max(0, STATE.combat.enemyHp - ability.effect.damage);
        if (!STATE.combat.enemyAlive || STATE.combat.enemyId !== enemy.id) startCombatIfNeeded(enemy);

        // se matou
        if (STATE.combat.enemyHp <= 0) {
          STATE.world.defeatedEnemies.add(enemy.id);
          STATE.combat.enemyAlive = false;
          if (STATE.roomId === 'sanctum') {
            STATE.phase = 'final';
            STATE.phase = 'final';
            setPhase('final');
          }
        }
      }
    }
  }


  if (unlocked === 'revelar_segredos') {
    // efeito MVP: aumenta energia e “remove” paredes de fantasia ao revelar portais:
    // aqui apenas dá um bônus direto nas afinidades e revela portal via HUD.
    STATE.player.energy = clamp(STATE.player.energy + 8, 0, STATE.player.maxEnergy);
    gainAffinity('memory', +1);
    clampStats();
  }

  if (unlocked === 'teleporte_curto') {
    const room = ROOMS[STATE.roomId];
    // Blink simples: tenta um tile caminhável até 4 passos de distância
    const maxDist = ability.effect.maxTileDistance || 4;

    // escolhe um destino determinístico leve (primeiro que passar nos constraints)
    const candidates = [
      { dx: 1, dy: 0 }, { dx: -1, dy: 0 }, { dx: 0, dy: 1 }, { dx: 0, dy: -1 },
      { dx: 2, dy: 0 }, { dx: -2, dy: 0 }, { dx: 0, dy: 2 }, { dx: 0, dy: -2 },
      { dx: 3, dy: 0 }, { dx: -3, dy: 0 }, { dx: 0, dy: 3 }, { dx: 0, dy: -3 },
      { dx: 4, dy: 0 }, { dx: -4, dy: 0 }, { dx: 0, dy: 4 }, { dx: 0, dy: -4 }
    ];

    let moved = false;
    for (const c of candidates) {
      const nx = STATE.player.x + c.dx;
      const ny = STATE.player.y + c.dy;
      const d = Math.abs(c.dx) + Math.abs(c.dy);
      if (d > maxDist) continue;
      if (isWalkable(room, nx, ny)) {
        STATE.player.x = nx;
        STATE.player.y = ny;
        moved = true;
        break;
      }
    }

    // recompensa se moveu
    if (moved) STATE.player.energy = clamp(STATE.player.energy + 2, 0, STATE.player.maxEnergy);
  }

  clampStats();
  STATE.currentRoom = STATE.roomId;
}

function handleActionE() {
  const room = ROOMS[STATE.roomId];
  const focusedEcoId = findFocusedEco(room);
  STATE.interaction.focusedEcoId = focusedEcoId;
  const portal = findFocusedPortal(room);
  STATE.interaction.focusedPortal = portal;

  if (focusedEcoId) {
    // E prioriza a jornada principal: absorver, ganhar afinidade e desbloquear
    // habilidades. A ação destrutiva continua disponível em X.
    interactEcoAbsorbDestroy('absorb');
    STATE.interaction.promptOpen = false;
  } else if (portal) {
    interactPortal();
  }
}

// --- Loop principal ---
let lastFrame = nowMs();
let moveCooldown = 0;

function tryMove(dx, dy) {
  const room = ROOMS[STATE.roomId];
  const nx = STATE.player.x + dx;
  const ny = STATE.player.y + dy;
  if (!isWalkable(room, nx, ny)) return false;

  // se houver inimigo e colisão: bloqueia
  const enemy = getEnemyInRoom(room);
  if (enemy && enemy.x === nx && enemy.y === ny) return false;

  STATE.player.x = nx;
  STATE.player.y = ny;
  return true;
}

function tick() {
  const t = nowMs();
  const dt = t - lastFrame;
  lastFrame = t;

  if (STATE.phase !== 'playing') {
    if (typeof document !== 'undefined') render(STATE, ROOMS);
    return;
  }

  ensureEnergyRegen(dt);

  // cooldown de movimento em grid
  moveCooldown -= dt;
  if (moveCooldown <= 0) {
    const stepMs = 120;

    // prioridade: teclas pressionadas
    let moved = false;
    if (STATE.input.up) moved = tryMove(0, -1);
    else if (STATE.input.down) moved = tryMove(0, +1);
    else if (STATE.input.left) moved = tryMove(-1, 0);
    else if (STATE.input.right) moved = tryMove(+1, 0);

    if (moved) {
      moveCooldown = stepMs;
      STATE.interaction.promptOpen = false;
      STATE.currentRoom = STATE.roomId;
    }
    // renderer decide o que desenhar; lógica não chama render aqui

  }


  // combate: o inimigo ataca se estiver próximo
  const room = ROOMS[STATE.roomId];
  const enemy = getEnemyInRoom(room);

  if (enemy) {
    // se jogador chega perto inicia combate
    const dist = Math.abs(enemy.x - STATE.player.x) + Math.abs(enemy.y - STATE.player.y);
    if (dist <= 1 && (!STATE.combat.enemyAlive || STATE.combat.enemyId !== enemy.id)) {
      startCombatIfNeeded(enemy);
    }

    if (STATE.combat.enemyAlive) {
      const t2 = nowMs();
      const inRangeToHit = dist <= 1;

      // windup simples
      if (STATE.combat.enemyWindupUntil > 0) {
        if (t2 >= STATE.combat.enemyWindupUntil) {
          // efetiva dano
          STATE.player.hp -= enemy.dmg;
          STATE.combat.enemyWindupUntil = 0;
          if (STATE.player.hp <= 0) {
            STATE.phase = 'dead';
            setPhase('dead');
            return;
          }
        }

      } else {
        // agenda ataque se cooldown passou e estiver em alcance
        const canAttack = (t2 - STATE.combat.lastEnemyAttackAt) >= enemy.cooldownMs;
        if (inRangeToHit && canAttack) {
          STATE.combat.lastEnemyAttackAt = t2;
          STATE.combat.enemyWindupUntil = t2 + enemy.windupMs;
        }
      }
    }
  }

  // renderer desenha tudo a partir do estado (sem lógica mexer em DOM)
  if (typeof document !== 'undefined') {
    render(STATE, ROOMS);
  }
}


// --- Input ---
function onKeyDown(e) {
  if (STATE.phase === 'intro' || STATE.phase === 'final' || STATE.phase === 'dead') {
    if (e.key === 'Enter') {
      resetGame('playing');
    }
    return;
  }

  const k = e.key.toLowerCase();
  if (k === 'w') STATE.input.up = true;
  if (k === 's') STATE.input.down = true;
  if (k === 'a') STATE.input.left = true;
  if (k === 'd') STATE.input.right = true;

  if (k === 'e') {
    // evita repetição agressiva
    if (!STATE.input.action) {
      STATE.input.action = true;
      handleActionE();
    }
  }

  if (k === 'x') {
    const room = ROOMS[STATE.roomId];
    STATE.interaction.focusedEcoId = findFocusedEco(room);
    if (STATE.interaction.focusedEcoId) interactEcoAbsorbDestroy('destroy');
  }

  if (k === 'f') {
    attemptAttack();
  }

  if (k === 'q') {
    attemptAbility();
  }

  if (k === 'r') {
    attemptRupture();
  }
}


function onKeyUp(e) {
  const k = e.key.toLowerCase();
  if (k === 'w') STATE.input.up = false;
  if (k === 's') STATE.input.down = false;
  if (k === 'a') STATE.input.left = false;
  if (k === 'd') STATE.input.right = false;
  if (k === 'e') STATE.input.action = false;
}

if (typeof document !== 'undefined') {
  document.addEventListener('keydown', onKeyDown);
  document.addEventListener('keyup', onKeyUp);

  // Botões UI
  const restartBtn = document.getElementById('restart');
  const choicesEl = document.getElementById('choices');

  if (restartBtn) {
    restartBtn.addEventListener('click', () => {
      resetGame('playing');
    });
  }

  // rebind buttons (usa closures existentes abaixo)
}


function bindButtonsOnce() {
  if (bindButtonsOnce.done) return;
  bindButtonsOnce.done = true;

  const choicesEl = document.getElementById('choices');
  if (choicesEl) {
    choicesEl.addEventListener('click', (e) => {
      // não usado no MVP
    });
  }

  document.addEventListener('click', (e) => {
    const target = e.target;
    if (!(target instanceof HTMLElement)) return;

    if (target.id === 'btn-attack') attemptAttack();
    if (target.id === 'btn-ability') attemptAbility();
    if (target.id === 'btn-eco') {
      // botão “econclusivo” absorve
      interactEcoAbsorbDestroy('absorb');
      STATE.interaction.promptOpen = false;
    }
    if (target.id === 'btn-portal') {
      interactPortal();
      STATE.interaction.promptOpen = false;
    }
  });
}

if (typeof document !== 'undefined') {
  bindButtonsOnce();
}


// --- Init ---
function loop() {
  tick();
  if (typeof requestAnimationFrame !== 'undefined') requestAnimationFrame(loop);
}

// Renderização (DOM) fica 100% no renderer
if (typeof document !== 'undefined' && typeof requestAnimationFrame !== 'undefined') {
  requestAnimationFrame(loop);
}




