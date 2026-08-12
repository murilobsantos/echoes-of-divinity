#!/usr/bin/env python3
"""Separa e audita folhas 4x2 de habilidades do Vaso.

O pipeline nunca redimensiona quadros individualmente. Esse tipo de
"normalização" fazia cada pose parecer um personagem de tamanho diferente.
A célula 128x128 é a unidade de câmera/pivô; resultados fora do contrato são
rejeitados e devem voltar à geração, não ser consertados silenciosamente.
"""

from __future__ import annotations

import argparse
import json
from pathlib import Path

from PIL import Image

CELL = 128
GRID = (3, 2)
SHEET_SIZE = (CELL * GRID[0], CELL * GRID[1])
KEY = (0, 255, 0)


def remove_chroma(cell: Image.Image) -> Image.Image:
    output = cell.convert("RGBA")
    pixels = output.load()
    for y in range(output.height):
        for x in range(output.width):
            red, green, blue, alpha = pixels[x, y]
            distance = abs(red - KEY[0]) + abs(green - KEY[1]) + abs(blue - KEY[2])
            if distance <= 24:
                pixels[x, y] = (red, green, blue, 0)
            elif alpha:
                # Despill conservador para não deixar halo verde no pixel art.
                green = min(green, max(red, blue) + 18)
                pixels[x, y] = (red, green, blue, 255)
    return output


def metrics(image: Image.Image, index: int) -> dict:
    bounds = image.getbbox()
    if bounds is None:
        return {"frame": index, "empty": True}
    left, top, right, bottom = bounds
    return {
        "frame": index,
        "empty": False,
        "bounds": [left, top, right, bottom],
        "width": right - left,
        "height": bottom - top,
        "baseline": bottom,
        "touches_edge": left == 0 or top == 0 or right == CELL or bottom == CELL,
    }


def validate(report: list[dict]) -> list[str]:
    failures: list[str] = []
    if any(item["empty"] for item in report):
        failures.append("a folha contém célula vazia")
    for item in report:
        if item["empty"]:
            continue
        if item["touches_edge"]:
            failures.append(f"quadro {item['frame']} toca a borda: {item['bounds']}")
        if item["width"] < 24 or item["height"] < 48:
            failures.append(f"quadro {item['frame']} perdeu a silhueta corporal")
    heights = [item["height"] for item in report if not item["empty"]]
    if heights and max(heights) - min(heights) > 32:
        failures.append(
            f"variação opaca excessiva entre quadros: {min(heights)}..{max(heights)} px"
        )
    return failures


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("sheet", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    source = Image.open(args.sheet).convert("RGBA")
    if source.size != SHEET_SIZE:
        raise SystemExit(f"folha {source.size}; esperado {SHEET_SIZE}")
    args.output.mkdir(parents=True, exist_ok=True)
    report: list[dict] = []
    frame_count = GRID[0] * GRID[1]
    for index in range(frame_count):
        column = index % GRID[0]
        row = index // GRID[0]
        cell = source.crop((column * CELL, row * CELL, (column + 1) * CELL, (row + 1) * CELL))
        cell = remove_chroma(cell)
        cell.save(args.output / f"{index}.png")
        report.append(metrics(cell, index))
    failures = validate(report)
    audit = {
        "source": str(args.sheet),
        "cell_size": [CELL, CELL],
        "frames": report,
        "failures": failures,
        "approved": not failures,
    }
    (args.output / "audit.json").write_text(
        json.dumps(audit, ensure_ascii=False, indent=2), encoding="utf-8"
    )
    if failures:
        for failure in failures:
            print(f"REJECT: {failure}")
        return 1
    print(f"PASS: {frame_count} quadros preservam células fixas 128x128 em {args.output}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
