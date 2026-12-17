-- Consulta 11
-- premios con mayor demanda y al menos 10 unidades canjeadas
SELECT p.nombre, p.categoria, SUM(c.cantidadpremiosobtenidos) AS unidades
       FROM premio p INNER JOIN canje c ON c.idpremio = p.idpremio
       GROUP BY p.idpremio, p.nombre, p.categoria
       HAVING SUM(c.cantidadpremiosobtenidos) >= 10
       ORDER BY unidades DESC;

