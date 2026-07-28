import { ROOMS } from './rooms.js';

export const GAME_DATA = {
  rooms: ROOMS,
  // Afinidades usadas para o HUD e para o cálculo de bônus/ganhos.
  affinities: {
    ordem: { key: 'order', label: 'Ordem' },
    memoria: { key: 'memory', label: 'Memória' },
    liberdade: { key: 'freedom', label: 'Liberdade' }
  },

  abilities: {
    investida: {
      id: 'investida',
      name: 'Investida',
      costEnergy: 6,
      cooldownMs: 900,
      // efeito em combate: dano e pequena “pressão”/encerramento (simplificado)
      effect: { type: 'meleeBurst', damage: 9, knockback: true }
    },
    revelar_segredos: {
      id: 'revelar_segredos',
      name: 'Revelar Segredos',
      costEnergy: 4,
      cooldownMs: 700,
      effect: { type: 'reveal', unlock: { highlight: 'portals' } }
    },
    teleporte_curto: {
      id: 'teleporte_curto',
      name: 'Teleporte Curto',
      costEnergy: 7,
      cooldownMs: 1200,
      effect: { type: 'blink', maxTileDistance: 4 }
    },

    // R — Ruptura: alto risco/alto impacto, introduz o “glitch” na fantasia.
    ruptura: {
      id: 'ruptura',
      name: 'Ruptura',
      costEnergy: 10,
      cooldownMs: 1600,
      // efeito: drena eco “do mundo” pra curar OU quebra o estado por caos controlado.
      effect: {
        type: 'rupture',
        heal: 9,
        // chance de “quebra de realidade” (controle caótico): posição aleatória + dano pequeno no self.
        chaosChance: 0.35,
        selfDamage: 4,
        // distância segura pra teleporte caos (nunca atravessa paredes)
        chaosMaxTileDistance: 3
      }
    }
  }
};


