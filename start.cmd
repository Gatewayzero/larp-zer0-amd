@echo off
rem larp-Zer0-AMD - start.cmd
rem Run configure.cmd once first (set the game folder), then double-click here.
rem Check first without starting the game:  start.cmd -Check
rem Measurement run with frame log:         start.cmd -Measure
rem -Check exits with 0; without pause the window would close at once on double-click.
setlocal
set "SHOW="
for %%A in (%*) do if /i "%%~A"=="-Check" set "SHOW=1"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0start.ps1" %*
set "RC=%ERRORLEVEL%"
if defined SHOW pause
if not defined SHOW if not "%RC%"=="0" pause
exit /b %RC%
