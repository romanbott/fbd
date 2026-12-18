-- Disparador: trg_partida
-- Objetivo: validar máquina, tarjeta y saldo antes de una partida,
-- calcular PuntosGanados y descontar el costo del juego.
-- Se ejecuta antes de insertar una fila en Partida.

CREATE OR REPLACE FUNCTION trg_partida_fn()
RETURNS trigger
AS $$
DECLARE
    v_costo numeric;
    v_estado varchar(20);
    v_saldo numeric;
    v_tarjetas bigint;
BEGIN
    SELECT j.Costo, m.Estado
    INTO v_costo, v_estado
    FROM Maquina m
    JOIN Juego j ON j.idJuego = m.idJuego
    WHERE m.idMaquina = NEW.idMaquina;

    IF v_costo IS NULL THEN
        RAISE EXCEPTION 'La máquina % no existe', NEW.idMaquina;
    END IF;

    IF v_estado <> 'Activa' THEN
        RAISE EXCEPTION 'La máquina % no está activa', NEW.idMaquina;
    END IF;

    SELECT COUNT(*)
    INTO v_tarjetas
    FROM Tarjeta
    WHERE idCliente = NEW.idCliente
      AND idTarjeta = NEW.idTarjeta
      AND Estatus = 'Activa';

    IF v_tarjetas = 0 THEN
        RAISE EXCEPTION 'La tarjeta no existe o no está activa';
    END IF;

    SELECT Saldo
    INTO v_saldo
    FROM Tarjeta
    WHERE idCliente = NEW.idCliente
      AND idTarjeta = NEW.idTarjeta;

    IF v_saldo < v_costo THEN
        RAISE EXCEPTION 'Saldo insuficiente para jugar en la máquina %', NEW.idMaquina;
    END IF;

    NEW.PuntosGanados := fn_puntos_partida(
        NEW.idMaquina,
        NEW.idCliente,
        NEW.fecha,
        NEW.Puntaje
    );

    UPDATE Tarjeta
    SET Saldo = Saldo - v_costo
    WHERE idCliente = NEW.idCliente
      AND idTarjeta = NEW.idTarjeta;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER trg_partida
    BEFORE INSERT ON Partida
    FOR EACH ROW
    EXECUTE PROCEDURE trg_partida_fn();
