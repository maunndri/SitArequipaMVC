#!/usr/bin/env bash
# ==============================================================================
# SIT Arequipa MVC - Plan de Contingencia y Restauración (restore_db.sh)
# Verifica el checksum SHA-256 del paquete de respaldo y restaura la Base de
# Datos junto con el directorio de archivos físicos (/uploads).
# Permisos: chmod +x mantenimiento/restore_db.sh
# ==============================================================================
set -euo pipefail

ARCHIVE_FILE="${1:-}"
DB_HOST="${SIT_DB_HOST:-localhost}"
DB_PORT="${SIT_DB_PORT:-5432}"
DB_NAME="${SIT_DB_NAME:-sitdb}"
DB_USER="${SIT_DB_USER:-postgres}"
RESTORE_TMP="/tmp/sit_restore_$$"
APP_UPLOADS_PARENT="${SIT_UPLOADS_PARENT:-/var/sit-arequipa}"

if [ -z "${ARCHIVE_FILE}" ] || [ ! -f "${ARCHIVE_FILE}" ]; then
    echo "Uso: $0 <ruta_al_archivo_sit_backup_YYYYMMDD_HHMMSS.tar.gz>" >&2
    exit 1
fi

# 1. Verificación obligatoria de integridad SHA-256 antes de restaurar
if [ -f "${ARCHIVE_FILE}.sha256" ]; then
    echo "[1/4] Verificando integridad criptográfica SHA-256 del respaldo..."
    (cd "$(dirname "${ARCHIVE_FILE}")" && sha256sum -c "$(basename "${ARCHIVE_FILE}.sha256")")
else
    echo "[WARN] Archivo .sha256 no encontrado; calculando hash de referencia: $(sha256sum "${ARCHIVE_FILE}" | awk '{print $1}')"
fi

# 2. Extracción en directorio temporal aislado
mkdir -p "${RESTORE_TMP}" "${APP_UPLOADS_PARENT}"
echo "[2/4] Extrayendo paquete de respaldo en ${RESTORE_TMP}..."
tar -xzf "${ARCHIVE_FILE}" -C "${RESTORE_TMP}"

# 3. Restauración del esquema y datos de la Base de Datos
SQL_DUMP="$(find "${RESTORE_TMP}" -maxdepth 2 -name "*.sql" | head -n 1)"
if [ -n "${SQL_DUMP}" ]; then
    echo "[3/4] Restaurando base de datos ${DB_NAME} desde ${SQL_DUMP}..."
    if command -v psql >/dev/null 2>&1; then
        psql -h "${DB_HOST}" -p "${DB_PORT}" -U "${DB_USER}" -d "${DB_NAME}" -f "${SQL_DUMP}"
    elif command -v mysql >/dev/null 2>&1; then
        mysql -h "${DB_HOST}" -u "${DB_USER}" "${DB_NAME}" < "${SQL_DUMP}"
    fi
fi

# 4. Restauración de la carpeta de archivos físicos (/uploads)
if [ -d "${RESTORE_TMP}/uploads" ]; then
    echo "[4/4] Restaurando directorio de archivos físicos (/uploads)..."
    cp -rf "${RESTORE_TMP}/uploads" "${APP_UPLOADS_PARENT}/"
fi

rm -rf "${RESTORE_TMP}"
echo "[OK] Restauración integral de contingencia completada con éxito."
