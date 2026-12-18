-- Función: fn_puntos_cliente
-- Objetivo: calcular el saldo de puntos de un cliente a partir de partidas y canjes.
-- Uso: SELECT fn_puntos_cliente(1);

CREATE OR REPLACE FUNCTION fn_puntos_cliente(p_idCliente int)
RETURNS int
AS $$
DECLARE
    v_ganados int;
    v_utilizados int;
    v_total int;
BEGIN
    SELECT SUM(PuntosGanados)
    INTO v_ganados
    FROM Partida
    WHERE idCliente = p_idCliente;

    IF v_ganados IS NULL THEN
        v_ganados := 0;
    END IF;

    SELECT SUM(PuntosUtilizados)
    INTO v_utilizados
    FROM Canje
    WHERE idCliente = p_idCliente;

    IF v_utilizados IS NULL THEN
        v_utilizados := 0;
    END IF;

    v_total := v_ganados - v_utilizados;
    RETURN v_total;
END;
$$ LANGUAGE plpgsql;
