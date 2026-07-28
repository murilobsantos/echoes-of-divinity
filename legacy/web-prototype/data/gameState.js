export function createInitialGameState() {
  return {
    phase: 'intro', roomId: 'despertar',
    player: {
      x: 152, y: 420, w: 48, h: 88, spriteOffsetY: 8, vx: 0, vy: 0,
      speed: 280, jumpForce: 680, gravity: 1850, isGrounded: false,
      isMoving: false, facing: 'right', action: 'idle', actionUntil: 0, actionStartedAt: 0, actionDuration: 0,
      attack: null, attackInputStarted: 0, charging: false, chargeEffectPlayed: false,
      comboWindowUntil: 0, lastCombo: 0, attackDrift: 0, attackDriftUntil: 0,
      hp: 30, maxHp: 30, energy: 20, maxEnergy: 20,
      abilities: new Set(), divineMarks: new Set(), cooldown: {}, affinity: { order: 0, memory: 0, freedom: 0 }
    },
    input: { left: false, right: false, jump: false, jumpPressed: false },
    world: {
      absorbed: new Set(), defeatedEnemies: new Set(), enemies: new Map(), seenDialogues: new Set(), revealed: new Set(), bossAwake: false,
      tutorial: { moved: false, jumped: false, attacked: false, choseEcho: false },
    },
    choice: null,
    dialogue: null,
    prompt: null,
    effects: [], cameraX: 0, hitStopUntil: 0, cameraShakeUntil: 0, bossIntro: null,
  };
}
