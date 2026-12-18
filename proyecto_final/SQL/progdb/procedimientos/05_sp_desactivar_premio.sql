-- Procedimiento: sp_desactivar_premio
-- Objetivo: retirar un premio del catálogo mediante borrado lógico.
-- No elimina canjes ni inventario históricos.
-- Uso: CALL sp_desactivar_premio(1);

CREATE OR REPLACE PROCEDURE sp_desactivar_premio(p_idPremio int)
AS $$
DECLARE
    v_existentes bigint;
BEGIN
    SELECT COUNT(*)
    INTO v_existentes
    FROM Premio
    WHERE idPremio = p_idPremio;

    IF v_existentes = 0 THEN
        RAISE EXCEPTION 'El premio % no existe', p_idPremio;
    END IF;

    UPDATE Premio
    SET Estatus = 'Archivado'
    WHERE idPremio = p_idPremio;
END;
$$ LANGUAGE plpgsql;
