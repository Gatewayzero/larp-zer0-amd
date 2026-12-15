@echo off
rem larp-Zer0-AMD - start.cmd
rem Run configure.cmd once first (set the game folder), then double-click here.
rem Check first without starting the game:  start.cmd -Check
rem Measurement run with frame log:         start.cmd -Measure
rem -Check exits with 0; without pause the window would close at once on double-click.
setlocal EnableDelayedExpansion
set "SHOW="
set "PKG=%~dp0"
if "%PKG:~-1%"=="\" set "PKG=%PKG:~0,-1%"
for %%A in (%*) do if /i "%%~A"=="-Check" set "SHOW=1"
rem NVIDIA's DLSS models. The layer hands this folder to NGX as LARP_DLSS_PATH
rem (its own launcher sets bin\dlss the same way). Set here, in batch, so the
rem models are found whether or not PowerShell is available; a value already set
rem in the calling shell, or in config\user.env, still wins.
if not defined LARP_DLSS_PATH if exist "%~dp0bin\dlss\nvngx_dlss.dll" set "LARP_DLSS_PATH=%~dp0bin\dlss"
rem The launcher is start.ps1.b64 - a plain text file, the base64 of the
rem launcher - and is decoded into %LOCALAPPDATA%\larp before it runs. So the
rem archive carries no .ps1 that an antivirus program could take out. A
rem start.ps1 from an older package lying beside it is ignored.
set "RUN="
if exist "%~dp0start.ps1" (
    rem As in rc7: the launcher lies next to this file and is used as it is.
    set "RUN=%PKG%\start.ps1"
) else if exist "%~dp0start.ps1.b64" (
    set "CACHE=%LOCALAPPDATA%\larp"
    if not exist "!CACHE!" mkdir "!CACHE!" >nul 2>&1
    set "RUN=!CACHE!\start.ps1"
    certutil -decode "%~dp0start.ps1.b64" "!RUN!" >nul 2>&1
    if not exist "!RUN!" (
        echo.
        echo ERROR: the launcher could not be decoded to:
        echo   !RUN!
        echo start.ps1.b64 may be damaged, or this account cannot write to
        echo %%LOCALAPPDATA%%. Extract the archive again with "Extract all"
        echo from its context menu.
        echo.
        pause
        exit /b 1
    )
) else (
    echo.
    echo ERROR: neither start.ps1.b64 nor start.ps1 is in this package folder.
    echo The archive is incomplete. Extract it again with "Extract all" from its
    echo context menu ^(not by dragging files out of the ZIP preview^).
    echo.
    pause
    exit /b 1
)
powershell -NoProfile -ExecutionPolicy Bypass -File "!RUN!" -Package "%PKG%" %*
set "RC=%ERRORLEVEL%"
if defined NO_PAUSE set "SHOW="

if defined SHOW pause
if not defined SHOW if not "%RC%"=="0" pause
exit /b %RC%
