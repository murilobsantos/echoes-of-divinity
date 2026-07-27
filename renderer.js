const el = (id) => document.getElementById(id);
let sceneSignature = '';
let playerNode;

export function initRenderer() {
  const screen = el('screen');
  if (!screen) return;
  screen.innerHTML = '<div id="world"><div id="camera"><div class="parallax"></div><div id="terrain"></div><div id="entities"></div><div id="actors"></div><div id="effects"></div></div><div class="game-ambience"></div></div>';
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
    playerNode.innerHTML = '<div class="player-sprite"></div>';
    actors.appendChild(playerNode);
  }
  // Arredondamento elimina subpixels que fazem pixels nítidos parecerem vibrar
  // durante queda, pouso e deslocamento da câmera.
  Object.assign(playerNode.style, { left: `${Math.floor(player.x - 8)}px`, top: `${Math.floor(player.y - 8)}px` });
  const sprite = playerNode.firstElementChild;
  const action = player.action;
  // className substitui toda a lista anterior atomicamente: uma folha de
  // ataque nunca concorre com idle/walk no mesmo frame.
  sprite.className = `player-sprite action-${action} anim-${action}${player.attack ? ` phase-${player.attack.phase}` : ''}`;
  // Os frames têm cerca de 17px de transparência abaixo das botas (em escala
  // 1,5×). Compensamos visualmente sem alterar a hitbox física dos pés.
  // O ataque foi recortado em 64px nativos; escalamos apenas sua apresentação
  // para preservar a imponência visual de 96px do personagem no mundo.
  const attackScale = action === 'attack' ? ' scale(1.5)' : '';
  sprite.style.transform = `translateY(18px) scaleX(${player.facing === 'left' ? -1 : 1})${attackScale}`;
}

function drawDynamic(state, level) {
  const entities = el('entities');
  const effects = el('effects');
  entities.innerHTML = '';
  effects.innerHTML = `<div class="world-hud"><strong>${level.name}</strong><span>ESSÊNCIA ${state.player.hp}/${state.player.maxHp}</span><span>VIGOR ${Math.floor(state.player.energy)}/${state.player.maxEnergy}</span><small>A/D mover · W/↑/Espaço pular · F atacar · Q/R skill · E interagir</small></div>`;
  for (const eco of level.ecos) if (!state.world.absorbed.has(eco.id)) {
    const node = document.createElement('div'); node.className = `platform-eco eco-${eco.type}`;
    Object.assign(node.style, { left: `${eco.x}px`, top: `${eco.y}px` }); entities.appendChild(node);
  }
  for (const portal of [level.portal, level.returnPortal].filter(Boolean)) {
    const node = document.createElement('div'); node.className = 'platform-portal';
    Object.assign(node.style, { left: `${portal.x}px`, top: `${portal.y}px`, width: `${portal.w}px`, height: `${portal.h}px` }); entities.appendChild(node);
  }
  const enemy = level.enemy && state.world.enemies.get(level.enemy.id);
  if (enemy && !state.world.defeatedEnemies.has(enemy.id)) {
    const node = document.createElement('img');
    node.className = `platform-enemy enemy-${enemy.action} enemy-facing-${enemy.facing}`;
    node.src = './assets/sprites/echo-guardian.png';
    node.alt = 'Sentinela de Pedra hostil';
    Object.assign(node.style, { left: `${Math.floor(enemy.x)}px`, top: `${Math.floor(enemy.y - 8)}px` });
    entities.appendChild(node);
  }
  for (const item of state.effects) {
    const node = document.createElement('div'); node.className = `vfx vfx-${item.type}${item.facing ? ` facing-${item.facing}` : ''}`;
    Object.assign(node.style, { left: `${item.x}px`, top: `${item.y}px` }); effects.appendChild(node);
  }
  if (state.choice) {
    const choices = [
      ['1', 'order', 'Dominar', 'Ordem', 'Transformar o eco em juramento e disciplina.'],
      ['2', 'memory', 'Purificar', 'Memória', 'Guardar a lembrança sem possuir seu poder.'],
      ['3', 'freedom', 'Despedaçar', 'Liberdade', 'Libertar os fragmentos para abrir novos caminhos.'],
    ];
    effects.insertAdjacentHTML('beforeend', `<section class="echo-choice" role="dialog" aria-label="Escolha de Eco"><p class="choice-eyebrow">ALTAR DOS ECOS</p><h2>O que este fragmento se tornará?</h2><p>Uma decisão molda sua afinidade e permanece na jornada.</p><div class="choice-grid">${choices.map(([key, type, title, label, text]) => `<button class="choice-${type}" data-choice="${type}"><kbd>${key}</kbd><strong>${title}</strong><span>${label}</span><small>${text}</small></button>`).join('')}</div></section>`);
    effects.querySelectorAll('[data-choice]').forEach((button) => button.addEventListener('click', () => window.dispatchEvent(new CustomEvent('echo-choice', { detail: button.dataset.choice }))));
  }
}

function intro() {
  const screen = el('screen');
  if (screen) screen.innerHTML = '<section class="title-screen"><p class="eyebrow">PLATAFORMA 2D · VERTICAL SLICE</p><h1>Echoes <em>of</em> Divinity</h1><p class="title-copy">Atravesse as ruínas suspensas, absorva ecos e alcance o Santuário.</p><div class="control-grid"><span><b>A/D</b> mover</span><span><b>W · ↑ · Espaço</b> pular</span><span><b>F · Q/R</b> ataque e skill</span></div><p class="press-enter">PRESSIONE <b>ENTER</b></p></section>';
}

export function render(state, rooms) {
  if (state.phase === 'intro') return intro();
  if (!el('world')) initRenderer();
  const level = rooms[state.roomId];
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
