"""Build restrained pixel-idle loops from approved prop key art.

The generative passes are used as motion reference only. Production frames are
rebuilt from frame zero so architecture and contact pixels remain identical.
Only emissive palette pixels and a few hand-placed motes are allowed to move.
"""

from __future__ import annotations

from dataclasses import dataclass
from math import atan2, pi
from pathlib import Path

from PIL import Image


ROOT = Path(__file__).resolve().parents[1]
ANIMATION_ROOT = ROOT / "assets" / "props" / "animated"


@dataclass(frozen=True)
class Sequence:
    name: str
    pulse: tuple[float, float, float, float]


SEQUENCES = (
    Sequence("promethean-censer", (1.12, 0.88, 1.18, 0.96)),
    Sequence("memory-root-reliquary", (1.08, 0.91, 1.16, 0.98)),
    Sequence("order-bridge-keystone", (1.05, 0.94, 1.10, 0.98)),
    Sequence("rootbound-reliquary-altar", (1.10, 0.90, 1.14, 0.97)),
)


def _clean_embedded_shadow(image: Image.Image) -> Image.Image:
    """Remove chroma-like ground blobs baked into isolated generated props."""
    result = image.copy()
    pixels = result.load()
    for y in range(96, result.height):
        for x in range(result.width):
            r, g, b, a = pixels[x, y]
            if a and g > r * 1.55 and g >= b * 0.88:
                pixels[x, y] = (0, 0, 0, 0)
    return result


def _scale_pixel(color: tuple[int, int, int, int], factor: float, warmth: float = 1.0) -> tuple[int, int, int, int]:
    r, g, b, a = color
    return (
        min(255, round(r * factor * warmth)),
        min(255, round(g * factor)),
        min(255, round(b * factor / max(warmth, 0.01))),
        a,
    )


def _put_motes(image: Image.Image, motes: tuple[tuple[int, int, tuple[int, int, int, int]], ...]) -> None:
    pixels = image.load()
    for x, y, color in motes:
        if 0 <= x < image.width and 0 <= y < image.height and pixels[x, y][3] == 0:
            pixels[x, y] = color


def _animate_promethean(image: Image.Image, factor: float, phase: int) -> None:
    pixels = image.load()
    for y in range(58, 105):
        for x in range(45, 83):
            r, g, b, a = pixels[x, y]
            if a and b > 95 and g > r * 1.35 and b > r * 1.25:
                pixels[x, y] = _scale_pixel((r, g, b, a), factor)
    motes = (
        ((61, 65, (43, 191, 231, 220)), (69, 58, (82, 225, 255, 170))),
        ((62, 60, (53, 205, 244, 210)), (68, 52, (103, 235, 255, 125))),
        ((63, 55, (75, 220, 255, 175)),),
        ((62, 61, (43, 191, 231, 180)), (69, 55, (82, 225, 255, 110))),
    )
    _put_motes(image, motes[phase])


def _animate_memory(image: Image.Image, factor: float, phase: int) -> None:
    pixels = image.load()
    for y in range(42, 86):
        for x in range(39, 89):
            r, g, b, a = pixels[x, y]
            if a and r > 145 and g > 45 and b < 115 and r > g * 1.35:
                pixels[x, y] = _scale_pixel((r, g, b, a), factor, 1.04)
    motes = (
        ((64, 39, (236, 132, 36, 150)),),
        ((61, 36, (255, 164, 47, 180)), (70, 42, (211, 96, 31, 110))),
        ((68, 34, (244, 143, 39, 135)),),
        ((65, 38, (226, 116, 33, 110)),),
    )
    _put_motes(image, motes[phase])


def _animate_order(image: Image.Image, factor: float, phase: int) -> None:
    pixels = image.load()
    sector_center = (-pi * 0.65) + phase * (pi * 0.5)
    for y in range(33, 88):
        for x in range(35, 94):
            r, g, b, a = pixels[x, y]
            if not (a and r > 145 and g > 65 and b < 125 and r > b * 1.35):
                continue
            angle = atan2(y - 60, x - 64)
            delta = abs((angle - sector_center + pi) % (2 * pi) - pi)
            local_factor = factor * (1.13 if delta < pi * 0.42 else 0.98)
            pixels[x, y] = _scale_pixel((r, g, b, a), local_factor, 1.035)
    motes = (
        ((91, 79, (184, 133, 65, 145)),),
        ((91, 83, (165, 113, 58, 125)), (35, 76, (198, 148, 73, 110))),
        ((91, 88, (141, 93, 51, 95)), (35, 81, (178, 126, 61, 90))),
        ((35, 86, (151, 101, 52, 70)),),
    )
    _put_motes(image, motes[phase])


def _animate_altar(image: Image.Image, factor: float, phase: int) -> None:
    pixels = image.load()
    for y in range(25, 95):
        for x in range(35, 92):
            r, g, b, a = pixels[x, y]
            if a and r > 82 and g > 31 and b < 72 and r > g * 1.22 and g > b * 1.18:
                pixels[x, y] = _scale_pixel((r, g, b, a), factor, 1.045)
    motes = (
        ((50, 69, (194, 118, 45, 130)),),
        ((48, 63, (222, 143, 55, 155)), (77, 72, (180, 96, 38, 100))),
        ((47, 57, (236, 159, 63, 125)), (78, 66, (203, 119, 45, 125))),
        ((49, 64, (208, 128, 48, 90)),),
    )
    _put_motes(image, motes[phase])


ANIMATORS = {
    "promethean-censer": _animate_promethean,
    "memory-root-reliquary": _animate_memory,
    "order-bridge-keystone": _animate_order,
    "rootbound-reliquary-altar": _animate_altar,
}


def build_sequence(sequence: Sequence) -> None:
    directory = ANIMATION_ROOT / sequence.name / "idle"
    base = _clean_embedded_shadow(Image.open(directory / "0.png").convert("RGBA"))
    base.save(directory / "0.png", optimize=True)
    animator = ANIMATORS[sequence.name]
    for phase, factor in enumerate(sequence.pulse):
        frame = base.copy()
        animator(frame, factor, phase)
        frame.save(directory / f"{phase + 1}.png", optimize=True)


def main() -> None:
    for sequence in SEQUENCES:
        build_sequence(sequence)
        print(f"built {sequence.name}: 5 rigid-base frames")


if __name__ == "__main__":
    main()
