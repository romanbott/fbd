#!/usr/bin/env -S uv run --script
# /// script
# dependencies = []
# ///

"""Agrega partidas con fechas nuevas para que al menos target_vip clientes-mes tengan 10 visitas."""

import argparse
import calendar
import csv
import datetime as dt
import hashlib
import json
import random
from collections import defaultdict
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
    parser.add_argument("--seed", type=int, default=20261221)
    parser.add_argument("--target-vip", type=int, default=60)
    parser.add_argument("--visits-required", type=int, default=10)
    parser.add_argument("--target-partidas", type=int, default=2000)
    args = parser.parse_args()

    _, maquinas = read_csv(args.work_dir / "Maquina.csv")
    branch_by_machine = {row["idMaquina"]: row["idSucursal"] for row in maquinas}
    game_by_machine = {row["idMaquina"]: row["idJuego"] for row in maquinas}
    active_machine_ids = [row["idMaquina"] for row in maquinas if row["Estado"] == "Activa"]
    if not active_machine_ids:
        raise SystemExit("No hay máquinas activas en Maquina.csv")
    active_games = {row["idJuego"] for row in maquinas if row["Estado"] == "Activa"}

    partida_path = args.work_dir / "Partida.csv"
    before_sha = sha256(partida_path)
    fieldnames, partidas = read_csv(partida_path)
    max_id = max((int(row["idPartida"]) for row in partidas), default=0)

    # visitas por (cliente, mes) y por (cliente, mes, sucursal)
    visits_by_client_month: defaultdict[tuple[str, str], set[tuple[str, str]]] = defaultdict(set)
    dates_by_client_month_branch: defaultdict[tuple[str, str, str], set[str]] = defaultdict(set)
    template_by_client_month: dict[tuple[str, str], dict[str, str]] = {}

    for row in partidas:
        client = row["idCliente"]
        month = row["fecha"][:7]
        branch = branch_by_machine.get(row["idMaquina"], "")
        visits_by_client_month[(client, month)].add((branch, row["fecha"]))
        dates_by_client_month_branch[(client, month, branch)].add(row["fecha"])
        template_by_client_month.setdefault((client, month), row)

    existing_vip = sum(1 for visits in visits_by_client_month.values() if len(visits) >= args.visits_required)
    candidates = []
    for key, visits in visits_by_client_month.items():
        if len(visits) < args.visits_required:
            candidates.append((len(visits), key))
    candidates.sort(key=lambda item: (-item[0], int(item[1][0]), item[1][1]))

    need = max(0, args.target_vip - existing_vip)
    selected = candidates[:need]
    rng = random.Random(args.seed)
    new_rows: list[dict[str, str]] = []
    added_by_group: list[tuple[str, str, int]] = []

    for current_visits, (client, month) in selected:
        template = template_by_client_month[(client, month)]
        branch = branch_by_machine.get(template["idMaquina"], "")
        if not branch:
            continue

        year, month_num = map(int, month.split("-"))
        days_in_month = calendar.monthrange(year, month_num)[1]
        used_dates = dates_by_client_month_branch[(client, month, branch)]
        available = [f"{year:04d}-{month_num:02d}-{day:02d}" for day in range(1, days_in_month + 1)
                     if f"{year:04d}-{month_num:02d}-{day:02d}" not in used_dates]
        rng.shuffle(available)

        missing = args.visits_required - current_visits
        added = 0
        for offset in range(min(missing, len(available))):
            max_id += 1
            new_date = available[offset]
            new_row = dict(template)
            new_row["idPartida"] = str(max_id)
            new_row["fecha"] = new_date
            new_row["hora"] = f"12:{offset % 60:02d}:00"
            new_row["PuntosGanados"] = "0"
            new_rows.append(new_row)
            dates_by_client_month_branch[(client, month, branch)].add(new_date)
            visits_by_client_month[(client, month)].add((branch, new_date))
            added += 1
        if added:
            added_by_group.append((client, month, added))

    vip_added_rows = len(new_rows)
    partidas.extend(new_rows)

    # Aumento de volumen hasta target_partidas usando las partidas existentes como plantilla.
    templates = list(partidas)
    used_games = {game_by_machine.get(row["idMaquina"]) for row in partidas}
    used_games.discard(None)
    allowed_machine_ids = [
        machine_id
        for machine_id in active_machine_ids
        if game_by_machine.get(machine_id) in used_games
    ]
    if not allowed_machine_ids:
        allowed_machine_ids = list(active_machine_ids)
    cold_active_games = active_games - used_games

    # Distribución sesgada: ~10% de las máquinas concentra ~80% de las partidas de volumen.
    hot_count = max(1, len(allowed_machine_ids) // 10)
    hot_machines = allowed_machine_ids[:hot_count]
    cold_machines = allowed_machine_ids[hot_count:] or hot_machines

    volume_rows: list[dict[str, str]] = []
    fecha_base = dt.date(2026, 1, 1)
    machine_usage: defaultdict[str, int] = defaultdict(int)
    while len(partidas) + len(volume_rows) < args.target_partidas:
        template = rng.choice(templates)
        max_id += 1
        fila = dict(template)
        fecha = fecha_base + dt.timedelta(days=rng.randrange(0, 365))
        segundo = rng.randrange(8 * 3600, 22 * 3600)
        if rng.random() < 0.80:
            machine = rng.choice(hot_machines)
        else:
            machine = rng.choice(cold_machines)
        fila["idPartida"] = str(max_id)
        fila["idMaquina"] = machine
        fila["fecha"] = fecha.isoformat()
        fila["hora"] = f"{segundo // 3600:02d}:{(segundo % 3600) // 60:02d}:{segundo % 60:02d}"
        fila["Puntaje"] = str(rng.randrange(0, 501))
        fila["PuntosGanados"] = "0"
        volume_rows.append(fila)
        machine_usage[machine] += 1

        client = fila["idCliente"]
        month = fila["fecha"][:7]
        branch = branch_by_machine.get(machine, "")
        visits_by_client_month[(client, month)].add((branch, fila["fecha"]))

    partidas.extend(volume_rows)
    write_csv(partida_path, fieldnames, partidas)
    after_sha = sha256(partida_path)

    final_vip = sum(1 for visits in visits_by_client_month.values() if len(visits) >= args.visits_required)
    print(f"Partidas aumentadas con seed={args.seed}, target_vip={args.target_vip}, target_partidas={args.target_partidas}")
    print(f"VIP antes: {existing_vip}; grupos seleccionados: {len(selected)}; filas VIP: {vip_added_rows}; filas volumen: {len(volume_rows)}; VIP después: {final_vip}")
    print(f"Partidas totales: {len(partidas)}")
    print(f"Juegos activos usados: {len(used_games)}; máquinas permitidas: {len(allowed_machine_ids)}; juegos activos sin partidas: {len(cold_active_games)}")

    update_manifest(
        args.manifest,
        "04_aumentar_partidas",
        {
            "seed": args.seed,
            "target_vip": args.target_vip,
            "target_partidas": args.target_partidas,
            "visits_required": args.visits_required,
            "input_sha256": before_sha,
            "output_sha256": after_sha,
            "existing_vip": existing_vip,
            "selected_groups": len(selected),
            "vip_added_rows": vip_added_rows,
            "volume_added_rows": len(volume_rows),
            "final_vip_estimate": final_vip,
            "total_partidas": len(partidas),
            "used_games": len(used_games),
            "allowed_machines": len(allowed_machine_ids),
            "hot_machines": len(hot_machines),
            "cold_active_games_estimate": len(cold_active_games),
            "distinct_machines_used_volume": len(machine_usage),
        },
    )


if __name__ == "__main__":
    main()
