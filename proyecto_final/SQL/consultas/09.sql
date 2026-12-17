-- Consulta 9
SELECT
    j.nombre AS juego,
    j.tipo,
    MIN(p.puntaje) AS puntos_minimos,
    MAX(p.puntaje) AS puntos_maximos,
    AVG(p.puntaje) AS promedio_puntos
    FROM juego j
    INNER JOIN maquina m ON j.idjuego = m.idjuego
    INNER JOIN partida p ON m.idmaquina = p.idmaquina
    GROUP BY j.idjuego, j.nombre, j.tipo
    ORDER BY promedio_puntos DESC;

