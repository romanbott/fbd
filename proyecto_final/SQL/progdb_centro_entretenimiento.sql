-- Proyecto final: Centro de Entretenimiento Familiar (PuellaGame)
-- Archivo: progdb_centro_entretenimiento.sql
-- Generado por herramientas/armar_progdb.sh a partir de SQL/progdb/.
-- No editar este archivo a mano. Editar los archivos de SQL/progdb/.
-- Orden de carga: ddl -> dml -> progdb -> dql.
--

-- Fuente: progdb/funciones/01_fn_es_vip.sql
-- Función: fn_es_vip
-- Objetivo: indicar si un cliente es VIP en el mes de una fecha.
-- Uso: SELECT fn_es_vip(1, DATE '2026-12-01');

CREATE OR REPLACE FUNCTION fn_es_vip(p_idCliente int, p_fecha date)
RETURNS boolean
AS $$
DECLARE
    v_anio numeric;
    v_mes numeric;
    v_coincidencias bigint;
BEGIN
    SELECT EXTRACT(YEAR FROM p_fecha), EXTRACT(MONTH FROM p_fecha)
    INTO v_anio, v_mes;

    SELECT COUNT(*)
    INTO v_coincidencias
    FROM v_vip_mensual
    WHERE idCliente = p_idCliente
      AND anio_vip = v_anio
      AND mes_vip = v_mes;

    IF v_coincidencias > 0 THEN
        RETURN TRUE;
    ELSE
        RETURN FALSE;
    END IF;
END;
$$ LANGUAGE plpgsql;

-- Fuente: progdb/funciones/02_fn_puntos_cliente.sql
-- Función: fn_puntos_cliente
-- Objetivo: calcular el saldo de puntos de un cliente a partir de partidas y canjes.
-- Uso: SELECT fn_puntos_cliente(1);

CREATE OR REPLACE FUNCTION fn_puntos_cliente(p_idCliente int)
RETURNS int
AS $$
DECLARE
    v_ganados int;
    v_utilizados int;
    v_total int;
BEGIN
    SELECT SUM(PuntosGanados)
    INTO v_ganados
    FROM Partida
    WHERE idCliente = p_idCliente;

    IF v_ganados IS NULL THEN
        v_ganados := 0;
    END IF;

    SELECT SUM(PuntosUtilizados)
    INTO v_utilizados
    FROM Canje
    WHERE idCliente = p_idCliente;

    IF v_utilizados IS NULL THEN
        v_utilizados := 0;
    END IF;

    v_total := v_ganados - v_utilizados;
    RETURN v_total;
END;
$$ LANGUAGE plpgsql;

-- Fuente: progdb/funciones/03_fn_edad_cliente.sql
-- Función: fn_edad_cliente
-- Objetivo: calcular la edad actual de un cliente.
-- Uso: SELECT fn_edad_cliente(1);

CREATE OR REPLACE FUNCTION fn_edad_cliente(p_idCliente int)
RETURNS int
AS $$
DECLARE
    v_anio_actual numeric;
    v_mes_actual numeric;
    v_dia_actual numeric;
    v_anio_nacimiento numeric;
    v_mes_nacimiento numeric;
    v_dia_nacimiento numeric;
    v_edad int;
BEGIN
    SELECT EXTRACT(YEAR FROM CURRENT_DATE),
           EXTRACT(MONTH FROM CURRENT_DATE),
           EXTRACT(DAY FROM CURRENT_DATE),
           EXTRACT(YEAR FROM FechaNacimiento),
           EXTRACT(MONTH FROM FechaNacimiento),
           EXTRACT(DAY FROM FechaNacimiento)
    INTO v_anio_actual, v_mes_actual, v_dia_actual,
         v_anio_nacimiento, v_mes_nacimiento, v_dia_nacimiento
    FROM Cliente
    WHERE idCliente = p_idCliente;

    v_edad := v_anio_actual - v_anio_nacimiento;

    IF v_mes_actual < v_mes_nacimiento
       OR (v_mes_actual = v_mes_nacimiento AND v_dia_actual < v_dia_nacimiento) THEN
        v_edad := v_edad - 1;
    END IF;

    RETURN v_edad;
END;
$$ LANGUAGE plpgsql;

-- Fuente: progdb/funciones/04_fn_ganancias_sucursal.sql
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

-- Fuente: progdb/funciones/05_fn_puntos_partida.sql
-- Función: fn_puntos_partida
-- Objetivo: calcular los puntos ganados en una partida según el tipo de juego,
-- el top 5 por juego y sucursal y el bono VIP del 10 %.
-- Uso: SELECT fn_puntos_partida(1, 1, DATE '2026-12-01', 100);

CREATE OR REPLACE FUNCTION fn_puntos_partida(
    p_idMaquina int,
    p_idCliente int,
    p_fecha date,
    p_puntaje int
)
RETURNS int
AS $$
DECLARE
    v_tipo varchar(15);
    v_idJuego int;
    v_idSucursal int;
    v_base int := 0;
    v_mayores bigint;
BEGIN
    SELECT j.Tipo, m.idJuego, m.idSucursal
    INTO v_tipo, v_idJuego, v_idSucursal
    FROM Maquina m
    JOIN Juego j ON j.idJuego = m.idJuego
    WHERE m.idMaquina = p_idMaquina;

    IF v_tipo IN ('destreza', 'disparos') THEN
        v_base := p_puntaje;
    ELSIF v_tipo IN ('velocidad', 'ritmo') THEN
        SELECT COUNT(*)
        INTO v_mayores
        FROM Partida p
        JOIN Maquina m ON m.idMaquina = p.idMaquina
        WHERE m.idJuego = v_idJuego
          AND m.idSucursal = v_idSucursal
          AND p.Puntaje > p_puntaje;

        IF v_mayores < 5 THEN
            v_base := 20;
        ELSE
            v_base := 0;
        END IF;
    END IF;

    IF fn_es_vip(p_idCliente, p_fecha) THEN
        v_base := (v_base * 11 + 5) / 10;
    END IF;

    RETURN v_base;
END;
$$ LANGUAGE plpgsql;

-- Fuente: progdb/funciones/06_fn_nombre_valido.sql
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

-- Fuente: progdb/procedimientos/01_sp_crear_tarjeta.sql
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

-- Fuente: progdb/procedimientos/02_sp_registrar_recarga.sql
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

-- Fuente: progdb/procedimientos/03_sp_registrar_partida.sql
-- Procedimiento: sp_registrar_partida
-- Objetivo: registrar una partida en una máquina activa.
-- El disparador valida la máquina, la tarjeta y el saldo, calcula
-- PuntosGanados y descuenta el costo del juego.
-- Uso: CALL sp_registrar_partida(1, 1, 1, DATE '2026-12-01', TIME '12:00:00', 100);

CREATE OR REPLACE PROCEDURE sp_registrar_partida(
    p_idMaquina int,
    p_idCliente int,
    p_idTarjeta int,
    p_fecha date,
    p_hora time,
    p_puntaje int
)
AS $$
DECLARE
    v_idPartida int;
BEGIN
    SELECT MAX(idPartida)
    INTO v_idPartida
    FROM Partida;

    IF v_idPartida IS NULL THEN
        v_idPartida := 1;
    ELSE
        v_idPartida := v_idPartida + 1;
    END IF;

    INSERT INTO Partida (
        idPartida, idMaquina, idCliente, idTarjeta,
        fecha, hora, Puntaje, PuntosGanados
    )
    VALUES (
        v_idPartida, p_idMaquina, p_idCliente, p_idTarjeta,
        p_fecha, p_hora, p_puntaje, 0
    );
END;
$$ LANGUAGE plpgsql;

-- Fuente: progdb/procedimientos/04_sp_realizar_canje.sql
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

-- Fuente: progdb/procedimientos/05_sp_desactivar_premio.sql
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

-- Fuente: progdb/procedimientos/06_sp_registrar_gerente.sql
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

-- Fuente: progdb/disparadores/01_trg_recarga_saldo.sql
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

-- Fuente: progdb/disparadores/02_trg_partida.sql
-- Disparador: trg_partida
-- Objetivo: validar máquina, tarjeta y saldo antes de una partida,
-- calcular PuntosGanados y descontar el costo del juego.
-- Se ejecuta antes de insertar una fila en Partida.

CREATE OR REPLACE FUNCTION trg_partida_fn()
RETURNS trigger
AS $$
DECLARE
    v_costo numeric;
    v_estado varchar(20);
    v_saldo numeric;
    v_tarjetas bigint;
BEGIN
    SELECT j.Costo, m.Estado
    INTO v_costo, v_estado
    FROM Maquina m
    JOIN Juego j ON j.idJuego = m.idJuego
    WHERE m.idMaquina = NEW.idMaquina;

    IF v_costo IS NULL THEN
        RAISE EXCEPTION 'La máquina % no existe', NEW.idMaquina;
    END IF;

    IF v_estado <> 'Activa' THEN
        RAISE EXCEPTION 'La máquina % no está activa', NEW.idMaquina;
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

    SELECT Saldo
    INTO v_saldo
    FROM Tarjeta
    WHERE idCliente = NEW.idCliente
      AND idTarjeta = NEW.idTarjeta;

    IF v_saldo < v_costo THEN
        RAISE EXCEPTION 'Saldo insuficiente para jugar en la máquina %', NEW.idMaquina;
    END IF;

    NEW.PuntosGanados := fn_puntos_partida(
        NEW.idMaquina,
        NEW.idCliente,
        NEW.fecha,
        NEW.Puntaje
    );

    UPDATE Tarjeta
    SET Saldo = Saldo - v_costo
    WHERE idCliente = NEW.idCliente
      AND idTarjeta = NEW.idTarjeta;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER trg_partida
    BEFORE INSERT ON Partida
    FOR EACH ROW
    EXECUTE PROCEDURE trg_partida_fn();

-- Fuente: progdb/disparadores/03_trg_canje.sql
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

-- Fuente: progdb/disparadores/04_trg_validar_nombres.sql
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

