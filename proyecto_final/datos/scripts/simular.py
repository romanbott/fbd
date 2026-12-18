#!/usr/bin/env -S uv run --script
# /// script
# dependencies = ["psycopg[binary]"]
# ///

"""Simula la operación de PuellaGame usando CSVs de Mockaroo y los SP del proyecto."""

import argparse
import csv
import datetime as dt
import decimal
from collections import Counter
from pathlib import Path

import psycopg
from psycopg import sql


MASTER_TABLES = [
    "Sucursal",
    "Cliente",
    "Telefono_Cliente",
    "Correo_Cliente",
    "Juego",
    "Premio",
    "Maquina",
    "Inventario",
    "Gerente",
    "GerenteTelefono",
    "GerenteCorreo",
    "EncargadoDePremio",
    "EncargadoDePremioTelefono",
    "EncargadoDePremioCorreo",
    "Cajero",
    "CajeroTelefono",
    "CajeroCorreo",
    "Tecnico",
    "TecnicoTelefono",
    "TecnicoCorreo",
    "Certificacion_Tecnico",
    "Mantenimiento",
]


def read_rows(csv_dir: Path, table: str) -> list[dict[str, str]]:
    with (csv_dir / f"{table}.csv").open(encoding="utf-8", newline="") as fh:
        return list(csv.DictReader(fh))


def as_date(value: str) -> dt.date:
    return dt.date.fromisoformat(value)


def as_time(value: str) -> dt.time:
    return dt.time.fromisoformat(value)


def as_int(value: str) -> int:
    return int(value)


def as_decimal(value: str) -> decimal.Decimal:
    return decimal.Decimal(value)


def copy_table(conn: psycopg.Connection, csv_dir: Path, table: str) -> int:
    path = csv_dir / f"{table}.csv"
    with path.open(encoding="utf-8", newline="") as fh:
        reader = csv.reader(fh)
        columns = next(reader)

    table_ident = sql.Identifier(table.lower())
    columns_sql = sql.SQL(", ").join(sql.Identifier(col.lower()) for col in columns)
    copy_sql = sql.SQL(
        "COPY {} ({}) FROM STDIN WITH (FORMAT csv, HEADER TRUE, NULL '')"
    ).format(table_ident, columns_sql)

    with (csv_dir / f"{table}.csv").open(encoding="utf-8") as data_fh:
        with conn.cursor() as cur:
            with cur.copy(copy_sql) as copy:
                copy.write(data_fh.read())

    with conn.cursor() as cur:
        cur.execute(
            sql.SQL("SELECT COUNT(*) FROM {}").format(table_ident)
        )
        return int(cur.fetchone()[0])


def call_procedure(
    conn: psycopg.Connection,
    call_sql: str,
    params: tuple,
    log_fh,
    label: str,
    failures: Counter,
) -> bool:
    try:
        with conn.cursor() as cur:
            cur.execute(call_sql, params)
        return True
    except psycopg.Error as exc:
        failures[str(exc).splitlines()[0]] += 1
        log_fh.write(f"{label}\t{params!r}\t{exc}\n")
        return False


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument(
        "--dsn",
        default="postgresql://postgres:sim@127.0.0.1:15432/puellagame_sim",
    )
    parser.add_argument(
        "--csv-dir",
        type=Path,
        default=Path(__file__).resolve().parents[1] / "csv",
    )
    parser.add_argument(
        "--output-dir",
        type=Path,
        default=Path(__file__).resolve().parents[1] / "resultado",
    )
    args = parser.parse_args()
    args.output_dir.mkdir(parents=True, exist_ok=True)

    log_path = args.output_dir / "llamadas.log"
    summary_path = args.output_dir / "resumen_simulacion.txt"
    summary_lines: list[str] = []

    with psycopg.connect(args.dsn, autocommit=True) as conn:
        with log_path.open("w", encoding="utf-8") as log_fh:
            summary_lines.append("Carga de tablas maestras")
            for table in MASTER_TABLES:
                count = copy_table(conn, args.csv_dir, table)
                line = f"{table:30s} COPY {count:5d} filas"
                print(line)
                summary_lines.append(line)

            branch_ids = [as_int(row["idSucursal"]) for row in read_rows(args.csv_dir, "Sucursal")]

            # Tarjetas mediante sp_crear_tarjeta
            tarjeta_rows = read_rows(args.csv_dir, "Tarjeta")
            ok = 0
            failures: Counter = Counter()
            for index, row in enumerate(tarjeta_rows):
                id_cliente = as_int(row["idCliente"])
                id_sucursal = branch_ids[index % len(branch_ids)]
                success = call_procedure(
                    conn,
                    "CALL sp_crear_tarjeta(%s, %s, %s, %s, %s, %s)",
                    (
                        id_cliente,
                        id_sucursal,
                        row["rfc_cajero"],
                        "Efectivo",
                        dt.date(2000, 1, 1),
                        dt.time(0, 0, 0),
                    ),
                    log_fh,
                    f"sp_crear_tarjeta cliente={id_cliente}",
                    failures,
                )
                ok += int(success)
            line = f"sp_crear_tarjeta: {ok}/{len(tarjeta_rows)} exitosas"
            print(line)
            summary_lines.append(line)
            for msg, count in failures.most_common(10):
                summary_lines.append(f"  rechazo {count}: {msg}")

            with conn.cursor() as cur:
                cur.execute(
                    """
                    SELECT idCliente, idTarjeta
                    FROM Tarjeta
                    WHERE Estatus = 'Activa'
                    ORDER BY idCliente, idTarjeta
                    """
                )
                card_by_client = {}
                for id_cliente, id_tarjeta in cur.fetchall():
                    card_by_client.setdefault(int(id_cliente), int(id_tarjeta))

            # Recargas mediante sp_registrar_recarga
            recarga_rows = sorted(
                read_rows(args.csv_dir, "Recarga"),
                key=lambda r: (r["fecha"], r["hora"]),
            )
            ok = 0
            failures = Counter()
            for row in recarga_rows:
                id_cliente = as_int(row["idCliente"])
                id_tarjeta = card_by_client.get(id_cliente)
                if id_tarjeta is None:
                    failures["El cliente no tiene tarjeta activa"] += 1
                    log_fh.write(
                        f"sp_registrar_recarga idCliente={id_cliente}\t{(id_cliente,)}\tEl cliente no tiene tarjeta activa\n"
                    )
                    continue

                success = call_procedure(
                    conn,
                    "CALL sp_registrar_recarga(%s, %s, %s, %s, %s, %s, %s, %s)",
                    (
                        as_int(row["idSucursal"]),
                        id_cliente,
                        id_tarjeta,
                        row["rfc_cajero"],
                        as_decimal(row["MontoAbonar"]),
                        row["MetodoPago"],
                        as_date(row["fecha"]),
                        as_time(row["hora"]),
                    ),
                    log_fh,
                    f"sp_registrar_recarga idCliente={id_cliente}",
                    failures,
                )
                ok += int(success)
            line = f"sp_registrar_recarga: {ok}/{len(recarga_rows)} exitosas"
            print(line)
            summary_lines.append(line)
            for msg, count in failures.most_common(10):
                summary_lines.append(f"  rechazo {count}: {msg}")

            # Partidas mediante sp_registrar_partida
            partida_rows = sorted(
                read_rows(args.csv_dir, "Partida"),
                key=lambda r: (r["fecha"], r["hora"]),
            )
            ok = 0
            failures = Counter()
            for row in partida_rows:
                id_cliente = as_int(row["idCliente"])
                id_tarjeta = card_by_client.get(id_cliente)
                if id_tarjeta is None:
                    failures["El cliente no tiene tarjeta activa"] += 1
                    log_fh.write(
                        f"sp_registrar_partida idCliente={id_cliente}\t{(id_cliente,)}\tEl cliente no tiene tarjeta activa\n"
                    )
                    continue

                success = call_procedure(
                    conn,
                    "CALL sp_registrar_partida(%s, %s, %s, %s, %s, %s)",
                    (
                        as_int(row["idMaquina"]),
                        id_cliente,
                        id_tarjeta,
                        as_date(row["fecha"]),
                        as_time(row["hora"]),
                        as_int(row["Puntaje"]),
                    ),
                    log_fh,
                    f"sp_registrar_partida idCliente={id_cliente}",
                    failures,
                )
                ok += int(success)
            line = f"sp_registrar_partida: {ok}/{len(partida_rows)} exitosas"
            print(line)
            summary_lines.append(line)
            for msg, count in failures.most_common(10):
                summary_lines.append(f"  rechazo {count}: {msg}")

            # Canjes mediante sp_realizar_canje
            canje_rows = sorted(
                read_rows(args.csv_dir, "Canje"),
                key=lambda r: (r["fecha"], r["hora"]),
            )
            ok = 0
            failures = Counter()
            for row in canje_rows:
                success = call_procedure(
                    conn,
                    "CALL sp_realizar_canje(%s, %s, %s, %s, %s, %s, %s)",
                    (
                        as_int(row["idSucursal"]),
                        as_int(row["idCliente"]),
                        as_int(row["idPremio"]),
                        row["rfc_EncargadoDePremio"],
                        as_date(row["fecha"]),
                        as_time(row["hora"]),
                        as_int(row["CantidadPremiosObtenidos"]),
                    ),
                    log_fh,
                    f"sp_realizar_canje idCliente={row['idCliente']} idPremio={row['idPremio']}",
                    failures,
                )
                ok += int(success)
            line = f"sp_realizar_canje: {ok}/{len(canje_rows)} exitosas"
            print(line)
            summary_lines.append(line)
            for msg, count in failures.most_common(10):
                summary_lines.append(f"  rechazo {count}: {msg}")

        # Estadísticas finales
        with conn.cursor() as cur:
            summary_lines.append("\nConteo final de tablas")
            cur.execute(
                """
                SELECT table_name
                FROM information_schema.tables
                WHERE table_schema = 'public' AND table_type = 'BASE TABLE'
                ORDER BY table_name
                """
            )
            tables = [row[0] for row in cur.fetchall()]
            for table in tables:
                cur.execute(sql.SQL("SELECT COUNT(*) FROM {}").format(sql.Identifier(table)))
                count = cur.fetchone()[0]
                summary_lines.append(f"{table:25s} {count:6d}")

            summary_lines.append("\nIndicadores derivados")
            cur.execute("SELECT COUNT(*) FROM v_visita")
            summary_lines.append(f"v_visita: {cur.fetchone()[0]}")
            cur.execute("SELECT COUNT(*) FROM v_vip_mensual")
            summary_lines.append(f"v_vip_mensual: {cur.fetchone()[0]}")
            cur.execute(
                """
                SELECT COALESCE(MAX(visitas), 0)
                FROM (
                    SELECT COUNT(*) AS visitas
                    FROM v_visita
                    GROUP BY idCliente, idSucursal,
                             EXTRACT(YEAR FROM fecha), EXTRACT(MONTH FROM fecha)
                ) s
                """
            )
            summary_lines.append(f"max visitas cliente-sucursal-mes: {cur.fetchone()[0]}")
            cur.execute(
                """
                SELECT COUNT(*) FILTER (WHERE saldo < 0),
                       MIN(saldo), MAX(saldo)
                FROM (
                    SELECT c.idCliente,
                           COALESCE((SELECT SUM(PuntosGanados) FROM Partida p WHERE p.idCliente=c.idCliente),0)
                           - COALESCE((SELECT SUM(PuntosUtilizados) FROM Canje j WHERE j.idCliente=c.idCliente),0) AS saldo
                    FROM Cliente c
                ) p
                """
            )
            neg, minimo, maximo = cur.fetchone()
            summary_lines.append(
                f"clientes con saldo de puntos negativo: {neg}; min={minimo}; max={maximo}"
            )
            cur.execute(
                """
                WITH mov AS (
                    SELECT t.idCliente, t.idTarjeta, t.Saldo,
                           COALESCE((SELECT SUM(MontoAbonar) FROM Recarga r
                                     WHERE r.idCliente=t.idCliente AND r.idTarjeta=t.idTarjeta),0) AS recargas,
                           COALESCE((SELECT SUM(j.Costo)
                                     FROM Partida p
                                     JOIN Maquina m ON m.idMaquina=p.idMaquina
                                     JOIN Juego j ON j.idJuego=m.idJuego
                                     WHERE p.idCliente=t.idCliente AND p.idTarjeta=t.idTarjeta),0) AS costos
                    FROM Tarjeta t
                )
                SELECT COUNT(*),
                       COUNT(*) FILTER (WHERE Saldo <> recargas - costos),
                       COUNT(*) FILTER (WHERE recargas - costos < 0)
                FROM mov
                """
            )
            total_tarjetas, no_cuadra, derivado_neg = cur.fetchone()
            summary_lines.append(
                f"Tarjetas: {total_tarjetas}; saldo no cuadra: {no_cuadra}; saldo derivado negativo: {derivado_neg}"
            )

    summary_text = "\n".join(summary_lines) + "\n"
    summary_path.write_text(summary_text, encoding="utf-8")
    print("\n" + summary_text)
    print("Resumen escrito en", summary_path)


if __name__ == "__main__":
    main()
