export function createInitialGameState() {
  return {
    phase: 'intro', // intro | playing | dead | final
    currentRoom: 'despertar',
    // `roomId` é consumido pelo loop de jogo; `currentRoom` fica como fonte
    // compatível para o renderer e para futuras telas de mapa.
    roomId: 'despertar',

    player: {
      x: 7,
      y: 8,
      // Coordenadas contínuas em pixels. `x` e `y` permanecem como a célula
      // lógica derivada dos pés, usada por portais, ecos e combate.
      renderX: 7 * 64,
      renderY: 8 * 64,
      speed: 220,
      isMoving: false,
      hp: 30,
      energy: 20,
      maxHp: 30,
      maxEnergy: 20,

      alive: true,

      // Máquina de estados visual do spritesheet 5x12 (células de 64px).
      action: 'idle',
      facing: 'right',
      verticalDirection: 'none',
      isAttacking: false,
      attackTimer: 0,
      actionTimer: 0,
      hitFlashUntil: 0,
      landUntil: 0,

      // habilidades desbloqueadas
      abilities: new Set(),

      // afinidades (usadas no HUD/encerramento)
      affinity: { order: 0, memory: 0, freedom: 0 },

      // cooldowns (ms)
      cooldown: {
        investida: 0,
        revelar_segredos: 0,
        teleporte_curto: 0,
        ruptura: 0
      }
    },

    // persistência do mundo (por sala)
    world: {
      absorbed: new Set(),
      destroyed: new Set(),
      defeatedEnemies: new Set(),

      // usado por efeitos visuais no renderer
      glitchUntil: 0
    },

    effects: [],

    combat: {
      enemyId: null,
      enemyHp: 0,
      enemyAlive: false,
      lastAttackAt: 0,
      lastEnemyAttackAt: 0,
      enemyWindupUntil: 0
    },

    interaction: {
      focusedEcoId: null,
      focusedPortal: null,
      promptOpen: false
    },

    input: {
      up: false,
      down: false,
      left: false,
      right: false,
      action: false
    },

    // eventos/feedback que o renderer transforma em HUD/efeitos
    messages: []
  };
}

