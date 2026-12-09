#!/usr/bin/env python3
"""Validador da Fase 2/assets — sem Godot na VM.

- GDScript tocado: delimitadores balanceados, indentação por tabs,
  preloads/ext_resources resolvem para arquivos existentes.
- PNGs novos: modo/tamanho, nenhum quadro vazio, paleta dentro da Bíblia
  (sem pixels neon saturados fora dos matizes permitidos).
- Guarda: nenhum arquivo proibido tocado (salas, game_state, echo_manager,
  altar, HUD, last_herald.gd, REWRITE-NOTES.md, testes).
- Referências cruzadas: cenas novas apontam para script/sprite existentes.

Uso: python3 tools/fase2_assets_validate.py [--base 2db7cbe]
Saída 0 = tudo ok; 1 = há falhas (listadas).
"""
import argparse
import colorsys
import os
import subprocess
import sys

import numpy as np
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

FORBIDDEN = [
    "godot/scenes/vertical_slice.tscn",
    "godot/scenes/gardens_dead.tscn",
    "godot/scenes/sanctuary_final.tscn",
    "godot/scenes/memory_archive.tscn",
    "godot/scenes/freedom_threshold.tscn",
    "godot/scripts/game_state.gd",
    "godot/scripts/systems/echo_manager.gd",
    "godot/scripts/systems/altar.gd",
    "godot/scripts/last_herald.gd",
    "REWRITE-NOTES.md",
]
FORBIDDEN_PREFIXES = ["godot/scripts/ui/", "godot/tests/"]

# Caminhos novos que este trabalho entrega (arte + código + notas).
NEW_PNG_DIRS = [
    "assets/sprites/last_herald_rework/enter",
    "assets/sprites/last_herald_rework/roar",
    "assets/sprites/last_herald_rework/death_kneel",
    "assets/sprites/last_herald_rework/idle_p2",
    "assets/sprites/last_herald_rework/walk_p2",
    "assets/sprites/last_herald_rework/cleave_p2",
    "assets/sprites/last_herald_rework/charge_p2",
    "assets/sprites/last_herald_rework/rupture_p2",
    "assets/sprites/last_herald_rework/hurt_p2",
    "assets/sprites/vessel_rework/stage_1/rest_kneel",
    "assets/sprites/hoplite_rework/idle",
    "assets/sprites/hoplite_rework/walk",
    "assets/sprites/hoplite_rework/attack",
    "assets/sprites/hoplite_rework/hurt",
    "assets/sprites/hoplite_rework/death",
    "assets/sprites/vigil_statue",
]
NEW_PNG_FILES = ["assets/sprites/vessel_rework/stage_1/land/2.png"]

ERRORS = []
WARNINGS = []


def err(msg):
    ERRORS.append(msg)
    print("ERRO:", msg)


def warn(msg):
    WARNINGS.append(msg)
    print("AVISO:", msg)


def git_changed(base):
    # diff (rastreados) + untracked (arquivos novos ainda não adicionados).
    out = subprocess.run(["git", "diff", "--name-only", base, "--", "."],
                         cwd=ROOT, capture_output=True, text=True)
    if out.returncode != 0:
        err(f"git diff falhou: {out.stderr.strip()}")
        return []
    changed = [l for l in out.stdout.splitlines() if l.strip()]
    out2 = subprocess.run(["git", "status", "--porcelain", "--", "."],
                          cwd=ROOT, capture_output=True, text=True)
    for line in out2.stdout.splitlines():
        if line.startswith("?? "):
            path = line[3:].strip()
            if os.path.isfile(os.path.join(ROOT, path)):
                changed.append(path)
            else:
                for dirpath, _dirs, files in os.walk(os.path.join(ROOT, path)):
                    for f in files:
                        changed.append(os.path.relpath(os.path.join(dirpath, f), ROOT))
    return sorted(set(changed))


def check_forbidden(changed):
    for path in changed:
        if path in FORBIDDEN or any(path.startswith(p) for p in FORBIDDEN_PREFIXES):
            err(f"arquivo proibido tocado: {path}")
        if path.startswith("godot/scenes/") and path not in (
                "godot/scenes/actors/vigil_statue.tscn",):
            err(f"cena tocada fora do escopo: {path}")


def check_gdscript(path):
    text = open(os.path.join(ROOT, path), encoding="utf-8").read()
    for opener, closer, name in [("(", ")", "parênteses"),
                                 ("[", "]", "colchetes"),
                                 ("{", "}", "chaves")]:
        if text.count(opener) != text.count(closer):
            err(f"{path}: {name} desbalanceados "
                f"({text.count(opener)} x {text.count(closer)})")
    for i, line in enumerate(text.splitlines(), 1):
        if line.startswith(" ") and line.strip():
            err(f"{path}:{i}: indentação com espaços (GDScript usa tabs)")
        if "\t " in line[:len(line) - len(line.lstrip())]:
            err(f"{path}:{i}: indentação mista tab+espaço")
    # Preloads resolvem?
    for i, line in enumerate(text.splitlines(), 1):
        for token in ("preload(\"res://", "load(\"res://"):
            if token in line:
                start = line.index(token) + len(token)
                end = line.index("\"", start)
                res = line[start:end]
                if not os.path.exists(os.path.join(ROOT, res)):
                    err(f"{path}:{i}: recurso inexistente: res://{res}")


def check_tscn(path):
    text = open(os.path.join(ROOT, path), encoding="utf-8").read()
    for i, line in enumerate(text.splitlines(), 1):
        if "path=\"res://" in line:
            start = line.index("path=\"res://") + len("path=\"res://")
            end = line.index("\"", start)
            res = line[start:end]
            if not os.path.exists(os.path.join(ROOT, res)):
                err(f"{path}:{i}: recurso inexistente: res://{res}")


def check_png(path, expect_size=None):
    full = os.path.join(ROOT, path)
    if not os.path.exists(full):
        err(f"PNG ausente: {path}")
        return
    im = Image.open(full)
    if im.mode != "RGBA":
        err(f"{path}: modo {im.mode}, esperado RGBA")
    if expect_size and im.size != expect_size:
        err(f"{path}: tamanho {im.size}, esperado {expect_size}")
    a = np.array(im).astype(float)
    alpha = a[:, :, 3]
    opaque = alpha > 30
    if opaque.sum() < 50:
        err(f"{path}: quadro quase vazio ({int(opaque.sum())} px opacos)")
        return
    rgb = a[:, :, :3][opaque] / 255.0
    # Saturação: neon = sat alta + valor alto. Dourado antigo fica ~0.75.
    mx = rgb.max(axis=1)
    mn = rgb.min(axis=1)
    sat = np.where(mx > 0, (mx - mn) / np.maximum(mx, 1e-6), 0.0)
    neon = ((sat > 0.85) & (mx > 0.55)).mean()
    if neon > 0.01:
        err(f"{path}: {neon * 100:.1f}% de pixels neon saturados")
    # Roxo/magenta saturado fora do roxo dos Ecos (permitido só como acento).
    hues = np.array([colorsys.rgb_to_hsv(*px)[0] for px in rgb[::7]])
    sats = sat[::7]
    magenta = ((hues >= 0.75) & (hues <= 0.95) & (sats > 0.6)).mean()
    if magenta > 0.05:
        err(f"{path}: {magenta * 100:.1f}% de pixels magenta saturados")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--base", default="2db7cbe")
    args = ap.parse_args()
    changed = git_changed(args.base)
    print(f"{len(changed)} arquivos alterados desde {args.base}")
    check_forbidden(changed)
    gd_changed = [p for p in changed if p.endswith(".gd")]
    for p in gd_changed:
        check_gdscript(p)
    for p in changed:
        if p.endswith(".tscn"):
            check_tscn(p)
    for d in NEW_PNG_DIRS:
        expect = (1000, 1000) if d.endswith("vigil_statue") else None
        if d.startswith("assets/sprites/hoplite_rework"):
            expect = (96, 128)
        elif d.startswith("assets/sprites/last_herald_rework") or d.startswith("assets/sprites/vessel"):
            expect = (128, 128)
        for name in sorted(os.listdir(os.path.join(ROOT, d))):
            if name.endswith(".png"):
                check_png(os.path.join(d, name), expect)
    for f in NEW_PNG_FILES:
        check_png(f, (128, 128))
    # Referências: land/2 e rest_kneel precisam existir para player.gd.
    for res in ["assets/sprites/vessel_rework/stage_1/land/2.png",
                "assets/sprites/vessel_rework/stage_1/rest_kneel/0.png",
                "assets/sprites/vigil_statue/character_sheet.png",
                "godot/scripts/vigil_statue.gd",
                "godot/scenes/actors/vigil_statue.tscn"]:
        if not os.path.exists(os.path.join(ROOT, res)):
            err(f"referência ausente: {res}")
    # O teste de contrato do Arauto ainda exige death[3] — a troca para
    # death_kneel é do coordenador; aqui só lembramos.
    print(f"\n{len(ERRORS)} erros, {len(WARNINGS)} avisos")
    return 1 if ERRORS else 0


if __name__ == "__main__":
    sys.exit(main())
