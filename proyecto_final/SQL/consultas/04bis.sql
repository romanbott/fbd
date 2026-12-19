-- Consulta 04bis
-- Ranking de los juegos según partidas jugadas e ingresos
SELECT
    j.idJuego,
    j.Nombre AS Juego,
    j.Tipo,
    j.Costo,
    COUNT(p.idPartida) AS TotalPartidas,
    COUNT(DISTINCT p.idCliente) AS JugadoresDistintos,
    COUNT(p.idPartida) * j.Costo AS IngresosEstimados
FROM Juego j
JOIN Maquina m
    ON j.idJuego = m.idJuego
JOIN Partida p
    ON m.idMaquina = p.idMaquina
GROUP BY j.idJuego, j.Nombre, j.Tipo, j.Costo
ORDER BY TotalPartidas DESC;