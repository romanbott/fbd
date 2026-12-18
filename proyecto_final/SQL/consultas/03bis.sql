-- Consulta 03bis
-- Número de partidas, clientes distintos y promedio de partidas por cliente en cada sucursal en noviembre de 2026.
WITH actividad AS (
    SELECT
        m.idSucursal,
        COUNT(p.idPartida) AS TotalPartidas,
        COUNT(DISTINCT p.idCliente) AS ClientesAtendidos
    FROM Maquina m
    LEFT JOIN Partida p
        ON m.idMaquina = p.idMaquina
        AND p.fecha >= DATE '2026-11-01'
        AND p.fecha < DATE '2026-12-01'
    GROUP BY m.idSucursal
)
SELECT
    s.Nombre AS Sucursal,
    a.TotalPartidas,
    a.ClientesAtendidos,
    ROUND(
        a.TotalPartidas::numeric /
        NULLIF(a.ClientesAtendidos, 0), 2
    ) AS PromedioPartidasPorCliente
FROM Sucursal s
LEFT JOIN actividad a
    ON s.idSucursal = a.idSucursal
ORDER BY TotalPartidas DESC NULLS LAST;