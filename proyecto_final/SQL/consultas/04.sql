-- Consulta 4
SELECT 
    s.idSucursal,
    s.Nombre AS sucursal,
    i.idArticulo,
    i.idPremio,
    p.Nombre AS premio,
    i.CantidadDisponible
FROM Sucursal s
LEFT JOIN Inventario i ON i.idSucursal = s.idSucursal
LEFT JOIN Premio p ON p.idPremio = i.idPremio
ORDER BY s.idSucursal, i.idArticulo;

