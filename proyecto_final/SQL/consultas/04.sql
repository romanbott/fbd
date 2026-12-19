-- Consulta 04
-- Total recaudado por sucursal y método de pago más utilizado según el número de recargas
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
),
totales AS (
    SELECT
        idSucursal,
        Sucursal,
        SUM(TotalRecargas)::bigint AS TotalRecargas,
        SUM(MontoRecaudado) AS MontoRecaudado
    FROM pagos
    GROUP BY idSucursal, Sucursal
),
metodos AS (
    SELECT
        idSucursal,
        MetodoPago,
        ROW_NUMBER() OVER (
            PARTITION BY idSucursal
            ORDER BY TotalRecargas DESC, MontoRecaudado DESC, MetodoPago ASC
        ) AS posicion
    FROM pagos
)
SELECT
    t.idSucursal,
    t.Sucursal,
    t.TotalRecargas,
    t.MontoRecaudado,
    m.MetodoPago AS MetodoPagoMasUtilizado
FROM totales t
INNER JOIN metodos m
    ON m.idSucursal = t.idSucursal
    AND m.posicion = 1
ORDER BY t.MontoRecaudado DESC, t.idSucursal ASC;