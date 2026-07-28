const frames = (action, count) => Array.from(
  { length: count },
  (_, index) => `./assets/sprites/minotaur/${action}/${action}_${index + 1}.png`,
);

const MINOTAUR = Object.freeze({
  idle: { frames: frames('idle', 16), duration: 1500 },
  walk: { frames: frames('walk', 12), duration: 820 },
  attack: { frames: frames('atk_1', 16), duration: 900 },
});

const hopliteFrames = (action, count) => Array.from(
  { length: count },
  (_, index) => `./assets/sprites/hoplite/${action}/${String(index).padStart(2, '0')}.png`,
);

// O Hoplita foi gerado e revisado como um conjunto lateral único. A ação de
// ataque mantém antecipação, extensão da lança e retorno à guarda; `hurt`
// entra somente na janela de invulnerabilidade, para não disputar com golpe.
const HOPLITE = Object.freeze({
  idle: { frames: hopliteFrames('idle', 1), duration: 1100 },
  walk: { frames: hopliteFrames('walk', 9), duration: 780 },
  attack: { frames: hopliteFrames('attack', 9), duration: 690 },
  hurt: { frames: hopliteFrames('hurt', 5), duration: 150 },
  death: { frames: hopliteFrames('death', 9), duration: 760 },
});

const sentinelFrames = (action, count) => Array.from(
  { length: count },
  (_, index) => `./assets/sprites/sentinel/${action}/${String(index).padStart(2, '0')}.png`,
);

const SENTINEL = Object.freeze({
  idle: { frames: sentinelFrames('idle', 1), duration: 1200 },
  walk: { frames: sentinelFrames('walk', 9), duration: 860 },
  attack: { frames: sentinelFrames('attack', 9), duration: 690 },
});

// A preparação ocupa mais da metade do ataque: os quadros 1–9 seguram o peso
// do machado, e a investida só começa no quadro 10. Isso casa a leitura visual
// com a janela de dano da IA.
export function enemyFrameFor(enemy, time) {
  if (enemy.type === 'sentinel') {
    const animationName = enemy.attack ? 'attack' : enemy.action === 'walk' ? 'walk' : 'idle';
    const animation = SENTINEL[animationName];
    const startedAt = enemy.attack?.startedAt ?? enemy.actionStartedAt ?? time;
    const elapsed = Math.max(0, time - startedAt);
    const progress = animationName === 'attack'
      ? Math.min(0.999, elapsed / animation.duration)
      : (elapsed % animation.duration) / animation.duration;
    return animation.frames[Math.min(animation.frames.length - 1, Math.floor(progress * animation.frames.length))];
  }
  if (enemy.type === 'hoplite') {
    const animationName = enemy.dying ? 'death' : enemy.attack ? 'attack' : enemy.action === 'walk' ? 'walk' : enemy.action === 'hurt' ? 'hurt' : 'idle';
    const animation = HOPLITE[animationName];
    const startedAt = enemy.dying?.startedAt ?? enemy.attack?.startedAt ?? enemy.actionStartedAt ?? time;
    const elapsed = Math.max(0, time - startedAt);
    const progress = animationName === 'attack'
      ? Math.min(0.999, elapsed / animation.duration)
      : (elapsed % animation.duration) / animation.duration;
    return animation.frames[Math.min(animation.frames.length - 1, Math.floor(progress * animation.frames.length))];
  }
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
