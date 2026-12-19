-- Consulta 16
-- Actividad de las máquinas activas: partidas, clientes, ingresos estimados y última fecha.
SELECT
    s.idSucursal,
    s.Nombre AS sucursal,
    m.idMaquina,
    j.Nombre AS juego,
    j.Tipo,
    j.Costo,
    COUNT(p.idPartida) AS total_partidas,
    COUNT(DISTINCT p.idCliente) AS clientes_distintos,
    COUNT(p.idPartida) * j.Costo AS ingresos_estimados,
    MAX(p.fecha) AS ultima_partida
FROM Maquina m
INNER JOIN Sucursal s ON s.idSucursal = m.idSucursal
INNER JOIN Juego j ON j.idJuego = m.idJuego
LEFT JOIN Partida p ON p.idMaquina = m.idMaquina
WHERE m.Estado = 'Activa'
GROUP BY s.idSucursal, s.Nombre, m.idMaquina, j.Nombre, j.Tipo, j.Costo
ORDER BY ingresos_estimados DESC, total_partidas DESC, m.idMaquina ASC;
