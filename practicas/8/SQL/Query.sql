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
