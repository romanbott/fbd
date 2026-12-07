-- Consulta 1
SELECT *
    FROM juego
    WHERE tipo IN ('ritmo', 'velocidad')
        AND costo <= 30
    ORDER BY costo ASC, nombre ASC;

-- Consulta 2
SELECT
    nombre,
    valoraprox AS valor_monetario,
    puntosnecesarios AS puntos_requeridos
    FROM premio
    WHERE rangoedad = '18+ Adulto'
      AND categoria IN ('Medio');

--  Consulta 3
SELECT
    s.nombre AS sucursal,
    m.idmaquina,
    m.estado
FROM maquina m
INNER JOIN sucursal s ON m.idsucursal = s.idsucursal
WHERE m.estado IN ('Mantenimiento', 'Baja')
ORDER BY s.nombre ASC, m.estado ASC, m.idmaquina;

--  Consulta 4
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

--  Consulta 5
SELECT
    rfc,
    nombre,
    paterno,
    materno,
    horariotrabajo,
    'Cajero' AS puesto
    FROM cajero

UNION ALL

SELECT
    rfc,
    nombre,
    paterno,
    materno,
    horariotrabajo,
    'Encargado de premios' AS puesto
    FROM encargadodepremio

ORDER BY paterno ASC, nombre ASC;

--  Consulta 6
SELECT 
    c.idCliente, 
    c.Nombre, 
    c.Paterno, 
    c.Materno
    FROM Cliente c
    WHERE EXISTS (SELECT 1 FROM Recarga r WHERE r.idCliente = c.idCliente)
    AND EXISTS (SELECT 1 FROM Canje cj WHERE cj.idCliente = c.idCliente)
    ORDER BY c.paterno ASC, c.nombre ASC;

--  Consulta 7

--  Consulta 8

--  Consulta 9

--  Consulta 10
SELECT
    SUM(montoabonar) AS dinero_obtenido
FROM recarga
WHERE fecha >= '2026-11-01'
  AND fecha < '2026-12-01';

--  Consulta 11

--  Consulta 12

--  Consulta 13