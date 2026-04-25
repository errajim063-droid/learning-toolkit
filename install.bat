@echo off
setlocal

echo.
echo ==============================
echo   learning-toolkit installer
echo ==============================
echo.

powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0install.ps1"

if %ERRORLEVEL% NEQ 0 (
    echo.
    echo Installation failed. See errors above.
    pause
    exit /b 1
)

pause
