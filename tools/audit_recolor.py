#!/usr/bin/env python3
"""Recolorizacao procedural da auditoria de assets (Echoes of Divinity).

Metodo: remapeamento de paleta por pixel (PIL). Nenhuma geometria muda:
mesmas dimensoes, mesmo alpha, mesmos tiles/sprites. A intencao e matar
os tiques de IA (ciano eletrico, roxo neon, verde saturado) sem redesenhar.

Regra de ouro do piso: o FloorPaletteShader em runtime clareia ~1.7x o
que nao e verde e mapeia verde para marrom seco. O piso e autorado no
ESPACO DE ENTRADA do shader: pedra escura na fonte (~v 0.30-0.42) para
sair clara em jogo; musgo continua verde-dominante na fonte para o
shader mapear para bronze seco. Se o shader for removido um dia, o piso
fonte ficara escuro demais - re-clarear na fonte nessa hora.

Fora deste script (edicao por IA, arquivos em
~/workspace/echoes-audit/media-out/): fundo da Nave
(gardens-fallen-colossus-framed-640.png, terco inferior refeito),
threshold (chamber-east-threshold-v1.png, arco reconstruido, ceu
removido por flood-fill) e triptico (echo-choice-stone-triptych-v1.png,
paineis 2 e 3 redesenhados, fundo branco -> preto).

Uso: python3 tools/audit_recolor.py [--dry]
"""
import colorsys
import glob
import os
import random
import sys

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DRY = "--dry" in sys.argv
rng = random.Random(20261209)


def hsv(r, g, b):
    return colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)


def lum(r, g, b):
    return 0.299 * r + 0.587 * g + 0.114 * b


def is_cyan(r, g, b, s_min=0.45, v_min=0.45):
    if max(r, g, b) - min(r, g, b) < 40:
        return False
    h, s, v = hsv(r, g, b)
    return 0.44 < h < 0.56 and s > s_min and v > v_min


def is_purple(r, g, b, s_min=0.4, v_min=0.3):
    if max(r, g, b) - min(r, g, b) < 40:
        return False
    h, s, v = hsv(r, g, b)
    return 0.70 < h < 0.88 and s > s_min and v > v_min


def is_green_dom(r, g, b):
    return g > r * 1.3 and g > b * 1.1 and g > 40


def cold_blue(r, g, b):
    """Ciano eletrico -> azul frio dessaturado, preservando luminancia."""
    v = lum(r, g, b) / 255
    if v > 0.82:
        return (236, 240, 242)
    if v > 0.62:
        return (150, 180, 196)
    if v > 0.42:
        return (110, 145, 168)
    return (66, 102, 128)


def gold_ramp(r, g, b):
    """Chama ciano -> chama dourada quente, preservando luminancia."""
    v = lum(r, g, b) / 255
    if v > 0.85:
        return (255, 216, 122)
    if v > 0.62:
        return (245, 172, 72)
    if v > 0.42:
        return (212, 122, 42)
    return (164, 82, 26)


def desat(r, g, b, keep=0.55):
    h, s, v = hsv(r, g, b)
    s *= keep
    nr, ng, nb = colorsys.hsv_to_rgb(h, s, v)
    return (round(nr * 255), round(ng * 255), round(nb * 255))


def shift_hue(r, g, b, new_h, sat_scale=1.0):
    h, s, v = hsv(r, g, b)
    nr, ng, nb = colorsys.hsv_to_rgb(new_h, min(1.0, s * sat_scale), v)
    return (round(nr * 255), round(ng * 255), round(nb * 255))


def load(path):
    return Image.open(os.path.join(ROOT, path)).convert("RGBA")


def save(im, path):
    if DRY:
        return
    im.save(os.path.join(ROOT, path))


def remap(im, fn):
    """Aplica fn(r,g,b,a) -> (r,g,b,a) em cada pixel opaco. Retorna nº alterado."""
    px = im.load()
    w, h = im.size
    n = 0
    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            if a == 0:
                continue
            out = fn(r, g, b, a)
            if out is not None and out != (r, g, b, a):
                px[x, y] = out
                n += 1
    return n


# ---------------------------------------------------------------- piso
def floor_tile():
    path = "assets/tiles/chamber-funerary-floor-v1.png"
    im = load(path)
    w, h = im.size
    px = im.load()
    # faixas de laje: cursos de 8 px de altura, juntas verticais irregulares
    # (posicoes sorteadas por curso) e rachaduras curtas dentro das lajes
    courses = {}
    for row in range(4, 12):  # y 32..96 em cursos de 8
        joints = [0]
        x = rng.randint(28, 58)
        while x < 320:
            joints.append(x)
            x += rng.randint(28, 58)
        courses[row] = joints
    slab_lum = {}
    for row in range(4, 12):
        for jx in courses[row]:
            base = rng.choice([0.30, 0.33, 0.36, 0.39, 0.31, 0.35])
            warm = rng.random() < 0.2
            slab_lum[(row, jx)] = (base, warm)
    # rachaduras: (x0, y0, dx, dy, len)
    cracks = []
    for row in range(4, 12):
        for jx in courses[row]:
            for _ in range(rng.randint(0, 2)):
                cx = jx + rng.randint(6, 30)
                cy = row * 8 + rng.randint(1, 6)
                cracks.append((cx, cy, rng.choice([-1, 1]), 1, rng.randint(3, 5)))
    n = 0
    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            if a == 0:
                continue
            # --- faixa de musgo (topo, y 24..32) ---
            if 24 <= y < 32:
                if is_green_dom(r, g, b):
                    # musgo seco: continua verde-dominante p/ o shader,
                    # mas com luminancia variada e falhado (patchy)
                    if rng.random() < 0.35:
                        px[x, y] = (0, 0, 0, 0)  # falha no musgo
                        n += 1
                        continue
                    v = rng.choice([0.28, 0.34, 0.40, 0.45])
                    px[x, y] = (round(v * 130), round(v * 255), round(v * 170), 255)
                    n += 1
                    continue
                if r > 100 and r > g * 1.5 and r > b * 1.5:  # ponto vermelho
                    px[x, y] = (88, 84, 78, 255)
                    n += 1
                    continue
                # pedra do topo vira pedra clara como o resto
                v = 0.33 + rng.uniform(-0.03, 0.03)
                px[x, y] = (round(v * 250), round(v * 255), round(v * 270), 255)
                n += 1
                continue
            # --- pedra (y 32..96) ---
            if y >= 32:
                row = y // 8
                joints = courses[row]
                # acha a laje (junta mais proxima a esquerda)
                jx = max(j for j in joints if j <= x)
                base, warm = slab_lum.get((row, jx), (0.34, False))
                v = base + rng.uniform(-0.025, 0.025)
                # junta vertical (2 px) ou horizontal (borda do curso)
                joint = (x - jx) < 2 or y % 8 == 0
                if joint:
                    v *= 0.72
                if warm:
                    nr, ng, nb = v * 262, v * 250, v * 228
                else:
                    nr, ng, nb = v * 246, v * 252, v * 272
                px[x, y] = (round(nr), round(ng), round(nb), 255)
                n += 1
    # rachaduras por cima (linhas diagonais curtas, mais escuras)
    for cx, cy, dx, dy, ln in cracks:
        for i in range(ln):
            x, y = cx + dx * i, cy + dy * i
            if 0 <= x < w and 32 <= y < h and px[x, y][3] > 0:
                r, g, b, a = px[x, y]
                px[x, y] = (round(r * 0.55), round(g * 0.55), round(b * 0.55), a)
                n += 1
    # consolida ruido em clusters limpos (poucas cores)
    im2 = im.convert("RGB").quantize(colors=64, method=Image.MEDIANCUT).convert("RGBA")
    alpha = im.split()[3]
    im2.putalpha(alpha)
    save(im2, path)
    print(f"piso: {n} px reautorados, quantizado para 64 cores")


# ---------------------------------------------------------------- sigilos
def sigils():
    # Memoria: olho roxo -> azul/turquesa (hue ~0.53)
    im = load("assets/ui/echo-memory-sigil-v1.png")
    n = remap(im, lambda r, g, b, a: (
        (*shift_hue(r, g, b, 0.53, 0.9), a) if is_purple(r, g, b, 0.3, 0.2) else None))
    save(im, "assets/ui/echo-memory-sigil-v1.png")
    print(f"sigilo memoria: {n} px roxo->azul")
    # Liberdade: asa ciano -> roxo/violeta (hue ~0.76). O arco dourado fica.
    im = load("assets/ui/echo-freedom-sigil-v1.png")
    n = remap(im, lambda r, g, b, a: (
        (*shift_hue(r, g, b, 0.76, 0.85), a) if is_cyan(r, g, b, 0.35, 0.3) else None))
    save(im, "assets/ui/echo-freedom-sigil-v1.png")
    print(f"sigilo liberdade: {n} px ciano->roxo")


# ---------------------------------------------------------------- lote
def batch():
    # Criança dos Ecos: rachaduras ciano -> azul frio
    im = load("assets/npcs/echo-child-v1.png")
    n = remap(im, lambda r, g, b, a: (
        (*cold_blue(r, g, b), a) if is_cyan(r, g, b, 0.4, 0.3) else None))
    save(im, "assets/npcs/echo-child-v1.png")
    print(f"echo-child: {n} px")

    # Hermes dash: ciano -> azul frio, dessaturar o resto do ciano
    im = load("assets/vfx/hermes-dash.png")
    n = remap(im, lambda r, g, b, a: (
        (*shift_hue(*desat(r, g, b, 0.6), 0.58), a)
        if is_cyan(r, g, b, 0.3, 0.2) else None))
    save(im, "assets/vfx/hermes-dash.png")
    print(f"hermes-dash: {n} px")

    # Harpia: pontinhos ciano -> azul frio (todos os frames)
    total = 0
    for f in glob.glob(os.path.join(ROOT, "assets/sprites/enemy_archetypes/animations/marble_harpy/*/*.png")):
        im = Image.open(f).convert("RGBA")
        total += remap(im, lambda r, g, b, a: (
            (*cold_blue(r, g, b), a) if is_cyan(r, g, b, 0.4, 0.3) else None))
        if not DRY:
            im.save(f)
    print(f"harpia: {total} px em todos os frames")

    # Kit grego: speckles ciano/roxo -> cinza (dessaturar)
    im = load("assets/props/greek-ruin-archive-kit-v1.png")
    n = remap(im, lambda r, g, b, a: (
        (*desat(r, g, b, 0.15), a)
        if (is_cyan(r, g, b, 0.4, 0.3) or is_purple(r, g, b, 0.4, 0.3)) else None))
    save(im, "assets/props/greek-ruin-archive-kit-v1.png")
    print(f"kit grego: {n} px speckles neutralizados")

    # Ruína de primeiro plano: laranja do capim -12% saturação
    im = load("assets/props/gardens-foreground-ruin-v1.png")

    def fg(r, g, b, a):
        h, s, v = hsv(r, g, b)
        if 0.03 < h < 0.13 and s > 0.45 and v > 0.35:
            return (*desat(r, g, b, 0.88), a)
        return None

    n = remap(im, fg)
    save(im, "assets/props/gardens-foreground-ruin-v1.png")
    print(f"ruina 1o plano: {n} px capim dessaturado")

    # Kit divino: anéis laranja -> apagar por REGIÃO (as elipses ocas ficam
    # acima do busto/coluna; apagar por cor atingia também as tigelas).
    # Depois, pedra +10% mais clara.
    im = load("assets/props/divine-ruin-prop-kit-v1.png")
    px = im.load()
    for (x0, x1, y0, y1) in [(186, 216, 16, 31), (193, 210, 93, 106)]:
        for y in range(y0, y1):
            for x in range(x0, x1):
                px[x, y] = (0, 0, 0, 0)
    # resto da borda inferior do anel de baixo (y 106-108)
    for y in range(106, 109):
        for x in range(195, 205):
            r, g, b, a = px[x, y]
            h, s, v = hsv(r, g, b)
            if a > 0 and 0.03 < h < 0.12 and s > 0.5 and v > 0.35:
                px[x, y] = (0, 0, 0, 0)
    n = remap(im, lambda r, g, b, a: (
        ((min(255, round(r * 1.1)), min(255, round(g * 1.1)),
          min(255, round(b * 1.1)), a)
         if (hsv(r, g, b)[1] < 0.55 and 0.08 < hsv(r, g, b)[2] < 0.75) else None)))
    save(im, "assets/props/divine-ruin-prop-kit-v1.png")
    print(f"kit divino: aneis apagados, {n} px clareados")

    # Mão-coroa: pedra +12% mais clara; musgo verde -> oliva fosco
    im = load("assets/props/chamber-severed-crown-landmark-v1.png")

    def _crown(r, g, b, a):
        if is_green_dom(r, g, b):
            v = lum(r, g, b) / 255
            return (round(74 + 20 * v), round(70 + 18 * v), round(58 + 14 * v), a)
        if lum(r, g, b) < 140:
            return (min(255, round(r * 1.12)), min(255, round(g * 1.12)),
                    min(255, round(b * 1.12)), a)
        return None

    n = remap(im, _crown)
    save(im, "assets/props/chamber-severed-crown-landmark-v1.png")
    print(f"mao-coroa: {n} px")

    # Kit de plataforma: violeta da pedra -> dessaturar (leve)
    im = load("assets/tiles/archive-platform-kit-v1.png")
    n = remap(im, lambda r, g, b, a: (
        (*desat(r, g, b, 0.7), a)
        if (0.70 < hsv(r, g, b)[0] < 0.88 and hsv(r, g, b)[1] > 0.30) else None))
    save(im, "assets/tiles/archive-platform-kit-v1.png")
    print(f"kit plataforma: {n} px")

    # Selo do juramento: musgo verde da base -> pedra (remover, nao recolorir)
    im = load("assets/props/chamber-broken-oath-seal-v1.png")
    n = remap(im, lambda r, g, b, a: (
        ((70, 72, 84, a) if is_green_dom(r, g, b) else None)))
    save(im, "assets/props/chamber-broken-oath-seal-v1.png")
    print(f"selo juramento: {n} px musgo->pedra")

    # Incensário: chama ciano -> dourada (5 frames + estático)
    # 2a passada restrita a janela da chama (x 40-90, y 50-105): sem ela,
    # o azul escuro das ferragens do corpo tambem virava dourado
    total = 0
    for f in (glob.glob(os.path.join(ROOT, "assets/props/animated/promethean-censer/idle/*.png"))
              + [os.path.join(ROOT, "assets/props/promethean-censer-weight-v1.png")]):
        im = Image.open(f).convert("RGBA")
        px = im.load()
        for y in range(im.size[1]):
            for x in range(im.size[0]):
                r, g, b, a = px[x, y]
                if a == 0:
                    continue
                if is_cyan(r, g, b, 0.4, 0.3):
                    px[x, y] = (*gold_ramp(r, g, b), a)
                    total += 1
                elif (40 <= x <= 90 and 50 <= y <= 105
                      and 0.48 < hsv(r, g, b)[0] < 0.62
                      and hsv(r, g, b)[1] > 0.3 and lum(r, g, b) < 130):
                    px[x, y] = (*gold_ramp(r, g, b), a)
                    total += 1
        if not DRY:
            im.save(f)
    print(f"incensario: {total} px chama ciano->dourado")

    # Livros: lombadas rosa/vermelhas -> couro fosco + fio de ouro
    im = load("assets/props/archive-book-piles-v1.png")
    px = im.load()
    n = 0
    for y in range(im.size[1]):
        for x in range(im.size[0]):
            r, g, b, a = px[x, y]
            if a == 0:
                continue
            h, s, v = hsv(r, g, b)
            # rosa/magenta vivo -> couro marrom
            if (0.88 < h or h < 0.02) and s > 0.45 and v > 0.25:
                px[x, y] = (122, 86, 54, 255) if v > 0.45 else (88, 58, 38, 255)
                n += 1
            # vermelho escuro -> couro escuro
            elif r > 60 and r > g * 1.8 and r > b * 1.8 and v < 0.35:
                px[x, y] = (72, 48, 32, 255)
                n += 1
    # fio de ouro: linha horizontal no meio das lombadas recoloridas
    for x in range(im.size[0]):
        r, g, b, a = px[x, 11]
        if a and (r, g, b) in ((122, 86, 54), (88, 58, 38), (72, 48, 32)):
            px[x, 11] = (186, 148, 78, 255)
    save(im, "assets/props/archive-book-piles-v1.png")
    print(f"livros: {n} px lombadas->couro + fio de ouro")


# ---------------------------------------------------------------- sentinela
def sentinel():
    path = "assets/sprites/marble_sentinel/character_sheet.png"
    im = load(path)
    table = {
        (40, 204, 223): (96, 140, 160),    # veio ciano -> fissura azul frio
        (138, 235, 241): (150, 180, 195),  # brilho da fissura
        (57, 71, 120): (70, 78, 95),       # azul escuro -> dessaturado
        (57, 120, 168): (80, 110, 130),    # azul aco -> dessaturado
        (48, 44, 46): (60, 56, 56),        # pedra escura -> marmore
        (90, 83, 83): (106, 98, 96),
        (125, 112, 113): (142, 130, 128),
        (160, 147, 142): (178, 166, 160),
        (207, 198, 184): (224, 216, 202),  # placa clara (mascara) -> marmore branco
    }
    n = remap(im, lambda r, g, b, a: (
        (*table[(r, g, b)], a) if (r, g, b) in table else None))
    save(im, path)
    print(f"sentinela: {n} px remapeados (grade 10x9 intacta, so cor)")


# ---------------------------------------------------------------- protagonista
def vessel():
    # Remapeamento global de paleta nos 102 frames
    def vessel_px(r, g, b, a):
        if is_cyan(r, g, b, 0.45, 0.45):
            return (*cold_blue(r, g, b), a)
        h, s, v = hsv(r, g, b)
        # branco-ciano do cabelo -> branco marmore
        if v > 0.85 and 0.42 < h < 0.58 and s > 0.12:
            return (233, 236, 238, a)
        if v > 0.8 and s < 0.25 and 0.45 < h < 0.6:
            return (228, 231, 233, a)
        # azul-aco do cabelo/roupa -> dessaturar 40%
        if 0.5 < h < 0.62 and 0.25 < s < 0.6 and 0.35 < v < 0.85:
            return (*desat(r, g, b, 0.6), a)
        # bronze/ouro do torso: clarear e dourar levemente
        if 0.05 < h < 0.12 and 0.35 < s < 0.75 and 0.3 < v < 0.75 and r > g > b:
            return (min(255, round(r * 1.15)), min(255, round(g * 1.12)),
                    min(255, round(b * 1.05)), a)
        return None

    total = 0
    files = sorted(glob.glob(os.path.join(ROOT, "assets/sprites/vessel_rework/stage_1/*/*.png")))
    for f in files:
        im = Image.open(f).convert("RGBA")
        total += remap(im, vessel_px)
        if not DRY:
            im.save(f)
    print(f"vaso: {total} px remapeados em {len(files)} frames")

    # Olhos: separar a faixa escura da franja em dois olhos (idle + walk)
    for f in sorted(glob.glob(os.path.join(ROOT, "assets/sprites/vessel_rework/stage_1/idle/*.png"))
                     + glob.glob(os.path.join(ROOT, "assets/sprites/vessel_rework/stage_1/walk/*.png"))):
        im = Image.open(f).convert("RGBA")
        px = im.load()
        # bbox
        xs, ys = [], []
        for y in range(128):
            for x in range(128):
                if px[x, y][3] > 0:
                    xs.append(x)
                    ys.append(y)
        if not xs:
            continue
        top, bot = min(ys), max(ys)
        head_h = (bot - top) // 3
        changed = 0
        for y in range(top + 10, top + head_h):
            # faixa escura continua >= 5 px
            x = 0
            while x < 128:
                r, g, b, a = px[x, y]
                if a > 0 and r + g + b < 200:
                    x0 = x
                    while x < 128 and px[x, y][3] > 0 and sum(px[x, y][:3]) < 200:
                        x += 1
                    run = x - x0
                    if 5 <= run <= 9:
                        # vizinhos claros dos dois lados (nao e contorno
                        # do cabelo, que tem vizinho escuro/transparente)
                        def _light(xx):
                            if xx < 0 or xx >= 128:
                                return False
                            pr, pg, pb, pa = px[xx, y]
                            return pa == 0 or sum((pr, pg, pb)) >= 200

                        if not (_light(x0 - 1) and _light(x)):
                            continue
                        # amostra de pele logo abaixo/ao lado da faixa
                        skin = None
                        for yy in range(y + 1, min(128, y + 12)):
                            for xx in range(max(0, x0 - 2), min(128, x + 5)):
                                pr, pg, pb, pa = px[xx, yy]
                                if pa > 0 and pr > 120 and pr >= pg and pr - pb > 10:
                                    skin = (pr, pg, pb, 255)
                                    break
                            if skin:
                                break
                        if skin:
                            mid = x0 + run // 2
                            for xx in (mid - 1, mid):
                                if 0 <= xx < 128:
                                    px[xx, y] = skin
                                    changed += 1
                else:
                    x += 1
        if changed and not DRY:
            im.save(f)
        if changed:
            print(f"  olhos: {os.path.basename(os.path.dirname(f))}/{os.path.basename(f)} +{changed}px")


if __name__ == "__main__":
    floor_tile()
    sigils()
    batch()
    sentinel()
    vessel()
    print("OK" if not DRY else "DRY-RUN OK")
