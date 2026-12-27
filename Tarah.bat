@echo off
title Tarah va Barnameh Nevis - Mahdi Dehghani 09306842424
cd /d "%~dp0"
if not exist "Tarah-GUI.ps1" (
  echo Tarah-GUI.ps1 not found in this folder.
  pause
  exit /b 1
)
powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -File "%~dp0Tarah-GUI.ps1" 2> "%~dp0run-error.txt"
set EC=%ERRORLEVEL%
echo Exit code: %EC% >> "%~dp0run-error.txt"
if %EC% neq 0 (
  echo.
  echo Error. See run-error.txt
  type "%~dp0run-error.txt"
  pause
)
