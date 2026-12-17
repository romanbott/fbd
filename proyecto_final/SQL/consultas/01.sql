-- Consulta 1
SELECT *
    FROM juego
    WHERE tipo IN ('ritmo', 'velocidad')
        AND costo <= 30
    ORDER BY costo ASC, nombre ASC;

