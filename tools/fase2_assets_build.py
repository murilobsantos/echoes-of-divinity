#!/usr/bin/env python3
"""Echoes of Divinity — Fase 2 (assets): gerador procedural de quadros.

Deriva quadros novos dos frames existentes com manipulação de pixels
(PIL + numpy), mantendo estilo e paleta da Bíblia:
  cinzas, bronze, branco mármore, dourado antigo, roxo dos Ecos,
  vermelho profundo, azul frio. Nada saturado, nada cartunesco.

Saídas (todas em assets/sprites/):
  last_herald_rework/enter/       5 quadros: ajoelhado -> ergue-se
  last_herald_rework/roar/        7 quadros: rugido (bandas 0-2/3-4/5-6)
  last_herald_rework/death_kneel/ 4 quadros: derrota canônica (só ajoelhar)
  last_herald_rework/{idle,walk}_p2/     Fase 2 sem machado (apagado + brasa dourada)
  last_herald_rework/{cleave,charge,rupture,hurt}_p2/
                                  Fase 2: lâmina de Eco dourada + ciano->dourado
  vessel_rework/stage_1/rest_kneel/ 5 quadros: ajoelhar p/ ritual de descanso
  vessel_rework/stage_1/land/2.png   quadro extra de assentamento do pouso
  hoplite_rework/{idle,walk,attack,hurt,death}/
                                  recolor: neon roxo/ciano -> bronze + dourado antigo
  vigil_statue/character_sheet.png   Estátua Vigilante (variante dourada da Sentinela)

Uso: python3 tools/fase2_assets_build.py [--only NAME ...]
Idempotente: reescreve os mesmos arquivos.
"""
import argparse
import json
import os
import sys

import numpy as np
from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SPR = os.path.join(ROOT, "assets", "sprites")
HERALD = os.path.join(SPR, "last_herald_rework")
VESSEL = os.path.join(SPR, "vessel_rework", "stage_1")

MANIFEST = {"generated": [], "notes": []}


# ---------------------------------------------------------------- util
def load(rel):
    return Image.open(os.path.join(SPR, rel)).convert("RGBA")


def save(im, rel):
    path = os.path.join(SPR, rel)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    im.save(path)
    MANIFEST["generated"].append(rel)
    return path


def alpha_bbox(im):
    a = np.array(im)[:, :, 3]
    ys, xs = np.where(a > 30)
    if len(xs) == 0:
        return None
    return int(xs.min()), int(ys.min()), int(xs.max()), int(ys.max())


def align_bottom(im, bottom_y):
    """Desloca o sprite para que a base da bbox de alfa fique em bottom_y."""
    bb = alpha_bbox(im)
    if bb is None:
        return im
    dy = bottom_y - bb[3]
    if dy == 0:
        return im
    out = Image.new("RGBA", im.size, (0, 0, 0, 0))
    out.paste(im, (0, dy), im)
    return out


def transform_about_feet(im, sy=1.0, tilt_deg=0.0, dy=0):
    """Squash vertical + inclinação com pivô nos pés (base da bbox)."""
    bb = alpha_bbox(im)
    if bb is None:
        return im.copy()
    x0, y0, x1, y1 = bb
    bottom = y1
    crop = im.crop((x0, y0, x1 + 1, y1 + 1))
    w, h = crop.size
    if sy != 1.0:
        crop = crop.resize((w, max(1, int(round(h * sy)))), Image.NEAREST)
        w, h = crop.size
    if tilt_deg != 0.0:
        crop = crop.rotate(tilt_deg, resample=Image.NEAREST, expand=True,
                           center=(w // 2, h - 1))
    out = Image.new("RGBA", im.size, (0, 0, 0, 0))
    px = x0 + ((x1 + 1 - x0) - crop.size[0]) // 2
    py = bottom + 1 + dy - crop.size[1]
    out.paste(crop, (px, py), crop)
    return align_bottom(out, bottom)


def gold_from_lum(lum):
    """Dourado antigo preservando luminosidade (paleta da Bíblia)."""
    r = np.clip(lum * 1.12, 0, 255)
    g = np.clip(lum * 0.78, 0, 255)
    b = np.clip(lum * 0.38, 0, 255)
    return r, g, b


def cyan_to_gold(im, soften=0.0):
    """Recolore pixels ciano/azulados para dourado antigo (Eco da Ordem).

    `soften` mistura o resultado com o cinza da luminosidade (0..1) — usado
    nos quadros de ruptura, que já são clarões de energia.
    """
    a = np.array(im).astype(np.float32)
    rgb = a[:, :, :3]
    alpha = a[:, :, 3]
    r, g, b = rgb[:, :, 0], rgb[:, :, 1], rgb[:, :, 2]
    lum = (r + g + b) / 3.0
    cyan = (alpha > 30) & ((b - r) > 25) & ((g - r) > 8) & (b > 70)
    gr, gg, gb = gold_from_lum(lum)
    if soften > 0.0:
        gr = gr * (1.0 - soften) + lum * soften
        gg = gg * (1.0 - soften) + lum * soften
        gb = gb * (1.0 - soften) + lum * soften
    rgb[:, :, 0] = np.where(cyan, gr, r)
    rgb[:, :, 1] = np.where(cyan, gg, g)
    rgb[:, :, 2] = np.where(cyan, gb, b)
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), "RGBA")


def blade_mask(im):
    """Pixels de lâmina: claros ou brilho ciano."""
    a = np.array(im).astype(int)
    r, g, b = a[:, :, 0], a[:, :, 1], a[:, :, 2]
    lum = (r + g + b) // 3
    return ((lum >= 135) | ((b > 110) & (g > 100) & (r < 120) & ((b - r) > 25))) & (a[:, :, 3] > 30)


def blade_box(im):
    """BBox da lâmina à direita do torso (exclui chifres, y<38)."""
    m = blade_mask(im)
    m[:38, :] = False
    m[:, :86] = False
    ys, xs = np.where(m)
    if len(xs) == 0:
        return None
    x0, x1 = int(xs.min()), int(xs.max())
    y0, y1 = int(ys.min()), int(ys.max())
    return (max(0, x0 - 2), max(0, y0 - 2), min(127, x1 + 2), min(127, y1 + 2))


def gold_blade(im, box):
    """Dentro da caixa, transforma a lâmina de aço em lâmina de Eco dourada.

    Mantém contornos pretos e a forma exata — a leitura do golpe (alcance e
    timing) não muda; só a natureza da arma muda (Bíblia Vol. XXII, Cap. 15:
    na Fase 2 ele luta com o Eco, não com a arma).
    """
    a = np.array(im).astype(np.float32)
    rgb = a[:, :, :3]
    alpha = a[:, :, 3]
    x0, y0, x1, y1 = box
    sub = rgb[y0:y1 + 1, x0:x1 + 1]
    sub_a = alpha[y0:y1 + 1, x0:x1 + 1]
    lum = sub.sum(axis=2) / 3.0
    gr, gg, gb = gold_from_lum(lum)
    # Ouro mais vivo na lâmina do que nos acentos do corpo.
    gr = np.clip(gr * 1.08, 0, 255)
    gg = np.clip(gg * 1.05, 0, 255)
    paint = (sub_a > 30) & (lum >= 45)
    sub[:, :, 0] = np.where(paint, gr, sub[:, :, 0])
    sub[:, :, 1] = np.where(paint, gg, sub[:, :, 1])
    sub[:, :, 2] = np.where(paint, gb, sub[:, :, 2])
    rgb[y0:y1 + 1, x0:x1 + 1] = sub
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), "RGBA")


def erase_box(im, box):
    a = np.array(im)
    x0, y0, x1, y1 = box
    a[y0:y1 + 1, x0:x1 + 1, 3] = 0
    return Image.fromarray(a, "RGBA")


def erase_ghost(im, box, lum_max=150, b_minus_r=-5):
    """Apaga o machado-fantasma (cinza-azulado frio e escuro) dentro da caixa.

    Seletivo: o braço e o punho são marrons quentes e sobrevivem mesmo quando
    a caixa os toca; só o aço frio do machado some, deixando o cabo na mão.
    """
    a = np.array(im).astype(int)
    x0, y0, x1, y1 = box
    sub = a[y0:y1 + 1, x0:x1 + 1]
    r, g, b = sub[:, :, 0], sub[:, :, 1], sub[:, :, 2]
    lum = (r + g + b) // 3
    ghost = (sub[:, :, 3] > 30) & (lum >= 35) & (lum <= lum_max) & ((b - r) >= b_minus_r)
    sub[:, :, 3] = np.where(ghost, 0, sub[:, :, 3])
    a[y0:y1 + 1, x0:x1 + 1] = sub
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), "RGBA")


def erase_strip(im, box):
    """Apaga tudo na faixa (usar só onde não há corpo — ex.: borda do machado)."""
    a = np.array(im)
    x0, y0, x1, y1 = box
    a[y0:y1 + 1, x0:x1 + 1, 3] = 0
    return Image.fromarray(a, "RGBA")


def gold_ember(im, cx, cy, radius=5):
    """Brilho dourado pequeno no punho: o Eco na mão sem o machado."""
    ov = Image.new("RGBA", im.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(ov)
    for r in range(radius, 0, -1):
        alpha = int(150 * (1.0 - r / (radius + 1)) + 40)
        d.ellipse([cx - r, cy - r, cx + r, cy + r],
                  fill=(255, 196, 90, alpha))
    d.ellipse([cx - 1, cy - 1, cx + 1, cy + 1], fill=(255, 226, 150, 255))
    out = im.copy()
    out.alpha_composite(ov)
    return out


def cyan_centroid(im):
    a = np.array(im).astype(int)
    r, g, b = a[:, :, 0], a[:, :, 1], a[:, :, 2]
    m = (a[:, :, 3] > 30) & ((b - r) > 25) & (b > 70)
    ys, xs = np.where(m)
    if len(xs) == 0:
        return None
    return int(xs.mean()), int(ys.mean())


# ---------------------------------------------------------------- herald
def build_herald_enter():
    """Ajoelhado -> ergue-se (Bíblia Vol. XIV, Cap. 17)."""
    idle0 = load("last_herald_rework/idle/0.png")
    bb = alpha_bbox(idle0)
    bottom = bb[3]
    death1 = load("last_herald_rework/death/1.png")
    death0 = load("last_herald_rework/death/0.png")
    frames = [
        align_bottom(death1, bottom),                    # 0: ajoelhado, cabeça baixa
        align_bottom(death0, bottom),                    # 1: ajoelhado, começa a erguer
        transform_about_feet(idle0, sy=0.90, tilt_deg=4.0),   # 2: meio erguido
        transform_about_feet(idle0, sy=0.96, tilt_deg=2.0),   # 3: quase em pé
        idle0,                                           # 4: em pé
    ]
    for i, f in enumerate(frames):
        save(f, f"last_herald_rework/enter/{i}.png")


def build_herald_roar():
    """Rugido em 7 quadros; bandas existentes: startup 0-2, active 3-4, recovery 5-6."""
    idle = [load(f"last_herald_rework/idle/{i}.png") for i in range(4)]
    bb = alpha_bbox(idle[0])
    bottom = bb[3]
    spec = [
        (idle[0], 1.00, 0.0, False),
        (idle[1], 1.02, 3.0, False),
        (idle[2], 1.04, 5.0, False),
        (idle[2], 1.06, 7.0, True),   # active: peito dourado, cabeça erguida
        (idle[3], 1.05, 6.0, True),
        (idle[1], 1.02, 3.0, False),
        (idle[0], 1.00, 0.0, False),
    ]
    for i, (src, sy, tilt, gold) in enumerate(spec):
        f = transform_about_feet(src, sy=sy, tilt_deg=tilt)
        if gold:
            f = cyan_to_gold(f)
        f = align_bottom(f, bottom)
        save(f, f"last_herald_rework/roar/{i}.png")


def build_herald_death_kneel():
    """Derrota canônica: para, põe a arma no chão, ajoelha — sem colapso."""
    idle0 = load("last_herald_rework/idle/0.png")
    bb = alpha_bbox(idle0)
    bottom = bb[3]
    d0 = load("last_herald_rework/death/0.png")
    d1 = load("last_herald_rework/death/1.png")
    d2 = load("last_herald_rework/death/2.png")
    last = d2.copy()
    c = cyan_centroid(d2)
    if c is not None:
        # O Eco abandona o corpo: brilho dourado no peito no quadro final.
        last = gold_ember(last, c[0], c[1], radius=7)
    frames = [
        align_bottom(idle0, bottom),  # 0: para, olha
        align_bottom(d0, bottom),     # 1: ajoelha, arma no chão
        align_bottom(d1, bottom),     # 2: ajoelha mais fundo
        align_bottom(last, bottom),   # 3: ajoelhado, Eco deixando o corpo
    ]
    for i, f in enumerate(frames):
        save(f, f"last_herald_rework/death_kneel/{i}.png")


def build_herald_phase2():
    """Fase 2 (Avatar da Ordem): sem machado de aço, dourado no lugar do ciano.

    A caixa da lâmina é medida no quadro ORIGINAL: o recolor ciano->dourado
    escurece os brilhos e quebraria a detecção se viesse antes.
    """
    empties = []
    # Envelope fixo do machado em repouso (idle/walk): a cabeça de aço fica
    # à direita do torso; o borrão de movimento do walk vive na mesma faixa.
    GHOST_BOX = {"idle": (93, 44, 119, 92), "walk": (90, 42, 121, 94)}
    for anim, mode in [("idle", "erase"), ("walk", "erase"),
                       ("cleave", "blade"), ("charge", "blade"),
                       ("rupture", "blade"), ("hurt", "blade")]:
        srcs = sorted(os.listdir(os.path.join(HERALD, anim)))
        srcs = [s for s in srcs if s.endswith(".png")]
        for name in srcs:
            im = load(f"last_herald_rework/{anim}/{name}")
            box = blade_box(im)
            im = cyan_to_gold(im, soften=0.2 if anim == "rupture" else 0.0)
            if mode == "erase":
                fixed = GHOST_BOX[anim]
                union = fixed if box is None else (
                    min(fixed[0], box[0]), min(fixed[1], box[1]),
                    max(fixed[2], box[2]), max(fixed[3], box[3]))
                out = erase_ghost(im, union, lum_max=170, b_minus_r=-10)
                if anim == "idle":
                    # A borda quente da cabeça do machado (x>=99) não tem corpo.
                    out = erase_strip(out, (99, 42, 124, 92))
                if anim == "walk":
                    # Borrão do machado atrás do corpo nos quadros finais do
                    # ciclo: apaga só a parte solta à esquerda (o bracelete
                    # começa em x=34 e fica fora da caixa).
                    out = erase_ghost(out, (0, 74, 33, 94), lum_max=170, b_minus_r=-10)
                # Brasa dourada no punho, na base da caixa apagada.
                out = gold_ember(out, union[0] + 4, union[3] - 8, radius=4)
            else:
                if box is None:
                    empties.append(f"{anim}/{name} (sem lâmina detectada)")
                    out = im
                else:
                    out = gold_blade(im, box)
            save(out, f"last_herald_rework/{anim}_p2/{name}")
    if empties:
        MANIFEST["notes"].append("phase2 sem lâmina detectada: " + "; ".join(empties))


# ---------------------------------------------------------------- vessel
def build_vessel_rest_kneel():
    """Ajoelhar para o ritual de descanso (Bíblia §6.4). Derivado do idle."""
    idle0 = load("vessel_rework/stage_1/idle/0.png")
    bb = alpha_bbox(idle0)
    bottom = bb[3]
    spec = [
        (1.00, 0.0),
        (0.94, 2.0),
        (0.86, 4.0),
        (0.80, 5.0),
        (0.78, 6.0),
    ]
    for i, (sy, tilt) in enumerate(spec):
        f = transform_about_feet(idle0, sy=sy, tilt_deg=tilt)
        f = align_bottom(f, bottom)
        save(f, f"vessel_rework/stage_1/rest_kneel/{i}.png")


def build_vessel_land_extra():
    """Terceiro quadro do pouso: saída do agachamento para o idle."""
    idle0 = load("vessel_rework/stage_1/idle/0.png")
    bb = alpha_bbox(idle0)
    f = transform_about_feet(idle0, sy=0.92, tilt_deg=1.0)
    f = align_bottom(f, bb[3])
    save(f, "vessel_rework/stage_1/land/2.png")


# ---------------------------------------------------------------- hoplite
def recolor_hoplite(im):
    """Neon roxo/ciano -> bronze + dourado antigo (paleta da Bíblia).

    Roxo saturado (escudo/armadura) vira bronze acinzentado; ciano neon
    (rachaduras) vira dourado antigo. Luminosidade preservada.
    """
    a = np.array(im).astype(np.float32)
    rgb = a[:, :, :3] / 255.0
    alpha = a[:, :, 3]
    r, g, b = rgb[:, :, 0], rgb[:, :, 1], rgb[:, :, 2]
    mx = rgb.max(axis=2)
    mn = rgb.min(axis=2)
    chroma = mx - mn
    lum = (r + g + b) / 3.0
    # Matiz aproximada via setor do canal máximo.
    hue = np.zeros_like(mx)
    # R máximo -> matiz ~0 ou ~1; G máximo -> ~0.33; B máximo -> ~0.66.
    rmax = (mx == r) & (chroma > 0.001)
    gmax = (mx == g) & (chroma > 0.001)
    bmax = (mx == b) & (chroma > 0.001)
    hue = np.where(rmax, np.where(g >= b, (g - b) / np.maximum(chroma, 1e-6) / 6.0,
                                  1.0 - (b - g) / np.maximum(chroma, 1e-6) / 6.0), hue)
    hue = np.where(gmax, (b - r) / np.maximum(chroma, 1e-6) / 6.0 + 1.0 / 3.0, hue)
    hue = np.where(bmax, (r - g) / np.maximum(chroma, 1e-6) / 6.0 + 2.0 / 3.0, hue)
    hue = hue % 1.0
    sat = np.where(mx > 0, chroma / np.maximum(mx, 1e-6), 0.0)
    opaque = alpha > 30
    # Roxo/magenta (0.72-0.92) -> bronze (0.09), saturação cai para 0.35x.
    purple = opaque & (hue >= 0.70) & (hue <= 0.93) & (sat > 0.25)
    # Ciano (0.45-0.56) saturado -> dourado antigo (0.12).
    cyan = opaque & (hue >= 0.44) & (hue <= 0.57) & (sat > 0.35)
    # Neon residual: qualquer saturação > 0.8 fora dos dourados vira 0.8.
    new_hue = np.where(purple, 0.09, hue)
    new_hue = np.where(cyan, 0.12, new_hue)
    new_sat = np.where(purple, sat * 0.35, sat)
    new_sat = np.where(cyan, np.clip(sat * 0.85, 0.0, 0.75), new_sat)
    new_sat = np.where(opaque & (new_hue < 0.05) | (opaque & (new_hue > 0.95)),
                       new_sat, new_sat)
    # Reconstrói RGB a partir de HSV (lum preservada via mx).
    h6 = (new_hue * 6.0) % 6.0
    sector = np.floor(h6).astype(int)
    frac = h6 - sector
    v = mx
    p = v * (1.0 - new_sat)
    q = v * (1.0 - new_sat * frac)
    t = v * (1.0 - new_sat * (1.0 - frac))
    nr = np.select([sector == 0, sector == 1, sector == 2, sector == 3,
                    sector == 4, sector == 5], [v, q, p, p, t, v], default=v)
    ng = np.select([sector == 0, sector == 1, sector == 2, sector == 3,
                    sector == 4, sector == 5], [t, v, v, q, p, p], default=v)
    nb = np.select([sector == 0, sector == 1, sector == 2, sector == 3,
                    sector == 4, sector == 5], [p, p, t, v, v, q], default=v)
    # Só pixels alterados (roxo/ciano) recebem o novo RGB; resto intacto.
    changed = purple | cyan
    rgb[:, :, 0] = np.where(changed, nr, r)
    rgb[:, :, 1] = np.where(changed, ng, g)
    rgb[:, :, 2] = np.where(changed, nb, b)
    a[:, :, :3] = rgb * 255.0
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), "RGBA")


def build_hoplite_rework():
    base = os.path.join(SPR, "hoplite")
    for anim in ["idle", "walk", "attack", "hurt", "death"]:
        for name in sorted(os.listdir(os.path.join(base, anim))):
            if not name.endswith(".png"):
                continue
            im = Image.open(os.path.join(base, anim, name)).convert("RGBA")
            save(recolor_hoplite(im), f"hoplite_rework/{anim}/{name}")


# ---------------------------------------------------------------- vigil statue (item 5)
def build_vigil_statue():
    """Estátua Vigilante: variante dourada da Sentinela de Mármore.

    Mesma folha 1000x1000 (células 100x100, linhas 0-2 usadas pela Sentinela),
    ciano do núcleo -> dourado antigo; cinzas levemente aquecidos.
    """
    src = Image.open(os.path.join(SPR, "marble_sentinel", "character_sheet.png")).convert("RGBA")
    out = cyan_to_gold(src)
    save(out, "vigil_statue/character_sheet.png")


BUILDERS = {
    "herald_enter": build_herald_enter,
    "herald_roar": build_herald_roar,
    "herald_death_kneel": build_herald_death_kneel,
    "herald_phase2": build_herald_phase2,
    "vessel_rest_kneel": build_vessel_rest_kneel,
    "vessel_land": build_vessel_land_extra,
    "hoplite_rework": build_hoplite_rework,
    "vigil_statue": build_vigil_statue,
}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--only", nargs="*", choices=list(BUILDERS))
    args = ap.parse_args()
    names = args.only or list(BUILDERS)
    for name in names:
        print("building", name)
        BUILDERS[name]()
    manifest_path = os.path.join(ROOT, "tools", "fase2_assets_manifest.json")
    with open(manifest_path, "w", encoding="utf-8") as fh:
        json.dump(MANIFEST, fh, indent=2, ensure_ascii=False)
    print(f"{len(MANIFEST['generated'])} arquivos gerados")
    for note in MANIFEST["notes"]:
        print("NOTA:", note)


if __name__ == "__main__":
    main()
