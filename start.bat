@echo off
chcp 65001 >nul
cd /d "%~dp0"
title AI News - Start

echo.
echo  AI 新闻速递 - 一键启动
echo  1. 采集今日新闻
echo  2. 启动本地预览
echo  3. 打开浏览器
echo.

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0start.ps1" %*
if errorlevel 1 (
    pause
    exit /b 1
)

echo.
echo  Done. If preview server was started in background, open:
echo  http://localhost/AI/AI-News/#/
echo.
pause
