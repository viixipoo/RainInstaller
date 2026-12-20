@echo off
setlocal
title Rain Client Installer

set "DOWNLOAD_URL=https://github.com/viixipoo/RainClient/raw/refs/heads/main/rainclient-1.1.0.jar"
set "JAR_NAME=rain-client.jar"

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0install-rain-client.ps1" -DownloadUrl "%DOWNLOAD_URL%" -JarName "%JAR_NAME%"
if errorlevel 1 pause