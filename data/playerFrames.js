const framePaths = (action, count) => Array.from(
  { length: count },
  (_, index) => `./assets/sprites/ritual/${action}/${index}.png`,
);
const orderFramePaths = (action, count) => Array.from(
  { length: count },
  (_, index) => `./assets/sprites/ritual/order/${action}/${index}.png`,
);

// Frames individuais do PixelLab. O motor continua independente de formato de
// spritesheet: novas animações podem ser adicionadas sem recalcular offsets X/Y.
export const PLAYER_ANIMATIONS = Object.freeze({
  idle: { frames: framePaths('idle', 4), duration: 1200, loop: true },
  walk: { frames: framePaths('walk', 8), duration: 680, loop: true },
  attack: { frames: framePaths('attack', 10), duration: 620, loop: false },
  dash: { frames: framePaths('dash', 6), duration: 180, loop: false },
  hit: { frames: framePaths('hit', 6), duration: 180, loop: false },
});

const ORDER_ANIMATIONS = Object.freeze({
  idle: { frames: orderFramePaths('idle', 4), duration: 1200, loop: true },
  walk: { frames: orderFramePaths('walk', 8), duration: 680, loop: true },
});

function dominantAffinity(affinity = {}) {
  return Object.entries(affinity).reduce(
    (best, entry) => entry[1] > best[1] ? entry : best,
    ['none', 0],
  );
}

export function playerFrameFor(player, time) {
  const animationName = ['attack', 'airAttack', 'chargedAttack'].includes(player.action)
    ? 'attack'
    : ['walk', 'dash', 'hit'].includes(player.action) ? player.action : 'idle';
  // A variante Ordem aprovada ainda introduz uma segunda leitura de lâmina em
  // escala de jogo. Transformação não pode trocar a silhueta nem competir com
  // animações de ataque: por enquanto, Ecos alteram aura/filtro e habilidades.
  // Os frames da variante permanecem guardados para uma revisão manual futura.
  const animation = PLAYER_ANIMATIONS[animationName];
  const duration = animation.loop ? animation.duration : (player.actionDuration || animation.duration);
  const elapsed = animation.loop ? time : Math.max(0, time - (player.actionStartedAt || time));
  const progress = animation.loop
    ? (elapsed % duration) / duration
    : Math.min(0.999, elapsed / duration);
  const frame = Math.min(animation.frames.length - 1, Math.floor(progress * animation.frames.length));
  return animation.frames[frame];
}
