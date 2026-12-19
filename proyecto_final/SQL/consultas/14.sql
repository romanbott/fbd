-- Consulta 14
-- Mantenimientos realizados por técnico, su especialidad y máquinas atendidas.
SELECT
    t.rfc,
    t.Nombre,
    t.Paterno,
    t.AreaEspecialidad,
    COUNT(*) AS total_mantenimientos,
    COUNT(DISTINCT m.idMaquina) AS maquinas_atendidas,
    COUNT(DISTINCT m.Tipo) AS tipos_mantenimiento,
    MIN(m.fecha) AS primer_mantenimiento,
    MAX(m.fecha) AS ultimo_mantenimiento
FROM Tecnico t
INNER JOIN Mantenimiento m ON m.rfc_Tecnico = t.rfc
GROUP BY t.rfc, t.Nombre, t.Paterno, t.AreaEspecialidad
ORDER BY total_mantenimientos DESC, t.rfc ASC;
