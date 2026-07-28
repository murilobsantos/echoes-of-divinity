@echo off
setlocal
set "GODOT_DIR=%LOCALAPPDATA%\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe"
set "GODOT_EXE="

for %%F in ("%GODOT_DIR%\Godot_v*-stable_win64_console.exe" "%GODOT_DIR%\Godot_v*-stable_win64.exe") do (
  if exist "%%~fF" set "GODOT_EXE=%%~fF"
)

if not exist "%GODOT_EXE%" (
  echo Godot 4.7 nao foi encontrado na instalacao do WinGet:
  echo %GODOT_DIR%
  echo Abra o projeto pelo editor Godot usando o arquivo project.godot.
  pause
  exit /b 1
)

cd /d "%~dp0"
start "Echoes of Divinity" "%GODOT_EXE%" --editor --path "%CD%"
