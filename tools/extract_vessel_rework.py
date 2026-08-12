#!/usr/bin/env python3
"""Extrai o rework autoral do Vaso para quadros Godot previsíveis.

Os originais são contact sheets de direção, não spritesheets regulares. Este
script preserva os arquivos-fonte, reduz a ampliação de apresentação 4×, remove
o fundo plano, recorta células e ancora cada silhueta num canvas 128×128
compatível com o pivô existente do jogador.
"""

from __future__ import annotations

import argparse
from collections import Counter
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
MOTION_SOURCE = ROOT / "exemplos assets" / "the vessel" / "variações de movimento e ataque.png"
REWORK_SOURCE = ROOT / "exemplos assets" / "the vessel" / "The vessel rework.png"
ADVANCED_MOTION_SOURCE = ROOT / "exemplos assets" / "the vessel" / "advanced motion.gif"
VESSEL_SOURCE_ROOT = ROOT / "exemplos assets" / "the vessel"
DEFAULT_OUTPUT = ROOT / "artifacts" / "vessel-rework-extracted"
CANVAS_SIZE = 128
# Reserva seis pixels abaixo dos pés e margem superior mínima para poses de
# 118 px. A âncora antiga (95) recortava até 23 px de cabelo, arma e VFX.
BASELINE_Y = 122
# A fonte autoral trabalha em torno de 30 px de altura lógica. Em 2× o Vaso
# perdia hierarquia diante do Arauto e dos VFX no enquadramento 720p; 3× o
# aproxima do envelope de 88–104 px do elenco sem alterar pivô ou colisão.
DISPLAY_SCALE = 3
# A prancha é uma contact sheet irregular: as colunas reservam mais largura
# para arma/capa e as linhas inferiores começam antes por causa dos ataques.
# Tratar os eixos como grade regular ou usar o espaço vazio como limite corta
# cabeça, pernas e espada. Estes limites seguem os separadores reais da arte.
GRID_X = [0, 43, 79, 115, 151, 187, 223, 256]
GRID_Y = [0, 44, 79, 113, 145, 181, 215, 256]

MOTION_GROUPS: dict[str, list[tuple[int, int]]] = {
    "idle": [(0, column) for column in range(7)],
    # A segunda linha progride de caminhada para corrida. A velocidade atual do
    # Vaso pede as quatro poses comprometidas e um retorno em ping-pong.
    "walk": [(1, column) for column in (3, 4, 5, 6, 5, 4)],
    "jump_start": [(2, column) for column in (0, 1)],
    "rise": [(2, column) for column in (2, 3)],
    "apex": [(2, column) for column in (4,)],
    "fall": [(2, column) for column in (4, 5)],
    "land": [(2, column) for column in (5, 6)],
    "dash": [(3, column) for column in (0, 1, 2, 3)],
    # Fantasmas baked e células vazias não entram no corpo; afterimage e corte
    # continuam sendo efeitos independentes no Godot.
    "attack_1": [(4, column) for column in (0, 2, 3, 4, 5, 6)],
    "attack_2": [(5, column) for column in (0, 1, 2, 5, 6)],
    "finisher": [(6, column) for column in range(7)],
}

# Coordenadas no original lógico 256×256. Estas poses ficam fora da grade 7×7.
HURT_RECTS = [
    (12, 208, 48, 255),
    (48, 208, 82, 255),
    (80, 208, 118, 255),
]
DEATH_RECTS = [
    (136, 220, 180, 256),
    (174, 220, 221, 256),
    (214, 220, 256, 256),
]

# A linha de ataque do `advanced motion.gif` pertence à revisão mais recente
# do ator. Diferente do finisher da prancha anterior, estes seis quadros mantêm
# máscara, cabelo, armadura e proporção do Vessel usado nos GIFs autorais.
ADVANCED_CHARGED_RECTS = [
    (0, 145, 42, 178),
    (40, 145, 82, 178),
    (79, 145, 121, 178),
    (121, 145, 161, 178),
    (161, 145, 201, 178),
    (201, 143, 256, 178),
]

STANDALONE_GIFS = {
    "idle_advanced": "Idle base O Portador dos Ecos.gif",
    "stage_2_rite": "Idle Divindade presa o corpo tentando conter o poder.gif",
    "echo_passage": "Ability Passagem entre Ecos(teleporte).gif",
    "titan_jump": "Pulo agressivo Salto do Titã.gif",
    "marble_wings": "Pulo com asas de mármore (duplo pulo).gif",
}


def logical_source(path: Path) -> Image.Image:
    image = Image.open(path).convert("RGBA")
    if image.size != (1024, 1024):
        raise RuntimeError(f"Fonte inesperada {path.name}: {image.size}, esperado 1024×1024")
    return image.resize((256, 256), Image.Resampling.NEAREST)


def remove_flat_background(image: Image.Image, key: tuple[int, int, int, int]) -> Image.Image:
    output = image.copy()
    pixels = output.load()
    kr, kg, kb, _ = key
    for y in range(output.height):
        for x in range(output.width):
            red, green, blue, alpha = pixels[x, y]
            distance = abs(red - kr) + abs(green - kg) + abs(blue - kb)
            if distance <= 8:
                pixels[x, y] = (red, green, blue, 0)
            elif alpha:
                pixels[x, y] = (red, green, blue, 255)
    return output


def normalize_pose(cell: Image.Image) -> Image.Image:
    cell = keep_pose_components(cell)
    bounds = cell.getbbox()
    if bounds is None:
        raise RuntimeError("Célula sem pixels opacos")
    subject = cell.crop(bounds)
    subject = subject.resize(
        (subject.width * DISPLAY_SCALE, subject.height * DISPLAY_SCALE),
        Image.Resampling.NEAREST,
    )
    if subject.width > 122 or subject.height > 118:
        ratio = min(122 / subject.width, 118 / subject.height)
        subject = subject.resize(
            (max(1, round(subject.width * ratio)), max(1, round(subject.height * ratio))),
            Image.Resampling.NEAREST,
        )
    canvas = Image.new("RGBA", (CANVAS_SIZE, CANVAS_SIZE), (0, 0, 0, 0))
    x = round((CANVAS_SIZE - subject.width) / 2)
    y = BASELINE_Y - subject.height
    canvas.alpha_composite(subject, (x, y))
    return canvas


def keep_pose_components(image: Image.Image) -> Image.Image:
    """Remove fragmentos de células vizinhas sem apagar arma/VFX próximos."""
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
                current_x, current_y = stack.pop()
                component.append((current_x, current_y))
                for offset_y in (-1, 0, 1):
                    for offset_x in (-1, 0, 1):
                        if offset_x == 0 and offset_y == 0:
                            continue
                        candidate = (current_x + offset_x, current_y + offset_y)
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
        min(point[0] for point in primary),
        min(point[1] for point in primary),
        max(point[0] for point in primary),
        max(point[1] for point in primary),
    )

    def box_distance(component: list[tuple[int, int]]) -> int:
        left = min(point[0] for point in component)
        top = min(point[1] for point in component)
        right = max(point[0] for point in component)
        bottom = max(point[1] for point in component)
        dx = max(primary_box[0] - right, left - primary_box[2], 0)
        dy = max(primary_box[1] - bottom, top - primary_box[3], 0)
        return max(dx, dy)

    def is_upper_cell_leak(component: list[tuple[int, int]]) -> bool:
        """Detecta fragmento horizontal herdado da célula superior/inferior.

        Nas folhas de ataque e corrida há filetes desconectados acima do ator.
        Eles entravam no bounding box e faziam alguns quadros serem reduzidos
        para caber no canvas, criando a falsa mudança de tamanho observada em
        runtime. Armas e VFX reais próximos ao corpo continuam preservados.
        """
        left = min(point[0] for point in component)
        top = min(point[1] for point in component)
        right = max(point[0] for point in component)
        bottom = max(point[1] for point in component)
        width = right - left + 1
        height = bottom - top + 1
        vertical_gap = primary_box[1] - bottom
        return (
            bottom < primary_box[1]
            and vertical_gap >= 2
            and width >= height * 1.35
            and len(component) < len(primary) * 0.2
        )

    kept = [
        component
        for component in components
        if component is primary
        or (
            len(component) >= max(3, round(len(primary) * 0.04))
            and box_distance(component) <= 7
            and not is_upper_cell_leak(component)
            # Filetes de uma linha são vazamento da célula inferior, não arma
            # ou efeito do ator.
            and (
                max(point[1] for point in component) > min(point[1] for point in component)
                or max(point[0] for point in component) - min(point[0] for point in component) < 4
            )
        )
    ]
    output = Image.new("RGBA", image.size, (0, 0, 0, 0))
    source = image.load()
    target = output.load()
    for component in kept:
        for x, y in component:
            target[x, y] = source[x, y]
    return output


def remove_border_components(image: Image.Image) -> Image.Image:
    """Apaga resíduos de disposal/paleta conectados à moldura do GIF."""
    alpha = image.getchannel("A")
    visited: set[tuple[int, int]] = set()
    stack: list[tuple[int, int]] = []
    for x in range(image.width):
        stack.extend([(x, 0), (x, image.height - 1)])
    for y in range(image.height):
        stack.extend([(0, y), (image.width - 1, y)])
    while stack:
        x, y = stack.pop()
        if (x, y) in visited or alpha.getpixel((x, y)) == 0:
            continue
        visited.add((x, y))
        for offset_y in (-1, 0, 1):
            for offset_x in (-1, 0, 1):
                candidate = (x + offset_x, y + offset_y)
                if (
                    0 <= candidate[0] < image.width
                    and 0 <= candidate[1] < image.height
                    and candidate not in visited
                    and alpha.getpixel(candidate) > 0
                ):
                    stack.append(candidate)
    output = image.copy()
    pixels = output.load()
    for x, y in visited:
        pixels[x, y] = (0, 0, 0, 0)
    return output


def split_motion_sheet(image: Image.Image) -> list[list[Image.Image]]:
    key = image.getpixel((0, 0))
    rows: list[list[Image.Image]] = []
    for row in range(7):
        cells: list[Image.Image] = []
        for column in range(7):
            cell = image.crop(
                (
                    GRID_X[column],
                    max(0, GRID_Y[row] - (6 if row > 0 else 0)),
                    GRID_X[column + 1],
                    GRID_Y[row + 1],
                )
            )
            cells.append(remove_flat_background(cell, key))
        rows.append(cells)
    return rows


def save_sequence(output_root: Path, name: str, poses: list[Image.Image]) -> None:
    directory = output_root / name
    directory.mkdir(parents=True, exist_ok=True)
    for index, pose in enumerate(poses):
        normalize_pose(pose).save(directory / f"{index}.png")


def normalize_standalone_sequence(frames: list[Image.Image]) -> list[Image.Image]:
    """Normaliza um GIF de pose única sem reposicionar o ator entre quadros.

    O primeiro quadro é a âncora corporal. Os demais preservam sua posição
    relativa, inclusive Ecos, asas e partículas afastadas. Isso evita o zoom
    involuntário comum ao normalizar cada VFX pelo próprio bounding box.
    """
    if not frames:
        return []
    # A paleta GIF pode deixar linhas residuais de um pixel nas bordas. Elas
    # não podem participar do cálculo de escala; o corpo conectado é a âncora.
    anchor_bounds = keep_pose_components(frames[0]).getbbox()
    if anchor_bounds is None:
        raise RuntimeError("GIF standalone sem corpo no primeiro quadro")
    anchor_center_x = (anchor_bounds[0] + anchor_bounds[2]) * 0.5
    anchor_bottom = anchor_bounds[3]
    anchor_height = max(1, anchor_bounds[3] - anchor_bounds[1])
    scale = 94.0 / anchor_height
    output: list[Image.Image] = []
    for frame in frames:
        resized = frame.resize(
            (max(1, round(frame.width * scale)), max(1, round(frame.height * scale))),
            Image.Resampling.NEAREST,
        )
        canvas = Image.new("RGBA", (CANVAS_SIZE, CANVAS_SIZE), (0, 0, 0, 0))
        x = round(CANVAS_SIZE * 0.5 - anchor_center_x * scale)
        y = round(BASELINE_Y - anchor_bottom * scale)
        canvas.alpha_composite(resized, (x, y))
        output.append(canvas)
    return output


def extract_standalone_gif(path: Path) -> list[Image.Image]:
    source = Image.open(path)
    frames: list[Image.Image] = []
    for index in range(source.n_frames):
        source.seek(index)
        frame = source.convert("RGBA")
        # Os GIFs exportados possuem letterbox/disposal preto em alguns quadros;
        # o cinza da prancha continua sendo a cor opaca dominante.
        dominant_rgb, _count = Counter(
            pixel[:3] for pixel in frame.getdata() if pixel[3] > 0
        ).most_common(1)[0]
        key = (*dominant_rgb, 255)
        cleaned = remove_border_components(remove_flat_background(frame, key))
        opaque_pixels = sum(1 for alpha in cleaned.getchannel("A").getdata() if alpha > 0)
        # Alguns GIFs encerram com quadros de disposal contendo apenas uma
        # partícula ou nenhum corpo. No runtime isso fazia o Vaso desaparecer.
        # Mantemos a última pose íntegra como recovery hold.
        if opaque_pixels < 128 and frames:
            cleaned = frames[-1].copy()
        frames.append(cleaned)
    return normalize_standalone_sequence(frames)


def extract(output_root: Path) -> None:
    motion = logical_source(MOTION_SOURCE)
    cells = split_motion_sheet(motion)
    for name, coordinates in MOTION_GROUPS.items():
        save_sequence(output_root, name, [cells[row][column] for row, column in coordinates])

    rework = logical_source(REWORK_SOURCE)
    key = rework.getpixel((0, 0))
    save_sequence(
        output_root,
        "hurt",
        [remove_flat_background(rework.crop(rect), key) for rect in HURT_RECTS],
    )
    save_sequence(
        output_root,
        "death",
        [remove_flat_background(rework.crop(rect), key) for rect in DEATH_RECTS],
    )
    advanced = logical_source(ADVANCED_MOTION_SOURCE)
    advanced_key = advanced.getpixel((0, 0))
    save_sequence(
        output_root,
        "charged_attack",
        [
            remove_flat_background(advanced.crop(rect), advanced_key)
            for rect in ADVANCED_CHARGED_RECTS
        ],
    )
    for name, filename in STANDALONE_GIFS.items():
        poses = extract_standalone_gif(VESSEL_SOURCE_ROOT / filename)
        if name == "stage_2_rite":
            # A fonte mostra o poder se dissipando. O runtime precisa do rito
            # inverso: corpo contido → invasão ciano → divindade manifesta.
            poses.reverse()
        directory = output_root / name
        directory.mkdir(parents=True, exist_ok=True)
        for index, pose in enumerate(poses):
            pose.save(directory / f"{index}.png")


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
