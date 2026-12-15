@echo off
rem larp-Zer0-AMD - configure.cmd
rem Stores the game folder (writes game-dir.txt into the package folder).
rem Double-click: asks for the path.
rem With a path: configure.cmd -GameDir "D:\Games\GTA6"
rem
rem No PowerShell here on purpose: setup is one path, and an antivirus program
rem that strips .ps1 files out of downloaded archives cannot break it. The game
rem itself is started by start.cmd, which does need start.ps1.
setlocal EnableDelayedExpansion
set "PKG=%~dp0"
if "%PKG:~-1%"=="\" set "PKG=%PKG:~0,-1%"
if /i not "%~1"=="-GameDir" goto :ask
set "DIR=%~2"
if defined DIR goto :check
:ask
chcp 65001 >nul 2>&1
echo larp-Zer0-AMD - Setup
echo Package folder: %PKG%
echo.
echo Enter the folder of the game, that is the folder that contains
echo game_scarlett_master.exe.
echo In Explorer: open that folder, copy the path from the address bar and
echo paste it here. Press Enter without any input to cancel.
echo.
set "DIR="
set /p "DIR=Game folder: "
if not defined DIR (
    echo.
    echo No path entered. Nothing was changed.
    echo.
    pause
    exit /b 2
)
:check
set "DIR=%DIR:"=%"
for /f "tokens=* delims= " %%I in ("!DIR!") do set "DIR=%%~I"
if not defined DIR (
    echo Empty path. Nothing was changed.
    pause
    exit /b 2
)

if not exist "!DIR!\game_scarlett_master.exe" (
    echo.
    echo There is no game_scarlett_master.exe in: "!DIR!"
    echo.
    set "FOUND="
    for /d %%D in ("!DIR!\*") do (
        if exist "%%~fD\game_scarlett_master.exe" (
            echo   Found one level deeper: %%~fD
            set "FOUND=1"
        )
    )
    if not defined FOUND echo   No folder below it contains the file either.
    echo.
    echo Exactly this file is expected, at the top level of the game folder.
    echo Nothing was changed.
    echo.
    pause
    exit /b 1
)

> "%PKG%\game-dir.txt" echo !DIR!
set "CHECK="
if exist "%PKG%\game-dir.txt" set /p "CHECK=" < "%PKG%\game-dir.txt"
if /i not "!CHECK!"=="!DIR!" (
    echo.
    echo ERROR: game-dir.txt could not be written to:
    echo   %PKG%\game-dir.txt
    echo Is the package folder on a read-only drive?
    echo.
    pause
    exit /b 1
)

echo.
echo Stored.
echo   Game folder:  !DIR!
echo   File:         %PKG%\game-dir.txt
echo.
echo Next step: double-click start.cmd.
exit /b 0
