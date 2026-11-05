# Práctica 06: Mantenimiento de llaves foráneas

Práctica de **Fundamentos de Bases de Datos**, Facultad de Ciencias, UNAM (2027-I).
Equipo: **Dobles Comillas**.

## Contenido

- `practica06.tex` / `practica06.pdf`: documento con las respuestas.
- `SQL/DDL.sql`: script DDL del modelo relacional con las políticas `ON DELETE` /
  `ON UPDATE` y los comentarios `COMMENT ON`.
- `referencias.bib`: referencias en formato BibLaTeX/APA.
- `escudos/`: escudos de la UNAM y de la Facultad de Ciencias.

## Política aplicada

- `ON DELETE CASCADE` en dependencias existenciales: atributos multivaluados,
  `Tarjeta` respecto a `Cliente`, `Inventario` respecto a `Sucursal` y
  `Mantenimiento` respecto a `Maquina`.
- `ON DELETE RESTRICT` en historial y operación: `Recarga`, `Partida`, `Canje`,
  `Mantenimiento → Tecnico`, `Maquina`, `Tarjeta → Cajero`,
  `Inventario → Premio` y `Gerente → Sucursal`.
- `ON UPDATE CASCADE` en todas las llaves foráneas.
- Borrado lógico mediante `Estatus` en `Cliente`, `Tarjeta`, `Sucursal`, `Juego`,
  `Premio` y los subtipos de `Empleado`; en `Maquina` se reutiliza `Estado`.

## Compilar

```bash
latexmk -xelatex practica06.tex
```

También:

```bash
xelatex practica06.tex
biber practica06
xelatex practica06.tex
xelatex practica06.tex
```

## Empaquetar

```bash
./preparar_entrega.sh
```

Genera `Practica06_DoblesComillas.zip` con:

```text
SQL/DDL.sql
Docs/Practica06.pdf
README_DoblesComillas.pdf
```

El `README_DoblesComillas.pdf` se toma del README del repositorio.
