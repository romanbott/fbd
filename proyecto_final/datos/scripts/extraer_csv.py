#!/usr/bin/env -S uv run --script
# /// script
# dependencies = []
# ///

"""Extrae filas INSERT de un DML SQL a un CSV por tabla."""

import argparse
import csv
import re
from collections import Counter
from pathlib import Path

INSERT_RE = re.compile(
    r"^\s*insert\s+into\s+([A-Za-z_][A-Za-z0-9_]*)\s*\(([^)]*)\)\s*"
    r"values\s*\((.*)\)\s*;\s*$",
    re.IGNORECASE | re.DOTALL,
)


def split_sql_values(text: str) -> list[str | None]:
    values: list[str | None] = []
    i = 0
    n = len(text)

    while i < n:
        while i < n and text[i].isspace():
            i += 1
        if i >= n:
            break

        if text[i] == "'":
            i += 1
            chars: list[str] = []
            while i < n:
                if text[i] == "'":
                    if i + 1 < n and text[i + 1] == "'":
                        chars.append("'")
                        i += 2
                    else:
                        i += 1
                        break
                else:
                    chars.append(text[i])
                    i += 1
            value: str | None = "".join(chars)
        else:
            start = i
            while i < n and text[i] != ",":
                i += 1
            token = text[start:i].strip()
            value = None if token.upper() == "NULL" else token

        values.append(value)

        while i < n and text[i].isspace():
            i += 1
        if i < n:
            if text[i] != ",":
                raise ValueError(f"Se esperaba coma en posición {i}: {text[i:i+30]!r}")
            i += 1

    return values


def parse_dml(path: Path) -> dict[str, tuple[list[str], list[list[str | None]]]]:
    tables: dict[str, tuple[list[str], list[list[str | None]]]] = {}

    with path.open(encoding="utf-8") as fh:
        for line_no, raw_line in enumerate(fh, start=1):
            line = raw_line.strip()
            if not line.lower().startswith("insert into "):
                continue

            match = INSERT_RE.match(line)
            if not match:
                raise ValueError(f"No se pudo interpretar la línea {line_no}: {line[:120]}")

            table = match.group(1)
            columns = [col.strip() for col in match.group(2).split(",")]
            values = split_sql_values(match.group(3))

            if len(values) != len(columns):
                raise ValueError(
                    f"Línea {line_no}: {table} tiene {len(columns)} columnas y {len(values)} valores"
                )

            if table not in tables:
                tables[table] = (columns, [])

            existing_columns, rows = tables[table]
            if existing_columns != columns:
                raise ValueError(f"Columnas inconsistentes para {table} en línea {line_no}")
            rows.append(values)

    return tables


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("input", type=Path, help="Archivo DML SQL de entrada")
    parser.add_argument("--output-dir", type=Path, required=True)
    args = parser.parse_args()

    tables = parse_dml(args.input)
    args.output_dir.mkdir(parents=True, exist_ok=True)

    total_rows = 0
    for table, (columns, rows) in sorted(tables.items()):
        out_path = args.output_dir / f"{table}.csv"
        with out_path.open("w", encoding="utf-8", newline="") as fh:
            writer = csv.writer(fh)
            writer.writerow(columns)
            writer.writerows(rows)
        total_rows += len(rows)
        print(f"{table:30s} {len(rows):6d} filas -> {out_path.name}")

    print(f"\nTablas: {len(tables)}, filas totales: {total_rows}")
    counts = Counter(len(rows) for columns, rows in tables.values())
    print("Distribución de filas por tabla:", dict(sorted(counts.items())))


if __name__ == "__main__":
    main()
