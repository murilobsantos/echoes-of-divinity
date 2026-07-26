const el = (id) => document.getElementById(id);

// Layers
function ensureWorld() {
  const screen = el('screen');
  if (!screen) return;

  // limpa conteúdo do screen e monta o container.
  screen.innerHTML = '';

  const world = document.createElement('div');
  world.id = 'world';

  const bg = document.createElement('div');
  bg.id = 'layer-background';
  bg.className = 'layer layer-background';
  bg.setAttribute('aria-hidden', 'true');

  const terrain = document.createElement('div');
  terrain.id = 'layer-terrain';
  terrain.className = 'layer layer-terrain';

  const entities = document.createElement('div');
  entities.id = 'layer-entities';
  entities.className = 'layer layer-entities';

  const effects = document.createElement('div');
  effects.id = 'layer-effects';
  effects.className = 'layer layer-effects';

  world.appendChild(bg);
  world.appendChild(terrain);
  world.appendChild(entities);
  world.appendChild(effects);

  screen.appendChild(world);
}

export function initRenderer() {
  ensureWorld();
}

function tileSizePx() {
  // o CSS define via --tile. Mantemos fallback.
  const root = document.documentElement;
  const v = getComputedStyle(root).getPropertyValue('--tile');
  const n = parseFloat(v);
  return Number.isFinite(n) ? n : 28;
}

function clear(elm) {
  if (!elm) return;
  elm.innerHTML = '';
}

export function render(state, roomsById) {
  // phases/painéis: renderer cuida disso; lógica só muda state.phase/state.messages.
  if (state.phase === 'intro') {
    renderIntroPanel();
    return;
  }
  if (state.phase === 'dead') {
    renderDeathPanel();
    return;
  }
  if (state.phase === 'final') {
    renderFinalPanel(state);
    return;
  }

  // Os painéis de intro/morte/final substituem o conteúdo da tela. Ao voltar
  // ao jogo, recriamos as camadas do mundo antes do primeiro frame jogável.
  if (!el('world')) ensureWorld();

  const room = roomsById[state.currentRoom || state.roomId];
  if (!room) return;

  const world = el('world');
  if (!world) return;

  const terrain = el('layer-terrain');
  const entities = el('layer-entities');
  const effects = el('layer-effects');
  const screen = el('screen');


  const TILE = tileSizePx();

  // câmera simples: translada world
  const cameraX = state.player.x * TILE - (TILE * room.map.w) / 2;
  const cameraY = state.player.y * TILE - (TILE * room.map.h) / 2;
  world.style.transform = `translate(${-cameraX}px, ${-cameraY}px)`;

  // render terrain (recria por sala)
  // Para MVP: recriar sempre (ainda simples). Depois dá pra otimizar por memoização.
  clear(terrain);
  clear(entities);
  clear(effects);
  if (screen) screen.classList.toggle('is-glitching', (state.world.glitchUntil || 0) > performance.now());

  state.effects = (state.effects || []).filter((effect) => effect.until > performance.now());

  const hud = document.createElement('div');
  hud.className = 'world-hud';
  hud.innerHTML = `<div class="hud-title"><span>LOCAL ATUAL</span><strong>${room.name}</strong></div><div class="hud-meter"><span>ESSÊNCIA</span><b>${state.player.hp}/${state.player.maxHp}</b><i style="--value:${(state.player.hp / state.player.maxHp) * 100}%"></i></div><div class="hud-meter energy"><span>VIGOR</span><b>${Math.floor(state.player.energy)}/${state.player.maxEnergy}</b><i style="--value:${(state.player.energy / state.player.maxEnergy) * 100}%"></i></div><div class="hud-affinities"><span>◈ ${state.player.affinity.order}</span><span>◉ ${state.player.affinity.memory}</span><span>✦ ${state.player.affinity.freedom}</span></div><small>WASD mover · E absorver/portal · X dissipar · F ataque · Q dom · R ruptura</small>`;
  effects.appendChild(hud);

  for (const effect of state.effects) {
    const node = document.createElement('div');
    node.className = `effect effect-${effect.type}`;
    node.style.left = `${effect.x * TILE}px`;
    node.style.top = `${effect.y * TILE}px`;
    effects.appendChild(node);
  }

  // ecos visíveis (para entidades)
  const visibleEcos = (room.ecos || []).filter((eco) => {
    if (state.world.absorbed.has(eco.id)) return false;
    if (state.world.destroyed.has(eco.id)) return false;
    return true;
  });

  // Terreno: apenas paredes/solo/portais (sem player/eco/enemy como tiles)
  for (let y = 0; y < room.map.h; y++) {
    for (let x = 0; x < room.map.w; x++) {
      const isWall = room.map.tiles[y * room.map.w + x] === 1;
      const portalHere = (room.map.portals || []).find((p) => p.x === x && p.y === y);

      const t = document.createElement('div');
      t.className = 'tile' + (isWall ? ' tile-wall' : ' tile-floor');
      t.style.left = `${x * TILE}px`;
      t.style.top = `${y * TILE}px`;

      if (portalHere) {
        t.classList.add('tile-portal');
        // token opcional: manter vazio pro look moderno (CSS pode usar ::after)
        t.textContent = '';
      }

      terrain.appendChild(t);
    }
  }

  // Entidades (player/eco/enemy) como div próprias
  function pxTile(x, y) {
    return { left: `${x * TILE}px`, top: `${y * TILE}px` };
  }

  // Player
  {
    const elPlayer = document.createElement('div');
    elPlayer.className = 'entity entity-player';
    const playerSprite = document.createElement('img');
    playerSprite.className = 'character-sprite character-sprite-player';
    playerSprite.src = './assets/sprites/echo-wanderer.png';
    playerSprite.alt = '';
    playerSprite.setAttribute('aria-hidden', 'true');
    elPlayer.appendChild(playerSprite);
    const { left, top } = pxTile(state.player.x, state.player.y);
    elPlayer.style.left = left;
    elPlayer.style.top = top;
    entities.appendChild(elPlayer);
  }

  // Ecos
  for (const eco of visibleEcos) {
    const elEco = document.createElement('div');
    elEco.className = 'entity entity-echo';
    const { left, top } = pxTile(eco.x, eco.y);
    elEco.style.left = left;
    elEco.style.top = top;
    elEco.dataset.ecoType = eco.type;
    entities.appendChild(elEco);
  }

  // Inimigo
  if (room.enemy && !state.world.defeatedEnemies.has(room.enemy.id)) {
    const en = room.enemy;
    const elEnemy = document.createElement('div');
    elEnemy.className = 'entity entity-enemy';
    const enemySprite = document.createElement('img');
    enemySprite.className = 'character-sprite character-sprite-enemy';
    enemySprite.src = './assets/sprites/echo-guardian.png';
    enemySprite.alt = '';
    enemySprite.setAttribute('aria-hidden', 'true');
    elEnemy.appendChild(enemySprite);
    const { left, top } = pxTile(en.x, en.y);
    elEnemy.style.left = left;
    elEnemy.style.top = top;
    entities.appendChild(elEnemy);
  }

}

export function renderIntroPanel() {
  const screen = el('screen');
  if (!screen) return;

  screen.innerHTML = `<section class="title-screen"><p class="eyebrow">UM VERTICAL SLICE DE FANTASIA SOMBRIA</p><h1>Echoes <em>of</em> Divinity</h1><div class="sigil">✦</div><p class="title-copy">As divindades desapareceram, mas seus ecos continuam presos no templo. Absorva-os, escolha o que preservar e alcance o Santuário.</p><div class="control-grid"><span><b>WASD</b> mover</span><span><b>E</b> absorver / portal</span><span><b>F · Q · R</b> combate e dons</span><span><b>X</b> dissipar eco</span></div><p class="press-enter">PRESSIONE <b>ENTER</b> PARA DESPERTAR</p></section>`;
}

export function renderDeathPanel() {
  const screen = el('screen');
  if (!screen) return;
  screen.innerHTML = `<section class="title-screen end-screen"><p class="eyebrow">A ESSÊNCIA SE DESFEZ</p><h1>Você foi silenciado</h1><div class="sigil danger">✕</div><p class="title-copy">O Guardião venceu esta travessia. Recomece, encontre ecos e volte mais forte.</p><p class="press-enter">PRESSIONE <b>ENTER</b> PARA RECOMEÇAR</p></section>`;
}

export function renderFinalPanel(state) {
  const screen = el('screen');
  if (!screen) return;

  const { order, memory, freedom } = state.player.affinity;
  const max = Math.max(order, memory, freedom);

  const endings = [];
  if (order === max) endings.push('order');
  if (memory === max) endings.push('memory');
  if (freedom === max) endings.push('freedom');

  let title;
  let body;

  if (endings.length >= 2) {
    title = 'Era do Equilíbrio Incerto';
    body = 'Forças opostas coexistem. Seu caminho não foi único — foi inevitável.';
  } else {
    const winner = endings[0];
    if (winner === 'order') {
      title = 'Era das Correntes Eternas';
      body = 'A ordem prevaleceu. Você impôs um significado que não se move.';
    } else if (winner === 'memory') {
      title = 'Era da Lembrança Perene';
      body = 'O passado tornou-se sagrado. Você preserva o que antes era perdido.';
    } else {
      title = 'Era dos Mil Caminhos';
      body = 'Nenhuma verdade ficou absoluta. Você abriu caminhos onde não existiam.';
    }
  }

  screen.innerHTML = `<section class="title-screen end-screen"><p class="eyebrow">O SANTUÁRIO RESPONDEU</p><h1>${title}</h1><div class="sigil">✦</div><p class="title-copy">${body}</p><div class="ending-affinity"><span>◈ Ordem ${order}</span><span>◉ Memória ${memory}</span><span>✦ Liberdade ${freedom}</span></div><p class="press-enter">PRESSIONE <b>ENTER</b> PARA UMA NOVA TRAVESSIA</p></section>`;
}

