#!/usr/bin/env bash
#
# Compila y empaqueta los entregables del Proyecto Final.
#
# Uso:
#   ./preparar_entrega.sh             # compila el reporte y genera el zip
#   ./preparar_entrega.sh --no-build  # solo empaqueta los PDF existentes
#   ./preparar_entrega.sh --render    # vuelve a renderizar los diagramas antes de compilar
#
# El README de entrega se toma de la raíz del repositorio:
#   ../README_DoblesComillas.pdf
#
# Estructura del zip:
#   ProyectoFinal_DoblesComillas.zip
#     README_DoblesComillas.pdf
#     Diagramas/
#       mer_centro_entretenimiento.drawio
#       mer_centro_entretenimiento.png
#       mr_centro_entretenimiento.drawio
#       mr_centro_entretenimiento.png
#       mrnorm_centro_entretenimiento.drawio   (opcional)
#       mrnorm_centro_entretenimiento.png      (opcional)
#     SQL/
#       ddl_centro_entretenimiento.sql
#       dml_centro_entretenimiento.sql
#       dql_centro_entretenimiento.sql
#       progdb_centro_entretenimiento.sql
#     Docs/
#       reporte_centro_entretenimiento.pdf

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
OUTPUT_ZIP="$SCRIPT_DIR/ProyectoFinal_DoblesComillas.zip"

REPORT_TEX="$SCRIPT_DIR/reporte_centro_entretenimiento.tex"
REPORT_PDF="$SCRIPT_DIR/reporte_centro_entretenimiento.pdf"
README_TEX="$SCRIPT_DIR/../README_DoblesComillas.tex"
README_PDF="$SCRIPT_DIR/../README_DoblesComillas.pdf"

SQL_DIR="$SCRIPT_DIR/SQL"
DIAG_DIR="$SCRIPT_DIR/Diagramas"
FIG_DIAG_DIR="$SCRIPT_DIR/figuras/diagramas"

DIAGRAM_BASES=(mer_centro_entretenimiento mr_centro_entretenimiento)
OPTIONAL_DIAGRAM_BASES=(mrnorm_centro_entretenimiento)

SQL_FILES=(
	ddl_centro_entretenimiento.sql
	dml_centro_entretenimiento.sql
	dql_centro_entretenimiento.sql
	progdb_centro_entretenimiento.sql
)

BUILD=1
RENDER=0

usage() {
	cat <<'EOF'
Uso: ./preparar_entrega.sh [opciones]

Opciones:
  --no-build   Empaqueta los PDF existentes sin recompilar.
  --render     Vuelve a renderizar los diagramas antes de compilar.
  -h, --help   Muestra esta ayuda.
EOF
}

for arg in "$@"; do
	case "$arg" in
		--no-build) BUILD=0 ;;
		--render) RENDER=1 ;;
		-h|--help)
			usage
			exit 0
			;;
		*)
			echo "Opción desconocida: $arg" >&2
			usage >&2
			exit 1
			;;
	esac
done

# Renderizar diagramas si se solicita.
if [[ "$RENDER" -eq 1 ]]; then
	RENDERER="$SCRIPT_DIR/../tools/render/drawio-render.js"

	if ! command -v node >/dev/null 2>&1; then
		echo "No se encontró node. No se pueden renderizar los diagramas." >&2
		exit 1
	fi

	if [[ ! -f "$RENDERER" ]]; then
		echo "No se encontró el renderizador: $RENDERER" >&2
		exit 1
	fi

	mkdir -p "$FIG_DIAG_DIR"

	for base in "${DIAGRAM_BASES[@]}" "${OPTIONAL_DIAGRAM_BASES[@]}"; do
		drawio="$DIAG_DIR/$base.drawio"

		[[ -f "$drawio" ]] || continue

		echo "Renderizando $base..."
		node "$RENDERER" "$drawio" -f svg -o "$FIG_DIAG_DIR" --no-backup
		node "$RENDERER" "$drawio" -f png -o "$DIAG_DIR" --no-backup

		if command -v rsvg-convert >/dev/null 2>&1; then
			rsvg-convert -f pdf -o "$FIG_DIAG_DIR/$base.pdf" "$FIG_DIAG_DIR/$base.svg"
		else
			echo "Advertencia: no se encontró rsvg-convert. No se regeneró $base.pdf." >&2
		fi
	done
fi

# Armar el DML final a partir de los fragmentos por tabla.
if [[ -f "$SCRIPT_DIR/herramientas/armar_dml.sh" ]]; then
	echo "Armando SQL/dml_centro_entretenimiento.sql..."
	bash "$SCRIPT_DIR/herramientas/armar_dml.sh"
fi

# Armar el DQL final a partir de las consultas.
if [[ -f "$SCRIPT_DIR/herramientas/armar_dql.sh" ]]; then
	echo "Armando SQL/dql_centro_entretenimiento.sql..."
	bash "$SCRIPT_DIR/herramientas/armar_dql.sh"
fi

# Armar progdb a partir de funciones, procedimientos y disparadores.
if [[ -f "$SCRIPT_DIR/herramientas/armar_progdb.sh" ]]; then
	echo "Armando SQL/progdb_centro_entretenimiento.sql..."
	bash "$SCRIPT_DIR/herramientas/armar_progdb.sh"
fi

# Compilar el reporte si se solicita.
if [[ "$BUILD" -eq 1 ]]; then
	echo "Compilando reporte..."
	( cd "$SCRIPT_DIR" && latexmk -pdf -interaction=nonstopmode reporte_centro_entretenimiento.tex )
fi

# Verificar archivos base.
for f in "$REPORT_PDF" "$README_PDF"; do
	if [[ ! -f "$f" ]]; then
		echo "Falta el archivo: $f" >&2
		exit 1
	fi
done

for name in "${SQL_FILES[@]}"; do
	if [[ ! -f "$SQL_DIR/$name" ]]; then
		echo "Falta el archivo: $SQL_DIR/$name" >&2
		exit 1
	fi
done

for base in "${DIAGRAM_BASES[@]}"; do
	for ext in drawio png; do
		if [[ ! -f "$DIAG_DIR/$base.$ext" ]]; then
			echo "Falta el archivo: $DIAG_DIR/$base.$ext" >&2
			exit 1
		fi
	done
done

INCLUDE_NORM=0
for base in "${OPTIONAL_DIAGRAM_BASES[@]}"; do
	if [[ -f "$DIAG_DIR/$base.drawio" || -f "$DIAG_DIR/$base.png" ]]; then
		for ext in drawio png; do
			if [[ ! -f "$DIAG_DIR/$base.$ext" ]]; then
				echo "Falta el archivo: $DIAG_DIR/$base.$ext" >&2
				exit 1
			fi
		done
		INCLUDE_NORM=1
	fi
done

if [[ "$INCLUDE_NORM" -eq 0 ]]; then
	echo "Advertencia: no se encontró el diagrama normalizado. El zip se generará sin mrnorm." >&2
fi

# Avisos de archivos más recientes que los PDF.
if find "$SCRIPT_DIR/secciones" -name '*.tex' -newer "$REPORT_PDF" -print -quit | grep -q .; then
	echo "Advertencia: hay secciones .tex más recientes que el reporte PDF. Recompila antes de empacar." >&2
fi

if [[ -f "$README_TEX" && "$README_TEX" -nt "$README_PDF" ]]; then
	echo "Advertencia: el README global tiene cambios más recientes que su PDF." >&2
fi

for base in "${DIAGRAM_BASES[@]}"; do
	if [[ "$DIAG_DIR/$base.drawio" -nt "$DIAG_DIR/$base.png" || "$DIAG_DIR/$base.drawio" -nt "$FIG_DIAG_DIR/$base.pdf" ]]; then
		echo "Advertencia: $base.drawio es más reciente que su PNG o PDF. Usa --render o vuelve a renderizar." >&2
	fi
done

TMP="$(mktemp -d "${TMPDIR:-/tmp/opencode}/proyectofinal.XXXXXX")"
trap 'rm -rf "$TMP"' EXIT

mkdir -p "$TMP/Diagramas" "$TMP/SQL" "$TMP/Docs"

cp "$REPORT_PDF" "$TMP/Docs/reporte_centro_entretenimiento.pdf"
cp "$README_PDF" "$TMP/README_DoblesComillas.pdf"

for name in "${SQL_FILES[@]}"; do
	cp "$SQL_DIR/$name" "$TMP/SQL/"
done

for base in "${DIAGRAM_BASES[@]}"; do
	cp "$DIAG_DIR/$base.drawio" "$DIAG_DIR/$base.png" "$TMP/Diagramas/"
done

if [[ "$INCLUDE_NORM" -eq 1 ]]; then
	for base in "${OPTIONAL_DIAGRAM_BASES[@]}"; do
		cp "$DIAG_DIR/$base.drawio" "$DIAG_DIR/$base.png" "$TMP/Diagramas/"
	done
fi

rm -f "$OUTPUT_ZIP"
( cd "$TMP" && zip -rq "$OUTPUT_ZIP" README_DoblesComillas.pdf Diagramas SQL Docs )

echo "Contenido de $OUTPUT_ZIP:"
unzip -l "$OUTPUT_ZIP"
echo
echo "Listo: $OUTPUT_ZIP"
