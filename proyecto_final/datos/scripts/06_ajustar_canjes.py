#!/usr/bin/env -S uv run --script
# /// script
# dependencies = []
# ///

"""Ajusta inventario, reparte clientes en rangos de edad y asigna canjes a premios compatibles."""

import argparse
import csv
import datetime as dt
import hashlib
import json
import random
from collections import Counter, defaultdict
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parents[1]
RANGOS = [
    ("infantil", "3-12 Infantil", "2018-01-01"),
    ("juvenil", "13-17 Juvenil", "2011-01-01"),
    ("adulto", "18+ Adulto", "2001-01-01"),
]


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
    parser.add_argument("--seed", type=int, default=20261222)
    parser.add_argument("--inventory-boost-min", type=int, default=150)
    parser.add_argument("--inventory-boost-max", type=int, default=350)
    parser.add_argument("--prizes-per-bracket", type=int, default=22)
    parser.add_argument("--fecha-min", default="2026-01-01")
    parser.add_argument("--fecha-max", default="2026-12-31")
    parser.add_argument("--target-canjes", type=int, default=1500)
    args = parser.parse_args()

    rng = random.Random(args.seed)
    resultado_dir = args.manifest.parent
    resultado_dir.mkdir(parents=True, exist_ok=True)

    # 1. Clientes con partidas y división en rangos de edad
    _, partidas = read_csv(args.work_dir / "Partida.csv")
    client_ids = sorted({int(row["idCliente"]) for row in partidas})
    if not client_ids:
        raise SystemExit("No hay clientes con partidas para asignar canjes")

    n = len(client_ids)
    cuts = [0, n // 3, (2 * n) // 3, n]
    bracket_by_slug: dict[str, str] = {}
    client_bracket: dict[int, str] = {}
    client_rows_by_bracket: dict[str, list[dict[str, str]]] = defaultdict(list)

    cliente_path = args.work_dir / "Cliente.csv"
    cliente_before_sha = sha256(cliente_path)
    cliente_fields, clientes = read_csv(cliente_path)
    client_by_id = {int(row["idCliente"]): row for row in clientes}

    for index, (slug, rango, fecha_nacimiento) in enumerate(RANGOS):
        bracket_by_slug[slug] = rango
        for client_id in client_ids[cuts[index]:cuts[index + 1]]:
            client_bracket[client_id] = rango
            row = client_by_id[client_id]
            row["FechaNacimiento"] = fecha_nacimiento
            client_rows_by_bracket[slug].append(row)

    write_csv(cliente_path, cliente_fields, clientes)
    cliente_after_sha = sha256(cliente_path)

    # CSVauxiliares de clientes por rango
    with (resultado_dir / "clientes_por_rango.csv").open("w", encoding="utf-8", newline="") as fh:
        writer = csv.writer(fh)
        writer.writerow(["idCliente", "rango"])
        for client_id in client_ids:
            writer.writerow([client_id, client_bracket[client_id]])

    for slug, _, _ in RANGOS:
        write_csv(
            resultado_dir / f"clientes_{slug}.csv",
            cliente_fields,
            client_rows_by_bracket[slug],
        )

    # 2. Inventario
    inventario_path = args.work_dir / "Inventario.csv"
    inv_before_sha = sha256(inventario_path)
    inv_fields, inventario = read_csv(inventario_path)
    before_stock = [int(row["CantidadDisponible"]) for row in inventario]
    for row in inventario:
        row["CantidadDisponible"] = str(
            int(row["CantidadDisponible"]) + rng.randint(args.inventory_boost_min, args.inventory_boost_max)
        )
    after_stock = [int(row["CantidadDisponible"]) for row in inventario]
    write_csv(inventario_path, inv_fields, inventario)
    inv_after_sha = sha256(inventario_path)

    inventory_by_prize: dict[str, tuple[str, str]] = {}
    for row in inventario:
        inventory_by_prize.setdefault(row["idPremio"], (row["idSucursal"], row["idPremio"]))

    # 3. Selección de premios por rango de edad
    _, premios = read_csv(args.work_dir / "Premio.csv")
    pool_by_bracket: dict[str, list[str]] = {}
    for slug, rango, _ in RANGOS:
        candidates = [
            row["idPremio"]
            for row in premios
            if row["RangoEdad"] == rango and row["idPremio"] in inventory_by_prize
        ]
        k = min(args.prizes_per_bracket, len(candidates))
        if k == 0:
            raise SystemExit(f"No hay premios con inventario para el rango {rango}")
        pool_by_bracket[rango] = rng.sample(candidates, k=k)

    # 4. Asignación de canjes
    canje_path = args.work_dir / "Canje.csv"
    canje_before_sha = sha256(canje_path)
    canje_fields, canjes = read_csv(canje_path)
    source_canje_rows = len(canjes)
    if len(canjes) < args.target_canjes:
        source_templates = [dict(row) for row in canjes]
        max_canje_id = max((int(row["idCanje"]) for row in canjes), default=0)
        while len(canjes) < args.target_canjes:
            template = dict(source_templates[len(canjes) % len(source_templates)])
            max_canje_id += 1
            template["idCanje"] = str(max_canje_id)
            canjes.append(template)
    fecha_min = dt.date.fromisoformat(args.fecha_min)
    fecha_max = dt.date.fromisoformat(args.fecha_max)
    dias_rango = (fecha_max - fecha_min).days

    clients_used: Counter[str] = Counter()
    prizes_used: Counter[str] = Counter()
    brackets_used: Counter[str] = Counter()
    for row in canjes:
        client_id = rng.choice(client_ids)
        bracket = client_bracket[client_id]
        premio = rng.choice(pool_by_bracket[bracket])
        branch, premio_id = inventory_by_prize[premio]
        fecha_obj = fecha_min + dt.timedelta(days=rng.randrange(dias_rango + 1))
        row["idCliente"] = str(client_id)
        row["idSucursal"] = branch
        row["idPremio"] = premio_id
        row["fecha"] = fecha_obj.isoformat()
        row["PuntosUtilizados"] = "0"
        clients_used[str(client_id)] += 1
        prizes_used[premio_id] += 1
        brackets_used[bracket] += 1

    write_csv(canje_path, canje_fields, canjes)
    canje_after_sha = sha256(canje_path)

    bracket_counts = Counter(client_bracket.values())
    print(f"Canjes e inventario ajustados con seed={args.seed}")
    print(f"Clientes con partidas: {len(client_ids)}; rangos: {dict(bracket_counts)}")
    print(f"Inventario stock antes: min={min(before_stock)} max={max(before_stock)}; después: min={min(after_stock)} max={max(after_stock)}")
    print(f"Premios seleccionados por rango: { {r: len(v) for r, v in pool_by_bracket.items()} }")
    print(f"Canjes fuente: {source_canje_rows}; intentos objetivo: {args.target_canjes}; intentos escritos: {len(canjes)}")
    print(f"Canjes reasignados: {len(canjes)}; clientes usados: {len(clients_used)}; premios usados: {len(prizes_used)}")
    print(f"Canjes por rango: {dict(brackets_used)}")

    update_manifest(
        args.manifest,
        "06_ajustar_canjes",
        {
            "seed": args.seed,
            "cliente_input_sha256": cliente_before_sha,
            "cliente_output_sha256": cliente_after_sha,
            "partida_clients": len(client_ids),
            "client_brackets": dict(bracket_counts),
            "age_birthdates": {rango: fecha for _, rango, fecha in RANGOS},
            "inventory_boost_min": args.inventory_boost_min,
            "inventory_boost_max": args.inventory_boost_max,
            "inventory_input_sha256": inv_before_sha,
            "inventory_output_sha256": inv_after_sha,
            "inventory_rows": len(inventario),
            "stock_before": {"min": min(before_stock), "max": max(before_stock), "zero": before_stock.count(0)},
            "stock_after": {"min": min(after_stock), "max": max(after_stock), "zero": after_stock.count(0)},
            "prizes_per_bracket": args.prizes_per_bracket,
            "prize_pools": {r: v for r, v in pool_by_bracket.items()},
            "canje_input_sha256": canje_before_sha,
            "canje_output_sha256": canje_after_sha,
            "source_canjes": source_canje_rows,
            "target_canjes": args.target_canjes,
            "canjes": len(canjes),
            "fecha_min": args.fecha_min,
            "fecha_max": args.fecha_max,
            "distinct_clients_used": len(clients_used),
            "distinct_prizes_used": len(prizes_used),
            "brackets_used": dict(brackets_used),
        },
    )


if __name__ == "__main__":
    main()
