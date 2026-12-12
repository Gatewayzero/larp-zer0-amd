@echo off
rem larp-Zer0-AMD - start.cmd
rem Run configure.cmd once first (set the game folder), then double-click here.
rem Check first without starting the game:  start.cmd -Check
rem Measurement run with frame log:         start.cmd -Measure
rem -Check exits with 0; without pause the window would close at once on double-click.
setlocal
set "SHOW="
for %%A in (%*) do if /i "%%~A"=="-Check" set "SHOW=1"
rem NVIDIA's DLSS models. The layer hands this folder to NGX as LARP_DLSS_PATH
rem (its own launcher sets bin\dlss the same way). Set here, in batch, so the
rem models are found whether or not PowerShell is available; a value already set
rem in the calling shell, or in config\user.env, still wins.
if not defined LARP_DLSS_PATH if exist "%~dp0bin\dlss\nvngx_dlss.dll" set "LARP_DLSS_PATH=%~dp0bin\dlss"
if not exist "%~dp0start.ps1" (
    echo.
    echo ERROR: start.ps1 is missing from this package folder.
    echo It normally sits next to start.cmd. An antivirus program removes .ps1
    echo files from downloaded archives; Windows then only says that the argument
    echo to the -File parameter does not exist.
    echo Check the protection history ^(Windows Security - Virus ^& threat
    echo protection - Protection history^), restore the file, or extract the
    echo archive again with "Extract all" from its context menu.
    echo.
    pause
    exit /b 1
)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0start.ps1" %*
set "RC=%ERRORLEVEL%"
if defined SHOW pause
if not defined SHOW if not "%RC%"=="0" pause
exit /b %RC%
