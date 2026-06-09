@echo off
chcp 65001 >nul
cd /d "%~dp0"
title AI News - Preview Only

echo.
echo  AI News - Build and Preview
echo.

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0build-web.ps1" -SkipInstall %*
if errorlevel 1 (
    echo.
    echo  Build failed.
    pause
    exit /b 1
)

echo.
echo  Starting HTTP server (this window stays open)...
echo.

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0serve.ps1" %*
if errorlevel 1 (
    echo.
    echo  Server failed to start.
    pause
)
