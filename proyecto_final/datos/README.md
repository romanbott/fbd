# Datos y simulación de población

Este directorio contiene los 26 CSV fuente de Mockaroo, el script único de simulación y el dump final generado.

## Contenido

- `*.csv`: 26 CSV fuente de Mockaroo, 1,000 filas cada uno.
- `simular.py`: script `uv` con pandas, psycopg y SQLAlchemy que lee todos los CSV, genera los datos transaccionales llamando a los procedimientos del proyecto y ejecuta la simulación completa.
- El dump final se entrega en `../SQL/dml_centro_entretenimiento.sql` (generado con `pg_dump --data-only --column-inserts`).

## Corrida actual

- `sp_crear_tarjeta`: 1,000/1,000.
- `sp_registrar_recarga`: 2,000/2,000.
- `sp_registrar_partida`: 2,993/3,000.
- `sp_realizar_canje`: 1,329/1,500.
- Todas las tablas tienen al menos 1,000 filas en el dump.

### Consultas

```text
01   1000
02   1000
03    315
04   1716
05    194
06    806
07   1000
08     60
09     66
10   1776
11    199
12   2790
13     69
14    480
15    754
16    915
17   1000
18     91
```
