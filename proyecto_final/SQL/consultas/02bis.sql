-- Consulta 02bis
-- Cantidad de máquinas, juegos diferentes y tipos de juego disponibles en cada sucursal.
SELECT
    s.idSucursal,
    s.Nombre AS Sucursal,
    COUNT(m.idMaquina) AS TotalMaquinas,
    COUNT(DISTINCT j.idJuego) AS JuegosDisponibles,
    COUNT(DISTINCT j.Tipo) AS TiposDeJuego,
    COUNT(m.idMaquina) FILTER (
        WHERE m.Estado = 'Activa'
    ) AS MaquinasActivas
FROM Sucursal s
LEFT JOIN Maquina m
    ON s.idSucursal = m.idSucursal
LEFT JOIN Juego j
    ON m.idJuego = j.idJuego
GROUP BY s.idSucursal, s.Nombre
ORDER BY TotalMaquinas DESC;
