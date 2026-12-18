-- Procedimiento: sp_registrar_recarga
-- Objetivo: registrar una recarga en una tarjeta activa.
-- El disparador valida el monto y la tarjeta activa, y actualiza el saldo.
-- Uso: CALL sp_registrar_recarga(1, 1, 1, 'RFC_CAJERO', 100, 'Efectivo', DATE '2026-12-01', TIME '12:00:00');

CREATE OR REPLACE PROCEDURE sp_registrar_recarga(
    p_idSucursal int,
    p_idCliente int,
    p_idTarjeta int,
    p_rfcCajero varchar(13),
    p_monto numeric,
    p_metodoPago varchar(30),
    p_fecha date,
    p_hora time
)
AS $$
DECLARE
    v_idRecarga int;
BEGIN
    SELECT MAX(idRecarga)
    INTO v_idRecarga
    FROM Recarga;

    IF v_idRecarga IS NULL THEN
        v_idRecarga := 1;
    ELSE
        v_idRecarga := v_idRecarga + 1;
    END IF;

    INSERT INTO Recarga (
        idRecarga, idSucursal, idCliente, idTarjeta, rfc_cajero,
        fecha, hora, MontoAbonar, MetodoPago
    )
    VALUES (
        v_idRecarga, p_idSucursal, p_idCliente, p_idTarjeta, p_rfcCajero,
        p_fecha, p_hora, p_monto, p_metodoPago
    );
END;
$$ LANGUAGE plpgsql;
