-- Fase 4.3 - Secuencias de concurrencia
-- Ejecute A y B en dos sesiones PostgreSQL intercaladas.
-- Antes: SELECT id_cita, estado, updated_at FROM citas ORDER BY id_cita;

-- ============================================================
-- Nivel READ COMMITTED: lectura no repetible
-- ============================================================

-- Sesión A
BEGIN ISOLATION LEVEL READ COMMITTED;
SELECT id_cita, estado FROM citas WHERE id_cita = 1;

-- Sesión B
BEGIN ISOLATION LEVEL READ COMMITTED;
UPDATE citas SET estado = 'atendida', updated_at = NOW()
WHERE id_cita = 1;
COMMIT;

-- Sesión A
SELECT id_cita, estado FROM citas WHERE id_cita = 1;
COMMIT;

-- ============================================================
-- Nivel REPEATABLE READ: lectura no repetible / actualización perdida
-- ============================================================

-- Prepare la fila: UPDATE citas SET estado='pendiente' WHERE id_cita=1; COMMIT;

-- Sesión A
BEGIN ISOLATION LEVEL REPEATABLE READ;
SELECT estado FROM citas WHERE id_cita = 1;

-- Sesión B
BEGIN ISOLATION LEVEL REPEATABLE READ;
UPDATE citas SET estado = 'confirmada', updated_at = NOW()
WHERE id_cita = 1;
COMMIT;

-- Sesión A
SELECT estado FROM citas WHERE id_cita = 1;
UPDATE citas SET observaciones = 'Actualización concurrente', updated_at = NOW()
WHERE id_cita = 1;
COMMIT;

-- ============================================================
-- Nivel SERIALIZABLE: write skew
-- ============================================================

-- Contrato de ejemplo: el médico no puede exceder una cita simultánea.
-- Ajuste las columnas y datos antes de ejecutar si no hay coincidencias.

-- Sesión A
BEGIN ISOLATION LEVEL SERIALIZABLE;
SELECT COUNT(*) FROM citas
WHERE id_medico = 1
  AND estado IN ('pendiente', 'confirmada')
  AND fecha = TIMESTAMP '2026-12-10 10:00:00';

-- Sesión B
BEGIN ISOLATION LEVEL SERIALIZABLE;
SELECT COUNT(*) FROM citas
WHERE id_medico = 1
  AND estado IN ('pendiente', 'confirmada')
  AND fecha = TIMESTAMP '2026-12-10 10:00:00';

-- Sesión A
INSERT INTO citas (
    id_paciente, id_medico, fecha, duracion_minutos,
    motivo, estado, created_at, updated_at
)
VALUES (
    1, 1, TIMESTAMP '2026-12-10 10:00:00', 30,
    'Prueba serializable A', 'confirmada', NOW(), NOW()
);
COMMIT;

-- Sesión B
INSERT INTO citas (
    id_paciente, id_medico, fecha, duracion_minutos,
    motivo, estado, created_at, updated_at
)
VALUES (
    2, 1, TIMESTAMP '2026-12-10 10:00:00', 30,
    'Prueba serializable B', 'confirmada', NOW(), NOW()
);
COMMIT;

-- Si PostgreSQL detecta una ejecución no serializable, una sesión puede responder:
-- ERROR: could not serialize access due to concurrent update
