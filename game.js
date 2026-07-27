import { GAME_DATA } from './data/gameData.js';
import { ROOMS } from './data/rooms.js';

import { initRenderer, render } from './renderer.js';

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

function hasMovementInput() {
  return STATE.input.up || STATE.input.down || STATE.input.left || STATE.input.right;
}

function restoreLocomotionAction() {
  if (STATE.player.isAttacking || STATE.player.actionTimer > 0) return;
  STATE.player.action = STATE.player.isMoving ? 'walk' : 'idle';
  if (!STATE.input.up && !STATE.input.down) STATE.player.verticalDirection = 'none';
}

function triggerPlayerAction(action, durationMs) {
  STATE.player.action = action;
  STATE.player.actionTimer = durationMs;
  STATE.player.isMoving = false;
}

function beginPlayerAttack() {
  if (STATE.player.isAttacking) return false;
  STATE.player.isAttacking = true;
  STATE.player.attackTimer = 300;
  STATE.player.action = 'attack';
  STATE.player.actionTimer = 0;
  STATE.player.isMoving = false;
  return true;
}

function updatePlayerAnimation(dt) {
  const player = STATE.player;

  if (player.isAttacking) {
    player.attackTimer = Math.max(0, player.attackTimer - dt);
    if (player.attackTimer === 0) {
      player.isAttacking = false;
      restoreLocomotionAction();
    }
    return;
  }

  if (player.actionTimer > 0) {
    player.actionTimer = Math.max(0, player.actionTimer - dt);
    if (player.actionTimer === 0) {
      if (player.action === 'jump') player.landUntil = nowMs() + 100;
      restoreLocomotionAction();
    }
    return;
  }

  restoreLocomotionAction();
}

function spawnEffect(type, x, y, duration = 520) {
  STATE.effects.push({ id: `${type}-${nowMs()}-${Math.random()}`, type, x, y, until: nowMs() + duration });
}

// `mapGrid` é a visão bidimensional ativa do mapa. Cada sala preserva sua
// própria matriz, mas a lógica de movimento sempre consulta esta referência.
// 0 = chão; 1 = parede sólida; 2 = objeto decorativo/atravessável.
export let mapGrid = [];

function getMapGrid(room) {
  if (!room?.map) return [];
  if (!room.map.grid) {
    room.map.grid = Array.from(
      { length: room.map.h },
      (_, row) => room.map.tiles.slice(row * room.map.w, (row + 1) * room.map.w)
    );
  }
  mapGrid = room.map.grid;
  return mapGrid;
}

function tileAt(room, x, y) {
  const grid = getMapGrid(room);
  return grid[y]?.[x];
}

function overlaps(a, b) {
  return a.x < b.x + b.w && a.x + a.w > b.x && a.y < b.y + b.h && a.y + a.h > b.y;
}

function playerHitboxAtPixels(pixelX, pixelY, tile) {
  // O sprite tem 96px de altura, mas a física mora nos pés: uma base estreita
  // de 32×20px. Assim a cabeça pode passar visualmente atrás de uma pilastra
  // sem permitir que o personagem atravesse a sua fundação.
  return { x: pixelX + 16, y: pixelY + 42, w: 32, h: 20 };
}

function playerHitboxAt(x, y, tile) {
  return playerHitboxAtPixels(x * tile, y * tile, tile);
}

function propBaseHitbox(prop, tile) {
  // Props ocupam uma célula visual de 64px; apenas a base toca o chão.
  return { x: prop.x * tile + 13, y: prop.y * tile + 45, w: 38, h: 19 };
}

function isWalkableHitbox(room, hitbox) {
  const tile = 64;
  const grid = getMapGrid(room);
  // A próxima posição é convertida de pixels para células de 64px antes de
  // aceitar o movimento. O AABB mantém a verificação correta se o sprite ou
  // a hitbox forem ajustados no futuro.
  const minX = Math.floor(hitbox.x / tile);
  const maxX = Math.floor((hitbox.x + hitbox.w - 1) / tile);
  const minY = Math.floor(hitbox.y / tile);
  const maxY = Math.floor((hitbox.y + hitbox.h - 1) / tile);
  for (let ty = minY; ty <= maxY; ty++) for (let tx = minX; tx <= maxX; tx++) {
    if (tx < 0 || ty < 0 || tx >= room.map.w || ty >= room.map.h || grid[ty]?.[tx] === 1) return false;
  }

  // Pilastras são sólidas somente na base. A tocha fica livre para não
  // bloquear o caminho, mas continua participando da profundidade visual.
  for (const prop of room.map.props || []) {
    if (prop.solid && overlaps(hitbox, propBaseHitbox(prop, tile))) return false;
  }
  return true;
}

function isWalkable(room, x, y) {
  return isWalkableHitbox(room, playerHitboxAt(x, y, 64));
}

function isWalkableAtPixels(room, pixelX, pixelY) {
  return isWalkableHitbox(room, playerHitboxAtPixels(pixelX, pixelY, 64));
}

function placePlayerAtTile(x, y) {
  STATE.player.x = x;
  STATE.player.y = y;
  STATE.player.renderX = x * 64;
  STATE.player.renderY = y * 64;
}

function syncPlayerCellFromPixels() {
  STATE.player.x = Math.floor((STATE.player.renderX + 32) / 64);
  STATE.player.y = Math.floor((STATE.player.renderY + 54) / 64);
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

    // A Ruptura é o dom de convergência: aparece após os três ecos-base.
    if (STATE.player.abilities.size >= 3) unlockAbility('ruptura');

    // energia recompensa
    STATE.player.energy = clamp(STATE.player.energy + 6, 0, STATE.player.maxEnergy);
    spawnEffect('absorb', eco.x, eco.y, 720);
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
    spawnEffect('dissipate', eco.x, eco.y, 520);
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
  placePlayerAtTile(portal.to.x, portal.to.y);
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
  triggerPlayerAction('attack', 300);
  spawnEffect('rupture', STATE.player.x, STATE.player.y, 680);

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
    spawnEffect('damage', STATE.player.x, STATE.player.y, 420);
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
          placePlayerAtTile(nx, ny);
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
  if (!beginPlayerAttack()) return;
  const room = ROOMS[STATE.roomId];
  const enemy = getEnemyInRoom(room);
  if (!enemy) {
    // Ataque no vazio ainda anima: ele comunica peso e responde ao comando.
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
  spawnEffect('hit', enemy.x, enemy.y, 360);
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
  if (STATE.player.isAttacking) return;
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
        beginPlayerAttack();
        if (!STATE.combat.enemyAlive || STATE.combat.enemyId !== enemy.id) startCombatIfNeeded(enemy);
        // aplica dano
        STATE.combat.enemyHp = Math.max(0, STATE.combat.enemyHp - ability.effect.damage);
        spawnEffect('ability', enemy.x, enemy.y, 500);

        // se matou
        if (STATE.combat.enemyHp <= 0) {
          STATE.world.defeatedEnemies.add(enemy.id);
          STATE.combat.enemyAlive = false;
          if (STATE.roomId === 'sanctum') {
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
    triggerPlayerAction('attack', 300);
    spawnEffect('ability', STATE.player.x, STATE.player.y, 500);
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
        placePlayerAtTile(nx, ny);
        moved = true;
        break;
      }
    }

    // recompensa se moveu
    if (moved) {
      STATE.player.energy = clamp(STATE.player.energy + 2, 0, STATE.player.maxEnergy);
      triggerPlayerAction('jump', 220);
    }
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

function collidesEnemyAtPixels(room, pixelX, pixelY) {
  const enemy = getEnemyInRoom(room);
  if (!enemy) return false;
  const playerBase = playerHitboxAtPixels(pixelX, pixelY, 64);
  const enemyBase = { x: enemy.x * 64 + 14, y: enemy.y * 64 + 40, w: 36, h: 24 };
  return overlaps(playerBase, enemyBase);
}

function updateContinuousMovement(deltaMs) {
  const player = STATE.player;
  const room = ROOMS[STATE.roomId];
  let dx = (STATE.input.right ? 1 : 0) - (STATE.input.left ? 1 : 0);
  let dy = (STATE.input.down ? 1 : 0) - (STATE.input.up ? 1 : 0);

  if (player.isAttacking || player.actionTimer > 0 || (dx === 0 && dy === 0)) {
    player.isMoving = false;
    if (!STATE.input.up && !STATE.input.down) player.verticalDirection = 'none';
    return;
  }

  // Normaliza diagonal para a velocidade não aumentar fora dos eixos.
  const magnitude = Math.hypot(dx, dy);
  dx /= magnitude;
  dy /= magnitude;
  const distance = player.speed * (Math.min(deltaMs, 50) / 1000);
  const nextX = player.renderX + dx * distance;
  const nextY = player.renderY + dy * distance;

  if (dx < 0) player.facing = 'left';
  if (dx > 0) player.facing = 'right';
  player.verticalDirection = dy < 0 ? 'up' : dy > 0 ? 'down' : 'none';

  // Resolve X e Y separadamente: ao encostar numa parede, o herói pode
  // deslizar pela lateral em vez de teletransportar ou tremer.
  let moved = false;
  if (isWalkableAtPixels(room, nextX, player.renderY) && !collidesEnemyAtPixels(room, nextX, player.renderY)) {
    player.renderX = nextX;
    moved = true;
  }
  if (isWalkableAtPixels(room, player.renderX, nextY) && !collidesEnemyAtPixels(room, player.renderX, nextY)) {
    player.renderY = nextY;
    moved = true;
  }

  player.isMoving = moved;
  if (moved) {
    syncPlayerCellFromPixels();
    STATE.interaction.promptOpen = false;
    STATE.currentRoom = STATE.roomId;
  }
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
  updateContinuousMovement(dt);
  updatePlayerAnimation(dt);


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
          spawnEffect('damage', STATE.player.x, STATE.player.y, 420);
          STATE.player.hitFlashUntil = nowMs() + 100;
          if (!STATE.player.isAttacking) triggerPlayerAction('hit', 160);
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
  if (k === 'w' || k === 'arrowup') STATE.input.up = true;
  if (k === 's' || k === 'arrowdown') STATE.input.down = true;
  if (k === 'a' || k === 'arrowleft') STATE.input.left = true;
  if (k === 'd' || k === 'arrowright') STATE.input.right = true;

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
  if (k === 'w' || k === 'arrowup') STATE.input.up = false;
  if (k === 's' || k === 'arrowdown') STATE.input.down = false;
  if (k === 'a' || k === 'arrowleft') STATE.input.left = false;
  if (k === 'd' || k === 'arrowright') STATE.input.right = false;
  if (k === 'e') STATE.input.action = false;
}

if (typeof document !== 'undefined') {
  document.addEventListener('keydown', onKeyDown);
  document.addEventListener('keyup', onKeyUp);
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




