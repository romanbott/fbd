-- Consulta 20
-- Actividad en todas las sucursales durante 2026
SELECT
    p.fecha::date AS fecha,
    COUNT(p.idPartida) AS total_partidas,
    COUNT(DISTINCT p.idCliente) AS jugadores_distintos,
    SUM(p.PuntosGanados) AS puntos_generados
FROM Partida p
WHERE p.fecha >= DATE '2026-01-01'
  AND p.fecha < DATE '2027-01-01'
GROUP BY p.fecha::date
ORDER BY fecha ASC;