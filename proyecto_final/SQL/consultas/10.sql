-- Consulta 10
SELECT
    SUM(montoabonar) AS dinero_obtenido
    FROM recarga
    WHERE fecha >= '2026-11-01'
    AND fecha < '2026-12-01';

