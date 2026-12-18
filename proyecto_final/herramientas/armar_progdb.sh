#!/usr/bin/env bash
#
# Arma SQL/progdb_centro_entretenimiento.sql a partir de los archivos de
# SQL/progdb/{funciones,procedimientos,disparadores}/*.sql.
#
# Uso:
#   ./herramientas/armar_progdb.sh

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
SQL_DIR="$PROJECT_DIR/SQL"
PROGDB_DIR="$SQL_DIR/progdb"
OUTPUT="$SQL_DIR/progdb_centro_entretenimiento.sql"

shopt -s nullglob

grupos=(funciones procedimientos disparadores)
files=()

for grupo in "${grupos[@]}"; do
	grupo_dir="$PROGDB_DIR/$grupo"
	grupo_files=("$grupo_dir"/*.sql)

	if (( ${#grupo_files[@]} == 0 )); then
		echo "No se encontraron archivos SQL en $grupo_dir" >&2
		exit 1
	fi

	files+=("${grupo_files[@]}")
done

TMP="$OUTPUT.tmp"
{
	printf '%s\n' \
		'-- Proyecto final: Centro de Entretenimiento Familiar (PuellaGame)' \
		'-- Archivo: progdb_centro_entretenimiento.sql' \
		'-- Generado por herramientas/armar_progdb.sh a partir de SQL/progdb/.' \
		'-- No editar este archivo a mano. Editar los archivos de SQL/progdb/.' \
		'-- Orden de carga: ddl -> dml -> progdb -> dql.' \
		'--' ''
	for f in "${files[@]}"; do
		printf '%s\n' "-- Fuente: ${f#"$SQL_DIR/"}"
		cat "$f"
		printf '\n'
	done
} > "$TMP"

mv "$TMP" "$OUTPUT"

echo "Generado $OUTPUT con ${#files[@]} objetos."
