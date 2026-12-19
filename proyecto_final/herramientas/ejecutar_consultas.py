#!/usr/bin/env -S uv run --script
# /// script
# dependencies = ["pandas", "psycopg[binary]", "sqlalchemy"]
# ///

"""Ejecuta las consultas SQL y genera tablas LaTeX con una muestra de resultados."""

import datetime as dt
import decimal
from pathlib import Path

import pandas as pd
from sqlalchemy import create_engine

BASE_DIR = Path(__file__).resolve().parent
PROJECT_DIR = BASE_DIR.parent
CONSULTAS_DIR = PROJECT_DIR / "SQL" / "consultas"
TABLAS_DIR = PROJECT_DIR / "secciones" / "consultas" / "tablas"
DSN = "postgresql://postgres:sim@127.0.0.1:15432/puellagame_sim"
MAX_FILAS = 5
MAX_FILAS_ANCHA = 20
COLUMNAS_PAGINA_ANCHA = 9

ENCABEZADOS = {
    "idsucursal": "ID de sucursal",
    "sucursal": "Sucursal",
    "totalmaquinas": "Total de máquinas",
    "juegosdisponibles": "Juegos disponibles",
    "tiposdejuego": "Tipos de juego",
    "maquinasactivas": "Máquinas activas",
    "totalpartidas": "Total de partidas",
    "clientesatendidos": "Clientes atendidos",
    "promediopartidasporcliente": "Promedio de partidas por cliente",
    "idjuego": "ID de juego",
    "juego": "Juego",
    "tipo": "Tipo",
    "costo": "Costo",
    "jugadoresdistintos": "Jugadores distintos",
    "ingresosestimados": "Ingresos estimados",
    "totalrecargas": "Total de recargas",
    "montorecaudado": "Monto recaudado",
    "metodopagomasutilizado": "Método de pago más utilizado",
    "idcliente": "ID de cliente",
    "nombre": "Nombre",
    "paterno": "Paterno",
    "materno": "Materno",
    "maquinas_activas": "Máquinas activas",
    "total_recargado": "Total recargado",
    "categoria": "Categoría",
    "unidades": "Unidades",
    "salario": "Salario",
    "anio": "Año",
    "mes": "Mes",
    "visitas": "Visitas",
    "anio_vip": "Año VIP",
    "mes_vip": "Mes VIP",
    "puntos_disponibles": "Puntos disponibles",
    "rfc": "RFC",
    "areaespecialidad": "Área de especialidad",
    "total_mantenimientos": "Total de mantenimientos",
    "maquinas_atendidas": "Máquinas atendidas",
    "tipos_mantenimiento": "Tipos de mantenimiento",
    "primer_mantenimiento": "Primer mantenimiento",
    "ultimo_mantenimiento": "Último mantenimiento",
    "posicion": "Posición",
    "partidas_jugadas": "Partidas jugadas",
    "puntos_ganados": "Puntos ganados",
    "idmaquina": "ID de máquina",
    "total_partidas": "Total de partidas",
    "clientes_distintos": "Clientes distintos",
    "ultima_partida": "Última partida",
    "total_valor_canjes": "Valor de canjes",
    "balance": "Balance",
    "resultado": "Resultado",
    "fecha": "Fecha",
    "puntos_generados": "Puntos generados",
}


def crear_engine():
    """Crea el engine SQLAlchemy para PostgreSQL usando psycopg."""
    return create_engine(DSN.replace("postgresql://", "postgresql+psycopg://", 1))


def escapar_latex(texto: str) -> str:
    """Escapa los caracteres especiales de LaTeX."""
    reemplazos = {
        "\\": r"\textbackslash{}",
        "&": r"\&",
        "%": r"\%",
        "$": r"\$",
        "#": r"\#",
        "_": r"\_",
        "{": r"\{",
        "}": r"\}",
        "~": r"\textasciitilde{}",
        "^": r"\textasciicircum{}",
    }
    return "".join(reemplazos.get(caracter, caracter) for caracter in str(texto))


def encabezado(columna) -> str:
    """Convierte el nombre de una columna en un encabezado legible."""
    clave = str(columna).strip().lower()
    if clave in ENCABEZADOS:
        return ENCABEZADOS[clave]
    texto = str(columna).replace("_", " ").strip()
    return texto[:1].upper() + texto[1:]


def lineas_encabezado(columna) -> list[str]:
    """Divide un encabezado largo en dos líneas balanceadas."""
    texto = encabezado(columna)
    palabras = texto.split()
    if len(palabras) <= 1 or len(texto) <= 12:
        return [texto]
    mejor_corte = 1
    mejor_ancho = len(texto)
    for corte in range(1, len(palabras)):
        izquierda = " ".join(palabras[:corte])
        derecha = " ".join(palabras[corte:])
        ancho = max(len(izquierda), len(derecha))
        if ancho < mejor_ancho:
            mejor_corte = corte
            mejor_ancho = ancho
    return [
        " ".join(palabras[:mejor_corte]),
        " ".join(palabras[mejor_corte:]),
    ]


def encabezado_latex(columna, alineacion: str) -> str:
    """Genera un encabezado en negritas, con salto de línea si es necesario."""
    lineas = [escapar_latex(linea) for linea in lineas_encabezado(columna)]
    if len(lineas) == 1:
        return r"\textbf{" + lineas[0] + "}"
    return (
        r"\textbf{\shortstack["
        + alineacion
        + "]{"
        + r"\\".join(lineas)
        + "}}"
    )


def formatear_valor(valor) -> str:
    """Formatea un valor para una celda de tabla LaTeX."""
    if hasattr(valor, "item"):
        valor = valor.item()
    if pd.isna(valor):
        return "--"
    if isinstance(valor, dt.datetime):
        return valor.strftime("%Y-%m-%d")
    if isinstance(valor, dt.date):
        return valor.isoformat()
    if isinstance(valor, decimal.Decimal):
        return f"{valor:,.2f}"
    if isinstance(valor, bool):
        return "Sí" if valor else "No"
    if isinstance(valor, int):
        return f"{valor:,}" if abs(valor) >= 1000 else str(valor)
    if isinstance(valor, float):
        return f"{valor:,.2f}"
    return escapar_latex(valor)


def generar_tabla(df: pd.DataFrame, nombre: str) -> str:
    """Genera el contenido LaTeX de la tabla con las primeras filas."""
    es_ancha = len(df.columns) >= COLUMNAS_PAGINA_ANCHA
    filas_mostradas = MAX_FILAS_ANCHA if es_ancha else MAX_FILAS
    tabla = df.head(filas_mostradas)
    columnas = list(tabla.columns)
    alineaciones = [
        "r" if pd.api.types.is_numeric_dtype(tabla[columna]) else "l"
        for columna in columnas
    ]
    alineacion = "".join(alineaciones)
    encabezados = [
        encabezado_latex(columna, alineacion_columna)
        for columna, alineacion_columna in zip(columnas, alineaciones)
    ]
    filas = [
        " & ".join(formatear_valor(valor) for valor in fila) + r" \\"
        for fila in tabla.itertuples(index=False, name=None)
    ]
    lineas = [
        r"\begin{table}[H]",
        r"\centering",
        r"\small",
        r"\setlength{\tabcolsep}{5pt}",
        r"\rowcolors{2}{white}{tablacebra}",
        f"\\caption{{Consulta {nombre}: primeras {filas_mostradas} filas de {len(df):,} resultados.}}",
        f"\\label{{tab:consulta_{nombre}}}",
        f"\\begin{{tabular}}{{{alineacion}}}",
        r"\toprule",
        " & ".join(encabezados) + r" \\",
        r"\midrule",
        *filas,
        r"\bottomrule",
        r"\end{tabular}",
        r"\rowcolors{1}{}{}",
        r"\end{table}",
    ]
    tabla_tex = "\n".join(lineas) + "\n"
    if es_ancha:
        tabla_tex = (
            "\\begin{paginaTablaAncha}\n"
            + tabla_tex
            + "\\end{paginaTablaAncha}\n"
        )
    return tabla_tex


def main() -> None:
    """Ejecuta todas las consultas y escribe sus tablas LaTeX."""
    TABLAS_DIR.mkdir(parents=True, exist_ok=True)
    for archivo in TABLAS_DIR.glob("*.tex"):
        archivo.unlink()
    engine = crear_engine()
    try:
        for ruta in sorted(CONSULTAS_DIR.glob("*.sql")):
            df = pd.read_sql(ruta.read_text(encoding="utf-8"), engine)
            aviso = "" if len(df) >= 50 else "  ADVERTENCIA: menos de 50 filas"
            print(f"{ruta.name}: {len(df):,} filas{aviso}")
            destino = TABLAS_DIR / f"{ruta.stem}.tex"
            destino.write_text(generar_tabla(df, ruta.stem), encoding="utf-8")
    finally:
        engine.dispose()


if __name__ == "__main__":
    main()
