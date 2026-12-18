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
