-- Consulta 3
SELECT
    s.idsucursal,
    s.nombre AS sucursal,
    m.idmaquina,
    m.estado
FROM maquina m
INNER JOIN sucursal s ON m.idsucursal = s.idsucursal
WHERE m.estado IN ('Mantenimiento', 'Baja')
ORDER BY s.idsucursal ASC, m.estado ASC, m.idmaquina;

