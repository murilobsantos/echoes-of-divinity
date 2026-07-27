const el = (id) => document.getElementById(id);

// Layers
function ensureWorld() {
  const screen = el('screen');
  if (!screen) return;

  // limpa conteúdo do screen e monta o container.
  screen.innerHTML = '';
  // Se uma tela narrativa substituiu o mundo, a camada de terreno também foi
  // removida. Forçamos o próximo drawMap a reconstruí-la, mesmo na mesma sala.
  renderedMapSignature = '';

  const world = document.createElement('div');
  world.id = 'world';

  const bg = document.createElement('div');
  bg.id = 'layer-background';
  bg.className = 'layer layer-background';
  bg.setAttribute('aria-hidden', 'true');

  const ambience = document.createElement('div');
  ambience.className = 'game-ambience';
  ambience.setAttribute('aria-hidden', 'true');

  const terrain = document.createElement('div');
  terrain.id = 'layer-terrain';
  terrain.className = 'layer layer-terrain';

  const entities = document.createElement('div');
  entities.id = 'layer-entities';
  entities.className = 'layer layer-entities';

  const actors = document.createElement('div');
  actors.id = 'layer-actors';
  actors.className = 'layer layer-actors';

  const effects = document.createElement('div');
  effects.id = 'layer-effects';
  effects.className = 'layer layer-effects';

  world.appendChild(bg);
  world.appendChild(terrain);
  world.appendChild(entities);
  world.appendChild(actors);
  world.appendChild(effects);
  world.appendChild(ambience);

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

let playerNode = null;
let playerSpriteNode = null;
let pendingPlayerFrame = 0;
let pendingPlayerPosition = null;
let lastPlayerVisualSignature = '';
let renderedMapSignature = '';

function syncPlayerSprite(player, actors, tile) {
  if (!playerNode || !actors.contains(playerNode)) {
    playerNode = document.createElement('div');
    playerNode.className = 'entity entity-player';
    playerNode.setAttribute('aria-label', 'Viajante do Eco');

    playerSpriteNode = document.createElement('div');
    playerSpriteNode.className = 'player-sprite action-idle animation-idle facing-right';
    playerSpriteNode.setAttribute('aria-hidden', 'true');
    playerNode.appendChild(playerSpriteNode);
    actors.appendChild(playerNode);
    lastPlayerVisualSignature = '';
  }

  // A posição do ator é escrita em RAF, não em cada alteração intermediária de
  // estado. Isso mantém movimento e atualização visual no mesmo pulso do monitor.
  const playerHeight = 96;
  const renderX = Number.isFinite(player.renderX) ? player.renderX : player.x * tile;
  const renderY = Number.isFinite(player.renderY) ? player.renderY : player.y * tile;
  const playerTop = renderY - (playerHeight - tile);
  pendingPlayerPosition = { left: `${renderX}px`, top: `${playerTop}px` };
  if (!pendingPlayerFrame) {
    pendingPlayerFrame = requestAnimationFrame(() => {
      if (playerNode && pendingPlayerPosition) {
        playerNode.style.left = pendingPlayerPosition.left;
        playerNode.style.top = pendingPlayerPosition.top;
      }
      pendingPlayerFrame = 0;
    });
  }
  // Y-sorting clássico: a ordem vem da base no chão, não da ordem em que os
  // nós foram criados. Empates favorecem props sólidos, para o Viajante passar
  // atrás de uma pilastra antes de alcançar sua fundação.
  playerNode.style.zIndex = String(Math.floor(playerTop + playerHeight));

  const landed = (player.landUntil || 0) > performance.now();
  const hit = (player.hitFlashUntil || 0) > performance.now();
  // A classe de locomoção é recalculada em todo frame: nunca sobra um idle
  // preso após o jogador começar a andar, e ataques/dano continuam usando a
  // linha própria do spritesheet.
  const locomotion = player.isMoving ? 'walk' : 'idle';
  const visualAction = player.action === 'idle' || player.action === 'walk' ? locomotion : player.action;
  const locomotionClass = visualAction === locomotion ? `anim-${locomotion}` : '';
  const signature = `${visualAction}|${locomotionClass}|${player.facing}|${hit}|${landed}`;
  if (signature !== lastPlayerVisualSignature) {
    // Limpa o estado anterior antes de injetar o próximo. A troca ocorre
    // somente quando o estado muda; reiniciar a mesma classe a 60 FPS faria a
    // animação permanecer congelada no primeiro frame.
    playerSpriteNode.classList.remove(
      'action-idle', 'action-walk', 'action-attack', 'action-jump', 'action-hit',
      'animation-idle', 'animation-walk', 'animation-attack', 'animation-jump', 'animation-hit',
      'anim-idle', 'anim-walk', 'facing-left', 'facing-right', 'hit-flash', 'land-squash'
    );
    playerSpriteNode.classList.add(
      `action-${visualAction}`,
      `animation-${visualAction}`,
      `facing-${player.facing}`
    );
    if (locomotionClass) playerSpriteNode.classList.add(locomotionClass);
    if (hit) playerSpriteNode.classList.add('hit-flash');
    if (landed) playerSpriteNode.classList.add('land-squash');
    playerSpriteNode.style.setProperty('--facing-scale', player.facing === 'left' ? '-1' : '1');
    lastPlayerVisualSignature = signature;
  }
}

function syncMapProps(room, actors, tile) {
  actors.querySelectorAll('.map-prop').forEach((node) => node.remove());
  const props = room.map.props || [];
  for (const mapProp of props) {
    const prop = document.createElement('div');
    prop.className = `map-prop prop-${mapProp.kind}`;
    prop.style.left = `${mapProp.x * tile}px`;
    prop.style.top = `${mapProp.y * tile}px`;
    // O +1 resolve empate de base em favor do objeto, gerando a passagem
    // por trás da pilastra quando o herói está imediatamente acima dela.
    prop.style.zIndex = String(Math.floor(mapProp.y * tile + tile) + (mapProp.solid ? 1 : 0));
    actors.appendChild(prop);
  }
}

// Desenha a malha apenas na entrada de uma sala (ou se sua grade mudar).
// Não recriar 150 nós a cada frame deixa a movimentação e as animações mais
// estáveis, mantendo a mesma matriz usada pela colisão em game.js.
function drawMap(room, terrain, tile) {
  const grid = room.map.grid || Array.from(
    { length: room.map.h },
    (_, row) => room.map.tiles.slice(row * room.map.w, (row + 1) * room.map.w)
  );
  const signature = `${room.id}:${grid.map((row) => row.join('')).join('|')}`;
  if (signature === renderedMapSignature) return;

  clear(terrain);
  for (let row = 0; row < grid.length; row++) {
    for (let col = 0; col < grid[row].length; col++) {
      const tileId = grid[row][col];
      const portalHere = (room.map.portals || []).find((portal) => portal.x === col && portal.y === row);
      const node = document.createElement('div');
      node.className = `tile ${tileId === 1 ? 'tile-parede' : 'tile-chao'}`;
      node.style.left = `${col * tile}px`;
      node.style.top = `${row * tile}px`;
      if (portalHere) node.classList.add('tile-portal');
      terrain.appendChild(node);
    }
  }
  renderedMapSignature = signature;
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
  const actors = el('layer-actors');
  const effects = el('layer-effects');
  const screen = el('screen');


  const TILE = tileSizePx();

  // O mapa inteiro cabe no vertical slice. A câmera fixa deixa a topografia
  // legível e evita que o cenário pareça uma grade deslizante.
  world.style.transform = 'translate(0, 0)';
  world.dataset.room = room.id;

  // render terrain (recria por sala)
  // Para MVP: recriar sempre (ainda simples). Depois dá pra otimizar por memoização.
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

  drawMap(room, terrain, TILE);

  // Entidades (player/eco/enemy) como div próprias
  function pxTile(x, y) {
    return { left: `${x * TILE}px`, top: `${y * TILE}px` };
  }

  syncMapProps(room, actors, TILE);
  syncPlayerSprite(state.player, actors, TILE);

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

