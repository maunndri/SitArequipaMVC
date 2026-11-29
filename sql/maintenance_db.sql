-- ==============================================================================
-- SIT Arequipa MVC - Script de Mantenimiento Preventivo de Base de Datos
-- Curso Integrador I - Automatización y Mantenimiento de BD (3FN)
-- Incluye:
--   1. Purga y archivado de tabla auditora (bitacora -> bitacora_historico)
--   2. Reorganización de índices y actualización de estadísticas (ANALYZE)
--   3. Optimización y desfragmentación de espacio en disco (VACUUM / OPTIMIZE)
--   4. Chequeo de integridad referencial y consistencia financiera en 3FN
-- ==============================================================================

-- 1. Tabla histórica para purga de registros de auditoría antiguos (> 90 días)
CREATE TABLE IF NOT EXISTS bitacora_historico (
    id_bitacora   INTEGER PRIMARY KEY,
    id_usuario    INTEGER,
    accion        VARCHAR(100) NOT NULL,
    entidad       VARCHAR(50),
    fecha_hora    TIMESTAMP    NOT NULL,
    ip            VARCHAR(45),
    archivado_en  TIMESTAMP    NOT NULL DEFAULT now()
);

-- Archivar registros con más de 90 días en tabla histórica sin perder trazabilidad legal
INSERT INTO bitacora_historico (id_bitacora, id_usuario, accion, entidad, fecha_hora, ip)
SELECT id_bitacora, id_usuario, accion, entidad, fecha_hora, ip
FROM bitacora
WHERE fecha_hora < (now() - INTERVAL '90 days')
ON CONFLICT (id_bitacora) DO NOTHING;

DELETE FROM bitacora
WHERE fecha_hora < (now() - INTERVAL '90 days');

-- 2. Reorganización de Índices y Actualización de Estadísticas para el Optimizador SQL
-- (Equivalente en MySQL 8: ANALYZE TABLE tarjeta, viaje, recarga, venta_tarjeta, bitacora;)
ANALYZE tarjeta;
ANALYZE viaje;
ANALYZE recarga;
ANALYZE venta_tarjeta;
ANALYZE comprobante;
ANALYZE bitacora;

-- 3. Optimización de Tablas: Desfragmenta el espacio en disco tras eliminar registros
-- (Equivalente en MySQL 8: OPTIMIZE TABLE tarjeta, viaje, recarga, bitacora;)
VACUUM (ANALYZE) tarjeta;
VACUUM (ANALYZE) viaje;
VACUUM (ANALYZE) recarga;
VACUUM (ANALYZE) bitacora;

-- 4. Verificación de Integridad Referencial y Consistencia de Datos en 3FN
-- a) Ninguna tarjeta puede tener saldo negativo (RF-004)
SELECT COUNT(*) AS tarjetas_saldo_invalido
FROM tarjeta
WHERE saldo < 0;

-- b) Todas las recargas deben cumplir saldo_posterior = saldo_anterior + monto (RNF-002)
SELECT COUNT(*) AS recargas_inconsistentes
FROM recarga
WHERE saldo_posterior <> (saldo_anterior + monto);

-- c) Verificación de claves foráneas huérfanas entre viaje y tarjeta
SELECT COUNT(*) AS viajes_huerfanos
FROM viaje v
LEFT JOIN tarjeta t ON t.numero_tarjeta = v.numero_tarjeta
WHERE t.numero_tarjeta IS NULL;
