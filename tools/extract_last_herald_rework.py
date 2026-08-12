#!/usr/bin/env python3
"""Promove o Arauto autoral a sequências previsíveis de 128×128.

As fontes são pranchas de direção 1024×1024. Os GIFs animam a prancha inteira,
portanto somente regiões corporais estáveis são extraídas. O original permanece
intocado e toda sequência runtime pode ser regenerada por este script.
"""

from __future__ import annotations

import argparse
from collections import Counter
from pathlib import Path

from PIL import Image, ImageDraw, ImageEnhance

ROOT = Path(__file__).resolve().parents[1]
SOURCE_ROOT = ROOT / "exemplos assets" / "the last herald"
DEFAULT_OUTPUT = ROOT / "assets" / "sprites" / "last_herald_rework"
REACTION_SOURCE = ROOT / "artifacts" / "last-herald-rework-v2" / "reaction-sheet-alpha-v2.png"
CANVAS_SIZE = 128
BASELINE_Y = 124

POSE_RECTS = {
    "idle": (3, 1, 56, 75),
    "step": (61, 1, 118, 77),
    "ready": (117, 1, 181, 77),
    "guard": (174, 4, 256, 78),
    "sweep": (2, 72, 90, 146),
    "recoil": (89, 72, 159, 146),
    "overhead": (154, 72, 237, 146),
}

# Máscaras largas o bastante para arma e antecipação, mas fechadas em torno da
# silhueta. A fonte traz colunas/lanternas baked atrás das poses; elas jamais
# podem seguir o chefe pelo cenário.
POSE_MASKS = {
    "idle": [(8, 24), (10, 2), (21, 9), (33, 0), (46, 13), (51, 43), (45, 73), (9, 73), (7, 46)],
    "step": [(12, 23), (14, 2), (31, 4), (48, 18), (56, 43), (51, 75), (12, 75), (10, 48)],
    "ready": [(1, 24), (13, 2), (31, 4), (46, 18), (63, 33), (61, 66), (45, 75), (6, 75), (0, 50)],
    "guard": [(3, 25), (18, 1), (42, 8), (63, 20), (81, 42), (76, 74), (8, 74), (0, 49)],
    "sweep": [(9, 25), (17, 3), (42, 4), (61, 22), (87, 42), (86, 73), (9, 73)],
    "recoil": [(8, 24), (13, 2), (34, 2), (55, 14), (69, 38), (64, 73), (8, 73)],
    "overhead": [(1, 29), (13, 6), (37, 0), (60, 8), (82, 31), (80, 73), (2, 73)],
}


def find_source(prefix: str, suffix: str) -> Path:
    matches = sorted(SOURCE_ROOT.glob(f"{prefix}*{suffix}"))
    if len(matches) != 1:
        raise RuntimeError(f"Fonte ambígua para {prefix!r}: {matches}")
    return matches[0]


STATIC_SOURCE = find_source("Use_the_provided_Min", ".png")
IDLE_SOURCE = find_source("Use_the_provided_Las", ".gif")
WALK_SOURCE = find_source("Create_a_boss_walkin", ".gif")
POWER_SOURCE = find_source("Create_a_powerful_bo", ".gif")


def logical(image: Image.Image) -> Image.Image:
    return image.convert("RGBA").resize((256, 256), Image.Resampling.NEAREST)


def dominant_key(image: Image.Image) -> tuple[int, int, int, int]:
    rgb, _count = Counter(
        pixel[:3] for pixel in image.getdata() if pixel[3] > 0
    ).most_common(1)[0]
    return (*rgb, 255)


def remove_background(
    image: Image.Image, key: tuple[int, int, int, int]
) -> Image.Image:
    output = image.copy()
    pixels = output.load()
    kr, kg, kb, _ = key
    for y in range(output.height):
        for x in range(output.width):
            red, green, blue, alpha = pixels[x, y]
            if abs(red - kr) + abs(green - kg) + abs(blue - kb) <= 10:
                pixels[x, y] = (0, 0, 0, 0)
            elif alpha:
                pixels[x, y] = (red, green, blue, 255)
    return output


def apply_pose_mask(image: Image.Image, name: str) -> Image.Image:
    mask = Image.new("L", image.size, 0)
    ImageDraw.Draw(mask).polygon(POSE_MASKS[name], fill=255)
    output = image.copy()
    output.putalpha(Image.composite(output.getchannel("A"), Image.new("L", image.size, 0), mask))
    return output


def keep_actor_components(image: Image.Image) -> Image.Image:
    """Remove arquitetura das células vizinhas sem apagar arma ou estilhaços."""
    alpha = image.getchannel("A")
    visited: set[tuple[int, int]] = set()
    components: list[list[tuple[int, int]]] = []
    for y in range(image.height):
        for x in range(image.width):
            if alpha.getpixel((x, y)) == 0 or (x, y) in visited:
                continue
            stack = [(x, y)]
            visited.add((x, y))
            component: list[tuple[int, int]] = []
            while stack:
                current = stack.pop()
                component.append(current)
                for offset_y in (-1, 0, 1):
                    for offset_x in (-1, 0, 1):
                        candidate = (current[0] + offset_x, current[1] + offset_y)
                        if (
                            0 <= candidate[0] < image.width
                            and 0 <= candidate[1] < image.height
                            and candidate not in visited
                            and alpha.getpixel(candidate) > 0
                        ):
                            visited.add(candidate)
                            stack.append(candidate)
            components.append(component)
    if not components:
        return image
    primary = max(components, key=len)
    primary_box = (
        min(x for x, _y in primary), min(y for _x, y in primary),
        max(x for x, _y in primary), max(y for _x, y in primary),
    )

    def distance(component: list[tuple[int, int]]) -> int:
        left = min(x for x, _y in component)
        top = min(y for _x, y in component)
        right = max(x for x, _y in component)
        bottom = max(y for _x, y in component)
        return max(
            max(primary_box[0] - right, left - primary_box[2], 0),
            max(primary_box[1] - bottom, top - primary_box[3], 0),
        )

    kept = [
        component for component in components
        if component is primary or (len(component) >= 3 and distance(component) <= 8)
    ]
    output = Image.new("RGBA", image.size, (0, 0, 0, 0))
    source = image.load()
    target = output.load()
    for component in kept:
        for x, y in component:
            target[x, y] = source[x, y]
    return output


def normalize_pose(pose: Image.Image) -> Image.Image:
    bounds = pose.getbbox()
    if bounds is None:
        raise RuntimeError("Pose vazia")
    subject = pose.crop(bounds)
    scale = min(122.0 / subject.width, 120.0 / subject.height)
    subject = subject.resize(
        (max(1, round(subject.width * scale)), max(1, round(subject.height * scale))),
        Image.Resampling.NEAREST,
    )
    canvas = Image.new("RGBA", (CANVAS_SIZE, CANVAS_SIZE), (0, 0, 0, 0))
    canvas.alpha_composite(
        subject,
        (round((CANVAS_SIZE - subject.width) * 0.5), BASELINE_Y - subject.height),
    )
    return canvas


def static_poses() -> dict[str, Image.Image]:
    sheet = logical(Image.open(STATIC_SOURCE))
    key = dominant_key(sheet)
    return {
        name: normalize_pose(
            keep_actor_components(
                apply_pose_mask(remove_background(sheet.crop(rect), key), name)
            )
        )
        for name, rect in POSE_RECTS.items()
    }


def animated_region(
    path: Path, name: str, rect: tuple[int, int, int, int]
) -> list[Image.Image]:
    source = Image.open(path)
    output: list[Image.Image] = []
    for index in range(source.n_frames):
        source.seek(index)
        frame = logical(source)
        key = dominant_key(frame)
        output.append(
            normalize_pose(
                keep_actor_components(
                    apply_pose_mask(remove_background(frame.crop(rect), key), name)
                )
            )
        )
    return output


def faded_death_frame(frame: Image.Image, progress: float) -> Image.Image:
    gray = ImageEnhance.Color(frame).enhance(max(0.0, 1.0 - progress * 0.84))
    pixels = gray.load()
    cutoff = round(progress * gray.height)
    for y in range(gray.height):
        for x in range(gray.width):
            red, green, blue, alpha = pixels[x, y]
            if alpha == 0:
                continue
            # A prisão perde blocos de baixo para cima, em vez de evaporar como
            # um fantasma. O padrão determinístico mantém pixels sólidos.
            if y >= gray.height - cutoff and (x * 7 + y * 11) % 13 < 7:
                pixels[x, y] = (0, 0, 0, 0)
            else:
                pixels[x, y] = (red, green, blue, round(alpha * (1.0 - progress * 0.62)))
    return gray


def dedicated_reactions() -> tuple[list[Image.Image], list[Image.Image]] | None:
    """Extrai a prancha v2 limpa: 4 danos + 4 estágios de colapso.

    Ao contrário da fonte inicial, cada célula foi dirigida como atuação corporal
    e nasceu sem arquitetura. A função é opcional para manter o pipeline
    reproduzível mesmo em um checkout sem os artefatos de produção.
    """
    if not REACTION_SOURCE.exists():
        return None
    sheet = Image.open(REACTION_SOURCE).convert("RGBA")
    cell_width = sheet.width // 4
    cell_height = sheet.height // 2
    frames: list[Image.Image] = []
    for row in range(2):
        for column in range(4):
            cell = sheet.crop((
                column * cell_width,
                row * cell_height,
                (column + 1) * cell_width,
                (row + 1) * cell_height,
            ))
            frames.append(normalize_pose(cell))
    return frames[:4], frames[4:]


def save(output: Path, name: str, frames: list[Image.Image]) -> None:
    directory = output / name
    directory.mkdir(parents=True, exist_ok=True)
    for stale_frame in directory.glob("*.png"):
        stale_frame.unlink()
    for index, frame in enumerate(frames):
        frame.save(directory / f"{index}.png")


def extract(output: Path) -> None:
    poses = static_poses()
    sheet = logical(Image.open(STATIC_SOURCE))
    sheet_key = dominant_key(sheet)
    portrait = normalize_pose(
        keep_actor_components(
            remove_background(sheet.crop((0, 143, 82, 220)), sheet_key)
        )
    )
    idle = animated_region(IDLE_SOURCE, "idle", POSE_RECTS["idle"])
    walk = animated_region(WALK_SOURCE, "step", POSE_RECTS["step"])
    rupture = animated_region(POWER_SOURCE, "idle", POSE_RECTS["idle"])

    save(output, "idle", idle)
    save(output, "portrait", [portrait])
    save(output, "walk", walk)
    save(
        output,
        "cleave",
        [
            poses["idle"], poses["ready"], poses["overhead"], poses["sweep"],
            poses["guard"], poses["ready"], poses["idle"],
        ],
    )
    save(
        output,
        "charge",
        [
            poses["idle"], poses["step"], poses["ready"], poses["overhead"],
            poses["overhead"], poses["guard"], poses["sweep"], poses["idle"],
        ],
    )
    save(output, "rupture", rupture)
    reactions = dedicated_reactions()
    if reactions is not None:
        hurt_frames, death_frames = reactions
        save(output, "hurt", hurt_frames)
        save(output, "death", death_frames)
    else:
        save(
            output,
            "hurt",
            [poses["idle"], poses["recoil"], poses["guard"], poses["idle"]],
        )
        death_base = [poses["recoil"], poses["guard"], poses["sweep"]]
        death_base.extend(
            faded_death_frame(poses["sweep"], progress)
            for progress in (0.18, 0.34, 0.5, 0.66, 0.82, 0.96)
        )
        save(output, "death", death_base)


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--output", type=Path, default=DEFAULT_OUTPUT)
    args = parser.parse_args()
    output = args.output.resolve()
    output.mkdir(parents=True, exist_ok=True)
    extract(output)
    print(output)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
