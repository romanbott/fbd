# Datos y simulación de población

Este directorio contiene los datos fuente de Mockaroo, los scripts de preparación/simulación y los resultados de la corrida experimental.

## Contenido

- `mockaroo_sql/dml_fuente.sql`: copia del DML usado como fuente para extraer los CSV.
- `csv/`: 26 CSV fuente de Mockaroo, 1,000 filas cada uno.
- `csv_preparados/`: CSVs ajustados por los scripts de preparación.
- `scripts/extraer_csv.py`: convierte los `INSERT` del DML a CSV.
- `scripts/01_ajustar_juegos.py`: `Juego.Costo` geométrico en múltiplos de 10 (10..100, media ~15).
- `scripts/02_distribuir_maquinas.py`: `Maquina.Estado` con pesos 90/8/2.
- `scripts/03_reasignar_partidas.py`: reasigna `Partida.idMaquina` a máquinas activas.
- `scripts/04_aumentar_partidas.py`: aumenta VIP y volumen hasta 2,000 partidas; usa solo máquinas de juegos ya usados y una distribución sesgada.
- `scripts/05_reforzar_recargas.py`: agrega dos recargas por cliente (1000..2000, fechas sept-nov 2026) sobre un pool de 60 sucursales.
- `scripts/06_ajustar_canjes.py`: reparte los 196 clientes con partidas en rangos de edad, ajusta fechas de nacimiento, aumenta inventario (+150..350), selecciona 22 premios por rango y genera 1,500 intentos de canje asignados a clientes/premios/inventario compatibles.
- `scripts/07_ajustar_premios.py`: reemplaza `Premio.PuntosNecesarios` (55% 10, 30% 20, 15% cola geométrica) y actualiza `ValorAprox = PuntosNecesarios / 2`.
- `scripts/simular.py`: script `uv` con `psycopg[binary]` que carga maestras, ejecuta los procedimientos y registra rechazos.
- `resultado/preparacion.json`: seeds, parámetros, distribuciones y hashes SHA-256.
- `resultado/resumen_simulacion.txt`: resumen de la corrida.
- `resultado/llamadas.log`: detalle de llamadas rechazadas.
- `resultado/dml_simulado.sql`: dump final con `pg_dump --data-only --column-inserts`.
- `resultado/clientes_por_rango.csv` y `clientes_{infantil,juvenil,adulto}.csv`: separación de clientes con partidas por rango de edad.

## Corrida actual

- `uv 0.14.0` en `/root/.local/bin/uv` dentro de Incus.
- PostgreSQL 18.6 en Docker como `puellagame-sim`, puerto local `127.0.0.1:15432`.
- Base de simulación: `puellagame_sim`; base de verificación: `puellagame_verify`.

### Simulación

- `sp_crear_tarjeta`: 1,000/1,000.
- `sp_registrar_recarga`: 3,000/3,000.
- `sp_registrar_partida`: 2,000/2,000.
- `sp_realizar_canje`: 1,190/1,500; 310 rechazos por puntos insuficientes.
- `v_visita`: 1,999; `v_vip_mensual`: 60.
- Todas las tablas tienen al menos 1,000 filas en el dump; `Canje` tiene 1,190.

### Consultas

```text
01    484
02     72
03     86
04   1460
05   2000
06    193
07    807
08   1000
09    406
10      1
10bis  60
11     65
12   1776
13    108
14   1791
15     60
```
