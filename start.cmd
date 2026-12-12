@echo off
rem larp-Zer0-AMD - start.cmd
rem Vorher einmal configure.cmd (Spieleordner eintragen), dann hier doppelklicken.
rem Erst pruefen ohne Spielstart:  start.cmd -Check
rem Messlauf mit Frame-Log:       start.cmd -Measure
rem -Check endet mit 0; ohne Pause waere das Fenster bei Doppelklick sofort zu.
setlocal
set "SHOW="
for %%A in (%*) do if /i "%%~A"=="-Check" set "SHOW=1"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0start.ps1" %*
set "RC=%ERRORLEVEL%"
if defined SHOW pause
if not defined SHOW if not "%RC%"=="0" pause
exit /b %RC%
