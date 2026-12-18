-- Procedimiento: sp_registrar_partida
-- Objetivo: registrar una partida en una máquina activa.
-- El disparador valida la máquina, la tarjeta y el saldo, calcula
-- PuntosGanados y descuenta el costo del juego.
-- Uso: CALL sp_registrar_partida(1, 1, 1, DATE '2026-12-01', TIME '12:00:00', 100);

CREATE OR REPLACE PROCEDURE sp_registrar_partida(
    p_idMaquina int,
    p_idCliente int,
    p_idTarjeta int,
    p_fecha date,
    p_hora time,
    p_puntaje int
)
AS $$
DECLARE
    v_idPartida int;
BEGIN
    SELECT MAX(idPartida)
    INTO v_idPartida
    FROM Partida;

    IF v_idPartida IS NULL THEN
        v_idPartida := 1;
    ELSE
        v_idPartida := v_idPartida + 1;
    END IF;

    INSERT INTO Partida (
        idPartida, idMaquina, idCliente, idTarjeta,
        fecha, hora, Puntaje, PuntosGanados
    )
    VALUES (
        v_idPartida, p_idMaquina, p_idCliente, p_idTarjeta,
        p_fecha, p_hora, p_puntaje, 0
    );
END;
$$ LANGUAGE plpgsql;
