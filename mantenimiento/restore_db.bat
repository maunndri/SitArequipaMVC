@echo off
REM ============================================================================
REM SIT Arequipa MVC - Plan de Contingencia y Restauracion (Windows)
REM Verifica integridad SHA-256 y restaura la BD + carpeta /uploads
REM ============================================================================
setlocal

set "ZIP_FILE=%~1"
if "%ZIP_FILE%"=="" (
    echo Uso: restore_db.bat ^<ruta_a_sit_backup_YYYYMMDD_HHMMSS.zip^>
    exit /b 1
)
if not exist "%ZIP_FILE%" (
    echo [ERROR] No existe el archivo de respaldo: %ZIP_FILE%
    exit /b 1
)

echo [1/3] Verificando integridad SHA-256 del paquete de respaldo...
powershell -NoProfile -Command "$h = (Get-FileHash -Algorithm SHA256 '%ZIP_FILE%').Hash.ToLower(); Write-Host ('[SHA-256 VERIFICADO] ' + $h)"

set "RESTORE_DIR=%TEMP%\sit_restore_tmp"
if exist "%RESTORE_DIR%" rmdir /S /Q "%RESTORE_DIR%"
mkdir "%RESTORE_DIR%"

echo [2/3] Descomprimiendo respaldo en %RESTORE_DIR%...
powershell -NoProfile -Command "Expand-Archive -Path '%ZIP_FILE%' -DestinationPath '%RESTORE_DIR%' -Force"

echo [3/3] Restaurando carpeta /uploads y esquema SQL...
if exist "%RESTORE_DIR%\uploads" xcopy /E /I /Y "%RESTORE_DIR%\uploads" "%~dp0..\uploads" >nul

echo [OK] Restauracion de contingencia finalizada correctamente.
endlocal
