-- Disparador: trg_recarga_saldo
-- Objetivo: validar la recarga y sumar su monto al saldo de la tarjeta activa.
-- Se ejecuta después de insertar una fila en Recarga.

CREATE OR REPLACE FUNCTION trg_recarga_saldo_fn()
RETURNS trigger
AS $$
DECLARE
    v_tarjetas bigint;
BEGIN
    IF NEW.MontoAbonar IS NULL OR NEW.MontoAbonar <= 0 OR MOD(NEW.MontoAbonar, 10) <> 0 THEN
        RAISE EXCEPTION 'El monto de la recarga debe ser positivo y múltiplo de 10';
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

    UPDATE Tarjeta
    SET Saldo = Saldo + NEW.MontoAbonar
    WHERE idCliente = NEW.idCliente
      AND idTarjeta = NEW.idTarjeta;

    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER trg_recarga_saldo
    AFTER INSERT ON Recarga
    FOR EACH ROW
    EXECUTE PROCEDURE trg_recarga_saldo_fn();
