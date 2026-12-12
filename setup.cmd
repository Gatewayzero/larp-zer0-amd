@echo off
rem larp-Zer0-AMD - setup.cmd
rem Einmal-Assistent: prueft Windows und Paket, traegt den Spieleordner ein,
rem macht den Preflight. Danach start.cmd doppelklicken.
rem
rem   setup.cmd                        fragt nach dem Spieleordner (Dialog)
rem   setup.cmd -GameDir "D:\Spiele"   ohne Nachfrage
rem   setup.cmd -Shortcut              zusaetzlich Verknuepfung auf den Desktop
rem
rem Exit-Codes: 0 = fertig, 1 = Voraussetzung fehlt, 2 = kein Spieleordner.
rem Fuer unbeaufsichtigte Laeufe: NO_PAUSE=1 setzen, dann wird nicht gewartet.
setlocal
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0bin\setup.ps1" %*
set "RC=%ERRORLEVEL%"
echo.
if not defined NO_PAUSE pause
exit /b %RC%
