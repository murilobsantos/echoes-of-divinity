import { chargePercent, cooldownPercent, meterPercent } from './data/rules.js';
import { playerFrameFor } from './data/playerFrames.js';
import { enemyFrameFor } from './data/enemyFrames.js';

const el = (id) => document.getElementById(id);
let sceneSignature = '';
let playerNode;
const runtimeVfx = [];
const assetSlots = Object.freeze({
  health: '--asset-ui-health-bar', inventory: '--asset-ui-inventory-slot', abilities: '--asset-ui-abilities', dialogue: '--asset-ui-dialogue-box',
});

// API de apresentação: gameplay pode pedir feedback sem conhecer o DOM.
export function spawnVfx(type, { x, y, facing = 'right', duration = 360 } = {}) {
  runtimeVfx.push({ type, x, y, facing, until: performance.now() + duration });
}

// Uso manual/de ferramentas de desenvolvimento. Nunca é chamado no carregamento
// da página: uma geração sempre depende de uma ação explícita do desenvolvedor.
export async function generateDevAsset(endpoint, kind, slot) {
  const response = await fetch(`http://127.0.0.1:8787${endpoint}`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ kind }) });
  const data = await response.json();
  if (!response.ok || !data.artifacts?.[0]) throw new Error(data.error || 'Geração não retornou um PNG.');
  const variable = assetSlots[slot];
  if (!variable) throw new Error(`Slot visual inválido: ${slot}`);
  document.documentElement.style.setProperty(variable, `url('./${data.artifacts[0]}')`);
  return data;
}

export function initRenderer() {
  const screen = el('screen');
  if (!screen) return;
  sceneSignature = '';
  playerNode = null;
  screen.innerHTML = '<div id="world"><div id="camera"><div class="parallax"></div><div id="terrain"></div><div id="entities"></div><div id="actors"></div><div id="effects"></div></div><div class="game-ambience"></div><div id="overlay"></div></div>';
}

function drawLevel(level) {
  const terrain = el('terrain');
  const actors = el('actors');
  const signature = `${level.id}:${level.solids.length}:${level.props.length}`;
  if (signature === sceneSignature) return;
  terrain.innerHTML = '';
  actors.querySelectorAll('.map-prop').forEach((node) => node.remove());
  for (const solid of level.solids) {
    const node = document.createElement('div');
    node.className = `platform platform-${solid.kind}`;
    Object.assign(node.style, { left: `${solid.x}px`, top: `${solid.y}px`, width: `${solid.w}px`, height: `${solid.h}px` });
    terrain.appendChild(node);
  }
  for (const prop of level.props) {
    const node = document.createElement('div');
    node.className = `map-prop prop-${prop.kind}`;
    Object.assign(node.style, { left: `${prop.x}px`, top: `${prop.y}px` });
    actors.appendChild(node);
  }
  sceneSignature = signature;
}

function syncPlayer(player) {
  const actors = el('actors');
  if (!playerNode || !actors.contains(playerNode)) {
    playerNode = document.createElement('div');
    playerNode.className = 'platform-player';
    playerNode.innerHTML = '<img class="player-sprite ritual-sprite" alt=""><span class="vessel-mark vessel-mark-arauto" aria-hidden="true"></span><span class="vessel-mark vessel-mark-athena" aria-hidden="true"></span><span class="vessel-rune vessel-rune-athena" aria-hidden="true"></span><span class="vessel-mark vessel-mark-hermes" aria-hidden="true"></span><span class="vessel-mark vessel-mark-hades" aria-hidden="true"></span>';
    actors.appendChild(playerNode);
  }
  // Arredondamento elimina subpixels que fazem pixels nítidos parecerem vibrar
  // durante queda, pouso e deslocamento da câmera.
  const affinities = Object.entries(player.affinity);
  const [echo, echoLevel] = affinities.reduce((best, current) => current[1] > best[1] ? current : best, ['none', 0]);
  const marks = player.divineMarks || new Set();
  const markClasses = [...marks].map((mark) => ` mark-${mark}`).join('');
  playerNode.className = `platform-player${echoLevel ? ` echo-form echo-${echo} echo-tier-${Math.min(echoLevel, 3)}` : ''}${markClasses}`;
  playerNode.dataset.facing = player.facing;
  Object.assign(playerNode.style, { left: `${Math.floor(player.x - 8)}px`, top: `${Math.floor(player.y - 8)}px` });
  const sprite = playerNode.firstElementChild;
  const action = player.action;
  // className substitui toda a lista anterior atomicamente: uma folha de
  // ataque nunca concorre com idle/walk no mesmo frame.
  sprite.className = `player-sprite ritual-sprite action-${action} anim-${action}${player.attack ? ` phase-${player.attack.phase}` : ''}`;
  const frame = playerFrameFor(player, performance.now());
  if (sprite.dataset.frame !== frame) {
    sprite.src = frame;
    sprite.dataset.frame = frame;
  }
  // Uma direção do PixelLab é suficiente: o espelhamento preserva a leitura
  // da espada e evita gerar/armazenar uma segunda versão inconsistente.
  sprite.style.transform = `translateX(-50%) scaleX(${player.facing === 'left' ? -1 : 1})`;
}

function drawDynamic(state, level) {
  const entities = el('entities');
  const effects = el('effects');
  const overlay = el('overlay');
  entities.innerHTML = '';
  overlay.innerHTML = '';
  const hp = meterPercent(state.player.hp, state.player.maxHp);
  const vigor = meterPercent(state.player.energy, state.player.maxEnergy);
  const time = performance.now();
  const skillCooldown = cooldownPercent(time, state.player.cooldown.skill, 900);
  const dashCooldown = cooldownPercent(time, state.player.cooldown.dash, 600);
  const charge = chargePercent(state.player.attackInputStarted, time);
  const affinity = state.player.affinity;
  const tutorial = state.world.tutorial;
  const tutorialStep = !tutorial.moved ? 'A/D · mover' : !tutorial.jumped ? 'W ou Espaço · pular' : !tutorial.attacked ? 'F · atacar' : !tutorial.choseEcho ? 'E · tocar o Altar' : 'Siga o brilho do portal';
  const skillUnlocked = state.player.abilities.has('ordem_ruptura') || state.player.abilities.has('revelar_segredos');
  const skillClass = `${skillUnlocked ? '' : ' locked'} cooldown-${skillCooldown > 0}`;
  const dashClass = `${state.player.abilities.has('eco_dash') ? '' : ' locked'} cooldown-${dashCooldown > 0}`;
  const prompt = state.prompt ? `<div class="context-prompt"><kbd>${state.prompt.key}</kbd><span>${state.prompt.text}</span></div>` : '';
  overlay.innerHTML = `<div class="world-hud hud-retro"><div class="hud-title"><span>LOCAL ATUAL</span><strong>${level.name}</strong></div><div class="ornate-meter health" style="--value:${hp}%"><span>ESSÊNCIA</span><b>${state.player.hp}/${state.player.maxHp}</b><i></i></div><div class="ornate-meter energy" style="--value:${vigor}%"><span>VIGOR</span><b>${Math.floor(state.player.energy)}/${state.player.maxEnergy}</b><i></i></div><div class="hud-abilities" aria-label="Habilidades"><em class="charge-${charge > 0}" style="--charge:${charge}%" title="F: toque para corte; segure para golpe pesado">F</em><em class="${skillClass}" style="--cooldown:${skillCooldown}%" title="Q: Ruptura / Revelação">Q</em><em class="${dashClass}" style="--cooldown:${dashCooldown}%" title="Shift/C: Eco Dash">⇧</em></div><div class="hud-affinities" aria-label="Afinidades"><span>◈ ${affinity.order}</span><span>◉ ${affinity.memory}</span><span>✦ ${affinity.freedom}</span></div><small class="tutorial-step">${level.id === 'despertar' ? tutorialStep : 'F: toque para corte; segure para golpe pesado · Q: poder do Eco · Shift/C: dash'}</small></div>${prompt}`;
  for (const eco of level.ecos) if (!state.world.absorbed.has(eco.id)) {
    const node = document.createElement('div'); node.className = `platform-eco eco-${eco.type}`;
    // Os dados guardam a altura do brilho/orbe legado. O altar PixelLab é
    // 50px mais alto e precisa descer para ancorar sua base no terreno.
    Object.assign(node.style, { left: `${eco.x}px`, top: `${eco.y + 50}px` }); entities.appendChild(node);
  }
  if (state.world.revealed.has(level.id)) for (const secret of level.secrets || []) {
    const node = document.createElement('div');
    node.className = `revealed-secret secret-${secret.kind}`;
    Object.assign(node.style, { left: `${secret.x}px`, top: `${secret.y}px` });
    entities.appendChild(node);
  }
  for (const portal of [level.portal, level.returnPortal].filter(Boolean)) {
    const node = document.createElement('div'); node.className = 'platform-portal';
    Object.assign(node.style, { left: `${portal.x}px`, top: `${portal.y}px`, width: `${portal.w}px`, height: `${portal.h}px` }); entities.appendChild(node);
  }
  for (const template of level.enemies || []) {
    const enemy = state.world.enemies.get(template.id);
    if (!enemy || state.world.defeatedEnemies.has(enemy.id)) continue;
    const frame = enemyFrameFor(enemy, time);
    const unit = document.createElement('div');
    unit.className = `enemy-unit enemy-${enemy.type} enemy-${enemy.action} enemy-facing-${enemy.facing}`;
    if (enemy.boss) unit.classList.add('enemy-boss');
    Object.assign(unit.style, { left: `${Math.floor(enemy.x)}px`, top: `${Math.floor(enemy.y - 8)}px` });
    unit.innerHTML = `<img class="platform-enemy" src="${frame}" alt="${enemy.boss ? 'O Último Arauto' : 'Sentinela de Pedra hostil'}"><div class="enemy-health" style="--value:${Math.max(0, Math.round((enemy.hp / enemy.maxHp) * 100))}%"><i></i></div>`;
    entities.appendChild(unit);
    if (enemy.boss && state.world.bossAwake) overlay.insertAdjacentHTML('beforeend', `<section class="boss-health" aria-label="Vida de O Último Arauto"><span>CHEFE DO SANTUÁRIO</span><strong>O ÚLTIMO ARAUTO</strong><i style="--value:${Math.max(0, Math.round((enemy.hp / enemy.maxHp) * 100))}%"></i></section>`);
  }
  runtimeVfx.splice(0, runtimeVfx.length, ...runtimeVfx.filter((item) => item.until > performance.now()));
  for (const item of [...state.effects, ...runtimeVfx]) {
    const node = document.createElement('div'); node.className = `vfx vfx-${item.type}${item.facing ? ` facing-${item.facing}` : ''}`;
    Object.assign(node.style, { left: `${item.x}px`, top: `${item.y}px` }); effects.appendChild(node);
  }
  if (state.dialogue) {
    const { speaker, visibleText, complete } = state.dialogue;
    overlay.insertAdjacentHTML('beforeend', `<section class="dialogue-box" role="status"><strong>${speaker}</strong><p>${visibleText}<span class="typing-caret">${complete ? '◆' : '▌'}</span></p><small>${complete ? 'E / Enter para continuar' : ''}</small></section>`);
  }
  if (state.bossIntro) {
    const revealing = performance.now() >= state.bossIntro.revealAt;
    overlay.insertAdjacentHTML('beforeend', `<section class="boss-intro${revealing ? ' is-revealed' : ''}" aria-live="assertive"><span>${revealing ? 'ECO DA GUERRA' : 'O SANTUÁRIO RESPIRA'}</span>${revealing ? '<strong>O ÚLTIMO ARAUTO</strong><small>O último servo ainda sustenta uma ordem que não existe.</small>' : ''}</section>`);
  }
  if (state.choice) {
    const choices = [
      ['1', 'order', 'Dominar', 'Ordem', 'Transformar o eco em juramento e disciplina.'],
      ['2', 'memory', 'Purificar', 'Memória', 'Guardar a lembrança sem possuir seu poder.'],
      ['3', 'freedom', 'Despedaçar', 'Liberdade', 'Libertar os fragmentos para abrir novos caminhos.'],
    ];
    overlay.insertAdjacentHTML('beforeend', `<section class="echo-choice" role="dialog" aria-label="Escolha de Eco"><p class="choice-eyebrow">ALTAR DOS ECOS</p><h2>O que este fragmento se tornará?</h2><p>Uma decisão molda sua afinidade e permanece na jornada.</p><div class="choice-grid">${choices.map(([key, type, title, label, text]) => `<button class="choice-${type}" data-choice="${type}"><kbd>${key}</kbd><strong>${title}</strong><span>${label}</span><small>${text}</small></button>`).join('')}</div></section>`);
    overlay.querySelectorAll('[data-choice]').forEach((button) => button.addEventListener('click', () => window.dispatchEvent(new CustomEvent('echo-choice', { detail: button.dataset.choice }))));
  }
}

function intro() {
  const screen = el('screen');
  if (screen) screen.innerHTML = '<section class="title-screen"><p class="eyebrow">PLATAFORMA 2D · VERTICAL SLICE</p><h1>Echoes <em>of</em> Divinity</h1><p class="title-copy">Atravesse as ruínas suspensas, absorva ecos e alcance o Santuário.</p><div class="control-grid"><span><b>A/D</b> mover</span><span><b>W · ↑ · Espaço</b> pular</span><span><b>F · Q/R</b> ataque e skill</span></div><p class="press-enter">PRESSIONE <b>ENTER</b></p></section>';
}

function defeat() {
  const screen = el('screen');
  if (screen) screen.innerHTML = '<section class="title-screen defeat-screen"><p class="eyebrow">ECO DISSIPADO</p><h1>A ruína <em>venceu</em>.</h1><p class="title-copy">A Sentinela fragmentou sua forma, mas um Eco ainda pode retornar ao despertar.</p><p class="press-enter">PRESSIONE <b>ENTER</b> PARA RECOMEÇAR</p></section>';
}

function victory() {
  const screen = el('screen');
  if (screen) screen.innerHTML = '<section class="title-screen victory-screen"><p class="eyebrow">O ÚLTIMO ARAUTO CAIU</p><span class="mark-preview mark-arauto" aria-hidden="true"></span><h1>O vazio agora <em>escuta</em>.</h1><p class="title-copy">Uma fissura nova atravessa a máscara. O Vaso aceitou a primeira marca — e a próxima divindade ainda é uma escolha.</p><p class="press-enter">PRESSIONE <b>ENTER</b> PARA RECOMEÇAR</p></section>';
}

export function render(state, rooms) {
  if (state.phase === 'intro') return intro();
  if (state.phase === 'defeat') return defeat();
  if (state.phase === 'victory') return victory();
  if (!el('world')) initRenderer();
  const level = rooms[state.roomId];
  // A arte de fundo pode variar por sala sem contaminar a lógica de colisão.
  // O atributo também torna cada futura região um ponto de composição próprio.
  el('world').dataset.room = level.id;
  drawLevel(level);
  syncPlayer(state.player);
  drawDynamic(state, level);
  const viewport = 960;
  state.cameraX = Math.max(0, Math.min(level.width - viewport, state.player.x - viewport * .42));
  const shaking = (state.cameraShakeUntil || 0) > performance.now();
  const shakeX = shaking ? Math.round(Math.sin(performance.now() * .22) * 5) : 0;
  const shakeY = shaking ? Math.round(Math.cos(performance.now() * .29) * 3) : 0;
  el('camera').style.transform = `translate(${-Math.floor(state.cameraX) + shakeX}px, ${shakeY}px)`;
}
