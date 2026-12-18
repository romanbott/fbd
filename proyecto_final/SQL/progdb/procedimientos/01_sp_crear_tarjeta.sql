-- Procedimiento: sp_crear_tarjeta
-- Objetivo: crear una tarjeta activa para un cliente e insertar su recarga inicial de $10.
-- Valida que el cliente no tenga otra tarjeta activa.
-- El cobro de emisión de $20 no se almacena; se documenta en el reporte.
-- Uso: CALL sp_crear_tarjeta(1, 1, 'RFC_CAJERO', 'Efectivo', DATE '2026-12-01', TIME '12:00:00');

CREATE OR REPLACE PROCEDURE sp_crear_tarjeta(
    p_idCliente int,
    p_idSucursal int,
    p_rfcCajero varchar(13),
    p_metodoPago varchar(30),
    p_fecha date,
    p_hora time
)
AS $$
DECLARE
    v_idTarjeta int;
    v_idRecarga int;
    v_activas bigint;
BEGIN
    SELECT COUNT(*)
    INTO v_activas
    FROM Tarjeta
    WHERE idCliente = p_idCliente
      AND Estatus = 'Activa';

    IF v_activas > 0 THEN
        RAISE EXCEPTION 'El cliente % ya tiene una tarjeta activa', p_idCliente;
    END IF;

    SELECT MAX(idTarjeta)
    INTO v_idTarjeta
    FROM Tarjeta
    WHERE idCliente = p_idCliente;

    IF v_idTarjeta IS NULL THEN
        v_idTarjeta := 1;
    ELSE
        v_idTarjeta := v_idTarjeta + 1;
    END IF;

    INSERT INTO Tarjeta (idCliente, idTarjeta, Saldo, rfc_cajero, Estatus)
    VALUES (p_idCliente, v_idTarjeta, 0, p_rfcCajero, 'Activa');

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
        v_idRecarga, p_idSucursal, p_idCliente, v_idTarjeta, p_rfcCajero,
        p_fecha, p_hora, 10.00, p_metodoPago
    );
END;
$$ LANGUAGE plpgsql;
