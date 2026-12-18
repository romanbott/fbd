#!/usr/bin/env -S uv run --script
# /// script
# dependencies = []
# ///

"""Agrega dos recargas aleatorias por cliente con fechas aleatorias en septiembre-noviembre 2026."""

import argparse
import csv
import datetime as dt
import hashlib
import json
import random
from collections import Counter
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parents[1]
METODOS = ["Efectivo", "Tarjeta Debito", "Tarjeta Credito", "Transferencia"]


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
    parser.add_argument("--seed", type=int, default=20261220)
    parser.add_argument("--recargas-por-cliente", type=int, default=2)
    parser.add_argument("--min-recarga", type=int, default=1000)
    parser.add_argument("--max-recarga", type=int, default=2000)
    parser.add_argument("--fecha-min", default="2026-09-01")
    parser.add_argument("--fecha-max", default="2026-11-30")
    parser.add_argument("--branch-pool-size", type=int, default=60)
    args = parser.parse_args()

    if args.recargas_por_cliente <= 0:
        raise SystemExit("recargas-por-cliente debe ser positivo")
    if args.min_recarga <= 0 or args.max_recarga < args.min_recarga:
        raise SystemExit("Rango de recarga inválido")
    if args.min_recarga % 10 or args.max_recarga % 10:
        raise SystemExit("min-recarga y max-recarga deben ser múltiplos de 10")
    fecha_min = dt.date.fromisoformat(args.fecha_min)
    fecha_max = dt.date.fromisoformat(args.fecha_max)
    if fecha_max < fecha_min:
        raise SystemExit("fecha-max debe ser mayor o igual que fecha-min")

    recarga_path = args.work_dir / "Recarga.csv"
    before_sha = sha256(recarga_path)
    fieldnames, recargas = read_csv(recarga_path)

    _, tarjetas = read_csv(args.work_dir / "Tarjeta.csv")
    tarjeta_por_cliente = {row["idCliente"]: row["idTarjeta"] for row in tarjetas}
    _, cajeros = read_csv(args.work_dir / "Cajero.csv")
    cajero_rfcs = sorted({row["rfc"] for row in cajeros})
    _, sucursales = read_csv(args.work_dir / "Sucursal.csv")
    sucursal_ids = sorted({row["idSucursal"] for row in sucursales})
    if args.branch_pool_size <= 0 or args.branch_pool_size > len(sucursal_ids):
        raise SystemExit("branch-pool-size inválido para el catálogo de sucursales")
    rng = random.Random(args.seed)
    branch_pool = rng.sample(sucursal_ids, k=args.branch_pool_size)
    branch_pool_set = set(branch_pool)

    existing_count = len(recargas)
    clientes_antes = {row["idCliente"] for row in recargas}
    max_id = max((int(row["idRecarga"]) for row in recargas), default=0)
    next_id = max_id + 1

    recargas_por_mes: Counter[str] = Counter()
    added_sum = 0
    dias_rango = (fecha_max - fecha_min).days

    for row_tarjeta in sorted(tarjetas, key=lambda r: int(r["idCliente"])):
        id_cliente = row_tarjeta["idCliente"]
        for _ in range(args.recargas_por_cliente):
            monto = rng.randrange(args.min_recarga // 10, args.max_recarga // 10 + 1) * 10
            fecha_obj = fecha_min + dt.timedelta(days=rng.randrange(dias_rango + 1))
            segundo = rng.randrange(8 * 3600, 22 * 3600)
            fecha = fecha_obj.isoformat()
            hora = f"{segundo // 3600:02d}:{(segundo % 3600) // 60:02d}:{segundo % 60:02d}"
            recargas_por_mes[fecha[:7]] += 1
            recargas.append(
                {
                    "idRecarga": str(next_id),
                    "idSucursal": rng.choice(branch_pool),
                    "idCliente": id_cliente,
                    "idTarjeta": tarjeta_por_cliente[id_cliente],
                    "rfc_cajero": rng.choice(cajero_rfcs),
                    "fecha": fecha,
                    "hora": hora,
                    "MontoAbonar": str(monto),
                    "MetodoPago": rng.choice(METODOS),
                }
            )
            next_id += 1
            added_sum += monto

    write_csv(recarga_path, fieldnames, recargas)
    after_sha = sha256(recarga_path)

    clientes_despues = {row["idCliente"] for row in recargas}
    totales_por_cliente: dict[str, int] = {c: 0 for c in clientes_despues}
    for row in recargas:
        totales_por_cliente[row["idCliente"]] += int(row["MontoAbonar"])
    valores = list(totales_por_cliente.values())
    nuevas = recargas[existing_count:]
    distinct_branches_new = sorted({row["idSucursal"] for row in nuevas}, key=int)
    distinct_branches_nov = sorted(
        {row["idSucursal"] for row in nuevas if row["fecha"] >= "2026-11-01" and row["fecha"] < "2026-12-01"},
        key=int,
    )

    print(f"Recarga.csv ajustado con seed={args.seed}")
    print(f"Recargas: {existing_count} -> {len(recargas)}; nuevas={len(recargas) - existing_count}")
    print(f"Clientes con recarga: {len(clientes_antes)} -> {len(clientes_despues)}")
    print(f"Sucursales en el pool: {len(branch_pool)}; usadas en nuevas: {len(distinct_branches_new)}; usadas en noviembre: {len(distinct_branches_nov)}")
    print(f"Suma nuevas recargas: {added_sum}")
    print(f"Total recarga por cliente min={min(valores)} max={max(valores)}")
    print(f"Nuevas recargas por mes: {dict(sorted(recargas_por_mes.items()))}")

    update_manifest(
        args.manifest,
        "05_reforzar_recargas",
        {
            "seed": args.seed,
            "input_sha256": before_sha,
            "output_sha256": after_sha,
            "recargas_por_cliente": args.recargas_por_cliente,
            "min_recarga": args.min_recarga,
            "max_recarga": args.max_recarga,
            "fecha_min": args.fecha_min,
            "fecha_max": args.fecha_max,
            "branch_pool_size": args.branch_pool_size,
            "branch_pool_ids": sorted(branch_pool, key=int),
            "distinct_branches_new": len(distinct_branches_new),
            "distinct_branches_nov": len(distinct_branches_nov),
            "recargas_por_mes": dict(sorted(recargas_por_mes.items())),
            "existing_recargas": existing_count,
            "final_recargas": len(recargas),
            "clients_with_recarga_before": len(clientes_antes),
            "clients_with_recarga_after": len(clientes_despues),
            "new_recargas": len(recargas) - existing_count,
            "new_recargas_sum": added_sum,
        },
    )


if __name__ == "__main__":
    main()
