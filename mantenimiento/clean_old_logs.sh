#!/usr/bin/env bash
# ==============================================================================
# SIT Arequipa MVC - Script de Rotación y Depuración (clean_old_logs.sh)
# Elimina logs o dumps con más de 30 días de antigüedad y archivos temporales
# Permisos: chmod +x mantenimiento/clean_old_logs.sh
# Cron Job: 30 3 * * * /opt/sit-arequipa/mantenimiento/clean_old_logs.sh
# ==============================================================================
set -euo pipefail

LOG_DIR="${SIT_LOG_DIR:-${HOME}/logs/sit-arequipa}"
AUDIT_DIR="${SIT_AUDIT_DIR:-logs}"
BACKUP_DIR="${SIT_BACKUP_DIR:-/var/backups/sit-arequipa/primario}"
TMP_DIR="${SIT_TMP_DIR:-/tmp}"
RETENTION_DAYS="${SIT_RETENTION_DAYS:-30}"

echo "[$(date --iso-8601=seconds)] [INFO] Iniciando rotación de bitácoras y limpieza de temporales..."

# 1. Depuración de archivos temporales (/tmp): PDFs y Excel de streaming Apache POI SXSSF (> 1 día)
if [ -d "${TMP_DIR}" ]; then
    find "${TMP_DIR}" -maxdepth 1 \( -name "poi-sxssf-*.xlsx" -o -name "sit_reporte_*.pdf" -o -name "sit_liquidacion_*.xlsx" \) -mtime +1 -delete 2>/dev/null || true
fi

# 2. Eliminación de bitácoras comprimidas (.gz / .log) con más de 30 días de antigüedad
for dir in "${LOG_DIR}" "${AUDIT_DIR}"; do
    if [ -d "${dir}" ]; then
        find "${dir}" -type f \( -name "*.log.gz" -o -name "*.log.*" \) -mtime +"${RETENTION_DAYS}" -delete
    fi
done

# 3. Rotación de volcados de base de datos (.tar.gz / .zip / .sql) antiguos (> 30 días)
if [ -d "${BACKUP_DIR}" ]; then
    find "${BACKUP_DIR}" -type f \( -name "sit_backup_*.tar.gz*" -o -name "sit_backup_*.zip*" -o -name "*.sql" \) -mtime +"${RETENTION_DAYS}" -delete
fi

echo "[$(date --iso-8601=seconds)] [OK] Limpieza preventiva completada (Retención: ${RETENTION_DAYS} días)."
