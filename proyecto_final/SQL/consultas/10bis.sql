-- Consulta 10bis
-- Total recargado por sucursal durante noviembre de 2026.
SELECT
    s.idSucursal,
    s.Nombre AS sucursal,
    SUM(r.MontoAbonar) AS total_recargado
FROM Recarga r
INNER JOIN Sucursal s ON s.idSucursal = r.idSucursal
WHERE r.fecha >= DATE '2026-11-01'
  AND r.fecha < DATE '2026-12-01'
GROUP BY s.idSucursal, s.Nombre
ORDER BY total_recargado DESC, s.idSucursal ASC;
