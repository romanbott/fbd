-- Consulta 19
-- Balance por sucursal: recargas menos valor aproximado de premios canjeados.
WITH recargas AS (
    SELECT idSucursal,
           SUM(MontoAbonar) AS total_recargado
    FROM Recarga
    GROUP BY idSucursal
),
canjes AS (
    SELECT c.idSucursal,
           SUM(c.CantidadPremiosObtenidos * p.ValorAprox) AS total_valor_canjes
    FROM Canje c
    INNER JOIN Premio p ON p.idPremio = c.idPremio
    GROUP BY c.idSucursal
)
SELECT
    s.idSucursal,
    s.Nombre AS sucursal,
    COALESCE(r.total_recargado, 0) AS total_recargado,
    COALESCE(c.total_valor_canjes, 0) AS total_valor_canjes,
    COALESCE(r.total_recargado, 0) - COALESCE(c.total_valor_canjes, 0) AS balance,
    CASE
        WHEN COALESCE(r.total_recargado, 0) - COALESCE(c.total_valor_canjes, 0) > 0 THEN 'Superávit'
        WHEN COALESCE(r.total_recargado, 0) - COALESCE(c.total_valor_canjes, 0) < 0 THEN 'Déficit'
        ELSE 'Equilibrio'
    END AS resultado
FROM Sucursal s
LEFT JOIN recargas r ON r.idSucursal = s.idSucursal
LEFT JOIN canjes c ON c.idSucursal = s.idSucursal
ORDER BY balance DESC, s.idSucursal ASC;
