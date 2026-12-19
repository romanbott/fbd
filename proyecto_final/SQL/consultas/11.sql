-- Consulta 11
-- Juegos con al menos una máquina activa y sin partidas en ninguna de sus máquinas
SELECT j.idjuego, j.nombre, j.tipo FROM juego j
    WHERE EXISTS (
    	  SELECT 1 FROM maquina m WHERE m.idjuego = j.idjuego
	  AND m.estado = 'Activa'
	  ) AND NOT EXISTS (
          SELECT 1 FROM maquina m
	  INNER JOIN partida p ON p.idmaquina = m.idmaquina
	  WHERE m.idjuego = j.idjuego
    ) ORDER BY j.nombre ASC;
