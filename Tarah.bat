@echo off
title Tarah va Barnameh Nevis - Mahdi Dehghani 09306842424
cd /d "%~dp0"
if not exist "Tarah.hta" (
  echo Tarah.hta not found in this folder.
  pause
  exit /b 1
)
start "" mshta.exe "%~dp0Tarah.hta"
