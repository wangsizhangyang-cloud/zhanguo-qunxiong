@echo off
REM One-click regression: run every tests/test_*.gd (same as _tools/run_tests.ps1)
REM Usage: run_tests.bat [path\to\Godot_console.exe]; omit to auto-detect godot
setlocal enabledelayedexpansion
set "GODOT=%~1"
if "%GODOT%"=="" (
  where godot >nul 2>nul && set "GODOT=godot"
)
if "%GODOT%"=="" (
  for /f "delims=" %%P in ('where /r "%LOCALAPPDATA%\Microsoft\WinGet\Packages" Godot*.exe 2^>nul ^| findstr /i "console"') do if "!GODOT!"=="" set "GODOT=%%P"
)
if "%GODOT%"=="" (
  for /f "delims=" %%P in ('where /r "%LOCALAPPDATA%\Microsoft\WinGet\Packages" Godot*.exe 2^>nul') do if "!GODOT!"=="" set "GODOT=%%P"
)
if "%GODOT%"=="" (
  echo Godot not found. Usage: run_tests.bat [path\to\Godot.exe]
  pause
  exit /b 1
)
echo Using: "%GODOT%"
set FAIL=0
set PASS=0
for %%F in ("%~dp0tests\test_*.gd") do (
  echo.
  echo ===== %%~nxF =====
  if /i "%%~nxF"=="test_map_input.gd" (
    "%GODOT%" --path "%~dp0." --script "res://tests/%%~nxF" >nul 2>&1
  ) else (
    "%GODOT%" --headless --path "%~dp0." --script "res://tests/%%~nxF" >nul 2>&1
  )
  if errorlevel 1 (
    echo [FAIL] %%~nxF
    if /i "%%~nxF"=="test_map_input.gd" (
      "%GODOT%" --path "%~dp0." --script "res://tests/%%~nxF" 2>&1 | findstr /v "Godot Engine"
    ) else (
      "%GODOT%" --headless --path "%~dp0." --script "res://tests/%%~nxF" 2>&1 | findstr /v "Godot Engine"
    )
    set /a FAIL+=1
  ) else (
    echo [PASS] %%~nxF
    set /a PASS+=1
  )
)
echo.
echo Results: %PASS% passed, %FAIL% failed
if %FAIL% gtr 0 exit /b 1

