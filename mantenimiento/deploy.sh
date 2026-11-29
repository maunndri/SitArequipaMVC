#!/usr/bin/env bash
# ==============================================================================
# SIT Arequipa MVC - Script de Re-despliegue Automatizado (deploy.sh)
# Detiene Tomcat, verifica integridad SHA-256 del WAR, configura Heap JVM
# (-Xms512m -Xmx2048m), actualiza el artefacto y reinicia el servicio web.
# Permisos: chmod +x mantenimiento/deploy.sh
# ==============================================================================
set -euo pipefail

TOMCAT_HOME="${CATALINA_HOME:-/opt/tomcat}"
WAR_SOURCE="${1:-target/SitArequipaMVC.war}"
APP_CONTEXT="SitArequipaMVC"
ROLLBACK_DIR="/var/backups/sit-arequipa/releases"

# Control de Recursos en Servidor Web (Monitoreo - Memoria Heap JVM)
export CATALINA_OPTS="${CATALINA_OPTS:-} -Xms512m -Xmx2048m -XX:+UseG1GC -Dfile.encoding=UTF-8"

if [ ! -f "${WAR_SOURCE}" ]; then
    echo "[ERROR] No se encontró el paquete desplegable: ${WAR_SOURCE}" >&2
    exit 1
fi

# 1. Verificación de integridad SHA-256 del artefacto antes del despliegue
if [ -f "${WAR_SOURCE}.sha256" ]; then
    echo "[INFO] Verificando firma de integridad SHA-256..."
    sha256sum -c "${WAR_SOURCE}.sha256"
else
    HASH_ACTUAL="$(sha256sum "${WAR_SOURCE}" | awk '{print $1}')"
    echo "[INFO] Hash SHA-256 calculado del artefacto: ${HASH_ACTUAL}"
fi

mkdir -p "${ROLLBACK_DIR}"

# 2. Respaldo de versión anterior para Rollback inmediato en caso de contingencia
if [ -f "${TOMCAT_HOME}/webapps/${APP_CONTEXT}.war" ]; then
    cp -f "${TOMCAT_HOME}/webapps/${APP_CONTEXT}.war" "${ROLLBACK_DIR}/${APP_CONTEXT}_$(date +'%Y%m%d_%H%M%S').war.bak"
fi

# 3. Detención controlada de Apache Tomcat
echo "[INFO] Deteniendo servicio Apache Tomcat en ${TOMCAT_HOME}..."
if [ -x "${TOMCAT_HOME}/bin/shutdown.sh" ]; then
    "${TOMCAT_HOME}/bin/shutdown.sh" || true
    sleep 3
fi

# 4. Actualización del paquete WAR y limpieza de caché de despliegue
rm -rf "${TOMCAT_HOME}/webapps/${APP_CONTEXT}" "${TOMCAT_HOME}/work/Catalina/localhost/${APP_CONTEXT}"
cp -f "${WAR_SOURCE}" "${TOMCAT_HOME}/webapps/${APP_CONTEXT}.war"

# 5. Inicio del servidor con parámetros JVM optimizados (-Xms512m -Xmx2048m)
echo "[INFO] Iniciando Apache Tomcat con CATALINA_OPTS='${CATALINA_OPTS}'..."
if [ -x "${TOMCAT_HOME}/bin/startup.sh" ]; then
    "${TOMCAT_HOME}/bin/startup.sh"
fi

echo "[OK] Re-despliegue de ${APP_CONTEXT} completado exitosamente."
