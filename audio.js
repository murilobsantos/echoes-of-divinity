// Camada de áudio pequena e deliberadamente desacoplada da simulação.
// O navegador só libera som depois de um gesto; portanto nenhuma chamada a
// play() acontece até a primeira tecla do jogador.
const tracks = {
  ambient: new Audio('./assets/audio/ambient-temple.ogg'),
  confrontation: new Audio('./assets/audio/boss-confrontation.ogg'),
};

for (const track of Object.values(tracks)) {
  track.loop = true;
  track.preload = 'auto';
}
tracks.ambient.volume = 0.32;
tracks.confrontation.volume = 0.28;

let unlocked = false;
let desiredMood = 'ambient';

function activeTrack() {
  return tracks[desiredMood];
}

function applyMood() {
  if (!unlocked) return;
  const wanted = activeTrack();
  for (const track of Object.values(tracks)) {
    if (track === wanted) continue;
    if (!track.paused) {
      track.pause();
      track.currentTime = 0;
    }
  }
  if (wanted.paused) wanted.play().catch(() => {});
}

export function initAudio() {
  const unlock = () => {
    unlocked = true;
    applyMood();
  };
  document.addEventListener('keydown', unlock, { once: true });
  document.addEventListener('pointerdown', unlock, { once: true });
}

export function setMusicMood(mood) {
  if (!tracks[mood] || mood === desiredMood) return;
  desiredMood = mood;
  applyMood();
}

// Instâncias curtas evitam cortar o feedback quando dois impactos acontecem
// muito próximos. O volume baixo evita competir com a trilha ambiente.
export function playSfx(name, volume = 0.22) {
  if (!unlocked || name !== 'impact') return;
  const sfx = new Audio('./assets/audio/echo-impact.ogg');
  sfx.volume = volume;
  sfx.play().catch(() => {});
}
