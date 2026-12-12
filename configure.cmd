@echo off
rem larp-Zer0-AMD - configure.cmd
rem Stores the game folder (writes game-dir.txt into the package folder).
rem Double-click: asks for the path.
rem With a path: configure.cmd -GameDir "D:\Games\GTA6"
setlocal
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0bin\configure.ps1" %*
set "RC=%ERRORLEVEL%"
if not "%RC%"=="0" (
    echo.
    pause
)
exit /b %RC%
