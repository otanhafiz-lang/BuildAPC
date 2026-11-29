@echo off
setlocal
title BuildAPC Developer Tools Installer

set "PLUGIN_DIR=%LOCALAPPDATA%\Roblox\Plugins"
set "PLUGIN_FILE=%PLUGIN_DIR%\BuildAPCDeveloperTools.lua"
set "PLUGIN_URL=https://raw.githubusercontent.com/otanhafiz-lang/BuildAPC/main/BuildAPCDeveloperTools.lua"

echo.
echo  BuildAPC Developer Tools - Installer
echo  ------------------------------------
echo  This installs one local Roblox Studio plugin.
echo  No API key is required and no game files are changed.
echo.

if not exist "%PLUGIN_DIR%" (
    mkdir "%PLUGIN_DIR%"
    if errorlevel 1 (
        echo ERROR: Could not create the Roblox Plugins folder.
        pause
        exit /b 1
    )
)

echo Downloading the plugin from the BuildAPC GitHub repository...
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command ^
 "$ErrorActionPreference = 'Stop'; try { Invoke-WebRequest -Uri '%PLUGIN_URL%' -OutFile '%PLUGIN_FILE%' -UseBasicParsing; $f = Get-Item -LiteralPath '%PLUGIN_FILE%'; if ($f.Length -lt 5000) { throw 'Downloaded file is unexpectedly small.' }; Write-Host 'Plugin installed:' $f.FullName -ForegroundColor Green; exit 0 } catch { Write-Host ('INSTALL ERROR: ' + $_.Exception.Message) -ForegroundColor Red; exit 1 }"

if errorlevel 1 (
    echo.
    echo Installation failed. Check your internet connection and try again.
    pause
    exit /b 1
)

echo.
echo SUCCESS. Close and reopen Roblox Studio.
echo Then open the Plugins tab and click "BuildAPC Tools".
echo.
pause
endlocal
