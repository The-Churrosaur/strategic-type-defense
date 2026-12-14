@echo off
setlocal
set "project_dir=%~dp0."
set "godot_dir=%ProgramFiles%\Godot\4.6"
set "godot_editor=%godot_dir%\Godot_v4.6.2-stable_mono_win64.exe"
set "godot_console=%godot_dir%\Godot_v4.6.2-stable_mono_win64_console.exe"
set "GODOT_MCP_BRIDGE_URL=ws://127.0.0.1:19080"

if not exist "%godot_console%" (
    >&2 echo Godot 4.6.2 was not found at "%godot_console%".
    exit /b 1
)

if /i "%~1"=="check" goto check

if /i "%~1"=="play" (
    start "" "%godot_editor%" --path "%project_dir%"
    exit /b
)

if "%~1"=="" (
    start "" "%godot_editor%" --path "%project_dir%" --editor
    exit /b
)

>&2 echo Usage: %~nx0 [play^|check]
exit /b 2

:check
set "APPDATA=%project_dir%\.godot\check-profile"
set "LOCALAPPDATA=%APPDATA%"
set "project_data=%APPDATA%\Godot\app_userdata\Strategic Type Defense"
if not exist "%project_data%\" mkdir "%project_data%" || exit /b 1
"%godot_console%" --headless --path "%project_dir%" --import
if errorlevel 1 exit /b 1
"%godot_console%" --headless --path "%project_dir%" --quit-after 60
exit /b
