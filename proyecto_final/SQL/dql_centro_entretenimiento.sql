-- Proyecto final: Centro de Entretenimiento Familiar (PuellaGame)
-- Archivo: dql_centro_entretenimiento.sql
-- Generado por herramientas/armar_dql.sh a partir de SQL/consultas/NN.sql.
-- No editar este archivo a mano. Editar los archivos de SQL/consultas/.
--

-- Consulta 01
-- Cantidad de máquinas, juegos diferentes y tipos de juego disponibles en cada sucursal.
SELECT
    s.idSucursal,
    s.Nombre AS Sucursal,
    COUNT(m.idMaquina) AS TotalMaquinas,
    COUNT(DISTINCT j.idJuego) AS JuegosDisponibles,
    COUNT(DISTINCT j.Tipo) AS TiposDeJuego,
    COUNT(m.idMaquina) FILTER (
        WHERE m.Estado = 'Activa'
    ) AS MaquinasActivas
FROM Sucursal s
LEFT JOIN Maquina m
    ON s.idSucursal = m.idSucursal
LEFT JOIN Juego j
    ON m.idJuego = j.idJuego
GROUP BY s.idSucursal, s.Nombre
ORDER BY TotalMaquinas DESC;

-- Consulta 02
-- Número de partidas, clientes distintos y promedio de partidas por cliente en cada sucursal en noviembre de 2026.
WITH actividad AS (
    SELECT
        m.idSucursal,
        COUNT(p.idPartida) AS TotalPartidas,
        COUNT(DISTINCT p.idCliente) AS ClientesAtendidos
    FROM Maquina m
    LEFT JOIN Partida p
        ON m.idMaquina = p.idMaquina
        AND p.fecha >= DATE '2026-11-01'
        AND p.fecha < DATE '2026-12-01'
    GROUP BY m.idSucursal
)
SELECT
    s.Nombre AS Sucursal,
    a.TotalPartidas,
    a.ClientesAtendidos,
    ROUND(
        a.TotalPartidas::numeric /
        NULLIF(a.ClientesAtendidos, 0), 2
    ) AS PromedioPartidasPorCliente
FROM Sucursal s
LEFT JOIN actividad a
    ON s.idSucursal = a.idSucursal
ORDER BY TotalPartidas DESC NULLS LAST;
-- Consulta 03
-- Ranking de los juegos según partidas jugadas e ingresos
SELECT
    j.idJuego,
    j.Nombre AS Juego,
    j.Tipo,
    j.Costo,
    COUNT(p.idPartida) AS TotalPartidas,
    COUNT(DISTINCT p.idCliente) AS JugadoresDistintos,
    COUNT(p.idPartida) * j.Costo AS IngresosEstimados
FROM Juego j
JOIN Maquina m
    ON j.idJuego = m.idJuego
JOIN Partida p
    ON m.idMaquina = p.idMaquina
GROUP BY j.idJuego, j.Nombre, j.Tipo, j.Costo
ORDER BY TotalPartidas DESC;
-- Consulta 04
-- Total recaudado por sucursal y método de pago más utilizado según el número de recargas
WITH pagos AS (
    SELECT
        s.idSucursal,
        s.Nombre AS Sucursal,
        r.MetodoPago,
        COUNT(r.idRecarga) AS TotalRecargas,
        SUM(r.MontoAbonar) AS MontoRecaudado
    FROM Sucursal s
    JOIN Recarga r
        ON s.idSucursal = r.idSucursal
    GROUP BY
        s.idSucursal,
        s.Nombre,
        r.MetodoPago
),
totales AS (
    SELECT
        idSucursal,
        Sucursal,
        SUM(TotalRecargas)::bigint AS TotalRecargas,
        SUM(MontoRecaudado) AS MontoRecaudado
    FROM pagos
    GROUP BY idSucursal, Sucursal
),
metodos AS (
    SELECT
        idSucursal,
        MetodoPago,
        ROW_NUMBER() OVER (
            PARTITION BY idSucursal
            ORDER BY TotalRecargas DESC, MontoRecaudado DESC, MetodoPago ASC
        ) AS posicion
    FROM pagos
)
SELECT
    t.idSucursal,
    t.Sucursal,
    t.TotalRecargas,
    t.MontoRecaudado,
    m.MetodoPago AS MetodoPagoMasUtilizado
FROM totales t
INNER JOIN metodos m
    ON m.idSucursal = t.idSucursal
    AND m.posicion = 1
ORDER BY t.MontoRecaudado DESC, t.idSucursal ASC;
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


-- Consulta 06
SELECT
    c.idCliente,
    c.Nombre,
    c.Paterno,
    c.Materno
    FROM Cliente c
    WHERE NOT EXISTS ( SELECT 1 FROM Canje cj WHERE cj.idcliente = c.idcliente )
    ORDER BY c.paterno ASC, c.nombre ASC;


-- Consulta 07
SELECT
    s.idsucursal,
    s.nombre AS sucursal,
    COUNT(m.idmaquina) AS maquinas_activas
    FROM sucursal s
    LEFT JOIN maquina m ON s.idsucursal = m.idsucursal
        AND m.estado = 'Activa'
    GROUP BY s.idsucursal, s.nombre
    ORDER BY s.idsucursal ASC;


-- Consulta 08
-- Total recargado por sucursal durante noviembre de 2026.
SELECT
    s.idSucursal,
    s.Nombre AS sucursal,
    SUM(r.MontoAbonar) AS total_recargado
FROM Recarga r
INNER JOIN Sucursal s ON s.idSucursal = r.idSucursal
WHERE r.fecha >= DATE '2026-11-01'
  AND r.fecha < DATE '2026-12-01'
GROUP BY s.idSucursal, s.Nombre
ORDER BY total_recargado DESC, s.idSucursal ASC;

-- Consulta 09
-- premios con mayor demanda y al menos 10 unidades canjeadas
SELECT p.nombre, p.categoria, SUM(c.cantidadpremiosobtenidos) AS unidades
       FROM premio p INNER JOIN canje c ON c.idpremio = p.idpremio
       GROUP BY p.idpremio, p.nombre, p.categoria
       HAVING SUM(c.cantidadpremiosobtenidos) >= 10
       ORDER BY unidades DESC;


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


-- Consulta 11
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

-- Consulta 12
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

-- Consulta 13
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

-- Consulta 15
-- Top 5 clientes por puntos ganados en cada sucursal.
WITH puntos_cliente AS (
    SELECT
        s.idSucursal,
        s.Nombre AS sucursal,
        c.idCliente,
        c.Nombre,
        c.Paterno,
        COUNT(*) AS partidas_jugadas,
        SUM(p.PuntosGanados) AS puntos_ganados
    FROM Partida p
    INNER JOIN Maquina m ON m.idMaquina = p.idMaquina
    INNER JOIN Sucursal s ON s.idSucursal = m.idSucursal
    INNER JOIN Cliente c ON c.idCliente = p.idCliente
    GROUP BY s.idSucursal, s.Nombre, c.idCliente, c.Nombre, c.Paterno
),
ranking AS (
    SELECT
        pc.*,
        ROW_NUMBER() OVER (
            PARTITION BY pc.idSucursal
            ORDER BY pc.puntos_ganados DESC, pc.idCliente ASC
        ) AS posicion
    FROM puntos_cliente pc
)
SELECT
    idSucursal,
    sucursal,
    posicion,
    idCliente,
    Nombre,
    Paterno,
    partidas_jugadas,
    puntos_ganados
FROM ranking
WHERE posicion <= 5
ORDER BY idSucursal ASC, posicion ASC, idCliente ASC;

-- Consulta 16
-- Actividad de las máquinas activas: partidas, clientes, ingresos estimados y última fecha.
SELECT
    s.idSucursal,
    s.Nombre AS sucursal,
    m.idMaquina,
    j.Nombre AS juego,
    j.Tipo,
    j.Costo,
    COUNT(p.idPartida) AS total_partidas,
    COUNT(DISTINCT p.idCliente) AS clientes_distintos,
    COUNT(p.idPartida) * j.Costo AS ingresos_estimados,
    MAX(p.fecha) AS ultima_partida
FROM Maquina m
INNER JOIN Sucursal s ON s.idSucursal = m.idSucursal
INNER JOIN Juego j ON j.idJuego = m.idJuego
LEFT JOIN Partida p ON p.idMaquina = m.idMaquina
WHERE m.Estado = 'Activa'
GROUP BY s.idSucursal, s.Nombre, m.idMaquina, j.Nombre, j.Tipo, j.Costo
ORDER BY ingresos_estimados DESC, total_partidas DESC, m.idMaquina ASC;

-- Consulta 17
-- Balance por sucursal: recargas menos valor aproximado de premios canjeados.
WITH recargas AS (
    SELECT idSucursal,
           SUM(MontoAbonar) AS total_recargado
    FROM Recarga
    GROUP BY idSucursal
),
canjes AS (
    SELECT c.idSucursal,
           SUM(c.CantidadPremiosObtenidos * p.ValorAprox) AS total_valor_canjes
    FROM Canje c
    INNER JOIN Premio p ON p.idPremio = c.idPremio
    GROUP BY c.idSucursal
)
SELECT
    s.idSucursal,
    s.Nombre AS sucursal,
    COALESCE(r.total_recargado, 0) AS total_recargado,
    COALESCE(c.total_valor_canjes, 0) AS total_valor_canjes,
    COALESCE(r.total_recargado, 0) - COALESCE(c.total_valor_canjes, 0) AS balance,
    CASE
        WHEN COALESCE(r.total_recargado, 0) - COALESCE(c.total_valor_canjes, 0) > 0 THEN 'Superávit'
        WHEN COALESCE(r.total_recargado, 0) - COALESCE(c.total_valor_canjes, 0) < 0 THEN 'Déficit'
        ELSE 'Equilibrio'
    END AS resultado
FROM Sucursal s
LEFT JOIN recargas r ON r.idSucursal = s.idSucursal
LEFT JOIN canjes c ON c.idSucursal = s.idSucursal
ORDER BY balance DESC, s.idSucursal ASC;

-- Consulta 18
-- Actividad en todas las sucursales durante 2026
SELECT
    p.fecha::date AS fecha,
    COUNT(p.idPartida) AS total_partidas,
    COUNT(DISTINCT p.idCliente) AS jugadores_distintos,
    SUM(p.PuntosGanados) AS puntos_generados
FROM Partida p
WHERE p.fecha >= DATE '2026-01-01'
  AND p.fecha < DATE '2027-01-01'
GROUP BY p.fecha::date
ORDER BY fecha ASC;
