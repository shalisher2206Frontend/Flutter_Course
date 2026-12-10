@echo off
rem Double-click me: builds the signed release APK (see build_release.ps1).
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0build_release.ps1"
