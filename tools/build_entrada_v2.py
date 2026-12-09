#!/usr/bin/env python3
"""Deriva os assets da nova Entrada (cenário refeito do zero, pixel art)
a partir da pintura v2 aprovada pelo Murilo.

Entrada:
  ~/workspace/echoes-cenario-novo/entrada/media-generation-entrada-pixel-v2-0-6a2bc5d6-9a72-4d93-a863-fc77172d8580.png
  (2048x1152, RGB)

Saídas (em assets/backgrounds/):
  chamber-awakening-faceless-v2-source.png  — fonte 2048 preservada
  chamber-awakening-faceless-framed-640.png — fundo 640x360, 64 cores, sem dither
  entrada-far-ruins-v2.png                  — camada longe (0.25), 768x416, tom lua
  entrada-mid-ruins-v2.png                  — camada perto (0.55), 768x360, silhueta

Paleta: derivada da própria pintura (já na família da Bíblia — cinzas,
bronze, mármore branco, ouro velho, um violeta profundo como acento).
Disciplina de referência: Lospec "Bastille-8" / "smoky 09" / "Gray Weather"
(paletas contidas, frias e dessaturadas). Legibilidade por VALOR antes de
cor; clusters limpos, sem dither (o ruído de Floyd-Steinberg é o "sujo"
que estamos eliminando).

Geometria do enquadramento (fundo 640x360, escala 1.0, centro (850, 166)):
  - piso pintado (linha ~312 da imagem 640, onde coroa e pedestal apoiam)
    cai em mundo y ~298 (piso real)
  - porta dourada pintada (img x 403..487) cai em mundo x 933..1017,
    e a GardensExit foi movida para (975, 220) para coincidir com ela
  - estátua (img x ~94) cai em mundo x ~624, visível no spawn
  - o fundo cobre mundo x 530..1170; à esquerda dele (0..530) o que se vê
    são as camadas de parallax — por isso elas são faixas LARGAS (1536 px),
    sem repetição, derivadas da mesma pintura (sem simetria espelhada)
"""

import shutil
from pathlib import Path

from PIL import Image, ImageEnhance

SRC = Path(
    "/home/hatch/workspace/echoes-cenario-novo/entrada/"
    "media-generation-entrada-pixel-v2-0-6a2bc5d6-9a72-4d93-a863-fc77172d8580.png"
)
OUT = Path("assets/backgrounds")
MOON_RGB = (24, 37, 59)  # tom médio de jardins-mortos-moon.png (céu compartilhado)


def tone_toward_moon(img: Image.Image, blend: float, bright: float) -> Image.Image:
    """Puxa as cores em direção ao tom do céu compartilhado e escurece."""
    solid = Image.new("RGB", img.size, MOON_RGB)
    toned = Image.blend(img, solid, blend)
    toned = ImageEnhance.Color(toned).enhance(0.7)
    toned = ImageEnhance.Brightness(toned).enhance(bright)
    return toned


def main() -> None:
    v2 = Image.open(SRC).convert("RGB")
    assert v2.size == (2048, 1152), v2.size
    OUT.mkdir(parents=True, exist_ok=True)

    # 1. Fonte preservada.
    shutil.copy(SRC, OUT / "chamber-awakening-faceless-v2-source.png")

    # 2. Fundo 640x360: redução LANCZOS + quantização adaptativa, 64 cores,
    # sem dither (clusters limpos).
    bg = v2.resize((640, 360), Image.LANCZOS)
    bg_q = bg.quantize(colors=64, method=Image.MEDIANCUT, dither=Image.NONE)
    bg_rgb = bg_q.convert("RGB")
    bg_rgb.save(OUT / "chamber-awakening-faceless-framed-640.png")
    print("fundo: cores únicas =", len(bg_rgb.getcolors(100000)))

    # 3. Camada longe: faixa larga do topo da pintura (arquitetura superior
    # distante, sem a cabeça da estátua) — 1536x416, puxada para o tom da lua.
    # Larga para cobrir o deslocamento da câmera sem repetir (sem costura,
    # sem simetria espelhada).
    far_crop = v2.crop((500, 0, 1750, 400)).resize((1536, 416), Image.LANCZOS)
    far = tone_toward_moon(far_crop, blend=0.45, bright=0.85)
    far.save(OUT / "entrada-far-ruins-v2.png")

    # 4. Camada perto: colunas/arcos do meio da pintura como silhueta escura,
    # também larga e sem repetição.
    mid_crop = v2.crop((400, 300, 1600, 864)).resize((1536, 360), Image.LANCZOS)
    mid = ImageEnhance.Color(mid_crop).enhance(0.35)
    mid = ImageEnhance.Brightness(mid).enhance(0.32)
    mid.save(OUT / "entrada-mid-ruins-v2.png")

    for name in (
        "chamber-awakening-faceless-v2-source.png",
        "chamber-awakening-faceless-framed-640.png",
        "entrada-far-ruins-v2.png",
        "entrada-mid-ruins-v2.png",
    ):
        p = OUT / name
        print(name, Image.open(p).size, p.stat().st_size, "bytes")


if __name__ == "__main__":
    main()
