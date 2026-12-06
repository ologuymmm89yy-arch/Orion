@echo off
setlocal

fltmc >nul 2>&1
if errorlevel 1 (
    echo Please right-click this file and choose "Run as administrator".
    pause
    exit /b 1
)

where curl.exe >nul 2>&1
if errorlevel 1 (
    echo curl.exe is required. Use a current Windows version or download the PowerShell script manually.
    pause
    exit /b 1
)

set "SCRIPT_PATH=%TEMP%\orionos-usb-%RANDOM%-%RANDOM%.ps1"
set "SCRIPT_URL=https://raw.githubusercontent.com/ologuymmm89yy-arch/Orion/main/distro/download-orionos.ps1"

curl.exe --fail --location --silent --show-error --output "%SCRIPT_PATH%" "%SCRIPT_URL%"
if errorlevel 1 (
    echo Could not download the OrionOS USB setup script.
    del /q "%SCRIPT_PATH%" >nul 2>&1
    exit /b 1
)

powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT_PATH%" -LauncherPath "%~f0"
set "RESULT=%ERRORLEVEL%"
del /q "%SCRIPT_PATH%" >nul 2>&1
exit /b %RESULT%
