-- Consulta 01bis
-- Cantidad de sucursales por estado, con su estatus y contabilizando las máquinas instaladas.
WITH maquinas AS (
    SELECT
        idSucursal,
        COUNT(*) AS TotalMaquinas,
        COUNT(*) FILTER (
            WHERE Estado = 'Activa'
        ) AS MaquinasActivas
    FROM Maquina
    GROUP BY idSucursal
)
SELECT
    s.Estado,
    COUNT(*) AS TotalSucursales,
    COUNT(*) FILTER (
        WHERE s.Estatus = 'Activa'
    ) AS SucursalesActivas,
    COUNT(*) FILTER (
        WHERE s.Estatus = 'Inactiva'
    ) AS SucursalesInactivas,
    SUM(m.TotalMaquinas) AS TotalMaquinas,
    SUM(m.MaquinasActivas) AS MaquinasActivas
FROM Sucursal s
LEFT JOIN maquinas m
    ON s.idSucursal = m.idSucursal
GROUP BY s.Estado
ORDER BY TotalSucursales DESC;