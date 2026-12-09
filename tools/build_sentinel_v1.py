#!/usr/bin/env python3
"""Sentinela de Mármore v1: recorta a figura do sprite aprovado no Voidless,
reduz para a escala do jogo e quantiza para a paleta contida.

Fonte (aprovada pelo Murilo, 2026-12-09):
  ~/workspace/echoes-cenario-novo/sentinela/sentinela-marmore-v1.png
  768x768 RGBA, figura em perfil no bbox x 308..447, y 60..707 (140x648).

Geometria (contrato com o teste de grounding):
  O nó Sprite2D da cena fica em (0, -18) com escala 0.9, e os pés da figura
  precisam cair em y=0 (origem física). O pé em textura precisa estar na
  linha r = H/2 + 18/0.9 = H/2 + 20. Com a figura no topo da textura
  (linhas 0..F), H = 2F - 40. Para F = 111 (100 px em jogo, entre o Vaso
  ~63 px e o Arauto ~115 px): textura 24x182, 71 px transparentes abaixo
  dos pés — igual ao padding da folha antiga (figura nas linhas 24..69
  de 100). A largura segue a proporção da figura (140/648).

Saídas:
  assets/sprites/marble_sentinel/sentinel_marble_v1_source.png (fonte 768)
  assets/sprites/marble_sentinel/sentinel_marble_v1.png (frame 24x182)
"""

import shutil
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
SRC = Path("/home/hatch/workspace/echoes-cenario-novo/sentinela/sentinela-marmore-v1.png")
OUT_DIR = ROOT / "assets" / "sprites" / "marble_sentinel"
BBOX = (308, 60, 448, 708)  # x0, y0, x1, y1 (exclusivo) da figura
FRAME_W, FRAME_H = 24, 182
FIGURE_H = 111
PALETTE_COLORS = 12

source = Image.open(SRC).convert("RGBA")
figure = source.crop(BBOX)
assert figure.size == (140, 648), figure.size

rgb = figure.convert("RGB").resize((FRAME_W, FIGURE_H), Image.LANCZOS)
alpha = figure.getchannel("A").resize((FRAME_W, FIGURE_H), Image.LANCZOS)
alpha = alpha.point(lambda v: 255 if v >= 128 else 0)
# Paleta protegida: a quantização adaptativa pura engolia os dois acentos
# (fissura azul e bronze), que são poucos pixels mas são a identidade da
# peça. Amostra os acentos na fonte e força os dois na paleta final.
src_rgba = source
blue_samples = []
rust_samples = []
for yy in range(figure.size[1]):
    for xx in range(figure.size[0]):
        r, g, b, a = figure.getpixel((xx, yy))
        if a < 128:
            continue
        if b - r > 25 and b - g > 10:
            blue_samples.append((r, g, b))
        if r - g > 30 and r - b > 50 and r > 100:
            rust_samples.append((r, g, b))
def _median(samples):
    ordered = sorted(samples)
    return ordered[len(ordered) // 2]
fissure_blue = _median(blue_samples)
rust_bronze = _median(rust_samples)
base_palette = [color for _count, color in sorted(
    rgb.quantize(colors=10, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)
    .convert("RGB").getcolors(maxcolors=100000), reverse=True
)]
palette_colors = (base_palette + [fissure_blue, rust_bronze])[:PALETTE_COLORS]
pal_image = Image.new("P", (PALETTE_COLORS, 1))
pal_image.putpalette([channel for color in palette_colors for channel in color] + [0] * (768 - 3 * len(palette_colors)))
quantized = rgb.quantize(colors=PALETTE_COLORS, palette=pal_image, dither=Image.Dither.NONE)
rgb_small = quantized.convert("RGB")
frame = Image.new("RGBA", (FRAME_W, FRAME_H), (0, 0, 0, 0))
small = Image.merge("RGBA", (*rgb_small.split(), alpha))
frame.paste(small, (0, 0))

OUT_DIR.mkdir(parents=True, exist_ok=True)
shutil.copyfile(SRC, OUT_DIR / "sentinel_marble_v1_source.png")
frame.save(OUT_DIR / "sentinel_marble_v1.png")

print("frame:", frame.size, "cores:", len(frame.convert("RGB").getcolors(maxcolors=100000)))
print("paleta:", sorted(frame.convert("RGB").getcolors(maxcolors=100000), reverse=True))
opaque = [p for p in frame.getdata() if p[3] > 0]
xs = [x for y in range(frame.size[1]) for x in range(frame.size[0]) if frame.getpixel((x, y))[3] > 0]
ys = [y for y in range(frame.size[1]) for x in range(frame.size[0]) if frame.getpixel((x, y))[3] > 0]
print("figura em textura: x", min(xs), "..", max(xs), " y", min(ys), "..", max(ys))
print("pe em jogo (y=0 se):", -18 + (max(ys) - FRAME_H / 2) * 0.9)
