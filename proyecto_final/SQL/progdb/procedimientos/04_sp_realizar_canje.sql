-- Procedimiento: sp_realizar_canje
-- Objetivo: registrar un canje de premio para un cliente.
-- El disparador valida edad, inventario y puntos, calcula PuntosUtilizados
-- y descuenta el inventario.
-- Uso: CALL sp_realizar_canje(1, 1, 1, 'RFC_ENCARGADO', DATE '2026-12-01', TIME '12:00:00', 1);

CREATE OR REPLACE PROCEDURE sp_realizar_canje(
    p_idSucursal int,
    p_idCliente int,
    p_idPremio int,
    p_rfcEncargado varchar(13),
    p_fecha date,
    p_hora time,
    p_cantidad int
)
AS $$
DECLARE
    v_idCanje int;
BEGIN
    SELECT MAX(idCanje)
    INTO v_idCanje
    FROM Canje;

    IF v_idCanje IS NULL THEN
        v_idCanje := 1;
    ELSE
        v_idCanje := v_idCanje + 1;
    END IF;

    INSERT INTO Canje (
        idCanje, idSucursal, idCliente, idPremio, rfc_EncargadoDePremio,
        fecha, hora, PuntosUtilizados, CantidadPremiosObtenidos
    )
    VALUES (
        v_idCanje, p_idSucursal, p_idCliente, p_idPremio, p_rfcEncargado,
        p_fecha, p_hora, 0, p_cantidad
    );
END;
$$ LANGUAGE plpgsql;
