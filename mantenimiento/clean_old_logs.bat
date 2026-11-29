@echo off
REM ============================================================================
REM SIT Arequipa MVC - Script de Rotacion de Logs y Depuracion de Temporales
REM Elimina bitacoras y volcados con mas de 30 dias de antiguedad y temporales POI
REM ============================================================================
setlocal

set "RETENTION_DAYS=30"
set "LOG_DIR=%USERPROFILE%\logs\sit-arequipa"
set "AUDIT_DIR=%~dp0..\logs"
set "BACKUP_DIR=%~dp0..\backups\primario"

echo [INFO] Depurando archivos temporales de reportes Excel (Apache POI SXSSF) y PDF...
del /Q "%TEMP%\poi-sxssf-*" 2>nul
del /Q "%TEMP%\sit_liquidacion_*.xlsx" 2>nul

echo [INFO] Purgando bitacoras y respaldos con antiguedad mayor a %RETENTION_DAYS% dias...
if exist "%LOG_DIR%" forfiles /P "%LOG_DIR%" /M *.gz /D -%RETENTION_DAYS% /C "cmd /c del /Q @path" 2>nul
if exist "%AUDIT_DIR%" forfiles /P "%AUDIT_DIR%" /M *.gz /D -%RETENTION_DAYS% /C "cmd /c del /Q @path" 2>nul
if exist "%BACKUP_DIR%" forfiles /P "%BACKUP_DIR%" /M *.zip* /D -%RETENTION_DAYS% /C "cmd /c del /Q @path" 2>nul

echo [OK] Rotacion y limpieza preventiva finalizada.
endlocal
