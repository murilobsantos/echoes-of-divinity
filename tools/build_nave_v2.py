#!/usr/bin/env python3
"""Build Nave v2 assets from the Voidless pieces (Endesga 64 palette).

Inputs (~/workspace/echoes-cenario-novo/nave/):
  nave-fundo-v1-graded.png  672x376, already colour-corrected
  nave-chao-peca1-faixa.png / peca2-plataforma / peca3-escada  (64x64, transparent)
  nave-monumentos-escombros.png / colunas / arco  (64x64, transparent)

Outputs (into the worktree assets/):
  assets/backgrounds/nave-fundo-v2-source.png   (672x376 graded source, preserved)
  assets/backgrounds/nave-fundo-framed-640.png  (640x360, LANCZOS, quantized 64, no dither)
  assets/backgrounds/nave-fundo-far-v2.png      (1536x200 sky strip, from the same painting)
  assets/backgrounds/nave-fundo-mid-v2.png      (1536x180 ruins/ground strip, same painting)
  assets/tiles/nave-floor-band-v2.png / nave-platform-v2.png / nave-stair-v2.png
  assets/props/nave-rubble-v2.png / nave-columns-v2.png / nave-arch-v2.png

Strips are built by centring the painting's crop on a canvas filled with the
edge sky colour and feathering the sides, so the moon stays circular and there
is no tiling seam. Both strips are pulled 25% toward the shared moon-sky tone
(RGB 24,37,59) so the Nave sky stays in the same night family as the other rooms.
"""
import sys
from pathlib import Path
from PIL import Image

SRC = Path.home() / "workspace/echoes-cenario-novo/nave"
DST = Path.home() / "workspace/echoes-cenario-nave"
SKY_TONE = (24, 37, 59)
PULL = 0.25


def quantize(im, colors=64):
    return im.convert("RGB").quantize(colors=colors, dither=Image.Dither.NONE).convert("RGB")


def pull_toward_sky(im):
    px = im.load()
    w, h = im.size
    for y in range(h):
        for x in range(w):
            r, g, b = px[x, y]
            px[x, y] = (
                int(r + (SKY_TONE[0] - r) * PULL),
                int(g + (SKY_TONE[1] - g) * PULL),
                int(b + (SKY_TONE[2] - b) * PULL),
            )
    return im


def feathered_strip(crop, width, fill):
    """Centre `crop` on a `width`-wide canvas filled with `fill`, feathering
    the left/right edges of the pasted crop into the fill (opaque output)."""
    h = crop.size[1]
    canvas = Image.new("RGB", (width, h), fill)
    x0 = (width - crop.size[0]) // 2
    mask = Image.new("L", crop.size, 255)
    fade = 120
    mp = mask.load()
    for x in range(crop.size[0]):
        a = 255
        if x < fade:
            a = int(255 * x / fade)
        elif x >= crop.size[0] - fade:
            a = int(255 * (crop.size[0] - 1 - x) / fade)
        for y in range(h):
            mp[x, y] = a
    canvas.paste(crop, (x0, 0), mask)
    return canvas


def main():
    graded = Image.open(SRC / "nave-fundo-v1-graded.png").convert("RGB")
    assert graded.size == (672, 376), graded.size

    bg = DST / "assets/backgrounds"
    tiles = DST / "assets/tiles"
    props = DST / "assets/props"
    bg.mkdir(parents=True, exist_ok=True)
    tiles.mkdir(parents=True, exist_ok=True)
    props.mkdir(parents=True, exist_ok=True)

    graded.save(bg / "nave-fundo-v2-source.png")
    print("source saved:", (bg / "nave-fundo-v2-source.png").stat().st_size, "bytes")

    framed = quantize(graded.resize((640, 360), Image.LANCZOS))
    framed.save(bg / "nave-fundo-framed-640.png")
    print("framed 640x360:", len(framed.getcolors(1000000)), "colors")

    # Far strip: sky + moon + distant ruins (painting y 0..200).
    far_crop = framed.crop((0, 0, 640, 200))
    corner = tuple(sum(c) // 2 for c in zip(far_crop.getpixel((4, 4)), far_crop.getpixel((635, 4))))
    far = feathered_strip(far_crop, 1536, corner)
    far = pull_toward_sky(far)
    far = quantize(far)
    far.save(bg / "nave-fundo-far-v2.png")
    print("far strip 1536x200:", len(far.getcolors(1000000)), "colors, fill", corner)

    # Mid strip: ruins + mist + dark ground (painting y 180..360), stretched to
    # full width — no moon here, so horizontal stretch only widens the ruin
    # silhouettes, which suits a long hall. Covers the screen at every camera
    # position with no seam.
    mid_crop = framed.crop((0, 180, 640, 360)).resize((1536, 180), Image.LANCZOS)
    mid = pull_toward_sky(mid_crop)
    mid = quantize(mid)
    mid.save(bg / "nave-fundo-mid-v2.png")
    print("mid strip 1536x180 (stretched):", len(mid.getcolors(1000000)), "colors")

    # Floor / platform / stair / monuments: copy verbatim (already 64x64, transparent).
    copies = [
        ("nave-chao-peca1-faixa.png", tiles / "nave-floor-band-v2.png"),
        ("nave-chao-peca2-plataforma.png", tiles / "nave-platform-v2.png"),
        ("nave-chao-peca3-escada.png", tiles / "nave-stair-v2.png"),
        ("nave-monumentos-escombros.png", props / "nave-rubble-v2.png"),
        ("nave-monumentos-colunas.png", props / "nave-columns-v2.png"),
        ("nave-monumentos-arco.png", props / "nave-arch-v2.png"),
    ]
    for src_name, dst_path in copies:
        data = (SRC / src_name).read_bytes()
        dst_path.write_bytes(data)
        im = Image.open(dst_path)
        print("copied", dst_path.name, im.size, im.mode)

    # Seam checks for the tiles that repeat.
    for name in ("nave-floor-band-v2.png", "nave-platform-v2.png"):
        im = Image.open(tiles / name).convert("RGBA")
        left = [im.getpixel((0, y)) for y in range(64)]
        right = [im.getpixel((63, y)) for y in range(64)]
        print(name, "edge match:", sum(1 for a, b in zip(left, right) if a == b), "/64")


if __name__ == "__main__":
    main()
