REM "Set following backup parameters to take backup"
SET PGPASSWORD=Xr@123
SET DB_NAME=postgres
SET USER_NAME=postgres
SET HOST_NAME=localhost
SET PG_DUMP_PATH="C:\Program Files\PostgreSQL\16\bin\pg_dump.exe"  
SET BACKUP_DIR=F:\Divya_Work\Tutorial\Database\Backup\batchBackup


:: Keep backups for 7 days
SET RETENTION_DAYS=1
REM Fetch Current System Date and set month,day and year variables
FOR /F "tokens=2 delims==" %%I IN ('WMIC OS Get LocalDateTime /VALUE') DO SET "dt=%%I"

SET day=%dt:~6,2%
SET month=%dt:~4,2%
SET year=%dt:~0,4%
SET hour=%dt:~8,2%
SET min=%dt:~10,2%
SET sec=%dt:~12,2%
SET DATESTR=%year%_%month%_%day%
REM Creating string for backup file name



set BACKUP_FILE="%BACKUP_DIR%\%DB_NAME%_backup_%DATESTR%.backup"


::pg_dump -h "localhost" -U "postgres" -f "F:\\Divya_Work\\Tutorial\\Database\\Backup\\local_%datestr% -d "local"
%PG_DUMP_PATH% -h %HOST_NAME% -U %USER_NAME% -d %DB_NAME% -f %BACKUP_FILE%

:: --- Error Check ---
if %ERRORLEVEL% NEQ 0 (
    echo [ERROR] Backup failed for %DB_NAME% at %date% %time%
    exit /b %ERRORLEVEL%
	
) else (
    echo [SUCCESS] Backup completed: %BACKUP_FILE%
)


: Delete files older than 7 days
echo Cleaning up backups older than %RETENTION_DAYS% days...

forfiles /p "%BACKUP_DIR%" /s /m *.backup /d -%RETENTION_DAYS% /c "cmd /c del @path"

:: --- Error Check ---
if %ERRORLEVEL% NEQ 0 (
    echo [ERROR] delete old backup
    exit /b %ERRORLEVEL%
	
) else (
    echo [SUCCESS] delete Backup completed: %BACKUP_FILE%
)
pause
echo Done.