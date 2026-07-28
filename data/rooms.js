// Níveis laterais do vertical slice. Coordenadas e colisores usam pixels.
const FLOOR_Y = 576;
const LEVEL_WIDTH = 2560;

function level({ id, name, next, previous, eco, enemies = [], platforms = [], nextRequires = [], secrets = [] }) {
  return {
    id,
    name,
    width: LEVEL_WIDTH,
    height: 640,
    spawn: { x: 152, y: 420 },
    solids: [
      { x: 0, y: FLOOR_Y, w: LEVEL_WIDTH, h: 64, kind: 'ground' },
      { x: 0, y: 0, w: 64, h: 640, kind: 'wall' },
      { x: LEVEL_WIDTH - 64, y: 0, w: 64, h: 640, kind: 'wall' },
      ...platforms
    ],
    props: [
      { x: 490, y: 512, kind: 'torch' },
      { x: 1040, y: 512, kind: 'pillar' },
      { x: 1710, y: 512, kind: 'torch' }
    ],
    portal: next ? { x: 2350, y: 468, w: 54, h: 108, toRoom: next, requires: nextRequires } : null,
    returnPortal: previous ? { x: 105, y: 468, w: 54, h: 108, toRoom: previous, requires: [] } : null,
    ecos: eco ? [{ ...eco, y: eco.y ?? 430 }] : [],
    // Definições imutáveis; game.js cria o estado de runtime para cada spawn.
    enemies,
    secrets,
  };
}

export const ROOMS = {
  despertar: level({
    id: 'despertar', name: 'Câmara do Despertar', next: 'guerra',
    eco: { id: 'eco-inicial', x: 820, type: 'liberdade' },
    nextRequires: ['eco_escolhido'],
    platforms: [{ x: 640, y: 460, w: 256, h: 36, kind: 'platform' }, { x: 1320, y: 390, w: 320, h: 36, kind: 'platform' }]
  }),
  guerra: level({
    id: 'guerra', name: 'Passagem da Guerra', next: 'memoria', previous: 'despertar',
    eco: { id: 'eco-guerra', x: 1260, type: 'guerra' },
    nextRequires: ['sentinela_vencida'],
    enemies: [{ id: 'inimigo-mordaz', type: 'sentinel', x: 1530, y: 448, w: 86, h: 128, hp: 22, dmg: 4 }],
    platforms: [{ x: 600, y: 430, w: 190, h: 36, kind: 'platform' }, { x: 1040, y: 356, w: 240, h: 36, kind: 'platform' }]
  }),
  memoria: level({
    id: 'memoria', name: 'Arquivo da Memória', next: 'liberdade', previous: 'guerra',
    eco: { id: 'eco-memoria', x: 1430, type: 'memoria' },
    enemies: [{ id: 'hoplita-corrompido', type: 'hoplite', x: 1770, y: 456, w: 86, h: 120, hp: 28, dmg: 5 }],
    platforms: [{ x: 480, y: 450, w: 224, h: 36, kind: 'platform' }, { x: 920, y: 375, w: 224, h: 36, kind: 'platform' }, { x: 1420, y: 300, w: 224, h: 36, kind: 'platform' }],
    secrets: [{ id: 'memoria-selo', x: 1780, y: 448, kind: 'memory-sigil' }]
  }),
  liberdade: level({
    id: 'liberdade', name: 'Limiar da Liberdade', next: 'sanctum', previous: 'memoria',
    platforms: [{ x: 600, y: 446, w: 190, h: 36, kind: 'platform' }, { x: 1120, y: 370, w: 250, h: 36, kind: 'platform' }, { x: 1680, y: 430, w: 190, h: 36, kind: 'platform' }]
  }),
  sanctum: level({
    id: 'sanctum', name: 'Santuário Final', previous: 'liberdade',
    enemies: [{ id: 'ultimo-arauto', type: 'minotaur', boss: true, x: 1710, y: 424, w: 150, h: 160, hp: 88, dmg: 7 }],
    platforms: [{ x: 780, y: 420, w: 320, h: 36, kind: 'platform' }, { x: 1370, y: 350, w: 280, h: 36, kind: 'platform' }]
  })
};
