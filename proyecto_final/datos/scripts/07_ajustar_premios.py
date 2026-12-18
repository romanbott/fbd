#!/usr/bin/env -S uv run --script
# /// script
# dependencies = []
# ///

"""Ajusta Premio.PuntosNecesarios con una distribución sesgada a 10/20 y media menor a 50."""

import argparse
import csv
import hashlib
import json
import math
import random
from collections import Counter
from decimal import Decimal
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


def sample_points(rng: random.Random) -> int:
    draw = rng.random()
    if draw < 0.55:
        return 10
    if draw < 0.85:
        return 20

    # Cola geométrica con p=0.005 sobre enteros 10..10000; media ~209.
    u = rng.random()
    p = 0.005
    q = 1.0 - p
    if u == 0:
        y = 0
    else:
        y = int(math.floor(math.log(1.0 - u) / math.log(q)))
    return min(10000, 10 + y)


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--work-dir", type=Path, default=BASE_DIR / "csv_preparados")
    parser.add_argument("--manifest", type=Path, default=BASE_DIR / "resultado" / "preparacion.json")
    parser.add_argument("--seed", type=int, default=20261223)
    args = parser.parse_args()

    premio_path = args.work_dir / "Premio.csv"
    before_sha = sha256(premio_path)
    fieldnames, premios = read_csv(premio_path)

    rng = random.Random(args.seed)
    counts: Counter[int] = Counter()
    for row in premios:
        puntos = sample_points(rng)
        row["PuntosNecesarios"] = str(puntos)
        row["ValorAprox"] = f"{Decimal(puntos) / Decimal(2):.2f}"
        counts[puntos] += 1

    write_csv(premio_path, fieldnames, premios)
    after_sha = sha256(premio_path)

    valores = [int(row["PuntosNecesarios"]) for row in premios]
    media = sum(valores) / len(valores)
    print(f"Premio.PuntosNecesarios ajustado con seed={args.seed}")
    print(f"10: {counts[10]}; 20: {counts[20]}; otros: {len(premios) - counts[10] - counts[20]}")
    print(f"Min={min(valores)}; Max={max(valores)}; Media={media:.2f}")
    print(f"ValorAprox actualizado como PuntosNecesarios / 2")

    update_manifest(
        args.manifest,
        "07_ajustar_premios",
        {
            "seed": args.seed,
            "input_sha256": before_sha,
            "output_sha256": after_sha,
            "rows": len(premios),
            "count_10": counts[10],
            "count_20": counts[20],
            "count_other": len(premios) - counts[10] - counts[20],
            "min": min(valores),
            "max": max(valores),
            "empirical_mean": round(media, 4),
            "theoretical_mean": 42.85,
            "distribution": "55% at 10, 30% at 20, 15% geometric tail p=0.005 over 10..10000",
            "valor_aprox": "PuntosNecesarios / 2",
        },
    )


if __name__ == "__main__":
    main()
