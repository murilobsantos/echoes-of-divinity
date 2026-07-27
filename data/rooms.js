// Dados do MVP (5 salas) para Echoes of Divinity.
// 0 = chão, 1 = parede sólida, 2 = objeto de cenário.
// A grade bidimensional é a fonte de verdade do mapa: renderização e colisão
// leem a mesma matriz, sem depender de coordenadas visuais soltas.
const createArenaMap = (props = []) => {
  const w = 15;
  const h = 10;
  const grid = Array.from({ length: h }, () => Array(w).fill(0));
  const mapProps = [];
  for (let x = 0; x < w; x++) {
    grid[0][x] = 1;
    grid[h - 1][x] = 1;
  }
  for (let y = 0; y < h; y++) {
    grid[y][0] = 1;
    grid[y][w - 1] = 1;
  }
  for (const [x, y, explicitKind] of props) {
    const kind = explicitKind || ((x + y) % 2 ? 'torch' : 'pillar');
    grid[y][x] = 2;
    // Só a base da pilastra bloqueia passagem. Tochas iluminam, mas não
    // transformam corredores em paredes invisíveis.
    mapProps.push({ x, y, kind, solid: kind === 'pillar' });
  }
  return { w, h, grid, tiles: grid.flat(), props: mapProps };
};

export const ROOMS = {
  despertar: {
    id: 'despertar',
    name: 'Câmara do Despertar',
    lore: 'Você desperta entre colunas quebradas. O brilho que carrega não conhece ainda seu propósito.',
    map: {
      ...createArenaMap([[4, 3], [10, 3], [4, 6], [10, 6]]),
      // portas conectando para a próxima sala
      portals: [
        { x: 13, y: 1, toRoom: 'guerra', to: { x: 1, y: 8 }, requires: { abilities: [] } }
      ]
    },
    ecos: [
      {
        id: 'eco-inicial',
        x: 7, y: 5,
        type: 'liberdade',
        name: 'Eco da Liberdade',
        description: 'A energia recusa correntes. Você pode abrir um caminho onde antes havia paredes.',
        actions: {
          absorb: { affinity: 'liberdade', abilityUnlock: 'teleporte_curto' },
          destroy: { affinityDelta: { freedom: -1 } }
        }
      }
    ],
    enemy: null,
    finalGate: null
  },

  guerra: {
    id: 'guerra',
    name: 'Eco da Guerra',
    lore: 'Sombras ressoam como lâminas. O inimigo que guarda este eco parece estar esperando seu erro.',
    map: {
      ...createArenaMap([[5, 3], [9, 3], [5, 6], [9, 6]]),
      portals: [
        { x: 13, y: 8, toRoom: 'memoria', to: { x: 1, y: 1 }, requires: { abilities: [] } },
        { x: 1, y: 1, toRoom: 'despertar', to: { x: 13, y: 1 }, requires: { abilities: [] } }
      ]
    },
    ecos: [
      {
        id: 'eco-guerra',
        x: 3, y: 6,
        type: 'guerra',
        name: 'Eco da Guerra',
        description: 'Sua presença ganha peso. Ataques se tornam investidas inevitáveis.',
        actions: {
          absorb: { affinity: 'guerra', abilityUnlock: 'investida' },
          destroy: { affinityDelta: { order: -1 } }
        }
      }
    ],
    enemy: {
      id: 'inimigo-mordaz',
      x: 11, y: 3,
      name: 'Inimigo Mordaz',
      hp: 22,
      dmg: 4,
      windupMs: 650,
      cooldownMs: 1100
    },
    finalGate: null
  },

  memoria: {
    id: 'memoria',
    name: 'Eco da Memória',
    lore: 'O passado está preso em símbolos. Não é só lembrança — é chave.',
    map: {
      ...createArenaMap([[3, 4], [11, 4], [7, 6]]),
      portals: [
        { x: 13, y: 1, toRoom: 'liberdade', to: { x: 1, y: 8 }, requires: { abilities: [] } },
        { x: 1, y: 1, toRoom: 'guerra', to: { x: 13, y: 8 }, requires: { abilities: [] } }
      ]
    },
    ecos: [
      {
        id: 'eco-memoria',
        x: 7, y: 4,
        type: 'memoria',
        name: 'Eco da Memória',
        description: 'Você enxerga padrões escondidos e encontra caminhos ignorados.',
        actions: {
          absorb: { affinity: 'memoria', abilityUnlock: 'revelar_segredos' },
          destroy: { affinityDelta: { memory: -1 } }
        }
      }
    ],
    enemy: null,
    finalGate: null
  },

  liberdade: {
    id: 'liberdade',
    name: 'Eco da Liberdade',
    lore: 'A liberdade não é fuga; é escolha. E toda escolha muda o mapa.',
    map: {
      ...createArenaMap([[4, 3], [10, 3], [7, 5], [4, 7], [10, 7]]),
      portals: [
        { x: 13, y: 8, toRoom: 'sanctum', to: { x: 1, y: 1 }, requires: { abilities: ['teleporte_curto'] } },
        { x: 1, y: 8, toRoom: 'memoria', to: { x: 13, y: 1 }, requires: { abilities: [] } }
      ]
    },
    ecos: [],
    enemy: null,
    finalGate: {
      requiresAbilities: ['teleporte_curto']
    }
  },

  sanctum: {
    id: 'sanctum',
    name: 'Santuário Final',
    lore: 'O último eco observa. Seu corpo carrega ecos — sua alma carrega consequências.',
    map: {
      ...createArenaMap([[4, 3], [10, 3], [7, 5], [4, 7], [10, 7]]),
      portals: [
        { x: 13, y: 7, toRoom: 'liberdade', to: { x: 13, y: 8 }, requires: { abilities: [] } }
      ]
    },
    ecos: [],
    enemy: {
      id: 'guardiao-do-eco',
      x: 7, y: 4,
      name: 'Guardião do Eco',
      hp: 35,
      dmg: 5,
      windupMs: 800,
      cooldownMs: 1200
    },
    finalGate: null
  }
};

