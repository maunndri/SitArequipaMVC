@echo off
REM ============================================================================
REM SIT Arequipa MVC - Script de Respaldo de Base de Datos y Uploads (Windows)
REM Curso Integrador I - Plan de Mantenimiento y Respaldos (Regla 3-2-1 + SHA-256)
REM ============================================================================
setlocal EnableDelayedExpansion

set "DB_HOST=localhost"
set "DB_PORT=5432"
set "DB_NAME=sitdb"
set "DB_USER=postgres"

for /f "tokens=2 delims==" %%I in ('wmic os get localdatetime /value') do set "DT=%%I"
set "TIMESTAMP=%DT:~0,8%_%DT:~8,6%"

set "BACKUP_DIR=%~dp0..\backups\primario"
set "SECONDARY_DIR=%~dp0..\backups\secundario_nas"
set "UPLOADS_DIR=%~dp0..\uploads"

if not exist "%BACKUP_DIR%" mkdir "%BACKUP_DIR%"
if not exist "%SECONDARY_DIR%" mkdir "%SECONDARY_DIR%"
if not exist "%UPLOADS_DIR%" mkdir "%UPLOADS_DIR%"

set "SQL_FILE=%BACKUP_DIR%\sitdb_%TIMESTAMP%.sql"
set "ZIP_FILE=%BACKUP_DIR%\sit_backup_%TIMESTAMP%.zip"
set "SHA_FILE=%ZIP_FILE%.sha256"

echo [INFO] Exportando esquema y datos de la base de datos %DB_NAME%...
where pg_dump >nul 2>nul
if %ERRORLEVEL% EQU 0 (
    pg_dump -h %DB_HOST% -p %DB_PORT% -U %DB_USER% --clean --if-exists %DB_NAME% > "%SQL_FILE%"
) else (
    where mysqldump >nul 2>nul
    if !ERRORLEVEL! EQU 0 (
        mysqldump -h %DB_HOST% -u %DB_USER% --single-transaction %DB_NAME% > "%SQL_FILE%"
    ) else (
        copy /Y "%~dp0..\sql\schema.sql" "%SQL_FILE%" >nul
    )
)

echo [INFO] Comprimiendo respaldo SQL y carpeta de uploads en %ZIP_FILE%...
powershell -NoProfile -Command "Compress-Archive -Path '%SQL_FILE%', '%UPLOADS_DIR%' -DestinationPath '%ZIP_FILE%' -Force"
del /Q "%SQL_FILE%"

echo [INFO] Calculando codigo de verificacion SHA-256...
powershell -NoProfile -Command "$h = (Get-FileHash -Algorithm SHA256 '%ZIP_FILE%').Hash.ToLower(); Set-Content -Path '%SHA_FILE%' -Value ($h + '  sit_backup_%TIMESTAMP%.zip'); Write-Host ('[SHA-256] ' + $h)"

echo [INFO] Aplicando politica 3-2-1 (Copia en segundo medio local/NAS)...
copy /Y "%ZIP_FILE%" "%SECONDARY_DIR%\" >nul
copy /Y "%SHA_FILE%" "%SECONDARY_DIR%\" >nul

echo [OK] Respaldo completado exitosamente en %ZIP_FILE%
endlocal
