#!/usr/bin/env bash
#
# Empaqueta los entregables de la Tarea 05 sin modificar el repositorio.
#
# Estructura:
#   Tarea05_DoblesComillas.zip
#     Docs/
#       Tarea05.pdf
#     README_DoblesComillas.pdf

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
OUTPUT_ZIP="$SCRIPT_DIR/Tarea05_DoblesComillas.zip"

DOC_PDF="$SCRIPT_DIR/tarea05.pdf"
README_PDF="$SCRIPT_DIR/../../README_DoblesComillas.pdf"

for f in "$DOC_PDF" "$README_PDF"; do
	if [[ ! -f "$f" ]]; then
		echo "Falta el archivo: $f" >&2
		exit 1
	fi
done

if find "$SCRIPT_DIR" -maxdepth 2 -name '*.tex' -newer "$DOC_PDF" -print -quit | grep -q .; then
	echo "Advertencia: hay archivos .tex más recientes que tarea05.pdf; recompila antes de empacar." >&2
fi

TMP="$(mktemp -d /tmp/entrega05.XXXXXX)"
trap 'rm -rf "$TMP"' EXIT

mkdir -p "$TMP/Docs"
cp "$DOC_PDF" "$TMP/Docs/Tarea05.pdf"
cp "$README_PDF" "$TMP/README_DoblesComillas.pdf"

rm -f "$OUTPUT_ZIP"
( cd "$TMP" && zip -rq "$OUTPUT_ZIP" Docs README_DoblesComillas.pdf )

echo "Contenido de $OUTPUT_ZIP:"
unzip -l "$OUTPUT_ZIP"
echo
echo "Listo: $OUTPUT_ZIP"
