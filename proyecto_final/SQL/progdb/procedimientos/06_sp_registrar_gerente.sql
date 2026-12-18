-- Procedimiento: sp_registrar_gerente
-- Objetivo: registrar un gerente. Los nombres se validan en el disparador
-- trg_validar_nombre_gerente.
-- Uso: CALL sp_registrar_gerente(
--          'RFC', 'CURP', 'Nombre', 'Paterno', 'Materno',
--          DATE '1990-01-01', DATE '2020-01-01', 50000, 1, 'CEDULA'
--      );

CREATE OR REPLACE PROCEDURE sp_registrar_gerente(
    p_rfc varchar(13),
    p_curp varchar(18),
    p_nombre varchar(80),
    p_paterno varchar(80),
    p_materno varchar(80),
    p_fechaNacimiento date,
    p_fechaContratacion date,
    p_salario numeric,
    p_idSucursal int,
    p_cedula varchar(20)
)
AS $$
BEGIN
    INSERT INTO Gerente (
        rfc, CURP, Nombre, Paterno, Materno,
        FechaNacimiento, FechaContratacion, Salario,
        idSucursal, CedulaProfesional
    )
    VALUES (
        p_rfc, p_curp, p_nombre, p_paterno, p_materno,
        p_fechaNacimiento, p_fechaContratacion, p_salario,
        p_idSucursal, p_cedula
    );
END;
$$ LANGUAGE plpgsql;
