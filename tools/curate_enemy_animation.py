#!/usr/bin/env python3
"""Audita e promove sequências corporais de inimigos sem retocar a arte.

O gerador entrega canvases prontos. Este pipeline não redimensiona, desloca,
interpola nem recolore quadros para forçar aprovação: mede identidade, pivô e
alpha contra o bitmap autoral e copia somente sequências que já respeitam o
contrato 128x128. Resultados rejeitados permanecem em ``artifacts/``.
"""

from __future__ import annotations

import argparse
import json
import shutil
from pathlib import Path

from PIL import Image, ImageDraw

CANVAS = (128, 128)
ALPHA_THRESHOLD = 16
CONTACT_SCALE = 3


def alpha_points(image: Image.Image) -> list[tuple[int, int]]:
    alpha = image.getchannel("A")
    return [
        (x, y)
        for y in range(image.height)
        for x in range(image.width)
        if alpha.getpixel((x, y)) > ALPHA_THRESHOLD
    ]


def frame_metrics(image: Image.Image, reference_points: set[tuple[int, int]]) -> dict:
    points = alpha_points(image)
    if not points:
        return {"vazio": True}
    point_set = set(points)
    left = min(x for x, _y in points)
    right = max(x for x, _y in points) + 1
    top = min(y for _x, y in points)
    bottom = max(y for _x, y in points) + 1
    intersection = len(point_set & reference_points)
    union = len(point_set | reference_points)
    return {
        "vazio": False,
        "limites": [left, top, right, bottom],
        "pixels_opacos": len(points),
        "centroide": [
            round(sum(x for x, _y in points) / len(points), 3),
            round(sum(y for _x, y in points) / len(points), 3),
        ],
        "iou_alpha_com_referencia": round(intersection / max(1, union), 4),
        "toca_borda": left == 0 or top == 0 or right == CANVAS[0] or bottom == CANVAS[1],
    }


def pixels_equal(first: Image.Image, second: Image.Image) -> bool:
    return first.tobytes() == second.tobytes()


def validate(
    references: list[Image.Image],
    frames: list[Image.Image],
    baseline_tolerance: int | None,
) -> tuple[list[dict], list[str]]:
    reference_point_sets = [set(alpha_points(reference)) for reference in references]
    reference_reports = [
        frame_metrics(reference, reference_points)
        for reference, reference_points in zip(references, reference_point_sets)
    ]
    reports: list[dict] = []
    failures: list[str] = []
    for index, frame in enumerate(frames):
        if frame.size != CANVAS:
            failures.append(f"quadro {index}: canvas {frame.size}, esperado {CANVAS}")
            reports.append({"quadro": index, "tamanho": list(frame.size), "vazio": True})
            continue
        candidates = [frame_metrics(frame, points) for points in reference_point_sets]
        closest_reference = max(
            range(len(candidates)),
            key=lambda candidate_index: candidates[candidate_index].get("iou_alpha_com_referencia", 0.0),
        )
        metrics = candidates[closest_reference]
        reference_metrics = reference_reports[closest_reference]
        reference_centroid = reference_metrics["centroide"]
        reference_opaque = reference_metrics["pixels_opacos"]
        metrics["referencia_mais_proxima"] = closest_reference
        metrics["quadro"] = index
        metrics["tamanho"] = list(frame.size)
        reports.append(metrics)
        if metrics["vazio"]:
            failures.append(f"quadro {index}: silhueta vazia")
            continue
        if metrics["toca_borda"]:
            failures.append(f"quadro {index}: arte toca a borda {metrics['limites']}")
        if baseline_tolerance is not None:
            baseline_drift = abs(metrics["limites"][3] - reference_metrics["limites"][3])
            metrics["deriva_linha_base"] = baseline_drift
            if baseline_drift > baseline_tolerance:
                failures.append(
                    f"quadro {index}: baseline deriva {baseline_drift} px "
                    f"(limite {baseline_tolerance})"
                )
        opaque_ratio = metrics["pixels_opacos"] / max(1, reference_opaque)
        if not 0.62 <= opaque_ratio <= 1.38:
            failures.append(f"quadro {index}: massa opaca divergiu ({opaque_ratio:.2f}x)")
        drift_x = abs(metrics["centroide"][0] - reference_centroid[0])
        drift_y = abs(metrics["centroide"][1] - reference_centroid[1])
        if drift_x > 7.0 or drift_y > 7.0:
            failures.append(f"quadro {index}: centro corporal deriva ({drift_x:.2f}, {drift_y:.2f}) px")
        if metrics["iou_alpha_com_referencia"] < 0.52:
            failures.append(
                f"quadro {index}: sobreposição de silhueta insuficiente "
                f"({metrics['iou_alpha_com_referencia']:.3f})"
            )
        for corner in [(0, 0), (127, 0), (0, 127), (127, 127)]:
            if frame.getpixel(corner)[3] > ALPHA_THRESHOLD:
                failures.append(f"quadro {index}: canto {corner} perdeu transparência")
    return reports, failures


def save_contact_sheet(frames: list[Image.Image], output: Path) -> None:
    cell = CANVAS[0] * CONTACT_SCALE
    sheet = Image.new("RGBA", (cell * len(frames), cell + 30), (12, 14, 22, 255))
    draw = ImageDraw.Draw(sheet)
    for index, frame in enumerate(frames):
        enlarged = frame.resize((cell, cell), Image.Resampling.NEAREST)
        sheet.alpha_composite(enlarged, (index * cell, 0))
        draw.text((index * cell + 8, cell + 7), f"QUADRO {index:02d}", fill=(215, 220, 225, 255))
    sheet.save(output)


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("source", type=Path, help="diretório com PNGs numerados")
    parser.add_argument("reference", type=Path, help="bitmap-base aprovado")
    parser.add_argument("output", type=Path, help="diretório de promoção")
    parser.add_argument(
        "--alternate-reference",
        action="append",
        type=Path,
        default=[],
        help="endpoint autoral adicional para transições entre silhuetas",
    )
    parser.add_argument(
        "--baseline-tolerance",
        type=int,
        help="deriva vertical máxima da borda opaca inferior; use em atores terrestres",
    )
    parser.add_argument(
        "--indices",
        help="índices separados por vírgula a curar; rejeitados ficam somente em artifacts",
    )
    parser.add_argument(
        "--drop-loop-closure",
        action="store_true",
        help="remove o último quadro somente se for pixel-idêntico ao primeiro",
    )
    args = parser.parse_args()

    source_paths = sorted(
        path
        for path in args.source.glob("*.png")
        if not path.name.startswith(("contact-sheet", "folha-contato"))
    )
    if len(source_paths) < 2:
        raise SystemExit("sequência precisa de ao menos dois PNGs")
    frames = [Image.open(path).convert("RGBA") for path in source_paths]
    selection_suffix = ""
    if args.indices:
        selected_indices = [int(value.strip()) for value in args.indices.split(",") if value.strip()]
        if not selected_indices or len(set(selected_indices)) != len(selected_indices):
            raise SystemExit("--indices precisa conter uma lista não vazia e sem duplicatas")
        if min(selected_indices) < 0 or max(selected_indices) >= len(frames):
            raise SystemExit(f"--indices fora da sequência 0..{len(frames) - 1}")
        frames = [frames[index] for index in selected_indices]
        source_paths = [source_paths[index] for index in selected_indices]
        selection_suffix = "-selecao-" + "-".join(str(index) for index in selected_indices)
    dropped_closure = False
    if args.drop_loop_closure:
        if not pixels_equal(frames[0], frames[-1]):
            raise SystemExit("último quadro não é pixel-idêntico ao primeiro; fechamento não removido")
        frames.pop()
        source_paths.pop()
        dropped_closure = True

    reference_paths = [args.reference, *args.alternate_reference]
    references = [Image.open(path).convert("RGBA") for path in reference_paths]
    reports, failures = validate(references, frames, args.baseline_tolerance)
    args.source.mkdir(parents=True, exist_ok=True)
    contact_path = args.source / f"folha-contato{selection_suffix}.png"
    report_path = args.source / f"auditoria{selection_suffix}.json"
    save_contact_sheet(frames, contact_path)
    report = {
        "referencias": [str(path) for path in reference_paths],
        "origens": [str(path) for path in source_paths],
        "removeu_fechamento_loop": dropped_closure,
        "quadros": reports,
        "falhas": failures,
        "aprovado": not failures,
    }
    report_path.write_text(json.dumps(report, ensure_ascii=False, indent=2), encoding="utf-8")
    if failures:
        for failure in failures:
            print(f"REJECT: {failure}")
        print(f"Curadoria preservada em {args.source}")
        return 1

    args.output.mkdir(parents=True, exist_ok=True)
    for stale in args.output.glob("*.png"):
        stale.unlink()
    for index, source_path in enumerate(source_paths):
        shutil.copy2(source_path, args.output / f"{index:02d}.png")
    print(f"PASS: {len(source_paths)} quadros promovidos sem alteração para {args.output}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
