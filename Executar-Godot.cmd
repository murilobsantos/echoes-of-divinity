@echo off
setlocal
set "GODOT_EXE=%LOCALAPPDATA%\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.7.1-stable_win64.exe"

if not exist "%GODOT_EXE%" (
  echo Godot 4.7 nao foi encontrado neste caminho:
  echo %GODOT_EXE%
  echo Abra o projeto pelo editor Godot usando o arquivo project.godot.
  pause
  exit /b 1
)

cd /d "%~dp0"
start "Echoes of Divinity" "%GODOT_EXE%" --path "%CD%"
