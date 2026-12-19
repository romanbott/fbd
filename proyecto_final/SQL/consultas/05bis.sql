-- Consulta 05bis
-- Muestra la cantidad de recargas, el monto recaudado y el método de pago más utilizado en cada sucursal
WITH pagos AS (
    SELECT
        s.idSucursal,
        s.Nombre AS Sucursal,
        r.MetodoPago,
        COUNT(r.idRecarga) AS TotalRecargas,
        SUM(r.MontoAbonar) AS MontoRecaudado
    FROM Sucursal s
    JOIN Recarga r
        ON s.idSucursal = r.idSucursal
    GROUP BY
        s.idSucursal,
        s.Nombre,
        r.MetodoPago
)
SELECT
    Sucursal,
    MetodoPago,
    TotalRecargas,
    MontoRecaudado
FROM pagos
ORDER BY Sucursal, TotalRecargas DESC;