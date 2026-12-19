@echo off
rem Windows PowerShell must not inherit PowerShell 7 module paths (its own modules would be missing)
set "PSModulePath="
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\setup.ps1" %*
echo.
pause
