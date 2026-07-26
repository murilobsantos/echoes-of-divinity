import { GAME_DATA } from './data/gameData.js';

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

function ensureFixedOverlays() {
  const restartBtn = el('restart');
  if (restartBtn && !restartBtn.dataset.bound) {
    restartBtn.dataset.bound = '1';
  }
}

export function initRenderer() {
  ensureWorld();
  ensureFixedOverlays();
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

  const hud = document.createElement('div');
  hud.className = 'world-hud';
  hud.innerHTML = `<strong>${room.name}</strong><span>HP ${state.player.hp}/${state.player.maxHp}</span><span>Energia ${Math.floor(state.player.energy)}</span><span>Ordem ${state.player.affinity.order} · Memória ${state.player.affinity.memory} · Liberdade ${state.player.affinity.freedom}</span><small>WASD mover · E absorver/portal · X destruir eco · F ataque · Q habilidade · R ruptura</small>`;
  effects.appendChild(hud);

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
    const { left, top } = pxTile(en.x, en.y);
    elEnemy.style.left = left;
    elEnemy.style.top = top;
    entities.appendChild(elEnemy);
  }

  // HUD (continua aqui por enquanto, mas já está 100% dentro do renderer)
  const hpEl = el('hud-hp');
  const enEl = el('hud-energy');
  const affEl = el('hud-aff');
  if (hpEl) hpEl.textContent = String(state.player.hp);
  if (enEl) enEl.textContent = String(Math.floor(state.player.energy));
  if (affEl) {
    affEl.textContent = `${state.player.affinity.order}/${state.player.affinity.memory}/${state.player.affinity.freedom}`;
  }

}

export function renderIntroPanel() {
  const screen = el('screen');
  if (!screen) return;

  screen.innerHTML = `
    <h2>Echoes of Divinity</h2>
    <p>Não é só texto: agora existe exploração, coleta de ecos, combate e habilidades.</p>
    <p><b>Objetivo do MVP:</b> achar ecos, desbloquear habilidades e derrotar o Guardião no Santuário Final.</p>
    <p class="hint"><span class="kbd">WASD</span> mover &nbsp;|&nbsp; <span class="kbd">E</span> eco/portal &nbsp;|&nbsp; <span class="kbd">F</span> ataq u e &nbsp;|&nbsp; <span class="kbd">Q</span> habilidade &nbsp;|&nbsp; <span class="kbd">R</span> ruptura</p>
  `;
}

export function renderDeathPanel() {
  const screen = el('screen');
  if (!screen) return;
  screen.innerHTML = `
    <h2>Você foi silenciado</h2>
    <p>O eco venceu. Recomece e mude seu destino tocando mais ecos.</p>
  `;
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

  screen.innerHTML = `
    <h2>${title}</h2>
    <p>${body}</p>
    <p><span class="kbd">ordem</span> ${order} &nbsp;|&nbsp; <span class="kbd">memória</span> ${memory} &nbsp;|&nbsp; <span class="kbd">liberdade</span> ${freedom}</p>
    <p><b>Teste concluído (MVP).</b></p>
  `;
}

