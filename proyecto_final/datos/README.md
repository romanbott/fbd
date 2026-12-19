# Datos y simulación de población

Este directorio contiene los 26 CSV fuente de Mockaroo, el script único de simulación y los fragmentos por tabla que forman el dump final.

## Contenido

- `*.csv`: 26 CSV fuente de Mockaroo, 1,000 filas cada uno.
- `simular.py`: script `uv` con pandas, psycopg y SQLAlchemy que lee todos los CSV, genera los datos transaccionales llamando a los procedimientos del proyecto y ejecuta la simulación completa.
- `dml_tablas/*.sql`: un fragmento por tabla con las inserciones obtenidas con `pg_dump --data-only --column-inserts --table=public.<tabla>`.
- `../herramientas/armar_dml.sh`: une los fragmentos en orden compatible con las llaves foráneas y agrega un comentario por tabla.
- El dump final se entrega en `../SQL/dml_centro_entretenimiento.sql`.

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
04   1000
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
