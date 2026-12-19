#!/usr/bin/env bash
#
# Arma SQL/dml_centro_entretenimiento.sql a partir de los fragmentos por tabla
# en datos/dml_tablas/.
#
# Uso:
#   ./herramientas/armar_dml.sh

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
SHARDS_DIR="$PROJECT_DIR/datos/dml_tablas"
OUTPUT="$PROJECT_DIR/SQL/dml_centro_entretenimiento.sql"

TABLAS=(
	"cliente:Cliente"
	"telefono_cliente:Telefono_Cliente"
	"correo_cliente:Correo_Cliente"
	"cajero:Cajero"
	"cajerotelefono:CajeroTelefono"
	"cajerocorreo:CajeroCorreo"
	"sucursal:Sucursal"
	"juego:Juego"
	"premio:Premio"
	"gerente:Gerente"
	"gerentetelefono:GerenteTelefono"
	"gerentecorreo:GerenteCorreo"
	"encargadodepremio:EncargadoDePremio"
	"encargadodepremiotelefono:EncargadoDePremioTelefono"
	"encargadodepremiocorreo:EncargadoDePremioCorreo"
	"tecnico:Tecnico"
	"tecnicotelefono:TecnicoTelefono"
	"tecnicocorreo:TecnicoCorreo"
	"certificacion_tecnico:Certificacion_Tecnico"
	"tarjeta:Tarjeta"
	"maquina:Maquina"
	"inventario:Inventario"
	"mantenimiento:Mantenimiento"
	"recarga:Recarga"
	"partida:Partida"
	"canje:Canje"
)

TMP="$OUTPUT.tmp"
{
	printf '%s\n' \
		'-- Proyecto final: Centro de Entretenimiento Familiar (PuellaGame)' \
		'-- Archivo: dml_centro_entretenimiento.sql' \
		'-- Población de la base de datos.'

	for entrada in "${TABLAS[@]}"; do
		archivo="${entrada%%:*}"
		etiqueta="${entrada#*:}"
		ruta="$SHARDS_DIR/$archivo.sql"

		if [[ ! -f "$ruta" ]]; then
			echo "Falta el fragmento: $ruta" >&2
			exit 1
		fi

		filas="$(grep -c '^INSERT INTO ' "$ruta" || true)"
		if (( filas == 0 )); then
			echo "El fragmento no contiene inserciones: $ruta" >&2
			exit 1
		fi

		printf '\n--\n-- Tabla: %s (%s filas)\n--\n\n' "$etiqueta" "$filas"
		cat "$ruta"
	done
} > "$TMP"

mv "$TMP" "$OUTPUT"

echo "Generado $OUTPUT con ${#TABLAS[@]} tablas."
