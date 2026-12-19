-- Consulta 05
SELECT 
    c.idCliente, 
    c.Nombre, 
    c.Paterno, 
    c.Materno
    FROM Cliente c
    WHERE EXISTS (SELECT 1 FROM Recarga r WHERE r.idCliente = c.idCliente)
    AND EXISTS (SELECT 1 FROM Canje cj WHERE cj.idCliente = c.idCliente)
    ORDER BY c.paterno ASC, c.nombre ASC;

