-- Consulta 07
SELECT
    s.idsucursal,
    s.nombre AS sucursal,
    COUNT(m.idmaquina) AS maquinas_activas
    FROM sucursal s
    LEFT JOIN maquina m ON s.idsucursal = m.idsucursal
        AND m.estado = 'Activa'
    GROUP BY s.idsucursal, s.nombre
    ORDER BY s.idsucursal ASC;

