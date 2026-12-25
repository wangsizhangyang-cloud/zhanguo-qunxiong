@echo off
where godot >nul 2>nul
if errorlevel 1 (
  echo Godot was not found in PATH.
  echo Install Godot 4.4+ or add godot.exe to PATH, then run this file again.
  pause
  exit /b 1
)
godot --path "%~dp0"
