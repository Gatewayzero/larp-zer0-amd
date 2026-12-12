@echo off
rem larp-Zer0-AMD - setup.cmd
rem One-time assistant: checks Windows and the package, stores the game folder,
rem runs the preflight. Afterwards double-click start.cmd.
rem
rem   setup.cmd                        asks for the game folder (dialog)
rem   setup.cmd -GameDir "D:\Games"    no prompt
rem   setup.cmd -Shortcut              also a desktop shortcut
rem
rem Exit codes: 0 = done, 1 = a requirement is missing, 2 = no game folder.
rem For unattended runs: set NO_PAUSE=1 and it will not wait.
setlocal
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0bin\setup.ps1" %*
set "RC=%ERRORLEVEL%"
echo.
if not defined NO_PAUSE pause
exit /b %RC%
