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
01    480
02     72
03     85
04   1460
05   2000
06    194
07    806
08   1000
09    315
10      1
10bis  60
11     66
12   1776
13    199
14   2790
15     69
```
