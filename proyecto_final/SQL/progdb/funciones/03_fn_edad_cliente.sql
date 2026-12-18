-- Función: fn_edad_cliente
-- Objetivo: calcular la edad actual de un cliente.
-- Uso: SELECT fn_edad_cliente(1);

CREATE OR REPLACE FUNCTION fn_edad_cliente(p_idCliente int)
RETURNS int
AS $$
DECLARE
    v_anio_actual numeric;
    v_mes_actual numeric;
    v_dia_actual numeric;
    v_anio_nacimiento numeric;
    v_mes_nacimiento numeric;
    v_dia_nacimiento numeric;
    v_edad int;
BEGIN
    SELECT EXTRACT(YEAR FROM CURRENT_DATE),
           EXTRACT(MONTH FROM CURRENT_DATE),
           EXTRACT(DAY FROM CURRENT_DATE),
           EXTRACT(YEAR FROM FechaNacimiento),
           EXTRACT(MONTH FROM FechaNacimiento),
           EXTRACT(DAY FROM FechaNacimiento)
    INTO v_anio_actual, v_mes_actual, v_dia_actual,
         v_anio_nacimiento, v_mes_nacimiento, v_dia_nacimiento
    FROM Cliente
    WHERE idCliente = p_idCliente;

    v_edad := v_anio_actual - v_anio_nacimiento;

    IF v_mes_actual < v_mes_nacimiento
       OR (v_mes_actual = v_mes_nacimiento AND v_dia_actual < v_dia_nacimiento) THEN
        v_edad := v_edad - 1;
    END IF;

    RETURN v_edad;
END;
$$ LANGUAGE plpgsql;
