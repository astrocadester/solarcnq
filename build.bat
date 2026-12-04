@echo off
setlocal
cd /d "%~dp0"
rem Solar Conqueror original Astrocade ROM builds - zmac v1.3; no Python.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0build.ps1" %*
exit /b %ERRORLEVEL%
