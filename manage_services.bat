@echo off
setlocal

set ACTION=%1
if "%ACTION%"=="" set ACTION=start

if /I "%ACTION%"=="start" goto start
if /I "%ACTION%"=="stop" goto stop
if /I "%ACTION%"=="status" goto status
if /I "%ACTION%"=="restart" goto restart

echo Usage: manage_services.bat [start^|stop^|status^|restart]
exit /b 1

:start
echo Starting background services...
start "pg_tileserv_job" /MIN cmd /c "%~dp0start_pgtileserv.bat"
start "pg_featureserv_job" /MIN cmd /c "%~dp0start_pgfeatureserv.bat"
start "pygeoapi_job" /MIN cmd /c "%~dp0start_pygeoapi.bat"
start "viewer_job" /MIN cmd /c "%~dp0start_viewer.bat"
goto status

:stop
echo Stopping background services...
taskkill /FI "WINDOWTITLE eq pg_tileserv_job*" /T /F >nul 2>&1
taskkill /FI "WINDOWTITLE eq pg_featureserv_job*" /T /F >nul 2>&1
taskkill /FI "WINDOWTITLE eq pygeoapi_job*" /T /F >nul 2>&1
taskkill /FI "WINDOWTITLE eq viewer_job*" /T /F >nul 2>&1
goto status

:status
echo.
echo Service Jobs Status:
echo --------------------
tasklist /FI "WINDOWTITLE eq pg_tileserv_job*" | find /I "cmd.exe" >nul
if %errorlevel%==0 (echo pg_tileserv_job    : Running ^(Port 7800^)) else (echo pg_tileserv_job    : Stopped)

tasklist /FI "WINDOWTITLE eq pg_featureserv_job*" | find /I "cmd.exe" >nul
if %errorlevel%==0 (echo pg_featureserv_job : Running ^(Port 9000^)) else (echo pg_featureserv_job : Stopped)

tasklist /FI "WINDOWTITLE eq pygeoapi_job*" | find /I "cmd.exe" >nul
if %errorlevel%==0 (echo pygeoapi_job       : Running ^(Port 5000^)) else (echo pygeoapi_job       : Stopped)

tasklist /FI "WINDOWTITLE eq viewer_job*" | find /I "cmd.exe" >nul
if %errorlevel%==0 (echo viewer_job         : Running ^(Port 8081^)) else (echo viewer_job         : Stopped)
echo.
exit /b 0

:restart
call :stop
timeout /t 2 >nul
call :start
exit /b 0
