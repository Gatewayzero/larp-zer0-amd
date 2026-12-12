@echo off
rem larp-Zer0-AMD - configure.cmd
rem Traegt den Spieleordner ein (schreibt game-dir.txt im Paketordner).
rem Doppelklick: fragt nach dem Pfad.
rem Mit Pfad:    configure.cmd -GameDir "D:\Spiele\GTA6"
setlocal
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0bin\configure.ps1" %*
set "RC=%ERRORLEVEL%"
if not "%RC%"=="0" (
    echo.
    pause
)
exit /b %RC%
