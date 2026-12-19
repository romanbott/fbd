-- Disparador: trg_canje
-- Objetivo: validar premio, puntos, edad e inventario antes de un canje,
-- calcular PuntosUtilizados y descontar el inventario.
-- Se ejecuta antes de insertar una fila en Canje.

CREATE OR REPLACE FUNCTION trg_canje_fn()
RETURNS trigger
AS $$
DECLARE
    v_puntos int;
    v_rango varchar(20);
    v_estatus varchar(20);
    v_stock int;
    v_edad int;
    v_anio_actual numeric;
    v_mes_actual numeric;
    v_dia_actual numeric;
    v_anio_nacimiento numeric;
    v_mes_nacimiento numeric;
    v_dia_nacimiento numeric;
BEGIN
    SELECT PuntosNecesarios, RangoEdad, Estatus
    INTO v_puntos, v_rango, v_estatus
    FROM Premio
    WHERE idPremio = NEW.idPremio;

    IF v_puntos IS NULL THEN
        RAISE EXCEPTION 'El premio % no existe', NEW.idPremio;
    END IF;

    IF v_estatus <> 'Activo' THEN
        RAISE EXCEPTION 'El premio % no está activo', NEW.idPremio;
    END IF;

    IF NEW.CantidadPremiosObtenidos IS NULL OR NEW.CantidadPremiosObtenidos <= 0 THEN
        RAISE EXCEPTION 'La cantidad de premios debe ser mayor a cero';
    END IF;

    NEW.PuntosUtilizados := NEW.CantidadPremiosObtenidos * v_puntos;

    IF NEW.PuntosUtilizados <= 0 THEN
        RAISE EXCEPTION 'El premio no tiene puntos configurados';
    END IF;

    IF NEW.PuntosUtilizados < 20 THEN
        RAISE EXCEPTION 'El canje debe utilizar al menos 20 puntos';
    END IF;

    IF fn_puntos_cliente(NEW.idCliente) < NEW.PuntosUtilizados THEN
        RAISE EXCEPTION 'El cliente % no tiene puntos suficientes', NEW.idCliente;
    END IF;

    SELECT EXTRACT(YEAR FROM NEW.fecha),
           EXTRACT(MONTH FROM NEW.fecha),
           EXTRACT(DAY FROM NEW.fecha),
           EXTRACT(YEAR FROM FechaNacimiento),
           EXTRACT(MONTH FROM FechaNacimiento),
           EXTRACT(DAY FROM FechaNacimiento)
    INTO v_anio_actual, v_mes_actual, v_dia_actual,
         v_anio_nacimiento, v_mes_nacimiento, v_dia_nacimiento
    FROM Cliente
    WHERE idCliente = NEW.idCliente;

    v_edad := v_anio_actual - v_anio_nacimiento;

    IF v_mes_actual < v_mes_nacimiento
       OR (v_mes_actual = v_mes_nacimiento AND v_dia_actual < v_dia_nacimiento) THEN
        v_edad := v_edad - 1;
    END IF;

    IF (v_rango = '3-12 Infantil' AND (v_edad < 3 OR v_edad > 12))
       OR (v_rango IN ('3-17 Juvenil', '13-17 Juvenil') AND (v_edad < 13 OR v_edad > 17))
       OR (v_rango = '18+ Adulto' AND v_edad < 18) THEN
        RAISE EXCEPTION 'El premio % no corresponde a la edad del cliente', NEW.idPremio;
    END IF;

    SELECT CantidadDisponible
    INTO v_stock
    FROM Inventario
    WHERE idSucursal = NEW.idSucursal
      AND idPremio = NEW.idPremio;

    IF v_stock IS NULL OR v_stock < NEW.CantidadPremiosObtenidos THEN
        RAISE EXCEPTION 'No hay inventario suficiente para el premio %', NEW.idPremio;
    END IF;

    UPDATE Inventario
    SET CantidadDisponible = CantidadDisponible - NEW.CantidadPremiosObtenidos
    WHERE idSucursal = NEW.idSucursal
      AND idPremio = NEW.idPremio;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER trg_canje
    BEFORE INSERT ON Canje
    FOR EACH ROW
    EXECUTE PROCEDURE trg_canje_fn();
