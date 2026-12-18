#!/usr/bin/env -S uv run --script
# /// script
# dependencies = []
# ///

"""Ajusta Juego.Costo con una distribución geométrica en múltiplos de 10 (10..100, media ~15)."""

import argparse
import csv
import hashlib
import json
import random
import shutil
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
    parser.add_argument("--input-dir", type=Path, default=BASE_DIR / "csv")
    parser.add_argument("--work-dir", type=Path, default=BASE_DIR / "csv_preparados")
    parser.add_argument("--manifest", type=Path, default=BASE_DIR / "resultado" / "preparacion.json")
    parser.add_argument("--seed", type=int, default=20261217)
    args = parser.parse_args()

    args.work_dir.mkdir(parents=True, exist_ok=True)
    for source in sorted(args.input_dir.glob("*.csv")):
        shutil.copy2(source, args.work_dir / source.name)

    juego_path = args.work_dir / "Juego.csv"
    before_sha = sha256(juego_path)
    fieldnames, rows = read_csv(juego_path)

    rng = random.Random(args.seed)
    costs = [10 * (k + 1) for k in range(10)]
    weights = [3 ** (9 - k) for k in range(10)]
    chosen = rng.choices(costs, weights=weights, k=len(rows))

    counts: Counter[int] = Counter()
    for row, cost in zip(rows, chosen):
        row["Costo"] = str(cost)
        counts[cost] += 1

    write_csv(juego_path, fieldnames, rows)
    after_sha = sha256(juego_path)
    mean = sum(c * n for c, n in counts.items()) / len(rows)

    print(f"Juego.Costo ajustado con seed={args.seed}")
    print(f"Distribución: {dict(sorted(counts.items()))}")
    print(f"Media empírica: {mean:.4f} (media teórica 15.0)")
    print(f"Filas: {len(rows)}")

    update_manifest(
        args.manifest,
        "01_ajustar_juegos",
        {
            "seed": args.seed,
            "input_sha256": before_sha,
            "output_sha256": after_sha,
            "rows": len(rows),
            "distribution": {str(k): v for k, v in sorted(counts.items())},
            "empirical_mean": round(mean, 4),
            "theoretical_mean": 15.0,
            "weights": "geometric ratio 1/3 over costs 10..100",
        },
    )


if __name__ == "__main__":
    main()
