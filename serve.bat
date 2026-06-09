@echo off
chcp 65001 >nul
cd /d "%~dp0"
title AI News - HTTP Server

echo.
echo  AI News - Local HTTP Server
echo  Press Ctrl+C to stop
echo.

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0serve.ps1" %*
if errorlevel 1 (
    echo.
    echo  Server failed to start.
    pause
)
