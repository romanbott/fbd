-- Proyecto final: Centro de Entretenimiento Familiar (PuellaGame)
-- Archivo: dql_centro_entretenimiento.sql
-- Generado por herramientas/armar_dql.sh a partir de SQL/consultas/NN.sql.
-- No editar este archivo a mano. Editar los archivos de SQL/consultas/.
--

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


-- Consulta 3
SELECT
    s.idsucursal,
    s.nombre AS sucursal,
    m.idmaquina,
    m.estado
FROM maquina m
INNER JOIN sucursal s ON m.idsucursal = s.idsucursal
WHERE m.estado IN ('Mantenimiento', 'Baja')
ORDER BY s.idsucursal ASC, m.estado ASC, m.idmaquina;


-- Consulta 4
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


-- Consulta 6
SELECT 
    c.idCliente, 
    c.Nombre, 
    c.Paterno, 
    c.Materno
    FROM Cliente c
    WHERE EXISTS (SELECT 1 FROM Recarga r WHERE r.idCliente = c.idCliente)
    AND EXISTS (SELECT 1 FROM Canje cj WHERE cj.idCliente = c.idCliente)
    ORDER BY c.paterno ASC, c.nombre ASC;


-- Consulta 7
SELECT
    c.idCliente,
    c.Nombre,
    c.Paterno,
    c.Materno
    FROM Cliente c
    WHERE NOT EXISTS ( SELECT 1 FROM Canje cj WHERE cj.idcliente = c.idcliente )
    ORDER BY c.paterno ASC, c.nombre ASC;


-- Consulta 8
SELECT
    s.idsucursal,
    s.nombre AS sucursal,
    COUNT(m.idmaquina) AS maquinas_activas
    FROM sucursal s
    LEFT JOIN maquina m ON s.idsucursal = m.idsucursal
        AND m.estado = 'Activa'
    GROUP BY s.idsucursal, s.nombre
    ORDER BY s.idsucursal ASC;


-- Consulta 9
SELECT
    j.nombre AS juego,
    j.tipo,
    MIN(p.puntaje) AS puntos_minimos,
    MAX(p.puntaje) AS puntos_maximos,
    AVG(p.puntaje) AS promedio_puntos
    FROM juego j
    INNER JOIN maquina m ON j.idjuego = m.idjuego
    INNER JOIN partida p ON m.idmaquina = p.idmaquina
    GROUP BY j.idjuego, j.nombre, j.tipo
    ORDER BY promedio_puntos DESC;


-- Consulta 10
SELECT
    SUM(montoabonar) AS dinero_obtenido
    FROM recarga
    WHERE fecha >= '2026-11-01'
    AND fecha < '2026-12-01';


-- Consulta 10bis
-- Total recargado por sucursal y mes en todo el historial.
SELECT
    EXTRACT(YEAR FROM r.fecha) AS anio,
    EXTRACT(MONTH FROM r.fecha) AS mes,
    s.idSucursal,
    s.Nombre AS sucursal,
    SUM(r.MontoAbonar) AS total_recargado
FROM Recarga r
INNER JOIN Sucursal s ON s.idSucursal = r.idSucursal
GROUP BY EXTRACT(YEAR FROM r.fecha), EXTRACT(MONTH FROM r.fecha),
         s.idSucursal, s.Nombre
ORDER BY anio ASC, mes ASC, total_recargado DESC;

-- Consulta 11
-- premios con mayor demanda y al menos 10 unidades canjeadas
SELECT p.nombre, p.categoria, SUM(c.cantidadpremiosobtenidos) AS unidades
       FROM premio p INNER JOIN canje c ON c.idpremio = p.idpremio
       GROUP BY p.idpremio, p.nombre, p.categoria
       HAVING SUM(c.cantidadpremiosobtenidos) >= 10
       ORDER BY unidades DESC;


-- Consulta 12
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


-- Consulta 13
-- Juegos con al menos una máquina activa y sin partidas en ninguna de sus máquinas
SELECT j.idjuego, j.nombre, j.tipo FROM juego j
    WHERE EXISTS (
    	  SELECT 1 FROM maquina m WHERE m.idjuego = j.idjuego
	  AND m.estado = 'Activa'
	  ) AND NOT EXISTS (
          SELECT 1 FROM maquina m
	  INNER JOIN partida p ON p.idmaquina = m.idmaquina
	  WHERE m.idjuego = j.idjuego
    ) ORDER BY j.nombre ASC;

-- Consulta 14
-- Visitas únicas por cliente, sucursal y mes.
SELECT
    v.idCliente,
    c.Nombre,
    c.Paterno,
    v.idSucursal,
    s.Nombre AS sucursal,
    EXTRACT(YEAR FROM v.fecha) AS anio,
    EXTRACT(MONTH FROM v.fecha) AS mes,
    COUNT(*) AS visitas
FROM v_visita v
INNER JOIN Cliente c ON c.idCliente = v.idCliente
INNER JOIN Sucursal s ON s.idSucursal = v.idSucursal
GROUP BY v.idCliente, c.Nombre, c.Paterno,
         v.idSucursal, s.Nombre,
         EXTRACT(YEAR FROM v.fecha), EXTRACT(MONTH FROM v.fecha)
ORDER BY anio ASC, mes ASC, visitas DESC, v.idCliente ASC;

-- Consulta 15
-- Historial mensual de clientes VIP y sus puntos disponibles.
SELECT
    v.idCliente,
    c.Nombre,
    c.Paterno,
    v.anio_vip,
    v.mes_vip,
    fn_puntos_cliente(v.idCliente) AS puntos_disponibles
FROM v_vip_mensual v
INNER JOIN Cliente c ON c.idCliente = v.idCliente
ORDER BY v.anio_vip ASC, v.mes_vip ASC, v.idCliente ASC;

