#!/usr/bin/env python3
"""Pipeline local e segura para assets do Retro Diffusion.

Por padrão, a ferramenta só consulta status ou custo. Gerar requer --yes,
usa RD_API_KEY do ambiente ou do .env local ignorado pelo Git e escreve arte
em artifacts/ (ignorado pelo Git). Nenhum asset de produção é substituído
automaticamente.
"""

from __future__ import annotations

import argparse
import base64
import json
import os
import sys
import time
from datetime import datetime, timezone
from pathlib import Path
from urllib.error import HTTPError, URLError
from urllib.request import Request, urlopen

API_URL = "https://api.retrodiffusion.ai/v1/inferences"
STATUS_URL = "https://api.retrodiffusion.ai/v1/status"
ROOT = Path(__file__).resolve().parents[1]
DEFAULT_MANIFEST = ROOT / "tools" / "retro_jobs.json"
ARTIFACT_DIR = ROOT / "artifacts" / "retro-diffusion"
LOCAL_ENV = ROOT / ".env"


def request_json(url: str, method: str = "GET", payload: dict | None = None, token: str | None = None) -> dict:
    headers = {"Accept": "application/json"}
    body = None
    if payload is not None:
        headers["Content-Type"] = "application/json"
        body = json.dumps(payload).encode("utf-8")
    if token:
        headers["X-RD-Token"] = token
    request = Request(url, data=body, headers=headers, method=method)
    try:
        with urlopen(request, timeout=90) as response:
            return json.loads(response.read().decode("utf-8"))
    except HTTPError as exc:
        detail = exc.read().decode("utf-8", errors="replace")
        raise RuntimeError(f"Retro Diffusion retornou HTTP {exc.code}: {detail}") from exc
    except URLError as exc:
        raise RuntimeError(f"Não foi possível alcançar o Retro Diffusion: {exc.reason}") from exc


def api_key() -> str:
    key = os.environ.get("RD_API_KEY", "").strip()
    if not key and LOCAL_ENV.is_file():
        # Leitura mínima e intencionalmente restrita à chave desta integração.
        # O valor não é exibido, serializado nem escrito em outro arquivo.
        for raw_line in LOCAL_ENV.read_text(encoding="utf-8").splitlines():
            line = raw_line.strip()
            if not line or line.startswith("#") or "=" not in line:
                continue
            name, value = line.split("=", 1)
            if name.strip() != "RD_API_KEY":
                continue
            key = value.strip().strip('"').strip("'")
            break
    if not key:
        raise RuntimeError("Defina RD_API_KEY no ambiente ou no .env local ignorado pelo Git.")
    return key


def load_jobs(path: Path) -> dict[str, dict]:
    data = json.loads(path.read_text(encoding="utf-8"))
    jobs = data.get("jobs")
    if not isinstance(jobs, dict) or not jobs:
        raise RuntimeError("Manifesto inválido: esperado um objeto 'jobs' não vazio.")
    return jobs


def selected_jobs(args: argparse.Namespace) -> list[tuple[str, dict]]:
    jobs = load_jobs(Path(args.manifest))
    if args.all:
        return list(jobs.items())
    if args.job not in jobs:
        raise RuntimeError(f"Job '{args.job}' não existe. Disponíveis: {', '.join(jobs)}")
    return [(args.job, jobs[args.job])]


def encode_input_image(value: str) -> str:
    """Converte apenas arquivos do projeto em data URL para o fluxo Img2Img."""
    if value.startswith(("data:", "https://", "http://")):
        return value
    image_path = (ROOT / value).resolve()
    if ROOT not in image_path.parents or not image_path.is_file():
        raise RuntimeError("input_image precisa apontar para um arquivo existente dentro do projeto.")
    mime = "image/png" if image_path.suffix.lower() == ".png" else "image/jpeg"
    return f"data:{mime};base64,{base64.b64encode(image_path.read_bytes()).decode('ascii')}"


def inference_payload(job: dict, check_cost: bool, input_image: str | None = None, denoising_strength: float | None = None) -> dict:
    required = ("prompt", "prompt_style", "width", "height")
    missing = [field for field in required if field not in job]
    if missing:
        raise RuntimeError(f"Job incompleto: faltam {', '.join(missing)}.")
    payload = {"prompt": job["prompt"], "prompt_style": job["prompt_style"], "width": job["width"], "height": job["height"], "num_images": 1}
    for optional in ("return_spritesheet", "remove_bg", "seed", "tile_x", "tile_y", "model"):
        if optional in job:
            payload[optional] = job[optional]
    # remove_background é o nome de domínio usado pelo jogo; remove_bg é o
    # campo compatível da API atual.
    if job.get("remove_background"):
        payload["remove_bg"] = True
    image = input_image or job.get("input_image")
    if image:
        payload["input_image"] = encode_input_image(image)
        payload["denoising_strength"] = denoising_strength if denoising_strength is not None else job.get("denoising_strength", 0.65)
    if check_cost:
        payload["check_cost"] = True
    return payload


def check(args: argparse.Namespace) -> int:
    key = api_key()
    for name, job in selected_jobs(args):
        result = request_json(API_URL, "POST", inference_payload(job, check_cost=True, input_image=args.input_image, denoising_strength=args.denoising_strength), key)
        print(f"{name}: custo estimado ${result.get('balance_cost', 'desconhecido')} | saldo ${result.get('remaining_balance', 'desconhecido')}")
    return 0


def generate(args: argparse.Namespace) -> int:
    if not args.yes:
        raise RuntimeError("Geração pode consumir saldo. Revise com 'check' e rode novamente com --yes.")
    key = api_key()
    ARTIFACT_DIR.mkdir(parents=True, exist_ok=True)
    for name, job in selected_jobs(args):
        result = request_json(API_URL, "POST", inference_payload(job, check_cost=False, input_image=args.input_image, denoising_strength=args.denoising_strength), key)
        images = result.get("base64_images", [])
        if not images:
            raise RuntimeError(f"{name}: resposta sem imagens: {result}")
        stamp = datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%SZ")
        for index, encoded in enumerate(images, start=1):
            output = ARTIFACT_DIR / f"{name}-{stamp}-{index}.png"
            output.write_bytes(base64.b64decode(encoded))
            print(f"Gerado: {output.relative_to(ROOT)}")
        metadata = ARTIFACT_DIR / f"{name}-{stamp}.json"
        metadata.write_text(json.dumps({"job": name, "created_at": stamp, "model": result.get("model"), "balance_cost": result.get("balance_cost"), "remaining_balance": result.get("remaining_balance"), "payload": inference_payload(job, check_cost=False, input_image=args.input_image, denoising_strength=args.denoising_strength)}, ensure_ascii=False, indent=2), encoding="utf-8")
        time.sleep(0.2)
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description="Automação segura de assets Retro Diffusion")
    parser.add_argument("--manifest", default=str(DEFAULT_MANIFEST), help="Manifesto JSON de jobs")
    sub = parser.add_subparsers(dest="command", required=True)
    sub.add_parser("status", help="Consulta a disponibilidade pública da API")
    for command in ("check", "generate"):
        action = sub.add_parser(command, help=f"{command} um ou todos os jobs")
        group = action.add_mutually_exclusive_group(required=True)
        group.add_argument("--job", help="Nome do job no manifesto")
        group.add_argument("--all", action="store_true", help="Processa todos os jobs")
        if command == "generate":
            action.add_argument("--yes", action="store_true", help="Confirma uso do saldo")
        action.add_argument("--input-image", help="Arquivo local do projeto para Img2Img; nunca aceita caminhos externos")
        action.add_argument("--denoising-strength", type=float, help="Força de preservação Img2Img (padrão do job: 0.65)")
    args = parser.parse_args()
    if args.command == "status":
        print(json.dumps(request_json(STATUS_URL), ensure_ascii=False, indent=2))
        return 0
    return check(args) if args.command == "check" else generate(args)


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except RuntimeError as error:
        print(f"Erro: {error}", file=sys.stderr)
        raise SystemExit(1)
