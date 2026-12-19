#!/usr/bin/env -S uv run --script
# /// script
# dependencies = ["pandas", "psycopg[binary]", "sqlalchemy", "matplotlib"]
# ///

"""Genera las figuras del reporte a partir de consultas simples a PostgreSQL."""

from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import pandas as pd
from sqlalchemy import create_engine

BASE_DIR = Path(__file__).resolve().parent
PROJECT_DIR = BASE_DIR.parent
FIGURAS_DIR = PROJECT_DIR / "figuras" / "consultas"
DSN = "postgresql://postgres:sim@127.0.0.1:15432/puellagame_sim"

FIGURAS = [
    {
        "archivo": "consulta_08_recargas_sucursal.pdf",
        "titulo": "Recaudación por sucursal en noviembre de 2026",
        "sql": """
            SELECT s.Nombre AS sucursal, SUM(r.MontoAbonar) AS total_recargado
            FROM Recarga r
            INNER JOIN Sucursal s ON s.idSucursal = r.idSucursal
            WHERE r.fecha >= DATE '2026-11-01'
              AND r.fecha < DATE '2026-12-01'
            GROUP BY s.idSucursal, s.Nombre
            ORDER BY total_recargado DESC, s.idSucursal ASC
            LIMIT 10
        """,
        "tipo": "barh",
        "x": "sucursal",
        "y": "total_recargado",
        "xlabel": "Monto recargado (MXN)",
        "ylabel": "Sucursal",
    },
    {
        "archivo": "consulta_14_mantenimientos_especialidad.pdf",
        "titulo": "Mantenimientos realizados por especialidad técnica",
        "sql": """
            SELECT t.AreaEspecialidad AS especialidad,
                   COUNT(*) AS total_mantenimientos
            FROM Mantenimiento m
            INNER JOIN Tecnico t ON t.rfc = m.rfc_Tecnico
            GROUP BY t.AreaEspecialidad
            ORDER BY total_mantenimientos DESC, t.AreaEspecialidad ASC
            LIMIT 10
        """,
        "tipo": "bar",
        "x": "especialidad",
        "y": "total_mantenimientos",
        "xlabel": "Especialidad",
        "ylabel": "Mantenimientos",
    },
    {
        "archivo": "consulta_15_clientes_puntos.pdf",
        "titulo": "Clientes con más puntos ganados",
        "sql": """
            SELECT c.Nombre || ' ' || c.Paterno AS cliente,
                   SUM(p.PuntosGanados) AS puntos_ganados
            FROM Partida p
            INNER JOIN Cliente c ON c.idCliente = p.idCliente
            GROUP BY c.idCliente, c.Nombre, c.Paterno
            ORDER BY puntos_ganados DESC, c.idCliente ASC
            LIMIT 10
        """,
        "tipo": "barh",
        "x": "cliente",
        "y": "puntos_ganados",
        "xlabel": "Puntos ganados",
        "ylabel": "Cliente",
    },
    {
        "archivo": "consulta_16_ingresos_maquinas.pdf",
        "titulo": "Máquinas activas con mayor ingreso estimado",
        "sql": """
            SELECT 'Máquina ' || m.idMaquina || ' (' || j.Nombre || ')' AS maquina,
                   COUNT(p.idPartida) * j.Costo AS ingresos_estimados
            FROM Maquina m
            INNER JOIN Juego j ON j.idJuego = m.idJuego
            LEFT JOIN Partida p ON p.idMaquina = m.idMaquina
            WHERE m.Estado = 'Activa'
            GROUP BY m.idMaquina, j.Nombre, j.Costo
            ORDER BY ingresos_estimados DESC, m.idMaquina ASC
            LIMIT 10
        """,
        "tipo": "barh",
        "x": "maquina",
        "y": "ingresos_estimados",
        "xlabel": "Ingresos estimados (MXN)",
        "ylabel": "Máquina",
    },
    {
        "archivo": "consulta_09_premios_demanda.pdf",
        "titulo": "Premios con mayor demanda",
        "sql": """
            SELECT p.Nombre AS premio,
                   SUM(c.CantidadPremiosObtenidos) AS unidades_canjeadas
            FROM Premio p
            INNER JOIN Canje c ON c.idPremio = p.idPremio
            GROUP BY p.idPremio, p.Nombre
            ORDER BY unidades_canjeadas DESC, p.idPremio ASC
            LIMIT 10
        """,
        "tipo": "barh",
        "x": "premio",
        "y": "unidades_canjeadas",
        "xlabel": "Unidades canjeadas",
        "ylabel": "Premio",
    },
    {
        "archivo": "consulta_17_balance_sucursal.pdf",
        "titulo": "Sucursales con mayor balance",
        "sql": """
            WITH recargas AS (
                SELECT idSucursal,
                       SUM(MontoAbonar) AS total_recargado
                FROM Recarga
                GROUP BY idSucursal
            ),
            canjes AS (
                SELECT c.idSucursal,
                       SUM(c.CantidadPremiosObtenidos * p.ValorAprox) AS total_valor_canjes
                FROM Canje c
                INNER JOIN Premio p ON p.idPremio = c.idPremio
                GROUP BY c.idSucursal
            )
            SELECT s.Nombre AS sucursal,
                   COALESCE(r.total_recargado, 0) - COALESCE(c.total_valor_canjes, 0) AS balance
            FROM Sucursal s
            LEFT JOIN recargas r ON r.idSucursal = s.idSucursal
            LEFT JOIN canjes c ON c.idSucursal = s.idSucursal
            ORDER BY balance DESC, s.idSucursal ASC
            LIMIT 10
        """,
        "tipo": "barh",
        "x": "sucursal",
        "y": "balance",
        "xlabel": "Balance (MXN)",
        "ylabel": "Sucursal",
    },
]


def crear_engine():
    """Crea el engine SQLAlchemy para PostgreSQL usando psycopg."""
    return create_engine(DSN.replace("postgresql://", "postgresql+psycopg://", 1))


def graficar_actividad_diaria(engine) -> None:
    """Genera la figura de actividad diaria de la consulta 20."""
    archivo = FIGURAS_DIR / "consulta_18_actividad_diaria.pdf"
    sql = (PROJECT_DIR / "SQL" / "consultas" / "18.sql").read_text(encoding="utf-8")
    df = pd.read_sql(sql, engine)
    df["fecha"] = pd.to_datetime(df["fecha"])

    fig, (ax1, ax2) = plt.subplots(2, 1, figsize=(9, 6), sharex=True)

    ax1.plot(df["fecha"], df["total_partidas"], color="#4C72B0", label="Partidas")
    ax1.plot(
        df["fecha"],
        df["jugadores_distintos"],
        color="#DD8452",
        label="Jugadores distintos",
    )
    ax1.set_title("Actividad diaria en 2026", pad=28)
    ax1.set_ylabel("Partidas / jugadores")
    ax1.grid(axis="y", alpha=0.25)
    ax1.spines["top"].set_visible(False)
    ax1.spines["right"].set_visible(False)
    ax1.legend(
        frameon=False,
        loc="upper center",
        bbox_to_anchor=(0.5, 1.19),
        ncol=2,
    )

    ax2.plot(df["fecha"], df["puntos_generados"], color="#55A868")
    ax2.set_xlabel("Fecha")
    ax2.set_ylabel("Puntos generados")
    ax2.grid(axis="y", alpha=0.25)
    ax2.spines["top"].set_visible(False)
    ax2.spines["right"].set_visible(False)

    fig.autofmt_xdate()
    fig.tight_layout()
    fig.savefig(archivo, bbox_inches="tight")
    plt.close(fig)
    print(f"{archivo.name}: {len(df)} filas")


def main() -> None:
    """Ejecuta las consultas de cada figura y guarda las gráficas en PDF."""
    FIGURAS_DIR.mkdir(parents=True, exist_ok=True)
    engine = crear_engine()
    try:
        for figura in FIGURAS:
            df = pd.read_sql(figura["sql"], engine)
            fig, ax = plt.subplots(figsize=(8, 5))
            df.plot(
                kind=figura["tipo"],
                x=figura["x"],
                y=figura["y"],
                ax=ax,
                legend=False,
                color="#4C72B0",
            )
            if figura["tipo"] == "barh":
                ax.invert_yaxis()
                ax.grid(axis="x", alpha=0.25)
            else:
                ax.grid(axis="y", alpha=0.25)
                ax.tick_params(axis="x", rotation=30)
            ax.set_title(figura["titulo"])
            ax.set_xlabel(figura["xlabel"])
            ax.set_ylabel(figura["ylabel"])
            ax.spines["top"].set_visible(False)
            ax.spines["right"].set_visible(False)
            fig.tight_layout()
            destino = FIGURAS_DIR / figura["archivo"]
            fig.savefig(destino, bbox_inches="tight")
            plt.close(fig)
            print(f"{destino.name}: {len(df)} filas")
        graficar_actividad_diaria(engine)
    finally:
        engine.dispose()


if __name__ == "__main__":
    main()
