-- Función: fn_es_vip
-- Objetivo: indicar si un cliente es VIP en el mes de una fecha.
-- Uso: SELECT fn_es_vip(1, DATE '2026-12-01');

CREATE OR REPLACE FUNCTION fn_es_vip(p_idCliente int, p_fecha date)
RETURNS boolean
AS $$
DECLARE
    v_anio numeric;
    v_mes numeric;
    v_coincidencias bigint;
BEGIN
    SELECT EXTRACT(YEAR FROM p_fecha), EXTRACT(MONTH FROM p_fecha)
    INTO v_anio, v_mes;

    SELECT COUNT(*)
    INTO v_coincidencias
    FROM v_vip_mensual
    WHERE idCliente = p_idCliente
      AND anio_vip = v_anio
      AND mes_vip = v_mes;

    IF v_coincidencias > 0 THEN
        RETURN TRUE;
    ELSE
        RETURN FALSE;
    END IF;
END;
$$ LANGUAGE plpgsql;
