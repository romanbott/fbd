-- Consulta 10
-- empleados con salario superior al promedio de todos los empleados
-- trabajamos sobre la unión total de todas las subentidades de Empleado
WITH empleado AS (
     SELECT nombre, paterno, salario FROM cajero UNION ALL
     SELECT nombre, paterno, salario FROM gerente UNION ALL
     SELECT nombre, paterno, salario FROM encargadodepremio UNION ALL
     SELECT nombre, paterno, salario FROM tecnico
)
SELECT nombre, paterno, salario FROM empleado
       WHERE salario > (SELECT AVG(salario) FROM empleado)
       ORDER BY salario DESC;

