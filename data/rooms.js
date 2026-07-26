// Dados do MVP (5 salas) para Echoes of Divinity
// Nota: este arquivo separa dados do loop principal para facilitar iteração.

export const ROOMS = {
  despertar: {
    id: 'despertar',
    name: 'Câmara do Despertar',
    lore: 'Você desperta entre colunas quebradas. O brilho que carrega não conhece ainda seu propósito.',
    map: {
      w: 15,
      h: 10,
      // 0 = livre, 1 = parede
      // corredores simples: bordas fechadas + caminhos internos
      tiles: [
        1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,
        1,0,0,0,0,0,0,0,0,0,0,0,0,0,1,
        1,0,1,1,1,0,1,1,1,0,1,1,1,0,1,
        1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,
        1,0,1,0,1,0,0,0,1,0,1,0,0,0,1,
        1,0,1,0,1,1,1,0,1,0,1,1,1,0,1,
        1,0,0,0,0,0,1,0,0,0,0,0,1,0,1,
        1,1,1,1,1,0,1,1,1,1,1,0,1,0,1,
        1,0,0,0,1,0,0,0,0,0,1,0,0,0,1,
        1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
      ],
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
      w: 15,
      h: 10,
      tiles: [
        1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,
        1,0,0,0,0,0,0,1,1,1,0,0,0,0,1,
        1,0,1,1,1,0,0,1,0,1,0,1,1,0,1,
        1,0,1,0,1,0,1,0,0,1,0,1,0,0,1,
        1,0,1,0,1,0,1,0,1,1,0,1,0,1,1,
        1,0,0,0,1,0,0,0,1,0,0,1,0,0,1,
        1,1,1,0,1,1,1,0,1,0,1,1,1,0,1,
        1,0,0,0,1,0,0,0,1,0,0,0,1,0,1,
        1,0,1,1,1,0,1,1,1,1,1,0,1,0,1,
        1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
      ],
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
      w: 15,
      h: 10,
      tiles: [
        1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,
        1,0,0,0,0,1,0,0,0,1,0,0,0,0,1,
        1,0,1,1,0,1,0,1,0,1,0,1,1,0,1,
        1,0,1,0,0,0,0,1,0,0,0,0,1,0,1,
        1,0,1,0,1,1,0,1,1,1,1,0,1,0,1,
        1,0,0,0,0,1,0,0,0,0,1,0,0,0,1,
        1,1,1,1,0,1,1,1,1,0,1,1,1,1,1,
        1,0,0,0,0,0,0,0,1,0,0,0,0,0,1,
        1,0,1,1,1,1,1,0,1,1,1,1,1,0,1,
        1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
      ],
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
      w: 15,
      h: 10,
      tiles: [
        1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,
        1,0,0,0,1,0,0,0,0,0,1,0,0,0,1,
        1,0,1,0,1,0,1,1,1,0,1,0,1,0,1,
        1,0,1,0,0,0,0,0,1,0,0,0,1,0,1,
        1,0,1,1,1,1,1,0,1,1,1,0,1,0,1,
        1,0,0,0,0,0,1,0,0,0,1,0,0,0,1,
        1,1,1,1,1,0,1,1,1,0,1,1,1,1,1,
        1,0,0,0,1,0,0,0,1,0,0,0,0,0,1,
        1,0,1,1,1,1,1,0,1,1,1,1,1,1,1,
        1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
      ],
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
      w: 15,
      h: 10,
      tiles: [
        1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,
        1,0,0,0,0,0,0,0,0,0,0,0,0,0,1,
        1,0,1,1,1,1,1,0,1,1,1,1,1,0,1,
        1,0,1,0,0,0,1,0,1,0,0,0,1,0,1,
        1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,
        1,0,1,0,1,0,0,0,0,0,1,0,1,0,1,
        1,0,1,1,1,1,1,0,1,1,1,1,1,0,1,
        1,0,0,0,0,0,0,0,0,0,0,0,0,0,1,
        1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,
        1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
      ],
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

