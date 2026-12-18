#!/usr/bin/env bash
#
# Arma SQL/dql_centro_entretenimiento.sql a partir de SQL/consultas/*.sql.
#
# Uso:
#   ./herramientas/armar_dql.sh

set -euo pipefail
export LC_ALL=C

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
SQL_DIR="$PROJECT_DIR/SQL"
QUERIES_DIR="$SQL_DIR/consultas"
OUTPUT="$SQL_DIR/dql_centro_entretenimiento.sql"

shopt -s nullglob
files=("$QUERIES_DIR"/*.sql)

if (( ${#files[@]} == 0 )); then
	echo "No se encontraron consultas en $QUERIES_DIR" >&2
	exit 1
fi

if (( ${#files[@]} < 15 )); then
	echo "Advertencia: hay menos de 15 consultas en $QUERIES_DIR" >&2
fi

TMP="$OUTPUT.tmp"
{
	printf '%s\n' \
		'-- Proyecto final: Centro de Entretenimiento Familiar (PuellaGame)' \
		'-- Archivo: dql_centro_entretenimiento.sql' \
		'-- Generado por herramientas/armar_dql.sh a partir de SQL/consultas/NN.sql.' \
		'-- No editar este archivo a mano. Editar los archivos de SQL/consultas/.' \
		'--' ''
	for f in "${files[@]}"; do
		cat "$f"
		printf '\n'
	done
} > "$TMP"

mv "$TMP" "$OUTPUT"

echo "Generado $OUTPUT con ${#files[@]} consultas."
