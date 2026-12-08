#!/usr/bin/env bash
#
# Construye y empaqueta los entregables de la Práctica 08.
#
# Uso:
#   ./preparar_entrega.sh             # compila el PDF y genera el zip
#   ./preparar_entrega.sh --no-build  # solo empaqueta el PDF existente
#
# Estructura:
#   Practica08_DoblesComillas.zip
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
#       Practica08.pdf
#     README_DoblesComillas.pdf

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
OUTPUT_ZIP="$SCRIPT_DIR/Practica08_DoblesComillas.zip"

DOC_PDF="$SCRIPT_DIR/practica08.pdf"
README_PDF="$SCRIPT_DIR/../../README_DoblesComillas.pdf"
SQL_DIR="$SCRIPT_DIR/SQL"
DIAG_DIR="$SCRIPT_DIR/Diagramas"

REL_SVG="$SCRIPT_DIR/figuras/RelacionalDoblesComillas.svg"
REL_PDF="$SCRIPT_DIR/figuras/RelacionalDoblesComillas.pdf"
REL_PNG="$DIAG_DIR/RelacionalDoblesComillas.png"

BUILD=1
if [[ "${1:-}" == "--no-build" ]]; then
    BUILD=0
fi

# El SVG es la fuente del diagrama relacional. Si cambió, se regeneran
# el PDF que usa LaTeX y el PNG que se entrega.
if command -v rsvg-convert >/dev/null 2>&1; then
    if [[ "$REL_SVG" -nt "$REL_PDF" ]]; then
        echo "Regenerando figuras/RelacionalDoblesComillas.pdf desde el SVG..."
        rsvg-convert -f pdf -o "$REL_PDF" "$REL_SVG"
    fi
    if [[ "$REL_SVG" -nt "$REL_PNG" ]]; then
        echo "Regenerando Diagramas/RelacionalDoblesComillas.png desde el SVG..."
        rsvg-convert -w 6567 -h 5946 -o "$REL_PNG" "$REL_SVG"
    fi
fi

if [[ "$BUILD" -eq 1 ]]; then
    echo "Compilando practica08.pdf..."
    ( cd "$SCRIPT_DIR" && latexmk -pdf -interaction=nonstopmode practica08.tex )
fi

for f in "$DOC_PDF" "$README_PDF" \
         "$SQL_DIR/DDL.sql" "$SQL_DIR/DML.sql" "$SQL_DIR/Query.sql" \
         "$DIAG_DIR/ERDoblesComillas.drawio" "$DIAG_DIR/ERDoblesComillas.png" \
         "$DIAG_DIR/RelacionalDoblesComillas.drawio" \
         "$REL_SVG" "$REL_PDF" "$REL_PNG"; do
    if [[ ! -f "$f" ]]; then
        echo "Falta el archivo: $f" >&2
        exit 1
    fi
done

TMP="$(mktemp -d "${TMPDIR:-/tmp/opencode}/entrega08.XXXXXX")"
trap 'rm -rf "$TMP"' EXIT

mkdir -p "$TMP/Diagramas" "$TMP/SQL" "$TMP/Docs"

cp "$DIAG_DIR/ERDoblesComillas.drawio" "$DIAG_DIR/ERDoblesComillas.png" \
   "$DIAG_DIR/RelacionalDoblesComillas.drawio" "$REL_PNG" \
   "$TMP/Diagramas/"
cp "$SQL_DIR/DDL.sql" "$SQL_DIR/DML.sql" "$SQL_DIR/Query.sql" "$TMP/SQL/"
cp "$DOC_PDF" "$TMP/Docs/Practica08.pdf"
cp "$README_PDF" "$TMP/README_DoblesComillas.pdf"

rm -f "$OUTPUT_ZIP"
( cd "$TMP" && zip -rq "$OUTPUT_ZIP" Diagramas SQL Docs README_DoblesComillas.pdf )

echo "Contenido de $OUTPUT_ZIP:"
unzip -l "$OUTPUT_ZIP"
echo
echo "Listo: $OUTPUT_ZIP"
