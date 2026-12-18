-- Función: fn_nombre_valido
-- Objetivo: validar que un nombre solo contenga letras y espacios.
-- Uso: SELECT fn_nombre_valido('Juan Pérez');

CREATE OR REPLACE FUNCTION fn_nombre_valido(p_nombre varchar)
RETURNS boolean
AS $$
BEGIN
    IF p_nombre IS NULL THEN
        RETURN TRUE;
    END IF;

    IF p_nombre ~ '^[A-Za-zÁÉÍÓÚÜÑáéíóúüñ ]+$' THEN
        RETURN TRUE;
    ELSE
        RETURN FALSE;
    END IF;
END;
$$ LANGUAGE plpgsql;
