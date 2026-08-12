#!/usr/bin/env python3
"""Analisa telemetria local de playtest sem substituir julgamento humano."""

from __future__ import annotations

import argparse
import json
import os
import sys
from collections import Counter
from dataclasses import dataclass, field
from pathlib import Path
from typing import Any, Iterable


SCHEMA_ATUAL = 4
SCHEMAS_SUPORTADOS = {3, SCHEMA_ATUAL}
CHAVES_RUNTIME_PERMITIDAS = {"godot", "os", "renderer", "viewport"}
CHAVES_DESEMPENHO = {
    "observed_frames",
    "average_frame_ms",
    "worst_frame_ms",
    "frames_over_20_ms",
    "frames_over_33_3_ms",
    "frames_over_50_ms",
    "interruptions_over_250_ms",
}
CHAVES_SENSIVEIS = {
    "account",
    "address",
    "authorization",
    "email",
    "hostname",
    "ip",
    "name",
    "path",
    "token",
    "username",
}
EVENTOS_MARCO = {
    "archive_decision",
    "boss_defeated",
    "checkpoint_saved",
    "collectible_found",
    "echo_selected",
    "relic_purchased",
    "room_entered",
    "room_transition",
    "upgrade_purchased",
    "vessel_stage_changed",
}


@dataclass
class Diagnostico:
    erros: list[str] = field(default_factory=list)
    avisos: list[str] = field(default_factory=list)
    sinais: list[str] = field(default_factory=list)
    metricas: dict[str, Any] = field(default_factory=dict)

    @property
    def valido(self) -> bool:
        return not self.erros


def _numero(value: Any) -> bool:
    return isinstance(value, (int, float)) and not isinstance(value, bool)


def _contador(value: Any, campo: str, diagnostico: Diagnostico) -> dict[str, int]:
    if not isinstance(value, dict):
        diagnostico.erros.append(f"{campo} deve ser um objeto de contadores.")
        return {}
    resultado: dict[str, int] = {}
    for chave, quantidade in value.items():
        if not isinstance(chave, str) or not isinstance(quantidade, int) or isinstance(quantidade, bool) or quantidade < 0:
            diagnostico.erros.append(f"{campo}.{chave} deve ser um inteiro não negativo.")
            continue
        resultado[chave] = quantidade
    return resultado


def _encontrar_chaves_sensiveis(value: Any, caminho: str = "raiz") -> list[str]:
    encontrados: list[str] = []
    if isinstance(value, dict):
        for chave, filho in value.items():
            chave_texto = str(chave)
            caminho_filho = f"{caminho}.{chave_texto}"
            if chave_texto.casefold() in CHAVES_SENSIVEIS:
                encontrados.append(caminho_filho)
            encontrados.extend(_encontrar_chaves_sensiveis(filho, caminho_filho))
    elif isinstance(value, list):
        for indice, filho in enumerate(value):
            encontrados.extend(_encontrar_chaves_sensiveis(filho, f"{caminho}[{indice}]"))
    return encontrados


def _percentual(parte: float, total: float) -> float | None:
    return None if total <= 0 else parte * 100.0 / total


def _formatar_percentual(valor: float | None) -> str:
    return "sem amostra" if valor is None else f"{valor:.1f}%"


def _desempenho(value: Any, obrigatorio: bool, diagnostico: Diagnostico) -> dict[str, int | float]:
    vazio: dict[str, int | float] = {
        "observed_frames": 0,
        "average_frame_ms": 0.0,
        "worst_frame_ms": 0.0,
        "frames_over_20_ms": 0,
        "frames_over_33_3_ms": 0,
        "frames_over_50_ms": 0,
        "interruptions_over_250_ms": 0,
    }
    if value is None:
        if obrigatorio:
            diagnostico.erros.append("performance é obrigatório no schema 4.")
        else:
            diagnostico.avisos.append("Sessão legada sem frame pacing; desempenho não pode ser avaliado.")
        return vazio
    if not isinstance(value, dict):
        diagnostico.erros.append("performance deve ser um objeto.")
        return vazio
    extras = sorted(set(value) - CHAVES_DESEMPENHO)
    ausentes = sorted(CHAVES_DESEMPENHO - set(value))
    if extras:
        diagnostico.erros.append("performance contém campos desconhecidos: " + ", ".join(extras) + ".")
    if ausentes:
        diagnostico.erros.append("performance não contém: " + ", ".join(ausentes) + ".")

    resultado = vazio.copy()
    for campo in (
        "observed_frames",
        "frames_over_20_ms",
        "frames_over_33_3_ms",
        "frames_over_50_ms",
        "interruptions_over_250_ms",
    ):
        valor = value.get(campo)
        if not isinstance(valor, int) or isinstance(valor, bool) or valor < 0:
            diagnostico.erros.append(f"performance.{campo} deve ser um inteiro não negativo.")
        else:
            resultado[campo] = valor
    for campo in ("average_frame_ms", "worst_frame_ms"):
        valor = value.get(campo)
        if not _numero(valor) or valor < 0:
            diagnostico.erros.append(f"performance.{campo} deve ser um número não negativo.")
        else:
            resultado[campo] = float(valor)

    quadros = int(resultado["observed_frames"])
    acima_20 = int(resultado["frames_over_20_ms"])
    acima_33 = int(resultado["frames_over_33_3_ms"])
    acima_50 = int(resultado["frames_over_50_ms"])
    if not 0 <= acima_50 <= acima_33 <= acima_20 <= quadros:
        diagnostico.erros.append("Contadores de frame pacing não são monotônicos ou excedem observed_frames.")
    media = float(resultado["average_frame_ms"])
    pior = float(resultado["worst_frame_ms"])
    if (quadros == 0 and (media > 0.0 or pior > 0.0)) or (quadros > 0 and (media <= 0.0 or pior < media)):
        diagnostico.erros.append("Média/pior frame são incompatíveis com observed_frames.")
    return resultado


def analisar_sessao(sessao: Any) -> Diagnostico:
    diagnostico = Diagnostico()
    if not isinstance(sessao, dict):
        diagnostico.erros.append("A raiz do arquivo deve ser um objeto JSON.")
        return diagnostico

    schema = sessao.get("schema")
    if not isinstance(schema, int) or isinstance(schema, bool) or schema not in SCHEMAS_SUPORTADOS:
        diagnostico.erros.append(
            f"Schema incompatível: esperados {sorted(SCHEMAS_SUPORTADOS)}, recebido {schema!r}."
        )

    campos_listas = ("rooms", "route_samples", "events")
    for campo in campos_listas:
        if not isinstance(sessao.get(campo), list):
            diagnostico.erros.append(f"{campo} deve ser uma lista.")

    campos_numericos = (
        "started_unix",
        "duration_seconds",
        "distance_travelled",
        "deaths",
        "damage_taken",
        "hesitations",
    )
    for campo in campos_numericos:
        valor = sessao.get(campo)
        if not _numero(valor) or valor < 0:
            diagnostico.erros.append(f"{campo} deve ser um número não negativo.")

    runtime = sessao.get("runtime")
    if not isinstance(runtime, dict):
        diagnostico.erros.append("runtime deve ser um objeto.")
    else:
        extras = sorted(set(runtime) - CHAVES_RUNTIME_PERMITIDAS)
        ausentes = sorted(CHAVES_RUNTIME_PERMITIDAS - set(runtime))
        if extras:
            diagnostico.erros.append("runtime contém campos fora da allowlist: " + ", ".join(extras) + ".")
        if ausentes:
            diagnostico.erros.append("runtime não contém: " + ", ".join(ausentes) + ".")

    desempenho = _desempenho(sessao.get("performance"), schema == SCHEMA_ATUAL, diagnostico)

    sensiveis = _encontrar_chaves_sensiveis(sessao)
    if sensiveis:
        diagnostico.erros.append("Campos potencialmente sensíveis encontrados: " + ", ".join(sensiveis) + ".")

    room_times_raw = sessao.get("room_time_seconds")
    room_times: dict[str, float] = {}
    if not isinstance(room_times_raw, dict):
        diagnostico.erros.append("room_time_seconds deve ser um objeto.")
    else:
        for sala, tempo in room_times_raw.items():
            if not isinstance(sala, str) or not _numero(tempo) or tempo < 0:
                diagnostico.erros.append(f"room_time_seconds.{sala} deve ser um número não negativo.")
            else:
                room_times[sala] = float(tempo)

    deaths_by_room = _contador(sessao.get("deaths_by_room"), "deaths_by_room", diagnostico)
    damage_by_attack = _contador(sessao.get("damage_by_attack"), "damage_by_attack", diagnostico)
    action_counts = _contador(sessao.get("action_counts"), "action_counts", diagnostico)
    echo_uses = _contador(sessao.get("echo_uses"), "echo_uses", diagnostico)
    echo_hits = _contador(sessao.get("echo_hits"), "echo_hits", diagnostico)

    eventos = sessao.get("events") if isinstance(sessao.get("events"), list) else []
    duracao = float(sessao.get("duration_seconds", 0.0)) if _numero(sessao.get("duration_seconds")) else 0.0
    ultimo_tempo = -1.0
    tipos_eventos: Counter[str] = Counter()
    marcos: list[dict[str, Any]] = []
    for indice, evento in enumerate(eventos):
        if not isinstance(evento, dict):
            diagnostico.erros.append(f"events[{indice}] deve ser um objeto.")
            continue
        tipo = evento.get("type")
        instante = evento.get("at")
        if not isinstance(tipo, str) or not tipo:
            diagnostico.erros.append(f"events[{indice}].type deve ser texto não vazio.")
            continue
        if not _numero(instante) or instante < 0:
            diagnostico.erros.append(f"events[{indice}].at deve ser um número não negativo.")
            continue
        instante_float = float(instante)
        if instante_float + 0.001 < ultimo_tempo:
            diagnostico.erros.append(f"events[{indice}] está fora de ordem cronológica.")
        if instante_float > duracao + 0.2:
            diagnostico.avisos.append(f"events[{indice}] ocorre após a duração persistida da sessão.")
        ultimo_tempo = max(ultimo_tempo, instante_float)
        tipos_eventos[tipo] += 1
        if tipo in EVENTOS_MARCO:
            marcos.append(evento)

    route_samples = sessao.get("route_samples") if isinstance(sessao.get("route_samples"), list) else []
    for indice, amostra in enumerate(route_samples):
        if not isinstance(amostra, dict):
            diagnostico.erros.append(f"route_samples[{indice}] deve ser um objeto.")
            continue
        posicao = amostra.get("position")
        if (
            not isinstance(amostra.get("room"), str)
            or not _numero(amostra.get("at"))
            or not isinstance(posicao, list)
            or len(posicao) != 2
            or not all(_numero(eixo) for eixo in posicao)
        ):
            diagnostico.erros.append(f"route_samples[{indice}] possui formato inválido.")

    total_mortes = int(sessao.get("deaths", 0)) if isinstance(sessao.get("deaths"), int) else 0
    if sum(deaths_by_room.values()) != total_mortes:
        diagnostico.avisos.append("A soma de deaths_by_room diverge de deaths.")
    dano_total = int(sessao.get("damage_taken", 0)) if isinstance(sessao.get("damage_taken"), int) else 0
    if sum(damage_by_attack.values()) != dano_total:
        diagnostico.avisos.append("A soma de damage_by_attack diverge de damage_taken.")

    ataques = sum(
        quantidade
        for nome, quantidade in action_counts.items()
        if nome.startswith("attack_") and nome != "attack_hit"
    )
    acertos = action_counts.get("attack_hit", 0)
    taxa_ataque = _percentual(acertos, ataques)
    usos_eco = sum(echo_uses.values())
    acertos_eco = sum(echo_hits.values())
    taxa_eco = _percentual(acertos_eco, usos_eco)
    quadros_observados = int(desempenho["observed_frames"])
    media_frame_ms = float(desempenho["average_frame_ms"])
    taxa_acima_20 = _percentual(int(desempenho["frames_over_20_ms"]), quadros_observados)
    taxa_acima_33 = _percentual(int(desempenho["frames_over_33_3_ms"]), quadros_observados)
    taxa_acima_50 = _percentual(int(desempenho["frames_over_50_ms"]), quadros_observados)

    salas_visitadas = []
    for entrada in sessao.get("rooms", []) if isinstance(sessao.get("rooms"), list) else []:
        if isinstance(entrada, dict) and isinstance(entrada.get("room"), str):
            sala = entrada["room"]
            if sala not in salas_visitadas:
                salas_visitadas.append(sala)

    diagnostico.metricas = {
        "duracao_segundos": duracao,
        "salas_visitadas": salas_visitadas,
        "tempo_por_sala": dict(sorted(room_times.items(), key=lambda item: (-item[1], item[0]))),
        "amostras_rota": len(route_samples),
        "distancia": float(sessao.get("distance_travelled", 0.0)) if _numero(sessao.get("distance_travelled")) else 0.0,
        "eventos": len(eventos),
        "tipos_eventos": dict(sorted(tipos_eventos.items())),
        "mortes": total_mortes,
        "mortes_por_sala": dict(sorted(deaths_by_room.items(), key=lambda item: (-item[1], item[0]))),
        "dano_recebido": dano_total,
        "dano_por_ataque": dict(sorted(damage_by_attack.items(), key=lambda item: (-item[1], item[0]))),
        "hesitacoes": int(sessao.get("hesitations", 0)) if isinstance(sessao.get("hesitations"), int) else 0,
        "ataques": ataques,
        "acertos_ataque": acertos,
        "taxa_contato_ataque": taxa_ataque,
        "usos_eco": usos_eco,
        "acertos_eco": acertos_eco,
        "taxa_contato_eco": taxa_eco,
        "ecos": {
            eco: {"usos": usos, "acertos": echo_hits.get(eco, 0), "taxa": _percentual(echo_hits.get(eco, 0), usos)}
            for eco, usos in sorted(echo_uses.items())
        },
        "marcos": marcos,
        "chefe_derrotado": tipos_eventos.get("boss_defeated", 0) > 0,
        "desempenho": {
            "quadros_observados": quadros_observados,
            "media_frame_ms": media_frame_ms,
            "fps_equivalente": None if media_frame_ms <= 0.0 else 1000.0 / media_frame_ms,
            "pior_frame_ms": float(desempenho["worst_frame_ms"]),
            "quadros_acima_20_ms": int(desempenho["frames_over_20_ms"]),
            "quadros_acima_33_3_ms": int(desempenho["frames_over_33_3_ms"]),
            "quadros_acima_50_ms": int(desempenho["frames_over_50_ms"]),
            "taxa_acima_20_ms": taxa_acima_20,
            "taxa_acima_33_3_ms": taxa_acima_33,
            "taxa_acima_50_ms": taxa_acima_50,
            "interrupcoes_acima_250_ms": int(desempenho["interruptions_over_250_ms"]),
        },
    }

    if not salas_visitadas:
        diagnostico.sinais.append("Sessão sem sala visitada; não há cobertura jogável para revisar.")
    if duracao < 120.0:
        diagnostico.sinais.append("Sessão inferior a 2 minutos; tratar como smoke, não como playtest completo.")
    if room_times and duracao >= 120.0:
        sala_lenta, maior_tempo = max(room_times.items(), key=lambda item: item[1])
        concentracao = _percentual(maior_tempo, sum(room_times.values()))
        if concentracao is not None and concentracao >= 50.0:
            diagnostico.sinais.append(
                f"{sala_lenta} concentrou {concentracao:.1f}% do tempo registrado; revisar vídeo e intenção do jogador."
            )
    if total_mortes > 0 and deaths_by_room:
        sala_morte, mortes = max(deaths_by_room.items(), key=lambda item: item[1])
        concentracao = _percentual(mortes, total_mortes)
        if total_mortes >= 2 and concentracao is not None and concentracao >= 60.0:
            diagnostico.sinais.append(
                f"{sala_morte} concentrou {mortes}/{total_mortes} mortes; conferir leitura, checkpoint e curva do encontro."
            )
    if dano_total >= 10 and damage_by_attack:
        ataque, dano = max(damage_by_attack.items(), key=lambda item: item[1])
        concentracao = _percentual(dano, dano_total)
        if concentracao is not None and concentracao >= 60.0:
            diagnostico.sinais.append(
                f"{ataque} respondeu por {concentracao:.1f}% do dano; cruzar com telegraph e causa declarada."
            )
    if damage_by_attack.get("unknown", 0) > 0:
        diagnostico.sinais.append("Há dano sem causa semântica; corrigir instrumentação antes de concluir sobre legibilidade.")
    if ataques >= 8 and taxa_ataque is not None and taxa_ataque < 25.0:
        diagnostico.sinais.append(
            f"Contato de ataque foi {_formatar_percentual(taxa_ataque)} em {ataques} intenções; revisar alcance, timing e comportamento observado."
        )
    for eco, dados in diagnostico.metricas["ecos"].items():
        if dados["usos"] >= 3 and dados["acertos"] == 0:
            diagnostico.sinais.append(
                f"Eco {eco} teve {dados['usos']} usos e nenhum contato; confirmar se eram usos de mobilidade/exploração."
            )
    hesitacoes = diagnostico.metricas["hesitacoes"]
    if duracao >= 300.0 and hesitacoes * 600.0 / duracao >= 4.0:
        diagnostico.sinais.append(
            f"Foram registradas {hesitacoes} hesitações ({hesitacoes * 600.0 / duracao:.1f} por 10 min); localizar no vídeo/rota."
        )
    if not diagnostico.metricas["chefe_derrotado"]:
        diagnostico.sinais.append("Não há marcador boss_defeated; registrar se a sessão terminou, falhou ou foi interrompida.")
    desempenho_metrica = diagnostico.metricas["desempenho"]
    if desempenho_metrica["quadros_observados"] == 0:
        diagnostico.sinais.append("Sessão sem frame pacing; não há evidência de desempenho no hardware-alvo.")
    else:
        if desempenho_metrica["media_frame_ms"] > 18.2:
            diagnostico.sinais.append(
                f"Frame médio de {desempenho_metrica['media_frame_ms']:.2f} ms equivale a "
                f"{desempenho_metrica['fps_equivalente']:.1f} FPS; revisar desempenho no hardware-alvo."
            )
        if (
            desempenho_metrica["quadros_observados"] >= 300
            and desempenho_metrica["taxa_acima_33_3_ms"] is not None
            and desempenho_metrica["taxa_acima_33_3_ms"] >= 1.0
        ):
            diagnostico.sinais.append(
                f"{desempenho_metrica['taxa_acima_33_3_ms']:.1f}% dos quadros excederam 33,3 ms; localizar picos no vídeo."
            )
        if desempenho_metrica["quadros_acima_50_ms"] >= 3:
            diagnostico.sinais.append(
                f"{desempenho_metrica['quadros_acima_50_ms']} quadros excederam 50 ms; revisar transições, carregamento e VFX."
            )
        if desempenho_metrica["interrupcoes_acima_250_ms"] > 0:
            diagnostico.sinais.append(
                f"{desempenho_metrica['interrupcoes_acima_250_ms']} interrupções acima de 250 ms foram separadas da média; conferir alt-tab, suspensão ou travamento."
            )

    return diagnostico


def _linhas_tabela(mapa: dict[str, Any], cabecalho: tuple[str, str]) -> list[str]:
    linhas = [f"| {cabecalho[0]} | {cabecalho[1]} |", "| --- | ---: |"]
    if not mapa:
        linhas.append("| — | 0 |")
    else:
        linhas.extend(f"| `{chave}` | {valor} |" for chave, valor in mapa.items())
    return linhas


def gerar_relatorio(sessao: dict[str, Any], diagnostico: Diagnostico, origem: str) -> str:
    m = diagnostico.metricas
    linhas = [
        "# Diagnóstico de telemetria de playtest",
        "",
        f"- Arquivo: `{origem}`",
        f"- Integridade: **{'válida' if diagnostico.valido else 'inválida'}**",
        f"- Schema: `{sessao.get('schema', 'ausente')}`",
    ]
    if diagnostico.erros:
        linhas += ["", "## Erros de integridade", ""] + [f"- {erro}" for erro in diagnostico.erros]
    if diagnostico.avisos:
        linhas += ["", "## Avisos de consistência", ""] + [f"- {aviso}" for aviso in diagnostico.avisos]
    if not diagnostico.valido:
        linhas += [
            "",
            "A análise comportamental foi interrompida: corrija ou recupere o JSON antes de tomar decisões de design.",
            "",
        ]
        return "\n".join(linhas)

    duracao = m["duracao_segundos"]
    desempenho = m["desempenho"]
    resumo_desempenho = "sem amostra"
    if desempenho["quadros_observados"] > 0:
        resumo_desempenho = (
            f"{desempenho['media_frame_ms']:.2f} ms (~{desempenho['fps_equivalente']:.1f} FPS); "
            f"pior {desempenho['pior_frame_ms']:.2f} ms"
        )
    linhas += [
        "",
        "## Cobertura factual",
        "",
        f"- Duração: **{duracao / 60.0:.1f} min** ({duracao:.1f} s)",
        f"- Salas distintas: **{len(m['salas_visitadas'])}** — " + (", ".join(f"`{s}`" for s in m["salas_visitadas"]) or "nenhuma"),
        f"- Rota: **{m['amostras_rota']}** amostras; **{m['distancia']:.1f} px** acumulados",
        f"- Eventos: **{m['eventos']}**; hesitações: **{m['hesitacoes']}**",
        f"- Combate: **{m['acertos_ataque']}/{m['ataques']}** contatos/intenção ({_formatar_percentual(m['taxa_contato_ataque'])})",
        f"- Ecos: **{m['acertos_eco']}/{m['usos_eco']}** contatos/usos ({_formatar_percentual(m['taxa_contato_eco'])})",
        f"- Dano recebido: **{m['dano_recebido']}**; mortes: **{m['mortes']}**",
        f"- Frame pacing: **{resumo_desempenho}**",
        f"- Marcador de chefe derrotado: **{'sim' if m['chefe_derrotado'] else 'não'}**",
        "",
        "## Sinais para revisão humana",
        "",
    ]
    linhas.extend(f"- {sinal}" for sinal in diagnostico.sinais)
    if not diagnostico.sinais:
        linhas.append("- Nenhum limiar exploratório foi acionado; isso não aprova game feel nem qualidade comercial.")

    linhas += [
        "",
        "## Frame pacing",
        "",
        f"- Quadros observados em gameplay: **{desempenho['quadros_observados']}**",
        f"- Acima de 20 ms: **{desempenho['quadros_acima_20_ms']}** ({_formatar_percentual(desempenho['taxa_acima_20_ms'])})",
        f"- Acima de 33,3 ms: **{desempenho['quadros_acima_33_3_ms']}** ({_formatar_percentual(desempenho['taxa_acima_33_3_ms'])})",
        f"- Acima de 50 ms: **{desempenho['quadros_acima_50_ms']}** ({_formatar_percentual(desempenho['taxa_acima_50_ms'])})",
        f"- Interrupções acima de 250 ms, fora da média: **{desempenho['interrupcoes_acima_250_ms']}**",
    ]

    linhas += ["", "## Tempo por sala", ""] + _linhas_tabela(
        {chave: f"{valor:.1f} s" for chave, valor in m["tempo_por_sala"].items()},
        ("Sala", "Tempo"),
    )
    linhas += ["", "## Dano por golpe/hazard", ""] + _linhas_tabela(
        m["dano_por_ataque"], ("Causa", "Dano")
    )
    linhas += ["", "## Mortes por sala", ""] + _linhas_tabela(
        m["mortes_por_sala"], ("Sala", "Mortes")
    )
    linhas += ["", "## Conversão dos Ecos", "", "| Eco | Usos | Contatos | Taxa |", "| --- | ---: | ---: | ---: |"]
    if not m["ecos"]:
        linhas.append("| — | 0 | 0 | sem amostra |")
    else:
        for eco, dados in m["ecos"].items():
            linhas.append(f"| `{eco}` | {dados['usos']} | {dados['acertos']} | {_formatar_percentual(dados['taxa'])} |")

    linhas += ["", "## Marcos cronológicos", ""]
    if not m["marcos"]:
        linhas.append("- Nenhum marco instrumentado.")
    else:
        for evento in m["marcos"]:
            detalhe = evento.get("room") or evento.get("echo") or evento.get("item") or "—"
            linhas.append(f"- `{float(evento['at']):.1f}s` — `{evento['type']}` — `{detalhe}`")

    linhas += [
        "",
        "## Regra de decisão",
        "",
        "Estes sinais indicam onde rever vídeo, rota e entrevista. Eles não provam defeito, qualidade, prazer ou clareza isoladamente. Um P0/P1 observado prevalece sobre médias e taxas.",
        "",
    ]
    return "\n".join(linhas)


def caminho_padrao() -> Path:
    appdata = os.environ.get("APPDATA")
    if not appdata:
        raise FileNotFoundError("APPDATA não está definido; informe --arquivo.")
    return Path(appdata) / "Godot" / "app_userdata" / "Echoes of Divinity" / "playtests" / "latest-session.json"


def _parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(description="Analisa schemas 3 e 4 da telemetria local de Echoes of Divinity.")
    parser.add_argument("--arquivo", type=Path, help="JSON da sessão; padrão: latest-session.json do Godot.")
    parser.add_argument("--saida", type=Path, help="Grava também um relatório Markdown.")
    parser.add_argument("--json", action="store_true", help="Emite o diagnóstico estruturado em JSON no stdout.")
    return parser


def main(argv: Iterable[str] | None = None) -> int:
    # Saída redirecionada no Windows ainda pode herdar uma codepage antiga.
    # UTF-8 explícito mantém Markdown/JSON portáveis entre CI e PowerShell.
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    if hasattr(sys.stderr, "reconfigure"):
        sys.stderr.reconfigure(encoding="utf-8")
    argumentos = _parser().parse_args(argv)
    try:
        origem = argumentos.arquivo or caminho_padrao()
        with origem.open("r", encoding="utf-8-sig") as arquivo:
            sessao = json.load(arquivo)
    except (OSError, json.JSONDecodeError) as erro:
        print(f"ERRO: não foi possível ler a sessão: {erro}", file=sys.stderr)
        return 2

    diagnostico = analisar_sessao(sessao)
    relatorio = gerar_relatorio(sessao if isinstance(sessao, dict) else {}, diagnostico, str(origem))
    if argumentos.saida:
        argumentos.saida.parent.mkdir(parents=True, exist_ok=True)
        argumentos.saida.write_text(relatorio, encoding="utf-8", newline="\n")
    if argumentos.json:
        print(json.dumps({
            "valido": diagnostico.valido,
            "erros": diagnostico.erros,
            "avisos": diagnostico.avisos,
            "sinais": diagnostico.sinais,
            "metricas": diagnostico.metricas,
        }, ensure_ascii=False, indent=2))
    else:
        print(relatorio)
    return 0 if diagnostico.valido else 3


if __name__ == "__main__":
    raise SystemExit(main())
