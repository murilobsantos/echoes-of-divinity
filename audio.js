// Camada de áudio pequena e deliberadamente desacoplada da simulação.
// O navegador só libera som depois de um gesto; portanto nenhuma chamada a
// play() acontece até a primeira tecla do jogador.
const createAudio = (source) => (typeof Audio === 'undefined' ? null : new Audio(source));
const tracks = {
  ambient: createAudio('./assets/audio/ambient-temple.ogg'),
  confrontation: createAudio('./assets/audio/boss-confrontation.ogg'),
};
const sfxSources = Object.freeze({
  impact: './assets/audio/echo-impact.ogg',
  swing: './assets/audio/SwordSwoosh.wav',
  hurt: './assets/audio/hit_player.wav',
  absorb: './assets/audio/item_pickup.wav',
  discovery: './assets/audio/dungeon_discovery.wav',
  locked: './assets/audio/locked_door.wav',
});

for (const track of Object.values(tracks)) {
  if (!track) continue;
  track.loop = true;
  track.preload = 'auto';
}
if (tracks.ambient) tracks.ambient.volume = 0.32;
if (tracks.confrontation) tracks.confrontation.volume = 0.28;

let unlocked = false;
let desiredMood = 'ambient';

function activeTrack() {
  return tracks[desiredMood] || null;
}

function applyMood() {
  if (!unlocked) return;
  const wanted = activeTrack();
  for (const track of Object.values(tracks)) {
    if (!track) continue;
    if (track === wanted) continue;
    if (!track.paused) {
      track.pause();
      track.currentTime = 0;
    }
  }
  if (!wanted) return;
  if (wanted.paused) wanted.play().catch(() => {});
}

export function initAudio() {
  if (typeof document === 'undefined') return;
  const unlock = () => {
    unlocked = true;
    applyMood();
  };
  document.addEventListener('keydown', unlock, { once: true });
  document.addEventListener('pointerdown', unlock, { once: true });
}

export function setMusicMood(mood) {
  if (mood !== 'silence' && !tracks[mood]) return;
  if (mood === desiredMood) return;
  desiredMood = mood;
  applyMood();
}

// Instâncias curtas evitam cortar o feedback quando dois impactos acontecem
// muito próximos. O volume baixo evita competir com a trilha ambiente.
export function playSfx(name, volume = 0.22) {
  if (!unlocked || !sfxSources[name] || typeof Audio === 'undefined') return;
  const sfx = createAudio(sfxSources[name]);
  sfx.volume = volume;
  sfx.play().catch(() => {});
}
