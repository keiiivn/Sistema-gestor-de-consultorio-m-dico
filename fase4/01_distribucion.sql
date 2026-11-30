-- Fase 4.1 - Particionamiento declarativo de citas por año
-- Adaptado al modelo transaccional del proyecto Consultorio Villita.

DROP TABLE IF EXISTS citas_particionada CASCADE;

CREATE TABLE citas_particionada (
    id_cita BIGINT NOT NULL,
    id_paciente BIGINT NOT NULL,
    id_medico BIGINT,
    fecha TIMESTAMP NOT NULL,
    duracion_minutos SMALLINT NOT NULL DEFAULT 30,
    motivo VARCHAR(255),
    estado VARCHAR(20) NOT NULL,
    observaciones TEXT,
    created_at TIMESTAMP,
    updated_at TIMESTAMP,
    PRIMARY KEY (id_cita, fecha),
    CONSTRAINT ck_citas_particionada_estado
        CHECK (estado IN ('pendiente', 'confirmada', 'cancelada', 'atendida'))
) PARTITION BY RANGE (fecha);

CREATE TABLE citas_2025
    PARTITION OF citas_particionada
    FOR VALUES FROM ('2025-01-01') TO ('2026-01-01');

CREATE TABLE citas_2026
    PARTITION OF citas_particionada
    FOR VALUES FROM ('2026-01-01') TO ('2027-01-01');

CREATE TABLE citas_2027
    PARTITION OF citas_particionada
    FOR VALUES FROM ('2027-01-01') TO ('2028-01-01');

CREATE TABLE citas_futuras
    PARTITION OF citas_particionada
    FOR VALUES FROM ('2028-01-01') TO (MAXVALUE);

INSERT INTO citas_particionada (
    id_cita, id_paciente, id_medico, fecha, duracion_minutos,
    motivo, estado, observaciones, created_at, updated_at
)
SELECT
    id_cita, id_paciente, id_medico, fecha, duracion_minutos,
    motivo, estado, observaciones, created_at, updated_at
FROM citas;

-- Comprueba en qué partición quedó cada fila.
SELECT tableoid::regclass AS particion, *
FROM citas_particionada
ORDER BY fecha;

-- Reconstrucción explícita de la tabla completa.
SELECT * FROM citas_2025
UNION ALL
SELECT * FROM citas_2026
UNION ALL
SELECT * FROM citas_2027
UNION ALL
SELECT * FROM citas_futuras;
