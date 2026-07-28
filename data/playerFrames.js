const framePaths = (action, count) => Array.from(
  { length: count },
  (_, index) => `./assets/sprites/ritual/${action}/${index}.png`,
);
const attackFrames = [0, 0, 1, 2, 3, 4, 5, 7, 8, 9].map(
  (index) => `./assets/sprites/ritual/attack/${index}.png`,
);
// Frames individuais do PixelLab. O motor continua independente de formato de
// spritesheet: novas animações podem ser adicionadas sem recalcular offsets X/Y.
export const PLAYER_ANIMATIONS = Object.freeze({
  idle: { frames: framePaths('idle', 4), duration: 1200, loop: true },
  walk: { frames: framePaths('walk', 8), duration: 680, loop: true },
  // O quadro 6 continha uma segunda lâmina/rastro embutido no próprio PNG.
  // O corte agora é comunicado pelo VFX isolado, preservando uma arma só.
  attack: { frames: attackFrames, duration: 620, loop: false },
  dash: { frames: framePaths('dash', 6), duration: 180, loop: false },
  hit: { frames: framePaths('hit', 6), duration: 180, loop: false },
});

export function playerFrameFor(player, time) {
  const animationName = ['attack', 'airAttack', 'chargedAttack'].includes(player.action)
    ? 'attack'
    : ['walk', 'dash', 'hit'].includes(player.action) ? player.action : 'idle';
  // Ecos e Marcas nunca trocam estes frames: a mesma silhueta deve permanecer
  // legível enquanto as camadas rituais evoluem sobre ela.
  const animation = PLAYER_ANIMATIONS[animationName];
  const duration = animation.loop ? animation.duration : (player.actionDuration || animation.duration);
  const elapsed = animation.loop ? time : Math.max(0, time - (player.actionStartedAt || time));
  const progress = animation.loop
    ? (elapsed % duration) / duration
    : Math.min(0.999, elapsed / duration);
  const frame = Math.min(animation.frames.length - 1, Math.floor(progress * animation.frames.length));
  return animation.frames[frame];
}
