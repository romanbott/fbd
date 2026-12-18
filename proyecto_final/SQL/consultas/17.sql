-- Consulta 17
-- Top 5 clientes por puntos ganados en cada sucursal.
WITH puntos_cliente AS (
    SELECT
        s.idSucursal,
        s.Nombre AS sucursal,
        c.idCliente,
        c.Nombre,
        c.Paterno,
        COUNT(*) AS partidas_jugadas,
        SUM(p.PuntosGanados) AS puntos_ganados
    FROM Partida p
    INNER JOIN Maquina m ON m.idMaquina = p.idMaquina
    INNER JOIN Sucursal s ON s.idSucursal = m.idSucursal
    INNER JOIN Cliente c ON c.idCliente = p.idCliente
    GROUP BY s.idSucursal, s.Nombre, c.idCliente, c.Nombre, c.Paterno
),
ranking AS (
    SELECT
        pc.*,
        ROW_NUMBER() OVER (
            PARTITION BY pc.idSucursal
            ORDER BY pc.puntos_ganados DESC, pc.idCliente ASC
        ) AS posicion
    FROM puntos_cliente pc
)
SELECT
    idSucursal,
    sucursal,
    posicion,
    idCliente,
    Nombre,
    Paterno,
    partidas_jugadas,
    puntos_ganados
FROM ranking
WHERE posicion <= 5
ORDER BY idSucursal ASC, posicion ASC, idCliente ASC;
