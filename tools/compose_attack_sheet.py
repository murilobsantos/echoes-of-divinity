from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / 'artifacts' / 'retro-diffusion'
OUTPUT = ROOT / 'assets' / 'sprites' / 'ritual-attack-10.png'

names = [
    'ritual-attack-prepare-pose-20260727T022809Z-1.png',
    'ritual-attack-impact-pose-20260727T022822Z-1.png',
    'ritual-attack-recover-pose-20260727T022834Z-1.png',
]
poses = [Image.open(SOURCE / name).convert('RGBA') for name in names]
sheet = Image.new('RGBA', (640, 64))
for index, pose_index in enumerate([0, 0, 0, 1, 1, 1, 2, 2, 2, 2]):
    sheet.alpha_composite(poses[pose_index], (index * 64, 0))
sheet.save(OUTPUT)
print(OUTPUT)
