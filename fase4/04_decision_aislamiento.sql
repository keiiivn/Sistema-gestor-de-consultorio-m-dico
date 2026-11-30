-- Fase 4.4 - Decisiones de aislamiento

-- Operación: cambio de estado de una cita.
-- Nivel elegido: READ COMMITTED.
-- Razón: cambios cortos y confirmados; evita lecturas sucias sin bloquear
-- innecesariamente y mantiene buen rendimiento.
BEGIN ISOLATION LEVEL READ COMMITTED;
UPDATE citas
SET estado = 'confirmada', updated_at = NOW()
WHERE id_cita = 1;
COMMIT;

-- Operación: registro de consulta y receta.
-- Nivel elegido: REPEATABLE READ.
-- Razón: mantiene un estado consistente entre ambas inserciones y evita
-- cambios extraños debido a lecturas no repetibles. Ante desbalance de carga,
-- SERIALIZABLE puede usarse para operaciones administrativas críticas.
BEGIN ISOLATION LEVEL REPEATABLE READ;
INSERT INTO consultas (
    id_paciente, id_medico, fecha, motivo, diagnostico,
    created_at, updated_at
)
VALUES (
    1, 1, NOW(), 'Control', 'Pendiente',
    NOW(), NOW()
)
RETURNING id_consulta;

INSERT INTO recetas (
    indicaciones, fecha_registro, id_consulta, created_at, updated_at
)
VALUES (
    'Indicaciones médicas válidas',
    NOW(),
    (SELECT MAX(id_consulta) FROM consultas),
    NOW(),
    NOW()
);
COMMIT;
