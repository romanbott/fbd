#!/usr/bin/env -S uv run --script
# /// script
# dependencies = []
# ///

"""Distribuye Maquina.Estado con sesgo hacia Activa (Activa 90, Mantenimiento 8, Baja 2)."""

import argparse
import csv
import hashlib
import json
import random
from collections import Counter
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parents[1]
STATES = ["Activa", "Mantenimiento", "Baja"]
WEIGHTS = [90, 8, 2]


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
    parser.add_argument("--seed", type=int, default=20261218)
    args = parser.parse_args()

    maquina_path = args.work_dir / "Maquina.csv"
    before_sha = sha256(maquina_path)
    fieldnames, rows = read_csv(maquina_path)
    before_counts = Counter(row["Estado"] for row in rows)

    rng = random.Random(args.seed)
    new_states = rng.choices(STATES, weights=WEIGHTS, k=len(rows))
    after_counts: Counter[str] = Counter()
    active_ids: list[str] = []

    for row, state in zip(rows, new_states):
        row["Estado"] = state
        after_counts[state] += 1
        if state == "Activa":
            active_ids.append(row["idMaquina"])

    write_csv(maquina_path, fieldnames, rows)
    after_sha = sha256(maquina_path)

    print(f"Maquina.Estado redistribuido con seed={args.seed}")
    print(f"Antes: {dict(sorted(before_counts.items()))}")
    print(f"Después: {dict(sorted(after_counts.items()))}")
    print(f"Activas: {len(active_ids)}")

    update_manifest(
        args.manifest,
        "02_distribuir_maquinas",
        {
            "seed": args.seed,
            "input_sha256": before_sha,
            "output_sha256": after_sha,
            "before": dict(sorted(before_counts.items())),
            "after": dict(sorted(after_counts.items())),
            "weights": {"Activa": 90, "Mantenimiento": 8, "Baja": 2},
            "active_ids_count": len(active_ids),
        },
    )


if __name__ == "__main__":
    main()
