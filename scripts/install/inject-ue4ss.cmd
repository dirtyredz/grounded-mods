@echo off
rem Double-click AFTER the Grounded world has loaded and everyone has joined.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0inject-ue4ss.ps1" %*
pause
