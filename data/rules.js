// Regras puras do núcleo. Mantê-las sem DOM permite testar o jogo sem navegador.
export const clamp = (value, min, max) => Math.max(min, Math.min(max, value));

export function overlaps(a, b) {
  return a.x < b.x + b.w && a.x + a.w > b.x && a.y < b.y + b.h && a.y + a.h > b.y;
}

export function meterPercent(current, maximum) {
  if (!maximum) return 0;
  return clamp(Math.round((current / maximum) * 100), 0, 100);
}

export function advanceTypewriter(dialogue, elapsedMs, characterInterval = 20) {
  if (!dialogue || dialogue.complete || elapsedMs < characterInterval) return dialogue;
  const amount = Math.floor(elapsedMs / characterInterval);
  const index = Math.min(dialogue.text.length, dialogue.index + amount);
  return { ...dialogue, index, visibleText: dialogue.text.slice(0, index), complete: index >= dialogue.text.length };
}

export function cooldownPercent(now, endsAt, duration) {
  if (!endsAt || now >= endsAt) return 0;
  return clamp(Math.ceil(((endsAt - now) / duration) * 100), 0, 100);
}
