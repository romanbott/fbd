#!/usr/bin/env -S uv run --script
# /// script
# dependencies = ["pandas", "psycopg[binary]", "sqlalchemy"]
# ///

"""Simula la población de PuellaGame con pandas, SQLAlchemy y los procedimientos del proyecto."""

import datetime as dt
import random
from pathlib import Path

import pandas as pd
import psycopg
from sqlalchemy import create_engine

BASE_DIR = Path(__file__).resolve().parent
DSN = "postgresql://postgres:sim@127.0.0.1:15432/puellagame_sim"

SEED = 20261217
rng = random.Random(SEED)

VOLUMEN_PARTIDAS = 3000
POOL_MAQUINAS_PROPORCION = 0.6
TARGET_CANJES = 1700
PREMIO_POR_RANGO = 22
POOL_SUCURSALES = 60

FECHA_INICIO = dt.date(2026, 9, 1)
FECHA_FIN = dt.date(2026, 11, 30)
DIAS_RANGO = (FECHA_FIN - FECHA_INICIO).days

RANGOS_NACIMIENTO = [
    (dt.date(2014, 1, 1), dt.date(2018, 12, 31)),
    (dt.date(2009, 1, 1), dt.date(2012, 12, 31)),
    (dt.date(1966, 1, 1), dt.date(2006, 12, 31)),
]
METODOS = ["Efectivo", "Tarjeta Debito", "Tarjeta Credito", "Paypal"]


def leer_csv(name: str) -> pd.DataFrame:
    """Lee un CSV crudo desde el directorio del script."""
    return pd.read_csv(BASE_DIR / f"{name}.csv")


def leer_todos_csv() -> dict[str, pd.DataFrame]:
    """Lee todos los CSV requeridos y devuelve un diccionario nombre -> DataFrame."""
    nombres = [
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
        "Tarjeta",
        "Recarga",
        "Canje",
        "Partida",
    ]
    datos: dict[str, pd.DataFrame] = {}
    for nombre in nombres:
        try:
            datos[nombre] = leer_csv(nombre)
        except (
            OSError,
            pd.errors.EmptyDataError,
            pd.errors.ParserError,
            UnicodeDecodeError,
        ) as exc:
            raise SystemExit(f"No se pudo leer '{nombre}.csv': {exc}") from exc
    return datos


def crear_engine():
    """Crea el engine SQLAlchemy para PostgreSQL usando psycopg."""
    return create_engine(DSN.replace("postgresql://", "postgresql+psycopg://", 1))


def insertar_tabla(engine, table: str, df: pd.DataFrame) -> int:
    """Inserta un DataFrame en una tabla existente con DataFrame.to_sql."""
    insert_df = df.rename(columns=str.lower).copy()
    for column in insert_df.columns:
        if column.startswith("fecha"):
            insert_df[column] = pd.to_datetime(insert_df[column]).dt.date
    insert_df.to_sql(
        table.lower(),
        engine,
        if_exists="append",
        index=False,
        method="multi",
    )
    print(f"{table}: {len(df)}")
    return len(df)


def convertir_fechas_csv(df: pd.DataFrame) -> pd.DataFrame:
    """Convierte las columnas fecha y hora de texto a tipos de Python."""
    df = df.copy()
    df["fecha"] = pd.to_datetime(df["fecha"]).dt.date
    df["hora"] = pd.to_datetime(df["hora"], format="%H:%M:%S").dt.time
    return df


def ejecutar_procedimiento(conn, df: pd.DataFrame, call_sql: str) -> tuple[int, int]:
    """Ejecuta una llamada a procedimiento para cada fila."""
    ok = 0
    for row in df.itertuples(index=False, name=None):
        params = tuple(v.item() if hasattr(v, "item") else v for v in row)
        try:
            with conn.cursor() as cur:
                cur.execute(call_sql, params)
            ok += 1
        except psycopg.Error:
            pass
    return ok, len(df)


def fecha_hora_aleatoria() -> tuple[dt.date, dt.time]:
    """Genera una fecha y hora aleatorias dentro del rango de partidas."""
    fecha = FECHA_INICIO + dt.timedelta(days=rng.randrange(DIAS_RANGO + 1))
    return fecha, dt.time(rng.randrange(8, 22), rng.randrange(60), 0)


def cargar_cliente(engine, cliente: pd.DataFrame) -> int:
    """Asigna fechas de nacimiento aleatorias por rango de edad e inserta Cliente."""
    fechas = []
    for id_cliente in cliente["idCliente"]:
        inicio, fin = RANGOS_NACIMIENTO[int(id_cliente) % len(RANGOS_NACIMIENTO)]
        dias = (fin - inicio).days
        fechas.append(inicio + dt.timedelta(days=rng.randrange(dias + 1)))
    cliente["FechaNacimiento"] = fechas
    return insertar_tabla(engine, "Cliente", cliente)


def cargar_juego(engine, juego: pd.DataFrame) -> int:
    """Asigna un costo sesgado a cada juego e inserta Juego."""
    costs = [10 * (k + 1) for k in range(10)]
    weights = [3 ** (9 - k) for k in range(10)]
    juego["Costo"] = rng.choices(costs, weights=weights, k=len(juego))
    return insertar_tabla(engine, "Juego", juego)


def cargar_premio(engine, premio: pd.DataFrame) -> int:
    """Asigna puntos, categoría y valor aproximado a cada premio e inserta Premio."""
    premio["PuntosNecesarios"] = rng.choices(
        [20, 50, 100, 500, 1000, 2000, 4000, 10000],
        weights=[45, 25, 15, 8, 4, 2, 1, 1],
        k=len(premio),
    )
    premio["ValorAprox"] = premio["PuntosNecesarios"] / 2
    premio["Categoria"] = [
        "Bajo" if puntos <= 1000 else ("Medio" if puntos < 4000 else "Grande")
        for puntos in premio["PuntosNecesarios"]
    ]
    return insertar_tabla(engine, "Premio", premio)


def cargar_maquina(engine, maquina: pd.DataFrame) -> int:
    """Asigna estados a las máquinas con pesos e inserta Maquina."""
    maquina["Estado"] = rng.choices(
        ["Activa", "Mantenimiento", "Baja"],
        weights=[90, 8, 2],
        k=len(maquina),
    )
    return insertar_tabla(engine, "Maquina", maquina)


def cargar_inventario(engine, inventario: pd.DataFrame) -> int:
    """Aumenta el inventario disponible e inserta Inventario."""
    inventario["CantidadDisponible"] = [
        int(v) + rng.randint(150, 350) for v in inventario["CantidadDisponible"]
    ]
    return insertar_tabla(engine, "Inventario", inventario)


def crear_tarjetas(conn, engine, tarjetas: pd.DataFrame) -> dict[int, int]:
    """Crea las tarjetas con sp_crear_tarjeta y devuelve el mapa cliente→tarjeta activa."""
    branch_ids = (
        pd.read_sql('SELECT idsucursal AS "idSucursal" FROM sucursal ORDER BY idsucursal', engine)[
            "idSucursal"
        ]
        .astype(int)
        .tolist()
    )
    tarjetas["idSucursal"] = [branch_ids[i % len(branch_ids)] for i in range(len(tarjetas))]
    tarjetas["metodoPago"] = "Efectivo"
    tarjetas["fecha"] = dt.date(2000, 1, 1)
    tarjetas["hora"] = dt.time(0, 0, 0)
    tarjetas = tarjetas[
        ["idCliente", "idSucursal", "rfc_cajero", "metodoPago", "fecha", "hora"]
    ]
    ok, total = ejecutar_procedimiento(
        conn,
        tarjetas,
        "CALL sp_crear_tarjeta(%s::int, %s::int, %s::varchar, %s::varchar, %s::date, %s::time)",
    )
    print(f"sp_crear_tarjeta: {ok}/{total}")
    tarjetas_activas = pd.read_sql(
        'SELECT idcliente AS "idCliente", idtarjeta AS "idTarjeta" '
        "FROM tarjeta WHERE estatus = 'Activa' ORDER BY idcliente, idtarjeta",
        engine,
    )
    tarjeta_por_cliente = (
        tarjetas_activas.set_index("idCliente")["idTarjeta"].astype(int).to_dict()
    )
    return tarjeta_por_cliente


def registrar_recargas(
    conn,
    engine,
    partida_fuente: pd.DataFrame,
    recarga_fuente: pd.DataFrame,
    tarjeta_por_cliente: dict[int, int],
) -> None:
    """Genera una recarga por fila de Partida.csv con montos bajos y las registra."""
    recargas_raw = convertir_fechas_csv(recarga_fuente)
    recargas_raw["idTarjeta"] = recargas_raw["idCliente"].map(tarjeta_por_cliente)
    sucursal_ids = (
        pd.read_sql('SELECT idsucursal AS "idSucursal" FROM sucursal ORDER BY idsucursal', engine)[
            "idSucursal"
        ]
        .astype(int)
        .tolist()
    )
    cajero_rfcs = sorted(pd.read_sql("SELECT rfc FROM cajero", engine)["rfc"].tolist())
    branch_pool = rng.sample(sucursal_ids, k=POOL_SUCURSALES)

    nuevas = partida_fuente[["idCliente"]].copy()
    nuevas["idTarjeta"] = nuevas["idCliente"].map(tarjeta_por_cliente)
    nuevas["idSucursal"] = rng.choices(branch_pool, k=len(nuevas))
    nuevas["rfc_cajero"] = rng.choices(cajero_rfcs, k=len(nuevas))
    fechas_horas = [fecha_hora_aleatoria() for _ in range(len(nuevas))]
    nuevas["fecha"] = [fecha for fecha, _ in fechas_horas]
    nuevas["hora"] = [hora for _, hora in fechas_horas]
    nuevas["MontoAbonar"] = rng.choices(range(10, 501, 10), k=len(nuevas))
    nuevas["MetodoPago"] = rng.choices(METODOS, k=len(nuevas))

    recargas = pd.concat([recargas_raw, nuevas], ignore_index=True)
    recargas = recargas[
        [
            "idSucursal",
            "idCliente",
            "idTarjeta",
            "rfc_cajero",
            "MontoAbonar",
            "MetodoPago",
            "fecha",
            "hora",
        ]
    ].sort_values(["fecha", "hora"])
    ok, total = ejecutar_procedimiento(
        conn,
        recargas,
        "CALL sp_registrar_recarga(%s::int, %s::int, %s::int, %s::varchar, %s::numeric, %s::varchar, %s::date, %s::time)",
    )
    print(f"sp_registrar_recarga: {ok}/{total}")


def registrar_partidas(
    conn,
    engine,
    partida_fuente: pd.DataFrame,
    tarjeta_por_cliente: dict[int, int],
) -> None:
    """Genera partidas en volumen desde Partida.csv usando un pool de máquinas activas."""
    maquinas_activas = pd.read_sql(
        'SELECT idmaquina AS "idMaquina" FROM maquina WHERE estado = \'Activa\' ORDER BY idmaquina',
        engine,
    )
    active_ids = maquinas_activas["idMaquina"].astype(int).tolist()
    pool_size = max(1, int(len(active_ids) * POOL_MAQUINAS_PROPORCION))
    pool_ids = sorted(rng.sample(active_ids, k=pool_size))
    hot_count = max(1, len(pool_ids) // 10)
    hot_ids = pool_ids[:hot_count]
    cold_ids = pool_ids[hot_count:] or hot_ids

    indices = rng.choices(range(len(partida_fuente)), k=VOLUMEN_PARTIDAS)
    df = partida_fuente.iloc[indices][["idCliente", "Puntaje"]].reset_index(drop=True)
    df["idTarjeta"] = df["idCliente"].map(tarjeta_por_cliente)
    df["idMaquina"] = [
        rng.choice(hot_ids) if rng.random() < 0.80 else rng.choice(cold_ids)
        for _ in range(VOLUMEN_PARTIDAS)
    ]
    fechas_horas = [fecha_hora_aleatoria() for _ in range(VOLUMEN_PARTIDAS)]
    df["fecha"] = [fecha for fecha, _ in fechas_horas]
    df["hora"] = [hora for _, hora in fechas_horas]
    df = df[["idMaquina", "idCliente", "idTarjeta", "fecha", "hora", "Puntaje"]]
    df = df.sort_values(["fecha", "hora"])
    ok, total = ejecutar_procedimiento(
        conn,
        df,
        "CALL sp_registrar_partida(%s::int, %s::int, %s::int, %s::date, %s::time, %s::int)",
    )
    print(f"sp_registrar_partida: {ok}/{total}")


def obtener_clientes_rango(engine) -> pd.DataFrame:
    """Devuelve los clientes con partidas y su rango de edad."""
    return pd.read_sql(
        """
        SELECT DISTINCT p.idcliente AS "idCliente",
               CASE
                   WHEN c.fechanacimiento >= DATE '2014-01-01' THEN '3-12 Infantil'
                   WHEN c.fechanacimiento >= DATE '2009-01-01' THEN '13-17 Juvenil'
                   ELSE '18+ Adulto'
               END AS "RangoEdad"
        FROM partida p
        JOIN cliente c ON c.idcliente = p.idcliente
        ORDER BY 1
        """,
        engine,
    )


def obtener_premios_por_rango(engine) -> pd.DataFrame:
    """Devuelve un pool de premios por rango de edad con su sucursal."""
    return pd.read_sql(
        f"""
        WITH candidatos AS (
            SELECT p.idpremio AS "idPremio", p.rangoedad AS "RangoEdad",
                   i.idsucursal AS "idSucursal",
                   ROW_NUMBER() OVER (
                       PARTITION BY p.rangoedad ORDER BY md5(p.idpremio::text)
                   ) AS rn
            FROM premio p
            JOIN inventario i ON i.idpremio = p.idpremio
        )
        SELECT "idPremio", "RangoEdad", "idSucursal"
        FROM candidatos
        WHERE rn <= {PREMIO_POR_RANGO}
        ORDER BY 1
        """,
        engine,
    )


def registrar_canjes(conn, engine, canje_fuente: pd.DataFrame) -> None:
    """Genera y registra los intentos de canje con clientes, premios y fechas válidas."""
    clientes_rango = obtener_clientes_rango(engine)
    premios = obtener_premios_por_rango(engine)
    canje_base = convertir_fechas_csv(canje_fuente)
    indices = rng.choices(range(len(canje_base)), k=TARGET_CANJES)
    canjes = canje_base.iloc[indices].reset_index(drop=True)
    indices = rng.choices(range(len(clientes_rango)), k=TARGET_CANJES)
    clientes = clientes_rango.iloc[indices].reset_index(drop=True)
    canjes["idCliente"] = clientes["idCliente"].to_numpy()
    canjes["RangoEdad"] = clientes["RangoEdad"].to_numpy()
    canjes["fecha"] = [
        dt.date(2026, 1, 1) + dt.timedelta(days=rng.randrange(365))
        for _ in range(TARGET_CANJES)
    ]
    for rango, grupo in canjes.groupby("RangoEdad"):
        pool = premios[premios["RangoEdad"] == rango]
        indices = rng.choices(range(len(pool)), k=len(grupo))
        elegidos = pool.iloc[indices].reset_index(drop=True)
        canjes.loc[grupo.index, "idSucursal"] = elegidos["idSucursal"].to_numpy()
        canjes.loc[grupo.index, "idPremio"] = elegidos["idPremio"].to_numpy()
    canjes = canjes[
        [
            "idSucursal",
            "idCliente",
            "idPremio",
            "rfc_EncargadoDePremio",
            "fecha",
            "hora",
            "CantidadPremiosObtenidos",
        ]
    ].sort_values(["fecha", "hora"])
    ok, total = ejecutar_procedimiento(
        conn,
        canjes,
        "CALL sp_realizar_canje(%s::int, %s::int, %s::int, %s::varchar, %s::date, %s::time, %s::int)",
    )
    print(f"sp_realizar_canje: {ok}/{total}")


def main() -> None:
    """Orquesta la simulación intercalando generación con llamadas a PostgreSQL."""
    datos = leer_todos_csv()
    engine = crear_engine()
    with psycopg.connect(DSN, autocommit=True) as conn:
        insertar_tabla(engine, "Sucursal", datos["Sucursal"])
        cargar_cliente(engine, datos["Cliente"])
        for tabla in ["Telefono_Cliente", "Correo_Cliente"]:
            insertar_tabla(engine, tabla, datos[tabla])
        cargar_juego(engine, datos["Juego"])
        cargar_premio(engine, datos["Premio"])
        cargar_maquina(engine, datos["Maquina"])
        cargar_inventario(engine, datos["Inventario"])
        for tabla in [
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
        ]:
            insertar_tabla(engine, tabla, datos[tabla])

        tarjeta_por_cliente = crear_tarjetas(conn, engine, datos["Tarjeta"])
        registrar_recargas(
            conn, engine, datos["Partida"], datos["Recarga"], tarjeta_por_cliente
        )
        registrar_partidas(conn, engine, datos["Partida"], tarjeta_por_cliente)
        registrar_canjes(conn, engine, datos["Canje"])
    engine.dispose()


if __name__ == "__main__":
    main()
