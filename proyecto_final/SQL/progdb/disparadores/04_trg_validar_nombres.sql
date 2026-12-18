-- Disparador: trg_validar_nombres
-- Objetivo: validar que Nombre, Paterno y Materno no contengan números ni símbolos.
-- Se ejecuta antes de insertar o actualizar en las tablas de personas.

CREATE OR REPLACE FUNCTION trg_validar_nombre_fn()
RETURNS trigger
AS $$
BEGIN
    IF fn_nombre_valido(NEW.Nombre) = FALSE
       OR fn_nombre_valido(NEW.Paterno) = FALSE
       OR fn_nombre_valido(NEW.Materno) = FALSE THEN
        RAISE EXCEPTION 'Los nombres no pueden contener números ni símbolos';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER trg_validar_nombre_cliente
    BEFORE INSERT OR UPDATE ON Cliente
    FOR EACH ROW
    EXECUTE PROCEDURE trg_validar_nombre_fn();

CREATE OR REPLACE TRIGGER trg_validar_nombre_cajero
    BEFORE INSERT OR UPDATE ON Cajero
    FOR EACH ROW
    EXECUTE PROCEDURE trg_validar_nombre_fn();

CREATE OR REPLACE TRIGGER trg_validar_nombre_gerente
    BEFORE INSERT OR UPDATE ON Gerente
    FOR EACH ROW
    EXECUTE PROCEDURE trg_validar_nombre_fn();

CREATE OR REPLACE TRIGGER trg_validar_nombre_encargado
    BEFORE INSERT OR UPDATE ON EncargadoDePremio
    FOR EACH ROW
    EXECUTE PROCEDURE trg_validar_nombre_fn();

CREATE OR REPLACE TRIGGER trg_validar_nombre_tecnico
    BEFORE INSERT OR UPDATE ON Tecnico
    FOR EACH ROW
    EXECUTE PROCEDURE trg_validar_nombre_fn();
