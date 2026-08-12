#!/usr/bin/env python3
"""Decodifica uma imagem base64 de uma resposta PixelLab v2."""

from __future__ import annotations

import argparse
import base64
import json
from pathlib import Path


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("source", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    payload = json.loads(args.source.read_text(encoding="utf-8-sig"))
    image = payload.get("image", {})
    encoded = image.get("base64")
    if not encoded:
        raise SystemExit("Resposta não contém image.base64.")
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_bytes(base64.b64decode(encoded))
    print(f"Imagem salva em {args.output}.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
