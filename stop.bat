@echo off
chcp 65001 >nul
cd /d "%~dp0"
title AI News - Stop Server

echo.
echo  停止本地预览服务...
echo.

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0stop.ps1" %*
pause
