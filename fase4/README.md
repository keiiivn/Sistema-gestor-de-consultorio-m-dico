# Fase 4 - Distribución de datos y transacciones

## Datos del equipo

- Equipo: Equipo 3
- Dominio: Consultorio médico
- Integrantes:
  - Saúl Canales Méndez - 319103252 - `Saul240sx`
  - Kevin Rodas Del Angel - `keiiivn`
  - Marco Antonio Hernandez Villa

Los scripts SQL están preparados para PostgreSQL y usan los nombres reales de las tablas del proyecto:
`pacientes`, `medicos`, `citas`, `consultas`, `recetas` y `estudios`.

## Archivos

1. `01_distribucion.sql`: particionamiento declarativo de `citas` por año.
2. `02_transacciones.sql`: operaciones atómicas con `COMMIT`, `ROLLBACK` y `SAVEPOINT`.
3. `03_concurrencia.sql`: experimentos para los niveles de aislamiento.
4. `04_decision_aislamiento.sql`: decisión recomendada para las operaciones.

## 4.1 Distribución

Se propone la tabla `citas` porque su volumen crece con el tiempo y las consultas frecuentes se
pueden concentrar en un periodo determinado.

- Tipo: fragmentación horizontal.
- Criterio: columna `fecha`.
- Asignación: una partición por año y una partición por valores fuera del rango previsto.
- Replicación: no se recomienda replicar los fragmentos. Se puede crear una réplica física de
  solo lectura del servidor PostgreSQL si se requiere alta disponibilidad.
- Reconstrucción: PostgreSQL muestra la tabla particionada como una sola tabla. Para demostración
  explícita se usa `UNION ALL` entre las particiones.

## 4.2 Operaciones atómicas

- Reservar una cita y marcarla como confirmada.
- Registrar una consulta y crear su receta.

Ambas operaciones usan varias tablas y no deben dejar resultados parciales si ocurre un error.

## 4.3 Concurrencia

Ejecute cada secuencia en dos conexiones PostgreSQL. Antes de comenzar, revise la configuración:

```sql
SHOW transaction_isolation;
```

Las instrucciones completas se encuentran en `03_concurrencia.sql`.

## 4.4 Decisión

| Operación | Nivel elegido | Justificación |
|---|---|---|
| Confirmar o cancelar una cita | `READ COMMITTED` | Permite ver cambios confirmados recientes sin bloquear transacciones breves y evita lecturas sucias. |
| Registrar consulta y receta | `REPEATABLE READ` | Mantiene una lectura consistente y evita que cambios concurrentes alteren la operación después de comenzar. |
