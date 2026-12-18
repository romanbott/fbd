-- Consulta 10bis
-- Total recargado por sucursal y mes en todo el historial.
SELECT
    EXTRACT(YEAR FROM r.fecha) AS anio,
    EXTRACT(MONTH FROM r.fecha) AS mes,
    s.idSucursal,
    s.Nombre AS sucursal,
    SUM(r.MontoAbonar) AS total_recargado
FROM Recarga r
INNER JOIN Sucursal s ON s.idSucursal = r.idSucursal
GROUP BY EXTRACT(YEAR FROM r.fecha), EXTRACT(MONTH FROM r.fecha),
         s.idSucursal, s.Nombre
ORDER BY anio ASC, mes ASC, total_recargado DESC;
