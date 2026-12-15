@echo off
rem larp-Zer0-AMD - setup.cmd
rem One-time assistant: checks the package, stores the game folder, runs the
rem preflight. Afterwards double-click start.cmd.
rem
rem   setup.cmd                        asks for the game folder
rem   setup.cmd -GameDir "D:\Games"    no prompt
rem   setup.cmd -Shortcut              also a desktop shortcut
rem
rem Plain batch on purpose: no .ps1 is needed for setup, so an antivirus program
rem that strips .ps1 out of a downloaded archive cannot break it.
rem Exit codes: 0 = done, 1 = a requirement is missing, 2 = no game folder.
rem For unattended runs: set NO_PAUSE=1 and it will not wait.
setlocal EnableDelayedExpansion
set "PKG=%~dp0"
if "%PKG:~-1%"=="\" set "PKG=%PKG:~0,-1%"
set "SHORTCUT="
set "GAMEDIR="
:args
if "%~1"=="" goto :argsdone
if /i "%~1"=="-Shortcut" set "SHORTCUT=1"
if /i "%~1"=="-GameDir" set "GAMEDIR=%~2"
shift
goto :args

:argsdone
chcp 65001 >nul 2>&1
echo ============================================================
echo   larp-Zer0-AMD - setup
echo ============================================================
echo.
echo 1/4  Package files
set "MISSING="
for %%F in ("bin\larp.exe" "start.ps1.b64" "start.cmd" "configure.cmd" "config\options.ini" "config\settings.ini" "config\user.env") do (
    if not exist "%PKG%\%%~F" (
        echo   MISSING: %%~F
        set "MISSING=1"
    )
)
if defined MISSING goto :missing
echo   ok - the layer, the launcher and the three config files are there
if exist "%PKG%\bin\fsr\amd_fidelityfx_upscaler_dx12.dll" echo   ok - AMD FidelityFX (FSR, frame generation)
if exist "%PKG%\bin\xess\libxess.dll"                      echo   ok - Intel XeSS
if exist "%PKG%\bin\dlss\nvngx_dlss.dll"                   echo   ok - NVIDIA DLSS models
echo.

echo 2/4  Windows
for /f "tokens=2 delims=[]" %%V in ('ver') do echo   Windows %%V
echo   (64-bit only; the layer needs a DirectX 12 card)
echo.

echo 3/4  Game folder
if defined GAMEDIR (
    call "%PKG%\configure.cmd" -GameDir "!GAMEDIR!"
) else (
    call "%PKG%\configure.cmd"
)
set "CFG=%ERRORLEVEL%"
if not "%CFG%"=="0" goto :nofolder
echo.

echo 4/4  Preflight (start.cmd -Check, starts nothing)
set "NO_PAUSE=1"
call "%PKG%\start.cmd" -Check
set "PRE=%ERRORLEVEL%"
echo.
if not "%PRE%"=="0" goto :preflight

if defined SHORTCUT (
    set "LNK=%USERPROFILE%\Desktop\larp-Zer0-AMD.lnk"
    powershell -NoProfile -ExecutionPolicy Bypass -Command "$s=(New-Object -ComObject WScript.Shell).CreateShortcut($env:LNK_PATH); $s.TargetPath=$env:LNK_TARGET; $s.WorkingDirectory=$env:LNK_WORK; $s.Description='larp-Zer0-AMD'; $s.Save()" 2>nul
    if exist "%USERPROFILE%\Desktop\larp-Zer0-AMD.lnk" (echo   Desktop shortcut written: %USERPROFILE%\Desktop\larp-Zer0-AMD.lnk) else (echo   Desktop shortcut could not be written.)
    echo.
)

echo ============================================================
echo   Done. Next step: double-click start.cmd
echo   In game, F10 opens the video settings.
echo ============================================================
set "RC=0"
goto :end

:missing
echo.
echo ERROR: the package is incomplete (files above are missing).
echo Extract the archive again with "Extract all" from its context menu, not by
echo dragging files out of the ZIP preview.
set "RC=1"
goto :end

:nofolder
echo.
echo ERROR: the game folder was not set (exit code %CFG%).
set "RC=%CFG%"
goto :end

:preflight
echo ERROR: the preflight failed (exit code %PRE%). The lines above state why.
set "RC=%PRE%"
goto :end

:end
echo.
if not defined NO_PAUSE pause
exit /b %RC%
