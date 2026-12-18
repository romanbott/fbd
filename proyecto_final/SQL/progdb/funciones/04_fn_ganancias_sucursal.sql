-- Función: fn_ganancias_sucursal
-- Objetivo: calcular las ganancias de una sucursal durante 2026.
-- Ganancias = recargas de 2026 menos valor aproximado de premios canjeados en 2026.
-- Uso: SELECT fn_ganancias_sucursal(1);

CREATE OR REPLACE FUNCTION fn_ganancias_sucursal(p_idSucursal int)
RETURNS numeric
AS $$
DECLARE
    v_recargas numeric;
    v_premios numeric;
BEGIN
    SELECT SUM(MontoAbonar)
    INTO v_recargas
    FROM Recarga
    WHERE idSucursal = p_idSucursal
      AND fecha >= DATE '2026-01-01'
      AND fecha < DATE '2027-01-01';

    IF v_recargas IS NULL THEN
        v_recargas := 0;
    END IF;

    SELECT SUM(p.ValorAprox * c.CantidadPremiosObtenidos)
    INTO v_premios
    FROM Canje c
    JOIN Premio p ON p.idPremio = c.idPremio
    WHERE c.idSucursal = p_idSucursal
      AND c.fecha >= DATE '2026-01-01'
      AND c.fecha < DATE '2027-01-01';

    IF v_premios IS NULL THEN
        v_premios := 0;
    END IF;

    RETURN v_recargas - v_premios;
END;
$$ LANGUAGE plpgsql;
