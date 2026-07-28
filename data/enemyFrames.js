const frames = (action, count) => Array.from(
  { length: count },
  (_, index) => `./assets/sprites/minotaur/${action}/${action}_${index + 1}.png`,
);

const MINOTAUR = Object.freeze({
  idle: { frames: frames('idle', 16), duration: 1500 },
  walk: { frames: frames('walk', 12), duration: 820 },
  attack: { frames: frames('atk_1', 16), duration: 900 },
});

// A preparação ocupa mais da metade do ataque: os quadros 1–9 seguram o peso
// do machado, e a investida só começa no quadro 10. Isso casa a leitura visual
// com a janela de dano da IA.
export function enemyFrameFor(enemy, time) {
  if (enemy.type !== 'minotaur') return './assets/sprites/echo-guardian.png';
  const animationName = enemy.attack ? 'attack' : enemy.action === 'walk' ? 'walk' : 'idle';
  const animation = MINOTAUR[animationName];
  const startedAt = enemy.attack?.startedAt ?? enemy.actionStartedAt ?? time;
  const elapsed = Math.max(0, time - startedAt);
  const progress = animationName === 'attack'
    ? Math.min(0.999, elapsed / animation.duration)
    : (elapsed % animation.duration) / animation.duration;
  const index = Math.min(animation.frames.length - 1, Math.floor(progress * animation.frames.length));
  return animation.frames[index];
}
