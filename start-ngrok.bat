@echo off
chcp 65001 >nul
cd /d "%~dp0"
title AI News - Public Access

echo.
echo  AI News - Prepare public access
echo  ngrok runs on boot (this script only starts local HTTP server)
echo.

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0start-ngrok.ps1" -OpenBrowser %*
if errorlevel 1 (
    echo.
    echo  Failed.
    pause
    exit /b 1
)

echo.
pause
