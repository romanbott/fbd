-- Consulta 14
-- Visitas únicas por cliente, sucursal y mes.
SELECT
    v.idCliente,
    c.Nombre,
    c.Paterno,
    v.idSucursal,
    s.Nombre AS sucursal,
    EXTRACT(YEAR FROM v.fecha) AS anio,
    EXTRACT(MONTH FROM v.fecha) AS mes,
    COUNT(*) AS visitas
FROM v_visita v
INNER JOIN Cliente c ON c.idCliente = v.idCliente
INNER JOIN Sucursal s ON s.idSucursal = v.idSucursal
GROUP BY v.idCliente, c.Nombre, c.Paterno,
         v.idSucursal, s.Nombre,
         EXTRACT(YEAR FROM v.fecha), EXTRACT(MONTH FROM v.fecha)
ORDER BY anio ASC, mes ASC, visitas DESC, v.idCliente ASC;
