-- Consulta 06
SELECT
    c.idCliente,
    c.Nombre,
    c.Paterno,
    c.Materno
    FROM Cliente c
    WHERE NOT EXISTS ( SELECT 1 FROM Canje cj WHERE cj.idcliente = c.idcliente )
    ORDER BY c.paterno ASC, c.nombre ASC;

