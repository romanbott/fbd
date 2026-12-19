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
