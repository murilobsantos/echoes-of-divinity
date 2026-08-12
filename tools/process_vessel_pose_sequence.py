#!/usr/bin/env python3
"""Trata poses Retro Diffusion individuais como uma sequência coerente.

Todos os quadros recebem a MESMA escala calculada pela mediana da sequência.
Somente posição/baseline é alinhada por quadro. Assim corrigimos variação de
enquadramento sem transformar cada pose em um personagem de tamanho distinto.
"""

from __future__ import annotations

import argparse
import json
import statistics
from pathlib import Path

from PIL import Image

CANVAS = 128
BASELINE = 122
TARGET_MEDIAN_HEIGHT = 87
KEY = (0, 255, 0)


def remove_chroma(image: Image.Image) -> Image.Image:
    output = image.convert("RGBA")
    pixels = output.load()
    for y in range(output.height):
        for x in range(output.width):
            red, green, blue, alpha = pixels[x, y]
            distance = abs(red - KEY[0]) + abs(green - KEY[1]) + abs(blue - KEY[2])
            if distance <= 72 or (green > red * 1.7 and green > blue * 1.7 and green > 130):
                pixels[x, y] = (red, green, blue, 0)
            elif alpha:
                pixels[x, y] = (red, min(green, max(red, blue) + 16), blue, 255)
    return output


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("pattern", help="glob dos PNGs, em ordem lexical")
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    paths = sorted(Path().glob(args.pattern))
    if not paths:
        raise SystemExit("nenhum quadro encontrado")
    cleaned = [remove_chroma(Image.open(path)) for path in paths]
    bounds = [image.getbbox() for image in cleaned]
    if any(bound is None for bound in bounds):
        raise SystemExit("sequência contém quadro vazio")
    heights = [bound[3] - bound[1] for bound in bounds if bound is not None]
    common_scale = TARGET_MEDIAN_HEIGHT / statistics.median(heights)
    args.output.mkdir(parents=True, exist_ok=True)
    report = []
    for index, (path, image, bound) in enumerate(zip(paths, cleaned, bounds)):
        assert bound is not None
        subject = image.crop(bound)
        subject = subject.resize(
            (
                max(1, round(subject.width * common_scale)),
                max(1, round(subject.height * common_scale)),
            ),
            Image.Resampling.NEAREST,
        )
        if subject.width > 122 or subject.height > 118:
            raise SystemExit(
                f"quadro {index} excede o canvas com a escala comum: {subject.size}"
            )
        canvas = Image.new("RGBA", (CANVAS, CANVAS), (0, 0, 0, 0))
        x = round((CANVAS - subject.width) * 0.5)
        y = BASELINE - subject.height
        canvas.alpha_composite(subject, (x, y))
        canvas.save(args.output / f"{index}.png")
        final_bounds = canvas.getbbox()
        report.append(
            {
                "frame": index,
                "source": str(path),
                "source_bounds": list(bound),
                "final_bounds": list(final_bounds) if final_bounds else None,
            }
        )
    audit = {
        "common_scale": common_scale,
        "source_heights": heights,
        "target_median_height": TARGET_MEDIAN_HEIGHT,
        "frames": report,
    }
    (args.output / "audit.json").write_text(
        json.dumps(audit, ensure_ascii=False, indent=2), encoding="utf-8"
    )
    print(json.dumps(audit, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
