-- Fase 4.2 - Transacciones atómicas

-- Operación 1: crear una cita y confirmar la cita en una sola operación.
-- Ejecución correcta.
BEGIN;

INSERT INTO citas (
    id_paciente, id_medico, fecha, duracion_minutos,
    motivo, estado, observaciones, created_at, updated_at
)
VALUES (
    1, 1, TIMESTAMP '2026-12-10 10:00:00', 30,
    'Control médico', 'pendiente', 'Transacción de demostración',
    NOW(), NOW()
)
RETURNING id_cita;

UPDATE citas
SET estado = 'confirmada', updated_at = NOW()
WHERE id_cita = (
    SELECT MAX(id_cita)
    FROM citas
    WHERE id_paciente = 1
);

COMMIT;

-- Operación 1: rollback al detectar una regla de negocio.
BEGIN;

INSERT INTO citas (
    id_paciente, id_medico, fecha, duracion_minutos,
    motivo, estado, observaciones, created_at, updated_at
)
VALUES (
    1, 1, TIMESTAMP '2026-12-11 11:00:00', 30,
    'Prueba de rollback', 'confirmada', NULL,
    NOW(), NOW()
);

-- Esta regla impide confirmar si no existe el paciente.
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pacientes WHERE id_paciente = 1) THEN
        RAISE EXCEPTION 'No existe el paciente';
    END IF;
END $$;

ROLLBACK;

-- Operación 2: registrar consulta y receta con SAVEPOINT.
BEGIN;

INSERT INTO consultas (
    id_paciente, id_medico, fecha, motivo, diagnostico,
    created_at, updated_at
)
VALUES (
    1, 1, NOW(), 'Dolor de cabeza', 'Migraña',
    NOW(), NOW()
)
RETURNING id_consulta;

SAVEPOINT receta_creada;

INSERT INTO recetas (
    indicaciones, fecha_registro, id_consulta, created_at, updated_at
)
VALUES (
    'Tomar ibuprofeno con alimentos por 3 días',
    NOW(),
    (SELECT MAX(id_consulta) FROM consultas),
    NOW(),
    NOW()
);

-- Simulación: la receta es inválida y se revierte solo hasta el savepoint.
ROLLBACK TO SAVEPOINT receta_creada;

-- Se registra una receta válida y se confirma toda la operación.
INSERT INTO recetas (
    indicaciones, fecha_registro, id_consulta, created_at, updated_at
)
VALUES (
    'Reposar e hidratarse; reevaluar en 7 días',
    NOW(),
    (SELECT MAX(id_consulta) FROM consultas),
    NOW(),
    NOW()
);

COMMIT;
