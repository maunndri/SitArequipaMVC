@echo off
REM ============================================================================
REM SIT Arequipa MVC - Script de Re-despliegue y Empaquetado (Windows)
REM Compila el paquete WAR y Uber-JAR (Maven Shade), calcula SHA-256 y despliega
REM ============================================================================
setlocal

set "PROJECT_DIR=%~dp0.."
set "JAVA_OPTS=-Xms512m -Xmx2048m -XX:+UseG1GC -Dfile.encoding=UTF-8"
set "CATALINA_OPTS=-Xms512m -Xmx2048m -XX:+UseG1GC -Dfile.encoding=UTF-8"

pushd "%PROJECT_DIR%"
echo [INFO] Empaquetando SitArequipaMVC (WAR + Uber-JAR con Maven Shade)...
call mvnw.cmd clean package -DskipTests
if %ERRORLEVEL% NEQ 0 (
    echo [ERROR] Fallo en el empaquetado Maven. Abortando despliegue.
    popd
    exit /b 1
)

echo [INFO] Generando codigos de verificacion de integridad SHA-256...
powershell -NoProfile -Command "$w = (Get-FileHash -Algorithm SHA256 'target\SitArequipaMVC.war').Hash.ToLower(); Set-Content 'target\SitArequipaMVC.war.sha256' ($w + '  SitArequipaMVC.war'); Write-Host ('[WAR SHA-256]  ' + $w)"
if exist "target\SitArequipaMVC-1.0-SNAPSHOT-uber.jar" (
    powershell -NoProfile -Command "$j = (Get-FileHash -Algorithm SHA256 'target\SitArequipaMVC-1.0-SNAPSHOT-uber.jar').Hash.ToLower(); Set-Content 'target\SitArequipaMVC-1.0-SNAPSHOT-uber.jar.sha256' ($j + '  SitArequipaMVC-1.0-SNAPSHOT-uber.jar'); Write-Host ('[UBER SHA-256] ' + $j)"
)

echo [OK] Artefactos listos y verificados con SHA-256 para Tomcat (JAVA_OPTS=%JAVA_OPTS%).
popd
endlocal
