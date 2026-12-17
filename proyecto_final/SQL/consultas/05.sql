-- Consulta 5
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

