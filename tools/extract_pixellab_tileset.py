#!/usr/bin/env python3
"""Extrai respostas v2 do PixelLab para uma folha 4x4 inspecionável.

O JSON bruto permanece como proveniência. A ferramenta não altera os pixels,
apenas decodifica os 16 PNGs e os organiza na ordem retornada pela API.
"""

from __future__ import annotations

import argparse
import base64
import json
from io import BytesIO
from pathlib import Path

from PIL import Image


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("source", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()

    payload = json.loads(args.source.read_text(encoding="utf-8-sig"))
    tileset = payload.get("tileset", {})
    tiles = tileset.get("tiles", [])
    size = tileset.get("tile_size", {"width": 32, "height": 32})
    width, height = int(size["width"]), int(size["height"])
    if len(tiles) != 16:
        raise SystemExit(f"Esperados 16 tiles; recebidos {len(tiles)}.")

    sheet = Image.new("RGBA", (width * 4, height * 4), (0, 0, 0, 0))
    for index, tile in enumerate(tiles):
        encoded = tile["image"]["base64"]
        image = Image.open(BytesIO(base64.b64decode(encoded))).convert("RGBA")
        if image.size != (width, height):
            raise SystemExit(f"Tile {index} possui tamanho inesperado: {image.size}.")
        sheet.alpha_composite(image, ((index % 4) * width, (index // 4) * height))

    args.output.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(args.output)
    print(f"Folha salva em {args.output} ({sheet.width}x{sheet.height}).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
