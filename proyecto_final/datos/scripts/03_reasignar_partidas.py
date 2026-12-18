#!/usr/bin/env -S uv run --script
# /// script
# dependencies = []
# ///

"""Reasigna Partida.idMaquina a una máquina activa del Maquina.csv preparado."""

import argparse
import csv
import hashlib
import json
import random
from collections import Counter
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parents[1]


def sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as fh:
        for chunk in iter(lambda: fh.read(65536), b""):
            digest.update(chunk)
    return digest.hexdigest()


def update_manifest(path: Path, key: str, data: dict) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    manifest = {}
    if path.exists():
        manifest = json.loads(path.read_text(encoding="utf-8"))
    manifest[key] = data
    path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def read_csv(path: Path) -> tuple[list[str], list[dict[str, str]]]:
    with path.open(encoding="utf-8", newline="") as fh:
        reader = csv.DictReader(fh)
        return list(reader.fieldnames or []), list(reader)


def write_csv(path: Path, fieldnames: list[str], rows: list[dict[str, str]]) -> None:
    with path.open("w", encoding="utf-8", newline="") as fh:
        writer = csv.DictWriter(fh, fieldnames=fieldnames)
        writer.writeheader()
        writer.writerows(rows)


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--work-dir", type=Path, default=BASE_DIR / "csv_preparados")
    parser.add_argument("--manifest", type=Path, default=BASE_DIR / "resultado" / "preparacion.json")
    parser.add_argument("--seed", type=int, default=20261219)
    args = parser.parse_args()

    _, maquinas = read_csv(args.work_dir / "Maquina.csv")
    active_ids = [row["idMaquina"] for row in maquinas if row["Estado"] == "Activa"]
    if not active_ids:
        raise SystemExit("No hay máquinas activas en Maquina.csv")

    partida_path = args.work_dir / "Partida.csv"
    before_sha = sha256(partida_path)
    fieldnames, partidas = read_csv(partida_path)

    rng = random.Random(args.seed)
    usage: Counter[str] = Counter()
    changed = 0
    for row in partidas:
        new_machine = rng.choice(active_ids)
        if row["idMaquina"] != new_machine:
            changed += 1
        row["idMaquina"] = new_machine
        usage[new_machine] += 1

    write_csv(partida_path, fieldnames, partidas)
    after_sha = sha256(partida_path)

    print(f"Partida.idMaquina reasignado con seed={args.seed}")
    print(f"Partidas: {len(partidas)}; cambiadas: {changed}")
    print(f"Máquinas activas disponibles: {len(active_ids)}; usadas: {len(usage)}")
    if usage:
        print(f"Uso min/max por máquina: {min(usage.values())}/{max(usage.values())}")

    update_manifest(
        args.manifest,
        "03_reasignar_partidas",
        {
            "seed": args.seed,
            "input_sha256": before_sha,
            "output_sha256": after_sha,
            "rows": len(partidas),
            "changed": changed,
            "active_machine_ids": len(active_ids),
            "distinct_machines_used": len(usage),
            "min_usage": min(usage.values()) if usage else 0,
            "max_usage": max(usage.values()) if usage else 0,
        },
    )


if __name__ == "__main__":
    main()
