#!/usr/bin/env bash
#
# Empaqueta los entregables de la Práctica 07 sin modificar el repositorio.
#
# Estructura:
#   Practica07_DoblesComillas.zip
#     Diagramas/
#       ERDoblesComillas.drawio
#       ERDoblesComillas.png
#       RelacionalDoblesComillas.drawio
#       RelacionalDoblesComillas.png
#     SQL/
#       DDL.sql
#       DML.sql
#       Query.sql
#     Docs/
#       Practica07.pdf
#     README_DoblesComillas.pdf

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
OUTPUT_ZIP="$SCRIPT_DIR/Practica07_DoblesComillas.zip"

DOC_PDF="$SCRIPT_DIR/practica07.pdf"
README_PDF="$SCRIPT_DIR/../../README_DoblesComillas.pdf"
SQL_DIR="$SCRIPT_DIR/SQL"
DIAG_DIR="$SCRIPT_DIR/Diagramas"

for f in "$DOC_PDF" "$README_PDF" \
         "$SQL_DIR/DDL.sql" "$SQL_DIR/DML.sql" "$SQL_DIR/Query.sql" \
         "$DIAG_DIR/ERDoblesComillas.drawio" "$DIAG_DIR/ERDoblesComillas.png" \
         "$DIAG_DIR/RelacionalDoblesComillas.drawio" "$DIAG_DIR/RelacionalDoblesComillas.png"; do
    if [[ ! -f "$f" ]]; then
        echo "Falta el archivo: $f" >&2
        exit 1
    fi
done

TMP="$(mktemp -d /tmp/entrega07.XXXXXX)"
trap 'rm -rf "$TMP"' EXIT

mkdir -p "$TMP/Diagramas" "$TMP/SQL" "$TMP/Docs"

cp "$DIAG_DIR/ERDoblesComillas.drawio" "$DIAG_DIR/ERDoblesComillas.png" \
   "$DIAG_DIR/RelacionalDoblesComillas.drawio" "$DIAG_DIR/RelacionalDoblesComillas.png" \
   "$TMP/Diagramas/"
cp "$SQL_DIR/DDL.sql" "$SQL_DIR/DML.sql" "$SQL_DIR/Query.sql" "$TMP/SQL/"
cp "$DOC_PDF" "$TMP/Docs/Practica07.pdf"
cp "$README_PDF" "$TMP/README_DoblesComillas.pdf"

rm -f "$OUTPUT_ZIP"
( cd "$TMP" && zip -rq "$OUTPUT_ZIP" Diagramas SQL Docs README_DoblesComillas.pdf )

echo "Contenido de $OUTPUT_ZIP:"
unzip -l "$OUTPUT_ZIP"
echo
echo "Listo: $OUTPUT_ZIP"
