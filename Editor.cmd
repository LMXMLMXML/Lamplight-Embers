@echo off
setlocal
cd /d "%~dp0"
if not exist "Game\project.godot" goto missing
if not exist "Engine\Godot.exe" goto missing
start "" "Engine\Godot.exe" --editor --path "Game"
exit /b 0
:missing
echo Extract the complete ZIP before running the project.
pause
exit /b 1

