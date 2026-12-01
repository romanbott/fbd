-- Clientes cuyo nombre empiece con la letra R
SELECT * from cliente WHERE nombre LIKE 'R%';

-- Canjes que se hayan realizado después del 1 de octubre del 2026 pero antes
-- del 3 de noviembre del 2026
SELECT * FROM Canje WHERE fecha > '2026-10-01' AND fecha < '2026-11-03';

-- Gerentes que hayan nacido en el mes de noviembre
SELECT * FROM Gerente WHERE EXTRACT(MONTH FROM FechaNacimiento) = 11;

-- Premios cuyo rango de edad sea juvenil y cuyo puntos necesarios sea mayor a
-- 2000
SELECT * FROM Premio WHERE RangoEdad LIKE '%Juvenil' AND PuntosNecesarios > 2000;

-- Todos las recargas que actualmente se tengan registradas en la base
SELECT * FROM Recarga;
