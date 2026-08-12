import importlib.util
import json
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path


RAIZ = Path(__file__).resolve().parents[2]
MODULO_PATH = RAIZ / "tools" / "analisar_playtest.py"
SPEC = importlib.util.spec_from_file_location("analisar_playtest", MODULO_PATH)
MODULO = importlib.util.module_from_spec(SPEC)
assert SPEC and SPEC.loader
sys.modules[SPEC.name] = MODULO
SPEC.loader.exec_module(MODULO)


def sessao_valida():
    return {
        "schema": 4,
        "started_unix": 123.0,
        "duration_seconds": 600.0,
        "rooms": [{"room": "jardins_mortos", "at": 0.0}],
        "room_time_seconds": {"jardins_mortos": 400.0, "adro_arauto": 200.0},
        "route_samples": [{"room": "jardins_mortos", "at": 1.0, "position": [10.0, 20.0]}],
        "distance_travelled": 800.0,
        "events": [
            {"type": "room_entered", "at": 0.0, "room": "jardins_mortos"},
            {"type": "damage", "at": 30.0, "attack": "herald_cleave", "amount": 12},
            {"type": "death", "at": 40.0, "room": "adro_arauto"},
        ],
        "deaths": 2,
        "deaths_by_room": {"adro_arauto": 2},
        "damage_taken": 16,
        "damage_by_attack": {"herald_cleave": 12, "unknown": 4},
        "hesitations": 5,
        "action_counts": {"attack_light": 10, "attack_hit": 2, "ability_used": 3},
        "echo_uses": {"Ordem": 3},
        "echo_hits": {},
        "performance": {
            "observed_frames": 36000,
            "average_frame_ms": 16.8,
            "worst_frame_ms": 62.0,
            "frames_over_20_ms": 720,
            "frames_over_33_3_ms": 360,
            "frames_over_50_ms": 4,
            "interruptions_over_250_ms": 1,
        },
        "runtime": {"godot": "4.7.1", "os": "Windows", "renderer": "Teste", "viewport": [1280, 720]},
    }


class AnalisadorPlaytestTest(unittest.TestCase):
    def test_extrai_metricas_e_sinais_sem_aprovar_qualidade(self):
        diagnostico = MODULO.analisar_sessao(sessao_valida())
        self.assertTrue(diagnostico.valido)
        self.assertEqual(diagnostico.metricas["ataques"], 10)
        self.assertEqual(diagnostico.metricas["taxa_contato_ataque"], 20.0)
        self.assertAlmostEqual(diagnostico.metricas["desempenho"]["fps_equivalente"], 59.52, places=2)
        self.assertTrue(any("adro_arauto" in sinal for sinal in diagnostico.sinais))
        self.assertTrue(any("herald_cleave" in sinal for sinal in diagnostico.sinais))
        self.assertTrue(any("Eco Ordem" in sinal for sinal in diagnostico.sinais))
        relatorio = MODULO.gerar_relatorio(sessao_valida(), diagnostico, "teste.json")
        self.assertIn("não provam defeito", relatorio)
        self.assertIn("## Marcos cronológicos", relatorio)
        self.assertIn("## Frame pacing", relatorio)

    def test_rejeita_schema_runtime_e_chave_sensivel(self):
        sessao = sessao_valida()
        sessao["schema"] = 2
        sessao["runtime"]["hostname"] = "não deve existir"
        diagnostico = MODULO.analisar_sessao(sessao)
        self.assertFalse(diagnostico.valido)
        self.assertTrue(any("Schema incompatível" in erro for erro in diagnostico.erros))
        self.assertTrue(any("allowlist" in erro for erro in diagnostico.erros))
        self.assertTrue(any("sensíveis" in erro for erro in diagnostico.erros))

    def test_aceita_schema_3_legado_sem_inventar_desempenho(self):
        sessao = sessao_valida()
        sessao["schema"] = 3
        sessao.pop("performance")
        diagnostico = MODULO.analisar_sessao(sessao)
        self.assertTrue(diagnostico.valido)
        self.assertEqual(diagnostico.metricas["desempenho"]["quadros_observados"], 0)
        self.assertTrue(any("legada" in aviso for aviso in diagnostico.avisos))
        self.assertTrue(any("sem frame pacing" in sinal for sinal in diagnostico.sinais))

    def test_detecta_evento_fora_de_ordem_e_totais_divergentes(self):
        sessao = sessao_valida()
        sessao["events"].append({"type": "checkpoint_saved", "at": 20.0})
        sessao["deaths"] = 3
        diagnostico = MODULO.analisar_sessao(sessao)
        self.assertFalse(diagnostico.valido)
        self.assertTrue(any("ordem cronológica" in erro for erro in diagnostico.erros))
        self.assertTrue(any("deaths_by_room" in aviso for aviso in diagnostico.avisos))

    def test_cli_grava_markdown_e_json_estruturado(self):
        with tempfile.TemporaryDirectory() as temporario:
            pasta = Path(temporario)
            origem = pasta / "sessao.json"
            saida = pasta / "diagnostico.md"
            origem.write_text(json.dumps(sessao_valida()), encoding="utf-8")
            processo = subprocess.run(
                [sys.executable, str(MODULO_PATH), "--arquivo", str(origem), "--saida", str(saida), "--json"],
                cwd=RAIZ,
                capture_output=True,
                text=True,
                encoding="utf-8",
                check=False,
            )
            self.assertEqual(processo.returncode, 0, processo.stderr)
            self.assertTrue(saida.is_file())
            self.assertTrue(json.loads(processo.stdout)["valido"])
            self.assertIn("Diagnóstico de telemetria", saida.read_text(encoding="utf-8"))


if __name__ == "__main__":
    unittest.main()
